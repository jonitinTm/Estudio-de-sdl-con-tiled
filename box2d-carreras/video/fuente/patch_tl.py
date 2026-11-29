import json, glob, sys
sys.path.insert(0, '.')
from guion import CLASES
by = {e["id"]: e for cl in CLASES for e in cl["escenas"]}
for f in sorted(glob.glob("timeline_c*.json")):
    tl = json.load(open(f))
    for sc in tl["escenas"]:
        g = by[sc["id"]]
        for k, v in g.items():
            if k != "frases": sc[k] = v
        for i, fr in enumerate(sc["frases"]):
            src = g["frases"][i]
            fr.pop("hl", None)
            if isinstance(src, tuple): fr.update(src[1])
    json.dump(tl, open(f, "w"), ensure_ascii=False, indent=1); print("parcheado", f)
