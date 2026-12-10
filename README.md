# CodeMind

Primera versión web instalable de CodeMind, editor Python con estética negra y violeta.

## Funciones iniciales
- Editor con resaltado de sintaxis Python (CodeMirror 6).
- Autocompletado local de palabras clave, funciones integradas, módulos y estructuras habituales de Python.
- Gestor local de proyectos y archivos Python: crear proyectos, crear archivos, cambiar entre ellos, renombrarlos y eliminarlos.
- Consola de salida y errores.
- Ejecución local con Pyodide en un Web Worker.
- Guardado automático de proyectos y archivos en el almacenamiento local del navegador.
- Abrir y guardar archivos `.py`.
- Diseño adaptable a iPhone.

## Probar
Publica el repositorio con GitHub Pages y abre la URL desde Safari. La primera carga necesita Internet para descargar CodeMirror y Pyodide. El código Python se ejecuta en el dispositivo y no se envía a un servicio remoto.

## Limitaciones de esta fase
Es un prototipo web, no una app nativa todavía. No incluye aún IA local, depuración avanzada ni todos los paquetes de CPython. La ejecución de Python y las bibliotecas disponibles dependen de Pyodide/WebAssembly.

## Próximas fases
1. Mejorar la experiencia móvil del editor y gestión de proyectos.
2. Añadir autocompletado contextual sin IA.
3. Evaluar e integrar un modelo de código local compatible con iOS.
4. Empaquetar como app iOS nativa cuando la base esté validada.

## Documentación

Consulta [la documentación del primer prototipo](docs/PROTOTIPO_1.md) para conocer su arquitectura, funciones, limitaciones, pruebas y siguientes fases.
