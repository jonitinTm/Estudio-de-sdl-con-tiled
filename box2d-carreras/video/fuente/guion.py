# -*- coding: utf-8 -*-
# Guion del curso en vídeo "Física de juegos con Box2D" (5 clases).
# Cada escena: dict con id, tipo, titulo, frases y datos según el tipo.
# Una frase puede ser "texto" o ("texto", {"hl": [líneas de código a resaltar, 1-based]}).

def E(id, tipo, titulo, frases, **kw):
    d = {"id": id, "tipo": tipo, "titulo": titulo, "frases": frases}
    d.update(kw)
    return d

C1 = [
E("c1_portada", "portada", "Los cimientos de Box2D", [
  "Hola. Esta es la primera de cinco clases sobre la física de tu juego de carreras con Box2D.",
  "Hoy vamos a poner los cimientos: qué hace exactamente un motor de física y en qué unidades trabaja.",
  "Después veremos cómo se crean los cuerpos y sus formas, y cómo avanza la simulación paso a paso.",
  "Al terminar, entenderás cada línea del módulo de física del handout, y sabrás por qué está escrita así."],
  num=1, objetivos=[("Qué hace un motor de física", 1), ("Metros, no píxeles", 1), ("Cuerpos y fixtures", 2), ("El paso de simulación", 2)]),

E("c1_motor", "puntos", "¿Qué hace un motor de física?", [
  "Empecemos por lo básico. ¿Qué hace un motor de física como Box2D?",
  "Primero, integra: a partir de las fuerzas y las velocidades, calcula dónde estará cada objeto un instante después.",
  "Segundo, detecta colisiones: busca qué formas se tocan o se solapan.",
  "Tercero, resuelve los contactos: separa los objetos para que no se atraviesen, y aplica la fricción y el rebote.",
  "Y cuarto, te avisa: llama a tus funciones cuando dos cosas empiezan o dejan de tocarse.",
  "Lo que Box2D no hace es dibujar. No sabe nada de texturas ni de Raylib. Tú le preguntas dónde está cada cuerpo, y dibujas encima."],
  items=[("Integrar", "fuerzas → velocidades → posiciones", 1), ("Detectar", "qué formas se tocan", 2), ("Resolver", "separar, fricción y rebote", 3), ("Avisar", "BeginContact / EndContact", 4)],
  nota=("Box2D no dibuja: tú lees posiciones y pintas con Raylib", 5)),

E("c1_metros", "demo", "Metros, no píxeles", [
  "La primera regla: Box2D trabaja en metros, kilogramos y segundos. No en píxeles.",
  "Y está afinado para objetos de entre diez centímetros y diez metros. Fuera de ese rango, la simulación se vuelve imprecisa.",
  "Mira la pelota de la izquierda. Si le pasas píxeles, la gravedad de nueve coma ocho se interpreta como nueve coma ocho píxeles por segundo al cuadrado. Todo cae a cámara lenta.",
  "A la derecha, con una escala de cincuenta píxeles por metro, esa misma gravedad equivale a cuatrocientos noventa píxeles por segundo al cuadrado. Ahora sí cae con naturalidad.",
  ("Por eso el módulo de física define una escala y dos macros: una para pasar de píxeles a metros, y otra para volver.", {"hl": [1, 2, 3, 4, 5]}),
  ("Todo lo que entra en Box2D se divide entre la escala, y todo lo que sale para dibujar se multiplica.", {"hl": [7, 8, 9, 10, 12, 13]})],
  demo="metros",
  code="#define PIXELS_PER_METER 50.0f\n#define PIXEL_TO_METERS(p) \\\n    ((float)(p) / PIXELS_PER_METER)\n#define METERS_TO_PIXELS(m) \\\n    ((int)((m) * PIXELS_PER_METER))\n\n// entra en Box2D: px -> m\nbody.position.Set(\n    PIXEL_TO_METERS(x),\n    PIXEL_TO_METERS(y));\n\n// sale para dibujar: m -> px\nint px = METERS_TO_PIXELS(pos.x);"),

E("c1_ejemplo", "calc", "Ejemplo: de píxeles a metros y vuelta", [
  "Hagamos un ejemplo completo, con números. La escala es de cincuenta píxeles por metro.",
  "Queremos una caja de cien por sesenta píxeles, centrada en el punto cuatrocientos, trescientos.",
  "La posición en metros: cuatrocientos entre cincuenta da ocho, y trescientos entre cincuenta da seis.",
  "El tamaño: dos metros de ancho, por uno coma dos de alto.",
  "Y como SetAsBox recibe la mitad de cada medida, le pasamos uno, y cero coma seis.",
  "Cuando Box2D mueva la caja y nos diga que está en ocho coma cinco, seis coma dos, multiplicamos por cincuenta, y la dibujamos en cuatrocientos veinticinco, trescientos diez."],
  lines=[("Escala: 50 px = 1 m", 0), ("Caja de 100 × 60 px, centro en (400, 300) px", 1), ("Posición: (400 / 50, 300 / 50) = (8, 6) m", 2),
         ("Tamaño: 100 / 50 = 2 m  ·  60 / 50 = 1,2 m", 3), ("SetAsBox(1.0f, 0.6f)   ← mitades", 4), ("Box2D: (8,5 ; 6,2) m  →  (425, 310) px", 5)]),

E("c1_cuerpos", "demo", "Tres tipos de cuerpo", [
  "En Box2D, todo lo que existe en el mundo es un cuerpo, un b2Body. Y hay tres tipos.",
  "Los cuerpos estáticos no se mueven nunca. Nada los empuja. Son el suelo, las paredes y los muros del circuito.",
  "Los dinámicos son los de verdad: tienen masa, sienten la gravedad y las fuerzas, y chocan con todo. Tu coche es dinámico.",
  "Los cinemáticos se mueven a la velocidad que tú les fijes, pero no les afectan ni las fuerzas ni los choques. Sirven para plataformas móviles o puertas.",
  "Fíjate en un detalle: la plataforma cinemática empuja a las cajas, pero las cajas no pueden empujarla a ella.",
  ("Para crear un cuerpo, rellenas una definición, b2BodyDef, con el tipo y la posición, y se la pasas al mundo con CreateBody.", {"hl": [1, 2, 5, 6, 7, 9]})],
  demo="cuerpos",
  code="b2BodyDef body;\nbody.type = b2_dynamicBody;\n// o b2_staticBody\n// o b2_kinematicBody\nbody.position.Set(\n    PIXEL_TO_METERS(x),\n    PIXEL_TO_METERS(y));\n\nb2Body* b = world->CreateBody(&body);"),

E("c1_create", "codigo", "CreateRectangle, línea a línea", [
  ("Vamos a leer, línea a línea, la función CreateRectangle del módulo de física. Es el patrón que usarás para todo.", {"hl": [1]}),
  ("Primero, la definición del cuerpo: el tipo, dinámico, y la posición convertida a metros.", {"hl": [3, 4, 5]}),
  ("Con CreateBody, el mundo crea el cuerpo y te devuelve un puntero. Nunca uses new con un b2Body: los cuerpos los crea y los destruye siempre el mundo.", {"hl": [6]}),
  ("Después, la forma: una caja. SetAsBox recibe la mitad del ancho y la mitad del alto, por eso se multiplica por cero coma cinco.", {"hl": [8, 9]}),
  ("Luego, el fixture, que une la forma con el cuerpo y le da propiedades físicas. Aquí, una densidad de uno.", {"hl": [11, 12, 13]}),
  ("CreateFixture lo pega al cuerpo. Un cuerpo puede tener varios fixtures, por ejemplo un coche con un parachoques de otro material.", {"hl": [14]}),
  ("Y al final se crea el PhysBody del handout, que guarda el b2Body y se enlaza con el userData. Lo usaremos en la clase cuatro para saber quién ha chocado.", {"hl": [16, 17, 18]})],
  code="PhysBody* ModulePhysics::CreateRectangle(int x, int y, int width, int height)\n{\n    b2BodyDef body;\n    body.type = b2_dynamicBody;\n    body.position.Set(PIXEL_TO_METERS(x), PIXEL_TO_METERS(y));\n    b2Body* b = world->CreateBody(&body);\n\n    b2PolygonShape box;\n    box.SetAsBox(PIXEL_TO_METERS(width) * 0.5f, PIXEL_TO_METERS(height) * 0.5f);\n\n    b2FixtureDef fixture;\n    fixture.shape = &box;\n    fixture.density = 1.0f;\n    b->CreateFixture(&fixture);\n\n    PhysBody* pbody = new PhysBody();\n    pbody->body = b;\n    b->GetUserData().pointer = reinterpret_cast<uintptr_t>(pbody);\n    return pbody;\n}"),

E("c1_fixtures", "demo", "Fixtures: forma, masa, fricción y rebote", [
  "Detengámonos en el fixture, porque aquí están los errores más típicos.",
  "El primero: SetAsBox con las medidas enteras. Si quieres una caja de sesenta por cuarenta y le pasas sesenta y cuarenta, Box2D crea una de ciento veinte por ochenta. El doble en cada lado.",
  ("La densidad, multiplicada por el área, da la masa. Una caja de dos por uno coma dos metros, con densidad uno, pesa dos coma cuatro kilos.", {"hl": [7]}),
  ("La fricción controla el roce entre dos fixtures que se tocan. Cero es hielo, y uno es goma.", {"hl": [8]}),
  ("Y la restitución es el rebote. Con cero no rebota, con cero coma cinco devuelve la mitad de la velocidad, y con cero coma nueve, casi toda.", {"hl": [9]}),
  "Además de cajas, tienes b2CircleShape para círculos, que recibe el radio, y b2ChainShape para cadenas de segmentos, perfectas para los bordes del circuito."],
  demo="fixtures",
  code="b2PolygonShape box;\nbox.SetAsBox(          // ¡MITADES!\n    PIXEL_TO_METERS(w) * 0.5f,\n    PIXEL_TO_METERS(h) * 0.5f);\n\nb2FixtureDef fixture;\nfixture.density = 1.0f;     // masa\nfixture.friction = 0.3f;    // roce\nfixture.restitution = 0.5f; // rebote\nfixture.shape = &box;\nb->CreateFixture(&fixture);"),

E("c1_cadenas", "puntos", "Cadenas: los muros del circuito", [
  "Los muros del circuito se hacen con cadenas, b2ChainShape: una serie de puntos unidos por segmentos.",
  "En el handout, los puntos vienen en un array de enteros: x cero, y cero, x uno, y uno, y así. Cada uno se convierte a metros.",
  "CreateLoop une el último punto con el primero, y la cadena queda cerrada.",
  "El tamaño que se pasa es el número de enteros del array: sizeof del array entre sizeof de int. Si te equivocas, solo se crea una parte del muro, y los coches se escapan por el hueco.",
  "Y un detalle de Box2D dos punto cuatro: los segmentos de una cadena solo chocan por un lado. Si pones los puntos en el sentido contrario, los coches atravesarán el muro."],
  items=[("Array de ints", "x0, y0, x1, y1, …  → cada punto a metros", 1), ("CreateLoop", "une el último punto con el primero", 2),
         ("Tamaño", "sizeof(points) / sizeof(int)", 3), ("Un solo lado", "el orden de los vértices importa", 4)], icono="chain"),

E("c1_step", "demo", "El paso de simulación", [
  "Ya tenemos cuerpos. ¿Cómo se mueven? Con la función Step del mundo.",
  ("Cada vez que llamas a Step, Box2D avanza el tiempo un poquito: integra las velocidades, mueve los cuerpos, detecta los choques y los resuelve.", {"hl": [4]}),
  ("El primer número es cuánto tiempo avanzar. Lo normal es un sesentavo de segundo: la duración de un frame a sesenta imágenes por segundo.", {"hl": [4, 5]}),
  ("Los otros dos son las iteraciones de velocidad y de posición. El solucionador de contactos repite sus cálculos varias veces para afinar. Ocho y tres son buenos valores.", {"hl": [4, 5]}),
  "Y aquí está la trampa más común. Si haces un Step de un sesentavo en cada frame, pero tu juego va a ciento cuarenta y cuatro imágenes por segundo, la física corre dos coma cuatro veces más rápido de lo real."],
  demo="step",
  code="update_status\nModulePhysics::PreUpdate()\n{\n    world->Step(1.0f / 60.0f, 8, 3);\n    //          dt fijo     vel pos\n    return UPDATE_CONTINUE;\n}"),

E("c1_acum", "demo", "Paso fijo: dos soluciones", [
  ("Hay dos formas de arreglarlo. La sencilla, que usa el handout, es fijar el juego a sesenta imágenes por segundo con SetTargetFPS.", {"hl": [2]}),
  ("La profesional es el acumulador de tiempo. En cada frame sumas el tiempo real que ha pasado.", {"hl": [5]}),
  ("Y mientras el acumulador tenga al menos un paso completo, das un Step fijo y lo restas.", {"hl": [6, 7, 8, 9, 10]}),
  "Mira la animación: arriba, frames de duración irregular; abajo, los pasos de física, siempre iguales. A veces cabe un paso en un frame, a veces dos, y a veces ninguno.",
  "Así la física se comporta igual en cualquier ordenador, sea rápido o lento."],
  demo="acumulador",
  code="// Opción A: fijar los fps\nSetTargetFPS(60);\n\n// Opción B: acumulador\naccumulator += GetFrameTime();\nwhile (accumulator >= PHYSICS_DT)\n{\n    world->Step(PHYSICS_DT, 8, 3);\n    accumulator -= PHYSICS_DT;\n}"),

E("c1_cierre", "cierre", "Resumen de la clase 1", [
  "Repasemos la clase de hoy.",
  "Box2D integra, detecta, resuelve y avisa, pero no dibuja.",
  "Trabaja en metros: conviertes al entrar y al salir.",
  "Hay cuerpos estáticos, dinámicos y cinemáticos, y los fixtures les dan forma, masa, fricción y rebote. Y recuerda: SetAsBox recibe mitades.",
  "La simulación avanza con Step, siempre con un paso fijo.",
  "En la próxima clase aprenderemos a mover cuerpos de verdad: vectores, fuerzas e impulsos."],
  items=[("Box2D no dibuja", 1), ("Metros: PIXEL_TO_METERS / METERS_TO_PIXELS", 2), ("Estático · dinámico · cinemático", 3), ("SetAsBox recibe mitades", 3), ("Step con paso fijo", 4)],
  siguiente="Clase 2 · Vectores, fuerzas e impulsos"),
]

C2 = [
E("c2_portada", "portada", "Mover cuerpos: vectores, fuerzas e impulsos", [
  "Bienvenido a la clase dos. Hoy aprenderás a mover cuerpos, y para eso necesitamos un poco de matemáticas: vectores.",
  "No te asustes: solo hacen falta unas pocas operaciones, y las verás con dibujos y con números.",
  "Después veremos las tres formas de mover un cuerpo, cuándo usar cada una, y cómo se pasa de lo que dice Box2D a lo que ves en pantalla."],
  num=2, objetivos=[("Vectores con b2Vec2", 1), ("El producto escalar", 1), ("Fuerza, impulso y velocidad", 2), ("Del cuerpo al dibujo", 2)]),

E("c2_vec", "demo", "Vectores en cuatro operaciones", [
  ("Un vector es una flecha: tiene dirección y longitud. En Box2D se llama b2Vec2, y guarda una x y una y.", {"hl": [1]}),
  ("Sumar dos vectores es poner uno detrás del otro. Tres, cuatro, más dos, menos uno, da cinco, tres.", {"hl": [2, 4]}),
  ("La longitud se calcula con Pitágoras: la raíz de tres al cuadrado más cuatro al cuadrado, que es cinco. En Box2D, Length.", {"hl": [5]}),
  ("Normalizar es dejar la misma dirección, pero con longitud uno. Dividimos entre cinco, y queda cero coma seis, cero coma ocho. Sirve para quedarte solo con la dirección.", {"hl": [6, 7]}),
  ("Y multiplicar por un número estira la flecha. Ojo: en Box2D dos punto cuatro se escribe número por vector, no vector por número.", {"hl": [8]})],
  demo="vecops",
  code="b2Vec2 a(3.0f, 4.0f);\nb2Vec2 b(2.0f, -1.0f);\n\nb2Vec2 c = a + b;        // (5, 3)\nfloat len = a.Length();  // 5\nb2Vec2 d = a;\nd.Normalize();           // (0.6, 0.8)\nb2Vec2 e = 2.0f * a;     // (6, 8)"),

E("c2_dot", "demo", "El producto escalar: b2Dot", [
  "La operación más importante para tu coche es el producto escalar: b2Dot.",
  ("Se calcula multiplicando las x, multiplicando las y, y sumando. Pero lo interesante es lo que significa.", {"hl": [1, 2, 3, 4]}),
  ("Si u es una dirección de longitud uno, b2Dot de u y v te dice cuánto de v va en la dirección de u. Es la sombra de v sobre u.", {"hl": [7]}),
  "Si v va en la misma dirección, el resultado es grande y positivo. Si es perpendicular, cero. Y si va en contra, negativo.",
  "Mira la animación: la flecha blanca gira, y su sombra verde sobre el eje crece, se anula, y se vuelve negativa.",
  ("Multiplicando ese número por u, obtienes la proyección: un vector. En la clase tres lo usaremos para separar la velocidad del coche en la parte que va hacia delante y la que va de lado.", {"hl": [8]})],
  demo="dotprod",
  code="float b2Dot(b2Vec2 a, b2Vec2 b)\n{\n    return a.x * b.x + a.y * b.y;\n}\n\n// si u tiene longitud 1:\nfloat s = b2Dot(u, v);  // cuánto va hacia u\nb2Vec2 p = s * u;       // la proyección"),

E("c2_mover", "demo", "Fuerza, impulso y velocidad", [
  "Ahora sí: hay tres formas de mover un cuerpo dinámico.",
  ("La primera es la fuerza. Una fuerza no cambia la velocidad de golpe: la va cambiando poco a poco mientras la aplicas. Por eso hay que aplicarla en cada frame.", {"hl": [1, 2]}),
  "Es la segunda ley de Newton: la aceleración es la fuerza dividida entre la masa. El mismo empujón mueve menos a un cuerpo pesado.",
  ("La segunda es el impulso. Un impulso cambia la velocidad de golpe, en un solo paso: el cambio de velocidad es el impulso entre la masa. Se aplica una vez.", {"hl": [4, 5, 6]}),
  ("La tercera es fijar la velocidad con SetLinearVelocity. Ignora la masa y las demás fuerzas. Es cómoda para un personaje de plataformas, pero en un coche se pierde la física.", {"hl": [8, 9]}),
  "En la gráfica: la fuerza crea una rampa, el impulso un escalón, y SetLinearVelocity un salto directo al valor que tú digas."],
  demo="impulso",
  code="// poco a poco (cada frame)\nb->ApplyForceToCenter(f, true);\n\n// de golpe (una vez)\nb->ApplyLinearImpulse(i,\n    b->GetWorldCenter(), true);\n\n// la fijas tú\nb->SetLinearVelocity(v);"),

E("c2_numeros", "calc", "Con números: fuerza contra impulso", [
  "Veámoslo con números. Un coche de dos kilos, parado.",
  "Si le aplicas una fuerza de diez newtons durante un segundo, la aceleración es diez entre dos: cinco metros por segundo al cuadrado. Tras un segundo, va a cinco metros por segundo.",
  "Si le das un impulso de diez, una sola vez, el cambio de velocidad es diez entre dos: también cinco metros por segundo, pero al instante.",
  "La misma velocidad final, y distinta forma de llegar.",
  "Y el error típico: aplicar una fuerza solo durante un frame, por ejemplo al pulsar la tecla del turbo. Diez newtons durante un sesentavo de segundo apenas dan cero coma cero ocho metros por segundo. El turbo no hace nada."],
  lines=[("Coche: m = 2 kg, parado", 0), ("Fuerza 10 N durante 1 s:  a = F / m = 5 m/s²  →  v = 5 m/s", 1), ("Impulso 10 N·s una vez:  Δv = J / m = 5 m/s  (al instante)", 2),
         ("Misma velocidad final; la fuerza tarda 1 s, el impulso 1 paso", 3), ("✗ Fuerza 10 N solo 1 frame (1/60 s):  v = 0,08 m/s", 4)]),

E("c2_cuando", "puntos", "¿Cuándo usar cada una?", [
  "Resumámoslo en una tabla mental de cuándo usar cada cosa.",
  "El motor del coche: una fuerza, en cada frame, mientras aceleras.",
  "Un salto, un turbo o el empujón de una explosión: un impulso, una sola vez.",
  "El agarre de las ruedas, que veremos en la clase tres: un impulso en cada frame, porque queremos corregir la velocidad al instante.",
  "Y para teletransportar el coche al reiniciar la carrera: SetTransform, y poner las velocidades a cero."],
  items=[("Motor", "fuerza · cada frame", 1), ("Salto, turbo, explosión", "impulso · una vez", 2), ("Agarre de las ruedas", "impulso · cada frame", 3), ("Reiniciar / teletransportar", "SetTransform + velocidad a 0", 4)]),

E("c2_damping", "puntos", "Despertar y amortiguar", [
  "Dos detalles que aparecen en todas estas llamadas.",
  "El último parámetro, true, se llama wake: despierta al cuerpo. Box2D duerme los cuerpos que llevan un rato quietos para ahorrar cálculos.",
  "Si aplicas una fuerza a un cuerpo dormido con wake en false, no pasa nada. Por eso casi siempre se pasa true.",
  "El damping, o amortiguación, frena el cuerpo poco a poco, como el aire: SetLinearDamping para el movimiento, y SetAngularDamping para el giro.",
  "En tu coche usaremos sobre todo el angular, para que no gire como una peonza después de un choque."],
  items=[("wake = true", "despierta al cuerpo si dormía", 1), ("Cuerpo dormido", "ignora fuerzas con wake = false", 2), ("SetLinearDamping", "frena el movimiento", 3), ("SetAngularDamping", "frena el giro (coche: ~3)", 4)]),

E("c2_dibujar", "demo", "Del cuerpo a la pantalla", [
  "Último tema de hoy: del cuerpo a la pantalla.",
  ("GetPosition del PhysBody te da el centro del cuerpo, ya en píxeles. El centro, no la esquina.", {"hl": [1, 2]}),
  "Si dibujas la textura directamente en esa posición, queda desplazada media textura hacia abajo y a la derecha, como el coche rojo.",
  ("Con DrawTexturePro y el origen en el centro de la textura, el dibujo coincide con el cuerpo, y además gira alrededor de su centro.", {"hl": [6, 7, 8, 9, 10]}),
  ("Y el ángulo: Box2D trabaja en radianes y Raylib en grados. Multiplica por RAD2DEG. Si lo olvidas, el coche apenas gira en pantalla: una vuelta entera serían seis grados.", {"hl": [3, 4]})],
  demo="rotacion",
  code="int x, y;\npbody->GetPosition(x, y);  // centro\nfloat deg = pbody->GetRotation()\n            * RAD2DEG;\n\nRectangle src = { 0, 0, w, h };\nRectangle dst = { x, y, w, h };\nVector2 origin = { w / 2.0f, h / 2.0f };\nDrawTexturePro(tex, src, dst,\n               origin, deg, WHITE);"),

E("c2_cierre", "cierre", "Resumen de la clase 2", [
  "Repasemos.",
  "Un b2Vec2 es una flecha: se suma, se mide con Length, se normaliza, y se escala con número por vector.",
  "b2Dot te dice cuánto de un vector va en una dirección. Es la herramienta clave del coche.",
  "Fuerza: poco a poco y en cada frame. Impulso: de golpe. SetLinearVelocity: la fijas tú.",
  "Y para dibujar: el centro del cuerpo, el origen en el centro de la textura, y los grados con RAD2DEG.",
  "En la próxima clase construimos la física del coche, pieza a pieza."],
  items=[("b2Vec2: +, Length, Normalize, k * v", 1), ("b2Dot = sombra sobre una dirección", 2), ("Fuerza · impulso · velocidad", 3), ("Dibujar desde el centro + RAD2DEG", 4)],
  siguiente="Clase 3 · La física del coche"),
]

C3 = [
E("c3_portada", "portada", "La física del coche", [
  "Clase tres: hoy construimos la física de tu coche, pieza a pieza.",
  "Veremos por qué en vista cenital el rozamiento lo tienes que poner tú, cómo saber hacia dónde mira el coche, y cómo se agarra al asfalto.",
  "Y después lo haremos divertido: derrape, freno de mano, motor, freno, marcha atrás y dirección. Y al final, cómo ajustar todos los parámetros."],
  num=3, objetivos=[("Vista cenital y rozamiento", 1), ("forward, right y velocidad lateral", 1), ("Agarre y derrape", 2), ("Motor, freno y dirección", 2)]),

E("c3_cenital", "demo", "Vista cenital: nada frena al coche", [
  ("Tu juego de carreras se ve desde arriba, así que la gravedad del mundo es cero.", {"hl": [1, 2]}),
  "Y aquí hay una trampa. La fricción de los fixtures solo actúa entre dos fixtures que se tocan. El asfalto no es un cuerpo: es solo un dibujo. Así que nada frena al coche.",
  "Si lo empujas una vez, se desliza para siempre, como un disco de hockey sobre hielo. Mira el disco de arriba.",
  ("La solución es poner tú el rozamiento: una fuerza de arrastre en contra de la velocidad, y proporcional a ella.", {"hl": [4, 5, 6, 7]}),
  "Con ese arrastre, el disco de abajo frena solo. Y en el coche, frena al soltar el acelerador, y tiene una velocidad punta natural.",
  ("Y el damping angular evita que el coche siga girando sin fin después de un choque.", {"hl": [9, 10]})],
  demo="cenital",
  code="world = new b2World(\n    b2Vec2(0.0f, 0.0f));\n\n// arrastre: F = -k · v\nfloat speed = b2Dot(forward, v);\nb->ApplyForceToCenter(\n    -drag * speed * forward, true);\n\n// que no gire para siempre\nb->SetAngularDamping(3.0f);"),

E("c3_friccion", "calc", "La fricción del handout, con números", [
  "El handout de fricción lo hace con la física de verdad. La fuerza normal es la masa por la gravedad vertical, ge zeta: el peso del objeto contra el suelo.",
  "Si el objeto está parado, la fricción estática lo sujeta mientras la fuerza que lo empuja no supere mu estática por la normal.",
  "Si ya se mueve, la fricción dinámica vale mu dinámica por la normal, siempre en contra de la velocidad.",
  "Un ejemplo: diez kilos y mu estática cero coma cinco. La normal es noventa y ocho newtons, así que aguanta empujones de hasta cuarenta y nueve.",
  "Y un detalle fino: si la fricción, en el siguiente paso, invertiría el sentido del movimiento, se para el objeto en seco. La fricción frena, nunca empuja hacia atrás."],
  lines=[("N = m · g    (g = GRAVITY_Z = 9,8)", 0), ("Parado: no se mueve si |F| ≤ μs · N", 1), ("Moviéndose: f = μk · N, en contra de v", 2),
         ("Ejemplo: 10 kg, μs = 0,5 → N = 98 N → aguanta 49 N", 3), ("Si f invertiría el sentido → velocidad a 0", 4)]),

E("c3_vectores", "demo", "Hacia dónde mira el coche", [
  "Para controlar un coche, primero necesitas saber hacia dónde mira.",
  ("GetWorldVector convierte una dirección local del coche al mundo. El morro, en local, es cero, menos uno, porque en pantalla, arriba es la y negativa.", {"hl": [1, 2]}),
  ("La derecha del coche, en local, es uno, cero.", {"hl": [3, 4]}),
  ("Con b2Dot, como vimos en la clase dos, partimos la velocidad en dos trozos.", {"hl": [6, 7, 8, 9]}),
  "La parte hacia delante, en verde, es la que queremos. La parte lateral, en rojo, es el coche deslizándose de lado."],
  demo="vectores",
  code="b2Vec2 forward = b->GetWorldVector(\n    b2Vec2(0.0f, -1.0f));\nb2Vec2 right = b->GetWorldVector(\n    b2Vec2(1.0f, 0.0f));\n\nb2Vec2 v = b->GetLinearVelocity();\nfloat speed = b2Dot(forward, v);\nb2Vec2 lateral =\n    b2Dot(right, v) * right;"),

E("c3_ejvec", "calc", "Ejemplo: separar la velocidad", [
  "Un ejemplo con números. El coche mira hacia arriba, así que forward es cero, menos uno, y right es uno, cero.",
  "Su velocidad es tres, menos cuatro: va hacia arriba y un poco hacia la derecha.",
  "La rapidez hacia delante es b2Dot de forward y v: cero por tres, más menos uno por menos cuatro. Cuatro metros por segundo.",
  "La lateral es b2Dot de right y v: tres. Multiplicado por right, el vector tres, cero.",
  "Es decir: el coche avanza a cuatro metros por segundo, y a la vez se desliza a tres hacia su derecha. Esos tres son los que vamos a eliminar."],
  lines=[("forward = (0, -1)   right = (1, 0)", 0), ("v = (3, -4)", 1), ("speed = 0·3 + (-1)·(-4) = 4 m/s", 2), ("lateral = (1·3 + 0·(-4)) · right = (3, 0)", 3), ("Avanza a 4 m/s y desliza 3 m/s a su derecha", 4)]),

E("c3_agarre", "demo", "El agarre: matar la velocidad lateral", [
  "Un neumático rueda con facilidad hacia delante, pero casi no se deja arrastrar de lado. Eso es el agarre.",
  ("Para imitarlo, en cada paso anulamos la velocidad lateral con un impulso: la masa por la velocidad lateral, cambiada de signo.", {"hl": [3, 4]}),
  "¿Por qué la masa? Porque un impulso es masa por cambio de velocidad. Queremos un cambio de menos v lateral, así que el impulso es menos m por v lateral.",
  ("Usamos un impulso y no una fuerza porque queremos la corrección al instante, en este mismo paso.", {"hl": [5, 6]}),
  "Compara las dos carreteras. Arriba, sin agarre: el coche gira, pero sigue patinando en la dirección vieja. Abajo, con agarre: va hacia donde apunta el morro."],
  demo="agarre",
  code="void Car::UpdateFriction()\n{\n    b2Vec2 impulse = b->GetMass()\n        * -GetLateralVelocity();\n    b->ApplyLinearImpulse(impulse,\n        b->GetWorldCenter(), true);\n}"),

E("c3_derrape", "demo", "Derrape y freno de mano", [
  "Un agarre perfecto es aburrido: el coche va sobre raíles. Los coches de verdad derrapan.",
  ("El truco es limitar el impulso lateral máximo.", {"hl": [3, 4]}),
  ("Si la curva pide más agarre del que hay, el impulso se recorta, queda algo de velocidad lateral, y el coche derrapa.", {"hl": [8, 9, 10]}),
  ("Con el freno de mano, bajamos mucho ese límite, y la parte trasera se cruza.", {"hl": [5]}),
  "Las marcas en el suelo se dibujan justo cuando drifting es true. Y también puedes usarlo para el sonido de derrape.",
  ("En una mancha de aceite haces lo mismo: bajas el límite mientras el coche está dentro.", {"hl": [6]})],
  demo="derrape",
  code="b2Vec2 impulse = b->GetMass()\n    * -GetLateralVelocity();\nfloat max = b->GetMass()\n    * max_lateral_dv;\nif (handbrake) max *= 0.25f;\nif (in_oil > 0) max *= 0.15f;\n\nif (impulse.Length() > max) {\n    impulse *= max / impulse.Length();\n    drifting = true;\n} else drifting = false;\nb->ApplyLinearImpulse(impulse,\n    b->GetWorldCenter(), true);"),

E("c3_ejderrape", "calc", "Ejemplo: cuánto derrapa", [
  "Hagamos las cuentas. Un coche de dos kilos que, en una curva, desliza a tres metros por segundo de lado.",
  "Para anular esa velocidad haría falta un impulso de dos por tres: seis.",
  "Pero el límite es la masa por max lateral dv. Con max lateral dv igual a uno coma cinco, el límite es tres.",
  "El impulso se recorta a tres, que solo quita uno coma cinco metros por segundo. Queda uno coma cinco de velocidad lateral: el coche derrapa.",
  "Con el freno de mano, el límite baja a cero coma setenta y cinco. Solo se quita cero coma treinta y ocho, y el coche sigue deslizando a dos coma seis."],
  lines=[("m = 2 kg · v lateral = 3 m/s", 0), ("Impulso necesario = 2 · 3 = 6", 1), ("Límite = m · max_lateral_dv = 2 · 1,5 = 3", 2),
         ("Se recorta a 3 → quita 1,5 m/s → queda 1,5 m/s: ¡derrapa!", 3), ("Freno de mano: límite 0,75 → quita 0,38 → queda 2,6 m/s", 4)]),

E("c3_motor", "demo", "Motor y dirección", [
  ("El motor es una fuerza hacia delante que solo se aplica si todavía no has llegado a la velocidad máxima.", {"hl": [2, 3, 4]}),
  "Multiplicar por la masa hace que el valor sea una aceleración. Así, si cambias el tamaño del coche, se sigue sintiendo igual.",
  ("Para girar fijamos la velocidad angular, pero escalada por la velocidad del coche: parado no gira, y a partir de unos metros por segundo gira del todo.", {"hl": [7, 8, 10, 11]}),
  ("Y marcha atrás el volante va al revés, como en un coche real. Por eso el factor cambia de signo.", {"hl": [9]}),
  "El orden en cada frame es importante: leer el control, quitar lo lateral, empujar con el motor, y girar."],
  demo="motor",
  code="// motor\nif (throttle > 0 && speed < max_speed)\n    b->ApplyForceToCenter(engine\n        * b->GetMass() * forward, true);\n\n// dirección\nfloat factor =\n    fminf(fabsf(speed) / 2.5f, 1.0f);\nif (speed < 0) factor = -factor;\nb->SetAngularVelocity(\n    steer * turn_speed * factor);"),

E("c3_drive", "codigo", "Acelerar, frenar y marcha atrás", [
  ("Veamos la función Drive completa. Primero leemos la rapidez hacia delante, con signo.", {"hl": [3]}),
  ("Si pulsas acelerar y no vas a tope, el motor empuja hacia delante.", {"hl": [5, 6]}),
  ("Si pulsas frenar yendo hacia delante, aplicamos una fuerza grande hacia atrás: es el freno.", {"hl": [7, 8]}),
  ("Y si ya estás casi parado, la misma tecla es marcha atrás, con menos fuerza y con su propia velocidad máxima.", {"hl": [9, 10]}),
  ("Al final, una sola llamada aplica la fuerza en la dirección del morro, multiplicada por la masa.", {"hl": [12, 13]}),
  "Fíjate en el detalle del cero coma cinco: sin ese margen, el coche alternaría entre frenar y dar marcha atrás temblando cerca de cero."],
  code="void Car::Drive(float throttle)\n{\n    float speed = GetForwardSpeed();\n    float accel = 0.0f;\n    if (throttle > 0.0f && speed < max_speed)\n        accel = engine_accel;\n    else if (throttle < 0.0f && speed > 0.5f)\n        accel = -brake_accel;          // freno\n    else if (throttle < 0.0f && speed > -max_reverse)\n        accel = -reverse_accel;        // marcha atrás\n\n    b->ApplyForceToCenter(accel * b->GetMass()\n        * GetForward(), true);\n}"),

E("c3_tuning", "puntos", "Ajustar el coche: síntoma y parámetro", [
  "Cuando pruebes tu coche, algo no te va a gustar. Esta es la tabla para ajustarlo.",
  "¿Patina demasiado, como en hielo? Sube max lateral dv: más agarre.",
  "¿Va sobre raíles y no derrapa nunca? Bájalo.",
  "¿Tarda una eternidad en acelerar? Sube engine accel. ¿Se para muy rápido al soltar? Baja el arrastre, drag.",
  "¿Gira demasiado brusco, o sigue girando tras un choque? Baja turn speed, o sube el damping angular.",
  "Cambia un parámetro cada vez, prueba, y apunta el valor que te guste. Así se afinan los coches en los juegos de verdad."],
  items=[("Patina como en hielo", "↑ max_lateral_dv", 1), ("Nunca derrapa", "↓ max_lateral_dv", 2), ("Acelera lento / se para pronto", "↑ engine_accel · ↓ drag", 3),
         ("Gira brusco o tras chocar", "↓ turn_speed · ↑ angular damping", 4)], nota=("Un parámetro cada vez, y apunta los valores", 5)),

E("c3_cierre", "cierre", "Resumen de la clase 3", [
  "Repasemos la física del coche.",
  "En vista cenital la gravedad es cero, y el rozamiento lo pones tú.",
  "forward y right salen de GetWorldVector, y b2Dot separa la velocidad en frontal y lateral.",
  "El agarre es un impulso que anula la velocidad lateral, y el derrape aparece al limitar ese impulso.",
  "El motor es una fuerza con tope de velocidad, y el giro depende de la velocidad, al revés marcha atrás.",
  "En la próxima clase: colisiones, sensores, checkpoints y vueltas."],
  items=[("Gravedad 0 + arrastre a mano", 1), ("forward / right + b2Dot", 2), ("Agarre = -m · v lateral (con límite)", 3), ("Motor con tope · giro según velocidad", 4)],
  siguiente="Clase 4 · Colisiones, sensores y la carrera"),
]

C4 = [
E("c4_portada", "portada", "Colisiones, sensores y la carrera", [
  "Clase cuatro. Hoy aprenderás a enterarte de lo que choca, y a convertir eso en una carrera de verdad.",
  "Veremos el listener de contactos, cómo saber quién ha chocado con quién, los sensores y los checkpoints, las vueltas y los tiempos.",
  "También los filtros de colisión, las superficies especiales, y la regla de oro que evita la mitad de los crasheos."],
  num=4, objetivos=[("BeginContact y userData", 1), ("Sensores y checkpoints", 1), ("Vueltas y tiempos", 1), ("Filtros y superficies", 2)]),

E("c4_contactos", "demo", "Enterarse de los choques", [
  "Box2D resuelve los choques él solo, pero si quieres hacer algo cuando ocurren, como sonar o contar una vuelta, tienes que escucharlos.",
  ("Para eso, el módulo de física hereda de b2ContactListener y sobrescribe BeginContact y EndContact.", {"hl": [1, 2, 3, 4, 5]}),
  ("Y en Start se registra en el mundo con SetContactListener. Si olvidas esta línea, nunca te llegará ningún choque.", {"hl": [8]}),
  "BeginContact se llama cuando dos fixtures empiezan a tocarse, y EndContact cuando dejan de hacerlo. Míralo en el registro de la animación.",
  "Ojo: Box2D te llama en mitad de su Step. Recuerda esto, porque es la clave de la regla de oro que veremos al final."],
  demo="contactos",
  code="class ModulePhysics : public Module,\n                      public b2ContactListener\n{\n    void BeginContact(b2Contact* c) override;\n    void EndContact(b2Contact* c) override;\n};\n\nworld->SetContactListener(this);"),

E("c4_begin", "codigo", "BeginContact del handout", [
  ("Así es BeginContact en el handout. Del contacto sacamos los dos fixtures, y de cada uno, su cuerpo y su userData.", {"hl": [3, 4]}),
  ("En el userData guardamos, al crear el cuerpo, un puntero a nuestro PhysBody. Aquí lo recuperamos con un cast.", {"hl": [6, 7]}),
  ("Si el PhysBody A tiene un listener, normalmente el módulo del juego, le avisamos con OnCollision, pasando primero a A.", {"hl": [9, 10]}),
  ("Y lo mismo para B, pero con el orden al revés. Así, en OnCollision, el primer parámetro siempre eres tú.", {"hl": [12, 13]}),
  "Con este patrón, todo tu juego se entera de los choques sin tocar Box2D."],
  code="void ModulePhysics::BeginContact(b2Contact* contact)\n{\n    b2BodyUserData dataA = contact->GetFixtureA()->GetBody()->GetUserData();\n    b2BodyUserData dataB = contact->GetFixtureB()->GetBody()->GetUserData();\n\n    PhysBody* physA = (PhysBody*)dataA.pointer;\n    PhysBody* physB = (PhysBody*)dataB.pointer;\n\n    if (physA && physA->listener != NULL)\n        physA->listener->OnCollision(physA, physB);\n\n    if (physB && physB->listener != NULL)\n        physB->listener->OnCollision(physB, physA);\n}"),

E("c4_tipos", "puntos", "¿Quién es quién?", [
  "En OnCollision recibes dos PhysBody. Pero, ¿cómo sabes si es un muro, un checkpoint o una mancha de aceite?",
  "La forma limpia es añadir al PhysBody un tipo: un enum con coche, muro, checkpoint, aceite y turbo.",
  "Para los checkpoints, guarda además su índice: cero para la meta, uno, dos, y así.",
  "Y para los coches, un puntero al objeto Car, para poder tocar sus vueltas o su agarre.",
  "Así, OnCollision se convierte en un switch muy fácil de leer."],
  items=[("enum class ColliderType", "CAR, WALL, CHECKPOINT, OIL, BOOST", 1), ("int index", "número de checkpoint (0 = meta)", 2), ("Car* car", "para tocar sus vueltas o su agarre", 3), ("switch (b->type)", "OnCollision fácil de leer", 4)]),

E("c4_sensores", "demo", "Sensores, checkpoints y vueltas", [
  ("Un sensor es un fixture que detecta contactos, pero no choca: el coche lo atraviesa sin frenar. Se marca con isSensor.", {"hl": [1]}),
  "Los checkpoints son sensores atravesados en la pista. ¿Por qué no basta con uno solo en la meta? Porque podrías cruzarla, dar media vuelta y volver a cruzarla.",
  ("Por eso hay que pasarlos en orden. Si el checkpoint tocado no es el siguiente que toca, se ignora.", {"hl": [4, 5]}),
  ("Si es el correcto, el siguiente se calcula con el módulo: así, después del último, vuelve a ser el cero.", {"hl": [6, 7]}),
  ("Y cuando el checkpoint tocado en orden es el cero, la meta, has completado una vuelta.", {"hl": [8]})],
  demo="sensores",
  code="fixture.isSensor = true;\n\n// en OnCollision del checkpoint:\nif (index != car->next_checkpoint)\n    return;\ncar->next_checkpoint =\n    (index + 1) % CHECKPOINT_COUNT;\nif (index == 0) car->LapCompleted();"),

E("c4_modulo", "calc", "Ejemplo: el módulo y las vueltas", [
  "Con seis checkpoints, numerados del cero al cinco.",
  "El coche sale con next igual a uno. Toca el uno: es el correcto, y next pasa a uno más uno, módulo seis: dos.",
  "Así va pasando por el dos, el tres y el cuatro. Al tocar el cinco, next es cinco más uno, módulo seis: cero.",
  "Al tocar el cero, la meta, en orden: vuelta completada. Y next vuelve a uno.",
  "Si en cambio el coche da la vuelta y toca el cuatro cuando le tocaba el cinco, se ignora. No hay trampa posible."],
  lines=[("6 checkpoints: 0 (meta), 1, 2, 3, 4, 5", 0), ("Sale con next = 1 → toca 1 → next = (1+1) % 6 = 2", 1), ("… toca 5 → next = (5+1) % 6 = 0", 2), ("Toca 0 en orden → ¡vuelta! → next = 1", 3), ("✗ Toca 4 cuando tocaba 5 → se ignora", 4)]),

E("c4_tiempos", "codigo", "Vueltas y mejor tiempo", [
  ("LapCompleted guarda el tiempo de la vuelta. Primero, leer el cronómetro.", {"hl": [3]}),
  ("Si no había mejor vuelta, o esta es más rápida, se guarda. Usamos menos uno para decir que aún no hay ninguna.", {"hl": [4, 5]}),
  ("Luego, sumar la vuelta y reiniciar el cronómetro. El orden importa: si reinicias antes de leer, todas las vueltas duran cero.", {"hl": [6, 7]}),
  ("Y si llegaste a las vueltas necesarias, la carrera termina para ese coche.", {"hl": [8, 9]}),
  "Para el HUD, TextFormat con por ciento punto dos efe te muestra el tiempo con dos decimales."],
  code="void Car::LapCompleted()\n{\n    double t = lap_timer.ReadSec();\n    if (best_lap < 0.0 || t < best_lap)\n        best_lap = t;\n    lap++;\n    lap_timer.Start();\n    if (lap >= LAPS_TO_WIN)\n        finished = true;\n}"),

E("c4_filtros", "demo", "Filtros de colisión", [
  "A veces no quieres que todo choque con todo. Por ejemplo, un coche fantasma que atraviesa a los demás coches, pero no los muros.",
  ("Para eso, cada fixture tiene una categoría: un bit que dice qué es.", {"hl": [1, 2, 3]}),
  ("Y una máscara: los bits de lo que puede tocar.", {"hl": [5, 6]}),
  "Dos fixtures solo chocan si cada uno tiene al otro en su máscara. Mira el coche fantasma: atraviesa a los rivales, pero rebota en el muro.",
  ("Los sensores también llevan categoría, y si no están en la máscara del coche, ni siquiera se detectan.", {"hl": [5, 6]})],
  demo="filtrado",
  code="enum { CAT_WALL = 0x0001,\n       CAT_CAR  = 0x0002,\n       CAT_SENSOR = 0x0004 };\n\nfixture.filter.categoryBits = CAT_CAR;\nfixture.filter.maskBits = CAT_WALL | CAT_SENSOR;\n// sin CAT_CAR: fantasma entre coches"),

E("c4_superficies", "puntos", "Superficies: aceite, turbo y hierba", [
  "Con sensores también se hacen las superficies especiales.",
  "Una mancha de aceite: al entrar sumas uno a un contador del coche, y al salir restas uno. Mientras sea mayor que cero, el agarre baja.",
  "¿Por qué un contador y no un bool? Porque si dos manchas se solapan, salir de una no significa haber salido del aceite.",
  "Un turbo: al tocarlo, no aplicas el impulso ahí mismo. Apuntas un tiempo de turbo, y la fuerza extra se aplica en el Update del coche.",
  "Y la hierba, igual que el aceite, pero subiendo el arrastre: el coche se frena."],
  items=[("Aceite", "in_oil++ al entrar · in_oil-- al salir · menos agarre", 1), ("¿Por qué contador?", "manchas solapadas", 2), ("Turbo", "boost_time = 1 s → fuerza en Update", 3), ("Hierba", "más drag mientras estás dentro", 4)]),

E("c4_regla", "comparar", "La regla de oro: el mundo bloqueado", [
  "Y ahora, la regla de oro. Durante el Step, el mundo de Box2D está bloqueado.",
  "BeginContact se llama dentro del Step. Si ahí destruyes un cuerpo, o creas uno, Box2D se rompe, y el juego crashea.",
  "Lo correcto es apuntarlo: marca el cuerpo para borrar, y bórralo en el Update, cuando el Step ya ha terminado.",
  "Lo mismo con el turbo o con teletransportar el coche: en el callback solo se apuntan cosas, y se hacen después.",
  "Si alguna vez tu juego crashea al recoger algo o al tocar un sensor, revisa esto lo primero."],
  pares=[("OnCollision(...) {\n  App->physics->DestroyBody(coin);\n}", "OnCollision(...) {\n  coin->pending_to_delete = true;\n}\n// en Update: borrar los marcados", "destruir en el callback", 1),
         ("OnCollision(...) {\n  car->body->SetTransform(start, 0);\n}", "OnCollision(...) {\n  car->respawn = true;\n}\n// en Update: SetTransform", "teletransportar en el callback", 3)]),

E("c4_cierre", "cierre", "Resumen de la clase 4", [
  "Repasemos.",
  "El módulo de física escucha con b2ContactListener, y reparte los choques con el userData y OnCollision.",
  "Los sensores detectan sin frenar, y los checkpoints se pasan en orden con el módulo.",
  "Los filtros deciden quién choca con quién, con categorías y máscaras.",
  "Y nunca crees ni destruyas cuerpos dentro del callback.",
  "En la última clase daremos vida a los rivales con inteligencia artificial, y aprenderás a depurar la física."],
  items=[("b2ContactListener + userData", 1), ("Sensores y checkpoints con %", 2), ("Categorías y máscaras", 3), ("Nada de crear/destruir en el callback", 4)],
  siguiente="Clase 5 · La IA de los rivales y depuración"),
]

C5 = [
E("c5_portada", "portada", "La IA de los rivales y depuración", [
  "Última clase. Hoy les damos vida a los rivales: coches que conducen solos, con la misma física que el tuyo.",
  "Verás cómo siguen la pista con waypoints, cómo calculan el volante con un poco de trigonometría, y cómo evitar los muros con rayos.",
  "Y terminaremos con las herramientas y los errores típicos que te ahorrarán horas de depuración."],
  num=5, objetivos=[("Waypoints", 1), ("GetLocalPoint y atan2", 1), ("Rayos y rubber banding", 2), ("Depurar la física", 2)]),

E("c5_ia", "demo", "Seguir la pista con waypoints", [
  "La idea es sencilla: dibujas una lista de puntos a lo largo de la trazada, los waypoints, y el rival va de uno a otro.",
  ("En cada frame, el coche mira el waypoint que le toca. Si está a menos de unos dos metros, pasa al siguiente, y con el módulo vuelve al primero.", {"hl": [9, 10]}),
  ("Para saber hacia dónde girar, GetLocalPoint convierte el objetivo a coordenadas del propio coche.", {"hl": [1]}),
  ("Y con atan2 obtenemos el ángulo hacia el objetivo. El volante es ese ángulo multiplicado por una ganancia, y limitado entre menos uno y uno.", {"hl": [2, 3, 5, 6, 7]}),
  ("En las curvas cerradas, levanta el pie del acelerador.", {"hl": [8]}),
  "Y como usa la misma física que tu coche, también derrapa, y también choca."],
  demo="ia",
  code="b2Vec2 local = b->GetLocalPoint(goal);\nfloat angle =\n    atan2f(local.x, -local.y);\n\nsteer = angle * 2.0f;   // ganancia\nif (steer > 1) steer = 1;\nif (steer < -1) steer = -1;\nthrottle = fabsf(angle) > 0.6f ? 0.4f : 1.0f;\nif ((goal - pos).Length() < 2.2f)\n    target = (target + 1) % WAYPOINT_COUNT;"),

E("c5_local", "calc", "Ejemplo: del objetivo al volante", [
  "Hagamos las cuentas de un caso. El coche está en diez, diez, mirando hacia arriba, y el waypoint está en trece, seis.",
  "GetLocalPoint nos da el objetivo visto desde el coche: tres, menos cuatro. Tres metros a su derecha, y cuatro por delante, porque delante es la y negativa.",
  "El ángulo es atan2 de x y de menos y: atan2 de tres y cuatro, unos treinta y siete grados. Positivo: hay que girar a la derecha.",
  "En radianes son cero coma sesenta y cuatro. Por la ganancia de dos, uno coma veintinueve. Lo limitamos a uno: volante a tope a la derecha.",
  "Y como el ángulo pasa de cero coma seis, el acelerador baja a cero coma cuatro para tomar la curva."],
  lines=[("Coche en (10, 10) mirando arriba · waypoint en (13, 6)", 0), ("local = GetLocalPoint(goal) = (3, -4)", 1), ("angle = atan2(3, 4) ≈ 37°  (+ = derecha)", 2),
         ("steer = 0,64 · 2 = 1,29 → limitado a 1", 3), ("|angle| > 0,6 → throttle = 0,4", 4)]),

E("c5_ajustar", "puntos", "Ajustar la IA", [
  "Una IA así casi nunca sale bien a la primera. Estos son los ajustes típicos.",
  "Si el rival hace zigzag en las rectas, la ganancia es demasiado alta: bájala de dos a uno coma cinco.",
  "Si da vueltas alrededor de un waypoint sin llegar nunca, el radio de llegada es pequeño para su velocidad: súbelo.",
  "Si toma las curvas tarde, apunta más lejos: usa el waypoint siguiente al que toca. Es lo que se llama mirar adelante.",
  "Y si se sale en las curvas, frena antes: baja el umbral del ángulo, o el gas en las curvas."],
  items=[("Zigzag en rectas", "↓ ganancia (2 → 1,5)", 1), ("Órbita alrededor del punto", "↑ radio de llegada", 2), ("Llega tarde a las curvas", "apuntar al waypoint siguiente", 3), ("Se sale en las curvas", "frenar antes / menos gas", 4)]),

E("c5_rayos", "demo", "Rayos para no chocar", [
  "Los waypoints no saben nada de los muros, ni de otros coches. Para eso, la IA puede usar rayos: bigotes que salen del morro.",
  ("Lanzamos un rayo en diagonal a cada lado con RayCast. Si choca con un muro, nos devuelve a qué distancia.", {"hl": [1, 2, 3, 4]}),
  ("Cuanto más cerca esté el muro, más giramos hacia el otro lado. Un muro a la izquierda empuja el volante a la derecha.", {"hl": [5, 6]}),
  "Mira los bigotes de la animación: se ponen rojos al tocar el muro, y el coche corrige.",
  "Sumado al volante de los waypoints, el rival sigue la pista y además se aparta de los muros."],
  demo="rayos",
  code="b2Vec2 dir = b->GetWorldVector(\n    b2Vec2(-0.5f, -1.0f));\nint d = walls->RayCast(x, y,\n    x + dir.x * 70, y + dir.y * 70, nx, ny);\nif (d >= 0)\n    steer += 1.5f * (1.0f - d / 70.0f);"),

E("c5_rubber", "puntos", "Rubber banding: carreras igualadas", [
  "Un último truco que usan casi todos los juegos de carreras: el rubber banding, o efecto goma.",
  "Si el rival va por delante del jugador, se le baja un poco la velocidad máxima.",
  "Si va por detrás, se le sube un poco.",
  "Así, la carrera se mantiene emocionante, tanto si conduces muy bien como si estás aprendiendo.",
  "La clave es que sea sutil: un diez por ciento como mucho. Si el jugador lo nota, parece trampa."],
  items=[("Rival delante", "max_speed × 0,92", 1), ("Rival detrás", "max_speed × 1,08", 2), ("Resultado", "carreras igualadas", 3), ("Sutil", "± 10 % como mucho", 4)]),

E("c5_debug", "puntos", "Depurar la física", [
  "Hablemos de depuración. La física falla de formas muy visuales, y casi siempre por lo mismo.",
  "La herramienta número uno es el modo debug, con efe uno: dibuja todos los fixtures encima del juego. Así ves la física real, y no solo el dibujo.",
  "La segunda es el mouse joint del handout: con el debug activo, puedes agarrar cualquier cuerpo con el ratón y arrastrarlo. Perfecto para probar choques o sacar a un rival de la pista.",
  "La tercera, escribir en pantalla los valores que cambian, como la velocidad o el estado de la carrera. Un breakpoint congela el tiempo; un texto en pantalla te lo enseña en vivo.",
  "Y la cuarta, cambiar una sola cosa cada vez."],
  items=[("F1: debug draw", "ver los fixtures reales", 1), ("Mouse joint", "arrastrar cuerpos con el ratón", 2), ("Valores en pantalla", "velocidad, estado, vueltas", 3), ("Una cosa cada vez", "", 4)]),

E("c5_bugs", "comparar", "Los bugs más típicos", [
  "Y para terminar, los bugs que vas a ver, con su arreglo.",
  "¿El coche se dibuja desplazado de su caja de debug? Dibujas desde la esquina. Usa el origen en el centro.",
  "¿El coche apenas rota en pantalla? Te falta multiplicar por RAD2DEG.",
  "¿Todo cae hacia abajo en tu juego de carreras? La gravedad del mundo no es cero.",
  "¿Los coches atraviesan un muro? Revisa el tamaño del array de la cadena, y el orden de sus vértices."],
  pares=[("DrawTexture(tex, x, y, WHITE);", "DrawTexturePro(..., origin, deg, WHITE);", "sprite desplazado", 1),
         ("GetRotation()", "GetRotation() * RAD2DEG", "casi no rota", 2),
         ("b2World(b2Vec2(0.0f, 10.0f))", "b2World(b2Vec2(0.0f, 0.0f))", "todo cae", 3),
         ("CreateChain(0, 0, pts, 4)", "CreateChain(0, 0, pts, sizeof(pts) / sizeof(int))", "atraviesa muros", 4)]),

E("c5_cierre", "cierre", "Resumen del curso", [
  "Y con esto terminamos el curso. Repasemos las cinco clases.",
  "Uno: Box2D trabaja en metros, con cuerpos, fixtures y un paso fijo.",
  "Dos: vectores y b2Dot, y la diferencia entre fuerza, impulso y velocidad.",
  "Tres: el coche, con arrastre a mano, agarre lateral con límite para derrapar, motor y dirección.",
  "Cuatro: contactos, sensores, checkpoints con módulo, filtros, y nunca destruir en el callback. Y cinco: la IA con waypoints, atan2 y rayos.",
  "Ahora te toca a ti. Practica cada idea en la app de ejercicios, y programa tu juego de carreras. ¡Mucho ánimo!"],
  items=[("Clase 1 · Mundo, cuerpos, fixtures, Step", 1), ("Clase 2 · Vectores, fuerzas, impulsos", 2), ("Clase 3 · El coche: agarre y derrape", 3), ("Clase 4 · Colisiones y carrera", 4), ("Clase 5 · IA y depuración", 4)],
  siguiente="Practica en GameDev Duo"),
]

CLASES = [
  {"num": 1, "titulo": "Los cimientos de Box2D", "escenas": C1},
  {"num": 2, "titulo": "Vectores, fuerzas e impulsos", "escenas": C2},
  {"num": 3, "titulo": "La física del coche", "escenas": C3},
  {"num": 4, "titulo": "Colisiones, sensores y la carrera", "escenas": C4},
  {"num": 5, "titulo": "La IA de los rivales y depuración", "escenas": C5},
]

# Pronunciación (solo para la voz; los subtítulos usan el texto original)
HABLA = [("Box2D", "Box dos D"), ("b2BodyDef", "b dos body def"), ("b2ContactListener", "b dos contact listener"), ("b2Dot", "b dos dot"),
 ("b2Vec2", "b dos vec dos"), ("b2Body", "b dos body"), ("b2CircleShape", "b dos circle shape"), ("b2ChainShape", "b dos chain shape"),
 ("atan2", "arco tangente dos"), ("SetAsBox", "set as box"), ("GetWorldVector", "get world vector"), ("GetLocalPoint", "get local point"),
 ("SetLinearVelocity", "set linear velocity"), ("SetLinearDamping", "set linear damping"), ("SetAngularDamping", "set angular damping"),
 ("SetContactListener", "set contact listener"), ("SetTargetFPS", "set target efe pe ese"), ("SetTransform", "set transform"),
 ("CreateRectangle", "create rectangle"), ("CreateFixture", "create fixture"), ("CreateBody", "create body"), ("CreateLoop", "create loop"),
 ("BeginContact", "begin contact"), ("EndContact", "end contact"), ("OnCollision", "on collision"), ("LapCompleted", "lap completed"),
 ("GetPosition", "get position"), ("DrawTexturePro", "draw texture pro"), ("RAD2DEG", "rad tu deg"), ("PhysBody", "fis body"),
 ("TextFormat", "text format"), ("RayCast", "rei cast"), ("isSensor", "is sensor"), ("userData", "user data"), ("Length", "length"),
 ("max lateral dv", "max lateral de uve"), ("engine accel", "engine aksel"), ("turn speed", "turn spid"),
 ("Step", "step"), ("Drive", "draiv"), ("drifting", "drifting"), ("waypoints", "güeipoints"), ("waypoint", "güeipoint"), ("checkpoints", "checpoints"), ("checkpoint", "checpoint"),
 ("fixtures", "fíxchurs"), ("fixture", "fíxchur"), ("callback", "cólbac"), ("frames", "freims"), ("frame", "freim"), ("handout", "jándaut"),
 ("listener", "lísener"), ("drag", "drag"), ("debug", "dibag"), ("mouse joint", "maus yoint"), ("rubber banding", "ráber banding"),
 ("sizeof", "size of"), ("true", "tru"), ("Raylib", "Rei lib"), ("enum", "enum"), ("switch", "suich"), ("HUD", "jad"),
 ("dos punto cuatro", "dos punto cuatro"), ("C++", "C más más")]
