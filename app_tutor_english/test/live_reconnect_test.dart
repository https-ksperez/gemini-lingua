import 'dart:async';
import 'dart:convert';
import 'package:app_tutor_english/data/services/gemini_gateway.dart';
import 'package:app_tutor_english/data/services/gemini_live_audio_service.dart';
import 'package:app_tutor_english/domain/models/curriculum_node.dart';
import 'package:app_tutor_english/domain/models/tutor_session_state.dart';
import 'package:app_tutor_english/domain/tutor_policy.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show AppLifecycleState;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'live_audio_test.dart' show TestChannel;

class DroppableChannel extends TestChannel {
  bool reachable = true;
  String reason = '';
  @override
  String? get closeReason => reason;
  @override
  Future<void> get ready async {
    if (!reachable) throw StateError('offline');
  }

  void drop([String why = '']) {
    reason = why;
    incoming.close();
  }

  Map<String, dynamic> get setup => sink.messages.first['setup'] as Map<String, dynamic>;
  List<String> get texts => [
    for (final m in sink.messages)
      if (m['realtimeInput']?['text'] case final String text) text,
  ];
  int get audioChunks =>
      sink.messages.where((m) => m['realtimeInput']?['audio'] != null).length;
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const audio = MethodChannel('com.gdg.app_tutor_english/audio');
  const mic = MethodChannel('com.gdg.app_tutor_english/mic');
  const node = CurriculumNode(
    id: 'habits',
    title: 'Habits',
    cefrLevel: 'A1',
    prerequisites: [],
    grammarRules: ['Use does for he and she'],
    targetVocabulary: [],
    practicePrompts: ['Ask about work'],
  );
  late List<DroppableChannel> sockets;
  late List<String> tokens;
  late List<VoiceState> states;
  late List<String> errors;
  late List<String> transcripts;
  late List<String> audioCalls;
  late int keyReads;
  late int memoryWrites;
  late int welcomes;
  late int lessons;
  late bool online;
  late Completer<void> drain;
  late GeminiLiveAudioService service;

  setUp(() {
    sockets = [];
    tokens = [];
    states = [];
    errors = [];
    transcripts = [];
    audioCalls = [];
    keyReads = memoryWrites = welcomes = lessons = 0;
    online = true;
    drain = Completer<void>()..complete();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(audio, (call) async {
      audioCalls.add(call.method);
      if (call.method == 'finishPlayback') await drain.future;
      return true;
    });
    binding.defaultBinaryMessenger.setMockMethodCallHandler(mic, (_) async => null);
    service = GeminiLiveAudioService(
      gateway: GeminiGateway(
        readKey: () async {
          keyReads++;
          return 'synthetic-test-only';
        },
        client: MockClient((_) async => http.Response('{"name":"auth_tokens/one"}', 200)),
      ),
      channelFactory: (uri, token) {
        tokens.add(token);
        sockets.add(DroppableChannel()..reachable = online);
        return sockets.last;
      },
      onStateChanged: states.add,
      onAmplitudeChanged: (_) {},
      onRecastReceived: (_) {},
      onTranscriptReceived: transcripts.add,
      onError: errors.add,
      onLearnerMemory: (_) async => memoryWrites++,
      onWelcomeCompleted: () => welcomes++,
      onLessonCompleted: () => lessons++,
    );
  });
  tearDown(() async {
    if (!drain.isCompleted) drain.complete();
    await service.disconnect();
    service.dispose();
    binding.defaultBinaryMessenger.setMockMethodCallHandler(audio, null);
    binding.defaultBinaryMessenger.setMockMethodCallHandler(mic, null);
  });

  // Widget tests replace this: their timers only advance with `pump`.
  late Future<void> Function() settle;
  setUp(() {
    settle = () async {
      for (var i = 0; i < 5; i++) {
        await Future<void>.delayed(Duration.zero);
      }
    };
  });

  Future<void> receive(Map<String, dynamic> message) async {
    sockets.last.receive(message);
    await settle();
  }

  Future<void> reply({String? heard, String said = 'Tell me more.', bool complete = true}) =>
      receive({
        'serverContent': {
          if (heard != null) 'inputTranscription': {'text': heard},
          'outputTranscription': {'text': said},
          'modelTurn': {
            'parts': [
              {
                'inlineData': {'mimeType': 'audio/pcm;rate=24000', 'data': 'AAAAAA=='},
              },
            ],
          },
          if (complete) 'turnComplete': true,
        },
      });
  Future<void> ready() => receive({'setupComplete': {}});
  Future<void> checkpoint(String handle, {bool resumable = true}) => receive({
    'sessionResumptionUpdate': {'newHandle': handle, 'resumable': resumable},
  });
  Future<void> drop([String reason = '']) async {
    sockets.last.drop(reason);
    await settle();
  }

  Future<void> speak({int frames = 3}) async {
    for (var i = 0; i < frames; i++) {
      binding.defaultBinaryMessenger.handlePlatformMessage(
        'com.gdg.app_tutor_english/mic',
        const StandardMethodCodec().encodeSuccessEnvelope({
          'pcm': Uint8List(1024),
          'speech': true,
        }),
        (_) {},
      );
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> talking() async {
    await service.connectFree();
    await ready();
    await reply();
    await checkpoint('handle-1');
    expect(states.last, VoiceState.listening);
  }

  test('a drop while listening restores the same conversation silently', () async {
    await talking();
    expect(sockets.first.setup['sessionResumption'], isEmpty);
    expect(sockets.first.setup['contextWindowCompression'], {'slidingWindow': {}});
    await drop();
    expect(states.last, VoiceState.reconnecting);
    expect(sockets, hasLength(2));
    expect(sockets.last.setup['sessionResumption'], {'handle': 'handle-1'});
    expect(tokens.toSet(), {'auth_tokens/one'});
    expect(keyReads, 1, reason: 'a second read would ask for the PIN mid-conversation');
    await speak();
    expect(sockets.last.audioChunks, 0, reason: 'not restored yet');
    await ready();
    expect(states.last, VoiceState.listening);
    expect(sockets.last.texts, isEmpty, reason: 'nothing was lost, so no new turn');
    await speak();
    expect(sockets.last.audioChunks, 3);
    expect(errors, isEmpty);
  });

  test('a drop in the middle of a reply asks for that reply again', () async {
    await talking();
    await reply(heard: 'I walk to work.', said: 'Great, and', complete: false);
    expect(states.last, VoiceState.tutorSpeaking);
    await drop();
    expect(audioCalls, contains('stopAudio'));
    await ready();
    expect(sockets.last.texts.single, contains('connection dropped'));
    expect(states.last, VoiceState.waitingReply);
    await reply(said: 'Great, and how long does it take?');
    expect(states.last, VoiceState.listening);
    expect(transcripts.where((t) => t.contains('I walk to work.')), hasLength(1));
    expect(errors, isEmpty);
  });

  test('a reply that already arrived is heard in full before changing socket', () async {
    await talking();
    drain = Completer<void>();
    await reply(said: 'A complete answer.');
    await drop();
    expect(states.last, VoiceState.tutorSpeaking);
    expect(sockets, hasLength(1));
    drain.complete();
    await settle();
    expect(transcripts.last, '🎓 A complete answer.');
    expect(sockets, hasLength(2));
    await ready();
    expect(sockets.last.texts, isEmpty);
    expect(states.last, VoiceState.listening);
  });

  test('a planned server restart waits until nobody is talking', () async {
    await talking();
    await speak();
    await receive({
      'goAway': {'timeLeft': '50s'},
    });
    expect(sockets, hasLength(1), reason: 'the learner is speaking');
    service.finishUserTurn();
    await reply(heard: 'I like tea.');
    expect(sockets, hasLength(2));
    await ready();
    expect(sockets.last.texts, isEmpty);
    await reply();
    await checkpoint('handle-2');
    await receive({
      'goAway': {'timeLeft': '50s'},
    });
    expect(sockets, hasLength(3), reason: 'idle, so it can move at once');
    expect(sockets.last.setup['sessionResumption'], {'handle': 'handle-2'});
    expect(errors, isEmpty);
  });

  test('lesson openings repeat the interrupted segment without skipping any', () async {
    await service.connect(activeNode: node);
    await ready();
    await checkpoint('handle-1');
    await drop();
    await ready();
    expect(sockets.last.texts.single, contains('OPENING 1/3'));
    expect(sockets.last.texts.single, contains('Use does for he and she'));
    await reply();
    expect(sockets.last.texts.last, contains('OPENING 2/3'));
    await reply(complete: false);
    await drop();
    await ready();
    expect(sockets.last.texts.single, contains('OPENING 2/3'));
    await receive({
      'goAway': {'timeLeft': '50s'},
    });
    expect(sockets, hasLength(3));
    await reply();
    expect(sockets, hasLength(4));
    await ready();
    expect(sockets.last.texts.single, contains('OPENING 3/3'));
    await speak();
    expect(sockets.last.audioChunks, 0);
    await reply();
    expect(states.last, VoiceState.listening);
    expect(errors, isEmpty);
  });

  test('off-topic input is still redirected after a drop', () async {
    await talking();
    await receive({
      'serverContent': {
        'inputTranscription': {'text': 'What is the capital of France?'},
      },
    });
    await drop();
    await ready();
    expect(sockets.last.texts, [TutorPolicy.redirect]);
    await reply(said: 'Let us practise.');
    expect(transcripts.join(), isNot(contains('France')));
  });

  test('a repeated tool call after a drop is confirmed but saved only once', () async {
    const facts = {
      'dailyLife': 'Estudio',
      'hobbies': 'Cine',
      'goal': 'Viajar',
      'preferences': 'Despacio',
    };
    Future<void> remember(String id) => receive({
      'toolCall': {
        'functionCalls': [
          {'id': id, 'name': 'rememberLearner', 'args': facts},
        ],
      },
    });
    await service.connectWelcome();
    await ready();
    await reply();
    await checkpoint('handle-1');
    await receive({
      'serverContent': {
        'inputTranscription': {'text': 'Estudio y veo cine. Quiero viajar.'},
      },
    });
    await remember('first');
    expect(memoryWrites, 1);
    await drop();
    await ready();
    await remember('again');
    expect(
      sockets.last.sink.messages.last['toolResponse']['functionResponses'][0]['response'],
      {'saved': true},
    );
    expect(memoryWrites, 1);
    await reply(said: 'Nos vemos.');
    expect(welcomes, 1);
  });

  test('an accepted lesson still ends once when its farewell is cut off', () async {
    await service.connect(activeNode: node);
    await ready();
    for (var i = 0; i < 3; i++) {
      await reply();
    }
    await checkpoint('handle-1');
    for (final answer in ['I walk to work.', 'She reads books.', 'We cook at home.']) {
      await reply(heard: answer);
    }
    Future<void> complete(String id) => receive({
      'toolCall': {
        'functionCalls': [
          {'id': id, 'name': 'completeLesson', 'args': <String, dynamic>{}},
        ],
      },
    });
    await complete('first');
    await drop();
    await ready();
    await complete('again');
    expect(
      sockets
          .last
          .sink
          .messages
          .last['toolResponse']['functionResponses'][0]['response']['accepted'],
      true,
    );
    await reply(said: 'Well done.');
    expect(lessons, 1);
  });

  test('muting while reconnecting really stops the recorder', () async {
    await talking();
    await drop();
    audioCalls.clear();
    service.setMuted(true);
    await settle();
    expect(audioCalls, contains('stopMic'));
    await ready();
    await speak();
    expect(sockets.last.audioChunks, 0);
    service.setMuted(false);
    await settle();
    expect(audioCalls, contains('startMic'));
    await speak();
    expect(sockets.last.audioChunks, 3);
  });

  test('messages from a replaced socket are ignored', () async {
    await talking();
    final old = sockets.last;
    await receive({
      'goAway': {'timeLeft': '50s'},
    });
    await ready();
    final before = audioCalls.length;
    old.receive({
      'serverContent': {
        'modelTurn': {
          'parts': [
            {
              'inlineData': {'mimeType': 'audio/pcm;rate=24000', 'data': 'AAAAAA=='},
            },
          ],
        },
      },
    });
    old.drop('API key invalid');
    await settle();
    expect(audioCalls.length, before);
    expect(states.last, VoiceState.listening);
    expect(sockets, hasLength(2));
  });

  test('ending or hiding the app while reconnecting never opens another socket', () async {
    await talking();
    online = false;
    await drop();
    await service.disconnect();
    final opened = sockets.length;
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(sockets, hasLength(opened));
    expect(states.last, VoiceState.disconnected);
    expect(errors, isEmpty);

    online = true;
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await talking();
    online = false;
    await drop();
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    final hidden = sockets.length;
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    expect(sockets, hasLength(hidden));
    expect(errors.single, contains('proteger tu micrófono'));
    binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  });

  test('a rejected key, or no checkpoint, reports the error instead of looping', () async {
    await talking();
    await drop('API key invalid');
    expect(sockets, hasLength(1));
    expect(errors.single, contains('no aceptó la clave'));

    errors.clear();
    await service.connectFree();
    await ready();
    await reply();
    await checkpoint('', resumable: false);
    await drop();
    expect(sockets, hasLength(2));
    expect(states.last, VoiceState.error);
    expect(errors, hasLength(1));
  });

  testWidgets('it stops after five failed attempts with a single error', (tester) async {
    drain = Completer<void>()..complete(); // Created under the simulated clock.
    settle = () async {
      for (var i = 0; i < 3; i++) {
        await tester.pump();
      }
    };
    await talking();
    online = false;
    sockets.last.drop();
    await tester.pump();
    for (var second = 0; second < 20; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(sockets, hasLength(6));
    expect(errors, hasLength(1));
    expect(states.last, VoiceState.error);
    await tester.pump(const Duration(minutes: 1));
    expect(sockets, hasLength(6));
  });

  testWidgets('a restored socket that never answers counts as a failed attempt', (
    tester,
  ) async {
    drain = Completer<void>()..complete(); // Created under the simulated clock.
    settle = () async {
      for (var i = 0; i < 3; i++) {
        await tester.pump();
      }
    };
    await talking();
    sockets.last.drop();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(sockets, hasLength(2));
    await tester.pump(const Duration(seconds: 12));
    await tester.pump(const Duration(seconds: 2));
    expect(sockets, hasLength(3));
    expect(errors, isEmpty);
    service.disconnect();
    await tester.pump();
  });

  test('the token locks the whole setup except the resumption handle', () async {
    await talking();
    final setup = Map<String, dynamic>.of(sockets.first.setup)..remove('sessionResumption');
    final mask = GeminiGateway.fieldMask(setup).split(',');
    expect(mask.map((path) => path.split('.').first).toSet(), setup.keys.toSet());
    expect(mask, contains('systemInstruction.parts'));
    expect(mask, contains('contextWindowCompression.slidingWindow'));
    expect(mask, contains('inputAudioTranscription'));
    expect(mask.join(), isNot(contains('sessionResumption')));
    expect(
      GeminiGateway.fieldMask({
        'tools': [{}],
      }),
      'tools',
    );
    expect(jsonEncode(sockets.first.sink.messages), isNot(contains('synthetic-test-only')));
  });
}
