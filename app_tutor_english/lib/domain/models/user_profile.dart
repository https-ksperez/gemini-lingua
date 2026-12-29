/// Learning preferences only. Authentication is isolated in TutorVault.
class UserProfile {
  final double speechSpeed;
  final String nativeLanguage;
  final Map<String, String> learnerMemory;
  final String conversationTopic;
  bool get hasIntroduction => learnerMemory.length == 4;
  final List<String> interests;
  final String selectedVoice; // 'Aoede' (Female) or 'Puck' (Male)
  final String startingLevel; // 'A1' (Nivel Esencial)
  final bool isOnboarded;
  final bool hasCompletedWelcome;
  final String username; // Student's name — passed to the AI tutor
  final bool hasDoneAppTour; // Whether the guided first-use tour has been shown

  const UserProfile({
    this.speechSpeed = 0.85,
    this.nativeLanguage = 'Español',
    this.learnerMemory = const {},
    this.conversationTopic = 'Conversación abierta',
    this.interests = const ['Tecnología & IA', 'Viajes & Cultura'],
    this.selectedVoice = 'Aoede',
    this.startingLevel = 'A1',
    this.isOnboarded = false,
    this.hasCompletedWelcome = false,
    this.username = '',
    this.hasDoneAppTour = false,
  });

  UserProfile copyWith({
    double? speechSpeed,
    String? nativeLanguage,
    Map<String, String>? learnerMemory,
    String? conversationTopic,
    List<String>? interests,
    String? selectedVoice,
    String? startingLevel,
    bool? isOnboarded,
    bool? hasCompletedWelcome,
    String? username,
    bool? hasDoneAppTour,
  }) {
    return UserProfile(
      speechSpeed: speechSpeed ?? this.speechSpeed,
      nativeLanguage: nativeLanguage ?? this.nativeLanguage,
      learnerMemory: learnerMemory ?? this.learnerMemory,
      conversationTopic: conversationTopic ?? this.conversationTopic,
      interests: interests ?? this.interests,
      selectedVoice: selectedVoice ?? this.selectedVoice,
      startingLevel: startingLevel ?? this.startingLevel,
      isOnboarded: isOnboarded ?? this.isOnboarded,
      hasCompletedWelcome: hasCompletedWelcome ?? this.hasCompletedWelcome,
      username: username ?? this.username,
      hasDoneAppTour: hasDoneAppTour ?? this.hasDoneAppTour,
    );
  }
}
