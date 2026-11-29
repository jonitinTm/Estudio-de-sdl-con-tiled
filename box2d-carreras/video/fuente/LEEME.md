# Cómo se generó el vídeo

1. `guion.py`: texto de cada escena y código que aparece en pantalla.
2. `tts.py`: genera la voz con Kokoro (voz `ef_dora`) y `timeline.json` con los tiempos de cada frase.
   Requiere `pip install kokoro-onnx soundfile` y los archivos `kokoro-v1.0.int8.onnx` y `voices-v1.0.bin` en `tts/`.
3. `video.html`: dibuja cada fotograma en un canvas con física real (planck.js, copia `../vendor/planck.min.js` a esta carpeta).
4. `render.js`: con Playwright pinta los 30 fps y los manda a ffmpeg junto con `aud/narracion.wav`.
