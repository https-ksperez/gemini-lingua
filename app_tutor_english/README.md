# English Voice Tutor Live (GDG Edition)
**Mobile Stack:** Flutter (Dart) — Clean Architecture & Riverpod  
**AI Live Engine:** Gemini Live API (`gemini-live-1`) & Gemini 3.5 Flash-Lite

Consulta [Seguridad, privacidad y pruebas](SEGURIDAD.md) para la migración de claves, los límites del tutor y la firma de Android.
**Design System:** Google Design System (Material 3 / GDG Brand) + UX/UI Max  

---

## 🎨 Google / GDG Visual Design System
* **Google Blue (`#4285F4`)**: Primary actions, interactive buttons, and active status.
* **Google Green (`#34A853`)**: Pronunciation milestones, curriculum completion, and connected voice state.
* **Google Yellow (`#FBBC05`)**: Target vocabulary pills and pedagogical alerts.
* **Google Red (`#EA4335`)**: Recasting highlights and session disconnect.
* **Surfaces**: Light (`#F8F9FA`) and Dark (`#121212` / `#1E1E1E`).
* **Typography**: Plus Jakarta Sans / Inter via `google_fonts`.

---

## 🏗️ Clean Architecture Organization

```
lib/
├── main.dart                          # App entry point with ProviderScope & GDGTheme
├── core/
│   ├── constants/app_constants.dart   # Audio sample rates (16kHz/24kHz), prompts
│   └── theme/
│       ├── gdg_colors.dart            # Official GDG brand palette tokens
│       └── gdg_theme.dart             # Material 3 light/dark ThemeData
├── domain/
│   ├── models/
│   │   ├── curriculum_node.dart       # CEFR node with grammar, vocabulary & prompts
│   │   ├── recast_feedback.dart       # Real-time pedagogical recast model
│   │   └── tutor_session_state.dart   # Voice session states (listening, speaking)
│   └── repositories/
│       └── curriculum_repository.dart # Abstract repository contract
├── data/
│   ├── repositories/
│   │   └── local_curriculum_repository.dart # Loads curriculum_graph.json from assets
│   └── services/
│       └── gemini_live_audio_service.dart   # Bidirectional Live WebSockets audio engine
└── presentation/
    ├── providers/
    │   ├── curriculum_provider.dart   # Riverpod providers for CEFR graph
    │   └── live_tutor_provider.dart   # StateNotifier for live voice session
    ├── widgets/
    │   ├── reactive_audio_waveform.dart # Radial 4-color animated audio visualizer
    │   ├── floating_recast_card.dart    # Glassmorphic floating recast card
    │   ├── google_pill_button.dart      # Pill buttons with haptic feedback
    │   └── curriculum_node_tile.dart    # CEFR roadmap node tile
    └── screens/
        ├── main_navigation_screen.dart  # Material 3 NavigationBar shell
        ├── live_tutor_screen.dart       # Primary voice dialogue screen
        ├── curriculum_graph_screen.dart # Interactive CEFR learning roadmap
        └── review_screen.dart           # Recasting corrections & metrics log
```

---

## 🚀 How to Run the App

1. Ensure Flutter SDK is installed and on your system `PATH`.
2. Inside `app_tutor_english/`:
   ```bash
   flutter pub get
   flutter run
   ```
3. To regenerate or update the offline curriculum graph from customized documents at build time using `pnpm`:
   ```bash
   pnpm run generate:graph
   ```

## Mejoras de conversación y personalización

- Android captura PCM de 16 kHz en bloques de 32 ms. La app espera a que termine la reproducción antes de aceptar la siguiente respuesta.
- La captura comienza después del saludo o de la explicación inicial. La app espera dos segundos de silencio para cerrar el turno. Al silenciar en Android, detiene la captura. Al ocultar la app, cierra la sesión de voz.
- Si se corta la conexión, la app recupera la misma conversación. Muestra «Recuperando la conversación…» y reintenta hasta cinco veces. La compresión de contexto permite superar los 15 minutos por sesión.
- El idioma nativo se envía al tutor para instrucciones y explicaciones. El idioma de práctica sigue siendo inglés.
- En **Conversar** se puede elegir un tema o escribir uno propio. **Mi presentación** permite hablar o escribir cuatro respuestas, revisarlas y guardarlas. Las respuestas se almacenan localmente y se incluyen como contexto en las siguientes sesiones; pueden editarse o borrarse.
- La ruta muestra progreso por nivel y conserva las mejores puntuaciones entre reinicios. Una evaluación fallida no aprueba ni desbloquea lecciones.
- Usa **Cómo obtener mi clave** durante el inicio o en **Tu perfil → Conexión del tutor**. La guía abre Google AI Studio y explica cómo guardar la clave de tu propia cuenta. La migración de una clave antigua requiere confirmar el almacenamiento seguro. Si se usó una versión que la almacenaba sin cifrar, conviene rotarla en Google AI Studio.

### Validación

Desde la carpeta Flutter:

    flutter test --no-pub
    flutter analyze --no-pub
    flutter build apk --debug --no-pub
    flutter build appbundle --release --no-pub
    flutter build web --release --no-pub

Las pruebas cubren la reconexión, el idioma y contexto enviados en la conexión Live, silencio real, drenaje de reproducción, callbacks de sesiones cerradas, memoria, progreso, evaluación sin conexión, cuatro preguntas y vistas entre 320 y 1280 px. Las capturas opcionales se generan en build/qa con flutter test --dart-define=CAPTURE_QA=true (la tipografía de captura usa Segoe UI en Windows).

El modelo de evaluación es configurable con --dart-define=GEMINI_REST_MODEL=... El valor por defecto sigue el [reemplazo oficial de Gemini 2.0 Flash](https://ai.google.dev/gemini-api/docs/deprecations). La configuración de detección de voz sigue la [referencia Live API](https://ai.google.dev/api/live).

Para medir la mejora real, usa el APK **release** en un teléfono físico y compara frases cortas y largas en la misma red, midiendo desde el final de tu voz hasta el primer audio del tutor. Comprueba también pausas naturales, altavoz/auriculares y silencio. Las pruebas de software no garantizan por sí solas una latencia de un segundo; influyen la red, el dispositivo y Gemini. La voz nativa implementada es Android; en otras plataformas se puede usar la versión web.
