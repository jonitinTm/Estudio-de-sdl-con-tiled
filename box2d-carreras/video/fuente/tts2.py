import json, re, numpy as np, soundfile as sf, sys
sys.path.insert(0, '.')
from guion import CLASES, HABLA
from kokoro_onnx import Kokoro
k = Kokoro("tts/kokoro-v1.0.int8.onnx", "tts/voices-v1.0.bin")
SR = 24000; GAP = 0.45; PAD_IN = 0.9; PAD_OUT = 1.3
def habla(s):
    for a, b in HABLA: s = re.sub(r'(?<![\w])' + re.escape(a) + r'(?![\w])', b, s)
    return s
only = [int(x) for x in sys.argv[1:]] or [c["num"] for c in CLASES]
for cl in CLASES:
    if cl["num"] not in only: continue
    pieces = []; t = 0.0; esc = []
    for e in cl["escenas"]:
        sc = {k2: v for k2, v in e.items() if k2 != "frases"}
        sc["start"] = t; sc["frases"] = []
        pieces.append(np.zeros(int(PAD_IN * SR), np.float32)); t += PAD_IN
        for f in e["frases"]:
            txt, extra = (f, {}) if isinstance(f, str) else f
            a, sr = k.create(habla(txt), voice="ef_dora", speed=0.95, lang="es")
            a = a.astype(np.float32)
            sc["frases"].append(dict(text=txt, start=t, end=t + len(a) / SR, **extra))
            pieces.append(a); t += len(a) / SR
            pieces.append(np.zeros(int(GAP * SR), np.float32)); t += GAP
        pieces.append(np.zeros(int(PAD_OUT * SR), np.float32)); t += PAD_OUT
        sc["end"] = t; esc.append(sc)
    sf.write(f"aud/c{cl['num']}.wav", np.concatenate(pieces), SR)
    json.dump({"num": cl["num"], "titulo": cl["titulo"], "total": t, "escenas": esc}, open(f"timeline_c{cl['num']}.json", "w"), ensure_ascii=False, indent=1)
    print("clase", cl["num"], round(t / 60, 2), "min", flush=True)
