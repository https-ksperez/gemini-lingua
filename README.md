# Gemini Lingua: aprende inglés conversando

**Gemini Lingua** es una app gratuita y de código abierto para **aprender inglés** practicando por voz, en Android. Conversas con un tutor de inteligencia artificial, sigues lecciones de A1 a C1 y recibes correcciones en tu idioma.

> **Aviso:** este es un proyecto comunitario independiente. **No es un producto de Google** ni de Google Developer Groups, y no cuenta con su patrocinio ni respaldo. Funciona con la API de Gemini usando tu propia clave. Google y Gemini son marcas de Google LLC.

## Cómo funciona

### Una lección, paso a paso

```mermaid
flowchart TD
    A["Eliges una lección"] --> B["La app toma esa lección<br/>y sus requisitos previos"]
    B --> C["El tutor explica el tema"]
    C --> D["Eliges en qué idioma seguir"]
    D --> E["Practicas hablando<br/>y recibes correcciones"]
    E --> F["Evaluación de tus respuestas"]
    F --> G["Tu progreso se guarda en el teléfono"]
    G --> A
```

### Arquitectura

```mermaid
flowchart LR
    subgraph Telefono["Tu teléfono"]
        UI["Pantallas<br/>(Flutter + Riverpod)"]
        TEMARIO[("Temario<br/>curriculum_graph.json")]
        VOZ["Servicio de voz"]
        AUDIO["Micrófono y altavoz<br/>(Android)"]
        CLAVE[("Tu clave<br/>cifrada")]
        EVAL["Servicio de evaluación"]
    end
    subgraph Google["API de Gemini"]
        TOKEN["Token temporal"]
        LIVE["Gemini Live<br/>(conversación)"]
        REST["Gemini Flash-Lite<br/>(evaluación)"]
    end
    UI --> VOZ
    UI --> EVAL
    TEMARIO --> VOZ
    TEMARIO --> EVAL
    AUDIO <--> VOZ
    CLAVE --> VOZ
    CLAVE --> EVAL
    VOZ -- "1. pide un token con tu clave" --> TOKEN
    VOZ <-- "2. audio en vivo con el token" --> LIVE
    EVAL -- "respuestas escritas y lección" --> REST
```

No hay servidor propio: tu teléfono habla directamente con Google. El **mini RAG** consiste en enviar a Gemini solo la lección elegida y sus requisitos previos. Si la conexión se corta, la app intenta recuperar la misma conversación.

## Cómo conseguirla

**Todavía no hay un APK publicado.** Se publicará en Google Play más adelante. Mientras tanto puedes compilar la app desde el código.

Necesitas [Flutter](https://docs.flutter.dev/get-started/install) (probado con 3.47), el SDK de Android, JDK 17 o posterior y un teléfono con Android 7 o posterior conectado por USB.

```bash
git clone <dirección de este repositorio>
cd <carpeta clonada>/app_tutor_english
flutter pub get
flutter run
```

En Windows, el primer `flutter pub get` puede detenerse pidiendo el «Modo de desarrollador». Actívalo en los ajustes de Windows o vuelve a ejecutar el comando.

Para generar un APK firmado necesitas tu propia firma: consulta `scripts/crear_firma.ps1`.

## Antes de usarla

- **Necesitas tu propia clave de Gemini.** La app te guía para crearla en [Google AI Studio](https://aistudio.google.com/api-keys) y la guarda cifrada en tu teléfono. El consumo cuenta para tu cuota, y puede generar cargos si tu proyecto tiene facturación activa.
- **Debes tener 18 años o más.** Lo exigen las [condiciones de la API de Gemini](https://aistudio.google.com/docs/terms).
- **Tu voz se envía a Google.** Con el nivel gratuito, Google puede usar las conversaciones para mejorar sus productos y sus revisores pueden leerlas. No compartas datos personales, confidenciales ni contraseñas.
- **Europa.** Las condiciones piden usar el nivel de pago para ofrecer apps en el Espacio Económico Europeo, Suiza y el Reino Unido.
- **Android 11 o posterior** pide tu PIN o huella al iniciar cada conversación, y necesita un bloqueo de pantalla para guardar la clave.

Más detalles en [Seguridad, privacidad y pruebas](app_tutor_english/SEGURIDAD.md). El archivo `.env` de la raíz es solo para herramientas locales. Nunca lo subas ni lo empaquetes en Flutter.

An intelligent, real-time voice tutor for English learners in tech, following the **Google Developer Groups (GDG) Brand** & **Material 3 Design System**, powered by **Gemini Live API** and **Offline Build-Time RAG**.

---

## 🌟 Key Highlights

* **Offline Build-Time RAG (Node.js + `pnpm`)**:
  - Automatically compiles an interconnected pedagogical curriculum graph (CEFR A1 to B2) using `@google/genai` (targeting `gemini-3.8-flash` / `gemini-3.7-flash` / `gemini-2.5-flash`).
  - Optionally ingests your own documents from `assets/books/` via Gemini File API (`ai.files.upload`). The folder ships empty and is ignored by Git.
  - Attempts to delete uploaded files in a cleanup handler. Check cleanup warnings after a failed run.
  - Exports strict JSON schema to `assets/data/curriculum_graph.json` and synchronizes with the Flutter app.
  - Zero run-time document processing overhead for mobile end-users.

* **Clean Architecture Mobile Client (Flutter + Dart + Riverpod)**:
  - **Native Audio Streaming**: 16-bit PCM (16 kHz input, 24 kHz output) over WSS with `gemini-live-1` and one-use session tokens.
  - **Automatic Reconnection**: Restores the same conversation after a network drop or a planned server restart.
  - **Pedagogical Recasting**: Gently models correct pronunciation and grammar naturally within the conversational flow instead of interrupting the learner.
  - **Google Design System (Material 3)**:
    - Official 4-color palette: Blue (`#4285F4`), Green (`#34A853`), Yellow (`#FBBC05`), Red (`#EA4335`).
    - Reactive radial audio visualizer with animated Google gradient and frequency bars.
    - Subtle glassmorphic floating recasting cards.
    - Pill buttons with haptic microinteractions (`GooglePillButton`).
    - Full light and dark theme support via `Plus Jakarta Sans`.

---

## 📁 Project Structure

```
App-tutor-english-google/
├── .npmrc                         # Configured with node-linker=hoisted for pnpm
├── package.json                   # Root build-time tooling strictly managed with pnpm
├── .env.example                   # Environment variable template for GEMINI_API_KEY
├── assets/
│   ├── books/                     # Your own reference documents (empty, ignored by Git)
│   └── data/
│       └── curriculum_graph.json  # Precompiled CEFR curriculum knowledge graph
├── scripts/
│   └── generate_graph.mjs         # Build-time RAG generator script with File API
└── app_tutor_english/             # Clean Architecture Flutter Mobile Application
    ├── pubspec.yaml               # Riverpod, Google Fonts, WebSockets, Animate
    ├── assets/data/               # Synchronized curriculum graph asset
    └── lib/
        ├── main.dart              # App entry point with ProviderScope & GDGTheme
        ├── core/                  # Design tokens, theme, and constants
        ├── domain/                # Entities, models, and repository contracts
        ├── data/                  # Local asset repository & Gemini Live WebSocket service
        └── presentation/          # Riverpod providers, UI widgets, and screens
```

---

## 🛠️ Build-Time Commands (Strictly `pnpm`)

1. **Install Build Tooling**:
   ```bash
   pnpm install
   ```

2. **Generate / Recompile Curriculum Graph**:
   ```bash
   pnpm run generate:graph
   ```

---

## 📱 Mobile Execution (Flutter)

1. Navigate to the mobile app directory:
   ```bash
   cd app_tutor_english
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run on your connected device or emulator:
   ```bash
   flutter run
   ```

---

## 📄 Licencia

Código y contenido propio bajo [Apache License 2.0](LICENSE). Consulta también [NOTICE](NOTICE). La licencia no concede derechos sobre las marcas de Google, Gemini o Google Developer Groups.
