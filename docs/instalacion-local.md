# Instalación local para el informe

Preparación realizada el 15 de octubre de 2026 en Windows.

- Flutter **3.47.7 estable**, revisión `abaf9c5237`, instalado en `.tools/flutter` dentro del proyecto.
- Dart **3.13.5**, incluido con Flutter.
- Git **2.55.0** y Visual Studio Build Tools 2022 **17.14.41**, con herramientas C++, ATL y Windows SDK.
- Flutter agregado al PATH del usuario. Abrir una terminal nueva para usar `flutter --version`.
- Dependencia transitiva `win32` actualizada de 6.0.1 a 6.4.0 dentro de su rango permitido, para resolver un error de compilación. El SDK actualizado también ajustó `matcher`, `meta`, `test_api` y `vector_math` en `pubspec.lock`.

La versión 3.41.7 de referencia se instaló inicialmente, pero fue necesario actualizar el SDK y las dependencias para completar la compilación en este equipo. El archivo de bloqueo actualizado corresponde a este entorno; para reproducirlo, utilizar Flutter 3.47.7 con Dart 3.13.5.

## Comprobaciones realizadas

- `flutter --version`: correcto.
- `flutter doctor -v`: reconoce las herramientas C++ de Visual Studio y el dispositivo Windows. No se instaló Android SDK ni Chrome; se utilizó Edge para la captura web.
- `flutter build web --no-pub`: correcto. La comprobación opcional de WebAssembly informa incompatibilidades de dependencias; se generó la aplicación JavaScript.
- Tres archivos de pruebas de interfaz: **7 aprobadas y 2 fallidas**. Ver el informe y `.review/capturas-tests.log`.
- PDF final comprobado con **11 imágenes cargadas**.

## Paso pendiente para ejecutar en escritorio

Windows exige Modo de desarrollador para crear los enlaces simbólicos de los plugins. El intento de activarlo automáticamente fue rechazado por el Registro por falta de permisos de administrador. Activarlo en Configuración de Windows buscando **Modo de desarrollador**. Después, desde la carpeta del proyecto:

```powershell
flutter pub get
flutter run -d windows
```

Si la terminal actual todavía no encuentra Flutter, abrir otra terminal o invocar `.\.tools\flutter\bin\flutter.bat` directamente. La instalación del SDK está dentro de la carpeta del proyecto; mover o eliminar esta carpeta requiere actualizar el PATH.

Los SDK, dependencias y herramientas de captura están en `.tools/`, que ya está excluido de Git. Las capturas entregables están en `docs/capturas/`; el informe se entrega en Markdown, HTML y PDF.
