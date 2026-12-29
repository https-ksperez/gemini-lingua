import 'package:app_tutor_english/presentation/screens/vocabulary_screen.dart';
import 'package:app_tutor_english/domain/models/vocabulary_category.dart';
import 'dart:io';
import 'package:app_tutor_english/presentation/screens/acknowledgements_screen.dart';
import 'package:app_tutor_english/domain/models/learning_tip.dart';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:app_tutor_english/presentation/screens/curriculum_graph_screen.dart';
import 'package:app_tutor_english/presentation/screens/live_tutor_screen.dart';
import 'package:app_tutor_english/presentation/screens/introduction_screen.dart';
import 'package:app_tutor_english/presentation/screens/settings_screen.dart';
import 'package:app_tutor_english/core/utils/user_profile_storage.dart';
import 'package:app_tutor_english/presentation/providers/curriculum_provider.dart';
import 'package:app_tutor_english/presentation/providers/user_profile_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const capture = bool.fromEnvironment('CAPTURE_QA');
  setUpAll(() async {
    if (capture) {
      final icons = FontLoader('MaterialIcons')
        ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
    }
    if (capture && Platform.isWindows) {
      final file = File('C:/Windows/Fonts/segoeui.ttf');
      if (await file.exists()) {
        final loader = FontLoader('QAFont')
          ..addFont(
              file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)));
        await loader.load();
      }
    }
  });
  setUp(() => SharedPreferences.setMockInitialValues({
        'tutor_username': 'María',
        'tutor_is_onboarded': true,
        'tutor_has_done_app_tour': true,
      }));

  Future<void> mount(WidgetTester tester, Widget screen,
      {double width = 390, bool dark = false, double scale = 1}) async {
    tester.view.physicalSize = Size(width, 844);
    tester.view.devicePixelRatio = 1;
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.runAsync(() async {
      await container.read(userProfileProvider.notifier).ready;
      await container.read(curriculumNodesProvider.future);
    });
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: ThemeData(
              useMaterial3: true,
              fontFamily: capture ? 'QAFont' : null,
              brightness: dark ? Brightness.dark : Brightness.light,
              colorSchemeSeed: const Color(0xFF4285F4)),
          builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(scale)),
              child: child!),
          home: RepaintBoundary(key: const ValueKey('capture'), child: screen),
        )));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  }

  Future<void> screenshot(WidgetTester tester, String name) async {
    if (!capture) return;
    final boundary = tester.renderObject<RenderRepaintBoundary>(
        find.byKey(const ValueKey('capture')));
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 1);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await Directory('build/qa').create(recursive: true);
      await File('build/qa/$name.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  }

  testWidgets("profile menu and community identity fit mobile", (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, const SettingsScreen());
    await screenshot(tester, "profile-menu");
    await mount(
        tester, const SettingsDetailScreen(section: ProfileSection.about));
    await screenshot(tester, "gdg-quito");
  });

  test('all loading tips include every supported translation', () {
    expect(LearningTip.all.length, 12);
    for (final tip in LearningTip.all) {
      for (final language in [
        'Español',
        'Português',
        'Français',
        'Deutsch',
        'Italiano'
      ]) {
        expect(tip.translation(language), isNot(tip.english));
        expect(tip.translation(language), isNotEmpty);
      }
    }
  });

  testWidgets(
      'acknowledgements are accessible from Gemini Lingua and fit small screens',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(
        tester, const SettingsDetailScreen(section: ProfileSection.about));
    await tester.scrollUntilVisible(find.text('Agradecimientos'), 200);
    await tester.tap(find.text('Agradecimientos'));
    await tester.pumpAndSettle();
    expect(find.byType(AcknowledgementsScreen), findsOneWidget);
    for (var i = 0; i < AcknowledgementsScreen.dedications.length; i++) {
      expect(
          find.text(AcknowledgementsScreen.dedications[i].$1), findsOneWidget);
      for (var j = 0; j < AcknowledgementsScreen.dedications.length; j++) {
        if (j != i) {
          expect(find.text(AcknowledgementsScreen.dedications[j].$1),
              findsNothing);
        }
      }
      await tester.tap(find.byKey(const ValueKey('dedication-tap')));
      await tester.pumpAndSettle();
    }
    expect(find.byType(AcknowledgementsScreen), findsNothing);
    expect(find.byType(SettingsDetailScreen), findsOneWidget);
    await tester.tap(find.text('Agradecimientos'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Regresar'));
    await tester.pumpAndSettle();
    expect(find.byType(AcknowledgementsScreen), findsNothing);
    await mount(tester, const AcknowledgementsScreen(),
        width: 320, dark: true, scale: 1.3);
    await screenshot(tester, 'acknowledgements');
    expect(tester.takeException(), isNull);
  });

  for (final width in [320.0, 390.0, 768.0, 1280.0]) {
    testWidgets('roadmap and conversation fit width $width', (tester) async {
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await mount(tester, const CurriculumGraphScreen(), width: width);
      expect(find.text('Tu ruta de inglés'), findsOneWidget);
      if (width == 390) await screenshot(tester, 'roadmap');
      await mount(tester, const LiveTutorScreen(isFreeMode: true),
          width: width);
      expect(find.text('¿De qué hablamos hoy?'), findsOneWidget);
      if (width == 390) await screenshot(tester, 'conversation');
      await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Viajes'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ChoiceChip, 'Viajes'));
      await tester.pumpAndSettle();
      expect((await UserProfileStorage.load()).conversationTopic, 'Viajes');
    });
  }

  testWidgets('introduction stores four reviewed answers', (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, const IntroductionScreen());
    await screenshot(tester, 'introduction');
    for (var i = 0; i < 4; i++) {
      await tester.ensureVisible(find.byType(TextField));
      await tester.enterText(find.byType(TextField), 'Respuesta $i');
      tester.testTextInput.hide();
      await tester.pumpAndSettle();
      final button =
          find.text(i == 3 ? 'Guardar mi presentación' : 'Siguiente');
      await tester.scrollUntilVisible(button, 200,
          scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(button);
      await tester.pumpAndSettle();
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
    final saved = await UserProfileStorage.load();
    expect(saved.hasIntroduction, true);
    expect(saved.learnerMemory['dailyLife'], 'Respuesta 0');
    expect(saved.learnerMemory['preferences'], 'Respuesta 3');
  });

  testWidgets('settings and roadmap support dark mode and larger text',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(tester, const SettingsScreen(),
        width: 320, dark: true, scale: 1.4);
    await mount(tester, const CurriculumGraphScreen(), width: 390, dark: true);
    await screenshot(tester, 'roadmap-dark');
    await mount(tester, const LiveTutorScreen(isFreeMode: true),
        width: 320, dark: true, scale: 1.4);
  });
  testWidgets(
      'vocabulary opens categories, previews English and stops audio on exit',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final calls = <MethodCall>[];
    const tts = MethodChannel('flutter_tts');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tts, (call) async {
      calls.add(call);
      return 1;
    });
    addTearDown(() => TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .setMockMethodCallHandler(tts, null));
    await mount(tester, const VocabularyScreen(), width: 390);
    await screenshot(tester, 'vocabulary');
    await tester.tap(find.text('Frutas'));
    await tester.pumpAndSettle();
    expect(find.text('apple'), findsOneWidget);
    await tester.tap(find.byTooltip('Escuchar apple'));
    await tester.pumpAndSettle();
    expect(
        calls.any((c) => c.method == 'setLanguage' && c.arguments == 'en-US'),
        isTrue);
    expect(calls.any((c) => c.method == 'speak'), isTrue);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(calls.last.method, 'stop');
    await mount(
        tester, VocabularyCategoryScreen(category: vocabularyCategories.first),
        width: 320, dark: true, scale: 1.3);
    await screenshot(tester, 'vocabulary-fruits');
    expect(tester.takeException(), isNull);
  });

  testWidgets('voice speed can be selected and persists on small screens',
      (tester) async {
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await mount(
        tester, const SettingsDetailScreen(section: ProfileSection.voice),
        width: 320, scale: 1.3);
    await tester.tap(find.widgetWithText(ChoiceChip, 'Muy pausada'));
    await tester.pumpAndSettle();
    expect((await UserProfileStorage.load()).speechSpeed, 0.75);
    await screenshot(tester, 'voice-speed');
    expect(tester.takeException(), isNull);
  });
}
