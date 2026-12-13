# Decisiones de diseño del lanzador (Assignment 1)

Qué hemos decidido, por qué, qué descartamos y de dónde sale cada número. Actualizado el 8 de diciembre de 2026, con Isp₂ = 344 s.

**Cómo leer las fuentes.** Los números [1]–[19] son las referencias que ya tiene el informe. Del [20] en adelante son nuevas. Cada dato importante lleva una de estas etiquetas:

- **Oficial:** lo publica el fabricante, la NASA o la ESA.
- **Publicado:** artículo, tesis o apuntes universitarios.
- **Calculado:** sale de nuestro código o de una cuenta nuestra.
- **Suposición:** criterio propio, sin fuente. Hay que presentarlo así si se usa.

---

## 1. Resumen

| Aspecto | Decisión | Razón principal |
|---|---|---|
| Misión | 1000 kg a 300 km, circular | VLEO, y comparable con Alpha, Spectrum y Miura 5 |
| ΔV total | 9526 m/s | 7726 de órbita + 1800 de pérdidas |
| Etapas | 2 | Con 1 no se llega. Con 3 se ahorra masa, pero aumenta la complejidad |
| Motor | Aquila (Isar Aerospace), 9 + 1 | Es real, pequeño, de ciclo abierto, ha llegado a órbita y sirve para las dos etapas |
| Propulsante | LOX/propano | Es el del Aquila |
| Isp | 300 s / 344 s | Cálculos del DLR para un motor del mismo tipo |
| Material, etapa 1 | Aluminio-litio 2195, interetapa incluida | Cumple ε₁ sin necesitar fibra |
| Material, etapa 2 | Fibra de carbono (CFRP) | Cada kilo cuenta unas 7 veces más |
| Diámetro | 2.2 m | Cofia más ancha, caben los motores y se puede llevar por carretera |
| Longitud | ~25 m | Volumen de tanques + 12 m estimados |
| ε₁ | 0.075 | Mediana estadística, y la suma de piezas deja un 11 % de margen |
| ε₂ | 0.10 | Centro del rango 0.09–0.11 que dan las fuentes |

### Resultado del staging

| Etapa | Λ | λ | ΔV (m/s) | M₀ (kg) | Propulsante (kg) | Estructura (kg) |
|---|---|---|---|---|---|---|
| 1 | 4.710 | 0.1485 | 4559 | 46 851 | 36 903 | 2992 |
| 2 | 4.359 | 0.1438 | 4967 | 6956 | 5360 | 596 |

**GLOM = 46.9 t**, con una fracción de carga útil del 2.1 %. *(Calculado: `main.m`)*

> **Sobre los números.** Tomamos casi todas las decisiones cuando Isp₂ era 340 s y el GLOM 48.3 t. Las comparaciones de aquel momento van marcadas "con 340 s". Siguen valiendo para comparar opciones entre sí, pero no son los valores finales.

---

## 2. Misión y ΔV

**Órbita de 300 km.** Está dentro de la banda VLEO (por debajo de 450 km [16]) y es la altitud con la que se anuncian otros lanzadores pequeños: Alpha lleva 1030 kg a 300 km [12], y las curvas de Miura 5 empiezan ahí [18].

**Carga de 1000 kg.** Es la clase de Alpha, Spectrum y Miura 5 [12], [13], [18].

**ΔV.** Velocidad orbital (7726 m/s, calculada) más 1800 m/s de pérdidas, dentro de los 1.5–2 km/s que dan las slides [2]. No contamos la ayuda de la rotación de la Tierra, lo cual es conservador.

### La energía de subir a la órbita

`ΔV = v_orbital + pérdidas` no incluye de forma explícita la energía de subir. Como la velocidad orbital baja con la altura (7.73 km/s a 300 km y 7.61 a 500), el modelo daría **menos** ΔV para órbitas más altas. Eso no es físico.

- **En el caso base no es un problema.** A 300 km, esa energía se considera cubierta por los 1.8 km/s de pérdidas.
- **En la gráfica de carga frente a altitud sí lo sería.** Por eso ahí se corrige el *cambio* de ΔV con la velocidad equivalente en energía:

  `v_E(h) = √(2μ/R − μ/(R+h))`  y  `ΔV(h) = ΔV(300) + v_E(h) − v_E(300)`

**No hay incoherencia en el código:** a 300 km la corrección vale cero y sale el mismo ΔV que en el caso base.

**Limitación:** en esa gráfica las etapas se reoptimizan en cada altitud. La curva exacta de un cohete ya construido exigiría mantener fijas sus masas.

---

## 3. Número de etapas

| N | GLOM | Comentario |
|---|---|---|
| 1 | No viable | Llega como máximo a 7621 m/s, 1.9 km/s menos de lo necesario |
| **2** | **46.9 t** | Elegida |
| 3 | 34.1 t | 12.7 t menos (27 %) |

*(Calculado. La tercera etapa usa Isp 344 s y ε = 0.11.)*

**Por qué no 3.** Añade un motor, otra separación, otro encendido en vuelo, más aviónica y más coste [19]. Electron, Alpha, Spectrum y Miura 5 usan dos etapas principales. Preferimos un cohete más pesado pero más simple.

**De dónde sale el máximo de una etapa.** Es Tsiolkovsky con carga útil cero. Si λ = 0, entonces Λ = 1/ε y `ΔV_max = −c·ln ε`.

---

## 4. Motor: Aquila, 9 + 1

### Qué le pedíamos

1. Que fuera **un motor real**, no uno inventado.
2. **Pequeño**, acorde con el tamaño del lanzador.
3. **Simple.** Si descartamos la tercera etapa por complejidad, no tiene sentido elegir el ciclo de motor más complejo.
4. A ser posible, **el mismo en las dos etapas**.
5. T/W de 1.2 a 1.5 al despegue, y mejor si sigue subiendo con un motor menos. *(Suposición: rango de criterio propio. Maryland usa 1.3 como ejemplo [25].)*

### Cómo llegamos hasta él

| Propuesta | Por qué se descartó |
|---|---|
| 9 × 70 kN, ciclo cerrado | No era un motor real: mezclaba ideas de varios. Los 70 kN salían de repartir entre 9 el empuje para T/W = 1.3. Además, el ciclo cerrado contradecía la simplicidad |
| 1 Merlin 1D + 1 Lightning | El Merlin (845 kN) es demasiado grande para este lanzador. Si falla, se pierde la misión |
| 4 Reaver en la etapa 1 | Unas 8 t más de GLOM, no tolera el fallo de un motor (T/W = 1.00) y se parece mucho a Alpha |
| 27 + 3 Rutherford | Datos oficiales y muy probado, pero 30 motores no es simple |
| 7 + 1 Helix | Bien en la etapa 1, pero **demasiado grande en la 2**: T/W 1.8 y 7.5 g. Ciclo cerrado y no ha volado |
| **9 + 1 Aquila** | **Elegido** |

### Comparación final: el mismo motor en las dos etapas (con 340 s)

| | **Aquila** | Helix | Aeon 1 | E-2 | Rutherford |
|---|---|---|---|---|---|
| Configuración | **9 + 1** | 7 + 1 | 7 + 1 | 11 + 1 | 27 + 3 |
| Empuje, mar / vacío (kN) | **75 / 95** | 100 / ~118 | 102 / 126 | 54 / 58 | 25 / 26 |
| Combustible | Propano | RP-1 | Metano | RP-1 | RP-1 |
| Ciclo | **Abierto** | Cerrado | Abierto | Abierto | Bomba eléctrica |
| T/W al despegue | **1.43** | 1.48 | ~1.6 | ~1.0 | ~1.45 |
| T/W de la etapa 2 | **1.39** | 1.8 | ~1.85 | ~0.8 | 1.15 |
| Aceleración final, etapa 2 | **6.1 g** | 7.5 g | ~8 g | ~3.6 g | 5 g |
| ¿Ha llegado a órbita? | **Sí** | No ha volado | No, retirado | No | Sí |

*Aquila: [13]. Rutherford: guía de Electron [11]. Helix: 100 kN de RFA [27]; su empuje en vacío es una estimación nuestra y su Isp viene de [Wikipedia](https://en.wikipedia.org/wiki/RFA_One). Los datos de Aeon 1 y E-2 sirvieron solo para descartarlos: habría que buscarles fuente antes de citarlos.*

### Por qué Aquila

- **Tamaño adecuado** para las dos etapas.
- **Ciclo abierto** (generador de gas) [20], coherente con buscar simplicidad.
- **Un solo motor** que desarrollar y fabricar.
- **Ha llegado a órbita:** Spectrum lo logró el 5 de septiembre de 2026, con Aquila en sus dos etapas [28].

### Por qué 9

El número sale de *empuje necesario / empuje por motor*. Para despegar con T/W ≈ 1.3 hacen falta unos 600 kN:

| Motores | Empuje al despegue | T/W | T/W si falla uno |
|---|---|---|---|
| 8 | 600 kN | 1.31 | 1.14 |
| **9** | **675 kN** | **1.47** | **1.31** |

Con 8 bastaría por poco. Con 9 se conserva un T/W de 1.31 **aunque falle uno al despegar**, y caben bien: 8 en círculo y 1 en el centro. *(Calculado con 46.9 t)*

### Qué datos tenemos del motor

| Dato | Valor | Fuente | Tipo |
|---|---|---|---|
| Empuje, nivel del mar / vacío | 75 / 95 kN | Press kit de Isar, p. 3 [13] | Oficial |
| Propulsantes | LOX/propano | [13] | Oficial |
| Ciclo y expansión | Generador de gas, ~20 | DLR [20] | Publicado |
| Isp | – | Isar no la publica; ver sección 5 | – |
| Presión de cámara, masa y dimensiones | – | No publicadas | – |

### Puntos débiles

- **La propulsión es la misma que la de Spectrum.** Nos diferenciamos en los materiales y el diámetro.
- **Al final de la etapa 1 habría unos 7.7 g** a pleno empuje. Habría que reducir empuje o apagar motores. *(Calculado)*

---

## 5. Isp: 300 s y 344 s

Isar no publica la Isp del Aquila, así que usamos la que calcula el DLR para un motor genérico del mismo tipo: LOX/propano y generador de gas, a 120 bar [20].

| Motor del DLR | Isp | Tabla |
|---|---|---|
| Expansión 20, nivel del mar | 284 s | 22 |
| Expansión 20, vacío | 315 s | 22 |
| Expansión 120, vacío | 344 s | 23 |

**Etapa 1: 300 s.** Vuela desde el suelo hasta casi el vacío, así que usamos la media: (284 + 315)/2 = 299.5. Encaja con Alpha (296 s [12]) y Electron (311 s [11]).

**Etapa 2: 344 s.** Antes teníamos 340, un valor puesto entre Alpha (322 s) y Electron (343 s). Al adoptar los datos del DLR, ese 340 se quedó sin justificación propia. Usar directamente 344 es coherente, porque todas las Isp salen de la misma fuente. El cambio bajó el GLOM de 48.3 a 46.9 t.

### ¿Es creíble?

Si las dos versiones del Aquila comparten cámara, deben consumir casi lo mismo (`ṁ = T/(Isp·g₀)`):

- Nivel del mar: 75 000 / (284 × 9.81) = 26.9 kg/s
- Vacío: 95 000 / (344 × 9.81) = 28.2 kg/s

Solo difieren un 5 %. El empuje oficial y la Isp del DLR son coherentes entre sí. No demuestra el valor exacto, pero sí que es razonable.

### Riesgo

El motor del DLR da unos 2200 kN, unas 25 veces más que el Aquila, y los motores pequeños suelen rendir algo peor. Si la Isp fuera 5 s menor en las dos etapas (295/339), el GLOM subiría a **50.7 t** y el T/W bajaría a 1.36. Seguiría funcionando. *(Calculado)*

---

## 6. Propulsante: LOX/propano

- **Líquido y no sólido:** mejor Isp, y se puede regular, apagar y reencender [19].
- **No hidrógeno:** muy poco denso, exige tanques grandes. La etapa superior de Ariane 6 tiene ε ≈ 15 % (Tabla 1 del informe).
- **Propano y no RP-1:** viene dado por el motor. Su Isp está entre la del queroseno y la del metano, y es más denso que el metano [20].

**Coste:** la mezcla es un 12 % menos densa que con RP-1, así que los tanques crecen en torno a un 13 %. *(Calculado con una mezcla de 2.45 y propano a 582 kg/m³ [20])*

---

## 7. Materiales

### La idea clave

| | Etapa 1 | Etapa 2 |
|---|---|---|
| Efecto de 1 kg más de estructura en el GLOM | +6.7 kg | **+46.9 kg** |
| Estructura ahorrada al pasar de aluminio a CFRP | ~245 kg | **~53 kg** |
| **GLOM ahorrado** | ~1.7 t | **~2.5 t** |

*(Calculado: sección 4b de `main.m` y fórmulas de masa [25])*

Con mucha menos fibra, en la etapa 2 se ahorra más. Por eso **ponemos el material caro donde más rinde**.

### Opciones que comparamos (con 340 s)

| | **A. Al-Li + CFRP** | B. Todo CFRP | C. Todo Al-Li | D. Todo acero |
|---|---|---|---|---|
| Tanques y estructura, etapa 1 | 810 kg | 565 kg | 810 kg | ~1070 kg |
| Tanques y estructura, etapa 2 | 120 kg | 120 kg | 170 kg | ~285 kg |
| GLOM respecto a A | – | −1.7 t | +2.4 t | ~+10 t |
| Quién lo usa | Nadie en vuelo, que sepamos | Electron, Alpha, Spectrum | Falcon 9 | RFA One (tanques) |
| Riesgo con LOX | Solo en la etapa 2 | En las dos | Ninguno especial | Ninguno especial |

**Por qué A.** La etapa 1 cumple ε₁ con aluminio, así que no necesita fibra. La etapa 2 sí la necesita. Además, nos diferencia de Spectrum.

**Por qué no B.** Es la más ligera y probada, pero con motores Aquila y 1000 kg de carga sería prácticamente Spectrum.

**De dónde salen esas masas.** Aluminio: fórmulas de Maryland [25]. CFRP: un 30 % menos. Acero: pared de 1 mm, la que publica RFA [27]; es una estimación gruesa.

### Aluminio-litio 2195

- Es un 30 % más resistente y un 5 % menos denso que el 2219, la aleación del tanque original del Shuttle. Se suelda y aguanta temperaturas criogénicas. *(Oficial: ficha de la NASA [21])*
- **Quién lo usa:** el tanque externo superligero del Shuttle, desde 1998 [21]. Falcon 9 también, según [Wikipedia](https://en.wikipedia.org/wiki/2195_aluminium_alloy), pero no lo hemos podido confirmar.
- **Un 30 % más resistente no significa un tanque un 30 % más ligero.** El tanque del Shuttle bajó unas 3.4 t (7500 lb), cerca de un 11 %, y parte fue por otros cambios de diseño [21].
- En nuestras cuentas **no descontamos nada** por usar Al-Li. Eso es conservador.

### Fibra de carbono (CFRP)

- La NASA buscaba un 30 % menos de masa que en tanques metálicos [22]. Es un **objetivo**, no un resultado medido. Aplicarlo también a los faldones es una suposición nuestra.
- Electron ya vuela con tanques de CFRP [11], [29]. La ESA desarrolla otros para la etapa superior de Ariane 6 (Phoebus) y los ha probado con LOX [30].
- **Riesgo principal:** el CFRP puede reaccionar con el oxígeno líquido o agrietarse con el frío.
- **Aviso:** en un tanque tan pequeño la fórmula puede quedarse corta. Con aluminio de 1.5 mm saldrían unos 100 kg y no 77.

### ¿Se pueden unir los dos materiales?

Sí, si no se une la fibra a un tanque frío. Solo se tocan en el **plano de separación**:

```
  Etapa 2:  tanque CFRP + faldón CFRP
            ─────────────  ← única unión CFRP / Al-Li
  Etapa 1:  interetapa de Al-Li
            tanques de Al-Li
```

**Dilatación térmica.** Cuánto cambia un anillo de 2 m de diámetro:

| Lugar de la unión | Aluminio | CFRP | Diferencia |
|---|---|---|---|
| Junto al tanque de LOX (−183 °C) | ~8 mm | ~1 mm | ~7 mm, problemático |
| **En la interetapa (cambio de ~50 °C)** | ~2.3 mm | ~0.3 mm | **~2 mm, asumible** |

Con 2.2 m, las cifras crecen un 10 % y la conclusión no cambia. *(Calculado. Aluminio hasta −196 °C: [arXiv 2204.08111](https://arxiv.org/pdf/2204.08111). CFRP: [patente US 10239289](https://image-ppubs.uspto.gov/dirsearch-public/print/downloadPdf/10239289). Los 50 °C son una suposición.)*

**Corrosión galvánica.** Si el carbono toca el aluminio y hay humedad, el aluminio se corroe. Se evita con una capa de fibra de vidrio, tornillos de titanio y sellante. El informe [23] respalda el titanio; **falta elegir una fuente para la fibra de vidrio y el sellante**.

**Precedente:** RFA One une tanques de acero con una interetapa de CFRP mediante una unión flexible [27].

---

## 8. Dimensiones

### Cómo se pasa de masas a tamaño

El staging solo da masas. El tamaño sale de la densidad del propulsante:

1. **Repartir la masa:** 2.45 kg de LOX por cada kg de propano [20].
2. **Volumen = masa / densidad**, con un 5 % extra para gas *(suposición)*: **43.4 m³** en la etapa 1 y **6.3 m³** en la 2.
3. **Elegir el diámetro.** Con 2.2 m, los tanques miden 11.4 m y 1.7 m.
4. **Sumar lo demás:** unos 12 m de motores, interetapa, faldones y cofia *(suposición)*.

**Total: unos 25 m, con una esbeltez (largo/diámetro) de 11–12.**

### Qué limita el diámetro en la vida real

| Qué manda | Límite | En nuestro caso |
|---|---|---|
| Motores: caber y poder girar | Mínimo | ~1.5 m |
| Esbeltez: si es muy fino, se dobla | Mínimo | ~1.9–2.0 m para no pasar de 15 |
| Satélite: caber en la cofia | Mínimo | Depende del cliente |
| Transporte | Máximo | Contenedor: ~2.35 m de ancho interior |
| Fábrica y utillaje | Ambos | Se suele reutilizar un diámetro conocido |

Dentro de esos límites se prueban varios diámetros. Para cada uno se calculan drag, cargas, masa y control, y se dibuja el GLOM: muy fino pesa la flexión, muy ancho pesa el drag. Ese estudio queda fuera del A1. **Nuestro diámetro es razonable, no un óptimo calculado.**

*(Los datos de contenedores son de conocimiento general: hay que buscarles fuente si se usan.)*

### Opciones (con 340 s)

| Diámetro | Largo | Esbeltez | Área frontal |
|---|---|---|---|
| 1.8 m | 32 m | 18 | 2.5 m² |
| 2.0 m | 28 m | 14 | 3.1 m² |
| **2.2 m** | **25.5 m** | **12** | **3.8 m²** |
| 2.4 m | 23 m | 10 | 4.5 m² |

Como referencia: Spectrum mide 28 × 2.0 m (14) [13] y Alpha 29.5 × 2.2 m (13) [12].

### Por qué 2.2 m y no 2.0

- **Satélites más grandes:** cabría uno de unos 2.0 m y no de 1.8, un 23 % más de sección. *(Suposición: 10 cm libres por lado)*
- **Más rígido**, al ser menos esbelto.
- **Nos diferencia de Spectrum.** No de Alpha, que también mide 2.2 m.

**A cambio:** un 21 % más de área frontal, quizá 0.5–0.8 t de GLOM por drag, y unos 37 kg más de estructura. *(Estimación: el drag se verá en el A2)*

**Cuidado con el contenedor.** La etapa 1 mide unos 16 m y un contenedor, 12. Hay que decir **"se puede transportar por carretera"**, no "cabe en un contenedor".

### Toberas

Escalando el motor del DLR [20]: unos **0.32 m** de diámetro en la etapa 1 y **0.80 m** en la 2. Los 9 motores ocupan unos 1.5 m.

---

## 9. Coeficientes estructurales

`ε = estructura / (estructura + propulsante)`. La estructura es todo lo que se tira con la etapa y no es propulsante: tanques, motores, interetapa, aviónica… La cofia no se modela aparte.

### Suma de piezas

Fórmulas de masa de la Universidad de Maryland [25], en kg:

| Pieza | Fórmula | Etapa 1 | Etapa 2 |
|---|---|---|---|
| Tanques y aislamiento | 12.16·V + 1.123·A | 577 | 61 * |
| Motores | 7.81·10⁻⁴·T + 3.37·10⁻⁵·T·√(Ae/At) + 59 | 1160 | 168 |
| Estructura de empuje y cardán | 2.55·10⁻⁴·T + 237.8·(T/P₀)^0.9375 | 194 | 27 |
| Interetapa / faldones | 4.95·A^1.15 | 291 | 71 * |
| Cableado, aviónica y equipos | Ver abajo | 478 (solo cableado) | 207–290 |
| **Total** | | **2700** | **534–617** |
| **Lo que permite el staging** | | **2992** | **596** |

*\* Con un 30 % menos por ser CFRP (solo tanques y faldones, no el aislamiento).*

*Supuestos propios: 5 m y 2 m de estructura seca (interetapa y faldones), 100 bar de cámara para el cardán, y 19 m y 5 m de longitud para el cableado.*

### ε₁ = 0.075

- Es la mediana de 42 lanzadores (intervalo 0.067–0.083) [14].
- El artículo coreano da 6–9 % para primeras etapas de lanzadores pequeños [24].
- La suma de piezas deja un **11 % de margen**, que debe cubrir lo no estimado: tuberías, presurización, separación…

### ε₂ = 0.10

**El problema era la electrónica.** El resto de la etapa suma 327 kg. La fórmula de Maryland pide:

- Aviónica: 10·M₀^0.361 = 244 kg
- Cableado: 1.058·√M₀·ℓ^0.25 = 132 kg
- **Total: 376 kg**, que con un 20 % de margen lleva a ε₂ ≈ 0.136

Al principio lo dividí entre dos para que cuadrara. **Era arbitrario y se descartó.**

**Por qué no nos fiamos de esa fórmula:**

1. El ejemplo de los apuntes la aplica a un cohete de una sola etapa, de 153 t y con hidrógeno.
2. Sus referencias son de 1971 a 1994, y no da datos ni margen de error.
3. Falla en una etapa parecida. A la segunda etapa del artículo coreano le daría unos 350 kg solo de aviónica y cableado, mientras que los autores asignan 290 kg a eso **más** tuberías, válvulas, depósitos de gas y control de actitud [24].

**Qué dicen las demás fuentes:**

| Fuente | Masa de la etapa 2 | ε₂ |
|---|---|---|
| 75 kg de aviónica [26] + 132 de cableado [25] | 534 kg | 0.091 |
| Lo mismo, con 20 % de margen | 641 kg | 0.107 |
| 290 kg de equipos, del artículo coreano [24] | 617 kg | 0.103 |
| Etapa 2 coreana completa, con nuestro propulsante [24] | 648 kg | 0.108 |
| 10 segundas etapas de lanzadores pequeños [14] | – | mediana 0.097 (0.085–0.109) |
| Lanzadores de esa clase, según [24] | – | ~0.10 |
| **Nuestro valor** | **596 kg** | **0.10** |

**Conclusión:** casi todo cae entre 0.09 y 0.11. 0.10 está en el centro y dentro del 0.08–0.10 que dio el profesor. Es **realista, pero ajustado**.

**Limitaciones de estas fuentes:**

- Los 75 kg de [26] son para cargas *menores* de 1000 kg, y estamos justo en el límite. Su modelo se queda un 12.6 % corto con Electron.
- El lanzador coreano es un diseño, no ha volado. Su propia etapa 2 tiene ε₂ = 0.121, con menos propulsante.

**Qué pasa si nos equivocamos** *(Calculado)*:

| ε₂ | GLOM | T/W al despegue |
|---|---|---|
| **0.10** | **46.9 t** | **1.47** |
| 0.11 | 50.0 t | 1.38 |
| 0.12 | 53.3 t | 1.29 |
| 0.13 | 56.8 t | 1.21 |

---

## 10. ¿Qué etapa es más sensible?

Parecía una contradicción: las slides dicen que la etapa 2 es más sensible, pero en la gráfica las dos pendientes son casi iguales. **Las dos cosas son ciertas, porque responden a preguntas distintas.**

| | Etapa 1 | Etapa 2 |
|---|---|---|
| Kilos que añade subir ε en 0.01 | 436 kg | 67 kg |
| GLOM por cada kilo | × 6.7 | × 46.9 |
| **Resultado** | **≈ +3 t** | **≈ +3 t** |

- **Por punto de ε:** casi igual (+3.0 y +3.2 t).
- **Por kilo:** la etapa 2 es unas **7 veces** más sensible, porque las dos etapas tienen que acelerar esa masa.

Es como una palanca: pocos kilos en el extremo largo mueven lo mismo que muchos en el corto. Por eso compensa aligerar la etapa 2, y de ahí sale la elección de CFRP. Se ve en `figures/extra_structural_mass.png`.

**Lo que más influye es el ΔV:** cada 100 m/s más de pérdidas suman 2.5 t (5.4 %).

---

## 11. Método y código

- **Design problem:** se minimiza el GLOM cumpliendo el ΔV. El multiplicador de Lagrange *p* ajusta cuánto pesa esa obligación. Cada valor de *p* da un cohete óptimo para un ΔV distinto, y `fzero` busca el que da el nuestro.
- **Versión de Ale de `CalculateDesignProblem.m`:** adoptada. No cambia el método ni las ecuaciones. Es más limpia y comprueba la viabilidad. El producto de las λ está bien: lo acumula en el bucle.
- **Validación:** reproduce el ejemplo de clase (32 986 kg con dos etapas y 312 315 kg con una).
- **Mejoras no urgentes:** `fzero` puede fallar con etapas muy distintas, y `feasible` no comprueba que Λ > 1.

---

## 12. Datos para el Assignment 2

| | Etapa 1 | Etapa 2 |
|---|---|---|
| Empuje | 675 kN al despegue; ~713 kN de media | 95 kN |
| Isp | 300 s de media (284 → 315) | 344 s |
| Caudal | ~242 kg/s | 28.2 kg/s |
| Tiempo de quemado | ~152 s | ~190 s |
| T/W al encender | 1.47 | 1.39 |
| Aceleración final sin regular | ~7.7 g | ~6.1 g |

Área de referencia para el drag: **S = 3.80 m²**. *(Calculado. Los 713 kN son los coherentes con 300 s de media.)*

Si la trayectoria pide más ΔV que 9526 m/s, hay que repetir el staging.

---

## 13. Lo más discutible si preguntan

1. **La Isp no es la oficial del Aquila**, sino la de un motor genérico mucho mayor.
2. **ε₂ = 0.10 es ajustado:** las estimaciones más altas lo superan en unos 20–50 kg.
3. **No conocemos ningún cohete en vuelo** con tanques metálicos abajo y de CFRP arriba.
4. **El 30 % de ahorro del CFRP** es un objetivo de la NASA, no un dato medido.
5. **El diámetro no está optimizado**, y los 12 m de cofia, motores e interetapa son una estimación.
6. **Las masas por piezas son de primer orden.**
7. **No se modelan** la cofia, las reservas de propulsante ni la rotación de la Tierra.

### Pendiente en el informe

- Pasar al Word los textos y números nuevos.
- Cambiar LOX/RP-1 por LOX/propano donde se hable de nuestro cohete.
- Corregir "27 kg per 100 km" por 29 (entre 200 y 450 km).
- Añadir una fuente para la fibra de vidrio y el sellante.
- Borrar las notas sueltas del final y comprobar que no pasa de 10 páginas.

---

## 14. Fuentes

### Ya están en el informe

- **[1]** P. Ramos, "Launch Vehicle Staging", slides de la Unidad 2.
- **[2]** P. Ramos, "Launch Vehicle Requirements", slides de la Unidad 1.
- **[11]** Rocket Lab, "Electron Payload User's Guide", v7.0, p. 12–13.
- **[12]** Firefly Aerospace, "Alpha Payload User's Guide", v5.3, p. 5–6.
- **[13]** Isar Aerospace, press kit "Going Full Spectrum", p. 3.
- **[14]** T. dos Santos Catarino, "Rocket Heuristics for Preliminary Design", tesis de máster, IST Lisboa, 2021, Tabla 4.1.
- **[16]** ESA, "ESA boosts efforts to launch missions into Very Low Earth Orbits", 2024.
- **[18]** PLD Space, "MIURA 5", curvas de carga útil.
- **[19]** P. Ramos, "Launchers System Elements and Subsystems", slides de la Unidad 3.

### Nuevas, para añadir al informe

- **[20]** M. Sippel y J. Wilken (DLR), "Selection of propulsion characteristics for systematic assessment of future European RLV-options", CEAS Space Journal, 2024. [PDF](https://elib.dlr.de/206596/1/s12567-024-00564-w.pdf), doi:10.1007/s12567-024-00564-w
- **[21]** NASA MSFC, "Super Lightweight External Tank", FS-2005-04-025-MSFC, abril de 2005. [PDF](https://www.nasa.gov/sites/default/files/113020main_shuttle_lightweight.pdf)
- **[22]** NASA, "NASA Tests Game Changing Composite Cryogenic Fuel Tank". [Enlace](https://www.nasa.gov/news-release/nasa-tests-game-changing-composite-cryogenic-fuel-tank/)
- **[23]** Departamento de Transporte de EE. UU., informe dot_57867. [PDF](https://rosap.ntl.bts.gov/view/dot/57867/dot_57867_DS1.pdf)
- **[24]** D. Seo y H. Kim, "Nuri-Derived SmallSat-Dedicated Launch Vehicle: Staging Design, Vehicle Sizing, and MDO-Based Feasibility Assessment", Aerospace 13(9), 801, 2026. [Enlace](https://www.mdpi.com/2226-4310/13/9/801)
- **[25]** Universidad de Maryland, "Mass Estimating Relations", ENAE 483/788D, Lecture 8, 2024. Aviónica y cableado, en la diapositiva 22. [PDF](https://spacecraft.ssl.umd.edu/academics/483F24/483F24L08.MERs/483F24L08.MERsx.pdf)
- **[26]** R. Sequeira, "Development of Structural Sizing Models for the Conceptual Design of Microsatellite Launchers", IST Lisboa, 2025. [PDF](https://fenix.tecnico.ulisboa.pt/downloadFile/3378094857520404/ExtendedAbstract_RodrigoSequeira_96480_June2025.pdf)

### De apoyo

Solo hay que añadirlas al informe si se usa el dato.

- **[27]** Rocket Factory Augsburg, guía de RFA One. [Enlace](https://www.rfa.space/rfa-one-the-most-comprehensive-guide-to-our-launch-vehicle/)
- **[28]** Isar Aerospace, "Mission updates". [Enlace](https://isaraerospace.com/mission-updates-overview)
- **[29]** CompositesWorld, "Rocket Lab all-composite Electron launch vehicle". [Enlace](https://compositesworld.com/articles/rocket-lab-all-composite-electron-launch-vehicle)
- **[30]** ESA, tanques criogénicos de fibra de carbono (Phoebus). [Enlace](https://www.esa.int/Enabling_Support/Space_Transportation/Future_space_transportation/Tough_tests_no_problem_for_carbon-fibre_cryo_fuel_tanks)
