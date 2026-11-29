import json, html
cl = [json.load(open(f"timeline_c{n}.json")) for n in range(1, 6)]
def mmss(s): return f"{int(s//60)}:{int(s%60):02d}"
data = [{"n": c["num"], "t": c["titulo"], "d": mmss(c["total"]), "caps": [[e["titulo"] if e["tipo"] != "portada" else "Presentación", round(e["start"], 1)] for e in c["escenas"]]} for c in cl]
total = sum(c["total"] for c in cl)
page = open("pagina_tpl.html").read().replace("__DATA__", json.dumps(data, ensure_ascii=False).replace("<", "\\u003c")).replace("__TOTAL__", f"{int(total//60)} min")
open("pagina/index.html", "w").write(page); print("ok", int(total // 60), "min")
