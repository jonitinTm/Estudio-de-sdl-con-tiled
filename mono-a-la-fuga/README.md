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
