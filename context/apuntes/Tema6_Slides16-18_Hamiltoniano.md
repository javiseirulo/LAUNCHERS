# Tema 6 · Slides 16, 17 y 18: funcional, co-estados y Hamiltoniano

Cada bloque copia lo que pone la slide y después lo explica. Lo marcado con ⚠️ es una errata de la slide.

---

## Antes de empezar: es el Lagrange del tema 2

En el tema 2 buscabas unos **números** (los $\Lambda_i$ de cada etapa) con **una** restricción (el $\Delta V$):

$$\text{función aumentada} = \text{objetivo} + p\cdot(\text{restricción que vale } 0)$$

Ahora buscas una **función del tiempo** (hacia dónde empujar en cada instante), y la restricción es la física, que debe cumplirse **en todos los instantes**. Por eso el multiplicador deja de ser un número y pasa a ser $p(t)$.

---

## Slide 16 · *Mathematical Formulation for the Maximisation of a Constrained Functional*

"Cómo maximizar un funcional que tiene restricciones". Es el mapa del tema.

### 16.1 · *Cost Function*

$$J = m(t_f)$$

| Símbolo | Significado |
|---|---|
| $J$ | lo que quieres optimizar |
| $t_f$ | instante final, al apagar el motor |
| $m(t_f)$ | masa que queda en ese instante |

Quieres **llegar con la máxima masa**.

### 16.2 · *System Dynamics*

Tus notas: *"State variables of vehicle"* y *"State equations are how these variables evolve with time"*.

El punto encima significa derivada respecto al tiempo: a qué ritmo cambia algo.

$$\dot{\vec r} = \vec V$$

La posición cambia al ritmo que marca la velocidad.

$$\dot{\vec V} = \vec g(\vec r) + \frac{\vec T}{m}$$

Es $F = ma$ dividida por $m$. La velocidad cambia por la gravedad (que depende de dónde estés) y por el empuje. No hay drag porque estamos fuera de la atmósfera.

$$\dot m = -\frac{T}{g_0\, I_{sp}}$$

La masa **baja** (signo menos) porque quemas propelente. $T$ sin flecha es el módulo del empuje.

### 16.3 · El Hamiltoniano del recuadro

$$H = p_m\cdot\frac{T}{g_0 I_{sp}} + \vec p_r\cdot\vec V + \vec p_v\cdot\left(\vec g(\vec r) + \frac{\lVert T\rVert}{m}\frac{\vec u}{u}\right)$$

Cada ecuación de la dinámica multiplicada por su multiplicador $p$, y todo sumado.

⚠️ **Errata:** el término de $p_m$ debe ser **negativo**.

La balanza del dibujo significa: maximiza $J$ **respetando** la dinámica.

---

## Slide 17 · *Formulation of the Optimal Control Problem*

La receta **general**, válida para cualquier sistema.

### 17.1 · *For a given dynamic system*

$$\dot x = f\big[x(t),\,u(t),\,t\big], \qquad x(t_0)\ \text{given}$$

| Símbolo | Significado | En el cohete |
|---|---|---|
| $x(t)$ | estado: cómo estás | $\vec r, \vec V, m$ |
| $u(t)$ | control: lo que decides | dirección del empuje |
| $f$ | las reglas físicas | las tres ecuaciones de 16.2 |
| $x(t_0)$ dado | dónde empiezas | condiciones iniciales conocidas |

### 17.2 · *A Functional is formulated that want to be maximized*

Tu nota: *"or minimized"*.

$$J = \varphi\big[x(t_f),\,t_f\big] + \int_{t_0}^{t_f} L\big[x(t),\,u(t),\,t\big]\,dt$$

Un **funcional** recibe una función entera (toda la historia $u(t)$) y devuelve un número.

- $\varphi$ puntúa **solo el final** (tu nota: *"we only care about final conditions"*).
- $\int L\,dt$ puntúa **el camino**, sumando un coste en cada instante.

En el cohete: $\varphi = m(t_f)$ y $L = 0$.

⚠️ Anotaste *"Jacobian"* junto a $J$. No lo es: $J$ es el **funcional de coste**. El Jacobiano es una matriz de derivadas.

### 17.3 · *The Functional is constrained at least by the dynamics. An augmented functional can be defined*

$$\bar J = \varphi\big[x(t_f),t_f\big] + \int_{t_0}^{t_f} \Big( L\big[x,u,t\big] + p(t)\,\big\{ f\big[x,u,t\big] - \dot x(t) \big\} \Big)\,dt$$

| Trozo | Qué es |
|---|---|
| $\bar J$ | $J$ "aumentada" |
| $f - \dot x$ | la restricción. Si cumples la física, $\dot x = f$, así que vale **cero** |
| $p(t)$ | el multiplicador de Lagrange, llamado **co-estado** |

Tu nota: *"for each instant of time p will be different"*.

Como sumas cero, $\bar J$ vale lo mismo que $J$ en cualquier trayectoria real. La ventaja es que ahora puedes derivar como si $x$ y $u$ fueran libres, y $p$ se encarga de imponer la física.

*"At least by the dynamics"*: puede haber más restricciones, como la órbita final.

### 17.4 · *The Hamiltonian is hence defined (together with co-state dynamics and transversal condition!!)*

$$H\big[x,u,p,t\big] = L\big[x,u,t\big] + p^T(t)\, f\big[x,u,t\big]$$

⚠️ La slide pone un $dt$ al final que **sobra**.

$p^T$ es $p$ puesto en fila, para multiplicarlo por la columna $f$ y obtener **un número**.

$H$ es lo que hay dentro de la integral de $\bar J$ **sin** el término $-p\,\dot x$:

$$\bar J = \varphi + \int_{t_0}^{t_f} \big( H - p^T \dot x \big)\,dt$$

El paréntesis del título nombra lo que acompaña a $H$:

$$\text{co-state dynamics:}\quad \dot p = -\frac{\partial H}{\partial x}$$

$$\text{transversal condition:}\quad p(t_f) = \left.\frac{\partial \varphi}{\partial x}\right|_{t_f}$$

La primera dice cómo evoluciona $p$ y la segunda cuánto vale al final. **La slide no las demuestra**; la demostración está en la sección siguiente.

---

## Paso intermedio (no está en estas slides): de dónde salen esas condiciones

Explicación mía. Trocea el vuelo en $N$ pasos de duración $\Delta t$. Cada paso es una restricción normal, con su multiplicador:

$$\bar J = \varphi(x_N) + \sum_{k=0}^{N-1} p_k\,\big[\,x_k + \Delta t\, f(x_k,u_k) - x_{k+1}\,\big]$$

(con $L=0$, como en el cohete). Es Lagrange de toda la vida: derivas e igualas a cero.

**Respecto a $p_k$** recuperas la física:

$$x_{k+1} = x_k + \Delta t\, f(x_k,u_k)$$

**Respecto a $u_k$** sale la condición de optimalidad:

$$\Delta t\; p_k\,\frac{\partial f}{\partial u_k} = 0 \quad\Longrightarrow\quad \frac{\partial H}{\partial u} = 0$$

**Respecto a $x_k$**, que aparece en dos restricciones (la del paso $k$ y la del $k-1$):

$$p_k\left(1 + \Delta t\,\frac{\partial f}{\partial x_k}\right) - p_{k-1} = 0 \quad\Longrightarrow\quad \frac{p_k - p_{k-1}}{\Delta t} = -\,p_k\,\frac{\partial f}{\partial x_k}$$

Con $\Delta t \to 0$ queda $\dot p = -\partial H/\partial x$.

**Respecto a $x_N$**, el último estado:

$$\frac{\partial \varphi}{\partial x_N} - p_{N-1} = 0 \quad\Longrightarrow\quad p(t_f) = \frac{\partial \varphi}{\partial x}$$

---

## Slide 18 · *The Exo-Atmospheric Problem*

La receta de la slide 17 **aplicada al cohete**.

### 18.1 · *Functional*

$$J = m(t_f)$$

Comparando con 17.2: $\varphi = m(t_f)$ y $L = 0$.

### 18.2 · *Launcher Dynamics Equations*

$$\dot{\vec x} = f\big[x(t),u(t),t\big] = \begin{cases} \dot{\vec r} = \vec V \\[4pt] \dot{\vec V} = \vec g(\vec r) + \dfrac{\vec T}{m} \\[4pt] \dot m = -\dfrac{T}{g_0 I_{sp}} \end{cases}$$

El estado tiene $3 + 3 + 1 = 7$ números.

### 18.3 · *Hamiltonian*

$$H = \begin{pmatrix} \vec p_r & \vec p_v & p_m \end{pmatrix} \begin{pmatrix} -\dfrac{T}{g_0 I_{sp}} \\ \vec v \\ \vec g(\vec r) + \dfrac{\vec T}{m} \end{pmatrix}, \qquad L = 0\ \text{(instantaneous cost rate)}$$

Es $p^T f$: fila por columna.

⚠️ **Errata:** la columna está desordenada. Para casar con la fila debe ser:

$$\begin{pmatrix} \vec v \\ \vec g(\vec r) + \vec T/m \\ -T/(g_0 I_{sp}) \end{pmatrix} \begin{matrix} \leftarrow\ \text{va con } \vec p_r \\ \leftarrow\ \text{va con } \vec p_v \\ \leftarrow\ \text{va con } p_m \end{matrix}$$

### 18.4 · El recuadro final (este es el bueno)

$$\boxed{H = \vec p_r\cdot\vec v + \vec p_v\cdot\left(\vec g(\vec r) + \frac{\lVert T\rVert}{m}\frac{\vec u}{u}\right) - p_m\cdot\frac{T}{g_0 I_{sp}}}$$

| Término | De dónde sale |
|---|---|
| $\vec p_r\cdot\vec v$ | co-estado de la posición por $\dot{\vec r}$ |
| $\vec p_v\cdot(\dots)$ | co-estado de la velocidad por $\dot{\vec V}$ |
| $-p_m\,T/(g_0 I_{sp})$ | co-estado de la masa por $\dot m$ (tu nota: *"scalar"*) |

El empuje se separa en **cuánto** ($\lVert T\rVert$) y **hacia dónde** ($\vec u/u$, vector de longitud 1). Solo la dirección es libre: **ahí está el control**.

---

## Para el examen

Debes poder reproducir: $J = m(t_f)$ → las tres ecuaciones de la dinámica → el recuadro de 18.4.
