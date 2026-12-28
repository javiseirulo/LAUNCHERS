# Teoría U6 (Ascent Trajectory Design) y U7 (Navigation Sensors): resumen para examen

Fuentes: `slides/06_.../06_-_Ascent trajectory design and Optimum Trajectory Design.pdf` (38 slides, anotadas a mano), `slides/07_.../07_-_Navigation Sensors Modelling and Algorithms.pdf` (26 slides, anotadas) y transcripciones `07_..._Recording_1` (clase de navegación, ~1 h), `06_..._Recording_1-3`, `Recording_4`. Las grabaciones 07/Rec2 (2 palabras) y 07/Rec3 (inicio de una duda) no tienen contenido útil.

**Marcado "examen" en apuntes o slides:** ⭐

---

## U6: Ascent Trajectory Design and Optimum Trajectory Design

Referencias que cita: libro *Optimal Control with Aerospace Applications*; paper **Di Sotto, "Ascent Trajectory Optimisation for Hybrid Propulsion Micro Launcher"** (útil para microlanzadores).

1. **Significado físico:** maximizar el payload en órbita cumpliendo la dinámica (o, de forma equivalente, minimizar el propelente).
2. **Vega-C como ejemplo (slide 7):** la endo dura ~2 min y la exo ~1 h; la cofia se separa hacia T0+270 s. Tiempos típicos hasta la separación del primer satélite: Falcon 9 LEO directa 12–15 min; Falcon 9 rideshare 50–65 min; Vega-C SSO ~60 min; Vega-C rideshare extendido hasta 3.5 h. Notas: pitch de 90° a 10–20° (casi 0) en la endo; *"density is so low that we neglect drag"* en la exo.
3. **Fases endo (slide 8):** vertical rising (~10 s), pitch over (2–4 s, kick < 2–3°; v gira más despacio que el eje del lanzador), constant pitch (~5 s, hasta T0+15 s; α ≈ 0; torque total 0), gravity turn (T0+15 → separación de la 1ª etapa T0+145 s, ~80 km; empuje alineado con v para minimizar α).
   ⭐ Pregunta de la slide: *"Draw the γ and θ evolution and describe how the TVC is oriented"* (θ pitch, γ ángulo de trayectoria, α ángulo de ataque, δ deflexión).
4. **Restricciones atmosféricas (slide 9–10):** q = ½ρV_r² < q_max (pico en T0+60–80 s); Q·α; flujo de calor ½ρV_r³; visibilidad; corredor de azimut (zonas despobladas, geopolítica) → diagrama H-V. Con ρ = ρ0 e^(−h/H): **h(q_max) = H ln(ρ0V_r²/(2q_max))**.
5. **Optimización endo:** variables masa al despegue, azimut y kick angle + altura del pitch-over. El resto del tiempo el empuje solo minimiza α.
6. **Exo (slide 12–13):** por encima de ~80 km (frontera aproximada) la atmósfera es despreciable. Se controlan pitch y yaw para maximizar el rendimiento. Tres subfases: 1er arco propulsado (órbita intermedia, normalmente suborbital, con la dirección óptima del empuje), arco balístico (su duración es otra variable de optimización) y 2º arco propulsado (circulariza).
7. **Optimized flight (slide 14):** índice = masa inyectada en la órbita objetivo. Variables: masa al despegue, azimut, kick, dirección óptima en la exo, duración de los arcos propulsados y balísticos. Restricciones: alcanzar la órbita final, flujo aerotérmico máximo tras la cofia, zonas de caída de etapas, azimut, cobertura de estaciones de tierra. *"Depends on what to optimize."*
8. **Métodos directos vs indirectos (slide 15 + Anexo A):**
   - Directos: discretizan estado y control → NLP. Robustos ante el guess, más coste, dependen del nº de intervalos, más fáciles en problemas complejos.
   - Indirectos: funcional aumentado con co-estados. Mucha precisión, sensibles al guess, buenos para entender el problema.
   - Ejemplo del doble integrador (ẍ = u, min ∫u²):
     - Indirecto: H = u² + λ1ẋ + λ2u → λ1 = a, λ2 = −at + b → u = (at − b)/2 (control lineal en t).
     - Directo con N = 4 nodos: v = B_v u Δt, x = B_x u Δt² (matrices triangulares) → min‖u‖² s.a. Au = b → **u = Aᵀ(AAᵀ)⁻¹b**.
9. **Formulación del control óptimo (slide 17):** ẋ = f(x,u,t), x(t0) dado. J = φ(x(t_f), t_f) + ∫L dt (término de Mayer + término de Lagrange). Funcional aumentado J̄ = φ + ∫[L + pᵀ(f − ẋ)]dt. **H = L + pᵀf**.
10. ⭐ **Pontryagin (slides 19–22):** estado aumentado X = [r, v, m, p_r, p_v, p_m] (14 componentes). ẋ = ∂H/∂p; ṗ = −∂H/∂x; ∂H/∂u = 0.
    - H = p_r·v + p_v·(g + (‖T‖/m)·u/‖u‖) − p_m·T/(g0Isp) (la slide 21 pone "+p_m" por errata).
    - ∂H/∂r = ∇g·p_v; ∂H/∂v = p_r; ∂H/∂m = −(T/m²) p_v·û.
    - **Co-estado:** ṗ_r = −∇g·p_v; ṗ_v = −p_r; ṗ_m = (T/m²) p_v·û.
    - ∇g = −μ[I/r³ − 3rrᵀ/r⁵] (Anexo B: derivada de un producto + regla de la cadena).
    - Anexo C: ∂(u/‖u‖)/∂u = I/u − uuᵀ/u³ (hace falta para ∂H/∂u).
    - **Vector primer de Lawden:** la dirección óptima del empuje coincide con la del co-estado de la velocidad, **û = p̂_v**.
    - ⭐ Anotaciones del profesor: *"Know how to get the Hamiltonian in exam"*, *"Know δ? Listen what he says for exam"*.
11. **Anexo D (conclusión):** el Hamiltoniano siempre va junto con la **dinámica del co-estado** (ṗ = −∂H/∂x) y la **condición de transversalidad final** (p(t_f) = ∂φ/∂x). No son independientes.
12. **Método híbrido (slide 23):** valores iniciales de los parámetros de optimización + guess de actitud inicial → propagar estado y co-estado hasta el final → comprobar restricciones → calcular derivadas parciales → el NLP (SQP) ajusta. Es lo que se hace en el A2 con fmincon.

---

## U7: Navigation Sensors, Modelling and Algorithms

### GNC (slides 3–5)
- **Navegación:** "¿dónde estoy?" (posición, velocidad, actitud estimadas, con error).
- **Guiado:** "¿cuál es el nuevo rumbo?" Calcula la trayectoria deseada hasta el final (se actualiza por las perturbaciones), aunque al control solo le da la orden siguiente.
- **Control:** cómo mover la tobera (ángulo de deflexión TVC) para cumplir la orden.
- Analogía del barco: navegante con sextante, carta náutica, timón.
- Lazo externo (traslación, guiado, ~1–2 Hz) y lazo interno (actitud, control, ~25 Hz). La señal de control es el error = referencia (guiado) − medida (navegación). Sufijos: S = sensed, A = actual, R = reference.
- **Misionización / gain tuning:** en tierra se reproduce la trayectoria en MATLAB y se ajustan las ganancias del controlador. Después se compara con datos de vuelo. Los controladores adaptativos ajustan las ganancias en vuelo y son más robustos.
- ⭐ **Frecuencias típicas:** dinámica del lanzador 2–3 Hz; control ≈ 25 Hz; TVC ≈ 15 Hz; guiado ≈ 1 Hz; navegación pos/vel ≈ guiado ≈ 1 Hz; navegación de actitud ≈ control ≈ 25 Hz; IMU ≈ 200 Hz (datos brutos, no hace falta tanta frecuencia).
  - **f_control ≫ f_guiado:** para que la orden se pueda ejecutar antes de que llegue otra; si no, "el controlador se vuelve loco".
  - **f_TVC < f_control:** el control da órdenes en pasos pequeños (escalera), no un escalón entero δ_TOT, para reducir el error del actuador.
  - La actitud cambia ~20× más rápido que la posición, así que necesita sensores ~20× más rápidos.

### IMU / AHRS / INS (slides 6–8)
- IMU (unidad de medida inercial) = giróscopos + acelerómetros. AHRS = sistema de referencia de actitud y rumbo. **INS = IMU + procesado**: da r, v y q en ECI. Va en la bahía de aviónica, bajo la cofia.
- **Giróscopos:** miden ω del cuerpo respecto al inercial (no miden la actitud directamente). La actitud se obtiene propagando el cuaternión: **q̇ = ½ q ⊗ ω**, q_k = q_{k−1} ⊗ Δq. Hace falta conocer la actitud inicial.
- **Acelerómetros:** miden la aceleración **no gravitacional en ejes cuerpo** (a_NG,B). Se rota a ECI con R_B→I (del cuaternión), se suma g(r̂) del **modelo de gravedad a bordo** (usa la posición estimada, no la real) y se integra dos veces → v, r.
- ⭐ **Posición, velocidad y actitud están ACOPLADAS** en la dinámica y en los algoritmos: un error de actitud (giróscopo) se convierte en error de posición y velocidad.
- **Propagación de errores:** el lazo del modelo de gravedad realimenta el error y lo integra; si se deja solo, el error crece sin parar. Se corrige con un **filtro de Kalman + GNSS**.

### Tecnologías (slides 9–14)
- **Strapdown** (la más usada hoy): mide en ejes cuerpo, hardware sencillo, procesado digital más pesado.
- **Gimbal:** plataforma estabilizada con anillos (cardán) que mantiene fijo el "stable element". Mecánica muy compleja, solución directa.
- ⭐ **Principio del acelerómetro:** masa de prueba + muelle (k) + amortiguador (c). Ley de Newton sobre la masa: m·a_mass = −F_spring − mg, con a_mass = a_b + ẍ. En lazo cerrado ẍ = 0 → **a_medida = F_spring/m = a_b − g ≡ a_NG**. Mide la *fuerza específica diferencial* entre la base y la masa.
- ⭐⭐ **Preguntas de examen** (anotadas "important questions for the exam"), lectura del canal vertical:
  - **En la rampa:** +9.81 m/s² **hacia arriba**. No es la gravedad (que sería −9.81): es la **fuerza normal** N = mg.
  - **En caída libre:** **0** (sin drag; con drag, el drag).
  - **Acelerando a 3g respecto al inercial:** a_medida = a_b − g. Con la convención de la slide ("3g" referido al inercial) la anotación del profesor dice **3g**; si la aceleración inercial es 3g hacia arriba, el sensor lee 3g − (−g) = **4g**. Hay que leer el enunciado con cuidado: la pizarra pone "3g", y el profesor explicó que *"no restamos la gravedad porque el acelerómetro no la siente"* (y que se resta el drag si existe). Si sale en el examen, justificar con a_meas = a_b − g e indicar el criterio.
- **Acelerómetros:** péndulo (lazo de control que mantiene la masa en 0); vibrante (cuarzo resonante, sin lazo, muy estable y preciso, **el que se usa en lanzadores**); MEMS (piezoeléctricos, baratos y pequeños pero poco precisos: móviles y automoción, todavía no lanzadores).
- **Giróscopos:** RLG (anillo láser con gas, dos haces en sentidos opuestos, la interferencia da ω; muy preciso y caro; **Ariane 5, Vega, IXV**); FOG (fibra óptica, mucho ancho de banda, más barato, sensible al entorno; satélites, todavía no lanzadores); HRG (resonador hemisférico, más barato, sensible al entorno); MEMS.
- Evolución AHRS strapdown: QUASAR 3000 (caro, deriva del bias 0.03°/h) frente a Mongoose 9DoF (barato, 10°/h).

### Errores (slides 15–17)
- **Deterministas:** bias, factor de escala, no linealidad, asimetría del factor de escala, zona muerta (rozamiento estático o *lock-in* del RLG), cuantización.
- **Aleatorios:** modelo ω_medida = ω_real + bias + deriva del bias + ruido.
  - **Bias:** constante (°/s).
  - **Deriva del bias (bias drift):** crece **linealmente** con t (°/h); al integrarse crece rápido.
  - **ARW (angle random walk):** ruido blanco, crece con **√t**.
- Tabla: QUASAR 3000: bias drift 0.019 °/h, ARW 0.003; KVH (FOG) ~15 000 €: 0.05 / 0.012; STIM-300 (MEMS): 0.5 / 0.15; ITG-3200 (MEMS): 10 / 18.
- Pregunta de un alumno: ¿y promediar muchos MEMS baratos? Ayuda con lo aleatorio, pero el error **integrado** se acumula en todos.
- **Desalineamiento de la plataforma:** incluso 0.05° provoca errores grandes. Se calibra con **inclinómetros** (roll φ y pitch θ a partir de la gravedad medida) unos **45 min antes del lanzamiento**:
  - f_x = f cosθ sinφ, f_y = f cosθ cosφ, f_z = f sinθ
  - **φ = arctan(f_x/f_y), θ = arctan(−f_z/√(f_x²+f_y²))** (fórmulas de la slide, con su convención de ejes).
  - El yaw no se puede corregir con la gravedad ("Yaw correction??").
  - ¿Es bias o desalineamiento? Pregunta abierta de la slide.

### ⭐ Inestabilidad del canal vertical (slides 18–22)
- Los acelerómetros no ven g → se usa un **modelo de gravedad** evaluado en la posición *estimada*. El error es la diferencia entre la g real y la estimada, linealizada con el gradiente de gravedad.
- ρ = r_act − r_est → ρ̈ = g(r_act) − g(r_est) ≈ ∇g·ρ = (μ/R³)[3R̂R̂ − I]·ρ.
- Proyectado en R̂ (vertical), Ê, N̂: **ρ̈_R − 2ω²ρ_R = 0 (inestable)**; ρ̈_E + ω²ρ_E = 0; ρ̈_N + ω²ρ_N = 0 (oscilan).
- **ω = √(μ/R³) = 2π/T_Sh → T_Schuler = 2π√(R³/μ) ≈ 84 min** (frecuencia de Schuler).
- **Canales horizontales:** estables, oscilan a la frecuencia de Schuler. **Canal vertical:** inestable: ρ_R = (ρ0R/2)e^(t/τ) + (ρ0R/2)e^(−t/τ), con **τ = 1/(ω√2) ≈ 570 s**.
- **En 1 h un error inicial de altura se multiplica por ~300.**
- Soluciones: medidas adicionales en vertical (**altímetro**, altitud derivada del drag, **DDA**) o misiones cortas (los lanzadores en misiones estándar).

### ⭐ Fallo del Ariane 501 (slide 23)
Dos plataformas inerciales en redundancia caliente. En H0+39 s, AoA de 20° → desintegración → separación prematura de los boosters → autodestrucción. La deflexión máxima de tobera (EAP + EPC TVC) se ordenó por una actitud errónea del INS. Era una **excepción de software: desbordamiento al convertir de float de 64 bits a entero con signo de 16 bits** la velocidad horizontal (herencia del Ariane 4) en el módulo de **alineamiento**, que solo tiene sentido **antes del despegue**. Líneas que ni siquiera hacían falta en ese momento.

### Navegación híbrida (slides 24–26)
- GNSS (baja frecuencia, error que no crece) + INS (alta frecuencia, error que crece). Hoy, en Europa, **no se usa para navegar a bordo**. Ariane 5 y Vega (desde VV02) llevan un receptor GNSS solo para telemetría y seguridad. Se está cualificando hacia un **sistema autónomo de terminación de vuelo (AFTS)**.
- Ventajas del INS: continuo y autónomo, sin pérdidas por el entorno ni por falta de satélites, información suave. Ventajas del GNSS: precisión que no se degrada, equipo barato (permite un INS de menor clase). Se combinan con un **filtro de Kalman** ponderado por la covarianza del ruido.
- **Niveles de hibridación:**
  - **Solution update:** resetea r y v (sencillo, cabe en el OBC).
  - **Loose coupling:** Kalman con la solución GNSS ya calculada, estima los errores del INS. Necesita ≥ 4 satélites. Sin GPS, sigue propagando. Puede ir en el OBC.
  - **Tight coupling:** usa pseudodistancia y Doppler en bruto. Bastan 1–2 satélites. **Estabiliza el canal vertical con la altura GNSS**. Procesador dedicado.
  - **Ultra-tight coupling:** el INS ayuda también a los lazos de seguimiento de código y portadora del receptor. Procesador dedicado.

### Otras notas de clase
- (Recording 4, profesor) **Bending, ⭐ U5:** las dos fuerzas principales que excitan los modos de flexión son (1) la fuerza transversal por el **pivotamiento de la tobera (tail-wags-dog)** y (2) una segunda que en el audio suena como "expression", probablemente la **aerodinámica**: **confirmar**.
- El GNC es crítico, junto con la propulsión. El descenso reutilizable tiene una dinámica mucho más rápida que el ascenso y necesita otras técnicas de control (no basta un PID). Queda fuera del temario de este año.
- Lo que queda del curso: terminar navegación → **guiado** (incluye la ley *linear tangent*, citada como "visto en la última clase") → **control** (estabilidad, lugar de las raíces, Bode). El profesor recomienda ver sus vídeos cortos (~20–30 min) sobre lugar de las raíces y Bode antes del bloque de control.
