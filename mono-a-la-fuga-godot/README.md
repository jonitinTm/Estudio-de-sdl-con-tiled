# Mono a la fuga 3D (Godot 4.3)

Versión en 3D de *Mono a la fuga* hecha con el motor **Godot 4.3**. Tico trepa árboles, salta,
se agarra a las lianas con la cola y escapa de Gruñón. El juego se maneja con un solo toque
(estilo Geometry Dash) y está pensado para niños de 6 a 10 años en iPad.

**Es 2.5D:** el juego ocurre en un plano, igual que en la versión web, pero todo se dibuja en 3D.
Hay troncos con corteza, copas de árboles, tres capas de selva al fondo con bruma, rayos de sol y
luz que cambia al subir. Tico y Gruñón están hechos con piezas 3D y animados por código.

## Cómo abrirlo

1. Instala Godot 4.3 (https://godotengine.org/download).
2. Abre el editor, pulsa **Importar** y elige `mono-a-la-fuga-godot/project.godot`.
3. Pulsa **F5** para jugar. Controles:
   - **toque, clic o espacio:** saltar
   - **mantener pulsado:** agarrarse a la liana
   - **soltar:** salir disparado

## Qué hay

- **21 niveles en 3 mundos y 3 jefes.** Mundo 1, la selva (niveles 1–8), cada uno con una novedad y práctica entre medias:

| Nivel | Nombre | Novedad |
|---|---|---|
| 1 | Primeros saltos | lianas |
| 2 | Lianas por todas partes | práctica |
| 3 | Pinchos | pinchos |
| 4 | Pinchos y lianas | práctica |
| 5 | ¡BOING! | setas que lanzan |
| 6 | Cadena de lianas | cadena de lianas |
| 7 | Zumbidos | avispas |
| 8 | La gran escapada | repaso |

- **Jefe 1: Gruñón (entre los mundos 1 y 2).** Gruñón trepa debajo de Tico y le lanza rocas
  hacia arriba. Antes de cada roca sale una franja roja con "!" en el carril: hay que cambiar de
  árbol. Tico coge los **cocos bomba** de los troncos al trepar y se los lanza solo. Con 3 golpes,
  Gruñón cae K.O. y se abre el mundo 2.
  - Tres fases: con cada golpe se enfada más (le sale humo de la cabeza), tira más rápido y, en la
    última, tira dos rocas seguidas, una a cada árbol.
  - Solo ataca cuando el otro árbol está libre de pinchos: siempre se puede esquivar.
  - Si caes, sigues con los golpes que ya le has dado.
  - Al recibir un golpe se marea (estrellitas) y deja de atacar un momento.

- **Mundo 2, selva profunda (niveles 9–15).** Selva al atardecer: cielo morado y naranja, flores
  que brillan y luciérnagas. Persigue **Manchas, el jaguar**.

| Nivel | Nombre | Novedad |
|---|---|---|
| 9 | Flor cañón | la flor traga a Tico; toca cuando apunte en verde |
| 10 | Serpientes | serpientes que avisan con "!" y patrullan el tronco |
| 11 | Lluvia de cocos | cocos con aviso: cambia de árbol |
| 12 | Telarañas | arañas que suben y bajan |
| 13 | Tucanes | tucanes que cruzan; la flecha roja avisa |
| 14 | Combo picante | mezcla de peligros |
| 15 | El corazón de la selva | repaso |

- **Misma física que la versión web:**
  - mismas constantes
  - mismas reglas de tramos obligados: sin la liana o la seta no se puede cruzar
  - el mismo validador de composición de niveles
- **Gruñón en 3D:** trepa, ruge cuando se acerca, estira los brazos hacia Tico y sus ojos rojos
  iluminan la selva.
- **Banderas, estrellas y ayuda:**
  - banderas de control según la duración del nivel
  - estrellas: escapar, 70 % de las monedas y no caerse
  - ayuda automática: tras 2 caídas en el mismo tramo, el peligro se marca con anillos rojos; con 3 y 4, los peligros van más lentos
- **Rachas:** RÁPIDO, VELOZ e IMPARABLE, y "¡POR LOS PELOS!".
- **Sonido sintetizado:** efectos y música de selva generados al arrancar, sin archivos de audio.
- **Partida guardada:** estrellas, monedas y niveles desbloqueados.

- **Jefe 2: Manchas (cierra el mundo 2).** 4 golpes. Desde su segunda fase tira dos rocas
  seguidas, una a cada árbol.
- **Jefe 3: Doña Pluma (cierra el mundo 3).** 5 golpes y tira piñas. En sus dos últimas fases
  también tira una piña por el medio, justo después de la del árbol: hay que saltar a tiempo.
- Todos los jefes usan las mismas reglas: franja roja antes de cada tiro, solo atacan si se puede
  esquivar, cocos bomba en los troncos y, si caes, sigues con los golpes ya dados.

- **Mundo 3, la noche (niveles 16–21).** Selva de noche con luna llena, luciérnagas y setas que
  brillan en azul. Persigue **Doña Pluma, la lechuza**, con su gorro de dormir.

| Nivel | Nombre | Novedad |
|---|---|---|
| 16 | Murciélagos | murciélagos que vuelan en ocho por el paso: espera el hueco |
| 17 | ¡Cazador! | sale de un arbusto, apunta con un láser, lo fija parpadeando y dispara tapones; saltar contra él lo echa (+3 monedas) |
| 18 | Selva salvaje | repaso |
| 19 | Cielo revuelto | repaso |
| 20 | Emboscada | repaso |
| 21 | La última copa | repaso final |

- **Modo libre:** en el menú, el botón "Modo libre" abre todos los niveles y el jefe para elegir
  el que quieras. Se guarda; se quita pulsándolo otra vez.

- **Modo infinito:** se abre al pasar el nivel 1 (o con el modo libre). La selva se va generando
  mientras subes, por **zonas con nombre** (Claro de lianas, Bosque de pinchos, Nido de avispas,
  Cueva oscura, Selva picante...). Primero salen las zonas nuevas y nunca se repite una de las dos
  últimas. Cuanto más alto, más difícil, y todo va un poco más rápido (hasta un 30 % más a los
  480 m). Cada 300 m cambian el ambiente y quien te persigue: Gruñón en la selva, Manchas en la
  selva profunda y Doña Pluma de noche, y vuelta a empezar. Cada 100 m sale un aviso. Al caer
  se acaba la partida: se guardan las monedas y el **récord en metros**, que se ve en el menú.
  Lo que queda muy abajo se borra, así que se puede jugar todo lo que se quiera.

- **Tienda** (botón TIENDA del menú). Arriba se ve a Tico en 3D, saludando, con lo que lleves puesto.
  - **Mejoras**, que se pagan con las monedas de los niveles y del infinito. Cada una dice qué
    cambia (ahora ➜ siguiente): **Cola larga** (te agarras desde más lejos), **Imán de monedas**,
    **Casco de coco** (aguanta 1 o 2 golpes por partida, pero no al perseguidor), **Ventaja** (el
    perseguidor se queda más lejos), **Bolsa grande** (a veces una moneda vale doble) y
    **Burbuja de salida** (empiezas dentro de una burbuja que para un golpe). Cada nivel cuesta
    casi el doble que el anterior.
  - **Disfraces**: 10 pieles (Nieve, Dorado, Chicle, Rayo azul, Ninja, Lava, Arcoíris...) y 9
    gorros (flor, gorra, gafas de sol, gorro hélice, corona...). Algunos son **premios**: la corona
    de hojas por vencer a Gruñón, la cinta de jaguar por Manchas, las plumas por Doña Pluma, el
    Dragoncito por Ascuas y Tico Plátano por llegar a 300 m en el infinito.

- **Tico** es más alto y tiene más detalle: orejas grandes con el interior rosa que rebotan al
  saltar, ojos grandes con brillo de cristal, mechón rizado, pañuelo rojo de aventurero, bolsita
  de plátanos, dedos, tobilleras y muñequeras de liana y cola anillada con borla.
- **Fondo de día** más abierto y soleado: cielo azul vivo, islas de selva flotando con cascadas y
  casitas, banderines de colores entre postes de bambú y burbujas que suben despacio.

## Estructura

| Archivo | Qué hace |
|---|---|
| `scripts/c.gd` | Constantes, niveles y textos de ayuda |
| `scripts/mundo.gd` | Genera cada nivel (tramos, plan del nivel y validador) |
| `scripts/sim.gd` | La partida: física, Gruñón, avispas, monedas, banderas y ayuda. No dibuja nada |
| `scripts/vista.gd` | La selva en 3D, cámara y efectos |
| `scripts/mono3d.gd`, `scripts/gorila3d.gd`, `scripts/jaguar3d.gd`, `scripts/buho3d.gd` | Tico, Gruñón, Manchas y Doña Pluma |
| `scripts/bichos3d.gd` | Flor cañón, serpientes, cocos, arañas, tucanes y cazadores en 3D |
| `scripts/jefe3d.gd` | Pelea contra el jefe: cocos bomba, rocas, piñas, franjas, fuego y burbuja |
| `scripts/dragon3d.gd` | Ascuas, el dragón final |
| `scripts/adornos_jefe.gd` | Mareo, enfado, proyectil en la mano y K.O. de Manchas y Doña Pluma |
| `scripts/hud.gd` | Marcador y pantallas (menú, caída, victoria, pausa) |
| `scripts/sonido.gd` | Sonidos y música sintetizados |
| `scripts/bot_ia.gd` | Jugador automático para pruebas |
| `tests/bot.gd` | Prueba sin pantalla: juega los 21 niveles y los 4 jefes |
| `tests/infinito.gd` | Prueba sin pantalla del modo infinito con 5 semillas |

## Pruebas

```bash
godot --headless --path . -s tests/bot.gd
godot --headless --path . -s tests/infinito.gd
```

Las dos deben terminar con `RESULTADO: OK`. En el infinito el bot aguanta los 6 minutos (unos 2700 m) con las 5 semillas. Con el bot, el mundo 1 dura entre 25 y 46 s por nivel, el mundo 2 entre 54 y 93 s, el mundo 3 entre 71 y 98 s y los jefes entre 39 y 80 s.

Para sacar capturas jugando solo:

```bash
godot --path . -- --nivel=5 --bot --capturas=/tmp/capturas --cada=2 --salir=15
```

## Versión web (iPad)

```bash
godot --headless --path . --export-release "Web" build/web/index.html
```

```bash
python3 herramientas/empaquetar_web.py build/web
```

La exportación usa el renderizador *Compatibility* (WebGL 2) y va sin hilos, así que no necesita
cabeceras especiales. El script de empaquetado parte el motor en trozos de menos de 30 MB y pone la
pantalla de carga en español.

## Próximos pasos

- Modelos hechos en Blender en vez de piezas redondas, y efectos de agua y viento en las hojas.
