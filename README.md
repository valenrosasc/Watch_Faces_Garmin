# Watch Faces Garmin

Watchface personalizado para Garmin Connect IQ desarrollado en Monkey C.

## Descripcion

Este proyecto implementa una watchface con estilo minimalista y acentos en rosa,
incluyendo:

- Hora en formato 12h con diseno centrado.
- Fecha en la parte superior.
- Imagen de luna con fallback grafico si no carga el recurso.
- Barra de Body Battery.
- Indicadores circulares para frecuencia cardiaca, pasos y clima.

## Estructura del proyecto

- `source/`: logica principal (`WatchFaceApp.mc` y `WatchFaceView.mc`).
- `resources/`: drawables, strings, settings y layouts.
- `manifest.xml`: metadatos de la app y dispositivos soportados.
- `monkey.jungle`: configuracion de build.
- `bin/`: artefactos compilados (generados).

## Requisitos

- Garmin Connect IQ SDK.
- Extension Connect IQ para Visual Studio Code.
- Dispositivo o emulador compatible (por ejemplo Forerunner 165/165 Music).

## Compilar y probar

1. Abrir el proyecto en Visual Studio Code.
2. Configurar el SDK de Connect IQ en la extension.
3. Ejecutar una de estas opciones:
   - `Monkey C: Build for Device`
   - `Monkey C: Run on Simulator`

Los binarios de salida se generan en `bin/`.

## Personalizacion

Puedes ajustar colores y elementos visuales desde `source/WatchFaceView.mc`.
Tambien puedes agregar ajustes de usuario en `resources/settings.xml`.

## Licencia

Pendiente de definir.
