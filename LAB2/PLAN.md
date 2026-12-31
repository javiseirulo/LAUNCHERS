# Plan del Assignment 2: trayectoria de ascenso

**Para escribir el informe, empezad por [GUIA_INFORME.md](GUIA_INFORME.md).** Este documento es el detalle técnico.

**Entrega: 5 de enero, 23:59.** Informe de 20 páginas como máximo, y código de MATLAB aparte.

## Cómo leer las fuentes

| Etiqueta | Qué es |
|---|---|
| `T6 s8` | Tema 6, slide número 8 (el número impreso en la slide). `T5`, `T2`, `T1` igual |
| `T6 s8b`, `T6 s9b` | Las dos hojas intercaladas en tu PDF del tema 6, con la foto de la pizarra de la endo y tus notas (páginas 9 y 11 del PDF) |
| `A12 p2` | `Assignment 1 & 2.pdf`, página 2 |
| `R1 07:22` | Audio del tema 6, Recording 1, minuto 07:22. También `R2` y `R3` |
| `A1 33:32`, `A2 00:11` | Audios de Assignment 1 & 2, Recordings 1 y 2 |
| **[NUESTRO]** | No lo dice el profesor ni las slides. Hay que justificarlo en el informe |

---

## 1. Qué hay que hacer

> "For the rocket you sized on Assignment 1, optimize its trajectory for the atmospheric and exo-atmospheric flight until payload release." (`A12 p1`)

El problema se divide en **dos partes independientes** (`A12 p1`, `A1 03:54`):

| | Endo | Exo |
|---|---|---|
| Qué es | Simulación en bucle abierto. El profesor la ajusta por prueba y error (`A1 13:29`); nosotros, además, la optimizamos (sección 5) | Problema de optimización (`A1 13:44`) |
| Qué ajustamos | Tiempo de subida vertical y kick angle (`A12 p2`, `A1 13:20`) | $t_{burn1}$, $\vec p_{r0}$, $\vec p_{v0}$ (`A12 p2`, `A1 33:32`) |
| Herramienta | `ode45` (`T6 s8b`) + `fminsearch` **[NUESTRO]** | `fmincon` + `ode45` (`A12 p2`) |
| Dirección del empuje | Radial, luego velocidad relativa (`T6 s8b`) | $\hat u=\hat p_v$ (`T6 s22`) |

Al final se comprueba si las pérdidas de 1.8 km/s que supusimos en el Assignment 1 bastaban. Si no, se vuelve al staging con más ΔV (`T2 s32`, `A1 02:34–03:44`).

**El informe pide** (`A12 p1`): introducción; razonamiento teórico con las ecuaciones importantes; hipótesis y fuentes de datos; **parámetros de diseño de cada fase**, relacionados con la teoría; y comentar resultados. También una tabla de $r$, $v$, $m$ frente al tiempo, y gráficas (`A12 p3`, `A2 07:59`). **No usar la palabra "guidance"** (`A1 16:25`).

---

## 2. Datos de partida

### 2.1 Del Assignment 1 (salida de `LAB1/main.m`, ejecutado hoy)

| | Etapa 1 | Etapa 2 |
|---|---|---|
| Masa al encender (kg) | 46 851 | 6 956 |
| Propulsante (kg) | 36 903 | 5 360 |
| Estructura (kg) | 2 992 | 596 |
| Isp (s) | 300 | 344 |

Carga útil 1000 kg, órbita circular de 300 km, ΔV total 9526 m/s. El dimensionado usa una Isp constante por etapa, porque el reparto óptimo trabaja con $c_k=I_{sp,k}\,g_0$. En el A2 la de la etapa 1 pasa a variar con la altura (`R3 03:43`); 300 s es la media de sus dos valores.

Coincide con el informe entregado (`LAB1/deliverable`, Tablas 2 y 4).

### 2.2 Motor

El empuje sale de un motor real de tamaño parecido, el Aquila, con $\dot m$ constante (`R2 01:28–02:11`).

**Etapa 1: el empuje crece con la altura.** De $F=\dot m v_e+(p_e-p_a)A_e$ (`T5 s6`), con $T_{vac}=\dot m v_e+p_eA_e$:

$$T(h)=T_{1,vac}-p_a(h)\,A_{e1}\qquad \dot m_1=\frac{T_{1,sl}}{I_{sp1,sl}\,g_0}\qquad T_{1,vac}=\dot m_1I_{sp1,vac}\,g_0\qquad A_{e1}=\frac{T_{1,vac}-T_{1,sl}}{p_{sl}}$$

| Dato | Valor | De dónde sale |
|---|---|---|
| $T_{1,sl}$ | 9 × 75 = 675 kN | Oficial, press kit de Isar (ref. [13] del A1) |
| $I_{sp1,sl}$, $I_{sp1,vac}$ | 284 s, 315 s | DLR, misma tobera a nivel del mar y en vacío (ref. [20] del A1) |
| $\dot m_1$ | 242.4 kg/s, dura 152.3 s | Calculado |
| $T_{1,vac}$ | 749 kN | **[NUESTRO]** estimado, no es un dato del Aquila |
| $A_{e1}$ | 0.73 m² en total | **[NUESTRO]** estimado, no es un dato del Aquila |

Hipótesis: tamaño del Aquila con la eficiencia del motor del DLR, que es mucho más grande.

**Etapa 2: constante.** $T_2=95$ kN e $I_{sp2}=344$ s, con otra tobera. $\dot m_2=28.2$ kg/s, dura 190.3 s.

### 2.3 Lo que las slides no dan

| Dato | Propuesta | Estado |
|---|---|---|
| Diámetro → área $S$ | 2.2 m → 3.80 m² | Del A1 |
| $C_D$ | 0.3 constante | Fuente: C. Ballard, *Conceptual Lay-out of a Small Launcher*, tesis de máster, 2012, ec. 3.8. La tesis comprobó que subirlo a 0.5 cerca de Mach 1 apenas cambia la trayectoria. En nuestro caso, con 0.5 en todo el vuelo hay que volver a optimizar, y sobran 524 kg en vez de 578 |
| Densidad $\rho(h)$ y presión $p_a(h)$ | `atmosisa` hasta su límite; por encima, cero | El límite es 84 852 m geopotenciales, 86.0 km reales. `atmosisa` pide $h_{gp}=R_Eh/(R_E+h)$. Quitar el drag en el límite del modelo: `R3 04:55–05:10`. La exponencial de `T6 s10` queda como comprobación |
| $q_{max}$ admisible | 54/1.1 = 49.1 kPa | **[NUESTRO]** Los 54 kPa se leen de la figura 10 de Federici et al., AAS 19-424 (arXiv 1910.03268), lanzador ligero derivado del Vega: es otro cohete. El 1.1 es el factor a límite elástico para lanzadores de ECSS-E-ST-32-10C, tabla 4-3; es para cargas estructurales y lo aplicamos nosotros a la presión |
| Lugar de lanzamiento | Kourou, 5.26° N | **[NUESTRO]** Latitud del centro espacial según The Space Devs, elegida por Javi. ESA da 5°3′ para Kourou |
| Órbita final | Circular, 300 km (del A1), inclinación ≈ 5.3° | La inclinación sale de lanzar hacia el Este, como en `T6 s8b` |

---

## 3. Hipótesis

| Hipótesis | Fuente |
|---|---|
| Sistema inercial (ECI), con $z$ en el eje de rotación de la Tierra: $\vec\omega_E=[0,0,7.2921\cdot10^{-5}]$ rad/s | `T6 s9b`, `T5 s7`, `R2 00:22` |
| Velocidad relativa $\vec v_r=\vec v-\vec\omega_E\times\vec r$ para el drag y para dirigir el empuje | `T5 s7` (tu nota), `R2 00:00–00:13` |
| Kick y pitch constante instantáneos: de pitch 90° se pasa directamente al gravity turn | `T6 s9`, `R1 03:09–04:54` |
| $\dot m$ constante en las dos etapas; empuje variable con la altura en la etapa 1 y constante en la 2 | `R2 02:04–02:11`, `R3 03:43`, `T5 s6` |
| Sin actitud: solo importa la dirección del empuje | `R1 12:19–13:29` |
| Sin lift | `T5 s5` ("generally neglected") |
| La etapa 2 vuela casi en vacío: sin término de presión | **[NUESTRO]** |
| Gravedad central, sin J2. La slide dice que J2 "appears adequate", pero la pizarra usa $-\mu/r^2$. A 300 km es el 0.15 % de la gravedad; con los mismos controles, el apoapsis de la exo cambia 4.6 km (prueba previa) | `T6 s8b`, `A12 p4` |
| Sin drag en la exo | `A2 23:37`, `T6 s12` |
| Circularización instantánea | `A1 24:04`, `A2 15:17` |

---

## 4. Ecuaciones

**Endo** (`T5 s7`, `T6 s8b`, `T6 s9b`)

$$\dot{\vec r}=\vec v\qquad \dot{\vec v}=-\frac{\mu}{r^3}\vec r+\frac{T(h)}{m}\hat u-\frac{\rho S C_D v_r}{2m}\vec v_r\qquad \dot m=-\dot m_k$$

$$\text{phase 1: }\hat u=\hat r\qquad\qquad \text{phase 2: }\hat u=\hat v_r\qquad\qquad \rho=\rho(h)\ \text{de atmosisa}$$

**Kick** (`T6 s8b`, `R1 07:06–09:41`)

$$\vec v_{gt}=v_{vr}\,(\sin\chi\,\hat e+\cos\chi\,\hat r)\qquad \hat e=\frac{\vec\omega_E\times\vec r}{\lVert\vec\omega_E\times\vec r\rVert}$$

Es una velocidad **relativa**. Para guardarla en el estado, que es inercial, se le suma $\vec\omega_E\times\vec r$.

**Exo** (`T6 s18`, `s21`, `s22`; `A12 p4`)

$$\dot{\vec v}=\frac Tm\hat p_v-\frac{\mu}{r^2}\hat r\qquad \dot{\vec p}_r=-\vec p_v\cdot\nabla\vec g\qquad \dot{\vec p}_v=-\vec p_r\qquad \nabla\vec g=-\mu\Big[\frac{I}{r^3}-3\frac{\vec r\vec r^T}{r^5}\Big]$$

**Pérdidas** (`T1`, "Dynamics of Rocket Flight", páginas 17 y 18 del PDF)

$$\Delta v_{TOT}=v_f+\int\frac Dm\,dt+\int g\sin\gamma\,dt$$

### Cuidado al copiar la pizarra

| Dónde | Qué pone | Qué usamos y por qué |
|---|---|---|
| `T6 s8b` y `s9b` | $\dot v=\frac1m(-\frac{\mu}{r^2}\hat r+\dots)$ | La gravedad **no** se divide por $m$: en `T5 s7`, $\vec G=-m\frac{\mu}{R^3}\vec R$ y la masa se cancela |
| `A12 p3` | `stateExo(end, 2:4)` y `(end, 5:7)` | `1:3` y `4:6`. `ode45` devuelve el tiempo aparte, y `A12 p4` ya usa `state(1:3)` |
| `A12 p3` | `Ceq = (ra - 500)*1e-6` | `ra` es un **radio**: se compara con $R_E+h$, en las mismas unidades |
| `A12 p4` | `deriv = [rdot, vdot, ...]` | En columna, con `;`. Lo exige `ode45` |

---

## 5. Qué minimizar

**Función objetivo:** $t_{burn,tot}=t_{burn1}+t_{burn2}$. Es la primera que escribe el profesor en la pizarra (`A12 p2`, `A1 24:29`). Equivale a su otra opción, minimizar $1/m_f$ (`A1 25:14`), porque $m_f=m_0-\dot m\,t_{burn,tot}$.

**La circularización es instantánea** (`A1 24:04–24:29`, `A2 15:17`): no se integra. Se calcula en el apoapsis, y de ahí sale $t_{burn2}$ **[NUESTRO: Tsiolkovsky, como en el A1]**:

$$\Delta v_{circ}=\sqrt{\frac{\mu}{r_a}}-\sqrt{\mu\Big(\frac{2}{r_a}-\frac1a\Big)}\qquad t_{burn2}=\frac{m_1}{\dot m}\Big(1-e^{-\Delta v_{circ}/(I_{sp}g_0)}\Big)$$

con $m_1$ la masa al acabar el primer encendido.

### Optimización de la endo **[NUESTRO]**

El profesor ajusta la endo a mano (`A1 13:29`). Nosotros buscamos la subida vertical y el kick que menos propulsante gastan, sin pasar de $q_{max}$. Cada prueba simula la endo y calcula la mejor exo desde ahí:

$$\min_{t_{vr},\,\chi}\;F=t_{burn,endo}+t_{burn1}+t_{burn2}+100\,\max\!\Big(0,\;\frac{q_{max}-q_{lim}}{1\text{ kPa}}\Big)$$

$t_{burn,endo}$ es el tiempo que la etapa 2 necesita para acabar la endo. La etapa 1 siempre gasta todo su propulsante, así que no cuenta.

**Por qué hay una penalización de 100 s por kPa (hay que explicarlo en el informe):**

- `fminsearch` no admite restricciones. La forma de imponer el límite es empeorar $F$ cuando se supera.
- Pasarse 1 kPa ahorra alrededor de 1 s de motor y cuesta 100 s, así que nunca compensa.
- El 100 no es un dato físico, solo un número grande. Con un límite de 43.2 kPa, 10 y 100 dan la misma masa (433.8 kg); con 0.5, que es menor que el ahorro, el optimizador se salta el límite y llega a 48.7 kPa.
- Si se cumple el límite, la penalización vale cero: no cambia el tiempo de motor del resultado.

**Por qué `fminsearch` y no `fmincon`:** $q$ tiene un pico en punta a 11 km, donde la atmósfera estándar cambia de tramo, y se lee en los puntos de `ode45`, con un error de hasta 0.1 kPa. `fmincon` calcula pendientes con cambios muy pequeños, ese error las estropea y no converge. `fminsearch` solo compara valores.

### Resultado

| | |
|---|---|
| Subida vertical y kick | 9.7 s y 2.31° |
| $q_{max}$ | 49.08 kPa a los 61.7 s |
| Final de la endo | 86 km a los 187.0 s; la etapa 2 enciende 29.7 s en la endo |
| $t_{burn1}$, $t_{burn2}$ | 138.4 s y 1.7 s |
| Órbita final | Circular, 300 km, $i=5.28°$, a los 1955.9 s |
| Propulsante que sobra | 577.9 kg |

Desde otro punto de partida (10 s y 2.3°) sale prácticamente lo mismo: 9.7 s, 2.33° y 578.0 kg. `fminsearch` encuentra un mínimo local, así que esto da confianza pero no lo demuestra.

**Muchas soluciones equivalentes.** El mapa (`figures/endo_map.png`) enseña que, a lo largo de la línea de 49.1 kPa, sobran entre 576.8 y 577.8 kg para subidas de 8 a 12 s. Lo que fija el resultado es el límite de presión. La nuestra cumple el kick de menos de 2–3° (`T6 s8`).

**Pérdidas y margen.** Gravedad 1260 m/s y drag 126 m/s: 1386 m/s en total, frente a los 1800 supuestos en el A1. No hay que redimensionar. Los 1043 m/s que sobran vienen de lo siguiente (los 2 m/s que faltan son el error del balance y el redondeo):

| Origen | m/s |
|---|---|
| Pérdidas menores de lo supuesto | 414 |
| Rotación de la Tierra | 485 |
| Isp de la etapa 1 en vuelo: 309 s en vez de 300 s | 142 |

**Salto del pitch al pasar a la exo.** A los 187 s el empuje pasa de 9° a 3°, porque en la endo sigue la velocidad relativa y en la exo sigue $\hat p_v$. Se supone instantáneo, porque no modelamos la actitud. Hay que comentarlo en el informe.

**Efecto del límite de presión.** Con 10 s de subida y cambiando solo el kick:

| Kick | $q_{max}$ (kPa) | $t_{burn1}$ (s) | $t_{burn2}$ (s) | Sobra (kg) |
|---|---|---|---|---|
| 1.90° | 42.9 | 87.0 | 88.4 | 420 |
| 2.00° | 43.8 | 125.8 | 48.4 | 457 |
| 2.10° | 44.8 | 148.0 | 23.7 | 489 |
| 2.20° | 45.9 | 153.8 | 11.7 | 518 |
| 2.30° | 47.0 | 152.5 | 5.6 | 544 |
| 2.47° | 49.1 | 137.8 | 1.7 | 579 |

Con menos kick el cohete sube más vertical: llega antes al apogeo de 300 km y deja más velocidad horizontal para el segundo encendido. Los "five, six seconds" del profesor (`A1 24:17`) son una orientación, no un requisito. Con el límite elegido, $t_{burn2}$ es 1.7 s y tratarlo como instantáneo está justificado.

---

## 6. Cómo programamos

**Archivos en `LAB2/`.** Nombres de la pizarra:

| Archivo | Qué hace | Fuente del nombre |
|---|---|---|
| `main.m` | Programa principal, por secciones | Como en LAB1 |
| `endoDeriv.m` | Derivadas de la endo, según `phase` | `T6 s8b` |
| `endoEvent.m` | Para `ode45` al llegar a 86 km, o si el cohete cae al suelo | **[NUESTRO]** |
| `endoFlight.m` | Simula toda la endo para un tiempo de subida y un kick | **[NUESTRO]** |
| `exoFlightDeriv.m` | Derivadas de estado y co-estado | `A12 p4` |
| `exoObjFun.m` | Función objetivo de la exo | `objFun` en `A12 p2` |
| `exoConFun.m` | Restricciones `[c, ceq]` de la exo | `conFun` en `A12 p2–p3`, `A2 03:52` |
| `exoOptim.m` | Guess inicial y `fmincon` de la exo | **[NUESTRO]** |
| `circBurn.m` | $\Delta v$ y duración del segundo encendido | **[NUESTRO]** |
| `coastDeriv.m`, `coastEvent.m` | Coasting sin motor hasta el apoapsis | **[NUESTRO]** |
| `endoObjFun.m` | Función objetivo de la endo, con la penalización | **[NUESTRO]** |
| `KeplerianElementsFromPosVel.m` | De $r$, $v$ a $a$, $e$ | La pide en `A2 02:54–03:19`; el nombre es **[NUESTRO]** |
| `figures/` | Gráficas exportadas | Como en LAB1 |

**Reglas:**

- **Unidades SI** en todo el código (m, kg, s, rad), como en LAB1. El profesor pide coherencia (`A1 40:05`).
- **Estados en columna:** endo `[r; v; m]` (7). Exo `augState = [r; v; pr; pv]` (12), con la masa calculada como `m = m0 - mdot*t` (`A12 p4`).
- **Variables con sus nombres:** `phase`, `state0`, `initialGuess`, `Xlb`, `Xub`, `Xopt`, `propTime`, `augState`, `tExo`, `stateExo`, `initMassExo`, `mdot`, `rdot`, `vdot`, `prdot`, `pvdot`.
- **`global` solo para lo imprescindible**: `mu_earth`, `R_earth`, `omega_earth`, `Cd`, `S_ref`, y en la exo `state0`, `initMassExo` y el empuje, como propone (`A1 48:28`, `A2 20:36`). El resto se pasa como argumento.
- `phase` se pasa a `ode45` como último argumento, igual que en la pizarra (`T6 s8b`). Comprobado: funciona en tu R2025a.
- **Comentarios en inglés**, cortos, antes de cada sección: qué se hace y por qué.

---

## 7. Pasos

**Estado a 31 de diciembre: hechos los 14 pasos. Falta decidir la prueba de la SSO y escribir el informe.**

Cada paso: te explico qué vamos a hacer y con qué slide → lo programo → lo ejecutamos → lo confirmas → commit.

| Paso | Qué hacemos | Fuente | Cómo sabemos que está bien |
|---|---|---|---|
| **1. Datos** | `main.m` con constantes, masas del A1, motores y área | `R2 01:09–02:11` | T/W al despegue ≈ 1.47 |
| **2. Condiciones iniciales** | $\vec r_0$ en el lugar de lanzamiento, $\vec v_0=\vec\omega_E\times\vec r_0$, $m_0$ | `T6 s8b`, `T6 s9b` | $\vec v_r=0$ en la rampa |
| **3. `endoDeriv`** | Derivadas con drag y `phase` | `T5 s7`, `T6 s8b`, `s9b`, `s10` | Sin empuje ni drag, la energía se conserva |
| **4. Subida vertical** | `ode45` con `phase = 1` unos 10 s | `T6 s8` | Sube recto y la masa baja a $\dot m$ constante |
| **5. Kick y gravity turn** | Giro instantáneo y `ode45` con `phase = 2` hasta agotar la etapa 1 | `T6 s8b`, `R1 05:00–11:30` | $\gamma$ baja sola desde $90°-\chi$ |
| **6. Separación y final de la endo** | 5 s sin empuje y masa = etapa 2 + carga. Si aún no se ha llegado a 86 km, la etapa 2 sigue en `phase = 2` hasta llegar | `A12 p2`, `A1 07:39–12:08` | La masa pasa a 6 956 kg; la exo empieza a 86 km o más |
| **7. Ajuste de la endo** | Primero, prueba y error con el tiempo vertical y el kick (commit `6d8d2a7`, ya no está en `main.m`); después, `fminsearch` con el límite de $q$ | `A1 13:29`, `T6 s9b`, `T6 s11`; `fminsearch` es **[NUESTRO]** | Llega a 86 km; pico de $q$ y su instante frente a T0+60–80 s (`T6 s9`) |
| **8. `exoFlightDeriv`** | Estado y co-estado | `A12 p4`, `T6 s21–s22` | Comparar $\nabla\vec g$ con diferencias finitas |
| **9. `fmincon`** | `exoObjFun`, `exoConFun`, `KeplerianElementsFromPosVel` y guess inicial | `A12 p2–p3`, `T6 s23` | $r_a=r_{final}$; mismo resultado desde varios guess |
| **10. Repropagar** | `ode45` con `Xopt`, fuera de `fmincon` | `A2 09:03–14:29` | Coincide con lo que vio `exoConFun` |
| **11. Coasting y circularización** | Sin empuje hasta el apoapsis; salto de velocidad | `A2 14:33–16:40`, `A12 p3` | Órbita final circular de 300 km |
| **12. Masa** | ¿Queda propulsante? | `A12 p4`, `A2 22:09–22:42` | Propulsante restante > 0 |
| **13. Pérdidas y vuelta al A1** | Gravedad y drag frente a 1.8 km/s | `T1` p. 17–18, `T2 s32` | El balance de ΔV cuadra (error de 1 m/s) |
| **14. Resultados** | Tabla $t,r,v,m$ y gráficas de altura, velocidad, pitch y $q$ | `A12 p3`, `T6 s25–s26` | Forma parecida a las gráficas del microlanzador |

**Guess inicial del paso 9** (`A12 p2`, `A1 39:35–43:34`):

$$t_{burn}=200\text{ s}\qquad \vec p_{v0}=\vec v_r\qquad \vec p_{r0}=\frac{\hat p_v\times\vec\omega_{orbit}}{\lVert\hat p_v\times\vec\omega_{orbit}\rVert}\qquad \vec\omega_{orbit}=\frac{\vec r\times\vec v}{r^2}$$

Con la etapa 2 actual el propulsante dura 190 s, así que usamos el 90 % del tiempo de motor que queda. Lo permite: "you can tune it a little bit" (`A1 39:51`). Las variables van escaladas (`R1 01:45–01:58`).

**Final de la endo** (`A1 07:39–12:08`). Acaba a 86 km, dentro de los 80–100 km del profesor y donde termina `atmosisa`. Hay dos casos:

1. La etapa 1 llega a 86 km: se sigue quemando y se separa después ("whenever you have finished the atmospheric flight or after", `A1 10:01`).
2. Se agota antes: se separa, y la etapa 2 termina la endo.

La separación es igual en los dos: unos 5 s sin empuje, nunca menos de 3 s, y la masa se actualiza al final (`A1 09:10–10:46`, `11:59`).

**Para el informe:** lo normal es esperar antes y después de soltar la etapa 1. En el Electron (misión "Live And Let Fly", press kit de Rocket Lab) la separación es unos 3 s después del apagado, y la etapa 2 enciende unos 4 s más tarde. Nosotros lo simplificamos juntando toda la espera antes de soltarla, como dice el profesor. Comprobado: soltarla al principio de los 5 s cambia 0.2 kg.

---

## 8. Reparto hasta el 5 de enero

| Días | Pasos |
|---|---|
| 29 dic | 1 a 5 |
| 30 dic | 6 a 8 |
| 31 dic – 1 ene | 9 a 11 |
| 2 ene | 12 a 14 |
| 3 – 5 ene | Informe y margen |

---

## 9. Decisiones

| Tema | Estado |
|---|---|
| Versión del A1 | La entregada: Isp₂ = 344 s, GLOM = 46.9 t |
| Lanzamiento | Kourou |
| Commits | Rama `lab2`, un commit por paso, solo `LAB2/`; push cuando Javi lo diga |
| Inclinación | ≈ 5.3°, lanzando hacia el Este. La SSO (96.7°) queda como posible comparación al final: llega, pero con unos 290 kg menos de margen (prueba previa). **Pendiente: preguntar al terminar si se hace esta prueba** |
| Atmósfera | `atmosisa` hasta su límite (86 km reales), sin drag por encima |
| Final de la endo | 86 km |
| Empuje de la etapa 1 | Variable con la altura (sección 2.2). Opcional al final: comparar con empuje constante |
| Función objetivo | $t_{burn1}+t_{burn2}$, con circularización instantánea (sección 5) |
| J2 | No se incluye por ahora |
| Subida vertical y kick | Los busca `fminsearch`: 9.7 s y 2.31°, con $q_{max}\le$ 49.1 kPa (sección 5) |
| Restricción extra en `exoConFun` | **[NUESTRO]** Tras apagar el motor, el punto más bajo antes del apogeo no puede estar por debajo de 86 km |
| Otros límites de `T6 s10` | No se imponen: faltan datos. La cofia se comenta en el informe (1135 W/m², manual del Vega C) y su masa no se modela. La aceleración llega a 7.7 g al final de la etapa 1: hay que decirlo en el informe |
