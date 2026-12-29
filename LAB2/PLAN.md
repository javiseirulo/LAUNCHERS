# Plan del Assignment 2: trayectoria de ascenso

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
| Qué es | Simulación en bucle abierto, prueba y error (`A1 13:29`) | Problema de optimización (`A1 13:44`) |
| Qué ajustamos | Tiempo de subida vertical y kick angle (`A12 p2`, `A1 13:20`) | $t_{burn1}$, $\vec p_{r0}$, $\vec p_{v0}$ (`A12 p2`, `A1 33:32`) |
| Herramienta | `ode45` (`T6 s8b`) | `fmincon` + `ode45` (`A12 p2`) |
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

Carga útil 1000 kg, órbita circular de 300 km, ΔV total 9526 m/s. La Isp se mantiene igual que en el A1 (`R2 01:09`).

Coincide con el informe entregado (`LAB1/deliverable`, Tablas 2 y 4).

### 2.2 Motor

El empuje debe salir de un motor real de tamaño parecido y se toma constante (`R2 01:28–02:11`). En el A1 elegimos el Aquila (`LAB1/decisiones_diseno.md`, sección 4):

| | Motores | Empuje | $\dot m=T/(I_{sp}g_0)$ | Tiempo hasta agotar |
|---|---|---|---|---|
| Etapa 1 | 9 | 675 kN (nivel del mar) | 229 kg/s | 161 s |
| Etapa 2 | 1 | 95 kN (vacío) | 28.2 kg/s | 190 s |

**[NUESTRO]** Usar el empuje a nivel del mar en toda la etapa 1. Es conservador, porque en altura daría hasta 855 kN.

### 2.3 Lo que las slides no dan

| Dato | Propuesta | Estado |
|---|---|---|
| Diámetro → área $S$ | 2.2 m → 3.80 m² | Del A1 |
| $C_D$ | 0.3 constante | Fuente: C. Ballard, *Conceptual Lay-out of a Small Launcher*, tesis de máster, 2012, ec. 3.8. La tesis comprobó que subirlo a 0.5 cerca de Mach 1 apenas cambia la trayectoria |
| Densidad $\rho(h)$ | `atmosisa` hasta 80 km; por encima, sin drag | Atmósfera estándar de MATLAB. Quitar el drag desde 80 km: `R3 05:08`. La exponencial de `T6 s10` queda como comprobación |
| $q_{max}$ admisible | Comparar con un lanzador real | **[NUESTRO]** falta fuente |
| Lugar de lanzamiento | Kourou, 5.2° N | **[NUESTRO]** decidido; falta citar la latitud |
| Órbita final | Circular, 300 km (del A1), inclinación ≈ 5.2° (propuesta) | La inclinación sale de lanzar hacia el Este, como en `T6 s8b` |

---

## 3. Hipótesis

| Hipótesis | Fuente |
|---|---|
| Sistema inercial (ECI), con $z$ en el eje de rotación de la Tierra: $\vec\omega_E=[0,0,7.2921\cdot10^{-5}]$ rad/s | `T6 s9b`, `T5 s7`, `R2 00:22` |
| Velocidad relativa $\vec v_r=\vec v-\vec\omega_E\times\vec r$ para el drag y para dirigir el empuje | `T5 s7` (tu nota), `R2 00:00–00:13` |
| Kick y pitch constante instantáneos: de pitch 90° se pasa directamente al gravity turn | `T6 s9`, `R1 03:09–04:54` |
| Empuje constante | `R2 02:04–02:11` |
| Sin actitud: solo importa la dirección del empuje | `R1 12:19–13:29` |
| Sin lift | `T5 s5` ("generally neglected") |
| Tobera adaptada, sin término de presión | `T5 s5` |
| Gravedad central, sin J2. La slide dice que J2 "appears adequate", pero la pizarra usa $-\mu/r^2$ | `T6 s8b`, `A12 p4` |
| Sin drag en la exo | `A2 23:37`, `T6 s12` |
| Circularización instantánea | `A1 24:04`, `A2 15:17` |

---

## 4. Ecuaciones

**Endo** (`T5 s7`, `T6 s8b`, `T6 s9b`)

$$\dot{\vec r}=\vec v\qquad \dot{\vec v}=-\frac{\mu}{r^3}\vec r+\frac{\dot m I_{sp}g_0}{m}\hat u-\frac{\rho S C_D v_r}{2m}\vec v_r\qquad \dot m=-\frac{T}{I_{sp}g_0}$$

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

Prueba previa en MATLAB, fuera del repo (vertical 10 s, `atmosisa`, empuje constante). Números preliminares:

| Kick | Altura al acabar la endo | $t_{burn1}$ | $t_{burn2}$ | Propulsante que sobra |
|---|---|---|---|---|
| 1.5° | 94 km | 141.3 s | 37.7 s | 319 kg |
| 1.6° | 88 km | 164.1 s | 13.4 s | 362 kg |
| **1.7°** | **81 km** | **171.7 s** | **4.5 s** | **399 kg** |
| 1.8° | 75 km | 173.4 s | 1.5 s | 433 kg |
| 2.0° | 63 km | 170.8 s | 2.3 s | 485 kg |

Que $t_{burn2}$ salga pequeño depende del kick. Con 1.7° se cumplen a la vez los 80 km de la endo y los "five, six seconds" del profesor. Al final siempre se comprueba $t_{burn2}$.

---

## 6. Cómo programamos

**Archivos en `LAB2/`.** Nombres de la pizarra:

| Archivo | Qué hace | Fuente del nombre |
|---|---|---|
| `main.m` | Programa principal, por secciones | Como en LAB1 |
| `endoDeriv.m` | Derivadas de la endo, según `phase` | `T6 s8b` |
| `exoFlightDeriv.m` | Derivadas de estado y co-estado | `A12 p4` |
| `objFun.m` | Función objetivo | `A12 p2` |
| `conFun.m` | Restricciones `[c, ceq]` | `A12 p2–p3`, `A2 03:52` |
| `rv2ae.m` | De $r$, $v$ a $a$, $e$ | La pide en `A2 02:54–03:19`; el nombre es **[NUESTRO]** |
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

Cada paso: te explico qué vamos a hacer y con qué slide → lo programo → lo ejecutamos → lo confirmas → commit.

| Paso | Qué hacemos | Fuente | Cómo sabemos que está bien |
|---|---|---|---|
| **1. Datos** | `main.m` con constantes, masas del A1, motores y área | `R2 01:09–02:11` | T/W al despegue ≈ 1.47 |
| **2. Condiciones iniciales** | $\vec r_0$ en el lugar de lanzamiento, $\vec v_0=\vec\omega_E\times\vec r_0$, $m_0$ | `T6 s8b`, `T6 s9b` | $\vec v_r=0$ en la rampa |
| **3. `endoDeriv`** | Derivadas con drag y `phase` | `T5 s7`, `T6 s8b`, `s9b`, `s10` | Sin empuje ni drag, la energía se conserva |
| **4. Subida vertical** | `ode45` con `phase = 1` unos 10 s | `T6 s8` | Sube recto y la masa baja a $\dot m$ constante |
| **5. Kick y gravity turn** | Giro instantáneo y `ode45` con `phase = 2` hasta agotar la etapa 1 | `T6 s8b`, `R1 05:00–11:30` | $\gamma$ baja sola desde $90°-\chi$ |
| **6. Separación** | 5 s sin empuje y masa = etapa 2 + carga | `A12 p2`, `A1 09:01–11:59` | La masa pasa a 6 956 kg |
| **7. Ajuste de la endo** | Bucle sobre tiempo vertical y kick | `A1 13:29`, `T6 s9b`, `T6 s11` | Llega a 80 km o más; pico de $q$ y su instante frente a T0+60–80 s (`T6 s9`) |
| **8. `exoFlightDeriv`** | Estado y co-estado | `A12 p4`, `T6 s21–s22` | Comparar $\nabla\vec g$ con diferencias finitas |
| **9. `fmincon`** | `objFun`, `conFun`, `rv2ae` y guess inicial | `A12 p2–p3`, `T6 s23` | $r_a=r_{final}$; mismo resultado desde varios guess |
| **10. Repropagar** | `ode45` con `Xopt`, fuera de `fmincon` | `A2 09:03–14:29` | Coincide con lo que vio `conFun` |
| **11. Coasting y circularización** | Sin empuje hasta el apoapsis; salto de velocidad | `A2 14:33–16:40`, `A12 p3` | Órbita final circular de 300 km |
| **12. Masa** | ¿Queda propulsante? | `A12 p4`, `A2 22:09–22:42` | Propulsante restante > 0 |
| **13. Pérdidas y vuelta al A1** | Gravedad y drag frente a 1.8 km/s | `T1` p. 17–18, `T2 s32` | El balance de ΔV cuadra |
| **14. Resultados** | Tabla $t,r,v,m$ y gráficas de altura, velocidad, pitch y $q$ | `A12 p3`, `T6 s25–s26` | Forma parecida a las gráficas del microlanzador |

**Guess inicial del paso 9** (`A12 p2`, `A1 39:35–43:34`):

$$t_{burn}=200\text{ s}\qquad \vec p_{v0}=\vec v_r\qquad \vec p_{r0}=\frac{\hat p_v\times\vec\omega_{orbit}}{\lVert\hat p_v\times\vec\omega_{orbit}\rVert}\qquad \vec\omega_{orbit}=\frac{\vec r\times\vec v}{r^2}$$

Con la etapa 2 actual el propulsante dura 190 s, así que el guess tiene que ser algo menor de 200 s. Lo permite: "you can tune it a little bit" (`A1 39:51`). En la exo conviene normalizar variables (`R1 01:45–01:58`).

**Un detalle del paso 5.** En la prueba, muchas combinaciones pasan de 80 km antes de agotar la etapa 1. Seguiríamos quemándola y separaríamos después, que el profesor permite: "whenever you have finished the atmospheric flight or after" (`A1 10:01`).

### Lo que ya se ve en la prueba

- Con 10 s de vertical, el kick útil está en torno a **1.5°–1.7°** si queremos acabar la endo por encima de 80 km, dentro del "<2–3°" de `T6 s8`. Por debajo sube demasiado; por encima se queda bajo o cae.
- La etapa 1 acaba a unos 81–94 km y 3.8 km/s inerciales.
- Con esos kicks sobran unos **300–400 kg** de propulsante. Las pérdidas supuestas bastarían, y no haría falta redimensionar. En parte es por la rotación de la Tierra, que en el A1 no contamos.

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
| Inclinación | ≈ 5.2°, lanzando hacia el Este. **Propuesta en uso; Javi puede cambiarla** |
| Atmósfera | `atmosisa` hasta 80 km, sin drag por encima |
| Empuje de la etapa 1 | Constante (tobera adaptada, `T5 s5`). Opcional al final: comparar con $T=T_{vac}-p_aA_e$ (`T5 s6`) |
| Función objetivo | $t_{burn1}+t_{burn2}$, con circularización instantánea (sección 5) |
