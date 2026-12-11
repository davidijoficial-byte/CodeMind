# CodeMind

Editor de Python con estética negra y violeta. La versión web es el entorno de pruebas; el objetivo de producto es una aplicación para iOS.

## Funciones
- Editor Python con resaltado de sintaxis mediante CodeMirror 6.
- Autocompletado local de palabras clave, funciones integradas, módulos y estructuras habituales.
- Asistente de IA: WebLLM/WebGPU en Safari compatible y puente a Foundation Models en la app iOS nativa.
- Gestor local de proyectos y archivos Python: crear, cambiar, renombrar y eliminar proyectos y archivos.
- Consola de salida y errores, con entrada interactiva mediante `input()` (transformación a ejecución asíncrona para mantener el motor aislado en un Web Worker).
- Ejecución local con Pyodide en un Web Worker, sin exponer `window` ni `document` al código Python.
- Guardado automático en el almacenamiento local del navegador.
- Abrir y guardar archivos `.py`.
- Diseño adaptable a iPhone.

## Probar la versión web
Abre [CodeMind Web](https://davidijoficial-byte.github.io/CodeMind/) desde Safari. La primera carga necesita Internet para descargar CodeMirror y Pyodide. El código Python se ejecuta en el dispositivo y no se envía a un servicio remoto.

## Aplicación iOS
La base nativa SwiftUI está en `ios/`. Actualmente aloja la interfaz web en WKWebView y conecta el asistente con Apple Foundation Models cuando el modelo local está disponible en el dispositivo.

- El editor y el runtime Python todavía son componentes web.
- La interfaz se carga desde GitHub Pages, por lo que la app necesita Internet y aún no es autónoma sin conexión.
- Foundation Models depende de la compatibilidad y disponibilidad que determine Apple.
- La IA local no requiere una API key ni cobra por consulta cuando el modelo está disponible.

## Compilar para iPhone

Hay dos opciones preparadas:

1. **Codemagic:** el archivo `codemagic.yaml` de la raíz crea una IPA sin firma llamada `CodeMind-unsigned.ipa`, lista para importarla en SideStore.
2. **GitHub Actions:** el workflow [Build CodeMind iOS](https://github.com/davidijoficial-byte/CodeMind/actions/workflows/ios-build.yml) compila la app para iPhone y simulador y publica la IPA sin firma como artefacto.

La IPA se genera sin certificado ni perfil de distribución. SideStore debe importarla y firmarla en el iPhone con el Apple ID del usuario. La compilación debe completarse y validarse en Codemagic antes de considerar la IPA lista para instalar. La app carga la interfaz desde GitHub Pages, así que los cambios web también necesitan publicarse allí.

## Documentación
- [Configuración y estado de la app iOS](ios/README.md)
- [Arquitectura del primer prototipo web](docs/PROTOTIPO_1.md)
