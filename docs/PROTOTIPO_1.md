# CodeMind — documentación del primer prototipo

**Estado:** prototipo web inicial  
**Plataforma de prueba:** Safari en iPhone y navegadores modernos  
**Objetivo de esta fase:** validar la edición y ejecución de Python en el propio dispositivo antes de construir la aplicación iOS nativa.

## 1. Qué es CodeMind

CodeMind es un entorno de programación Python pensado para utilizarse desde el iPhone. La identidad visual acordada utiliza un fondo negro, paneles morados y texto de código violeta claro. El prototipo actual es una aplicación web instalable (PWA); todavía no es una aplicación iOS nativa.

## 2. Funciones implementadas

- **Editor Python:** CodeMirror 6, con resaltado de sintaxis.
- **Colores:** palabras clave, cadenas, números, comentarios, funciones y clases con tonos violetas.
- **Ejecución:** Pyodide 0.27.7 ejecuta Python mediante WebAssembly.
- **Aislamiento de ejecución:** el motor Python se carga en un Web Worker para no bloquear la interfaz mientras se ejecuta el código.
- **Consola:** muestra la salida estándar, errores y el estado del motor.
- **Controles:** Ejecutar, Detener, Nuevo, Abrir archivo y Guardar.
- **Archivos:** permite abrir archivos `.py` y guardar el contenido del editor como archivo Python.
- **Guardado de borrador:** el contenido del editor se conserva en `localStorage` del navegador.
- **Instalación web:** incluye manifiesto PWA y un service worker para almacenar los recursos básicos de la aplicación.
- **Diseño adaptable:** interfaz preparada para pantallas pequeñas y grandes.

## 3. Estructura del repositorio

| Archivo | Responsabilidad |
|---|---|
| `index.html` | Interfaz, editor CodeMirror, controles y consola. |
| `py-worker.js` | Carga Pyodide y ejecuta el código Python fuera del hilo principal. |
| `manifest.webmanifest` | Nombre, aspecto y comportamiento de instalación PWA. |
| `sw.js` | Caché de los recursos básicos de la aplicación. |
| `README.md` | Resumen del proyecto y guía breve. |
| `.github/workflows/pages.yml` | Flujo de publicación en GitHub Pages. |

## 4. Cómo funciona la ejecución

1. Al pulsar **Ejecutar**, la interfaz inicia el Web Worker si todavía no existe.
2. El worker descarga Pyodide desde el CDN oficial configurado en el proyecto.
3. Cuando el motor está listo, recibe el texto del editor.
4. Pyodide ejecuta el código con `runPythonAsync`.
5. La salida y los errores se envían a la consola de CodeMind.

La primera inicialización necesita conexión a Internet. Una vez descargados los recursos, la caché puede ayudar a recuperar la carcasa de la aplicación; no debe asumirse que la primera ejecución del motor Python funcionará completamente sin conexión.

## 5. Privacidad y costes

- El código escrito se ejecuta en el navegador del dispositivo mediante Pyodide.
- La implementación actual no envía el código a una API de IA ni a un servidor propio.
- CodeMirror y Pyodide se descargan desde servicios externos cuando hacen falta; por tanto, se utiliza conexión y datos móviles o Wi-Fi.
- El prototipo no necesita una clave de API ni cobra por cada ejecución.
- El almacenamiento del borrador depende del almacenamiento local del navegador. No equivale todavía a un sistema completo de proyectos, copias de seguridad o sincronización.

## 6. Limitaciones conocidas

- Es una **PWA**, no una aplicación nativa de iOS.
- Todavía no contiene inteligencia artificial ni autocompletado predictivo avanzado.
- No incorpora un depurador visual, terminal completa, gestión de múltiples proyectos ni sistema de extensiones.
- Pyodide no ofrece compatibilidad idéntica a una instalación convencional de CPython: algunos paquetes que requieren extensiones nativas pueden no estar disponibles o necesitar compilaciones específicas.
- El botón **Detener** termina el worker. Esto interrumpe la ejecución actual, pero también obliga a volver a inicializar Pyodide en la siguiente ejecución.
- El botón **Nuevo** reemplaza el contenido visible del editor; el borrador anterior permanece en el almacenamiento local, pero no existe aún un gestor para recuperarlo como proyecto independiente.
- El manifiesto todavía no incluye iconos de instalación personalizados.
- El service worker almacena los recursos de la aplicación, pero CodeMirror y Pyodide proceden de CDN externos y no se precargan explícitamente en la lista de recursos.

## 7. Prueba funcional recomendada

Pega este ejemplo en el editor y pulsa **Ejecutar**:

```python
def saludar(nombre):
    print(f"Hola, {nombre}!")

saludar("CodeMind")

for numero in range(1, 4):
    print("Prueba:", numero)
```

Resultado esperado: un saludo y tres líneas de prueba en la consola.

También conviene comprobar:
1. Que el editor conserva el texto después de recargar la página.
2. Que se puede abrir un archivo `.py`.
3. Que Guardar descarga un archivo con extensión `.py`.
4. Que un error de sintaxis o ejecución aparece en la consola.
5. Que Detener permite volver a ejecutar después de que el motor se reinicie.

## 8. Próximas fases propuestas

1. **Estabilizar el prototipo:** comprobar publicación, carga inicial, ejecución y uso desde Safari en iPhone.
2. **Mejorar el editor móvil:** teclado, cursor, selección, desplazamiento y panel de consola.
3. **Proyectos y archivos:** crear, renombrar, abrir y organizar varios archivos y proyectos.
4. **Asistencia de código básica:** autocompletado y sugerencias contextuales sin depender de servicios de pago.
5. **IA local:** estudiar un modelo de código que pueda ejecutarse en el propio iPhone. Antes de integrarlo habrá que medir memoria, velocidad, almacenamiento y compatibilidad real.
6. **Aplicación iOS nativa:** valorar una arquitectura nativa y un motor Python adecuado cuando el prototipo web esté validado.

## 9. Criterio de aceptación de esta primera fase

El primer prototipo se considerará validado cuando se pueda abrir desde el iPhone, editar Python, ejecutar un programa sencillo, ver su salida, abrir y guardar archivos `.py`, y recuperar el borrador tras recargar. La publicación en GitHub Pages debe comprobarse por separado: que exista un workflow en el repositorio no demuestra por sí solo que la web esté desplegada correctamente.
