# -*- coding: utf-8 -*-
# Serie "Enemigos con pathfinding" (SDL3 + Tiled + Box2D 3): 4 clases.
from guion import E, HABLA as HB

def P(id, pregunta, opciones, correcta, porque):
    L = "ABCD"
    return E(id, "pregunta", "Pregunta de repaso", [
        "Pregunta de repaso. " + pregunta,
        ("Pausa el vídeo si quieres pensarlo. Cuento hasta cinco.", {"silencio": 5.0}),
        f"La respuesta correcta es la {L[correcta]}: {opciones[correcta]}.", porque],
        pregunta=pregunta, opciones=opciones, correcta=correcta, revela=2)

S1 = [
E("s1_portada", "portada", "El mapa como grafo y BFS", [
  "Hola. En esta serie vas a programar dos enemigos para tu plataformas: uno que vuela y otro que camina y salta, y los dos te perseguirán con pathfinding.",
  "Empezamos por la base de todo: cómo convertir el mapa de Tiled en algo que un algoritmo pueda recorrer, y el primer algoritmo de búsqueda, BFS.",
  "No hace falta que sepas nada de grafos. Lo vamos a construir desde cero, con dibujos."],
  num=1, objetivos=[("Por qué no basta ir en línea recta", 1), ("El mapa como grafo", 1), ("BFS paso a paso", 2), ("Reconstruir el camino", 2)]),

E("s1_problema", "demo", "El problema: llegar sin atravesar paredes", [
  "Imagina un enemigo que quiere llegar hasta ti. Lo más fácil sería ir en línea recta.",
  "Pero entre los dos hay una pared. En línea recta, el enemigo se queda atascado contra ella, empujando para siempre.",
  "Lo que necesitamos es un camino: una lista de casillas, una detrás de otra, que rodee los obstáculos.",
  "Encontrar ese camino es lo que se llama pathfinding. Y la gracia es que el ordenador lo calcula solo, para cualquier mapa."],
  demo="sdl_recta", archivo="Enemy.cpp",
  code="// Mal: ir directo hacia el jugador\nb2Vec2 dir = playerPos - myPos;\n// ...se queda atascado en la pared\n\n// Bien: seguir un camino de casillas\nstd::vector<Vector2D> path;\n// path[0] = donde estoy\n// path[1] = siguiente casilla\n// ...\n// path.back() = el jugador"),

E("s1_grafo", "demo", "El mapa es un grafo", [
  "El truco es ver el mapa de tiles como un grafo. Suena raro, pero es muy simple.",
  "Cada casilla libre es un nodo: un sitio donde el enemigo puede estar.",
  "Y dos casillas están conectadas si son vecinas: arriba, abajo, izquierda o derecha. Esas conexiones son las aristas.",
  "Las casillas de pared no son nodos: no se puede estar en ellas, así que no se conectan con nada.",
  "Ahora encontrar un camino es saltar de nodo en nodo por las aristas, desde el enemigo hasta el jugador."],
  demo="sdl_vecinos", archivo="Pathfinding.cpp",
  code="// 4 vecinos de la casilla (x, y)\nstd::list<Vector2D> neighbors = {\n    Vector2D(x + 1, y),   // derecha\n    Vector2D(x - 1, y),   // izquierda\n    Vector2D(x, y + 1),   // abajo\n    Vector2D(x, y - 1)    // arriba\n};"),

E("s1_iswalk", "codigo", "¿Se puede pasar por aquí? IsWalkable", [
  ("¿Cómo sabe el código qué casillas son libres? En Tiled pintas una capa de navegación: un tile para lo bloqueado.", {"hl": [1]}),
  ("IsWalkable comprueba primero que la casilla está dentro del mapa. Si te sales, devuelve falso.", {"hl": [4, 5]}),
  ("Luego lee el gid de esa casilla en la capa de navegación.", {"hl": [7]}),
  ("Y si ese gid es el del tile bloqueado, no se puede pasar.", {"hl": [8]}),
  "Comprobar los límites primero es importante: si lees fuera del array del mapa, el juego puede crashear."],
  archivo="Pathfinding.cpp",
  code="// capa \"Navigation\" en Tiled: blockedGid = pared\nbool Pathfinding::IsWalkable(int x, int y)\n{\n    if (x < 0 || y < 0 || x >= width || y >= height)\n        return false;\n\n    int gid = navLayer->Get(x, y);\n    return gid != blockedGid;\n}"),

E("s1_conv", "calc", "Píxeles y casillas", [
  "Antes de seguir, una conversión que usarás todo el rato: entre píxeles del mundo y casillas del mapa.",
  "Con casillas de treinta y dos píxeles, un enemigo en el píxel cien, doscientos, está en la casilla tres, seis. Es la división entera: cien entre treinta y dos es tres.",
  "Eso es WorldToMap: de píxeles a casilla.",
  "Y al revés, MapToWorld de la casilla tres, seis da noventa y seis, ciento noventa y dos: la esquina superior izquierda de la casilla.",
  "Para ir al centro de la casilla, súmale media casilla: dieciséis píxeles."],
  lines=[("Casilla = 32 × 32 px", 0), ("WorldToMap(100, 200) = (100 / 32, 200 / 32) = (3, 6)", 1), ("→ píxeles a casilla (división entera)", 2),
         ("MapToWorld(3, 6) = (96, 192)  ← esquina", 3), ("Centro = (96 + 16, 192 + 16) = (112, 208)", 4)]),

E("s1_bfs", "demo", "BFS: una mancha que se extiende", [
  "Ahora sí, el primer algoritmo: BFS, búsqueda en anchura.",
  "Imagina que derramas tinta en la casilla del enemigo. La tinta se extiende a las vecinas, luego a las vecinas de las vecinas, y así, como una mancha.",
  "Las casillas naranjas son la frontera: el borde de la mancha, lo próximo que vamos a explorar. Las azules ya están visitadas.",
  "Cuando la mancha toca al jugador, sabemos que existe un camino. Y como crece igual en todas direcciones, el primero que encuentra es el más corto en número de pasos.",
  "La frontera es una cola: el primero que entra es el primero que sale. Por eso la mancha crece en anillos ordenados."],
  demo="sdl_bfs", archivo="Pathfinding.cpp",
  code="std::queue<Vector2D> frontier;\nstd::list<Vector2D> visited;\n\nfrontier.push(start);\nvisited.push_back(start);\n// ... y en cada paso:\n// sacar de la frontera,\n// añadir sus vecinos libres"),

E("s1_prop", "codigo", "PropagateBFS, línea a línea", [
  ("Este es PropagateBFS. Cada llamada hace un paso: saca una casilla de la frontera.", {"hl": [3, 4, 5]}),
  ("Front la lee, y pop la quita de la cola. En una std queue, pop no devuelve nada, por eso hacen falta las dos.", {"hl": [4, 5]}),
  ("Si es el destino, ya hemos llegado: reconstruimos el camino y paramos.", {"hl": [7, 8]}),
  ("Si no, miramos sus cuatro vecinos.", {"hl": [10, 11]}),
  ("Y cada vecino libre que no hayamos visitado entra en la frontera, se marca como visitado, y deja una miga de pan: de qué casilla venimos.", {"hl": [12, 13, 14, 15, 16, 17]}),
  "Marcar como visitado al meterlo en la frontera, y no al sacarlo, evita meter la misma casilla dos veces."],
  archivo="Pathfinding.cpp",
  code="void Pathfinding::PropagateBFS()\n{\n    if (frontier.empty()) return;\n    Vector2D frontierTile = frontier.front();\n    frontier.pop();\n\n    if (frontierTile == destination)\n    { ComputePath(frontierTile.getX(), frontierTile.getY()); return; }\n\n    for (const Vector2D& n : Neighbors(frontierTile))\n    {\n        if (IsWalkable(n.getX(), n.getY()) && !IsVisited(n))\n        {\n            frontier.push(n);\n            visited.push_back(n);\n            breadcrumbs[n.getX()][n.getY()] = frontierTile;\n        }\n    }\n}"),

E("s1_migas", "demo", "Migas de pan: reconstruir el camino", [
  "BFS nos dice que el jugador es alcanzable, pero no por dónde ir. Para eso están las migas de pan, los breadcrumbs.",
  "Cada casilla visitada guarda de qué casilla vino. Son las flechitas grises: cada una apunta a su casilla madre.",
  "Cuando llegamos al jugador, seguimos las flechas hacia atrás: el jugador vino de aquí, esta de aquí, y así hasta el enemigo.",
  "El enemigo es su propia miga: apunta a sí mismo. Así el bucle sabe cuándo parar.",
  "Ese recorrido sale al revés, del jugador al enemigo. Le damos la vuelta con std reverse, y ya tenemos el camino en verde."],
  demo="sdl_migas", archivo="Pathfinding.cpp",
  code="void Pathfinding::ComputePath(int x, int y)\n{\n    pathTiles.clear();\n    Vector2D cur(x, y);\n    pathTiles.push_back(cur);\n    // mientras la miga no apunte a sí misma\n    while (breadcrumbs[cur.getX()][cur.getY()]\n           != cur)\n    {\n        cur = breadcrumbs[cur.getX()][cur.getY()];\n        pathTiles.push_back(cur);\n    }\n    std::reverse(pathTiles.begin(),\n                 pathTiles.end());\n}"),

P("s1_q1", "Con casillas de treinta y dos píxeles, ¿en qué casilla está un enemigo en el píxel setenta, cien?",
  ["(70, 100)", "(2, 3)", "(3, 4)", "(2, 4)"], 1,
  "Setenta entre treinta y dos es dos, y cien entre treinta y dos es tres. División entera: se quitan los decimales."),
P("s1_q2", "Tu ComputePath se queda colgado en un bucle infinito. ¿Qué es lo más probable?",
  ["La cola está vacía", "La miga del inicio no apunta a sí misma", "Falta IsWalkable", "Hay demasiadas paredes"], 1,
  "El while para cuando una casilla apunta a sí misma. Si en ResetPath no pones breadcrumbs del inicio igual al inicio, nunca para."),

E("s1_cierre", "cierre", "Resumen de la clase 1", [
  "Repasemos.",
  "El mapa es un grafo: las casillas libres son nodos, y las vecinas están conectadas.",
  "IsWalkable dice si se puede pasar, mirando la capa de navegación de Tiled, y WorldToMap y MapToWorld convierten entre píxeles y casillas.",
  "BFS se extiende como una mancha con una cola, y encuentra el camino con menos pasos.",
  "Y las migas de pan, seguidas hacia atrás y dadas la vuelta, te dan el camino.",
  "En la próxima clase: caminos que evitan el agua con Dijkstra, y búsquedas mucho más rápidas con A estrella."],
  items=[("Mapa = grafo de casillas", 1), ("IsWalkable + WorldToMap", 2), ("BFS: cola, frontera, visitados", 3), ("Migas de pan + reverse", 4)],
  siguiente="Clase 2 · Dijkstra y A*"),
]

S2 = [
E("s2_portada", "portada", "Dijkstra y A*", [
  "Clase dos. BFS encuentra el camino con menos pasos, pero en un juego no todos los pasos cuestan lo mismo.",
  "Hoy verás Dijkstra, que tiene en cuenta el coste de cada casilla, y A estrella, que además apunta hacia el objetivo y es mucho más rápido.",
  "Es justo lo que usarán tus dos enemigos."],
  num=2, objetivos=[("Casillas con coste", 1), ("Dijkstra y la cola de prioridad", 1), ("A*: F = G + H", 2), ("Las tres heurísticas", 2)]),

E("s2_coste", "demo", "No todas las casillas cuestan igual", [
  "Imagina que tu mapa tiene agua. Se puede cruzar, pero es lenta. Para el enemigo, pisar agua cuesta cinco, y pisar suelo cuesta uno.",
  "BFS no sabe nada de costes: cruza el agua sin pensarlo, porque para él todos los pasos valen uno. Es el camino de la izquierda.",
  "Dijkstra suma el coste de cada casilla, y elige el camino más barato, aunque tenga más pasos. Rodea el agua, a la derecha.",
  "Los costes los pintas en Tiled, en la capa de navegación, y MovementCost los traduce a números."],
  demo="sdl_dij", archivo="Pathfinding.cpp",
  code="int Pathfinding::MovementCost(int x, int y)\n{\n    if (!IsWalkable(x, y)) return -1;   // pared\n    int gid = navLayer->Get(x, y);\n    if (gid == waterGid) return 5;       // agua\n    return 1;                            // suelo\n}"),

E("s2_dijk", "codigo", "Dijkstra: la cola de prioridad", [
  ("La diferencia clave: la frontera ya no es una cola normal, sino una cola de prioridad. Siempre sale la casilla más barata.", {"hl": [1, 2, 3]}),
  ("Ojo con std greater: por defecto, la priority queue saca el mayor. Con greater, saca el menor coste, que es lo que queremos.", {"hl": [3]}),
  ("costSoFar guarda, para cada casilla, lo que cuesta llegar hasta ella desde el enemigo.", {"hl": [4]}),
  ("El coste nuevo de un vecino es el coste hasta la casilla actual, más lo que cuesta pisar el vecino.", {"hl": [8]}),
  ("Y si el vecino es nuevo, o hemos encontrado una forma más barata de llegar a él, actualizamos su coste y lo metemos en la frontera.", {"hl": [9, 10, 11, 12, 13]})],
  archivo="Pathfinding.cpp",
  code="std::priority_queue<std::pair<int, Vector2D>,\n    std::vector<std::pair<int, Vector2D>>,\n    std::greater<std::pair<int, Vector2D>>> frontierDijkstra;\nstd::vector<std::vector<int>> costSoFar;\n\n// para cada vecino n de la casilla (fx, fy):\nint move = MovementCost(nx, ny); if (move < 0) continue;\nint newCost = costSoFar[fx][fy] + move;\nif (!IsVisited(n) || newCost < costSoFar[nx][ny]) {\n    costSoFar[nx][ny] = newCost;\n    frontierDijkstra.push({ newCost, n });\n    breadcrumbs[nx][ny] = Vector2D(fx, fy);\n}"),

E("s2_ej", "calc", "Ejemplo: sumar costes", [
  "Un ejemplo. Del enemigo al jugador hay dos caminos.",
  "El de arriba tiene cuatro casillas de suelo: uno más uno más uno más uno, cuatro.",
  "El de abajo tiene solo dos casillas, pero son de agua: cinco más cinco, diez.",
  "Dijkstra elige el de arriba, coste cuatro, aunque tenga más pasos. BFS habría elegido el de abajo, porque solo cuenta pasos."],
  lines=[("Camino A: 4 casillas de suelo", 1), ("Coste A = 1 + 1 + 1 + 1 = 4", 1), ("Camino B: 2 casillas de agua", 2), ("Coste B = 5 + 5 = 10", 2), ("Dijkstra → A (más barato)   ·   BFS → B (menos pasos)", 3)]),

E("s2_astar", "demo", "A*: apuntar hacia el objetivo", [
  "Dijkstra es correcto, pero explora en todas direcciones, incluso hacia donde no está el jugador. En un mapa grande, eso es mucho trabajo.",
  "A estrella añade una idea: una estimación de lo que falta hasta el jugador. La llamamos H, la heurística.",
  "La prioridad de cada casilla es F igual a G más H. G es lo que ya has pagado desde el enemigo, y H lo que crees que te falta.",
  "Así, las casillas que van hacia el jugador salen antes de la cola, y la búsqueda avanza en su dirección. Fíjate en los contadores: A estrella visita muchas menos casillas.",
  "Y lo importante: con una buena heurística, el camino sigue siendo el mejor."],
  demo="sdl_astar", archivo="Pathfinding.cpp",
  code="int g = costSoFar[fx][fy] + MovementCost(nx, ny);\nfloat h = n.distanceManhattan(destination);\n\ncostSoFar[nx][ny] = g;     // G: lo pagado\n// F = G + H: la prioridad\nfrontierAStar.push({ g + (int)h, n });"),

E("s2_heur", "calc", "Las tres heurísticas, con números", [
  "Hay tres formas de calcular H. Usemos un ejemplo: del enemigo en dos, cinco, al jugador en seis, ocho. La diferencia es cuatro en x y tres en y.",
  "Manhattan suma las dos diferencias: siete. Es lo que caminarías si solo puedes ir en horizontal y vertical, como en tu mapa. Es la que deberías usar.",
  "La euclídea es la línea recta: la raíz de dieciséis más nueve, cinco. Útil si el enemigo se mueve en diagonal, como el volador.",
  "Y la euclídea al cuadrado, sin raíz: veinticinco. Es rápida, pero exagera mucho lo que falta. Con ella, A estrella corre hacia el jugador, pero ya no garantiza el mejor camino."],
  lines=[("De (2, 5) a (6, 8):  dx = 4, dy = 3", 0), ("Manhattan = 4 + 3 = 7   ← tu mapa de casillas", 1), ("Euclídea = √(16 + 9) = 5   ← movimiento libre", 2), ("Al cuadrado = 16 + 9 = 25   ✗ exagera", 3)]),

E("s2_errores", "comparar", "Errores típicos al programar A*", [
  "Estos son los tres errores que más se cometen al pasar de Dijkstra a A estrella.",
  "Guardar F en costSoFar: la H se va sumando en cada paso y los costes se disparan. En costSoFar va solo G.",
  "Usar std less, o no poner comparador: la cola saca el más caro primero, y el enemigo elige caminos absurdos.",
  "Y no vaciar la frontera de A estrella en ResetPath: la búsqueda nueva se mezcla con la vieja."],
  pares=[("costSoFar[nx][ny] = g + (int)h;", "costSoFar[nx][ny] = g;", "guardar F", 1),
         ("std::priority_queue<std::pair<int, Vector2D>> q;", "... std::greater<std::pair<int, Vector2D>>> q;", "sin greater", 2),
         ("void ResetPath(start) { /* sin vaciar */ }", "frontierAStar = decltype(frontierAStar)();", "no vaciar", 3)]),

P("s2_q1", "Si la heurística H vale siempre cero, ¿a qué se parece A estrella?",
  ["A BFS", "A Dijkstra", "A ir en línea recta", "No funciona"], 1,
  "Con H igual a cero, F es igual a G: es exactamente Dijkstra."),
P("s2_q2", "Tu mapa es de casillas, y el enemigo solo se mueve en horizontal y vertical. ¿Qué heurística usas?",
  ["Manhattan", "Euclídea al cuadrado", "Ninguna", "Aleatoria"], 0,
  "Manhattan mide exactamente los pasos sin obstáculos, y nunca exagera. Con ella, A estrella encuentra el mejor camino."),

E("s2_cierre", "cierre", "Resumen de la clase 2", [
  "Repasemos.",
  "Dijkstra suma el coste de cada casilla, con una cola de prioridad que saca siempre la más barata. Recuerda std greater.",
  "A estrella ordena por F igual a G más H: lo pagado más lo que falta. Visita muchas menos casillas.",
  "Para tu mapa, Manhattan. Y en costSoFar, solo G.",
  "En la próxima clase usamos todo esto en tu primer enemigo: el que vuela."],
  items=[("Dijkstra: coste + cola de prioridad", 1), ("A*: F = G + H", 2), ("Manhattan · costSoFar = G", 3)],
  siguiente="Clase 3 · El enemigo volador"),
]

S3 = [
E("s3_portada", "portada", "El enemigo volador", [
  "Clase tres. Hoy programamos el primer enemigo: uno que vuela. Es el más sencillo, porque no le afecta la gravedad y puede ir por cualquier casilla libre.",
  "Aprenderás a calcular el camino sin teclas, a seguirlo suavemente, y a darle un comportamiento creíble: patrullar, perseguirte, y volver a casa si te escapas."],
  num=3, objetivos=[("Calcular el camino en el juego", 1), ("Seguir el camino volando", 1), ("Patrulla, persecución y vuelta", 1), ("Cada cuánto recalcular", 1)]),

E("s3_find", "codigo", "Del paso a paso al camino completo", [
  ("En el handout, PropagateAStar hace una sola expansión cada vez que pulsas una tecla. Tu juego no pulsa teclas.", {"hl": [1]}),
  ("Así que escribimos FindPath: reinicia la búsqueda desde el enemigo, y fija el destino.", {"hl": [3, 4]}),
  ("Y en un bucle, llama a PropagateAStar hasta que haya camino, o la frontera se vacíe, porque no hay forma de llegar.", {"hl": [5, 6, 7, 8, 9]}),
  ("El máximo de iteraciones es un seguro: si el jugador es inalcanzable en un mapa enorme, el juego no se congela.", {"hl": [5]})],
  archivo="Pathfinding.cpp",
  code="// PropagateAStar(h) = UNA expansión\n\nbool Pathfinding::FindPath(Vector2D from, Vector2D to, int maxIt) {\n    ResetPath(from); destination = to;\n    for (int i = 0; i < maxIt; ++i) {\n        if (!pathTiles.empty()) return true;\n        if (frontierAStar.empty()) return false;\n        PropagateAStar(MANHATTAN);\n    }\n    return !pathTiles.empty();\n}"),

E("s3_volar", "demo", "Seguir el camino volando", [
  ("Lo primero en el Start del volador: quitarle la gravedad con SetGravityScale a cero. Si no, caería como una piedra.", {"hl": [1, 2]}),
  ("Para moverse, mira la casilla siguiente del camino, la uno, porque la cero es donde ya está, y calcula su centro en píxeles.", {"hl": [4, 5, 6, 7, 8]}),
  ("La dirección es el vector desde el enemigo hasta ese centro, dividido por su longitud: una flecha de longitud uno.", {"hl": [9, 10, 11]}),
  ("Y la velocidad es esa dirección por la velocidad de vuelo. Con el margen de dos píxeles evitamos que tiemble al llegar.", {"hl": [12, 13, 14, 15]}),
  "Mira la animación: el volador rodea las paredes por el aire, siguiendo la línea verde, y recalcula el camino cuando tú te mueves."],
  demo="sdl_volador", archivo="FlyingEnemy.cpp",
  code="// Start: sin gravedad\nb2Body_SetGravityScale(pbody->body, 0.0f);\n\n// Update: hacia el centro de path[1]\nVector2D next = map->MapToWorld(\n    path[1].getX(), path[1].getY());\nfloat tx = next.getX() + 16;\nfloat ty = next.getY() + 16;\nfloat dx = tx - pos.getX();\nfloat dy = ty - pos.getY();\nfloat len = sqrtf(dx * dx + dy * dy);\nb2Vec2 v = { 0, 0 };\nif (len > 2)\n    v = { dx / len * speed, dy / len * speed };\nb2Body_SetLinearVelocity(pbody->body, v);"),

E("s3_estados", "demo", "Patrullar, perseguir y volver", [
  "Un enemigo que te persigue desde cualquier punto del nivel no es justo, ni creíble. Le damos tres estados.",
  ("Patrulla: va de un lado a otro cerca de su casa, sin buscarte.", {"hl": [3, 4, 5, 6]}),
  ("Persecución: cuando estás a menos de su distancia de visión, calcula el camino hasta ti y lo sigue.", {"hl": [7, 8, 9, 10, 11, 12, 13]}),
  ("Y vuelta: si te alejas demasiado, se rinde y vuelve por el camino más corto a su casa. Al llegar, patrulla otra vez.", {"hl": [14, 15, 16, 17]}),
  "Fíjate en el círculo de la animación: es su radio de visión. Cuando entras, el enemigo se pone en rojo y te persigue."],
  demo="sdl_estados", archivo="FlyingEnemy.cpp",
  code="enum class State { PATROL, CHASE, RETURN };\nswitch (state) {\ncase State::PATROL:\n    Patrol();\n    if (dist <= sight) state = State::CHASE;\n    break;\ncase State::CHASE:\n    if (repath.ReadSec() > 0.4f)\n    { FindPath(me, player); repath.Start(); }\n    FollowPath();\n    if (dist > sight * 1.5f)\n        state = State::RETURN;\n    break;\ncase State::RETURN:\n    FollowPath();   // camino a casa\n    if (me == homeTile) state = State::PATROL;\n    break;\n}"),

E("s3_hist", "calc", "Histéresis: no cambiar de opinión cada frame", [
  "Un detalle que hace que el enemigo parezca listo: la histéresis.",
  "Si empieza a perseguir a ocho casillas, y se rinde también a ocho, cuando estás justo en el límite cambia de estado en cada frame: persigue, se rinde, persigue, se rinde.",
  "La solución es usar dos distancias: empieza a perseguir a ocho, pero no se rinde hasta doce, una vez y media más.",
  "Así, una vez que te ha visto, no te suelta por un paso de nada."],
  lines=[("sight = 8 casillas", 0), ("✗ Empieza a 8 y se rinde a 8 → tiembla en el límite", 1), ("Empieza a 8 · se rinde a 8 × 1,5 = 12", 2), ("Una vez que te ve, no te suelta por un paso", 3)]),

E("s3_cada", "puntos", "Cada cuánto recalcular el camino", [
  "¿Cada cuánto hay que volver a calcular el camino? Tú te mueves, así que el camino viejo se queda anticuado.",
  "Calcularlo en cada frame es lo más exacto, pero también lo más caro, sobre todo con varios enemigos.",
  "Lo habitual es cada cero coma tres o cero coma cinco segundos, con un temporizador. No se nota al jugar.",
  "Otra opción es recalcular solo cuando el jugador cambia de casilla.",
  "Y con la tecla de debug, dibuja el camino de cada enemigo. Ver lo que piensa la inteligencia artificial te ahorra horas."],
  items=[("Cada frame", "exacto, pero caro", 1), ("Cada 0,3–0,5 s", "lo habitual, con un Timer", 2), ("Al cambiar de casilla", "solo cuando hace falta", 3), ("Debug: DrawPath", "ver lo que piensa la IA", 4)]),

P("s3_q1", "El volador cae al suelo nada más empezar. ¿Qué te falta?",
  ["Calcular el camino", "b2Body_SetGravityScale(body, 0)", "Más velocidad", "Un sensor"], 1,
  "Por defecto, todos los cuerpos dinámicos sienten la gravedad. Al volador hay que quitársela."),

E("s3_cierre", "cierre", "Resumen de la clase 3", [
  "Repasemos.",
  "FindPath llama a PropagateAStar en bucle, con un límite, hasta tener el camino.",
  "El volador no tiene gravedad y va hacia el centro de la siguiente casilla, con una dirección normalizada.",
  "Tres estados, patrulla, persecución y vuelta, con histéresis para no temblar.",
  "Y recalculamos el camino cada medio segundo, no cada frame.",
  "En la última clase, el reto de verdad: un enemigo que camina, con gravedad, y que salta en los bordes en vez de caerse."],
  items=[("FindPath con límite", 1), ("Volar: sin gravedad + dirección normalizada", 2), ("Estados + histéresis", 3), ("Recalcular cada 0,4 s", 4)],
  siguiente="Clase 4 · El enemigo que camina y salta"),
]

S4 = [
E("s4_portada", "portada", "El enemigo que camina y salta", [
  "Última clase, y la más interesante. Un enemigo que camina por las plataformas, con gravedad, y que cuando llega a un borde, salta en vez de caerse.",
  "Veremos por qué no sirve el camino del volador, cómo construir un grafo especial para caminantes, con saltos, y cómo programar el salto para que caiga justo donde debe.",
  "Al final, tendrás un enemigo que te persigue de plataforma en plataforma."],
  num=4, objetivos=[("Por qué el caminante es distinto", 1), ("Casillas de pie y saltos", 1), ("Detectar un borde y saltar", 2), ("Seguir el camino saltando", 2)]),

E("s4_problema", "demo", "Por qué no vale el camino del volador", [
  "Si al caminante le das el camino del volador, intentará ir por el aire. Pero tiene gravedad.",
  "Mira la animación: el camino sube por encima del hueco, el caminante lo intenta, y se cae al vacío.",
  "El problema es que el grafo del volador tiene casillas donde el caminante no se puede sostener: todas las del aire.",
  "Necesitamos un grafo distinto, solo con los sitios donde un caminante puede estar de pie, y con las conexiones que de verdad puede recorrer: andar, y saltar."],
  demo="sdl_cae", archivo="WalkingEnemy.cpp",
  code="// El camino del volador pasa por el aire:\n//   . . . ^ ^ ^ . . .\n// El caminante tiene gravedad:\n//   sigue el camino... y se cae.\n\n// Solución: un grafo SOLO con\n// casillas donde se puede estar de pie"),

E("s4_pie", "codigo", "Casillas donde se puede estar de pie", [
  ("Una casilla es buena para un caminante si se cumplen dos cosas. La primera: la casilla está libre, no es pared.", {"hl": [4]}),
  ("La segunda: justo debajo hay suelo sólido. Si debajo hay aire, el caminante se caería.", {"hl": [5]}),
  ("Las llamamos casillas de pie. En la animación son los puntos verdes, siempre encima de una plataforma.", {"hl": [1, 2]}),
  "Fíjate: es la misma idea que el IsWalkable de la clase uno, pero con una condición más."],
  archivo="Pathfinding.cpp",
  code="// ¿Puede estar de pie en (x, y)?\nbool Pathfinding::IsStandable(int x, int y)\n{\n    return IsWalkable(x, y)          // libre\n        && IsSolid(x, y + 1);        // suelo debajo\n}"),

E("s4_grafo", "demo", "Los vecinos de un caminante: andar y saltar", [
  "Ahora, las conexiones. Desde una casilla de pie, un caminante puede hacer dos cosas.",
  "Andar: a la casilla de pie de su izquierda o de su derecha, en la misma altura. Son las líneas rectas.",
  "Y saltar: a casillas de pie cercanas, hasta tres casillas de lado, dos hacia arriba, o algunas hacia abajo. Son los arcos naranjas.",
  "Un salto solo es válido si el arco no choca con una pared por el camino. Lo comprobamos mirando varios puntos de la parábola.",
  "Lo que nunca hacemos es conectar con el vacío. Así, el enemigo nunca elige caerse: si hay un hueco, lo salta."],
  demo="sdl_grafo", archivo="Pathfinding.cpp",
  code="// Vecinos de un caminante en (x, y):\n// 1) andar: (x-1, y) y (x+1, y) si son de pie\n// 2) saltar: (x+dx, y+dy) si es de pie,\n//    con |dx| <= 3, dy entre -2 y +3,\n//    y el arco no choca con paredes\n// coste: andar = 1, saltar = 2 + |dx|"),

E("s4_vecinos", "codigo", "WalkerNeighbors en C++", [
  ("Así quedan los vecinos en código. Empezamos con los dos de andar, si son casillas de pie.", {"hl": [4, 5]}),
  ("Luego recorremos los posibles saltos: de menos tres a tres en horizontal, y de menos dos a tres en vertical.", {"hl": [6, 7]}),
  ("Si el destino es de pie, y el arco del salto está despejado, es un vecino. Lo guardamos marcando que es un salto.", {"hl": [9, 10, 11]}),
  ("En A estrella, el coste de un salto es mayor que andar. Así el enemigo solo salta cuando de verdad compensa.", {"hl": [12]}),
  "El resto de A estrella no cambia nada: solo le damos otros vecinos."],
  archivo="Pathfinding.cpp",
  code="std::vector<Move> Pathfinding::WalkerNeighbors(int x, int y)\n{\n    std::vector<Move> out;\n    if (IsStandable(x - 1, y)) out.push_back({ x - 1, y, false, 1 });\n    if (IsStandable(x + 1, y)) out.push_back({ x + 1, y, false, 1 });\n    for (int dx = -3; dx <= 3; ++dx)\n        for (int dy = -2; dy <= 3; ++dy) {\n            if (dx == 0 || (abs(dx) == 1 && dy == 0)) continue;\n            if (IsStandable(x + dx, y + dy) &&\n                ArcIsClear(x, y, x + dx, y + dy))\n                out.push_back({ x + dx, y + dy, true,\n                                2 + abs(dx) });   // coste\n        }\n    return out;\n}"),

E("s4_borde", "demo", "Detectar un borde y saltar", [
  "Antes de perseguirte, el caminante patrulla. Y aquí aparece la pregunta: ¿qué hace cuando llega al borde de una plataforma?",
  ("Para saberlo, mira la casilla que tiene delante y abajo. Si ahí no hay suelo, está en un borde.", {"hl": [1, 2, 3, 4]}),
  ("Entonces busca, delante, una casilla de pie a la que pueda saltar: a una, dos o tres casillas, a la misma altura o más abajo.", {"hl": [6, 7]}),
  ("Si la encuentra, salta hacia ella. Si no hay ninguna, se da la vuelta. Nunca se cae.", {"hl": [8, 9, 10]}),
  "Míralo en la animación: salta el primer hueco, porque hay plataforma al otro lado, y en el último borde, donde no hay nada, se da la vuelta."],
  demo="sdl_borde", archivo="WalkingEnemy.cpp",
  code="int ax = tx + dir;          // casilla delante\n// ¿hay suelo delante-abajo?\nbool edge = !IsSolid(ax, ty + 1);\nif (onGround && edge)\n{\n    Vector2D land;\n    if (FindLanding(tx, ty, dir, land))\n        Jump(land);   // hay dónde caer: salta\n    else\n        dir = -dir;   // no: da la vuelta\n}"),

E("s4_salto", "calc", "La física del salto, con números", [
  "Ahora, el salto. Queremos que caiga justo en la casilla elegida. Usaremos unidades de casillas para que las cuentas sean fáciles.",
  "La gravedad es cuarenta casillas por segundo al cuadrado. Saltamos siempre con la misma velocidad hacia arriba: catorce casillas por segundo, hacia la y negativa.",
  "Eso nos da una altura máxima de catorce al cuadrado entre dos por cuarenta: unas dos coma cuatro casillas. Suficiente para subir dos.",
  "Para un salto de tres casillas a la misma altura, el tiempo en el aire es dos por catorce entre cuarenta: cero coma siete segundos.",
  "Y la velocidad horizontal es la distancia entre el tiempo: tres entre cero coma siete, unas cuatro coma tres casillas por segundo. Así cae justo donde queremos."],
  lines=[("g = 40 casillas/s²   ·   v_salto = 14 casillas/s (hacia arriba)", 1), ("Altura máx = 14² / (2 · 40) ≈ 2,4 casillas", 2),
         ("Salto de 3 casillas al mismo nivel: t = 2 · 14 / 40 = 0,7 s", 3), ("vx = 3 / 0,7 ≈ 4,3 casillas/s", 4)]),

E("s4_jump", "codigo", "Jump: el salto en Box2D 3", [
  ("Así es la función Jump. Solo se puede saltar si estás en el suelo: si no, saltaría en el aire sin parar.", {"hl": [3]}),
  ("Calculamos el tiempo en el aire con la fórmula de la parábola, para la diferencia de altura del destino.", {"hl": [4, 5, 6]}),
  ("La velocidad horizontal es la distancia entre ese tiempo.", {"hl": [7]}),
  ("Y fijamos las dos velocidades de golpe con SetLinearVelocity. Recuerda: hacia arriba es la y negativa.", {"hl": [8, 9]}),
  ("onGround pasa a falso, y volverá a verdadero cuando el contacto con una plataforma nos diga que hemos aterrizado.", {"hl": [10]})],
  archivo="WalkingEnemy.cpp",
  code="void WalkingEnemy::Jump(Vector2D land)   // en casillas\n{\n    if (!onGround) return;\n    float dx = land.getX() - tileX, dy = land.getY() - tileY;\n    float v0 = jumpSpeed;   // 14 casillas/s\n    float t = (v0 + sqrtf(v0 * v0 + 2 * g * dy)) / g;\n    float vx = dx / t;\n    b2Body_SetLinearVelocity(pbody->body,\n        { TILES_TO_METERS(vx), TILES_TO_METERS(-v0) });\n    onGround = false;\n}"),

E("s4_seguir", "codigo", "Seguir el camino: andar o saltar", [
  ("Al perseguirte, el caminante sigue su camino de casillas de pie. En cada frame mira el siguiente paso.", {"hl": [1, 2]}),
  ("Si es un paso de andar, se mueve en horizontal hacia el centro de esa casilla, y deja la velocidad vertical a la gravedad.", {"hl": [3, 4, 5, 6, 7]}),
  ("Si es un salto, primero se coloca en el centro de su casilla, para despegar siempre desde el mismo sitio, y entonces salta.", {"hl": [8, 9, 10]}),
  ("Y solo recalcula el camino cuando está en el suelo. En el aire no puede cambiar de idea.", {"hl": [12]})],
  archivo="WalkingEnemy.cpp",
  code="if (path.size() < 2) return;\nMove next = path[1];\nif (!next.jump) {                        // andar\n    float tx = CenterX(next.x);\n    b2Vec2 v = b2Body_GetLinearVelocity(pbody->body);\n    v.x = (tx > x + 2) ? walk : (tx < x - 2) ? -walk : 0;\n    b2Body_SetLinearVelocity(pbody->body, v);   // v.y intacta\n} else if (onGround) {                  // saltar\n    if (fabsf(x - CenterX(tileX)) > 3) MoveToCenter();\n    else Jump({ next.x, next.y });\n}\nif (onGround && repath.ReadSec() > 0.4f) Repath();"),

E("s4_caza", "demo", "El caminante en acción", [
  "Y aquí lo tienes todo junto. El jugador se mueve por el nivel, y el caminante lo persigue.",
  "Los puntos verdes son sus casillas de pie, y la línea, su camino: tramos rectos para andar, y arcos para saltar.",
  "Fíjate en los huecos: en lugar de caerse, el caminante se coloca, salta, y aterriza justo en la plataforma siguiente.",
  "Y cuando el jugador sube a una plataforma más alta, el camino incluye un salto hacia arriba.",
  "Esto es pathfinding de verdad en un plataformas: el mismo A estrella, con un grafo pensado para alguien que camina y salta."],
  demo="sdl_caminante", archivo="WalkingEnemy.cpp",
  code="// Cada frame:\n// 1. ¿En el suelo? → recalcula cada 0,4 s\n//    (A* con WalkerNeighbors)\n// 2. Siguiente paso:\n//    andar → solo velocidad x\n//    saltar → centrar + Jump()\n// 3. Patrulla: en un borde,\n//    salta si hay dónde caer,\n//    si no, da la vuelta"),

E("s4_errores", "comparar", "Si el caminante falla…", [
  "Y por si algo falla, estos son los problemas típicos del caminante.",
  "Flota en el aire, o cae muy despacio: estás poniendo la velocidad vertical a cero en cada frame. Lee la velocidad actual y cambia solo la x.",
  "Salta sin parar, incluso en el aire: no compruebas onGround antes de saltar.",
  "Se queda corto o se pasa en los saltos: el tiempo en el aire no tiene en cuenta la diferencia de altura, o mezclas casillas con metros."],
  pares=[("b2Body_SetLinearVelocity(body, { vx, 0 });", "v = GetLinearVelocity(); v.x = vx; Set(v);", "flota", 1),
         ("if (edge) Jump(land);", "if (onGround && edge) Jump(land);", "salta en el aire", 2),
         ("vx = dx / 0.7f;  // siempre igual", "t = (v0 + sqrtf(v0*v0 + 2*g*dy)) / g; vx = dx / t;", "no acierta", 3)]),

P("s4_q1", "El caminante llega al borde de una plataforma y delante, a dos casillas, hay otra plataforma a la misma altura. ¿Qué hace?",
  ["Se cae al hueco", "Salta hacia ella", "Se queda quieto para siempre", "Se teletransporta"], 1,
  "Ve que no hay suelo delante, busca una casilla de pie a su alcance, la encuentra, y salta."),
P("s4_q2", "¿Qué dos condiciones hacen que una casilla sea de pie?",
  ["Que esté libre y tenga suelo debajo", "Que tenga agua", "Que esté cerca del jugador", "Que sea una pared"], 0,
  "Libre, para poder estar en ella, y con suelo sólido justo debajo, para no caerse."),

E("s4_cierre", "cierre", "Resumen final", [
  "Y con esto, terminamos la serie. Repasemos.",
  "El mapa es un grafo, y BFS, Dijkstra y A estrella buscan caminos en él. Para tu juego, A estrella con Manhattan.",
  "El volador no tiene gravedad, sigue el camino por el aire, y tiene estados con histéresis.",
  "El caminante usa otro grafo: casillas de pie, conectadas andando y saltando, sin conexiones al vacío.",
  "En los bordes, salta si hay dónde caer y, si no, se da la vuelta. Y el salto se calcula para caer justo en su sitio.",
  "Ahora, abre tu proyecto, y programa a tus dos enemigos paso a paso. Debajo del vídeo tienes los apuntes con todo el código. ¡Mucho ánimo!"],
  items=[("Mapa = grafo · A* + Manhattan", 1), ("Volador: sin gravedad + estados", 2), ("Caminante: casillas de pie + saltos", 3), ("Borde: salta o da la vuelta", 4)],
  siguiente="Programa tus dos enemigos"),
]

CLASES = [
  {"num": 1, "titulo": "El mapa como grafo y BFS", "escenas": S1},
  {"num": 2, "titulo": "Dijkstra y A*", "escenas": S2},
  {"num": 3, "titulo": "El enemigo volador", "escenas": S3},
  {"num": 4, "titulo": "El enemigo que camina y salta", "escenas": S4},
]
HABLA = HB + [("IsWalkable", "is wókable"), ("IsStandable", "is stándable"), ("IsSolid", "is sólid"), ("WorldToMap", "world tu map"), ("MapToWorld", "map tu world"),
  ("PropagateBFS", "propagate be efe ese"), ("PropagateAStar", "propagate a estrella"), ("ComputePath", "compiut path"), ("FindPath", "faind path"), ("ResetPath", "reset path"),
  ("MovementCost", "movement cost"), ("costSoFar", "cost so far"), ("WalkerNeighbors", "wóker néibors"), ("SetGravityScale", "set gravity scale"),
  ("BFS", "be efe ese"), ("Tiled", "táild"), ("gid", "ge i de"), ("std", "estándar"), ("onGround", "on graund"), ("Jump", "yamp"), ("breadcrumbs", "bredcrams"),
  ("greater", "gréiter"), ("less", "les"), ("reverse", "reverse"), ("pop", "pop"), ("front", "front"), ("priority queue", "práiority kiu")]
