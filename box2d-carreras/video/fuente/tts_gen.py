# Uso: python tts_gen.py <modulo_guion> <prefijo> <serie> <badge> [clases...]
import json, re, hashlib, os, importlib, numpy as np, soundfile as sf, sys
sys.path.insert(0, '.')
mod = importlib.import_module(sys.argv[1]); PRE = sys.argv[2]; SERIE = sys.argv[3]; BADGE = sys.argv[4]
CLASES, HABLA = mod.CLASES, mod.HABLA
from kokoro_onnx import Kokoro
k = None
SR = 24000; GAP = 0.5; PAD_IN = 0.9; PAD_OUT = 1.4
def habla(s):
    for a, b in HABLA: s = re.sub(r'(?<![\w])' + re.escape(a) + r'(?![\w])', b, s)
    return s
def synth(txt):
    global k
    h = hashlib.md5(txt.encode()).hexdigest(); p = f"cache/{h}.wav"
    if os.path.exists(p): return sf.read(p, dtype="float32")[0]
    if k is None: k = Kokoro("tts/kokoro-v1.0.int8.onnx", "tts/voices-v1.0.bin")
    a, sr = k.create(txt, voice="ef_dora", speed=0.93, lang="es"); a = a.astype(np.float32); sf.write(p, a, SR); return a
only = [int(x) for x in sys.argv[5:]] or [c["num"] for c in CLASES]
os.makedirs(f"aud_{PRE}", exist_ok=True)
for cl in CLASES:
    if cl["num"] not in only: continue
    pieces = []; t = 0.0; esc = []
    for e in cl["escenas"]:
        sc = {k2: v for k2, v in e.items() if k2 != "frases"}; sc["start"] = t; sc["frases"] = []
        pieces.append(np.zeros(int(PAD_IN * SR), np.float32)); t += PAD_IN
        for f in e["frases"]:
            txt, extra = (f, {}) if isinstance(f, str) else f
            a = synth(habla(txt))
            sc["frases"].append(dict(text=txt, start=t, end=t + len(a) / SR, **extra))
            pieces.append(a); t += len(a) / SR
            g = GAP + extra.get("silencio", 0.0)
            pieces.append(np.zeros(int(g * SR), np.float32)); t += g
        pieces.append(np.zeros(int(PAD_OUT * SR), np.float32)); t += PAD_OUT
        sc["end"] = t; esc.append(sc)
    sf.write(f"aud_{PRE}/c{cl['num']}.wav", np.concatenate(pieces), SR)
    json.dump({"num": cl["num"], "titulo": cl["titulo"], "serie": SERIE, "badge": BADGE, "total": t, "escenas": esc}, open(f"tl_{PRE}_c{cl['num']}.json", "w"), ensure_ascii=False, indent=1)
    print("clase", cl["num"], round(t / 60, 2), "min", flush=True)
