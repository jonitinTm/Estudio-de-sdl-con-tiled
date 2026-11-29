import json, glob, sys, importlib
PRE, NUMS, EXTRAS, TPL, OUT = sys.argv[1], [int(x) for x in sys.argv[2].split(",")], sys.argv[3], sys.argv[4], sys.argv[5]
ex = importlib.import_module(EXTRAS); GLOSARIO, PROBLEMAS = ex.GLOSARIO, ex.PROBLEMAS
def mmss(s): return f"{int(s//60)}:{int(s%60):02d}"
cls = []
for n in NUMS:
    c = json.load(open(f"{PRE}{n}.json"))
    esc = []
    for e in c["escenas"]:
        d = {"tipo": e["tipo"], "t": "Presentación" if e["tipo"] == "portada" else e["titulo"], "s": round(e["start"], 1), "f": [f["text"] for f in e["frases"]]}
        for k in ("code", "lines", "items", "pares", "pregunta", "opciones", "correcta", "nota"):
            if k in e: d[k] = e[k]
        esc.append(d)
    cls.append({"n": n, "t": c["titulo"], "d": mmss(c["total"]), "esc": esc})
total = sum(json.load(open(f"{PRE}{n}.json"))["total"] for n in NUMS)
data = {"clases": cls, "glosario": GLOSARIO, "problemas": PROBLEMAS}
page = open(TPL).read().replace("__DATA__", json.dumps(data, ensure_ascii=False).replace("<", "\\u003c")).replace("__TOTAL__", f"{int(total // 60)} min")
open(OUT, "w").write(page); print("ok", int(total // 60), "min", len(page) // 1024, "KB")
