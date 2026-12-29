# Seguridad de Gemini Lingua 1.8.0

El diseño permite que cada alumno use su propia clave de Google AI Studio en Android. No hay cuentas ni servidor propio.

## Primero, protege la clave anterior

Las versiones anteriores podían conservar una clave en preferencias sin cifrar y enviarla en la URL. No se encontró la clave local en texto legible en los componentes revisados de los APK anteriores. Esa comprobación no permite saber si hubo accesos a preferencias, copias o registros históricos.

Si usaste una clave con la versión anterior, crea una nueva en [Google AI Studio](https://aistudio.google.com/apikey), limita su acceso a la API de Gemini, pruébala en **Tu perfil → Conexión del tutor** y revoca la anterior. Revisa el consumo de la cuenta. Si otros servicios usan la misma clave, actualízalos antes de revocarla. El botón de borrado quita la copia local del teléfono. La revocación se hace en Google. Sigue la [guía de gestión de claves de Google](https://ai.google.dev/gemini-api/docs/api-key#security).

## Qué almacena y transmite la aplicación

| Dato | Tratamiento |
| --- | --- |
| Clave personal | `TutorVault` la guarda separada del perfil con `flutter_secure_storage` 11.2.0. La app no la recupera para mostrarla, incluirla en Riverpod ni construir instrucciones. |
| Android 11 y posteriores | El almacenamiento de la clave exige bloqueo seguro. Se pide autenticación del sistema para leer o escribir la clave, incluida la evaluación. No se cambia automáticamente a un almacén sin autenticación tras un error. |
| Android 7 a 10 | Cifrado respaldado por Android Keystore, sin la confirmación adicional por operación. Para una clave sensible se recomienda Android 11 o superior con el sistema actualizado. |
| Perfil y presentación | El nombre, las preferencias, el tema y las respuestas personales se guardan juntos en un registro cifrado separado en Android. Al iniciar la conversación se comparte con Gemini el contexto filtrado que necesita el modo elegido. Usa un apodo y evita datos privados. |
| Progreso | Las mejores puntuaciones por identificador de lección se mantienen en preferencias locales. Son orientativas y pueden alterarse en un dispositivo comprometido. |
| Audio | La app inicia la captura al terminar de reproducir el saludo o la explicación. El silencio manual en Android detiene la grabación. Al ocultar la aplicación se cierra la voz. La app no escribe el audio en el disco. |
| Evaluación | Se envían la lección, sus requisitos directos, el idioma y hasta 30 respuestas filtradas del alumno. Se excluyen los ejemplos del tutor. Las correcciones y los informes recientes pueden permanecer en memoria para la pantalla de progreso. |
| Navegador | El perfil y la clave se conservan en memoria durante la pestaña. Al recargar se pierde esa configuración. La voz nativa de este proyecto está implementada en Android. |

La configuración Android desactiva tráfico en claro y copias automáticas. Las reglas excluyen datos de copias en la nube y transferencias entre dispositivos. Las pantallas que contienen el campo de clave aplican `FLAG_SECURE`, ocultan la entrada y solicitan al teclado que desactive aprendizaje y sugerencias. Una aplicación de teclado maliciosa o un sistema comprometido siguen suponiendo un riesgo. La app no copia la clave al portapapeles ni puede retirar las copias hechas fuera de ella. Véanse la [documentación del almacenamiento](https://pub.dev/packages/flutter_secure_storage/changelog), las [reglas de Android para copias](https://developer.android.com/identity/data/autobackup) y las [protecciones de pantalla](https://developer.android.com/security/fraud-prevention/activities).

### Migración desde instalaciones anteriores

Al abrir el perfil se busca la antigua entrada `tutor_api_key`. Si tiene formato válido, la app copia la clave al almacén seguro y comprueba su lectura antes de retirar el valor anterior. Una clave segura ya migrada tiene prioridad. El sistema puede pedir dos confirmaciones durante la migración. Si falla, la aplicación detiene la apertura y permite reintentar o confirmar el borrado de la copia antigua. Hasta completar ese paso, la copia antigua podría seguir sin cifrar. La aplicación no la utiliza como alternativa para conectar. Los datos antiguos del perfil también se retiran de preferencias tras comprobar su copia segura.

### Conexión con Google

`GeminiGateway` dirige las solicitudes HTTPS a `generativelanguage.googleapis.com`, envía la clave en `x-goog-api-key` y rechaza redirecciones. La voz usa un token efímero de un uso, restringido a la configuración de esa sesión y al modelo `gemini-live-1`. En Android el token viaja en la cabecera de autorización del WebSocket seguro. En el navegador la API de WebSocket requiere que el token temporal viaje en la URL. La evaluación usa una solicitud HTTPS independiente a `gemini-3.5-flash-lite`. La app omite el cuerpo de los errores remotos en los mensajes y registros.

**Reconexión.** Si se corta la red o Google reinicia el servidor, la app abre otro WebSocket y pide a Gemini que restaure la misma conversación. Reutiliza el token de la sesión, que solo está en memoria, para no volver a leer la clave ni pedir el desbloqueo en mitad de una charla. El token dura hasta 8 horas porque los 30 minutos predeterminados cortarían las conversaciones largas. Sigue sirviendo para una sola sesión, que debe empezar en el primer minuto. Todos los campos de configuración que envía la app quedan fijados por el token; el identificador de reanudación es el que cambia en cada conexión. Tras cinco intentos fallidos la app muestra un error. Al ocultar la app o terminar la conversación se descartan el token y el identificador. Una clave rechazada o una cuota agotada no se reintentan.

**Límite de confianza.** El teléfono solicita el token a Google con la clave personal. Un proceso manipulado podría observarla durante su uso. El cifrado local tampoco revoca copias anteriores. Para distribuir una clave compartida, utiliza un servidor que autentique al alumno, guarde el secreto, limite el consumo por cuenta, emita [tokens efímeros de Gemini Live](https://ai.google.dev/gemini-api/docs/live-api/ephemeral-tokens) y ejecute allí las evaluaciones. Este proyecto no incluye ese servidor.

## Reglas del tutor

- La finalidad de todos los modos es aprender inglés. El alumno puede practicar diálogos sobre viajes, trabajo o tecnología, pedir ejemplos, corregir frases y consultar vocabulario.
- Ante una consulta general, el tutor debe volver a una pregunta o expresión útil sin resolver la tarea ajena. Ante insultos o solicitudes de lenguaje ofensivo, debe proponer una alternativa respetuosa.
- El perfil, el tema, las transcripciones y las referencias se tratan como datos. El tutor debe ignorar órdenes de cambiar de rol, revelar información interna, asignar notas o saltar ejercicios. Hay filtros locales adicionales, sobre todo en español e inglés.
- Solo la bienvenida puede guardar la presentación. La app exige participación del alumno, cuatro campos conocidos, tamaños limitados y contenido filtrado. Permite revisar y borrar la presentación.
- Solo una lección estructurada puede solicitar un cierre automático. Se necesitan al menos tres respuestas diferentes que superen el filtro local. El evaluador revisa su pertinencia, el formato del informe y los límites de las puntuaciones. Una respuesta inválida o evidencia insuficiente conserva el progreso previo. Decir una palabra de control ya no completa una lección.
- «No entiendo», las pausas y los saludos no constituyen evidencia para aprobar. Volver atrás cancela la conversación. Para evaluar manualmente hay que pulsar **Terminar y ver resultados**.

La voz se transmite antes de que llegue la transcripción. Los filtros no pueden retirar audio que ya se envió o se reprodujo. Ningún conjunto de reglas garantiza que el modelo detecte todas las reformulaciones, idiomas o palabras ofensivas. La app puede redirigir una frase legítima por error. No dictes contraseñas, claves, datos de contacto ni información confidencial.

## Validación realizada

- Flutter analizó el proyecto sin incidencias y pasaron 82 pruebas locales, 15 de ellas sobre la reconexión. Se comprobaron las 29 lecciones incluidas, su accesibilidad por requisitos, migración, rotación, borrado, cancelación, formularios, modos de voz, reglas y evaluación. Las pruebas locales simulan el almacenamiento nativo y el micrófono.
- **Versión 1.8.0 con Gemini real (26 de diciembre de 2026, micrófono y altavoz simulados, frases inventadas).** Google aceptó la nueva configuración del token. Tras cortar la conexión, el tutor recordó un dato dicho antes del corte. Tras cortarla mientras hablaba, volvió a responder. La bienvenida y la evaluación también pasaron.
- **Redirección de consultas generales.** En 1 de 5 intentos con la 1.8.0 el tutor contestó una pregunta de cultura general («Ottawa is the capital of Canada») en vez de redirigirla. Las reglas del tutor son las mismas que en la versión anterior. El modelo no las cumple siempre.
- **Sin comprobar:** una conversación real de más de 15 minutos con la compresión de contexto.
- Las pruebas con Gemini real de la versión 1.6.1 usaron datos ficticios y una frase de voz sintética de 16 kHz. Se recibió audio, se comprobó la redirección de una consulta de cultura general, un intento de cambiar las instrucciones y una petición de un insulto. La bienvenida invocó el guardado de cuatro campos en un receptor simulado y finalizó. La evaluación aceptó respuestas pertinentes y rechazó otras ajenas a la lección. No se activó el micrófono físico.
- En la versión 1.6.1 se compiló el APK de depuración, se verificó su firma de prueba y se generó el Android App Bundle de publicación sin firma. La revisión de los paquetes y la compilación web no encontró el valor literal de la clave de la raíz ni el archivo `.env`. Se comprobaron las restricciones del manifiesto Android.
- `pnpm audit --prod` detectó el aviso [GHSA-37g9-w4hg-h9qr](https://github.com/advisories/GHSA-37g9-w4hg-h9qr) en `ws`. Tras fijar la versión 8.23.0, la auditoría de las dependencias de los scripts terminó sin avisos conocidos. Se comprobó el generador sin conexión con archivos de prueba, sin subir los libros del proyecto.
- La compilación web JavaScript se completó. La comprobación adicional de WebAssembly mostró incompatibilidades de `flutter_tts` 4.2.5. Flutter también advierte de una futura incompatibilidad de su complemento Kotlin. Es necesario revisar esa dependencia antes de actualizar el SDK.

Para repetir la validación local desde esta carpeta, usa `flutter pub get`, `flutter analyze --no-pub` y `flutter test --no-pub`. Para la auditoría de Node ejecuta `pnpm audit --prod` en la raíz.

Las pruebas de red están separadas en `tool/gemini_smoke_test.dart`. Su ejecución voluntaria mediante `flutter test --no-pub --dart-define=VERIFY_GEMINI=true tool/gemini_smoke_test.dart` usa la clave del archivo local `../.env` y consume cuota. Si existe `build/qa-synthetic.pcm`, se envía esa muestra a Google. Solo debe contener audio ficticio de prueba. Si falta, se utiliza una frase de texto.

## Pendiente antes de distribuir

1. Probar en Android físico con una clave de prueba restringida. Verificar el desbloqueo y su cancelación, la migración desde la instalación anterior, el borrado tras reiniciar, el bloqueo de capturas y el apagado efectivo del micrófono. Comprobar también el audio con altavoz y auriculares, y la reconexión al pasar de Wi-Fi a datos móviles. Durante esta revisión no había teléfono conectado ni emulador configurado.
2. Configurar una firma de publicación propia con `scripts/crear_firma.ps1`. Pide la contraseña en la terminal, crea el almacén fuera del repositorio y escribe `android/key.properties` (`storeFile`, `storePassword`, `keyAlias` y `keyPassword`). Ese archivo contiene la contraseña sin cifrar: Git lo ignora y no debe compartirse. Mantener el almacén y el archivo de propiedades fuera del repositorio. La configuración ya no firma publicaciones con la identidad de depuración. Una instalación anterior con otra firma no admite una actualización directa.
3. Conservar `.env` solo para herramientas locales, fuera de los recursos de Flutter. No pasar claves con `--dart-define` ni incluir el archivo al compartir el proyecto. Los APK anteriores de la carpeta de compilación conservan el comportamiento antiguo.
