import 'curriculum_node.dart';
import 'recast_feedback.dart';
import 'session_feedback_report.dart';

enum VoiceState {
  disconnected,
  connecting,
  idle,
  listening,
  waitingReply,
  responseDelayed,
  reconnecting, // The same conversation is moving to a new socket
  tutorSpeaking,
  evaluating, // RAG feedback generation in progress
  error,
}

/// State of the active Gemini Live voice tutor session
class TutorSessionState {
  final VoiceState voiceState;
  final CurriculumNode? activeNode;
  final RecastFeedback? activeRecast;
  final List<RecastFeedback> recastHistory;
  final List<String> sessionTurns;
  final SessionFeedbackReport? lastReport;
  final List<SessionFeedbackReport> reportsHistory;
  final double audioAmplitude; // 0.0 to 1.0 for reactive waveform
  final bool isMuted;
  final String? errorMessage;
  final String? lastTranscript;
  final bool lessonAutoCompleted; // Only after a validated lesson completion request

  const TutorSessionState({
    this.voiceState = VoiceState.disconnected,
    this.activeNode,
    this.activeRecast,
    this.recastHistory = const [],
    this.sessionTurns = const [],
    this.lastReport,
    this.reportsHistory = const [],
    this.audioAmplitude = 0.15,
    this.isMuted = false,
    this.errorMessage,
    this.lastTranscript,
    this.lessonAutoCompleted = false,
  });

  bool get isConnected =>
      voiceState == VoiceState.idle ||
      voiceState == VoiceState.listening ||
      voiceState == VoiceState.waitingReply ||
      voiceState == VoiceState.responseDelayed ||
      voiceState == VoiceState.reconnecting ||
      voiceState == VoiceState.tutorSpeaking;

  TutorSessionState copyWith({
    VoiceState? voiceState,
    CurriculumNode? activeNode,
    bool clearActiveNode = false,
    bool clearError = false,
    bool clearTranscript = false,
    RecastFeedback? activeRecast,
    bool clearActiveRecast = false,
    List<RecastFeedback>? recastHistory,
    List<String>? sessionTurns,
    SessionFeedbackReport? lastReport,
    List<SessionFeedbackReport>? reportsHistory,
    double? audioAmplitude,
    bool? isMuted,
    String? errorMessage,
    String? lastTranscript,
    bool? lessonAutoCompleted,
  }) {
    return TutorSessionState(
      voiceState: voiceState ?? this.voiceState,
      activeNode: clearActiveNode ? null : (activeNode ?? this.activeNode),
      activeRecast:
          clearActiveRecast ? null : (activeRecast ?? this.activeRecast),
      recastHistory: recastHistory ?? this.recastHistory,
      sessionTurns: sessionTurns ?? this.sessionTurns,
      lastReport: lastReport ?? this.lastReport,
      reportsHistory: reportsHistory ?? this.reportsHistory,
      audioAmplitude: audioAmplitude ?? this.audioAmplitude,
      isMuted: isMuted ?? this.isMuted,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      lastTranscript:
          clearTranscript ? null : (lastTranscript ?? this.lastTranscript),
      lessonAutoCompleted: lessonAutoCompleted ?? this.lessonAutoCompleted,
    );
  }
}
