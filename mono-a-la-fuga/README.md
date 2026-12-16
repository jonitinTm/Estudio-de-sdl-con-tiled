# Mono a la fuga

Juego de móvil (HTML5, un solo archivo) en el que un mono trepa árboles escapando de un gorila.
Abre `index.html` en el navegador del móvil (o con doble clic en el ordenador).

## Controles
- **Toca**: salta al árbol de enfrente.
- **Mantén pulsado en el aire** cerca de una rama: te agarras con la cola y te balanceas.
- **Suelta**: sales disparado. Suelta cuando vayas hacia arriba.
- Ordenador: espacio / flecha arriba, `P` o `Esc` para pausar.

## Contenido
- 20 niveles con estrellas (1 al pasarlo, 2 con la mitad de monedas, 3 con el 90 %).
- Obstáculos que se van desbloqueando: huecos con ramas (N1), espinas (N2), avispas (N3), cadenas de ramas (N4), cocos que caen (N6), mezcla (N9).
- Modo infinito con dificultad creciente y récord de altura.
- Tienda incremental: cola larga, saltos más altos, imán de monedas, casco (escudo) y ventaja frente al gorila.
- El progreso se guarda en `localStorage`.

## Cómo está hecho
- `nuevoMundo()` apila "tramos" (`CH.basic`, `CH.gap`, `CH.thorns`…) con una semilla por nivel, así cada nivel es siempre igual.
- `paso(dt)` avanza la física a 120 Hz: estado del mono `cling` (trepando), `air` (saltando) o `swing` (colgado de la cola, péndulo con restricción de distancia).
- El gorila sube a velocidad fija por nivel y nunca se queda más lejos que `stats().gap`.

## Versión 2: rapidez y tensión
- Todo va un 30 % más rápido (en infinito acelera hasta un 75 % con la altura) y el gorila va siempre pegado, en pantalla.
- **Racha**: monedas seguidas suben el multiplicador; cada x10 da +5 monedas.
- **Turbo Plátano**: la barra se llena con monedas, sustos y volteretas; al llenarse el mono sale disparado, invencible, rompiendo avispas y cocos.
- **Potenciadores**: imán, cohete (turbo instantáneo) y burbuja (aguanta un golpe).
- **¡Por los pelos!**: escapar con el gorila a punto de cogerte da +3 monedas.
- Zumo: música procedural que se acelera con el peligro, latido del corazón, zoom y temblor de cámara, cámara lenta al morir, destellos, resplandor rojo del gorila, rayos de luz, líneas de velocidad, confeti, monedas que vuelan al marcador, mono que se estira, parpadea y da volteretas, gorila que te mira y estira los brazos hacia ti.

## Versión 3: más enemigos, poderes y cosas para niños
- Cámara lenta al morir mucho más marcada (x0,1), con zoom, pantalla en gris, el mono saliendo volando con ojos en X y el gorila lanzándose a por él ("¡ÑAM!").
- Enemigos nuevos: serpientes que bajan por el tronco (N5), arañas colgando (N7), tucanes que cruzan con aviso (N8), murciélagos que vuelan en ocho (N11).
- Setas trampolín (¡BOING!) que te lanzan con voltereta.
- Poderes nuevos: reloj (congela al gorila), monedas x2, supersalto y plátano de oro (+10).
- Letras M-O-N-O escondidas en cada nivel: reúne las cuatro para +30 monedas y turbo.
- Tienda de aspectos: 8 colores de mono (incluido arcoíris animado) y 6 gorros (flor, gorra, gafas, hélice, corona).
- Cofre diario con racha de días seguidos.
- iPad y pantallas anchas: los laterales se rellenan con selva.

## Versión 4: más rápido, modo historia y jefes
- El salto de un tronco a otro va mucho más rápido (vuelo acelerado con la misma trayectoria) y el mono trepa más deprisa.
- **Saltos en cadena**: saltar justo al aterrizar da "¡RÁPIDO! / ¡VELOZ! / ¡IMPARABLE!", carga el turbo y da monedas extra.
- **Modo historia**: 20 niveles y 3 jefes (Gruñón, Gruñón Mayor con casco y Rey Gorila con corona). En el mapa los jefes aparecen como casillas especiales.
- **Combate de jefe**: coge los cocos bomba para lanzárselos al gorila; esquiva las rocas que lanza por los carriles marcados en rojo. ¡K.O.!
- **Tiras de cómic** animadas, con viñetas que entran rebotando, onomatopeyas y sonidos mínimos, antes y después de cada jefe y al empezar. Se pueden volver a ver desde el mapa.

## Versión 5: más vertical, niveles más largos y fondo nuevo
- El cruce de un tronco a otro es más lento en horizontal pero cada salto sube mucho más (~200 px frente a ~115). El mono trepa más rápido y el gorila sube a la par.
- Niveles más largos: 10 + 1,5 × nivel tramos (antes 6 + nivel).
- Fondo nuevo con capas: cielo con horizonte, sol con anillos o luna con estrellas, montañas con bruma, nubes esponjosas que se mueven, pájaros, palmeras y árboles con flores y lianas que se mecen, y hojas, pétalos o luciérnagas según la hora del día. Una bruma entre capas deja el juego en primer plano.

## Versión 6: niveles más grandes y pasables
- Tramos adaptados al salto más alto: espinas más separadas (240 px), enemigos con más hueco y algo más lentos en niveles altos.
- **Cadena de ramas** (nivel 4) rehecha: troncos cortos con huecos y ramas como atajo con monedas. Antes salía bien el 27 % de las veces con un jugador al azar, ahora el 80 %.
- Soltar la rama siempre lanza al mono hacia arriba (y más fuerte si sueltas en buen momento): los huecos pasan del 51 % al 88 %.
- **Bandera a mitad de nivel**: si te atrapan después de pasarla, puedes seguir desde ella sin perder lo conseguido. Se ve en la barra de progreso.
- Probado con un bot que juega todos los niveles y otro que mide la tasa de éxito de cada tipo de tramo.

## Versión 7: cazador, niveles con sentido y modo pruebas
- **Cazador** (nuevo en el nivel 12): un explorador con salacot en un puesto de madera. Avisa con un triángulo "!" y pitidos; su láser rojo te sigue, luego parpadea y se queda fijo, y entonces dispara un tapón de corcho. Muévete cuando parpadee. Si saltas contra él lo echas del puesto (+5 monedas y turbo).
- **Niveles diseñados**, cada uno con nombre e icono en el mapa: presentan una sola cosa nueva (primero fácil), la practican junto con lo ya aprendido, dan un respiro con la bandera a mitad, mezclan todo y terminan con un reto final. Del 13 al 20 son repasos temáticos (Selva salvaje, Emboscada, La última copa…).
- **Modo pruebas** en el mapa de la historia: abre todos los niveles y jefes para elegir el que quieras.

## Versión 8: un perseguidor por mundo y el dragón final
- **Mundo 1 (niveles 1-7):** te persigue **Gruñón**, el gorila, porque le robaste su plátano de oro.
- **Mundo 2 (8-14):** te persigue **Manchas**, el jaguar, porque le pintaste bigote mientras dormía la siesta.
- **Mundo 3 (15-20):** te persigue **Doña Pluma**, la lechuza, porque la despertaste tocando el tambor. Lanza piñas.
- Al vencer a cada uno, Tico pide perdón (le devuelve el plátano, le limpia el bigote, le canta una nana) y se hacen amigos.
- **Jefe final: Ascuas, el dragón del volcán.** Vuela arriba y lanza llamaradas por un camino (aviso naranja) y bolas de fuego. Tus amigos te ayudan: Gruñón te pasa cocos bomba, Manchas espanta el fuego y Doña Pluma te protege con plumas. Al final resulta ser un lagartito con frío.
- En el modo infinito el perseguidor cambia con la altura y te avisa.

## v9 — Arte nuevo de Tico y Gruñón
- Contorno de dibujo animado (silueta oscura dibujada antes del personaje).
- Tico: ojos grandes con brillos, cejas y bocas según el ánimo, mechón, bufanda con lunares que ondea, cola con punta clara y luz de borde.
- Gruñón: pelaje con mechones, lomo plateado, pecho marcado, nudillos, ojos rojos brillantes cuando se enfada, colmillos y estados (dormido, mareado, feliz).

## v10 — Niveles con sentido
Reglas de la selva que sigue el generador:
1. **Los troncos se acaban**: en avispas, arañas, murciélagos y combo picante los árboles van por turnos
   (escalera), así que hay que cruzar sí o sí, y el peligro vigila justo la altura de ese salto.
2. **Lianas y setas obligatorias**: en un claro el hueco es más alto que el mejor salto posible
   (incluso con todas las mejoras), así que solo se cruza con la liana. La seta está al final de un
   tronco y el siguiente árbol empieza más alto de lo que llega un salto normal.
   Las lianas cuelgan de las copas y al soltarlas te catapultan.
3. **Monedas en la ruta**: dibujan la parábola del salto bueno; las letras M-O-N-O van en mitad de esos saltos.
4. **Regalos útiles**: solo aparecen en los descansos y dependen de lo que viene (burbuja antes de
   enemigos, imán antes de lianas, reloj antes de pinchos...). Plátano de oro como premio tras un tramo obligado.
5. **Historia y jefes siempre iguales**: todo sale de una semilla fija por nivel y lo que se decide en
   partida (cocos, fuego del dragón) usa una semilla aparte, así el mapa no cambia nunca.
6. **Modo infinito por zonas**: Claro de lianas, Bosque de pinchos, Setas saltarinas, Nido de avispas,
   Rincón de arañas, Palmeral, Cielo de tucanes, Coto del cazador, Cueva oscura y Selva picante.
   Cada zona tiene cartel, se alarga con la altura y entre zonas hay un descanso con un regalo para la siguiente.
7. **Combo picante**: pinchos en la parte baja de cada tronco, así que hay que saltar desde lo más alto,
   y allí se puede esperar a que pase la avispa.
8. Si el perseguidor está pegado a ti va un poco más lento (resopla), para que esperar a la avispa no sea imposible.
   Al acabar el cohete solo aterrizas donde hay tronco de verdad.

Comprobado con un jugador automático que mira antes de saltar: se pasan los 20 niveles y los 4 jefes.
También se ha comprobado que los claros con liana y los árboles con seta no se pueden pasar sin usarlas,
ni siquiera con todas las mejoras de salto.

## v11 — Lianas amables, turbo controlado, más reto y tienda nueva
- **Lianas**: se agarran desde un 35 % más lejos y, al soltar, la liana te lanza justo al siguiente
  árbol (o a la siguiente liana de la cadena) sin pasarse. Lo difícil ya no es la física, sino elegir
  cuándo soltar: en niveles altos hay una avispa o un murciélago vigilando la salida.
- **Turbo Plátano controlado**: dura 1,7 s (antes 3,2), sube más despacio y la barra se llena unas
  1-2 veces por nivel en vez de 5-6. Se corta al llegar a una liana o una seta. Completar M-O-N-O da
  monedas y una burbuja en vez de turbo.
- **Dificultad**:
  - El perseguidor es más rápido y aprieta más cuanto más tardas.
  - Los descansos son más cortos y, desde el nivel 8, salen cada 4 peligros en vez de cada 3.
  - Los niveles son algo más cortos pero más densos.
  - En los cruces de niveles altos se alternan avispas, arañas y murciélagos.
  - En el modo infinito la velocidad sube antes y las zonas son más largas.
  - El dragón usa solo tramos con dos árboles para que siempre se pueda esquivar el fuego.
- **Tienda de mejoras**: icono, nivel (2/5) y efecto exacto de cada mejora ("alcance 140 ➜ 154"),
  cuánto falta para comprarla y cuatro mejoras nuevas: Regalos largos, Plátano turbo, Bolsa grande
  y Burbuja de salida.

## v12 — Auditoría de justicia

Se jugaron todos los niveles y jefes con dos jugadores automáticos: uno cuidadoso y otro "niño",
que mira poco hacia delante y salta sin pensar. En cada muerte se volvió 0,75, 1,5 y 2,25 s atrás y
se probaron 40 jugadas al azar. Si ninguna se salvaba, la muerte se marcó como **trampa**.

| Ronda | Partidas ganadas | Muertes | Trampas |
|---|---|---|---|
| 1 (cuidadoso) | 69/72 | 108 | serpientes que tapaban los dos troncos |
| 2 (niño) | 37/48 | 391 | 19 |
| 3 (niño, tras arreglos) | 37/48 | 341 | 4 casos sueltos |

Arreglos:
- **Serpientes**: ya no bajan sin fin. Cada una patrulla un tramo de su tronco y va más despacio.
  Antes, dos serpientes podían tapar los dos troncos a la vez.
- **Pinchos**: hay más hueco entre zonas. Con el salto mejorado al máximo podías caer dentro de la
  siguiente.
- **Cámara en iPad**: en pantallas anchas ahora se ve más de lo que viene por arriba (antes ~325 px).
- **Murciélagos**: tienen un vuelo más plano, una caja de golpe más pequeña y van algo más lentos.
- **Tramo mixto**: los pinchos de abajo son más cortos.
- **Gorila / perseguidor**: la prisa máxima es menor y frena más cuando ya está pegado.
- **Avispa de la cadena de lianas**: va más lenta.
- **Pájaros**: avisan un 40 % antes, están más separados y van un poco más lentos.

## v13 — Más diversión

Análisis: los niveles altos duraban hasta 2,5 minutos solo trepando, siempre con los mismos
4-5 tramos. Había mucho peligro, pero pocos momentos "¡hala!", nada que buscar y un final sin clímax.

- **🌺 Flor cañón** (mecánica nueva): un claro enorme sin lianas. La flor te traga, apunta de lado a
  lado y te dispara cuando tocas. La trayectoria se dibuja con puntos, que se ponen VERDES cuando
  apunta bien (y sale "¡TOCA!"). Las monedas marcan el tiro correcto. En niveles altos hay 2 o 3 flores
  seguidas.
  - Es amable: si fallas, la flor te escupe flojito y te vuelve a tragar ("¡PUAJ!").
  - La flecha arranca justo antes del verde y el perseguidor va más lento mientras estás dentro.
  - Si apuntas casi perfecto: "¡PERFECTO! +2".
  - Es un tramo obligatorio: sin la flor el claro no se cruza, y el turbo se corta antes de llegar.
  - Sale en varios niveles de historia y en la zona "🌺 Jardín de flores" del modo infinito.
- **🍌 3 plátanos secretos por nivel**: brillan en los descansos, fuera del camino de monedas. Para
  cogerlos hay que saltar antes de tiempo. Dan +15 monedas y una celebración. Se guardan aunque los
  cojas en partidas distintas y se ven en el marcador, en la pantalla de victoria y en el selector.
  - Estrellas nuevas: ★ por escapar, ★ por el 70 % de las monedas, ★ por los 3 plátanos.
- **¡SPRINT FINAL!**: en los últimos ~110 m del nivel las monedas valen doble, la música acelera, el
  perseguidor ruge y los bordes de la pantalla laten. El final de cada nivel ahora es un clímax.
- **Niveles más cortos**: el 20 pasa de 32 a 25 tramos (unos 107 s del jugador automático en vez de
  ~160). Hay menos repetición y la misma variedad.

## v14 — Parámetros de diversión (especificación externa aplicada)

Se pidió a un revisor externo (ChatGPT) una especificación medible de diversión para niños de
6-10 años. Este apartado recoge todo lo que se ha aplicado de ella.

**Ajustes centralizados**
- Todos los números de equilibrio están en `GAME_BALANCE`, al principio del script: avisos,
  asistencia, reglas de generación, economía, rachas y turbo.

**Jugadores automáticos con perfiles**
- Se mide con tres perfiles, que tienen reacción, anticipación, paciencia y despistes distintos:
  cuidadoso, intermedio e impulsivo.
- Cada tramo y cada nivel se juega 10-24 veces por perfil.

**Serpientes**
- Al despertar se paran 1,3 s, tiemblan y muestran una "!" roja.
- Una franja roja marca la zona que patrullan.
- Son más lentas y están más separadas.
- Supervivencia del impulsivo: 17 % → 79 %.

**Avispas, arañas y murciélagos**
- Son más lentos, y las avispas se paran 1,1 s en los extremos de su patrulla.
- Las arañas se quedan quietas arriba y abajo.
- Sus cajas de golpe son más pequeñas, más o menos el 80 % de su tamaño.
- Las avispas que vigilan las lianas solo salen en niveles altos.

**Tiempos de aviso**
- Cocos: 1,3 s.
- Tucanes: 1,15 s.
- Cazador: fija la mira 0,55 s antes de disparar, y antes de eso se ve el láser.

**Validador de niveles**
- Nunca hay 3 tramos iguales seguidos.
- Como mucho 3 tramos del mismo tipo en cualquier ventana de 10.
- Como mucho 5 por nivel y el 25 % del nivel.
- Flores: como mucho 2-3 por nivel y nunca seguidas.
- El reto final usa algo ya practicado.

**Banderas de control**
- Cada nivel tiene 1, 2 o 3 banderas según su duración estimada.
- Con 1 bandera va a mitad del nivel; con 3, al 30, 60 y 85 %.

**Ayuda automática**
- Si mueres 2 veces seguidas en el mismo tramo, el peligro se marca con anillos rojos.
- A las 3 muertes los peligros van un 10 % más lentos.
- A las 4, un 20 % más lentos.
- A las 5 te da una burbuja de ánimo.

**Tutoriales sin texto**
- Pictogramas animados (toca, mantén, suelta, espera, toca en verde...) con textos de 2-4 palabras.

**Economía**
- La primera compra llega hacia el nivel 2. Después, una cada 2 niveles más o menos.
- Hay premios que no se compran:
  - un sombrero por cada jefe
  - el disfraz de dragón
  - el disfraz de plátano por encontrar los 60 plátanos secretos
- El primer plátano secreto de cada nivel da un premio extra.

**Jefes**
- Si mueres después de haberle dado al jefe, sigues desde donde ibas: "💪 Seguir (le quedan N)".

**Rachas**
- Saltos encadenados: RÁPIDO con 2, VELOZ con 4 e IMPARABLE con 6.
- Combo de monedas: 2,5 s entre moneda y moneda.
- Si faltas un día, la racha diaria baja 2 en vez de volver a 1.

**Efectos y sonido**
- Temblores de pantalla más cortos y destellos de pantalla más suaves.
- Botón "Efectos suaves".
- El sonido tiene 3 modos: música y efectos, solo efectos, y nada.

**Datos de prueba**
- En el modo pruebas, el botón "📊 Datos de prueba" guarda en el iPad intentos, muertes con su
  causa, tiempos y ayudas.
- Ver `PRUEBAS_CON_NINOS.md`.

**Arreglos encontrados al medir**
- Mantener pulsado en la cadena de lianas volvía a agarrar la liana de abajo y el mono se quedaba
  en bucle.
- La ventana verde de la flor era demasiado corta en niveles altos. Ahora la mira va más lenta
  mientras está en verde.

**Pendiente**
- Pruebas con niños de verdad.
- Un "Tico fantasma" que haga una demostración.
- Más disfraces y gorros.
- Más variedad de música.
- Revisar con niños la duración y las fases de los jefes.
