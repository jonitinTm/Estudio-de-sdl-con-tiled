#!/usr/bin/env python3
"""Prepara la exportación web de Godot para publicarla como página.

- Parte index.wasm en trozos de menos de 30 MB (algunos alojamientos no aceptan archivos
  mayores) y añade un cargador que los vuelve a unir en el navegador.
- Pantalla de carga en español y sin service worker (no hace falta sin hilos).

Uso: python3 herramientas/empaquetar_web.py build/web [captura.png]
"""
import os, re, shutil, sys

d = sys.argv[1]
TROZO = 30 * 1024 * 1024
wasm = os.path.join(d, "index.wasm")
datos = open(wasm, "rb").read()
partes = []
for i in range(0, len(datos), TROZO):
    nombre = f"index.p{len(partes) + 1}.wasm"
    open(os.path.join(d, nombre), "wb").write(datos[i:i + TROZO])
    partes.append(nombre)
os.remove(wasm)

# los datos del juego (.pck) van dentro de un .js: así cualquier alojamiento los sirve
import base64
pck = os.path.join(d, "index.pck")
open(os.path.join(d, "index.pck.js"), "w").write("window.DATOS_PCK='" + base64.b64encode(open(pck, "rb").read()).decode() + "';\n")
os.remove(pck)

html = open(os.path.join(d, "index.html"), encoding="utf-8").read()
cargador = """<script>
// El motor va partido en trozos: al pedir index.wasm se juntan aquí.
(() => {
  const f0 = window.fetch.bind(window);
  const PARTES = %s;
  window.fetch = async (u, o) => {
    const s = String((u && u.url) || u);
    if (/index\\.wasm(\\?|$)/.test(s)) {
      const bufs = await Promise.all(PARTES.map(p => f0(p).then(r => { if (!r.ok) throw new Error('No se pudo cargar ' + p); return r.arrayBuffer(); })));
      const b = new Blob(bufs, { type: 'application/wasm' });
      return new Response(b, { status: 200, headers: { 'Content-Type': 'application/wasm', 'Content-Length': String(b.size) } });
    }
    if (/index\\.pck(\\?|$)/.test(s)) {
      const bin = Uint8Array.from(atob(window.DATOS_PCK), c => c.charCodeAt(0));
      return new Response(new Blob([bin]), { status: 200, headers: { 'Content-Length': String(bin.length) } });
    }
    return f0(u, o);
  };
})();
</script>
""" % (str(partes).replace("'", '"'))
html = html.replace('<script src="index.js"></script>', '<script src="index.pck.js"></script>\n' + cargador + '\t\t<script src="index.js"></script>')
html = html.replace('<html lang="en">', '<html lang="es">')
html = html.replace("<title>Mono a la fuga 3D</title>",
    '<title>Mono a la fuga 3D</title>\n\t\t<meta name="claude:search" content="Juego 3D para niños: Tico el mono trepa árboles, salta y se agarra a lianas con la cola mientras escapa de Gruñón, un gorila. Runner vertical de un solo toque, estilo Geometry Dash, hecho con Godot. Selva en 3D con monedas, pinchos, setas que lanzan y avispas.">')
html = html.replace('"ensureCrossOriginIsolationHeaders":true', '"ensureCrossOriginIsolationHeaders":false')
html = html.replace("background-color: black;", "background-color: #16401f;")
html = html.replace("background-color: #242424;", "background-color: #16401f;")
html = html.replace("Your browser does not support the canvas tag.", "Tu navegador no puede mostrar el juego.")
html = html.replace("Your browser does not support JavaScript.", "Hace falta JavaScript para jugar.")
# texto de carga
html = html.replace('<progress id="status-progress"></progress>',
    '<div id="cargando" style="position:absolute;bottom:16%;left:0;right:0;text-align:center;font:700 22px system-ui,sans-serif;color:#ffd23f;text-shadow:0 2px 0 #3a1d0c">Cargando la selva…</div>\n\t\t\t<progress id="status-progress"></progress>')
open(os.path.join(d, "index.html"), "w", encoding="utf-8").write(html)
if len(sys.argv) > 2:
    shutil.copy(sys.argv[2], os.path.join(d, "index.png"))
print("partes:", partes, "html ok:", partes[0] in html and "index.pck.js" in html)
