class LearningTip {
  final String english;
  final Map<String, String> translations;
  const LearningTip(this.english, this.translations);
  String translation(String language) {
    for (final entry in translations.entries) {
      if (language.startsWith(entry.key)) return entry.value;
    }
    return english;
  }

  static const all = [
    LearningTip('Small steps every day make a big difference.', {
      'Español': 'Los pequeños pasos de cada día marcan una gran diferencia.',
      'Português': 'Pequenos passos todos os dias fazem uma grande diferença.',
      'Français': 'De petits pas chaque jour font une grande différence.',
      'Deutsch': 'Kleine Schritte jeden Tag machen einen großen Unterschied.',
      'Italiano': 'Piccoli passi ogni giorno fanno una grande differenza.',
    }),
    LearningTip('Mistakes are part of learning. Keep speaking!', {
      'Español': 'Equivocarse es parte de aprender. ¡Sigue hablando!',
      'Português': 'Errar faz parte de aprender. Continue falando!',
      'Français':
          'Les erreurs font partie de l’apprentissage. Continue à parler !',
      'Deutsch': 'Fehler gehören zum Lernen. Sprich weiter!',
      'Italiano':
          'Gli errori fanno parte dell’apprendimento. Continua a parlare!',
    }),
    LearningTip('Speak slowly. Clear is better than fast.', {
      'Español': 'Habla despacio. La claridad importa más que la rapidez.',
      'Português': 'Fale devagar. A clareza importa mais do que a rapidez.',
      'Français': 'Parle lentement. La clarté compte plus que la vitesse.',
      'Deutsch': 'Sprich langsam. Klarheit ist wichtiger als Tempo.',
      'Italiano': 'Parla lentamente. La chiarezza conta più della velocità.',
    }),
    LearningTip('Learn a phrase, then use it in your own story.', {
      'Español': 'Aprende una frase y úsala en tu propia historia.',
      'Português': 'Aprenda uma frase e use-a na sua própria história.',
      'Français':
          'Apprends une phrase, puis utilise-la dans ta propre histoire.',
      'Deutsch':
          'Lerne einen Satz und verwende ihn in deiner eigenen Geschichte.',
      'Italiano': 'Impara una frase, poi usala nella tua storia.',
    }),
    LearningTip("Ask questions. Curiosity helps you learn.", {
      "Español": "Haz preguntas. La curiosidad te ayuda a aprender.",
      "Português": "Faça perguntas. A curiosidade ajuda você a aprender.",
      "Français": "Pose des questions. La curiosité aide à apprendre.",
      "Deutsch": "Stelle Fragen. Neugier hilft dir beim Lernen.",
      "Italiano": "Fai domande. La curiosità ti aiuta a imparare."
    }),
    LearningTip("Describe one thing you can see around you.", {
      "Español": "Describe algo que puedas ver a tu alrededor.",
      "Português": "Descreva algo que você pode ver ao seu redor.",
      "Français": "Décris une chose que tu vois autour de toi.",
      "Deutsch": "Beschreibe etwas, das du um dich herum siehst.",
      "Italiano": "Descrivi qualcosa che vedi intorno a te."
    }),
    LearningTip("A new word becomes familiar when you use it.", {
      "Español": "Una palabra nueva se vuelve familiar cuando la usas.",
      "Português": "Uma palavra nova se torna familiar quando você a usa.",
      "Français": "Un nouveau mot devient familier quand tu l’utilises.",
      "Deutsch": "Ein neues Wort wird vertraut, wenn du es benutzt.",
      "Italiano": "Una parola nuova diventa familiare quando la usi."
    }),
    LearningTip("You can say: Could you repeat that, please?", {
      "Español": "Puedes decir: ¿Podrías repetir eso, por favor?",
      "Português": "Você pode dizer: Poderia repetir isso, por favor?",
      "Français": "Tu peux dire : Pourriez-vous répéter, s’il vous plaît ?",
      "Deutsch": "Du kannst sagen: Könnten Sie das bitte wiederholen?",
      "Italiano": "Puoi dire: Potresti ripeterlo, per favore?"
    }),
    LearningTip("Practice a little today. Return tomorrow.", {
      "Español": "Practica un poco hoy. Vuelve mañana.",
      "Português": "Pratique um pouco hoje. Volte amanhã.",
      "Français": "Pratique un peu aujourd’hui. Reviens demain.",
      "Deutsch": "Übe heute ein wenig. Komm morgen wieder.",
      "Italiano": "Esercitati un po’ oggi. Torna domani."
    }),
    LearningTip("Listen for meaning, not just individual words.", {
      "Español": "Escucha el significado, no solo palabras sueltas.",
      "Português": "Ouça o significado, não apenas palavras isoladas.",
      "Français": "Écoute le sens, pas seulement les mots isolés.",
      "Deutsch": "Achte auf die Bedeutung, nicht nur auf einzelne Wörter.",
      "Italiano": "Ascolta il significato, non solo le singole parole."
    }),
    LearningTip("Tell a short story about your day.", {
      "Español": "Cuenta una historia corta sobre tu día.",
      "Português": "Conte uma história curta sobre seu dia.",
      "Français": "Raconte une petite histoire sur ta journée.",
      "Deutsch": "Erzähle eine kurze Geschichte über deinen Tag.",
      "Italiano": "Racconta una breve storia sulla tua giornata."
    }),
    LearningTip("Celebrate the sentences you can say now.", {
      "Español": "Celebra las frases que ya puedes decir.",
      "Português": "Celebre as frases que você já consegue dizer.",
      "Français": "Célèbre les phrases que tu sais déjà dire.",
      "Deutsch": "Freue dich über die Sätze, die du schon sagen kannst.",
      "Italiano": "Festeggia le frasi che sai già dire."
    }),
  ];
}
