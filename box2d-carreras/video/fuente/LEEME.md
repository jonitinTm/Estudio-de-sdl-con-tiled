# Curso en vídeo «Física de juegos con Box2D» (5 clases, 32 min)

1. `guion.py`: texto de cada escena, tipo (portada, puntos, codigo, calc, demo, comparar, cierre), código y líneas a resaltar.
2. `tts2.py`: voz con Kokoro (`ef_dora`, velocidad 0,95) → `aud/cN.wav` y `timeline_cN.json`.
   Requiere `pip install kokoro-onnx soundfile` y `kokoro-v1.0.int8.onnx` + `voices-v1.0.bin` en `tts/`.
   `patch_tl.py` actualiza código y resaltados en los timelines sin volver a generar la voz.
3. `video2.html` + `tipos.js` + `demos_v1.js` + `demos_v2.js`: dibujan cada fotograma con física real (planck.js; copia `../vendor/planck.min.js`).
   Fuentes: `npm i @fontsource/inter @fontsource/space-grotesk @fontsource/jetbrains-mono`.
4. `render2.js N`: Playwright pinta 30 fps y ffmpeg crea `out/claseN.mp4`.
5. `gen_pagina.py`: página con las 5 clases y sus capítulos.
