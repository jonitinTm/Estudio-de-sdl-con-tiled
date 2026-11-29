import json, numpy as np, soundfile as sf, sys
sys.path.insert(0, '.')
from guion import ESCENAS, HABLA
from kokoro_onnx import Kokoro
k = Kokoro("tts/kokoro-v1.0.int8.onnx", "tts/voices-v1.0.bin")
SR = 24000; GAP = 0.35; SCENE_PAD_IN = 0.8; SCENE_PAD_OUT = 1.2
pieces = []; t = 0.0; timeline = []
def habla(s):
    for a, b in HABLA: s = s.replace(a, b)
    return s
for sid, titulo, frases, code in ESCENAS:
    sc = {"id": sid, "titulo": titulo, "code": code, "start": t, "frases": []}
    pieces.append(np.zeros(int(SCENE_PAD_IN * SR), dtype=np.float32)); t += SCENE_PAD_IN
    for f in frases:
        a, sr = k.create(habla(f), voice="ef_dora", speed=1.0, lang="es")
        assert sr == SR
        a = a.astype(np.float32)
        sc["frases"].append({"text": f, "start": t, "end": t + len(a) / SR})
        pieces.append(a); t += len(a) / SR
        pieces.append(np.zeros(int(GAP * SR), dtype=np.float32)); t += GAP
    pieces.append(np.zeros(int(SCENE_PAD_OUT * SR), dtype=np.float32)); t += SCENE_PAD_OUT
    sc["end"] = t
    timeline.append(sc)
    print(sid, round(sc["end"] - sc["start"], 1), flush=True)
audio = np.concatenate(pieces)
sf.write("aud/narracion.wav", audio, SR)
json.dump({"total": t, "escenas": timeline}, open("timeline.json", "w"), ensure_ascii=False, indent=1)
print("TOTAL", round(t, 1))
