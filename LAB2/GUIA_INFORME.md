# Assignment 2: qué hemos hecho y cómo escribir el informe

**Entrega: 5 de enero, 23:59.** Informe de 20 páginas como máximo y código de MATLAB aparte.

**Estado a 31 de diciembre:** el código está terminado y da resultados. El informe está sin empezar.

Este documento sirve para escribir el informe sin haber estado en el desarrollo. [PLAN.md](PLAN.md) es el documento técnico, con todas las ecuaciones y la fuente de cada una.

| Si quieres… | Ve a |
|---|---|
| Entender el proyecto en cinco minutos | Secciones 1 y 2 |
| Ejecutar el código | Sección 3 |
| Saber por qué se hizo algo así | Secciones 4 y 5 |
| Copiar números al informe | Sección 6 |
| Saber qué es débil o falta | Sección 8 |
| Escribir tu parte | Sección 9 |

**Etiquetas.** `T6 s8` es el tema 6, slide 8. `A12 p2` es el PDF del enunciado, página 2. `A1 24:29` y `A2 …` son los audios de clase del enunciado (grabaciones 1 y 2); `R1`, `R2` y `R3`, los del tema 6. **[NUESTRO]** marca lo que no dice el profesor: hay que justificarlo en el informe.

---

## 1. Resumen

Cogemos el cohete del Assignment 1 y calculamos cómo tiene que volar para dejar 1000 kg en una órbita circular de 300 km gastando el mínimo propulsante.

- **Llega a la órbita y sobran 577.9 kg** de propulsante en la etapa 2 (un 11 % de lo que lleva).
- **Las pérdidas son 1386 m/s**, menos que los 1800 m/s supuestos en el Assignment 1. **No hay que redimensionar el cohete.**
- El mejor ascenso es subir 9.7 s en vertical e inclinarse 2.31°.
- Lo que limita el resultado es la presión dinámica máxima, que toca el límite de 49.1 kPa.

---

## 2. Cómo está planteado

El profesor pide dividir el vuelo en dos partes independientes (`A12 p1`, `A1 03:54`). El final de la primera es el principio de la segunda.

| | Endo (con atmósfera) | Exo (sin atmósfera) |
|---|---|---|
| Desde / hasta | Despegue → 86 km | 86 km → órbita de 300 km |
| Fuerzas | Gravedad, empuje, drag | Gravedad, empuje |
| Hacia dónde empuja | Vertical y después según la velocidad relativa | Dirección óptima $\hat p_v$ (Pontryagin) |
| Qué se elige | Tiempo de subida vertical y ángulo de kick | $t_{burn1}$, $\vec p_{r0}$, $\vec p_{v0}$ |
| Herramienta | `ode45` + `fminsearch` | `ode45` + `fmincon` |

### El vuelo, paso a paso

1. **Subida vertical** (0 – 9.7 s). Empuje radial.
2. **Kick** (9.7 s). La velocidad relativa gira 2.31° hacia el Este. Es instantáneo.
3. **Gravity turn** (9.7 – 152.3 s). Empuje según la velocidad relativa. La gravedad va tumbando el cohete sola. Dura hasta agotar la etapa 1.
4. **Separación** (152.3 – 157.3 s). Cinco segundos sin motor; al final se suelta la etapa 1.
5. **La etapa 2 acaba la endo** (157.3 – 187.0 s), siguiendo el gravity turn hasta 86 km.
6. **Primer encendido de la exo** (187.0 – 325.4 s). Empuje según $\hat p_v$. Al apagarse, el apoapsis está justo a 300 km.
7. **Coasting** (325.4 – 1955.9 s). Unos 27 minutos sin motor, hasta el apoapsis.
8. **Circularización** (1955.9 s). Un impulso de 74.8 m/s, tratado como instantáneo.

### Hay dos optimizaciones, una dentro de otra

```text
fminsearch elige [subida vertical, kick]          <- endoObjFun.m
   └─ endoFlight simula la endo hasta 86 km
        └─ fmincon busca la mejor exo desde ahí    <- exoOptim.m
             elige [t_burn1, pr0, pv0]
             mínimo de t_burn1 + t_burn2           <- exoObjFun.m
             apoapsis = 300 km                     <- exoConFun.m
   coste = tiempo de motor de la etapa 2 + penalización si se pasa de presión
```

Hace falta anidarlas porque una endo solo es buena si la exo que viene después gasta poco.

---

## 3. El código

### Ejecutarlo

Todo está en la rama **`lab2`** (en `main` no está):

```bash
git checkout lab2
```

Abre MATLAB en `LAB2/` y ejecuta `main`. Tarda alrededor de un minuto, imprime los resultados y guarda cuatro figuras en `figures/`.

- **Toolboxes:** Optimization (`fmincon`) y Aerospace (`atmosisa`). Se ha probado en R2025a. `theme`, que pone las figuras en claro, puede no existir en versiones anteriores: en ese caso borra esa línea de `new_figure`.
- **No muevas la carpeta `LAB2`:** `main.m` llama a `LAB1/CalculateDesignProblem.m`. **Al entregar el código, hay que incluir ese archivo.**
- **La quinta figura (el mapa)** tarda unos 5 minutos más, y por eso está apagada. Se enciende con `plot_map = true` en la sección 10.

### Secciones de `main.m`

| Sección | Qué hace |
|---|---|
| 1. Data | Constantes, cohete del A1, motores y límite de presión |
| 2. Initial conditions | Posición y velocidad en la rampa de Kourou |
| 3. Optimisation of the endo | `fminsearch` busca subida y kick |
| 4. Endoatmospheric flight | Repite la endo con la solución |
| 5. Optimisation of the exo | `fmincon` busca la exo |
| 6. Exoatmospheric flight | Repite la exo, el coasting y la circularización |
| 7. Losses | Pérdidas, balance de ΔV y margen |
| 8. Table of the trajectory | Matriz `trajectory` = `[t r v m]` y tabla de eventos |
| 9. Plots | Cuatro figuras |
| 10. Map | Mapa de subida y kick (apagado) |

Las secciones 4 y 6 repiten el cálculo porque los optimizadores devuelven solo los parámetros, no la trayectoria.

### Funciones

| Archivo | Qué hace |
|---|---|
| `endoFlight.m` | Toda la endo para una subida y un kick dados |
| `endoDeriv.m` | Ecuaciones de la endo (`phase` 1: vertical; 2: gravity turn) |
| `endoEvent.m` | Para la integración a 86 km, o si el cohete cae |
| `endoObjFun.m` | Coste de la endo, con la penalización |
| `exoOptim.m` | Punto de partida, límites y `fmincon` de la exo |
| `exoFlightDeriv.m` | Ecuaciones de estado y co-estado |
| `exoObjFun.m`, `exoConFun.m` | Objetivo y restricciones de la exo |
| `circBurn.m` | ΔV y duración del segundo encendido |
| `coastDeriv.m`, `coastEvent.m` | Coasting hasta el apoapsis |
| `KeplerianElementsFromPosVel.m` | Semieje y excentricidad |

Todo va en unidades SI, menos `Y`, que lleva el kick en grados.

---

## 4. Datos de entrada

**Del Assignment 1:**

| | Etapa 1 | Etapa 2 |
|---|---|---|
| Masa al encender (kg) | 46 851 | 6 956 |
| Propulsante (kg) | 36 903 | 5 360 |
| Estructura (kg) | 2 992 | 596 |

**Lo que se añade en este trabajo:**

| Dato | Valor | De dónde sale |
|---|---|---|
| Empuje etapa 1 | 675 kN a nivel del mar, 749 kN en vacío | 9 × 75 kN del Aquila (press kit de Isar, ref. [13] del A1). El de vacío lo calculamos nosotros |
| Isp etapa 1 | 284 s y 315 s | DLR (ref. [20] del A1), de un motor bastante más grande |
| Área de salida etapa 1 | 0.73 m² las nueve toberas | **[NUESTRO]** Calculada: $(T_{vac}-T_{sl})/p_{sl}$. No es un dato del Aquila |
| Empuje e Isp etapa 2 | 95 kN, 344 s | Refs. [13] y [20] del A1 |
| Área de referencia | 3.80 m² | Diámetro de 2.2 m del A1 |
| $C_D$ | 0.3 constante | C. Ballard, *Conceptual Lay-out of a Small Launcher*, 2012, ec. 3.8 |
| Atmósfera | `atmosisa` hasta 86 km; cero por encima | Es el límite del modelo |
| Lanzamiento | Kourou, 5.26° N, hacia el Este | **[NUESTRO]** Latitud según The Space Devs |
| Límite de presión dinámica | 49.1 kPa | **[NUESTRO]** Ver sección 5 |

**Empuje de la etapa 1.** Crece con la altura porque baja la presión exterior: $T(h)=T_{vac}-p_a(h)A_e$ (`T5 s6`). El consumo es constante. El A1 usaba una Isp media de 300 s; al volar, la media real sale 309 s.

---

## 5. Decisiones y por qué

### Las que vienen del profesor

| Decisión | Fuente |
|---|---|
| Sistema inercial; drag y empuje según la velocidad relativa al aire | `T5 s7`, `R2 00:00–00:22` |
| Kick y pitch constante fundidos en un giro instantáneo | `T6 s9`, `R1 03:09–04:54`. **Pide explicarlo bien** (`A1 04:49–05:14`) |
| La endo acaba entre 80 y 100 km (86 km para nosotros) | `A1 07:51` |
| 5 s sin empuje al separar, y después se actualiza la masa | `A1 09:10–10:46` |
| Exo con $\hat u=\hat p_v$ y `fmincon` sobre $t_{burn1}$, $\vec p_{r0}$, $\vec p_{v0}$ | `T6 s22`, `A12 p2` |
| Minimizar $t_{burn1}+t_{burn2}$ | `A12 p2`, `A1 24:29` |
| Sin drag en la exo; circularización instantánea | `A2 23:37`, `A1 24:04` |

### Las nuestras

Son las que más hay que explicar en el informe.

**1. Optimizar la endo en vez de ajustarla a mano.** El profesor la ajusta por prueba y error (`A1 13:29`). Buscar los dos parámetros con un optimizador da un resultado justificable y usa los mismos parámetros que él.

**2. `fminsearch` en la endo y no `fmincon`.** La presión dinámica tiene un pico en punta a 11 km, donde la atmósfera estándar cambia de tramo, y se lee con un error de hasta 0.1 kPa. `fmincon` calcula pendientes con cambios muy pequeños y ese error se las estropea: lo probamos y no convergía. `fminsearch` solo compara valores.

**3. Penalización de 100 s por kPa.** `fminsearch` no admite restricciones, así que pasarse del límite se castiga en el coste:

$$F=t_{burn,endo}+t_{burn1}+t_{burn2}+100\,\max\left(0,\frac{q_{max}-q_{lim}}{1\ \text{kPa}}\right)$$

- El 100 **no es un dato físico**. Es un número grande a propósito: pasarse 1 kPa ahorra alrededor de 1 s de motor y cuesta 100 s, así que nunca compensa.
- Con un límite de 43.2 kPa, penalizar con 10 o con 100 da la misma masa. Con 0.5 no basta y el optimizador se salta el límite.
- Si se cumple el límite, la penalización vale cero y no toca el resultado.

**4. Límite de presión de 49.1 kPa.** El enunciado no da ninguno. Partimos de 54 kPa, leídos de la figura 10 de Federici et al. (AAS 19-424), y dividimos entre 1.1, el factor a límite elástico para lanzadores de ECSS-E-ST-32-10C (tabla 4-3). **Hay que ser claros en el informe:** los 54 kPa son de otro cohete, y el 1.1 es para cargas estructurales; lo aplicamos nosotros a la presión.

**5. No volver a la atmósfera.** En la exo, el punto más bajo tras apagar el motor tiene que estar por encima de 86 km. Sin esto salían soluciones falsas que volvían a entrar en el aire, donde el modelo ya no tiene drag.

**6. Separación simplificada.** Lo normal es esperar antes y después de soltar la etapa 1. En el Electron pasan unos 3 s hasta la separación y otros 4 s hasta encender (press kit "Live And Let Fly"). Nosotros juntamos toda la espera antes de soltarla, como el profesor. Soltarla al principio de los 5 s cambia el resultado 0.2 kg.

**7. Lanzar hacia el Este desde Kourou.** Es como lo plantea la pizarra (`T6 s8b`) y aprovecha la rotación de la Tierra. La inclinación (5.28°) no se elige: sale de la latitud.

### Lo que se probó y se descartó

| Idea | Por qué no |
|---|---|
| Tabla de prueba y error de la endo | La sustituye el mapa. Sigue en el commit `6d8d2a7` |
| `fmincon` en la endo | No converge (punto 2) |
| Minimizar solo $t_{burn1}$ | Gasta más: acorta el primer encendido a 62 s, alarga el segundo a 95 s y sobran 91 kg en vez de 578 |
| Factor 1.25 (43.2 kPa) | Es el de rotura. Obliga a subir más vertical, el segundo encendido pasa a 72 s y sobran 434 kg |
| Desglosar pérdidas por giro y centrífugas | Complicaban la explicación, y el balance ya cuadra con gravedad y drag |
| J2 | Es el 0.15 % de la gravedad a 300 km |

---

## 6. Resultados

**Todos los números salen de ejecutar `main.m` en un clon limpio de la rama.**

### Tabla de la trayectoria

El profesor pide representar $r$, $v$ y $m$ frente al tiempo (`A12 p3`). Velocidad inercial:

| Evento | t (s) | h (km) | x (km) | y (km) | z (km) | v (m/s) | m (kg) |
|---|---|---|---|---|---|---|---|
| Despegue | 0.0 | 0.00 | 6351.1 | 0.0 | 584.7 | 463.1 | 46850.7 |
| Kick | 9.7 | 0.23 | 6351.4 | 4.5 | 584.7 | 465.6 | 44509.9 |
| Presión máxima | 61.7 | 11.07 | 6362.1 | 34.9 | 585.7 | 912.0 | 31904.6 |
| Fin de la etapa 1 | 152.3 | 61.74 | 6408.9 | 222.7 | 588.8 | 4139.7 | 9948.0 |
| Separación | 157.3 | 65.57 | 6412.0 | 243.1 | 588.9 | 4130.0 | 6955.9 |
| Fin de la endo | 187.0 | 86.00 | 6426.4 | 370.7 | 589.2 | 4515.7 | 6118.3 |
| Fin del primer encendido | 325.4 | 130.08 | 6373.8 | 1181.3 | 578.1 | 7852.0 | 2222.2 |
| Apoapsis | 1955.9 | 300.00 | −3280.7 | 5806.2 | −347.7 | 7651.0 | 2222.2 |
| Órbita final | 1955.9 | 300.00 | −3280.7 | 5806.2 | −347.7 | 7725.8 | 2173.4 |

**Otros valores:** T/W al despegue 1.47; $t_{burn1}$ = 138.4 s; $t_{burn2}$ = 1.7 s; masa en órbita 2173.4 kg = 1000 de carga + 595.6 de estructura + 577.9 de propulsante.

### Pérdidas y vuelta al Assignment 1

| | m/s |
|---|---|
| Gravedad | 1260.3 |
| Drag | 125.6 |
| **Total** | **1385.9** |
| Supuesto en el A1 | 1800 |
| Ganancia por la rotación de la Tierra | 484.8 |
| ΔV que dan los motores | 8625.9 |
| ΔV que sobra | 1042.7 |

**Comprobación:** 7725.8 de órbita + 1385.9 de pérdidas − 484.8 de rotación = 8626.9 m/s. Los motores dan 8625.9: el balance cuadra con 1 m/s de error.

**De dónde sale el margen:** 414 m/s por pérdidas menores, 485 por la rotación (que el A1 no contaba) y 142 porque la etapa 1 rinde más de lo supuesto.

**Cuidado al comparar con los 1800.** Los 1800 del A1 incluían también las pérdidas de presión. En nuestro balance esas pérdidas no están en los 1386, sino dentro del empuje, que ya es menor abajo. Respecto a un motor que diera siempre 315 s, son unos 85 m/s. Sumándolos, el total sería unos 1470 m/s, y la conclusión no cambia.

### Las figuras

**1. Altitud, velocidad y masa** (`altitude_velocity_mass.png`)

![](figures/altitude_velocity_mass.png)

A la izquierda, el vuelo con motor; a la derecha, el coasting, con otra escala de tiempo. La velocidad baja en el coasting porque el cohete sigue subiendo sin motor.

**2. Pitch del empuje** (`pitch.png`)

![](figures/pitch.png)

**Hay que explicar el salto de 9° a 3° a los 187 s.** En la endo el empuje sigue la velocidad relativa; en la exo, la dirección óptima. Son dos problemas independientes y nada los obliga a coincidir. Lo suponemos instantáneo porque no modelamos la actitud. El hueco son los 5 s de separación.

**3. Presión dinámica** (`dynamic_pressure.png`)

![](figures/dynamic_pressure.png)

El máximo, a los 62 s, cae en los 60–80 s de la slide 9 del tema 6.

**4. Altitud frente a velocidad** (`altitude_vs_velocity.png`)

![](figures/altitude_vs_velocity.png)

La trayectoria roza el límite en un punto. El tramo casi vertical del final son los 5 s sin motor: la velocidad se queda quieta y la altura sigue creciendo.

**5. Mapa de la endo** (`endo_map.png`)

![](figures/endo_map.png)

Es la figura que justifica la optimización. **A lo largo de la línea roja sobran entre 576.8 y 577.8 kg**, así que hay muchas parejas de subida y kick casi iguales. Lo que fija el resultado es el límite de presión, no la pareja exacta.

---

## 7. Qué se ha comprobado

| Comprobación | Resultado |
|---|---|
| El código funciona en un clon limpio | Sí, con los mismos números |
| Sin empuje ni drag se conserva la energía | Error relativo de 4·10⁻¹⁴ |
| Gradiente de gravedad frente a diferencias finitas | Error relativo de 8·10⁻¹¹ |
| La exo desde ocho puntos de partida distintos | Siempre 140.08 s de motor |
| La endo desde otro punto de partida (10 s, 2.3°) | 9.7 s, 2.33° y 578.0 kg |
| Órbita final | 300.00 km. La excentricidad es cero porque la circularización lo impone |
| Balance de ΔV | Cuadra con 1 m/s |
| Circularización real en vez de instantánea | Misma masa, probado en el caso difícil ($t_{burn2}$ = 72 s) |

### Sensibilidad

Cada caso se ha vuelto a optimizar. **No está en `main.m`**: son pruebas aparte, útiles para la discusión.

| Caso | Subida (s) | Kick (°) | $q_{max}$ (kPa) | $t_{burn2}$ (s) | Sobra (kg) |
|---|---|---|---|---|---|
| **Base** | 9.7 | 2.31 | 49.1 | 1.7 | **578** |
| Límite de 43.2 kPa | 10.3 | 2.06 | 43.2 | 72.4 | 434 |
| Límite de 54 kPa | 9.2 | 2.23 | 51.5 | 1.5 | 605 |
| $C_D$ = 0.2 | 9.6 | 2.21 | 49.1 | 5.7 | 574 |
| $C_D$ = 0.5 | 9.7 | 2.22 | 46.6 | 1.4 | 524 |
| Empuje constante, Isp de 300 s | 7.5 | 2.27 | 48.7 | 1.4 | 516 |

- **La conclusión aguanta en todos:** el cohete llega y sobra propulsante.
- El dato que más pesa es el límite de presión, que es también el menos sólido.
- Con $C_D$ = 0.2 sobra algo *menos* porque el cohete va más rápido abajo y el límite le obliga a inclinarse menos.
- **Los controles no valen para otro cohete.** Con $C_D$ = 0.5 y los mismos 9.7 s y 2.31°, no llega a 86 km. Hay que volver a optimizar.

---

## 8. Qué es débil y qué falta

### Limitaciones que hay que reconocer en el informe

1. **La aceleración llega a 7.7 g** al final de la etapa 1, porque el empuje no baja mientras el cohete se vacía. En la etapa 2 el máximo es 4.4 g. **No la hemos limitado.** Un cohete real bajaría el empuje o apagaría motores. Falta buscar una cifra de comparación en un manual de usuario.
2. **El límite de presión viene de otro cohete** y está leído de una gráfica.
3. **La cofia no está modelada.** Al llegar a 86 km el flujo de calor sigue siendo de unos 230 kW/m², muy por encima de los 1135 W/m² con los que se suelta la cofia según el manual del Vega C. Se soltaría ya en la exo, y su masa no está en el A1.
4. **`fminsearch` da un mínimo local.** El mapa ayuda a creer que es bueno, pero no lo demuestra. Los casos de 54 kPa y $C_D$ = 0.5 ni siquiera llegan a tocar el límite.
5. **El empuje en vacío y el área de tobera son estimaciones**, con un motor que no es el Aquila.
6. **La endo y la exo se optimizan con reglas distintas**, y de ahí el salto de pitch.
7. **No se modelan** la actitud, el lift, el viento, la variación de $C_D$ con el Mach ni la caída de la etapa 1.

### Pendiente

| Tarea | ¿Imprescindible? |
|---|---|
| Escribir el informe | **Sí** |
| Dibujar un esquema de las fases y otro de las dos optimizaciones | **Sí**, son las dos figuras que faltan |
| Preparar el ZIP del código con `CalculateDesignProblem.m` | **Sí** |
| Cifra de aceleración de un manual, para el punto 1 | Recomendable |
| Prueba con órbita heliosíncrona (96.7°) | Opcional, **sin decidir**. En una prueba previa llegaba, con unos 290 kg menos de margen |

---

## 9. Plan del informe

**En inglés**, con el formato del informe del A1 (`LAB1/report/`).

### Lo que pide el enunciado

| Requisito (`A12 p1`, `A1 03:48–05:18`) | Dónde va |
|---|---|
| Introducción al problema | 1 |
| Teoría: las ecuaciones importantes, razonadas, no todas | 3 y 4 |
| Hipótesis y fuentes de los datos | 2 y 3 |
| Sistema de referencia y por qué el inercial | 3 |
| Explicar bien el kick instantáneo | 3 |
| **Parámetros de diseño de cada fase**, ligados a la teoría | 3 y 4 |
| Tabla de $r$, $v$, $m$ | 5 |
| Comentar los resultados | 5 y 6 |
| Comprobar las pérdidas del A1 | 5 |

### Estructura propuesta

| Sección | Págs. | Responsable |
|---|---|---|
| Portada e índice | 2 | |
| 1. Introduction | 1 | |
| 2. Launcher and mission data | 2 | |
| 3. Endoatmospheric flight | 4 | |
| 4. Exoatmospheric flight | 4 | |
| 5. Results | 4 | |
| 6. Discussion and conclusions | 1.5 | |
| 7. References | 1 | |
| **Total** | **19.5** | |

La cuenta incluye portada, índice y referencias, para ir sobre seguro: el enunciado no aclara si cuentan. Si falta sitio, lo primero que se recorta es la sensibilidad.

### Qué contar en cada una

**1. Introduction.** Qué es optimizar un ascenso y por qué: el A1 supuso 1800 m/s de pérdidas y aquí se comprueba. El problema se divide en dos partes. Objetivos.

**2. Launcher and mission data.** Las dos tablas de la sección 4 de esta guía. Kourou hacia el Este y por qué. Empuje variable de la etapa 1, con su ecuación. Avisar de que el área de tobera es una estimación.

**3. Endoatmospheric flight.**

- Sistema inercial: cada fuerza tiene su sistema propio, pero con ángulo de ataque cero el empuje y el drag van según la velocidad relativa y todo se escribe en el inercial.
- Ecuaciones de movimiento (PLAN, sección 4).
- Fases: vertical, kick, gravity turn, separación. **Por qué se funden el kick y el pitch constante en un giro instantáneo.**
- Parámetros de diseño: duración de la subida y ángulo de kick. Qué pasa si se cambian: con mucho kick el cohete cae; con poco, sube demasiado vertical.
- Límite de presión: de dónde sale y qué tiene de discutible.
- Optimización: por qué `fminsearch`, por qué la penalización y por qué 100.
- *Figura nueva:* esquema de las fases.

**4. Exoatmospheric flight.**

- Encendido, coasting, encendido.
- Hamiltoniano y principio de Pontryagin: por qué el mejor empuje va según $\hat p_v$. Ecuaciones de los co-estados.
- Método híbrido: la teoría da la dirección del empuje y `fmincon` busca los co-estados iniciales. Ayudan los apuntes `context/apuntes/Tema6_Slides16-18_Hamiltoniano.md` y `Tema6_Directo_Indirecto_Hibrido.pdf`.
- Parámetros de diseño: $t_{burn1}$, $\vec p_{r0}$, $\vec p_{v0}$. Punto de partida del profesor.
- Función objetivo: por qué los dos encendidos y no solo el primero (91 kg frente a 578).
- Restricciones: apoapsis a 300 km y no bajar de 86 km.
- Circularización instantánea: con 1.7 s está justificada.
- *Figura nueva:* esquema de las dos optimizaciones (sección 2 de esta guía).

**5. Results.** Por este orden:

1. Mapa de la endo y óptimo elegido. Comentar que hay muchas soluciones casi iguales.
2. Tabla de la trayectoria y figura de altitud, velocidad y masa.
3. Presión dinámica y altitud–velocidad. Aceleración máxima.
4. Pitch, con la explicación del salto.
5. Pérdidas frente a los 1800 m/s y de dónde sale el margen. **Es el cierre del A1: que quede destacado.**
6. Sensibilidad, si hay sitio.

**6. Discussion and conclusions.** El dimensionado del A1 es válido y conservador. Limitaciones de la sección 8. Una idea para comentar: si se cambian los 578 kg que sobran por carga útil, las masas son las mismas en todo el vuelo y la trayectoria también, así que el cohete podría llevar unos 1580 kg. O bien se podría hacer más pequeño.

### Normas

- **No usar la palabra "guidance".** El profesor lo dijo expresamente (`A1 16:25`): esto es *trajectory optimisation*.
- Decir siempre que una hipótesis es nuestra cuando lo sea, y no citar como dato lo que es una estimación.
- Los números salen de la sección 6. Si alguien cambia el código, hay que volver a ejecutarlo y actualizar tabla, texto **y** figuras.
- Las figuras ya están a 300 ppp y en inglés.

### Referencias

Se pueden reutilizar las del A1; para este trabajo hacen falta sobre todo la [4], la [13] y la [20]. Nuevas:

| Para qué | Referencia |
|---|---|
| Ecuaciones, fases y Pontryagin | Slides de las unidades 5 y 6 del curso |
| Presión máxima de 54 kPa | Federici et al., AAS 19-424, arXiv:1910.03268, fig. 10 |
| Factor 1.1 | ECSS-E-ST-32-10C, tabla 4-3 |
| $C_D$ = 0.3 | C. Ballard, *Conceptual Lay-out of a Small Launcher*, tesis de máster, 2012, ec. 3.8 |
| Atmósfera | Documentación de `atmosisa`, MathWorks |
| Latitud de Kourou | The Space Devs |
| Tiempos de separación | Rocket Lab, press kit "Live And Let Fly" |
| Flujo de calor de 1135 W/m² | Manual del Vega C, ref. [4] del A1 |

Antes de entregar hay que completar los datos bibliográficos (autores, universidad, revisión y enlaces) abriendo cada documento.

### Calendario

| Día | Qué |
|---|---|
| 1 ene | Repartir secciones. Decidir lo de la órbita heliosíncrona. Los dos esquemas |
| 2 ene | Borrador de 2, 3 y 4 |
| 3 ene | Borrador de 1, 5 y 6 |
| 4 ene | Lectura cruzada, referencias y recorte a 20 páginas |
| 5 ene | Repaso final, ZIP y entrega antes de las 23:59 |

### Antes de entregar

- [ ] 20 páginas o menos
- [ ] Ningún "guidance" en el texto
- [ ] Todos los números coinciden con la salida de `main.m`
- [ ] Cada figura y cada tabla se menciona y se comenta en el texto
- [ ] Las hipótesis nuestras están dichas como nuestras
- [ ] El ZIP funciona en otro ordenador, con `CalculateDesignProblem.m` dentro

---

## 10. Dónde está cada cosa

| Qué | Dónde |
|---|---|
| Ecuaciones y fuente de cada decisión | [PLAN.md](PLAN.md) |
| Informe entregado del A1 | `LAB1/deliverable/` |
| Por qué se eligieron el motor, los materiales, la Isp… | `LAB1/decisiones_diseno.md` |
| Apuntes de los temas 4, 5 y 6 | `context/apuntes/` |
| Transcripciones de los audios | `context/transcripts/` |
| Texto de los PDF de clase | `context/pdf_text/` |

- **Los PDF de clase no están en el repositorio** (`slides/` está en `.gitignore`): hay que bajarlos de Aula Global.
- **Las transcripciones no llevan minutos.** Para comprobar una cita como `A1 24:29`, busca la frase en el texto o escucha el audio.
- **Trabajad en la rama `lab2`** y haced `git pull` antes de empezar. No subáis los `.asv` de MATLAB.
