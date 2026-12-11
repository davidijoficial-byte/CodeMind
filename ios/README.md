# CodeMind iOS nativa

Esta carpeta contiene la aplicación iOS de CodeMind. La interfaz de edición y ejecución reutiliza temporalmente la versión web publicada en GitHub Pages dentro de WKWebView; el contenedor SwiftUI incorpora el puente para utilizar funciones nativas de iOS.

## IA local

- La integración utiliza Apple Foundation Models mediante Swift.
- La disponibilidad se comprueba en tiempo de ejecución con `SystemLanguageModel.default.availability`.
- Cuando Apple Intelligence y el modelo local están disponibles, las consultas se procesan en el iPhone y no requieren API key ni pago por consulta.
- La disponibilidad depende del dispositivo, la configuración, el idioma y la región admitidos por Apple.
- La comunicación con la web se realiza mediante el manejador WKWebView `codeMindAI`; la página recibe la respuesta mediante `window.receiveNativeAIResponse(...)`.
- Las propuestas de código se revisan antes de aplicarse; la IA no modifica el editor directamente.

## Compilación con Codemagic

El archivo `codemagic.yaml` de la raíz del repositorio configura el flujo `codemind-ios`:

1. Instala XcodeGen y genera `CodeMind.xcodeproj` desde `project.yml`.
2. Compila para dispositivo iOS con el SDK de iPhone y sin firma.
3. Empaqueta el producto en `build/CodeMind-unsigned.ipa`.
4. Publica la IPA y los registros como artefactos de la compilación.

En Codemagic hay que conectar este repositorio de GitHub, seleccionar el flujo **CodeMind iOS (IPA para SideStore)** y lanzar la compilación. La IPA no incluye certificado ni perfil de distribución: se importa en SideStore para que SideStore la firme con el Apple ID del usuario.

## Validación adicional

El workflow `.github/workflows/ios-build.yml` comprueba la compilación para simulador con Xcode 27. La compilación de simulador no produce una IPA instalable.

## Limitaciones actuales

- La aplicación carga la interfaz desde GitHub Pages, por lo que necesita conexión a Internet y no es todavía completamente autónoma.
- El editor y el runtime Python siguen siendo los componentes web; la migración a componentes iOS nativos queda para una fase posterior.
- `input()` utiliza un diálogo de entrada de la interfaz y un puente de mensajes con el Web Worker; el código Python no recibe acceso directo al DOM.
- El gestor web permite crear, cambiar, renombrar y eliminar proyectos y archivos. Los datos se guardan en el almacenamiento local de WKWebView.
- La IA nativa depende de la disponibilidad real de Foundation Models en el iPhone. Si Apple no ofrece el modelo en ese dispositivo o configuración, la aplicación debe mostrar que no está disponible.
- La compilación sin firma no instala por sí sola la app. SideStore realiza la firma personal en el dispositivo.
