# -*- coding: utf-8 -*-
# Versión 3 del curso: clases 1-5 de guion.py + analogías + preguntas de repaso, y clases 0 y 6 nuevas.
import copy
from guion import E, CLASES as BASE, HABLA as HABLA_BASE

CLASES5 = copy.deepcopy(BASE)
por_id = {e["id"]: e for cl in CLASES5 for e in cl["escenas"]}

# ---------- 1. Analogías y consejos al final de las escenas (al final para no mover índices) ----------
EXTRA = {
 "c1_motor": ["Una forma de imaginarlo: Box2D es el árbitro de un partido. Sabe dónde está cada jugador y aplica las reglas, pero no pinta el campo. Pintar es trabajo tuyo, con Raylib."],
 "c1_metros": ["Un truco para no equivocarte: dentro de la física, piensa siempre en metros. Solo al dibujar pasas a píxeles. Si ves un número como cuatrocientos dentro de una función de Box2D, sospecha: seguramente falta PIXEL_TO_METERS."],
 "c1_cuerpos": ["Si dudas qué tipo elegir, hazte tres preguntas. ¿No se mueve nunca? Estático. ¿Lo mueve la física, con choques y fuerzas? Dinámico. ¿Lo muevo yo a una velocidad fija, y nada lo puede parar? Cinemático."],
 "c1_fixtures": ["Una analogía: el cuerpo es el esqueleto invisible, con su posición y su velocidad. El fixture es la piel: la forma que toca a los demás, y el material del que está hecha."],
 "c1_step": ["Imagina un cuaderno de dibujos animados que pasas con el dedo: cada página es un Step. Si pasas las páginas más rápido, la animación va más rápida. Por eso cada paso tiene que durar siempre lo mismo."],
 "c2_vec": ["No hace falta memorizar fórmulas. Piensa siempre en flechas: sumar es encadenar flechas, la longitud es lo que mide la flecha, y normalizar es quedarte solo con hacia dónde apunta."],
 "c2_dot": ["Si te cuesta, imagina que el sol está justo encima de la línea de u. b2Dot es la longitud de la sombra que v deja sobre esa línea. Negativa si la sombra cae hacia atrás."],
 "c2_mover": ["Una analogía con un carrito del supermercado: la fuerza es empujarlo sin parar; el impulso es darle un golpe seco; y SetLinearVelocity es cogerlo con la mano y moverlo exactamente a la velocidad que tú quieras."],
 "c3_cenital": ["Piénsalo así: en un juego visto de lado, la gravedad pega las cosas al suelo y la fricción las frena. Visto desde arriba, para Box2D el suelo no existe. Por eso tenemos que fabricar su efecto nosotros."],
 "c3_agarre": ["Haz la prueba con un coche de juguete: si lo empujas de lado sobre una alfombra, las ruedas no giran en esa dirección y casi no se mueve. Eso es exactamente lo que imita este impulso."],
 "c3_derrape": ["Fíjate en algo bonito: en una curva, el agarre que hace falta crece con la velocidad. Por eso, despacio, el coche gira perfecto, y deprisa se supera el límite y aparece el derrape. Igual que en un coche de verdad."],
 "c3_motor": ["Dos pistas por si algo falla. Si el coche gira estando parado, te falta multiplicar por el factor. Si gira al revés yendo hacia delante, revisa el signo de la condición de marcha atrás."],
 "c4_contactos": ["Una analogía: el listener es un timbre. Box2D lo hace sonar cada vez que dos cosas se tocan, y tú decides qué pasa cuando suena."],
 "c4_sensores": ["Un sensor es como el arco detector de un aeropuerto: sabe que has pasado, pero no te frena."],
 "c4_filtros": ["Un truco para leer las máscaras: cada bit es un nombre en una lista de invitados. Un fixture solo choca con los que están en su lista, y además él tiene que estar en la lista del otro."],
 "c5_ia": ["Es como bajar una pista de esquí siguiendo las balizas: siempre miras la siguiente, giras hacia ella, y cuando la pasas, buscas la próxima."],
 "c5_rayos": ["Funciona como los bigotes de un gato: si rozan algo por un lado, el gato se aparta hacia el otro."],
}
for k, frases in EXTRA.items():
    por_id[k]["frases"] = por_id[k]["frases"] + frases

# ---------- 2. Preguntas de repaso ----------
def P(id, pregunta, opciones, correcta, porque):
    letras = "ABCD"
    return E(id, "pregunta", "Pregunta de repaso", [
        "Pregunta de repaso. " + pregunta,
        ("Pausa el vídeo si quieres pensarlo. Cuento hasta cinco.", {"silencio": 5.0}),
        f"La respuesta correcta es la {letras[correcta]}: {opciones[correcta]}.",
        porque],
        pregunta=pregunta, opciones=opciones, correcta=correcta, revela=2)

def inserta_antes(cl_num, antes_de, escenas):
    cl = CLASES5[cl_num - 1]["escenas"]
    i = next(j for j, e in enumerate(cl) if e["id"] == antes_de)
    cl[i:i] = escenas

inserta_antes(1, "c1_cuerpos", [P("c1_q1", "Tienes una caja de ochenta por cuarenta píxeles, y la escala es de cincuenta píxeles por metro. ¿Qué le pasas a SetAsBox?",
    ["(80, 40)", "(1,6 ; 0,8)", "(0,8 ; 0,4)", "(40, 20)"], 2,
    "Ochenta entre cincuenta es uno coma seis metros, y cuarenta entre cincuenta, cero coma ocho. Y como SetAsBox quiere mitades, le pasas cero coma ocho y cero coma cuatro.")])
inserta_antes(1, "c1_cierre", [P("c1_q2", "¿Por qué tu física iría el doble de rápido en un monitor de ciento veinte hercios?",
    ["Porque Box2D detecta el monitor", "Porque haces un Step de un sesentavo en cada frame, y hay el doble de frames", "Porque la gravedad cambia", "No iría más rápido"], 1,
    "Cada Step avanza siempre un sesentavo de segundo. Con el doble de frames, el doble de pasos: el doble de tiempo simulado. Se arregla con SetTargetFPS o con el acumulador.")])
inserta_antes(2, "c2_mover", [P("c2_q1", "u es uno, cero, y v es menos tres, dos. ¿Cuánto vale b2Dot de u y v?",
    ["3", "-3", "2", "-1"], 1,
    "Uno por menos tres, más cero por dos: menos tres. Es negativo porque v va en contra de u.")])
inserta_antes(2, "c2_cierre", [P("c2_q2", "Quieres que el coche salte hacia delante una sola vez al pisar un turbo. ¿Qué usas?",
    ["ApplyForceToCenter, una vez", "ApplyLinearImpulse, una vez", "SetAngularDamping", "Una fuerza muy pequeña cada frame"], 1,
    "Un cambio de velocidad instantáneo es un impulso. Una fuerza aplicada solo un frame apenas mueve el coche.")])
inserta_antes(3, "c3_derrape", [P("c3_q1", "Tu coche gira, pero sigue deslizando en la dirección vieja, como sobre hielo. ¿Qué te falta?",
    ["Más fuerza de motor", "Cancelar la velocidad lateral con un impulso", "Gravedad", "Más masa"], 1,
    "Sin agarre, nada elimina la velocidad lateral. El impulso de menos m por v lateral es lo que hace que el coche vaya hacia donde apunta.")])
inserta_antes(3, "c3_cierre", [P("c3_q2", "Quieres que el coche derrape más mientras pulsas el freno de mano. ¿Qué haces?",
    ["Subir max_lateral_dv", "Multiplicar el límite del impulso lateral por 0,25", "Subir la masa", "Bajar la velocidad máxima"], 1,
    "Un límite más bajo deja más velocidad lateral sin corregir, y la parte de atrás se cruza.")])
inserta_antes(4, "c4_tiempos", [P("c4_q1", "Hay cuatro checkpoints, del cero al tres. El coche acaba de tocar el tres, que era el siguiente. ¿Cuánto vale ahora next_checkpoint?",
    ["4", "0", "3", "1"], 1,
    "Tres más uno es cuatro, y cuatro módulo cuatro es cero: ahora le toca la meta.")])
inserta_antes(4, "c4_cierre", [P("c4_q2", "El coche toca una moneda y se dispara OnCollision. ¿Qué haces con la moneda?",
    ["DestroyBody en ese mismo momento", "Marcarla, y borrarla en Update", "Nada, Box2D la borra", "Moverla con SetTransform ahí mismo"], 1,
    "Dentro del callback el mundo está bloqueado. Se apunta, y se hace después del Step.")])
inserta_antes(5, "c5_ajustar", [P("c5_q1", "GetLocalPoint del waypoint te da menos dos, menos cinco. ¿Hacia dónde tiene que girar el rival?",
    ["A la derecha", "A la izquierda", "Recto, sin girar", "Marcha atrás"], 1,
    "La x negativa significa que el objetivo está a la izquierda, y la y negativa, que está delante. El ángulo sale negativo: volante a la izquierda.")])
inserta_antes(5, "c5_cierre", [P("c5_q2", "El rival hace zigzag en todas las rectas. ¿Qué ajustas primero?",
    ["Subir la ganancia", "Bajar la ganancia", "Subir la masa", "Quitar los waypoints"], 1,
    "Una ganancia alta corrige de más: se pasa de un lado al otro. Bajándola, corrige con suavidad.")])

# ---------- 3. Clase 0: antes de empezar ----------
C0 = [
E("c0_portada", "portada", "Antes de empezar", [
  "Hola. Antes de entrar en la física, esta clase cero te da todo lo que necesitas para entender el resto del curso sin atascarte.",
  "Veremos cómo funciona por dentro un juego en tiempo real, cómo son las coordenadas de la pantalla, cómo está organizado el handout, y cómo leer su código C++.",
  "Si alguna vez, más adelante, algo no te cuadra, vuelve a esta clase. Aquí están las bases."],
  num=0, objetivos=[("El bucle del juego", 1), ("Coordenadas de pantalla", 1), ("Cómo es el handout", 1), ("Leer su C++", 1)]),

E("c0_bucle", "demo", "El bucle del juego", [
  "Un videojuego no es como una película. Es un bucle que se repite sesenta veces por segundo, siempre con los mismos tres pasos.",
  ("Primero, leer la entrada: qué teclas están pulsadas ahora mismo.", {"hl": [3]}),
  ("Segundo, actualizar: mover las cosas, simular la física, comprobar las reglas del juego.", {"hl": [4]}),
  ("Y tercero, dibujar: pintar todo en su sitio nuevo.", {"hl": [5]}),
  "Cada vuelta del bucle es un frame. Mira el contador de la animación: en un segundo hay sesenta vueltas.",
  "La física de Box2D vive en el segundo paso. Y como el bucle se repite tan rápido, pequeños cambios en cada frame se ven como movimiento continuo."],
  demo="bucle", archivo="main.cpp",
  code="while (!WindowShouldClose())\n{\n    LeerInput();     // teclas\n    Actualizar();    // física + reglas\n    Dibujar();       // pantalla\n}"),

E("c0_coords", "demo", "Coordenadas de pantalla", [
  "En la pantalla, el punto cero, cero está arriba a la izquierda.",
  "La x crece hacia la derecha, como en el colegio. Pero la y crece hacia abajo, al revés que en matemáticas.",
  "Por eso, en todo el curso, arriba es la y negativa. Si quieres que algo suba, su velocidad en y es negativa.",
  "Y en tu juego de carreras, el morro del coche, en su sistema local, apunta hacia cero, menos uno: hacia arriba.",
  "Los ángulos también giran al revés de lo que esperas: un ángulo positivo gira en el sentido de las agujas del reloj."],
  demo="coords", archivo="Coordenadas",
  code="// (0, 0) = esquina superior izquierda\n// x crece hacia la derecha\n// y crece hacia ABAJO\n\nb2Vec2 arriba(0.0f, -1.0f);\nb2Vec2 abajo(0.0f, 1.0f);\nb2Vec2 derecha(1.0f, 0.0f);"),

E("c0_handout", "puntos", "Cómo está organizado el handout", [
  "El handout de física divide el juego en módulos. Cada módulo se encarga de una cosa.",
  "Application es el jefe: crea todos los módulos y llama a sus funciones en orden, en cada vuelta del bucle.",
  "ModulePhysics es el que habla con Box2D: crea el mundo, los cuerpos, hace el Step, y escucha los choques.",
  "ModuleGame, o la escena, es tu juego: crea el coche y el circuito, lee las teclas, y decide qué pasa cuando algo choca.",
  "Y cada módulo tiene las mismas fases: Init y Start al arrancar, PreUpdate, Update y PostUpdate en cada frame, y CleanUp al cerrar."],
  items=[("Application", "crea los módulos y los llama en orden", 1), ("ModulePhysics", "mundo de Box2D, cuerpos, Step, choques", 2),
         ("ModuleGame", "tu juego: coche, circuito, reglas", 3), ("Fases", "Start · PreUpdate · Update · PostUpdate · CleanUp", 4)]),

E("c0_flecha", "codigo", "Leer el C++ del handout", [
  ("Vamos a leer una línea típica del handout, palabra por palabra. App es un puntero a la aplicación.", {"hl": [1]}),
  ("La flecha se usa con punteros: App flecha physics significa el módulo de física que está dentro de la aplicación.", {"hl": [1]}),
  ("Y CreateRectangle es una función de ese módulo, que crea un cuerpo y te devuelve un PhysBody.", {"hl": [1]}),
  ("El punto, en cambio, se usa con objetos que no son punteros, como un b2Vec2: v punto x.", {"hl": [3, 4]}),
  ("La f después de un número, como en cero coma cinco f, solo indica que es un float, un número con decimales.", {"hl": [6]}),
  ("Y Car dos puntos dos puntos Drive significa: la función Drive que pertenece a la clase Car.", {"hl": [8]})],
  archivo="ModuleGame.cpp", code="PhysBody* body = App->physics->CreateRectangle(x, y, w, h);\n\nb2Vec2 v = body->body->GetLinearVelocity();\nfloat vx = v.x;              // punto: no es puntero\n\nfloat half = 0.5f;           // f = float\n\nvoid Car::Drive(float throttle) { ... }"),

E("c0_physbody", "puntos", "PhysBody: el puente con Box2D", [
  "Una pieza que verás en todas partes es PhysBody. Es una clase pequeña del handout que hace de puente entre tu juego y Box2D.",
  "Dentro guarda el b2Body de Box2D, el de verdad, al que le aplicas fuerzas e impulsos.",
  "También guarda el ancho y el alto en píxeles, para dibujar, y funciones cómodas como GetPosition, que ya te da la posición en píxeles.",
  "Y un listener: el módulo al que hay que avisar cuando este cuerpo choque.",
  "Cuando en el código veas pbody flecha body, es eso: del PhysBody, saca el cuerpo de Box2D."],
  items=[("PhysBody", "puente entre tu juego y Box2D", 0), ("body", "el b2Body real: fuerzas, impulsos", 1), ("width, height, GetPosition()", "datos en píxeles para dibujar", 2), ("listener", "a quién avisar en un choque", 3)]),

E("c0_como", "puntos", "Cómo sacarle partido al curso", [
  "Y por último, cómo estudiar con este curso para entenderlo todo a la primera.",
  "Mira cada clase entera una vez, sin pausar, para tener la idea general.",
  "Después, vuelve a cada capítulo, pausa en el código y léelo línea a línea. Las líneas que se iluminan son las que se están explicando.",
  "En las preguntas de repaso, pausa de verdad y contesta antes de ver la respuesta. Equivocarse ahí es como mejor se aprende.",
  "Y al terminar cada clase, haz los ejercicios de la app y escribe el código en tu proyecto. Debajo de cada vídeo tienes los apuntes con todo el texto."],
  items=[("1. Mira la clase entera", "para la idea general", 1), ("2. Repasa por capítulos", "pausa y lee el código resaltado", 2), ("3. Contesta las preguntas", "antes de ver la respuesta", 3), ("4. Practica y programa", "app + tu proyecto + apuntes", 4)]),

P("c0_q1", "Quieres que un objeto suba por la pantalla. ¿Cómo debe ser su velocidad en y?",
  ["Positiva", "Negativa", "Cero", "Da igual"], 1,
  "En pantalla, la y crece hacia abajo. Subir es ir hacia la y negativa."),

E("c0_cierre", "cierre", "Resumen de la clase 0", [
  "Repasemos.",
  "Un juego es un bucle de tres pasos: leer, actualizar y dibujar, sesenta veces por segundo.",
  "En pantalla, la y crece hacia abajo: arriba es negativo.",
  "El handout tiene módulos: Application, ModulePhysics y ModuleGame, y PhysBody hace de puente con Box2D.",
  "La flecha es para punteros, el punto para objetos, y la f marca los float.",
  "Ya tienes las bases. En la clase uno empezamos con Box2D."],
  items=[("Bucle: leer · actualizar · dibujar", 1), ("Pantalla: y hacia abajo", 2), ("Módulos y PhysBody", 3), ("->, . y la f de float", 4)],
  siguiente="Clase 1 · Los cimientos de Box2D"),
]

# ---------- 4. Clase 6: monta el coche paso a paso ----------
C6 = [
E("c6_portada", "portada", "Monta tu coche paso a paso", [
  "Última clase. Hasta ahora has visto cada pieza por separado. Hoy las juntamos y montamos el coche completo, en orden.",
  "En cada paso te diré qué código añadir, qué deberías ver al probarlo, y qué revisar si no funciona.",
  "Si sigues esta clase con tu proyecto abierto, al terminar tendrás un coche que acelera, gira, frena y derrapa."],
  num=6, objetivos=[("La clase Car", 1), ("Montaje en 5 pasos", 1), ("Probar cada paso", 2), ("Si algo falla", 2)]),

E("c6_clase", "codigo", "La clase Car", [
  ("Empezamos por el archivo Car punto h. Esta es la estructura mínima del coche.", {"hl": [1, 2, 3]}),
  ("Guarda un puntero a su PhysBody, que es su cuerpo en Box2D.", {"hl": [4]}),
  ("Los parámetros que ajustarás después: aceleración del motor, velocidad máxima, agarre, giro, arrastre, y si el freno de mano está pulsado.", {"hl": [6, 7, 8, 9, 10, 11]}),
  ("Y las funciones: las que leen la física, y las del paso a paso, y Update, que las llama en orden.", {"hl": [13, 14, 15, 16, 17, 18, 19, 20]})],
  archivo="Car.h",
  code="class Car\n{\npublic:\n    PhysBody* pbody = nullptr;\n\n    float engine_accel = 14.0f;\n    float max_speed = 9.0f;\n    float max_lateral_dv = 0.9f;\n    float turn_speed = 3.0f;\n    float drag = 0.35f;\n    bool handbrake = false;\n\n    b2Vec2 GetForward() const;\n    b2Vec2 GetRight() const;\n    float GetForwardSpeed() const;\n    b2Vec2 GetLateralVelocity() const;\n    void UpdateFriction();\n    void Drive(float throttle);\n    void Steer(float steer);\n    void Update(float throttle, float steer);\n};"),

E("c6_crear", "codigo", "Crear el cuerpo del coche", [
  ("En el Start de tu escena, creas el cuerpo con CreateRectangle: unos veinticuatro por cuarenta píxeles.", {"hl": [1, 2]}),
  ("Le das amortiguación angular para que no gire sin parar tras un choque.", {"hl": [3]}),
  ("Y lo enlazas con la escena como listener, para enterarte de sus choques.", {"hl": [4]}),
  ("Por último, el mundo sin gravedad. Recuerda: vista desde arriba, gravedad cero.", {"hl": [6, 7]}),
  "Qué deberías ver: con el modo debug activado, un rectángulo quieto en el centro del circuito. Si cae hacia abajo, la gravedad no es cero."],
  archivo="ModuleGame.cpp",
  code="car.pbody = App->physics->CreateRectangle(\n    400, 300, 24, 40);\ncar.pbody->body->SetAngularDamping(3.0f);\ncar.pbody->listener = this;\n\n// en ModulePhysics::Start\nworld = new b2World(b2Vec2(0.0f, 0.0f));"),

E("c6_montaje", "demo", "Montaje en cinco pasos", [
  ("Paso uno, sin nada: si empujas el coche, se desliza para siempre, y si gira, sigue patinando. Es lo que ves ahora.", {"hl": [3]}),
  ("Paso dos, el agarre con UpdateFriction: el coche deja de deslizar de lado. Al girar, va hacia donde apunta.", {"hl": [4]}),
  ("Paso tres, el motor con Drive: acelera hasta su velocidad máxima, y al soltar frena poco a poco por el arrastre.", {"hl": [5]}),
  ("Paso cuatro, la dirección con Steer: gira solo si se mueve, más rápido cuanta más velocidad.", {"hl": [6]}),
  ("Paso cinco, el límite del agarre: en curvas rápidas y con freno de mano, derrapa y deja marcas.", {"hl": [4]}),
  "Hazlo así, de uno en uno, y prueba después de cada paso. Si algo se rompe, sabrás exactamente qué paso lo ha roto."],
  demo="montaje",
  code="void Car::Update()\n{\n    // 1: nada (patina)\n    UpdateFriction();   // 2 y 5\n    Drive(throttle);    // 3\n    Steer(steer);       // 4\n}"),

E("c6_control", "codigo", "Leer las teclas", [
  ("El control traduce las teclas a dos números entre menos uno y uno. Empiezan a cero cada frame.", {"hl": [1, 2]}),
  ("Flecha arriba, acelerar. Flecha abajo, frenar o marcha atrás.", {"hl": [3, 4]}),
  ("Izquierda y derecha, el volante. Fíjate en IsKeyDown: es verdad mientras la tecla esté pulsada.", {"hl": [5, 6]}),
  ("Y el freno de mano, con la barra espaciadora.", {"hl": [7]}),
  ("Luego se llama al Update del coche con esos valores. Para un rival, en vez de teclas, estos números los pone la IA.", {"hl": [9]})],
  archivo="ModuleGame.cpp",
  code="float throttle = 0.0f;\nfloat steer = 0.0f;\nif (IsKeyDown(KEY_UP))    throttle = 1.0f;\nif (IsKeyDown(KEY_DOWN))  throttle = -1.0f;\nif (IsKeyDown(KEY_LEFT))  steer = -1.0f;\nif (IsKeyDown(KEY_RIGHT)) steer = 1.0f;\ncar.handbrake = IsKeyDown(KEY_SPACE);\n\ncar.Update(throttle, steer);"),

E("c6_tabla", "puntos", "Qué deberías ver en cada paso", [
  "Esta es tu lista de comprobación. Tenla a mano cuando pruebes.",
  "Al crear el cuerpo: un rectángulo quieto, que no cae.",
  "Con agarre: si lo empujas con el ratón de lado, apenas se mueve; hacia delante, sí.",
  "Con motor: acelera al pulsar arriba, tiene un tope de velocidad, y frena solo al soltar.",
  "Con dirección: parado no gira; en marcha gira suave; y marcha atrás, el volante va al revés."],
  items=[("Cuerpo creado", "rectángulo quieto, no cae", 1), ("Agarre", "de lado casi no se mueve", 2), ("Motor", "acelera, tiene tope, frena al soltar", 3), ("Dirección", "parado no gira · al revés marcha atrás", 4)]),

E("c6_fallos", "comparar", "Si algo falla: síntoma y solución", [
  "Y si algo no sale, aquí tienes los fallos más comunes al montar el coche, con su solución.",
  "El coche no se mueve al pulsar: ¿llamas a Drive en cada frame? ¿Pasas true en wake?",
  "Se mueve, pero hacia un lado: forward está mal. Recuerda, el morro es cero, menos uno.",
  "Va lentísimo o enorme en pantalla: falta convertir a metros, o SetAsBox recibe medidas enteras.",
  "Y si el coche sale disparado al chocar: baja la restitución del fixture, o sube el damping angular."],
  pares=[("// Drive solo al pulsar la tecla una vez", "// Drive(throttle) en CADA frame", "no se mueve", 1),
         ("GetWorldVector(b2Vec2(1, 0))  // morro", "GetWorldVector(b2Vec2(0, -1)) // morro", "avanza de lado", 2),
         ("SetAsBox(24, 40)", "SetAsBox(PIXEL_TO_METERS(24) * 0.5f, ...)", "lento o gigante", 3),
         ("fixture.restitution = 1.0f;", "fixture.restitution = 0.2f;", "sale disparado", 4)]),

E("c6_circuito", "puntos", "El circuito completo", [
  "Con el coche funcionando, el resto del juego son piezas que ya conoces.",
  "Los muros: dos cadenas, una por fuera y otra por dentro de la pista.",
  "Los checkpoints: sensores atravesados, con su índice, y la meta como el cero.",
  "Los rivales: más objetos Car, pero con la IA de waypoints en lugar de las teclas.",
  "Y la carrera: cuenta atrás, vueltas, mejor tiempo y pantalla final. Ve añadiendo una cosa cada vez, y probando."],
  items=[("Muros", "2 cadenas (exterior e interior)", 1), ("Checkpoints", "sensores con índice, 0 = meta", 2), ("Rivales", "Car + IA de waypoints", 3), ("Carrera", "cuenta atrás · vueltas · tiempos", 4)]),

P("c6_q1", "Has añadido el agarre y ahora tu coche no gira nada, aunque pulses izquierda y derecha. ¿Qué miras primero?",
  ["El límite del derrape", "Que llamas a Steer, y que el coche se está moviendo", "La gravedad", "Los checkpoints"], 1,
  "El giro depende de la velocidad: parado no gira. Y si nunca llamas a Steer, tampoco. Son las dos causas más comunes."),

E("c6_cierre", "cierre", "Fin del curso", [
  "Y aquí termina el curso. Has recorrido todo el camino.",
  "Clase cero y uno: las bases, el mundo, los cuerpos y el paso fijo.",
  "Clases dos y tres: los vectores, las fuerzas, y la física completa del coche.",
  "Clases cuatro y cinco: los choques, la carrera, y la inteligencia artificial.",
  "Y hoy, el montaje paso a paso, con la lista de comprobación y los fallos típicos.",
  "Debajo de cada vídeo tienes los apuntes, el glosario y la sección de problemas. Con eso puedes resolver lo que te encuentres. ¡Mucho ánimo con tu juego!"],
  items=[("Clases 0 y 1 · bases y mundo", 1), ("Clases 2 y 3 · vectores y coche", 2), ("Clases 4 y 5 · choques, carrera e IA", 3), ("Clase 6 · montaje y fallos", 4)],
  siguiente="Programa tu juego de carreras"),
]

CLASES = [{"num": 0, "titulo": "Antes de empezar", "escenas": C0}] + CLASES5 + [{"num": 6, "titulo": "Monta tu coche paso a paso", "escenas": C6}]
# la última escena de la clase 5 ya no es el fin del curso
c5c = por_id["c5_cierre"]; c5c["siguiente"] = "Clase 6 · Monta tu coche paso a paso"
c5c["frases"][-1] = "Y en la última clase, montaremos el coche completo, paso a paso, juntando todo lo que has aprendido."
c5c["titulo"] = "Resumen de la clase 5"

HABLA = HABLA_BASE + [("WindowShouldClose", "window should close"), ("IsKeyDown", "is key down"), ("Application", "aplicación"), ("ModulePhysics", "module physics"),
  ("ModuleGame", "module game"), ("PreUpdate", "pre update"), ("PostUpdate", "post update"), ("CleanUp", "clean up"), ("UpdateFriction", "update friction"),
  ("Steer", "stir"), ("hercios", "hercios")]
