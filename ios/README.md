# CodeMind iOS nativa

Esta carpeta inicia la aplicación nativa para iPhone. La interfaz de edición y ejecución sigue reutilizando temporalmente la versión web publicada en GitHub Pages dentro de WKWebView; el contenedor nativo añade el puente necesario para integrar funciones propias de iOS.

## IA local

- La integración utiliza Apple Foundation Models mediante Swift.
- La disponibilidad se comprueba en tiempo de ejecución con `SystemLanguageModel.default.availability`.
- El modelo se ejecuta en el dispositivo y no necesita una API key ni cobra por consulta.
- La función solo está disponible cuando Apple Intelligence y el modelo local están disponibles en el dispositivo y región.
- La comunicación con la web se realiza mediante el manejador WKWebView `codeMindAI`; la página recibe la respuesta mediante `window.receiveNativeAIResponse(...)`.

## Construcción

El proyecto Xcode se genera desde `project.yml` con XcodeGen con Xcode 27. El workflow de GitHub Actions compila para el simulador iOS sin firma. Esta compilación sirve para validar el código, pero no genera una IPA instalable en un iPhone.

## Pendiente antes de distribuir

1. Conectar la interfaz web al puente nativo de IA.
2. Probar en un iPhone compatible con Apple Intelligence.
3. Integrar los recursos web en el paquete para reducir la dependencia de GitHub Pages y mejorar el uso sin conexión.
4. Configurar firma de desarrollo/distribución para generar una IPA instalable.
5. Evaluar la migración del editor y del runtime Python a componentes nativos.
