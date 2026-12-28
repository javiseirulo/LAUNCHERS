# Assignment 1 y 2: entregas y guía completa de implementación (Assignment 2: trayectoria)

Fuentes, de más a menos fiable:
- `slides/Assignment 1 & 2/Assignment 1 & 2.pdf` (4 págs.): enunciados oficiales (pág. 1) + apuntes manuscritos y fotos de pizarra (págs. 2–4).
- Audio `slides/Assignment 1 & 2/Recordings/Recording 1 y 2` → `transcripts/Assignment_1_&_2__Recordings__Recording_{1,2}.m4a.txt` (clase de lab, explicación de la parte **exo**).
- `slides/06_Ascent trajectory design/` (PDF + Recording 1–3) → explicación de la parte **endo** y dudas de alumnos en español.
- `slides/Recording 4.m4a` → resumen en español entre alumnos de la parte endo + respuesta del profesor sobre bending.

Las transcripciones Whisper tienen ruido (p.ej. "nacelle/násle/nussel" = *nozzle*, "Ofman" = Hohmann, "ketelarian" = keplerianos, "missionization" = misionización). Aquí está todo ya interpretado.

---

## 1. Datos de entrega (oficiales, PDF pág. 1)

| | Assignment 1: Staging | Assignment 2: Trayectoria |
|---|---|---|
| Qué | GLOM mínimo de un cohete de 2 etapas a órbita circular LEO (Design Problem) | Optimizar la trayectoria **atmosférica y exo-atmosférica hasta la liberación del payload** del cohete del Assignment 1 |
| Extensión máx. | **10 páginas** | **20 páginas** |
| Código | MATLAB **entregado por separado** | MATLAB **por separado** |
| Fecha | **16 dic, 23:59 h** | **5 ene, 23:59 h** |
| Grupos | Parejas recomendadas (individual permitido). **Solo entrega una persona del grupo.** | Igual. Muy recomendado en pareja ("save time... and mine") |

Formato que sugiere el profesor (audio, ruidoso): un **PDF con el informe** + un **ZIP** con el código.

**Puntos del informe (A1):** intro al problema; razonamiento teórico (no todas las fórmulas, solo las importantes); explicar hipótesis y fuentes de datos; comentar resultados.
**Puntos del informe (A2):** lo mismo, más: *"Explain what are your design parameters for each of the flight phases. Try to relate your choices/implementation to the explanation of theoretical lessons."*

### Lo que dijo el profesor en tutoría sobre el A1 (06/Recording 2, en español)
- **No hace falta análisis de sensibilidad** (variar altura, payload, nº de etapas): *"solo esta primera parte para forzaros a estar un poco revisando la asignatura... debería ser bastante corto"*. Hacerlo no penaliza, pero no se pide.
- **ε (coef. estructural):** lo típico son **0.08–0.10**. El Falcon 9 (≈0.04/0.06) es excepcional porque usa **oxígeno subenfriado (más denso → cabe más propelente)**. Se puede justificar un ε más bajo con el **material** (p.ej. fibra de carbono frente a aleación de aluminio); basta con razonarlo.
- Se puede usar **Isp distinta por etapa** (nivel del mar para la 1ª, vacío para la 2ª), e incluso Isp variable con la altura en el A2.

### Conexión A1 ↔ A2 (muy importante)
En el A1 se supuso ΔV_tot = v_orbita + ΔV_pérdidas (1.5–2 km/s en LEO). En el A2 se comprueba si esas pérdidas bastaban:
- Hay que **vigilar la masa** durante la propagación. Si la masa de propelente se vuelve **negativa**, las pérdidas supuestas eran insuficientes.
- En ese caso: **volver al A1, subir ΔV_pérdidas, redimensionar y repetir el A2** (lazo iterativo staging ↔ trayectoria).

---

## 2. Planteamiento general del A2 (lo que pide explicar en el informe)

- El problema se **divide en 2 partes independientes: endo-atmosférica y exo-atmosférica.**
- Sistema de referencia: **siempre inercial (ECI)**. Justificar por qué se puede: cada fuerza tiene su propio sistema asociado, pero con las aproximaciones sobre el empuje (dirección impuesta, sin actitud) se trabaja directamente en el inercial y se va más rápido.
- Eje z del ECI = eje de rotación terrestre: **ω_E = [0, 0, 7.2921e-5] rad/s**.
- **Velocidad relativa** (la que se usa para drag y para la dirección de empuje): **v_rel = v_inercial − ω_E × r**.
- **Isp:** la misma del A1.
- **Gasto másico ṁ:** a partir del **empuje de un motor real de escala adecuada**, ṁ = T/(Isp·g0). *"No pongáis Raptors si vuestro lanzador es muy pequeño."* Se asume **empuje constante** (los lanzadores reales lo modulan, aquí no hace falta).
- Masas iniciales: las del A1 (M0, masas de propelente y estructura de cada etapa).
- **Prohibido hablar de "guidance" en el A2.** Esto es **optimización de trayectoria / misionización** (cálculo en tierra), no el algoritmo de a bordo. *"I don't want to see references to guidance."*
- Lo que el profesor propone (nombres de funciones, estructura) **es una propuesta, no obligatoria**. Lo que sí exige es implementar **las ecuaciones vistas en teoría** y no "un algoritmo de optimización que nadie sabe de dónde sale".
- **Resultados en el informe:** **tabla de r, v, m frente al tiempo** para endo y exo (p_r, p_v, p_m opcionales). Gráficas también, *"probably plots are good too"*.

---

## 3. Parte ENDO-atmosférica (simulación en bucle abierto, prueba y error)

### 3.1 Fases reales (slide 06-p.8/9) y simplificación del lab
Fases reales: (1) subida vertical (~10 s) → (2) pitch-over / kick (2–4 s) → (3) pitch constante (~5 s, hasta ~T0+15 s) → (4) gravity turn hasta la separación de la 1ª etapa (Vega-C ≈ T0+145 s, ≈80 km).

**Simplificación del lab:** las fases 2 y 3 se **juntan en un cambio instantáneo**: se pasa del final de la subida vertical directamente al inicio del gravity turn ("one millisecond afterwards", de pitch 90° a ~86.5°). Solo quedan:
- **Fase 1: subida vertical**, empuje en dirección **radial** û = r̂.
- **Fase 2: gravity turn**, empuje **alineado con la velocidad relativa** û = v̂_rel (α = 0).

El profesor reconoce que *"not so good of an assumption, but good for the assignment"* y que **aparece una discontinuidad en la serie temporal de la velocidad**. Hay que **justificar esta aproximación en el informe**.

### 3.2 Los 2 parámetros de diseño de la endo
1. **Tiempo de subida vertical** (o altura a la que empieza el pitch-over).
2. **Kick angle χ**: típicamente **< 2–3°**, pero se puede ajustar.

Se ajustan por **prueba y error** (bucle o a mano). Se puede usar un optimizador, pero no se exige: es bucle abierto. Las slides (p.11) citan como variables generales masa al despegue, azimut y kick angle + altura del pitch-over.

### 3.3 El kick instantáneo (pizarra, PDF A1&2 p.2 y 06-Rec1)
Al final de la subida vertical se rota la velocidad relativa un ángulo χ hacia el **Este**:

  **v_gt,0 = |v_rel,fin vertical| · ( sin χ · ê + cos χ · r̂ )**, con **ê = (ω_E × r) / ‖ω_E × r‖**

ê es perpendicular al eje de rotación y al radio. La posición no cambia; esa velocidad es la condición inicial del gravity turn.

### 3.4 Ecuaciones (ECI) y estructura propuesta
Estado: [r, v, m]. Llamada: `[t, X] = ode45(@endoDeriv, [0 t_final], X0, options, phase)`.
- ṙ = v
- **v̇ = −μ/r³ · r + (T/m) · û − (D/m) · v̂_rel**, con T = ṁ·Isp·g0
- ṁ = −T/(Isp·g0)
- û = r̂ si phase = 1; û = v̂_rel si phase = 2.
- **Drag obligatorio** (nota manuscrita: *"Para el lab, en la endo falta el drag, hay que ponerlo"*). Va en dirección **−v_rel**: D = ½ ρ(h) v_rel² C_D S. Modelo de atmósfera: el de las slides, **ρ(h) = ρ0 e^(−h/H)**. Por encima de ~80 km se puede quitar el drag.
- g(r) = −μ/r² r̂ (gravedad que depende de la posición).
- Normalizar variables *"no hace falta en la endo; en la exo sí ayuda a converger"*.

### 3.5 Restricciones a vigilar (slide 06-p.9/10)
- **q = ½ρV_r² < q_max** (pico típico en T0+60–80 s).
- Max **Q·α** (con α = 0 en el gravity turn esto se cumple sola).
- Flujo de calor ½ρV_r³ (aplica tras eyectar la cofia, *"aquí no es problema, todavía hay cofia"*).
- Corredor H-V, visibilidad desde estaciones de tierra, azimut.
- Fórmula de altura del q_max: **h = H ln(ρ0 V_r² / (2 q_max))**.

### 3.6 ¿Cuándo termina la endo? Transición a exo (A1&2 Rec1 + nota p.2)
Dos casos según el propelente de la 1ª etapa:
1. **Se llega a 80–100 km con la 1ª etapa** encendida.
2. **La 1ª etapa se agota antes** de los 80–100 km.

En ambos casos la separación se modela igual: un **intervalo Δt ≈ 5 s sin empuje** (vuelo balístico; la dirección de la velocidad no se fuerza) y luego **m_total = m de la 2ª etapa + payload** (se suelta toda la 1ª etapa). Después se sigue en endo (caso 2) o se pasa a exo.
- **No poner Δt < 3 s** (hay que asegurar una separación limpia).
- Cuidado: si hay poca velocidad y el Δt es largo, **la trayectoria cae**.
- Un alumno propuso usar como frontera la altura máxima real de la 1ª etapa (~86 km). El profesor le dijo que vale: *"a partir de 80 o de cuando quieras te quitas el drag"*.

---

## 4. Parte EXO-atmosférica (problema de control óptimo, método indirecto)

### 4.1 Teoría (slides 06 p.16–23 + audio)
- Objetivo: **minimizar el propelente** (equivale a maximizar m_f). Funcional J = m(t_f).
- Dinámica: ṙ = v; v̇ = g(r) + (T/m)û; ṁ = −T/(g0 Isp). **Sin drag.**
- **Hamiltoniano** (así lo construye el profesor en la pizarra: pᵀ·f, con signo − en el término de masa porque ṁ < 0):
  **H = p_r·v + p_v·(g(r) + (T/m)û) − p_m·T/(g0 Isp)**
  ⚠ La slide 21 (pág. PDF 23) lo escribe con **+p_m**: es una errata. La slide 18 y el audio dicen **−**.
- Condiciones de Pontryagin (14 componentes de estado aumentado [r, v, m, p_r, p_v, p_m]):
  - ẋ = ∂H/∂p (dinámica, se cumple por construcción)
  - **ṗ = −∂H/∂x → ṗ_r = −∇g·p_v ; ṗ_v = −p_r ; ṗ_m = (T/m²) p_v·û**
  - ∂H/∂u = 0 → **û = p̂_v** (**vector primer de Lawden**: el empuje óptimo va en la dirección del co-estado de la velocidad).
  - Además, condición de transversalidad final p(t_f) = ∂φ/∂x (slide 38: *"H, co-state dynamics and transversality are not independent"*).
- **Gradiente de gravedad:** ∇g = ∂g/∂r = −μ [ I/r³ − 3 r rᵀ/r⁵ ].
- El co-estado no tiene significado físico. Es un multiplicador de Lagrange que impone la dinámica.
- **Directos vs indirectos** (slide 15): los directos discretizan (más robustos ante el guess, más caros); los indirectos (Hamiltoniano) son **muy precisos pero muy sensibles al initial guess**. El lab usa uno **híbrido**: indirecto (Pontryagin) dentro de un NLP (`fmincon`, SQP).
- Fases exo (slide 13): **1er arco propulsado** → **arco balístico (coasting)** → **2º arco propulsado (circularización)**.
- El profesor marcó en la slide 21 **"Know how to get the Hamiltonian in exam"** y **"Know ∂? Listen what he says for exam"**.

### 4.2 Hipótesis del lab
- El 2º arco (circularización) dura ~5–6 s → se modela como **impulsivo**. Entonces t_burn,tot ≈ t_burn1 y **minimizar el propelente equivale a minimizar t_burn1**. Alternativas válidas: min(1/m_f) o min(−m_f), pero cambian las variables de decisión.
- **Orientación del vehículo = dirección del empuje** (la dinámica de giro de la tobera es mucho más rápida, eso se ve en control).

### 4.3 fmincon: la línea central
```matlab
Xopt = fmincon(@objFun, initialGuess, [], [], [], [], Xlb, Xub, @conFun, options);
```
- Los 4 `[]` son las restricciones **lineales** (A, b, Aeq, beq): no se usan porque las restricciones son no lineales.
- `Xlb`, `Xub`: cotas inferiores y superiores de las variables de decisión (opcionales, para acotar la búsqueda).
- `@conFun`: función de restricciones **no lineales**, `[c, ceq]`.

**Variables de decisión** (¡no son el vector de estado!):
  **X_dv = [ t_burn1 ; p_r0 (3) ; p_v0 (3) ]** → X(1) = t_burn, X(2:4) = p_r0, X(5:7) = p_v0.
p_r se incluye porque está **acoplado** con p_v (ṗ_v = −p_r).

**Función objetivo:**
```matlab
function F = objFun(x)
    F = x(1);          % minimizar t_burn1
end
```

**Initial guess sugerido** (pizarra, PDF p.2):
- t_burn,guess = **200 s** (normalmente es del orden de 100 s; depende del lanzador).
- **p_v0,guess = v_rel** al inicio de la exo (empujar alineado con la velocidad relativa, α = 0, sin maniobra brusca).
- **p_r0,guess = (p̂_v × ω_orbit) / ‖p̂_v × ω_orbit‖** (perpendicular a p_v y en el plano de la órbita).
- **ω_orbit = h / r² = (r × v) / r²**.
- **Coherencia de unidades** (g, μ, km frente a m). Normalizar ayuda a la convergencia de la exo.

**Función de restricciones** (PDF p.3):
```matlab
function [c, ceq] = conFun(x)
    global state0              % [r0, v0] = final de la endo (puede ser global)
    propTime = x(1);
    pr = x(2:4); pv = x(5:7);
    augState = [state0, pr, pv];
    [tExo, stateExo] = ode45(@exoFlightDeriv, [0 propTime], augState);
    rf = stateExo(end, 1:3); vf = stateExo(end, 4:6);   % índices según tu vector
    % r, v → elementos keplerianos (a, e) → r_a = a(1+e)
    c   = [];
    ceq = (r_a - r_target) * 1e-6;  % p.ej. r_target = R_E + 500 km
end
```
- La comprobación es: **al final del 1er arco ya estás en una elipse cuyo APOAPSIS = radio de la órbita final**. Luego coasting hasta el apoapsis y circularización impulsiva (como un Hohmann).
- **Aviso de la pizarra:** las columnas de `stateExo` dependen de cómo montes el vector de estado aumentado. En la pizarra hay índices "2:4 / 5:7" que vienen de contar t como columna 1. Hay que usar los índices reales de tu vector.
- `c` (desigualdades ≤ 0) no se usa. `ceq` = 0 cuando se cumple. Si no se cumple, fmincon cambia el guess y vuelve a intentar.

**Derivadas exo** (PDF p.4):
```matlab
function deriv = exoFlightDeriv(t, state)
    global m0Exo T Isp g0 mu
    mdot = T/(Isp*g0);
    m = m0Exo - mdot*t;          % vigilar: si m < m_estructura → faltó ΔV en el A1
    r = state(1:3); v = state(4:6); pr = state(7:9); pv = state(10:12);
    rdot  = v;
    vdot  = T/m * pv/norm(pv) - mu/norm(r)^3 * r;   % sin drag
    prdot = -gradG(r) * pv;      % ∇g·p_v
    pvdot = -pr;
    deriv = [rdot; vdot; prdot; pvdot];
end
```
- m0Exo = masa al final de la endo (tras soltar la 1ª etapa). Se puede pasar como global.
- La masa se calcula analíticamente (m0 − ṁt) en lugar de integrarse; vale porque el empuje es constante.
- ⚠ Detalle a revisar en tu código: la pizarra mezcla `deriv=[rdot, Vdot, ...]` (fila) con vectores columna. ode45 necesita una **columna**.

### 4.4 Después de fmincon (PDF p.3–4, foto de pizarra)
1. t_burn = Xopt(1); p_r0 = Xopt(2:4); p_v0 = Xopt(5:7).
2. **Volver a propagar** con los valores óptimos: `ode45(@exoFlightDeriv, [0 t_burn], [r0 v0 (m) p_r0 p_v0])`. Antes de este paso solo se había propagado dentro de `conFun`.
3. **Coasting** (sin empuje, T = 0 o un flag thrust on/off) hasta llegar al **apoapsis**.
4. **Circularización impulsiva**: la posición no cambia y la velocidad da un salto ΔV_circ = v_circ(r_a) − v_apo, como en un Hohmann. Aparece una discontinuidad en v.
5. Tablas y gráficas de r, v, m(t) de endo + exo, y comprobar m > 0.

### 4.5 Ejemplo de perfil (slides 06 p.11, 13, 25, 26: microlanzador)
- Endo ~140 s, hasta ~60 km y ~2700 m/s.
- 1er arco exo hasta ~260 s; coasting ~250–470 s (la velocidad baja durante el balístico, *"in ballistic arc you decrease velocity"*); re-encendido (*"very difficult, lots of failures here"*); circularización a ~400 km y ~7600 m/s.
- Pitch: 90° → kick ~87° → gravity turn hasta ~22° a 130 s. Heading ~216°.

---

## 5. Dudas de alumnos ya resueltas por el profesor
- **¿Modelar el empuje fuera del eje del Falcon 9 antes de separar?** Se podría con la ecuación de γ (ángulo de trayectoria) o sumando un ángulo a û. û es la dirección del empuje en traslación, no el eje del cuerpo. Es opcional; no es obligatorio.
- **¿Isp variable con la altura?** Sí se puede (g0 no cambia).
- **¿Drag?** Sí, en la endo, en dirección −v_rel. A partir de ~80 km se puede quitar.
- **Sesión del 16 dic:** el profesor dejará tiempo para dudas de implementación. Recomienda llegar con código ya hecho.

---

## 6. Checklist de implementación A2
- [ ] Constantes: μ, R_E, ω_E = [0 0 7.2921e-5], g0, modelo ρ(h).
- [ ] Datos del A1: M0, M_p1, M_s1, M_p2, M_s2, m_pl, Isp1, Isp2.
- [ ] Motor real de escala adecuada → T1, T2 → ṁ1, ṁ2. Fijar C_D y área S.
- [ ] Condición inicial: r0 en el sitio de lanzamiento (latitud y longitud en ECI), v0 = ω_E × r0 (la Tierra rota), m0 = M0.
- [ ] Fase 1 (vertical, û = r̂) hasta t_v. Kick instantáneo (χ, ê). Fase 2 (gravity turn, û = v̂_rel) con drag.
- [ ] Separación: Δt ≥ 3–5 s sin empuje → soltar la 1ª etapa.
- [ ] Exo: initial guess → fmincon → repropagar → coasting → ΔV_circ.
- [ ] Comprobar que m > m_estructura y q_max; si falta propelente, volver al A1 y subir ΔV_pérdidas.
- [ ] Informe: tablas y gráficas de r, v, m(t); parámetros de diseño por fase; relacionar con la teoría; sin hablar de "guidance".
