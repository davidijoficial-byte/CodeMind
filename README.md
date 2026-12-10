# CodeMind

Primera versión web instalable de CodeMind, editor Python con estética negra y violeta.

## Funciones iniciales
- Editor con resaltado de sintaxis Python (CodeMirror 6).
- Autocompletado local de palabras clave, funciones integradas, módulos y estructuras habituales de Python.
- Asistente de IA local: en Safari utiliza WebLLM/WebGPU cuando es compatible; en la app iOS nativa se conecta al modelo de Apple mediante Foundation Models.
- Gestor local de proyectos y archivos Python: crear proyectos, crear archivos, cambiar entre ellos, renombrarlos y eliminarlos.
- Consola de salida y errores.
- Ejecución local con Pyodide en un Web Worker.
- Guardado automático de proyectos y archivos en el almacenamiento local del navegador.
- Abrir y guardar archivos `.py`.
- Diseño adaptable a iPhone.

## Probar
Publica el repositorio con GitHub Pages y abre la URL desde Safari. La primera carga necesita Internet para descargar CodeMirror y Pyodide. El código Python se ejecuta en el dispositivo y no se envía a un servicio remoto.

## Estado de las plataformas
La versión web sigue siendo el entorno de pruebas. Se ha iniciado una aplicación iOS nativa en `ios/`, con un puente para usar Foundation Models en el dispositivo. La compilación nativa todavía está en validación y no hay una IPA firmada lista para instalar. La ejecución de Python y las bibliotecas disponibles dependen de Pyodide/WebAssembly.

## Próximas fases
1. Mejorar la experiencia móvil del editor y gestión de proyectos.
2. Añadir autocompletado contextual sin IA.
3. Validar la integración nativa con Foundation Models y estudiar Core AI para modelos de código especializados.
4. Integrar los recursos web en el paquete iOS y preparar firma para generar una IPA instalable.

## Documentación

Consulta [la documentación del primer prototipo](docs/PROTOTIPO_1.md) para conocer su arquitectura, funciones, limitaciones, pruebas y siguientes fases.
