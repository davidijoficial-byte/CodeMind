# CodeMind — documentación del primer prototipo

**Estado:** prototipo web inicial  
**Plataforma de prueba:** Safari en iPhone y navegadores modernos  
**Objetivo de esta fase:** validar la edición y ejecución de Python en el propio dispositivo antes de construir la aplicación iOS nativa.

## 1. Qué es CodeMind

CodeMind es un entorno de programación Python pensado para utilizarse desde el iPhone. La identidad visual acordada utiliza un fondo negro, paneles morados y texto de código violeta claro. El prototipo actual es una aplicación web instalable (PWA); todavía no es una aplicación iOS nativa.

## 2. Funciones implementadas

- **Editor Python:** CodeMirror 6, con resaltado de sintaxis.
- **Autocompletado local:** sugerencias al escribir palabras clave, funciones integradas, módulos frecuentes y plantillas básicas para funciones, bucles, condiciones y clases.
- **Espacio de trabajo:** selector de proyectos y archivos; permite crear proyectos, crear archivos `.py`, cambiar entre archivos, renombrarlos y eliminarlos.
- **Colores:** palabras clave, cadenas, números, comentarios, funciones y clases con tonos violetas.
- **Ejecución:** Pyodide 0.27.7 ejecuta Python mediante WebAssembly.
- **Aislamiento de ejecución:** el motor Python se carga en un Web Worker para no bloquear la interfaz mientras se ejecuta el código.
- **Consola:** muestra la salida estándar, errores y el estado del motor.
- **Controles:** Ejecutar, Detener, Nuevo, Abrir archivo y Guardar.
- **Archivos:** permite abrir archivos `.py` y guardar el contenido del editor como archivo Python.
- **Guardado local:** proyectos y archivos se conservan en `localStorage` del navegador, incluso al recargar la página.
- **Instalación web:** incluye manifiesto PWA y un service worker para almacenar los recursos básicos de la aplicación.
- **Diseño adaptable:** interfaz preparada para pantallas pequeñas y grandes.

## 3. Estructura del repositorio

| Archivo | Responsabilidad |
|---|---|
| `index.html` | Interfaz, editor CodeMirror, autocompletado, gestor de proyectos y consola. |
| `py-worker.js` | Carga Pyodide y ejecuta el código Python fuera del hilo principal. |
| `manifest.webmanifest` | Nombre, aspecto y comportamiento de instalación PWA. |
| `sw.js` | Caché de los recursos básicos de la aplicación. |
| `README.md` | Resumen del proyecto y guía breve. |
| `.github/workflows/pages.yml` | Flujo de publicación en GitHub Pages. |

## 4. Proyectos y autocompletado

El espacio de trabajo guarda los proyectos y el contenido de sus archivos en el almacenamiento local del navegador. Se puede crear un proyecto, añadir archivos Python, cambiar de archivo, renombrar o eliminar archivos. Cada proyecto conserva al menos un archivo para evitar quedarse vacío. Esta versión no sincroniza proyectos entre dispositivos y no los sube a GitHub.

El autocompletado se ejecuta localmente en el editor. Ofrece coincidencias para elementos habituales de Python y plantillas de estructuras frecuentes. Es un catálogo de sugerencias, no una IA: todavía no analiza el programa completo ni genera soluciones adaptadas al contexto.

## 5. Cómo funciona la ejecución

1. Al pulsar **Ejecutar**, la interfaz inicia el Web Worker si todavía no existe.
2. El worker descarga Pyodide desde el CDN oficial configurado en el proyecto.
3. Cuando el motor está listo, recibe el texto del editor.
4. Pyodide ejecuta el código con `runPythonAsync`.
5. La salida y los errores se envían a la consola de CodeMind.

La primera inicialización necesita conexión a Internet. Una vez descargados los recursos, la caché puede ayudar a recuperar la carcasa de la aplicación; no debe asumirse que la primera ejecución del motor Python funcionará completamente sin conexión.

## 6. Privacidad y costes

- El código escrito se ejecuta en el navegador del dispositivo mediante Pyodide.
- La implementación actual no envía el código a una API de IA ni a un servidor propio.
- CodeMirror y Pyodide se descargan desde servicios externos cuando hacen falta; por tanto, se utiliza conexión y datos móviles o Wi-Fi.
- El prototipo no necesita una clave de API ni cobra por cada ejecución.
- El almacenamiento del borrador depende del almacenamiento local del navegador. No equivale todavía a un sistema completo de proyectos, copias de seguridad o sincronización.

## 7. Limitaciones conocidas

- Es una **PWA**, no una aplicación nativa de iOS.
- Todavía no contiene inteligencia artificial ni autocompletado predictivo avanzado.
- No incorpora un depurador visual, terminal completa, sincronización entre dispositivos ni sistema de extensiones.
- El autocompletado actual es estático y no equivale a una asistencia de IA contextual.
- Pyodide no ofrece compatibilidad idéntica a una instalación convencional de CPython: algunos paquetes que requieren extensiones nativas pueden no estar disponibles o necesitar compilaciones específicas.
- El botón **Detener** termina el worker. Esto interrumpe la ejecución actual, pero también obliga a volver a inicializar Pyodide en la siguiente ejecución.
- El botón **Nuevo** reemplaza el contenido visible del editor; el borrador anterior permanece en el almacenamiento local, pero no existe aún un gestor para recuperarlo como proyecto independiente.
- El manifiesto todavía no incluye iconos de instalación personalizados.
- El service worker almacena los recursos de la aplicación, pero CodeMirror y Pyodide proceden de CDN externos y no se precargan explícitamente en la lista de recursos.

## 8. Prueba funcional recomendada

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

## 9. Próximas fases propuestas

1. **Estabilizar el editor móvil:** teclado, cursor, selección, desplazamiento y consola.
2. **Mejorar los proyectos:** árbol de archivos, carpetas, importación/exportación de proyectos y copias de seguridad.
3. **Asistencia contextual:** ampliar las sugerencias para reconocer variables y funciones definidas por el usuario.
4. **IA local:** estudiar un modelo de código que pueda ejecutarse en el propio iPhone. Antes de integrarlo habrá que medir memoria, velocidad, almacenamiento y compatibilidad real.
5. **Aplicación iOS nativa:** valorar una arquitectura nativa y un motor Python adecuado cuando el prototipo web esté validado.

## 10. Criterio de aceptación de esta primera fase

El primer prototipo se considerará validado cuando se pueda abrir desde el iPhone, editar Python, ejecutar un programa sencillo, ver su salida, abrir y guardar archivos `.py`, y recuperar el borrador tras recargar. La publicación en GitHub Pages debe comprobarse por separado: que exista un workflow en el repositorio no demuestra por sí solo que la web esté desplegada correctamente.
