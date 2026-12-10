# Modelo de almacenamiento de hidrógeno por adsorción (LTNE)

El presente documento describe el modelo físico, la formulación matemática, la implementación numérica y la evaluación del proceso transitorio de carga de un tanque de almacenamiento de hidrógeno mediante fisisorción en materiales adsorbentes porosos. El desarrollo toma como punto de partida el modelo unidimensional radial con equilibrio térmico local (LTE) de Conradie, Blanco y Huerta (2026), conservando su geometría y estrategia general de resolución numérica, e incorporando una serie de modificaciones destinadas a evaluar y mejorar la representación de los fenómenos físicos involucrados en el proceso de almacenamiento.

La principal modificación consiste en la implementación de una formulación de no equilibrio térmico local (LTNE), mediante la resolución independiente de los balances de energía de las fases gaseosa y sólida. A partir de esta formulación, se incorporan diferentes alternativas para representar la transferencia térmica interfacial gas–sólido, la conductividad térmica efectiva del lecho poroso, la resistencia térmica intraparticular y los mecanismos de transferencia de calor entre el lecho adsorbente y la pared metálica.

Adicionalmente, se incorporan modificaciones que no se encuentran directamente asociadas a la hipótesis de equilibrio térmico local, entre las que destacan la inclusión del trabajo de presión en el balance energético de la fase gaseosa, la utilización de una ecuación de estado de gas real, la reformulación del cierre de presión a partir de las propiedades locales del gas y la incorporación del transporte advectivo radial de energía mediante la reconstrucción del flujo másico a partir de la ecuación de continuidad.

Estas modificaciones se implementan mediante una estructura modular en Julia, que permite activar, desactivar y combinar diferentes formulaciones físicas y relaciones constitutivas, respetando sus respectivas restricciones de compatibilidad. De esta manera, se dispone de 288 configuraciones posibles para cada material adsorbente, permitiendo evaluar la influencia individual y conjunta de los mecanismos incorporados, así como identificar las combinaciones que presentan una mejor concordancia con las curvas de referencia.

El modelo permite seleccionar entre dos materiales adsorbentes, carbón activado AX-21 y MOF-5 compactado, además de modificar la discretización espacial y diferentes parámetros físicos del sistema. Si bien se encuentran incorporadas las propiedades físicas y los parámetros de adsorción correspondientes al MOF-5, sus datos experimentales no han sido integrados en las herramientas de comparación y validación del código. Por consiguiente, para este material es posible realizar simulaciones numéricas, pero no se presenta una evaluación cuantitativa de su concordancia con resultados experimentales.

Adicionalmente, tanto el carbón activado AX-21 como el MOF-5 se caracterizan por presentar elevadas áreas superficiales específicas. Bajo las propiedades físicas y condiciones de operación consideradas, el modelo predice diferencias de temperatura reducidas entre las fases gaseosa y sólida, limitando la influencia de la formulación LTNE respecto de la aproximación LTE. Por esta razón, resulta de interés evaluar materiales adsorbentes con menores áreas interfaciales gas–sólido, diferentes tamaños de partícula, menores conductividades térmicas y condiciones de operación que favorezcan la aparición de un mayor desequilibrio térmico entre las fases.

Asimismo, el código incorpora herramientas de verificación numérica, análisis de sensibilidad, diagnóstico de los balances de masa y energía, caracterización del desequilibrio térmico entre las fases y comparación cuantitativa con el modelo LTE original.

Finalmente, se presenta la metodología de resolución del sistema diferencial-algebraico, las dificultades numéricas identificadas durante su implementación, los criterios de comparación y las limitaciones físicas y matemáticas de las formulaciones desarrolladas. La evaluación comparativa se concentra en el carbón activado AX-21, buscando determinar tanto la influencia del no equilibrio térmico local como la contribución de las demás modificaciones sobre la evolución de la temperatura y la presión durante el proceso de carga.

Como trabajo futuro, se plantea la incorporación de datos experimentales correspondientes al MOF-5 y la evaluación de otros materiales adsorbentes y condiciones de operación en los que la hipótesis de equilibrio térmico local pueda resultar menos representativa. Esto permitiría identificar los regímenes en los cuales la implementación de una formulación LTNE proporciona ventajas significativas frente al modelo LTE original.

## 1. Modelo físico

### 1.1. Sistema y geometría

El sistema estudiado corresponde a un tanque cilíndrico de almacenamiento de hidrógeno mediante fisisorción, constituido por un lecho de material adsorbente poroso, hidrógeno gaseoso, una pared metálica y un medio externo de refrigeración.

Durante el proceso de carga, se introduce hidrógeno mediante un flujo másico constante, incrementando la presión interna del tanque y la cantidad de hidrógeno adsorbido. Debido al carácter exotérmico de la adsorción y a los mecanismos de transporte de energía presentes en el sistema, se generan gradientes térmicos que afectan la capacidad de almacenamiento.

Se conserva la geometría unidimensional radial de Conradie et al. (2026), pero se resuelven balances de energía independientes para la fase gaseosa y la sólida mediante una formulación de no equilibrio térmico local (LTNE). El modelo se aplica a la etapa de carga.

La geometría del tanque queda definida mediante:

```math
V=\pi R_T^2L
```

```math
A_i=2\pi R_TL
```

```math
A_o=2\pi(R_T+e)L
```

donde $`R_T`$ corresponde al radio interno del tanque, $`L`$ a su longitud y $`e`$ al espesor de la pared metálica.

Los volúmenes correspondientes a las fases gaseosa y sólida se determinan mediante:

```math
V_g=\varepsilon_b V
```

```math
V_s=(1-\varepsilon_b)V
```

donde $`\varepsilon_b`$ corresponde a la porosidad interparticular del lecho. $`V_s`$ representa el volumen ocupado por las partículas, incluidos sus poros internos, y no exclusivamente el volumen del material sólido esquelético.

### 1.2. Supuestos generales

Para la formulación del modelo físico se consideran los siguientes supuestos:

- Geometría cilíndrica unidimensional radial.
- Ausencia de variaciones espaciales en las direcciones axial y angular.
- Presión espacialmente uniforme y variable en el tiempo.
- Lecho adsorbente homogéneo e isotrópico.
- Porosidad constante.
- Capacidades caloríficas, conductividades intrínsecas y viscosidad constantes; la densidad, la adsorción y las capacidades térmicas volumétricas varían con el estado.
- Partículas representadas mediante esferas de diámetro equivalente.
- Área interfacial gas–sólido constante y homogénea.
- Equilibrio local e instantáneo de adsorción.
- No equilibrio térmico local entre la fase gaseosa y la fase sólida.
- Flujo másico de alimentación constante durante la carga.
- Distribución volumétrica uniforme del término de alimentación de hidrógeno.
- Temperatura uniforme de la pared metálica, variable en el tiempo.
- Temperatura constante del medio externo de refrigeración.
- Transferencia de calor hacia el exterior a través de la superficie lateral del tanque.
- Ausencia de reacciones químicas.
- Ausencia de un balance explícito de cantidad de movimiento; el flujo radial, cuando se activa la advección, se reconstruye a partir de la continuidad.

#### 1.2.1. Supuesto geométrico del área interfacial gas–sólido

Debido a la ausencia de información experimental suficiente sobre la geometría y distribución granulométrica del carbón activado AX-21, se supone que las partículas presentan una geometría esférica equivalente, con un diámetro uniforme de 2 mm.

Para una partícula esférica, la relación entre su superficie externa y su volumen corresponde a:

```math
\frac{A_p}{V_p}
=
\frac{\pi d_p^2}{\frac{\pi}{6}d_p^3}
=
\frac{6}{d_p}
```

Considerando que las partículas ocupan una fracción volumétrica del lecho igual a $`(1-\varepsilon_b)`$, el área interfacial específica gas–sólido se determina mediante:

```math
a_{gs}=\frac{6(1-\varepsilon_b)}{d_p}
```

Para el carbón activado AX-21 se consideran los siguientes parámetros:

| Parámetro | Símbolo | Valor |
|---|---|---:|
| Diámetro equivalente de partícula | $`d_p`$ | 0.002 m |
| Porosidad del lecho | $`\varepsilon_b`$ | 0.49 |
| Fracción volumétrica sólida | $`1-\varepsilon_b`$ | 0.51 |

Por consiguiente:

```math
a_{gs}
=
\frac{6(1-0.49)}{0.002}
=
1530\;\mathrm{m^2/m^3}
```

Este parámetro representa la superficie geométrica externa de las partículas por unidad de volumen de lecho y no corresponde a la superficie interna de los microporos disponible para la adsorción.

Se considera constante durante todo el proceso de carga e independiente de la posición radial y de la discretización espacial del modelo.

Esta aproximación no considera la distribución granulométrica, la irregularidad geométrica de las partículas ni la reducción del área de intercambio debido al contacto entre ellas.

El diámetro equivalente utilizado constituye un supuesto de modelación y no una propiedad experimental verificada del AX-21. Por consiguiente, representa una fuente de incertidumbre en la estimación del intercambio térmico interfacial, pudiendo afectar la magnitud y duración del desequilibrio térmico entre las fases.

### 1.3. Parámetros físicos y condiciones de operación

El modelo permite seleccionar entre carbón activado AX-21 y MOF-5 compactado. No obstante, la evaluación comparativa final se concentra en el caso AX-21.

Los principales parámetros utilizados para este caso corresponden a:

| Parámetro | Símbolo | Valor | Unidad |
|---|---|---:|---|
| Volumen interno | $`V`$ | 0.0024946 | m³ |
| Longitud del tanque | $`L`$ | 0.4 | m |
| Radio interno | $`R_T`$ | 0.0445549 | m |
| Espesor de pared | $`e`$ | 0.0039 | m |
| Masa nominal del adsorbente (energía) | $`m_s`$ | 0.671 | kg |
| Masa de adsorbente calculada (masa) | $`m_{s,m}`$ | 0.658515 | kg |
| Densidad de partícula | $`\rho_s`$ | 517.6 | kg/m³ |
| Capacidad calorífica del sólido | $`c_s`$ | 825 | J/(kg K) |
| Conductividad térmica del sólido | $`k_s`$ | 0.646 | W/(m K) |
| Conductividad térmica del gas | $`k_g`$ | 0.206 | W/(m K) |
| Porosidad del lecho | $`\varepsilon_b`$ | 0.49 | — |
| Capacidad calorífica del gas a presión constante | $`c_{p,g}`$ | 14700 | J/(kg K) |
| Capacidad calorífica del gas a volumen constante | $`c_{v,g}`$ | 10134 | J/(kg K) |
| Viscosidad dinámica del gas | $`\mu_g`$ | $`8.6\times10^{-6}`$ | Pa s |
| Masa molar del hidrógeno | $`M_{H_2}`$ | 0.0020159 | kg/mol |
| Constante universal de los gases | $`R`$ | 8.314 | J/(mol K) |
| Masa de la pared | $`m_w`$ | 3.714 | kg |
| Capacidad calorífica de la pared | $`c_w`$ | 468 | J/(kg K) |
| Conductividad térmica de la pared | $`k_w`$ | 13 | W/(m K) |
| Coeficiente convectivo externo | $`U`$ | 36 | W/(m² K) |
| Temperatura inicial | $`T_0`$ | 281 | K |
| Temperatura del medio externo | $`T_{ext}`$ | 282.5 | K |
| Temperatura del hidrógeno de entrada | $`T_{in}`$ | 297.6 | K |
| Presión inicial | $`P_0`$ | 33000 | Pa |
| Flujo másico de alimentación | $`\dot{m}_{in}`$ | $`2.023\times10^{-5}`$ | kg/s |
| Tiempo de carga | $`t_f`$ | 1042 | s |

Estos parámetros corresponden a los valores implementados en el código, conservando las condiciones de referencia del modelo original cuando corresponde.

## 2. Modelo matemático

### 2.1. Formulación y variables dependientes

Se considera el proceso transitorio de carga de un tanque cilíndrico de hidrógeno con adsorbente poroso. Se conserva el dominio radial del modelo de Conradie, Blanco y Huerta (2026), pero se separan las temperaturas del gas y del sólido mediante una formulación de no equilibrio térmico local (LTNE). El dominio es $`0\leq r\leq R_T`$, $`0\leq t\leq t_f`$. Para AX-21, $`t_f=1042`$ s. La geometría, las propiedades y los supuestos se detallan en la sección 1.

| Variable | Descripción | Unidad | Dependencia |
|---|---|---|---|
| $`T_s`$ | Temperatura del sólido | K | $`r,t`$ |
| $`T_g`$ | Temperatura del gas | K | $`r,t`$ |
| $`n_a`$ | Cantidad específica adsorbida | mol/kg | $`r,t`$ |
| $`\rho_g`$ | Densidad local del gas | kg/m³ | $`r,t`$ |
| $`\overline{\rho_g}`$ | Densidad media global integrada mediante el balance de masa | kg/m³ | $`t`$ |
| $`P`$ | Presión uniforme del tanque | Pa | $`t`$ |
| $`T_w`$ | Temperatura de la pared | K | $`t`$ |

La formulación combina balances diferenciales de masa y energía, restricciones algebraicas de equilibrio y ecuación de estado, y condiciones iniciales y de borde. No se resuelve una ecuación independiente de cantidad de movimiento. Los términos $`Q`$ de los balances del lecho son potencias por unidad de volumen (W/m³); los términos $`\dot Q`$ de la pared son potencias totales (W).

### 2.2. Conservación de masa y equilibrio de adsorción

#### 2.2.1. Balance global de masa

La masa total de hidrógeno almacenado corresponde a la suma del hidrógeno libre y del hidrógeno adsorbido:

```math
m_{H_2}=m_g+m_a
```

La masa de hidrógeno gaseoso se determina mediante:

```math
m_g=\varepsilon_b V\overline{\rho_g}
```

La masa de hidrógeno adsorbido corresponde a:

```math
m_a=m_{s,m}M_{H_2}\overline{n_a}
```

donde $`m_{s,m}`$ corresponde a la masa de adsorbente utilizada en el balance de masa, $`M_{H_2}`$ a la masa molar del hidrógeno y $`n_a`$ a la cantidad específica adsorbida.

En la implementación se conserva la masa calculada mediante las propiedades geométricas y volumétricas del lecho:

```math
m_{s,m}=\rho_s(1-\varepsilon_b)V
```

Para AX-21 se obtiene $`m_{s,m}=0.65851453\ \mathrm{kg}`$, un 1.8607% inferior a la masa nominal $`m_s=0.671\ \mathrm{kg}`$. En el código, la primera se emplea en el balance de masa y la segunda en la capacidad térmica del sólido y en el calor de adsorción. La discrepancia se conserva para mantener la comparabilidad entre configuraciones; constituye una inconsistencia paramétrica entre los balances y no una propiedad física del adsorbente.

El balance global de masa durante la carga queda definido mediante:

```math
\varepsilon_b V
\frac{d\overline{\rho_g}}{dt}
+
m_{s,m}M_{H_2}
\frac{d\overline{n_a}}{dt}
=
\dot{m}_{in}
```

Despejando la variación temporal de la densidad promedio del gas:

```math
\frac{d\overline{\rho_g}}{dt}
=
\frac{
\dot{m}_{in}
-
m_{s,m}M_{H_2}
\frac{d\overline{n_a}}{dt}
}{
\varepsilon_b V
}
```

El promedio volumétrico de una variable distribuida radialmente se calcula mediante:

```math
\overline{f}(t)
=
\frac{2}{R_T^2}
\int_0^{R_T}f(r,t)r\,dr
```

Esta formulación conserva el balance macroscópico de masa empleado en el modelo original de Conradie et al. (2026).

#### 2.2.2. Isoterma MDA y calor de adsorción

La cantidad de hidrógeno adsorbido se determina mediante la isoterma de Dubinin–Astakhov modificada (MDA), utilizada por Conradie et al. (2026) y Xiao et al. (2013).

```math
n_a
=
n_0
\exp
\left[
-
\left(
\frac{RT_s\ln(p_0/P)}
{\alpha+\beta T_s}
\right)^m
\right]
```

donde:

- $`n_0`$: capacidad límite de adsorción.
- $`p_0`$: presión de referencia.
- $`\alpha`$: parámetro entálpico.
- $`\beta`$: parámetro entrópico.
- $`m`$: exponente característico.
- $`R`$: constante universal de los gases.
- $`T_s`$: temperatura local del adsorbente.
- $`P`$: presión del sistema.

Para el carbón activado AX-21 se utilizan los siguientes parámetros:

| Parámetro | Valor | Unidad |
|---|---:|---|
| $`n_0`$ | 71.6 | mol/kg |
| $`p_0`$ | $`1.47\times10^9`$ | Pa |
| $`\alpha`$ | 3080 | J/mol |
| $`\beta`$ | 18.9 | J/(mol K) |
| $`m`$ | 2 | — |

La modificación respecto al modelo LTE consiste en utilizar la temperatura local del adsorbente sólido para determinar el equilibrio de adsorción, en lugar de una temperatura común del lecho.

La velocidad de adsorción se obtiene mediante la regla de la cadena:

```math
\frac{\partial n_a}{\partial t}
=
\frac{\partial n_a}{\partial P}
\frac{dP}{dt}
+
\frac{\partial n_a}{\partial T_s}
\frac{\partial T_s}{\partial t}
```

Definiendo:

```math
E=\alpha+\beta T_s
```

```math
x=\frac{RT_s\ln(p_0/P)}{E}
```

Las derivadas parciales de la isoterma corresponden a:

```math
\frac{\partial n_a}{\partial P}
=
n_a m x^{m-1}
\frac{RT_s}{PE}
```

```math
\frac{\partial n_a}{\partial T_s}
=
-n_a m x^{m-1}
\frac{R\alpha\ln(p_0/P)}{E^2}
```

El calor isostérico de adsorción se determina mediante:

```math
\Delta H_{ads}
=
\alpha
\left[
\ln\left(\frac{n_0}{n_a}\right)
\right]^{1/m}
```

Por consiguiente, la generación volumétrica de calor por adsorción corresponde a:

```math
Q_{ads}
=
\frac{m_s}{V}
\Delta H_{ads}
\frac{\partial n_a}{\partial t}
```

Se supone que el equilibrio de adsorción se alcanza instantáneamente, por lo que no se incorpora una ecuación cinética independiente ni una resistencia difusiva de transferencia de masa.

### 2.3. Balances de energía LTNE

#### 2.3.1. Fase sólida

El balance de energía de la fase sólida considera la conducción térmica radial, la generación de calor por adsorción y la transferencia de calor hacia la fase gaseosa.

```math
\begin{aligned}
C_s\frac{\partial T_s}{\partial t} &= k_{s,eff} \left( \frac{\partial^2T_s}{\partial r^2} + \frac{1}{r} \frac{\partial T_s}{\partial r} \right) \\
&\quad + Q_{ads} - Q_{gs}
\end{aligned}
```

La capacidad térmica volumétrica de la fase sólida incluye la contribución del hidrógeno adsorbido:

```math
C_s
=
\frac{m_s}{V}
\left(
c_s+n_aM_{H_2}c_{v,g}
\right)
```

El término de intercambio térmico interfacial se expresa mediante:

```math
Q_{gs}=H_{gs}(T_s-T_g)
```

El calor de adsorción se asigna al sólido. El intercambio interfacial puede transferir energía en ambos sentidos, según el signo de $`T_s-T_g`$. Los términos $`Q_{ads}`$ y $`Q_{gs}`$ se expresan por unidad de volumen total del lecho (W/m³).

#### 2.3.2. Fase gaseosa

El balance general de energía de la fase gaseosa se expresa mediante:

```math
\begin{aligned}
C_g\frac{\partial T_g}{\partial t} &= k_{g,eff} \left( \frac{\partial^2T_g}{\partial r^2} + \frac{1}{r} \frac{\partial T_g}{\partial r} \right) \\
&\quad + Q_{gs} + Q_{in} + Q_P + Q_{adv}
\end{aligned}
```

La conducción gaseosa se denota por

```math
Q_{cond,g}=k_{g,eff}\left(\frac{\partial^2 T_g}{\partial r^2}+\frac{1}{r}\frac{\partial T_g}{\partial r}\right).
```

El aporte de energía sensible asociado a la alimentación de hidrógeno se calcula mediante:

```math
Q_{in}
=
\frac{\dot{m}_{in}}{V}
c_{p,g}(T_{in}-T_g)
```

Los términos $`Q_P`$ y $`Q_{adv}`$ corresponden al trabajo de presión y al transporte advectivo radial, respectivamente.

La incorporación de estos términos y la definición de la capacidad térmica volumétrica $`C_g`$ dependen de la configuración seleccionada.

##### 2.3.2.1. Formulación energética original

La configuración de referencia considera la capacidad térmica del gas a volumen constante:

```math
C_g=\varepsilon_b\rho_gc_{v,g}
```

No se incorpora explícitamente el trabajo de presión:

```math
Q_P=0
```

Por consiguiente:

```math
\varepsilon_b\rho_gc_{v,g}
\frac{\partial T_g}{\partial t}
=
Q_{cond,g}+Q_{gs}+Q_{in}+Q_{adv}
```

Esta formulación constituye la opción denominada `original` del código LTNE y omite explícitamente el término de presión. Su nombre identifica una configuración de referencia interna; no implica que reproduzca íntegramente el balance LTE publicado por Conradie et al. (2026).

##### 2.3.2.2. Formulación con trabajo de presión

Como alternativa, se incorpora una formulación basada en la entalpía del gas ideal, utilizando la capacidad calorífica a presión constante:

```math
C_g=\varepsilon_b\rho_gc_{p,g}
```

El trabajo de presión se incorpora mediante:

```math
Q_P=\varepsilon_b\frac{dP}{dt}
```

De esta manera:

```math
\varepsilon_b\rho_gc_{p,g}
\frac{\partial T_g}{\partial t}
=
Q_{cond,g}
+
Q_{gs}
+
Q_{in}
+
\varepsilon_b\frac{dP}{dt}
+
Q_{adv}
```

Esta configuración permite evaluar la influencia energética asociada al incremento de presión durante el proceso de carga.

Se mantienen capacidades caloríficas constantes y se utiliza una expresión simplificada del trabajo de presión. Por consiguiente, su combinación con la ecuación de estado de gas real no constituye una reformulación termodinámica completa para gases no ideales.

Adicionalmente, los valores de las capacidades caloríficas empleados no satisfacen exactamente la relación de Mayer para un gas ideal:

```math
c_{p,g}-c_{v,g}=\frac{R}{M_{H_2}}.
```

Con los parámetros adoptados, la diferencia de capacidades es $`4566\ \mathrm{J/(kg\,K)}`$, mientras que $`R/M_{H_2}=4124.21\ \mathrm{J/(kg\,K)}`$, una discrepancia del 10.71% respecto de este último valor. Los parámetros se mantienen para conservar la comparabilidad de las simulaciones. Tanto esta discrepancia como la forma simplificada de los términos de energía y alimentación limitan la consistencia termodinámica del modelo. La verificación del residual de las ecuaciones implementadas no equivale a demostrar el cierre exacto de una primera ley completa para un sistema abierto con adsorción.

#### 2.3.3. Pared metálica

La pared metálica del tanque se representa mediante un modelo de capacidad térmica concentrada:

```math
m_wc_w\frac{dT_w}{dt}
=
\dot{Q}_{sw}
+
\dot{Q}_{gw}
-
\dot{Q}_{ext}
```

Los flujos térmicos provenientes de ambas fases corresponden a:

```math
\dot{Q}_{sw}
=
A_ih_{sw}
[T_s(R_T,t)-T_w]
```

```math
\dot{Q}_{gw}
=
A_ih_{gw}
[T_g(R_T,t)-T_w]
```

La transferencia de calor desde la pared hacia el medio externo se determina considerando una resistencia conductiva de media pared y una resistencia convectiva externa:

```math
\dot{Q}_{ext}
=
\frac{A_o(T_w-T_{ext})}
{\frac{e}{2k_w}+\frac{1}{U}}
```

Se conserva la hipótesis de temperatura uniforme en la pared metálica, por lo que no se resuelven explícitamente los gradientes térmicos dentro de esta.

### 2.4. Relaciones constitutivas de transferencia térmica

#### 2.4.1. Intercambio interfacial gas–sólido

El intercambio térmico $`Q_{gs}`$ se define en el balance de energía del sólido y aparece con signo opuesto en el balance gaseoso.

El coeficiente volumétrico de transferencia de calor corresponde a:

```math
H_{gs}=F_Hh_{gs,eff}a_{gs}
```

donde:

- $`h_{gs,eff}`$ corresponde al coeficiente efectivo de transferencia térmica interfacial.
- $`a_{gs}`$ corresponde al área interfacial específica definida en la sección 1.2.1.
- $`F_H`$ corresponde a un factor de sensibilidad, cuyo valor predeterminado es 1.

Para el carbón activado AX-21:

```math
H_{gs}=1530F_Hh_{gs,eff}
```

Los números adimensionales utilizados para calcular el coeficiente interfacial corresponden a:

```math
Re_p
=
\frac{|\dot{m}_{in}|d_p}
{\mu_gA_c}
```

```math
Pr
=
\frac{c_{p,g}\mu_g}{k_g}
```

donde:

```math
A_c=\pi R_T^2
```

Se utiliza el flujo másico superficial de alimentación $`|\dot{m}_{in}|/A_c`$ para definir el número de Reynolds característico. Por consiguiente, los coeficientes interfaciales calculados mediante estas correlaciones no dependen directamente de la velocidad radial local.

##### 2.4.1.1. Correlación de Gunn (1978)

La correlación de Gunn incorpora explícitamente la influencia de la porosidad del lecho:

```math
\begin{aligned}
Nu_p={}&
(7-10\varepsilon_b+5\varepsilon_b^2)
(1+0.7Re_p^{0.2}Pr^{1/3})
\\
&+
(1.33-2.4\varepsilon_b+1.2\varepsilon_b^2)
Re_p^{0.7}Pr^{1/3}
\end{aligned}
```

El coeficiente interfacial se calcula mediante:

```math
h_{gs}=\frac{Nu_pk_g}{d_p}
```

En ausencia de flujo:

```math
Nu_{p,0}
=
7-10\varepsilon_b+5\varepsilon_b^2
```

Esta correlación permite representar la transferencia de calor interfacial a bajos números de Reynolds y diferentes porosidades del lecho.

Su utilización resulta particularmente relevante para el sistema estudiado debido al reducido número de Reynolds asociado a las condiciones de alimentación.

Referencia: Gunn (1978).

##### 2.4.1.2. Correlación de Wakao et al. (1979)

Como alternativa, se incorpora la correlación:

```math
Nu_p=2+1.1Re_p^{0.6}Pr^{1/3}
```

```math
h_{gs}=\frac{Nu_pk_g}{d_p}
```

A diferencia de Gunn, esta correlación no incorpora explícitamente la porosidad del lecho.

El intervalo experimental original corresponde aproximadamente a:

```math
15\leq Re_p\leq8500
```

Debido a que el sistema estudiado presenta números de Reynolds inferiores a este intervalo, su utilización constituye una extrapolación y se considera principalmente como un análisis de sensibilidad.

Referencia: Wakao et al. (1979).

##### 2.4.1.3. Adaptación de la formulación interfacial de Nuske et al. (2015)

Esta configuración incorpora la influencia de las conductividades térmicas de ambas fases sobre el intercambio interfacial.

La conductividad térmica media armónica se determina mediante:

```math
k_{gs,h}
=
\frac{2k_gk_s}{k_g+k_s}
```

El coeficiente de transferencia térmica interfacial se calcula mediante:

```math
h_{gs}
=
f_e
\frac{Nu_pk_{gs,h}}{L_{ch}}
```

En el modelo desarrollado se considera:

```math
f_e=0.5
```

```math
L_{ch}=d_p
```

El número de Nusselt se obtiene mediante la correlación de Wakao:

```math
Nu_p=2+1.1Re_p^{0.6}Pr^{1/3}
```

Esta formulación constituye una adaptación de los conceptos de transferencia térmica interfacial presentados por Nuske et al. (2015), combinados con la correlación de Wakao et al. (1979).

El factor empírico $`f_e`$ no ha sido calibrado específicamente para el carbón activado AX-21. Por consiguiente, esta configuración se utiliza como una alternativa de modelación cuya capacidad predictiva debe evaluarse experimentalmente.

Para AX-21, con $`F_H=1`$ y sin resistencia intraparticular, los valores calculados son:

| Magnitud | Gunn | Wakao | Adaptación Nuske |
|---|---:|---:|---:|
| Reynolds | 0.7544 | 0.7544 | 0.7544 |
| Prandtl | 0.6137 | 0.6137 | 0.6137 |
| Nusselt | 5.4647 | 2.7893 | 2.7893 |
| $`h_{gs}`$ [W/(m² K)] | 562.86 | 287.30 | 217.84 |
| $`H_{gs}`$ [W/(m³ K)] | 861175 | 439571 | 333290 |

La adaptación de Nuske hereda la extrapolación de la correlación de Wakao al régimen de Reynolds considerado. Los coeficientes no se ajustaron a las curvas de referencia en este estudio.

#### 2.4.2. Resistencia térmica intraparticular

La configuración base supone que la temperatura de cada partícula puede representarse mediante una única temperatura local del adsorbente.

Para evaluar la influencia de la resistencia térmica interna de las partículas, se incorpora una aproximación basada en resistencias térmicas en serie.

La resistencia externa corresponde a:

```math
R_{conv}=\frac{1}{h_{gs}}
```

La resistencia térmica interna equivalente se calcula mediante:

```math
R_{int}=\frac{d_p}{10k_p}
```

Esta expresión puede obtenerse analíticamente considerando una esfera con generación volumétrica uniforme de calor y conducción estacionaria, relacionando su temperatura promedio con su temperatura superficial.

El coeficiente efectivo de transferencia de calor queda definido mediante:

```math
h_{gs,eff}
=
\left(
\frac{1}{h_{gs}}
+
\frac{d_p}{10k_p}
\right)^{-1}
```

En ausencia de resistencia intraparticular:

```math
h_{gs,eff}=h_{gs}
```

En la implementación se considera:

```math
k_p=k_s
```

Adicionalmente, el número de Biot se utiliza para evaluar la importancia relativa de la resistencia térmica interna:

```math
Bi_p=\frac{h_{gs}d_p}{6k_p}
```

Esta formulación no resuelve explícitamente los gradientes de temperatura dentro de las partículas, sino que representa su influencia mediante una resistencia térmica equivalente.

Su combinación con la formulación de Nuske debe interpretarse como un análisis de sensibilidad, debido a la posibilidad de contabilizar parcialmente dos veces la influencia de la conducción térmica del sólido.

#### 2.4.3. Conductividad efectiva

Se incorporan dos configuraciones seleccionables para representar la conductividad térmica efectiva del lecho poroso.

##### 2.4.3.1. Modelo paralelo

La configuración original considera una ponderación volumétrica de las conductividades térmicas:

```math
k_{eff}^{par}
=
(1-\varepsilon_b)k_s
+
\varepsilon_bk_g
```

Para la formulación LTNE, las conductividades individuales corresponden a:

```math
k_{s,eff}^{par}
=
(1-\varepsilon_b)k_s
```

```math
k_{g,eff}^{par}
=
\varepsilon_bk_g
```

Para el carbón activado AX-21:

```math
k_{eff}^{par}
=
0.51(0.646)+0.49(0.206)
```

```math
k_{eff}^{par}
=
0.4304\;\mathrm{W/(m\,K)}
```

Esta aproximación supone trayectorias térmicas paralelas y no representa explícitamente la geometría de contacto entre partículas.

Referencia: Conradie et al. (2026).

##### 2.4.3.2. Modelo de Zehner–Schlünder

Como alternativa, se incorpora el modelo de Zehner–Schlünder (1970), basado en una representación geométrica equivalente del lecho empacado.

Se definen los siguientes parámetros auxiliares:

```math
\kappa=\frac{k_s}{k_g}
```

```math
B
=
1.25
\left(
\frac{1-\varepsilon_b}{\varepsilon_b}
\right)^{10/9}
```

```math
D=1-\frac{B}{\kappa}
```

La contribución conductiva de la celda equivalente se calcula mediante:

```math
\lambda_c
=
\frac{2}{D}
\left[
\frac{(1-1/\kappa)B}{D^2}
\ln\left(\frac{\kappa}{B}\right)
-
\frac{B-1}{D}
-
\frac{B+1}{2}
\right]
```

La conductividad térmica efectiva corresponde a:

```math
k_{eff}^{ZS}
=
k_g
\left[
1-\sqrt{1-\varepsilon_b}
+
\sqrt{1-\varepsilon_b}\lambda_c
\right]
```

Para el carbón activado AX-21 se obtiene:

```math
k_{eff}^{ZS}
=
0.36694\;\mathrm{W/(m\,K)}
```

La disminución respecto al modelo paralelo corresponde aproximadamente a:

```math
\frac{k_{eff}^{par}-k_{eff}^{ZS}}
{k_{eff}^{par}}
\times100
=
14.74\%
```

Debido a que esta correlación proporciona una conductividad térmica efectiva global del lecho, se introduce una adaptación para su utilización en el modelo LTNE.

Se define el factor:

```math
F_k=
\frac{k_{eff}^{ZS}}{k_{eff}^{par}}
```

Las conductividades térmicas individuales corresponden a:

```math
k_{s,eff}^{ZS}
=
F_k(1-\varepsilon_b)k_s
```

```math
k_{g,eff}^{ZS}
=
F_k\varepsilon_bk_g
```

De esta manera:

```math
k_{s,eff}^{ZS}
+
k_{g,eff}^{ZS}
=
k_{eff}^{ZS}
```

La distribución proporcional de la conductividad entre las fases constituye una adaptación desarrollada en el presente proyecto y no una formulación LTNE original de Zehner–Schlünder.

Se considera conducción en un lecho estancado, sin incorporar explícitamente radiación térmica ni dispersión térmica dependiente de la velocidad.

Referencia: Zehner y Schlünder (1970).

| Conductividad [W/(m K)] | Paralelo | Zehner–Schlünder |
|---|---:|---:|
| Sólido efectivo | 0.329460 | 0.280886 |
| Gas efectivo | 0.100940 | 0.086058 |
| Total | 0.430400 | 0.366944 |

#### 2.4.4. Transferencia térmica lecho–pared

La distribución del intercambio térmico entre las fases y la pared se establece mediante los factores:

```math
w_s
=
\frac{k_{s,eff}}
{k_{s,eff}+k_{g,eff}}
```

```math
w_g
=
\frac{k_{g,eff}}
{k_{s,eff}+k_{g,eff}}
```

Se consideran tres configuraciones alternativas.

##### 2.4.4.1. Configuración original

Los coeficientes de transferencia térmica hacia la pared corresponden a:

```math
h_{sw}
=
w_s\frac{2k_w}{e}
```

```math
h_{gw}
=
w_g\frac{2k_w}{e}
```

Esta formulación distribuye la conductancia térmica de media pared proporcionalmente entre las fases gaseosa y sólida.

No se considera una resistencia térmica adicional de contacto entre el lecho y la pared.

##### 2.4.4.2. Resistencia térmica de contacto

Se incorporan coeficientes aparentes de transferencia térmica entre ambas fases y la pared:

```math
h_{s,c}
=
F_s\frac{k_{s,eff}}{d_p}
```

```math
h_{g,c}
=
F_g\frac{k_{g,eff}}{d_p}
```

donde $`F_s`$ y $`F_g`$ corresponden a factores independientes de sensibilidad, fijados en 1 en el estudio factorial.

Los coeficientes efectivos se calculan mediante resistencias térmicas en serie:

```math
h_{sw}
=
\left(
\frac{1}{h_{s,c}}
+
\frac{e}{2k_ww_s}
\right)^{-1}
```

```math
h_{gw}
=
\left(
\frac{1}{h_{g,c}}
+
\frac{e}{2k_ww_g}
\right)^{-1}
```

Esta configuración permite representar una resistencia térmica adicional entre el lecho poroso y la superficie metálica.

Los coeficientes de contacto constituyen una aproximación del presente proyecto y no han sido determinados experimentalmente para el sistema estudiado.

##### 2.4.4.3. Formulación basada en Yagi–Kunii

Se incorpora una adaptación de la formulación de Yagi y Kunii (1960), considerando la influencia de la geometría del lecho y del flujo de hidrógeno sobre la transferencia térmica hacia la pared.

Se define la relación geométrica:

```math
N_w=\frac{2R_T}{d_p}
```

El factor asociado a la transferencia térmica estática corresponde a:

```math
C_w=1.3+\frac{5}{N_w}
```

Las contribuciones conductivas correspondientes a ambas fases se calculan mediante:

```math
h_{s,static}
=
C_w\frac{k_{s,eff}}{d_p}
```

```math
h_{g,static}
=
C_w\frac{k_{g,eff}}{d_p}
```

La contribución dependiente del flujo se determina mediante:

```math
Nu_w^*
=
0.3Pr^{1/3}Re_p^{0.75}
```

```math
Nu_m
=
0.054PrRe_p
```

```math
Nu_{flow}
=
\frac{Nu_w^*Nu_m}
{Nu_w^*+Nu_m}
```

```math
h_{flow}
=
\frac{Nu_{flow}k_g}{d_p}
```

En ausencia de flujo:

```math
h_{flow}=0
```

Para adaptar esta formulación al modelo LTNE, la contribución dependiente del flujo se asigna exclusivamente a la fase gaseosa:

```math
h_{s,c}=h_{s,static}
```

```math
h_{g,c}=h_{g,static}+h_{flow}
```

Posteriormente, estos coeficientes se combinan con la resistencia conductiva de media pared mediante las expresiones presentadas en la sección anterior.

La separación de las contribuciones térmicas entre las fases constituye una adaptación propia del modelo desarrollado. Los coeficientes se calculan con las propiedades y el flujo de alimentación característicos, no con una velocidad radial local. Su aplicación al AX-21 en este régimen de flujo no ha sido validada independientemente.

Referencia: Yagi y Kunii (1960).

### 2.5. Ecuación de estado y cierre de presión

#### 2.5.1. Ecuaciones de estado del hidrógeno

##### 2.5.1.1. Gas ideal

La formulación de referencia considera la ecuación de estado de gas ideal:

```math
P=\frac{\rho_gRT_g}{M_{H_2}}
```

Por consiguiente:

```math
\rho_g
=
\frac{PM_{H_2}}{RT_g}
```

Esta aproximación desprecia las desviaciones del comportamiento ideal asociadas a las interacciones intermoleculares del hidrógeno.

##### 2.5.1.2. Gas real

Para representar las desviaciones respecto al comportamiento ideal, se incorpora el factor de compresibilidad $`Z`$:

```math
P
=
Z\frac{\rho_gRT_g}{M_{H_2}}
```

```math
\rho_g
=
\frac{PM_{H_2}}{ZRT_g}
```

El factor de compresibilidad se calcula mediante la correlación de Lemmon et al. (2008):

```math
Z
=
1+
\sum_{i=1}^{9}
a_i
\left(\frac{100}{T_g}\right)^{b_i}
\left(\frac{P}{10^6}\right)^{c_i}
```

La presión se expresa en Pa y la temperatura en K. Según Lemmon et al. (2008), la correlación reproduce la densidad de la ecuación de referencia con discrepancias inferiores al 0.01% entre 220 y 1000 K y hasta 70 MPa. El intervalo de operación de AX-21 está incluido en dicho dominio. Este porcentaje se refiere a la concordancia entre ecuaciones de estado, no al error experimental del tanque.

Los coeficientes implementados corresponden a:

| $`i`$ | $`a_i`$ | $`b_i`$ | $`c_i`$ |
|---|---:|---:|---:|
| 1 | 0.05888460 | 1.325 | 1.0 |
| 2 | -0.06136111 | 1.87 | 1.0 |
| 3 | -0.002650473 | 2.5 | 2.0 |
| 4 | 0.002731125 | 2.8 | 2.0 |
| 5 | 0.001802374 | 2.938 | 2.42 |
| 6 | -0.001150707 | 3.14 | 2.63 |
| 7 | 0.00009588528 | 3.37 | 3.0 |
| 8 | -0.0000001109040 | 3.75 | 4.0 |
| 9 | 0.0000000001264403 | 4.0 | 5.0 |

Esta configuración permite evaluar la influencia de la no idealidad del hidrógeno sobre la densidad y la evolución de la presión.

Sin embargo, las capacidades caloríficas permanecen constantes y la isoterma continúa utilizando presión en lugar de fugacidad.

Por consiguiente, esta modificación corresponde a una corrección de la ecuación de estado y no a una reformulación termodinámica completa del sistema.

Referencia: Lemmon et al. (2008).

En la configuración de ejemplo con gas real, energía original, Zehner–Schlünder, Nuske, Yagi–Kunii, cierre local, sin advección ni resistencia intraparticular adicional, y 571 nodos, se obtiene un factor de compresibilidad inicial de 1.000201 y un intervalo final radial de 1.055862 a 1.057601. Estos resultados justifican cuantificar el efecto de la corrección de densidad en el rango de presiones estudiado.

#### 2.5.2. Cierre de presión

##### 2.5.2.1. Cierre original

La configuración original calcula la variación temporal de la presión mediante la densidad y la temperatura promedio del gas:

```math
\frac{dP}{dt}
=
\frac{R}{M_{H_2}}
\left(
\overline{T_g}
\frac{d\overline{\rho_g}}{dt}
+
\overline{\rho_g}
\frac{d\overline{T_g}}{dt}
\right)
```

Esta aproximación utiliza propiedades promedio y no considera explícitamente la influencia de la distribución espacial de temperatura sobre el cálculo de la densidad promedio. En general,

```math
\overline{\left(\frac{1}{T_g}\right)}\neq\frac{1}{\overline{T_g}},
```

por lo que la densidad obtenida de la temperatura media no coincide necesariamente con el promedio de las densidades locales. Esta diferencia motiva la modificación del cierre de presión.

##### 2.5.2.2. Cierre local

Para gas ideal, con el objetivo de mejorar la consistencia entre el balance global de masa y la ecuación de estado local, se considera:

```math
\overline{\rho_g}
=
\frac{PM_{H_2}}{R}
\overline{\left(\frac{1}{T_g}\right)}
```

Derivando respecto al tiempo y despejando la variación de presión:

```math
\frac{dP}{dt}
=
\frac{
\frac{R}{M_{H_2}}
\frac{d\overline{\rho_g}}{dt}
+
P
\overline{
\left(
\frac{1}{T_g^2}
\frac{\partial T_g}{\partial t}
\right)}
}{
\overline{\left(\frac{1}{T_g}\right)}
}
```

Esta formulación mantiene la hipótesis de presión espacialmente uniforme, pero incorpora explícitamente la distribución radial de temperatura.

Para la ecuación de estado de gas real, el cierre se generaliza mediante:

```math
\frac{dP}{dt}
=
\frac{
\frac{d\overline{\rho_g}}{dt}
-
\overline{
\left(
\frac{\partial\rho_g}{\partial T_g}
\frac{\partial T_g}{\partial t}
\right)}
}{
\overline{
\left(
\frac{\partial\rho_g}{\partial P}
\right)}
}
```

Las derivadas de la densidad corresponden a:

```math
\frac{\partial\rho_g}{\partial P}
=
\frac{M_{H_2}}{RT_gZ}
-
\frac{\rho_g}{Z}
\frac{\partial Z}{\partial P}
```

```math
\frac{\partial\rho_g}{\partial T_g}
=
-\rho_g
\left(
\frac{1}{T_g}
+
\frac{1}{Z}
\frac{\partial Z}{\partial T_g}
\right)
```

El cierre local constituye una modificación desarrollada en el presente proyecto mediante la diferenciación de la ecuación de estado y la conservación global de masa.

Para explicitar las derivadas utilizadas en la ecuación de estado real, se definen $`x_P=P/(10^6\ \mathrm{Pa})`$ y $`x_T=(100\ \mathrm{K})/T_g`$. A partir de la correlación de Lemmon:

```math
\frac{\partial Z}{\partial P}=
\sum_{i=1}^{9}
\frac{a_ic_i}{10^6\ \mathrm{Pa}}
x_T^{b_i}x_P^{c_i-1},
```

```math
\frac{\partial Z}{\partial T_g}=
-\frac{1}{T_g}\sum_{i=1}^{9}
a_i b_i x_T^{b_i}x_P^{c_i}.
```

La densidad local se impone mediante la restricción algebraica $`P-Z\rho_gRT_g/M_{H_2}=0`$ (con $`Z=1`$ en gas ideal). El cierre local conserva la presión uniforme y no introduce un gradiente de presión ni un balance de cantidad de movimiento.

### 2.6. Transporte advectivo radial

Para representar la redistribución interna del hidrógeno gaseoso, se incorpora una formulación de transporte advectivo basada en la conservación local de masa.

```math
\begin{aligned}
\varepsilon_b \frac{\partial\rho_g}{\partial t} + \frac{1}{r} \frac{\partial(rJ_r)}{\partial r} &= \frac{\dot{m}_{in}}{V} \\
&\quad - \frac{m_{s,m}}{V} M_{H_2} \frac{\partial n_a}{\partial t}
\end{aligned}
```

donde $`J_r`$ representa el flujo másico radial superficial.

Para la ecuación de estado de gas ideal:

```math
\frac{\partial\rho_g}{\partial t}
=
\rho_g
\left(
\frac{1}{P}
\frac{dP}{dt}
-
\frac{1}{T_g}
\frac{\partial T_g}{\partial t}
\right)
```

Se define el término neto de redistribución de masa:

```math
S_{net}
=
\frac{\dot{m}_{in}}{V}
-
\frac{m_{s,m}}{V}
M_{H_2}
\frac{\partial n_a}{\partial t}
-
\varepsilon_b
\frac{\partial\rho_g}{\partial t}
```

Integrando la ecuación de continuidad radial:

```math
J_r(r,t)
=
\frac{1}{r}
\int_0^r
S_{net}(r',t)r'\,dr'
```

La velocidad superficial radial se determina mediante:

```math
v_r=\frac{J_r}{\rho_g}
```

El transporte advectivo de energía se incorpora al balance energético de la fase gaseosa mediante:

```math
Q_{adv}
=
-c_{p,g}J_r
\frac{\partial T_g}{\partial r}
```

En el centro del tanque se considera:

```math
J_r(0,t)=0
```

La condición física de impermeabilidad de la pared requiere:

```math
J_r(R_T,t)=0
```

La impermeabilidad se verifica mediante el flujo residual en la pared; no se impone una segunda condición independiente al integrar la continuidad desde el centro.

La velocidad es una reconstrucción cinemática de la redistribución de masa, con alimentación volumétrica uniforme. No se resuelve una ecuación de conservación de cantidad de movimiento ni una relación de Darcy o Ergun, por lo que no constituye una predicción hidrodinámica independiente del flujo real. El término $`Q_{adv}`$ se incorpora en forma no conservativa de la ecuación de temperatura; su integral espacial no representa una fuente externa de energía. No se modela el transporte axial.

La implementación actual requiere el cierre local de presión y se encuentra disponible únicamente para la ecuación de estado de gas ideal.

### 2.7. Condiciones iniciales y de borde

Inicialmente, ambas fases y la pared metálica se encuentran a una temperatura uniforme:

```math
T_s(r,0)=T_g(r,0)=T_w(0)=T_0
```

```math
P(0)=P_0
```

La densidad inicial se determina mediante la ecuación de estado seleccionada:

```math
\rho_g(r,0)
=
\frac{P_0M_{H_2}}
{Z(P_0,T_0)RT_0}
```

Para gas ideal se considera $`Z=1`$.

La cantidad inicial de hidrógeno adsorbido se determina mediante la isoterma MDA:

```math
n_a(r,0)=n_{MDA}(P_0,T_0)
```

En el centro del tanque se aplica una condición de simetría térmica:

```math
\left.
\frac{\partial T_s}{\partial r}
\right|_{r=0}=0
```

```math
\left.
\frac{\partial T_g}{\partial r}
\right|_{r=0}=0
```

En la superficie interna del tanque se aplican condiciones de borde de tipo Robin:

```math
-k_{s,eff}
\left.
\frac{\partial T_s}{\partial r}
\right|_{r=R_T}
=
h_{sw}[T_s(R_T,t)-T_w]
```

```math
-k_{g,eff}
\left.
\frac{\partial T_g}{\partial r}
\right|_{r=R_T}
=
h_{gw}[T_g(R_T,t)-T_w]
```

Estas condiciones permiten representar la transferencia de calor desde ambas fases hacia la pared metálica.
## 2.8. Esquema del modelo fisico 

## 2.8. Esquema del modelo físico

La Figura 1 presenta una representación conceptual de los principales mecanismos físicos considerados en el modelo de almacenamiento de hidrógeno mediante adsorción, bajo una formulación de no equilibrio térmico local (LTNE).

![Esquema del modelo físico LTNE](esquema_LTNE_H2.webp)

**Figura 1.** Representación esquemática de los mecanismos de transferencia de masa y energía durante el proceso de carga del tanque de almacenamiento de hidrógeno.

El esquema distingue los cuatro componentes del sistema: fase gaseosa, fase sólida, pared metálica y medio externo de refrigeración. Las flechas azules representan los mecanismos asociados a la transferencia y redistribución de masa, mientras que las flechas rojas representan los mecanismos de transferencia térmica.

- **Transferencia de masa:** alimentación de hidrógeno, acumulación en la fase gaseosa y adsorción sobre el material poroso.

- **Transferencia de energía:** conducción térmica radial independiente en ambas fases, generación de calor por adsorción en el sólido, intercambio térmico bidireccional gas–sólido, aporte energético asociado a la alimentación y transferencia de calor desde ambas fases hacia la pared metálica y entre esta y el medio externo.

- **Movimiento del fluido:** redistribución radial del hidrógeno gaseoso, representada mediante el flujo másico superficial $`J_r`$ y la velocidad superficial $`v_r`$, reconstruidos a partir de la ecuación de continuidad cuando se activa la opción de advección, sin resolver explícitamente un balance de cantidad de movimiento.

- **Mecanismos opcionales:** trabajo de presión y transporte advectivo radial, incorporados en el balance energético de la fase gaseosa según la configuración seleccionada. Estos mecanismos se identifican mediante el recuadro de líneas discontinuas de color morado.

La separación de las fases gaseosa y sólida representa la independencia de sus balances energéticos y no una separación física dentro del tanque. Asimismo, la alimentación de hidrógeno se representa esquemáticamente mediante una flecha de entrada, aunque matemáticamente se considera distribuida uniformemente en el volumen del lecho.

**Fuente:** Elaboración propia a partir del modelo de Conradie et al. (2026) y de las modificaciones implementadas en el presente proyecto.

**Declaración de uso de inteligencia artificial:** El esquema fue generado mediante ChatGPT (OpenAI), a partir de la descripción física, las ecuaciones y los supuestos del modelo desarrollado.
## 3. Métodos numéricos

### 3.1. Código de referencia y estrategia de solución

El punto de partida es el código `HydrogenAdsorption.jl` de Kieran Conradie, versión 0.1.0, asociado al trabajo de Conradie, Blanco y Huerta (2026). Se conservó una copia original separada (`HydrogenAdsorption.jl-main`) y se desarrolló la extensión en `HydrogenAdsorption_LTNE`. La fuente académica del modelo es https://doi.org/10.2139/ssrn.6214568. El código original sin modificar se referencia mediante el repositorio de Kieran Conradie: [HydrogenAdsorption.jl](https://github.com/Kieraan/HydrogenAdsorption.jl).

El planteamiento de referencia utiliza un campo térmico radial común (LTE), un balance global de masa, relaciones de equilibrio de adsorción, una ecuación de estado y una ecuación de energía de pared concentrada. La formulación publicada es diferencial-algebraica. En la extensión desarrollada se conserva la estrategia de semidiscretización espacial y resolución acoplada en el tiempo; se incorporan dos campos térmicos y relaciones constitutivas seleccionables. La tabla siguiente distingue la estrategia matemática de referencia de la implementación LTNE inspeccionada; no se dispuso de una copia íntegra del código original durante la revisión para certificar sus opciones exactas de integración, tolerancias o cuadratura.

| Ecuación o relación | Modelo de referencia LTE | Implementación LTNE |
|---|---|---|
| Energía del lecho | Una temperatura radial; semidiscretización del balance de conducción y fuentes | Dos operadores de conducción y dos residuos energéticos por nodo interior |
| Equilibrio de adsorción | Isoterma evaluada con la temperatura común | Restricción algebraica evaluada con $`T_s`$; tasa por derivación analítica |
| Balance global de masa | Evolución de la densidad media con alimentación y adsorción | Ecuación diferencial global con promedio cilíndrico de la tasa de adsorción |
| Ecuación de estado y presión | Presión uniforme y densidades relacionadas con el campo térmico | Restricciones de densidad local y cierres alternativos de presión |
| Pared | Balance energético concentrado acoplado al lecho | Una ecuación diferencial con los flujos de ambas fases |
| Bordes | Simetría central e intercambio térmico con la pared | Restricciones algebraicas independientes para cada fase |
| Transporte advectivo radial | No resuelto como un campo hidrodinámico independiente | Reconstrucción por continuidad y esquema upwind opcional |

### 3.2. Método de líneas y discretización espacial

Se aplica el método de líneas: el espacio se discretiza mediante diferencias finitas y las derivadas temporales permanecen continuas hasta la integración mediante IDA.

Para un espaciado solicitado $`\Delta r_{\mathrm{req}}`$, la función `radial_grid` determina el número de nodos y reajusta el paso para incluir exactamente ambos extremos:

```math
\begin{aligned}
N&=\left\lfloor\frac{R_T}{\Delta r_{\mathrm{req}}}\right\rfloor+1,\\
\Delta r&=\frac{R_T}{N-1},\\
r_i&=(i-1)\Delta r,\quad i=1,\ldots,N.
\end{aligned}
```

Para cada fase $`j\in\{s,g\}`$, con conductividad efectiva constante, el operador radial es

```math
\mathcal L_j T_j=k_{j,eff}\left(\frac{\partial^2 T_j}{\partial r^2}
+\frac{1}{r}\frac{\partial T_j}{\partial r}\right).
```

En los nodos interiores ($`i=2,\ldots,N-1`$) se utilizan diferencias centrales de segundo orden:

```math
\begin{aligned}
\left.\frac{\partial T_j}{\partial r}\right|_i &\approx\frac{T_{j,i+1}-T_{j,i-1}}{2\Delta r}, \\
\left.\frac{\partial^2 T_j}{\partial r^2}\right|_i &\approx\frac{T_{j,i-1}-2T_{j,i}+T_{j,i+1}}{\Delta r^2}.
\end{aligned}
```

Por consiguiente,

```math
(\mathcal L_j T_j)_i\approx
a_{j,i}T_{j,i-1}+b_j T_{j,i}+c_{j,i}T_{j,i+1},
```

```math
\begin{aligned}
a_{j,i}&=\frac{k_{j,eff}}{\Delta r^2}-\frac{k_{j,eff}}{2r_i\Delta r}, \\
b_j&=-\frac{2k_{j,eff}}{\Delta r^2}, \\
c_{j,i}&=\frac{k_{j,eff}}{\Delta r^2}+\frac{k_{j,eff}}{2r_i\Delta r}.
\end{aligned}
```

En `src/coefficient_matrix.jl` se construyen matrices dispersas tridiagonales $`\mathbf A_s`$ y $`\mathbf A_g`$, con filas de conducción nulas en los extremos. La evaluación implementada utiliza la forma equivalente

```math
Q_{\mathrm{cond},j,i}=
a_{j,i}(T_{j,i-1}-T_{j,i})+c_{j,i}(T_{j,i+1}-T_{j,i}),
```

que evita restar directamente grandes contribuciones proporcionales a las temperaturas absolutas y reduce la cancelación numérica para perfiles casi uniformes. Este cambio conserva el stencil y su orden formal; no implica cambiar el método de discretización.

### 3.3. Condiciones de borde discretas

El término $`1/r`$ no se evalúa en el centro. En su lugar, se impone la simetría por diferencias unilaterales de segundo orden:

```math
\frac{-3T_{j,1}+4T_{j,2}-T_{j,3}}{2\Delta r}=0.
```

En el último nodo, la condición de Robin se aproxima mediante una diferencia hacia atrás de segundo orden:

```math
-k_{j,eff}\frac{3T_{j,N}-4T_{j,N-1}+T_{j,N-2}}{2\Delta r}
=h_{jw}(T_{j,N}-T_w).
```

Definiendo $`\gamma_j=2\Delta r h_{jw}/k_{j,eff}`$, el residual algebraico utilizado es

```math
(3+\gamma_j)T_{j,N}-4T_{j,N-1}+T_{j,N-2}-\gamma_jT_w=0.
```

Se sustituyen las cuatro ecuaciones de energía de los extremos por estas condiciones algebraicas (dos por fase). Para evaluar la tasa de adsorción y el cierre de presión, se reconstruyen las derivadas temporales de los extremos diferenciando las restricciones anteriores (coeficientes constantes):

```math
\begin{aligned}
\dot T_{j,1}&=\frac{4\dot T_{j,2}-\dot T_{j,3}}{3}, \\
\dot T_{j,N}&= \frac{4\dot T_{j,N-1}-\dot T_{j,N-2}+\gamma_j\dot T_w}{3+\gamma_j}.
\end{aligned}
```

Esta operación, implementada en `apply_rate_boundaries!`, evita emplear como independientes las derivadas de temperaturas clasificadas como algebraicas.

### 3.4. Integración espacial de promedios

Los promedios volumétricos necesarios en la conservación de masa y en el cierre de presión se calculan mediante la regla compuesta del trapecio aplicada al integrando cilíndrico $`r f(r)`$:

```math
\overline f \approx \frac{2}{R_T^2}
\sum_{i=1}^{N-1}\frac{r_i f_i+r_{i+1}f_{i+1}}{2}(r_{i+1}-r_i).
```

Esta cuadratura, implementada en `cylindrical_average`, se aplica a la cantidad adsorbida, su tasa temporal, la temperatura, la densidad y las expresiones requeridas por el cierre local. Su error formal es de segundo orden para integrandos suficientemente regulares.

### 3.5. Vector de estado y residuos DAE

Después de discretizar el espacio, se obtiene un sistema diferencial-algebraico no lineal:

```math
\mathbf F(t,\mathbf u,\dot{\mathbf u};\boldsymbol\theta)=\mathbf 0.
```

El vector de estado sigue el orden del código:

```math
\mathbf u=
[\mathbf T_s,\mathbf T_g,\mathbf n_a,\overline{\rho_g},P,\boldsymbol\rho_g,T_w]^\mathsf T.
```

Los cuatro campos radiales contienen $`N`$ componentes. En los nodos interiores se definen los residuos energéticos:

```math
F_{s,i}=\dot T_{s,i}-\frac{Q_{\mathrm{cond},s,i}+Q_{\mathrm{ads},i}-Q_{gs,i}}{C_{s,i}},
```

```math
F_{g,i}=\dot T_{g,i}-\frac{Q_{\mathrm{cond},g,i}+Q_{gs,i}+Q_{\mathrm{in},i}+Q_{P,i}+Q_{\mathrm{adv},i}}{C_{g,i}}.
```

El equilibrio de adsorción y la ecuación de estado se incorporan como restricciones algebraicas en todos los nodos:

```math
\begin{aligned}
F_{a,i}&=n_{a,i}-n_{\mathrm{MDA}}(P,T_{s,i}), \\
F_{\rho,i}&=P-Z_i\rho_{g,i}RT_{g,i}/M_{H_2}.
\end{aligned}
```

La ecuación de densidad puede escribirse equivalentemente como $`\rho_{g,i}-\rho_{\mathrm{EOS}}(P,T_{g,i})=0`$; ambas expresiones imponen el mismo estado físico, aunque el escalamiento del residual puede afectar el comportamiento numérico.

Los residuos globales son

```math
\begin{aligned}
F_m&=\dot{\overline{\rho_g}}-f_m(\mathbf u,\dot{\mathbf u}),\\
F_P&=\dot P-f_P(\mathbf u,\dot{\mathbf u}),\\
F_w&=\dot T_w-f_w(\mathbf u),
\end{aligned}
```

donde $`f_m`$, $`f_P`$ y $`f_w`$ son los lados derechos de los balances de masa, cierre de presión y energía de pared definidos en las secciones 2.2, 2.5 y 2.3.3. Las derivadas analíticas de la isoterma evitan aproximar $`\dot n_a`$ por diferencias entre instantes guardados. El solver resuelve simultáneamente los residuos, no mediante una secuencia explícita de balances independientes.

| Variable | Diferenciales | Algebraicas |
|---|---:|---:|
| Temperatura sólida | $`N-2`$ | 2 |
| Temperatura gaseosa | $`N-2`$ | 2 |
| Adsorción | 0 | $`N`$ |
| Densidad local | 0 | $`N`$ |
| Densidad promedio | 1 | 0 |
| Presión | 1 | 0 |
| Pared | 1 | 0 |
| **Total** | **$`2N-1`$** | **$`2N+4`$** |

Por tanto, el sistema contiene $`4N+3`$ ecuaciones y variables.

| Nodos radiales | Ecuaciones diferenciales | Ecuaciones algebraicas | Total |
|---:|---:|---:|---:|
| 45 | 89 | 94 | 183 |
| 120 | 239 | 244 | 483 |
| 140 | 279 | 284 | 563 |
| 571 | 1141 | 1146 | 2287 |

Las opciones de cierre constitutivo modifican los residuos, pero no agregan estados; el flujo advectivo se reconstruye como variable auxiliar. La máscara `differential_vars` identifica los estados que deben integrarse y los que deben satisfacer restricciones algebraicas.

### 3.6. Condiciones iniciales consistentes

La solución inicial se construye a partir de $`P_0,T_0`$ mediante la isoterma y la ecuación de estado, imponiendo además las condiciones de simetría y Robin. La densidad promedio inicial coincide con la local, al ser uniforme la temperatura.

Las derivadas iniciales se determinan de manera acoplada. Para el caso uniforme, la conducción y el intercambio interfacial son inicialmente nulos y las tasas térmicas interiores pueden escribirse como funciones afines de la tasa de presión:

```math
\begin{aligned}
\dot T_{s,i}(0)&=a_{s,i}\dot P(0)+b_{s,i},\\
\dot T_{g,i}(0)&=a_{g,i}\dot P(0)+b_{g,i}.
\end{aligned}
```

En particular, al definir $`S=(m_s/V)\Delta H_{ads}`$, las ecuaciones interiores del sólido implican

```math
\begin{aligned}
(C_s-Sq_T)\dot T_s&=S q_P\dot P,\\
q_T&=\frac{\partial n_a}{\partial T_s},\\
q_P&=\frac{\partial n_a}{\partial P}.
\end{aligned}
```

Los coeficientes se ajustan en los extremos con las derivadas de las condiciones de borde. Al sustituir las expresiones en el balance de masa y el cierre de presión seleccionado se obtiene la tasa inicial de presión y, posteriormente, las tasas de temperatura, adsorción y densidad. Para gas real se deben utilizar las derivadas de su ecuación de estado, no la relación ideal.

La inicialización se verifica mediante residuos de las ecuaciones y la opción `SciMLBase.CheckInit()` documentada en la copia del programa inspeccionada. El objetivo es comenzar con un par $`(\mathbf u_0,\dot{\mathbf u}_0)`$ consistente, evitando perturbaciones artificiales por condiciones algebraicas incompatibles.

### 3.7. Integración temporal mediante Sundials IDA

El sistema se implementa en Julia con `DAEProblem` de SciMLBase y se integra mediante `IDA(linear_solver=:LapackDense)` del paquete Sundials. IDA emplea fórmulas de diferenciación hacia atrás (BDF) implícitas con tamaño de paso y orden variables, de orden 1 a 5. En cada paso se aproxima

```math
\dot{\mathbf u}_n\approx\frac{1}{h_n}\sum_{\ell=0}^{q}\alpha_{n,\ell}\mathbf u_{n-\ell},
\qquad 1\leq q\leq5,
```

y se resuelve el sistema no lineal resultante

```math
\mathbf F\left(t_n,\mathbf u_n,\frac{1}{h_n}
\sum_{\ell=0}^q\alpha_{n,\ell}\mathbf u_{n-\ell};\boldsymbol\theta\right)=0.
```

IDA utiliza iteraciones tipo Newton y control adaptativo del error. En cada paso, al definir $`\mathbf G(\mathbf u_n)`$ como el residual temporal discretizado, se resuelve:

```math
\begin{aligned}
\mathbf J^{(k)}\Delta\mathbf u^{(k)}&=-\mathbf G(\mathbf u^{(k)}), \\
\mathbf u^{(k+1)}&=\mathbf u^{(k)}+\Delta\mathbf u^{(k)},
\end{aligned}
```

con jacobiano efectivo

```math
\mathbf J=\frac{\partial\mathbf F}{\partial\mathbf u}
+\frac{\alpha_{n,0}}{h_n}\frac{\partial\mathbf F}{\partial\dot{\mathbf u}}.
```

Los pesos del control de error son

```math
W_i=\frac{1}{atol_i+rtol|u_i|}.
```

El solver lineal denso LAPACK resuelve los sistemas linealizados; las matrices espaciales dispersas no implican que la factorización del Jacobiano global sea dispersa. Este aspecto aumenta el costo al refinar la malla.

La formulación LTNE puede presentar rigidez debido a la coexistencia de una relajación térmica gas–sólido rápida y una carga de aproximadamente 1042 s. Para dos capacidades térmicas acopladas, el tiempo característico local de relajación, considerando constantes sus coeficientes y omitiendo las fuentes externas, es

```math
\tau_{gs}=\frac{C_sC_g}{H_{gs}(C_s+C_g)}.
```

El método implícito permite tratar estas escalas temporales sin imponer un paso explícito fijo extremadamente pequeño. No se afirma estabilidad incondicional para todas las configuraciones.

| Parámetro | Valor |
|---|---|
| Solucionador | Sundials IDA |
| Solver lineal | `LapackDense` |
| Tolerancia relativa | $`10^{-8}`$ en las simulaciones de referencia |
| Tolerancia absoluta | $`10^{-10}`$, calculada como `rtol/100` |
| Límite de iteraciones | 100 000 en la copia inspeccionada |
| Intervalo | 0–1042 s para AX-21 |
| Guardado de derivadas | Activado en la versión que incorpora diagnósticos energéticos |

La documentación del algoritmo IDA está disponible en https://sundials.readthedocs.io/en/latest/ida/Mathematics_link.html. Las tolerancias controlan el error estimado de integración, no garantizan por sí solas un error físico ni espacial de la misma magnitud.

### 3.8. Instantes de almacenamiento y resolución del transitorio

El paso interno del integrador es adaptativo y no debe confundirse con los instantes de salida. En el `main.jl` inspeccionado se construye un vector de guardado con 80 instantes logarítmicos entre $`10^{-6}`$ y $`10^{-2}`$ s, incrementos de 0,01 s entre 0,02 y 1 s, de 0,1 s entre 1,1 y 10 s y de 1 s a partir de 11 s hasta el final. Se incluye explícitamente $`t=0`$ y $`t_f`$ y se eliminan duplicados.

La mayor densidad inicial de instantes permite caracterizar el intercambio térmico rápido. Los registros de la ejecución completa indican 1302 instantes guardados y, tras corregir la configuración de almacenamiento, 1302 estados y derivadas. El máximo desequilibrio térmico que se reporta corresponde al máximo entre instantes guardados; no necesariamente al máximo continuo exacto.

### 3.9. Discretización del transporte advectivo radial

El flujo másico radial se reconstruye mediante la regla del trapecio acumulativa:

```math
\begin{aligned}
J_{r,1}&=0,\\
J_{r,i}&=\frac{1}{r_i}\sum_{\ell=1}^{i-1} \frac{\Delta r}{2}(r_\ell S_{\mathrm{net},\ell}+r_{\ell+1}S_{\mathrm{net},\ell+1}).
\end{aligned}
```

La derivada térmica se calcula con un esquema upwind de primer orden, seleccionando el nodo aguas arriba según el signo de $`J_{r,i}`$:

```math
D_{\mathrm{up}}T_{g,i}=
\begin{cases}
(T_{g,i}-T_{g,i-1})/\Delta r,&J_{r,i}\geq0,\\
(T_{g,i+1}-T_{g,i})/\Delta r,&J_{r,i}<0.
\end{cases}
```

```math
Q_{\mathrm{adv},i}=-c_{p,g}J_{r,i}D_{\mathrm{up}}T_{g,i}.
```

Se evalúa únicamente en nodos interiores; en los extremos el balance térmico es reemplazado por restricciones de borde. El residual de impermeabilidad $`J_r(R_T)`$ se utiliza como comprobación de consistencia del balance local y global. Esta aproximación reduce la aparición de oscilaciones propias de una discretización centrada de advección, a costa de difusión numérica de primer orden. No es una formulación conservativa por volúmenes finitos del flujo de entalpía y no predice el momentum. La opción requiere gas ideal y cierre local de presión.

### 3.10. Implementación de las modificaciones físicas

| Modificación | Implementación numérica | Efecto sobre el método |
|---|---|---|
| LTNE | Dos vectores de temperatura, matrices de conducción y residuos energéticos; $`Q_{gs}`$ con signos opuestos | Aumenta el número de estados y puede aumentar la rigidez |
| Gunn / Wakao / Nuske | Cálculo algebraico de $`H_{gs}`$ y sustitución en los residuos | Cambia la escala de relajación, no el stencil |
| Zehner–Schlünder | Cálculo de $`k_{eff}`$, reparto proporcional entre fases y reconstrucción de las matrices | Cambia los coeficientes del operador espacial |
| Resistencia intraparticular | Sustitución algebraica de $`h_{gs}`$ por $`h_{gs,eff}`$ | No se añade una malla interna de partículas |
| Trabajo de presión | Inclusión de $`\varepsilon_b\dot P`$ y selección de capacidad térmica basada en $`c_p`$ | Acopla explícitamente derivadas de presión y temperatura |
| Contacto lecho-pared / Yagi–Kunii | Recalcular $`h_{sw}`$, $`h_{gw}`$ y $`\gamma_j`$ | Modifica residuos y derivadas de Robin |
| Cierre local de presión | Cuadratura de derivadas de densidad y temperatura | Reduce la inconsistencia entre densidad media y local |
| Gas real | Evaluar $`Z(P,T_g)`$ y sus derivadas analíticas en el cierre local | Aumenta no linealidad y costo; no agrega estados |
| Advección radial | Integración acumulativa de continuidad y diferencias upwind | Introduce un stencil advectivo de primer orden |

Para el trabajo de presión, el término $`\varepsilon_b\dot P`$ se evalúa directamente a partir del vector de derivadas que utiliza IDA. La tasa de adsorción se calcula analíticamente en cada nodo mediante la regla de la cadena de la sección 2.2.2, utilizando las derivadas locales de temperatura sólida y la tasa global de presión.

En el cierre local se emplea la expresión de $`\dot P`$ de la sección 2.5.2.2. Para gas real, las derivadas de densidad y del factor de compresibilidad se evalúan analíticamente de acuerdo con esa misma sección. Los promedios involucrados se calculan mediante la cuadratura de la sección 3.4.

No fue necesario sustituir IDA por otro integrador en las ejecuciones documentadas. Sí se modificaron la formulación de residuos, la inicialización, las condiciones algebraicas y la configuración de guardado de solución.

## 4. Verificación numérica, precisión y dificultades

### 4.1. Verificación de componentes y consistencia

La implementación incorpora pruebas unitarias de isoterma, ecuación de estado, conservación de masa, transferencia interfacial, conductividad, condiciones de borde, balances energéticos y problema transitorio. También se comprueban los residuos iniciales del DAE y la independencia de las restricciones algebraicas respecto de las derivadas algebraicas independientes.

La masa se verifica mediante

```math
e_m(t)=m_{H_2}(t)-[m_{H_2}(0)+\dot m_{in}t],
```

y se calcula adicionalmente el error de cierre de densidad

```math
e_\rho(t)=\overline{\rho_g}(t)-\overline{\rho_{\mathrm{EOS}}(P,T_g)}.
```

El cierre local permite comprobar por separado el inventario de masa obtenido de las densidades distribuidas. El cierre original con propiedades promedio puede presentar una discrepancia incluso si el balance global de masa se satisface.

Los diagnósticos energéticos integran las potencias volumétricas sobre volúmenes nodales cilíndricos y las potencias totales a lo largo del tiempo. Se comparan acumulación, fuentes y pérdidas de las ecuaciones implementadas. El cierre energético del modelo de temperatura no constituye una demostración de conservación exacta de la energía interna termodinámica completa.

### 4.2. Resultados de una ejecución de verificación

La siguiente ejecución corresponde a AX-21 con 571 nodos, conductividad Zehner–Schlünder, adaptación Nuske, balance original, sin resistencia intraparticular, pared Yagi–Kunii, cierre local, sin advección y ecuación de estado real.

| Indicador | Resultado |
|---|---:|
| Estado de IDA | `Success` |
| Tiempo físico final | 1042 s |
| Tiempo de cálculo registrado | 77,22 s |
| Estados y derivadas guardados | 1302 cada uno |
| Error máximo de masa global | $`2,9685\times10^{-10}`$ kg |
| Error máximo de masa mediante densidad local | $`4,5688\times10^{-10}`$ kg |
| Error máximo de cierre de densidad | $`1,3144\times10^{-7}`$ kg/m³ |
| Residual máximo del diagnóstico energético | 0,002856 W |
| Residual energético acumulado | −0,06125 J |
| Máximo desequilibrio térmico local registrado | 0,01197 K |

Estos resultados comprueban la ejecución y los cierres de la configuración indicada; no demuestran por sí mismos validez experimental ni estabilidad de todas las combinaciones.

### 4.3. Problemas detectados y modificaciones realizadas

| Problema | Tratamiento | Naturaleza |
|---|---|---|
| Potencial cancelación al evaluar la conducción cerca de temperaturas uniformes | Evaluación mediante diferencias de temperaturas vecinas | Precisión aritmética; mismo stencil |
| Acoplamiento de las derivadas de temperatura, adsorción y presión | Derivadas analíticas, inicialización acoplada y reconstrucción de derivadas de borde | Consistencia del DAE |
| Discrepancia entre densidad media y densidades calculadas localmente | Cierre local mediante diferenciación y cuadratura de la ecuación de estado | Consistencia matemática y física |
| Riesgo de oscilaciones con transporte advectivo | Esquema upwind de primer orden | Estabilidad espacial; introduce difusión numérica |
| Fallo `length(sol.du) == length(sol.u)` al exportar diagnósticos | Configuración de guardado de derivadas y comprobación de correspondencia entre estados y derivadas; ejecución posterior con 1302 de cada uno | Almacenamiento y posprocesamiento; no fallo de integración |
| Espacio insuficiente al exportar perfiles energéticos | Separar el almacenamiento de resultados y conservar únicamente configuraciones seleccionadas en el barrido | Recursos computacionales; no inestabilidad |
| Carácter EOF `\x1a` en CSV de referencia y función de validación no definida | Limpieza del lector CSV y carga de funciones de comparación | Posprocesamiento, no modificación del integrador |
| Reynolds de AX-21 ($`Re_p=0,7544`$) fuera del intervalo de Wakao ($`15\leq Re_p\leq8500`$) | Advertencia explícita y análisis de sensibilidad; también afecta la adaptación Nuske | Limitación constitutiva, no error del solver |

La solución registrada alcanzó el tiempo final con IDA; no se documenta una pérdida de estabilidad del integrador en esa ejecución. Los problemas de exportación y lectura ocurrieron después de la integración o fuera de ella y no deben describirse como divergencia numérica. La rigidez potencial, la precisión del esquema de borde y la difusión introducida por upwind son cuestiones distintas de los límites físicos de las correlaciones.

## 5. Caracterización y evaluación del modelo

### 5.1. Desequilibrio térmico

La diferencia local de temperatura entre ambas fases se determina mediante:

```math
\Delta T_{gs}(r,t)
=
T_s(r,t)-T_g(r,t)
```

El tiempo característico de relajación térmica entre las fases, $`\tau_{gs}`$, se calcula mediante la expresión de la sección 3.7, obtenida para dos capacidades térmicas acopladas en ausencia de otras fuentes de calor.

Un tiempo característico reducido indica que el intercambio térmico interfacial favorece un rápido acercamiento entre las temperaturas de ambas fases.

No obstante, la magnitud del desequilibrio térmico también depende de la intensidad de los mecanismos de generación y transporte de energía presentes durante la carga.

Los indicadores de salida incluyen el máximo desequilibrio local, la diferencia media de temperaturas y la máxima amplitud térmica radial:

```math
\Delta T_{gs,\max}=\max_{r,t}|T_s(r,t)-T_g(r,t)|,
```

```math
\Delta\overline{T}_{gs}(t)=\overline{T_s}(t)-\overline{T_g}(t),
```

```math
\Delta T_{j,rad,\max}=
\max_t\left[\max_r T_j(r,t)-\min_r T_j(r,t)\right],
\qquad j\in\{s,g\}.
```

En la configuración de ejemplo con gas real y 571 nodos descrita en la sección 4.2, se obtiene:

| Indicador | Valor [K] |
|---|---:|
| Máximo desequilibrio local gas–sólido | 0.011971 |
| Máxima diferencia absoluta entre promedios | 0.006878 |
| Máxima amplitud térmica radial en el sólido | 13.699903 |
| Máxima amplitud térmica radial en el gas | 13.703269 |

Estos valores corresponden a predicciones numéricas de una configuración específica, no a límites universales del AX-21. Muestran que pueden coexistir gradientes radiales significativos y un desequilibrio gas–sólido reducido.

### 5.2. Temperatura representativa y metodología de comparación

Debido a que no se encontraron mediciones experimentales que permitieran distinguir simultáneamente las temperaturas de la fase gaseosa y del adsorbente sólido, se define una temperatura representativa local del lecho mediante el promedio aritmético de ambas fases:

```math
T_{rep}(r,t)
=
\frac{T_g(r,t)+T_s(r,t)}{2}
```

Esta temperatura establece un criterio común de comparación entre las predicciones LTNE y LTE y las curvas de referencia del repositorio original. El promedio local es una aproximación, no un modelo de respuesta de un termopar.

La temperatura representativa se evalúa en las siguientes posiciones radiales:

```math
T_{centro}(t)=T_{rep}(0,t)
```

```math
T_{medio}(t)
=
T_{rep}\left(\frac{R_T}{2},t\right)
```

La temperatura de la pared se obtiene directamente de su correspondiente balance energético:

```math
T_{pared}(t)=T_w(t)
```

Adicionalmente, se calculan las temperaturas promedio volumétricas de ambas fases:

```math
\overline{T_s}(t)
=
\frac{2}{R_T^2}
\int_0^{R_T}T_s(r,t)r\,dr
```

```math
\overline{T_g}(t)
=
\frac{2}{R_T^2}
\int_0^{R_T}T_g(r,t)r\,dr
```

El promedio aritmético constituye un criterio de comparación y no una temperatura equivalente ponderada según las capacidades térmicas de ambas fases.

La comparación documentada de AX-21 utiliza seis puntos por variable de los archivos `xiao_center_temp_finite_element.csv`, `xiao_middle_temp_finite_element.csv`, `xiao_wall_temp_finite_element.csv` y `xiao_pressure_finite_element.csv`. Por su denominación, estos archivos se tratan como referencias numéricas por elementos finitos; no se ha confirmado su procedencia experimental exacta. Por ello, se reporta una comparación con las curvas de referencia de Xiao, no una validación experimental independiente.

El archivo de presión de Hermosilla no se utiliza en esta comparación, debido a que no se ha confirmado la equivalencia de sus condiciones de operación. Tampoco se presenta una validación final del caso MOF-5. No se validan directamente las temperaturas individuales de las fases ni la magnitud del desequilibrio térmico predicho.

### 5.3. Configuraciones disponibles

La estructura modular del modelo permite seleccionar las siguientes configuraciones:

| Fenómeno físico | Configuraciones disponibles |
|---|---|
| Formulación térmica | LTNE |
| Material adsorbente | AX-21 / MOF-5 |
| Transferencia térmica interfacial | Gunn / Wakao / Nuske |
| Conductividad térmica efectiva | Paralelo / Zehner–Schlünder |
| Resistencia térmica intraparticular | Desactivada / Activada |
| Balance energético del gas | Original / Trabajo de presión |
| Transferencia térmica lecho–pared | Original / Contacto / Yagi–Kunii |
| Ecuación de estado | Gas ideal / Gas real |
| Cierre de presión | Original / Local |
| Transporte advectivo | Desactivado / Radial |

Estas configuraciones permiten estudiar individualmente y en conjunto la influencia de los diferentes mecanismos físicos sobre el desempeño térmico del sistema.

No obstante, existen restricciones de compatibilidad entre determinadas configuraciones. En particular, el transporte advectivo radial requiere el cierre local de presión y no puede combinarse actualmente con la ecuación de estado de gas real.

Las combinaciones compatibles para los selectores de presión, advección y ecuación de estado son:

| Ecuación de estado | Cierre de presión | Advección |
|---|---|---|
| Ideal | Original | Desactivada |
| Ideal | Local | Desactivada |
| Ideal | Local | Radial |
| Real | Local | Desactivada |

Con los factores de sensibilidad unitarios, para un único material se definen las siguientes combinaciones discretas:

```math
N_{config}=3\times2\times2\times2\times3\times4=288.
```

Los factores representan, respectivamente, el intercambio interfacial, la conductividad efectiva, la resistencia intraparticular, el balance energético, la transferencia lecho–pared y las cuatro combinaciones compatibles de presión, advección y ecuación de estado. Se trata de configuraciones previstas para una búsqueda factorial, no de una afirmación de que todas hayan concluido correctamente. La combinación Nuske con resistencia interna se incluye únicamente como sensibilidad, por el posible doble conteo de resistencia. La búsqueda utiliza el RMSE térmico como criterio principal y el RMSE de presión como desempate. La clasificación obtenida con una malla reducida requiere comprobación con una malla más fina.

### 5.4. Métricas y comparación de desempeño

Las predicciones de ambos modelos se interpolan linealmente a los instantes de las referencias. Si el radio medio no coincide con un nodo, se aplica también interpolación lineal en el espacio. La interpolación temporal entre dos instantes de salida consecutivos se expresa como:

```math
y(t)=y_k+\frac{y_{k+1}-y_k}{t_{k+1}-t_k}(t-t_k).
```

Se utiliza únicamente el intervalo temporal común, sin extrapolación. El error se calcula por separado para la temperatura central, el radio medio, la pared y la presión.

Para cada posición térmica $`j\in\{c,m,w\}`$, la raíz del error cuadrático medio es

```math
RMSE_j=
\sqrt{\frac{1}{N_j}\sum_{i=1}^{N_j}
\left(T_{sim,j,i}-T_{ref,j,i}\right)^2}.
```

El código agrupa todos los residuos térmicos individuales:

```math
RMSE_T=
\sqrt{\frac{\sum_jN_j RMSE_j^2}{\sum_jN_j}}.
```

En el caso estudiado se utilizan seis puntos por posición, para un total de 18 observaciones térmicas, por lo que

```math
RMSE_T=
\sqrt{\frac{RMSE_c^2+RMSE_m^2+RMSE_w^2}{3}}.
```

También se calculan el error absoluto medio (MAE), el error porcentual absoluto medio (MAPE) y el sesgo medio (Bias), para una variable genérica $`y`$:

```math
MAE=\frac{1}{N}\sum_{i=1}^{N}|y_{sim,i}-y_{ref,i}|,
```

```math
MAPE=\frac{100}{N_v}\sum_{i\in\mathcal I_v}
\left|\frac{y_{sim,i}-y_{ref,i}}{y_{ref,i}}\right|,
```

```math
Bias=\frac{1}{N}\sum_{i=1}^{N}(y_{sim,i}-y_{ref,i}).
```

Aquí $`\mathcal I_v`$ es el conjunto de índices con valor absoluto de referencia mayor que $`10^{-12}`$ y $`N_v`$ es su número de elementos. Si $`N_v=0`$, el MAPE no está definido. El MAPE de temperatura se calcula en kelvin.

La presión se convierte a MPa antes del cálculo de errores y se evalúa de forma independiente, sin combinarla con el RMSE térmico.

La reducción relativa del RMSE térmico respecto del modelo LTE original es

```math
\eta_{RMSE}(\%)=
100\left(1-\frac{RMSE_{T,LTNE}}{RMSE_{T,LTE}}\right).
```

Un valor positivo indica una reducción del error respecto de las mismas curvas de referencia; un valor negativo indica un aumento.

Como comprobación de la metodología de cálculo, los archivos `metrics.csv` y `thermal_comparison.csv` de la configuración de ejemplo con gas real y 571 nodos entregan:

| Indicador | LTE original | LTNE desarrollado |
|---|---:|---:|
| RMSE centro [K] | 4.064117 | 2.479449 |
| RMSE radio medio [K] | 3.157095 | 1.759287 |
| RMSE pared [K] | 0.823155 | 0.752717 |
| RMSE térmico conjunto [K] | 3.008980 | 1.808253 |
| RMSE presión [MPa] | 0.094248 | 0.201846 |

La reducción del RMSE térmico es 39.9048%, mientras que el error de presión aumenta. Esta comparación cuantifica el ajuste a las curvas de referencia utilizadas; no demuestra por sí sola una mejora de capacidad predictiva fuera del caso estudiado ni constituye una validación experimental independiente. Además, seleccionar configuraciones mediante esas mismas curvas no equivale a una validación con datos independientes.

## Referencias bibliográficas

Conradie, K. (s. f.). *HydrogenAdsorption.jl* [Código fuente en Julia, versión 0.1.0; repositorio original]. GitHub. https://github.com/Kieraan/HydrogenAdsorption.jl

Conradie, K., Blanco, E., & Huerta, F. A. L. (2026).
A realistic one-dimensional heat transfer model of hydrogen charge-discharge cycles in storage tanks with porous adsorbents. *SSRN*.
https://doi.org/10.2139/ssrn.6214568

Versión publicada: *Journal of Energy Storage*. https://www.sciencedirect.com/science/article/pii/S2352152X26048358

Gunn, D. J. (1978).
Transfer of heat or mass to particles in fixed and fluidised beds.
*International Journal of Heat and Mass Transfer, 21*(4), 467–476.
https://doi.org/10.1016/0017-9310(78)90080-7

Hindmarsh, A. C., Brown, P. N., Grant, K. E., Lee, S. L., Serban, R., Shumaker, D. E., & Woodward, C. S. (2005). SUNDIALS: Suite of nonlinear and differential/algebraic equation solvers. *ACM Transactions on Mathematical Software, 31*(3), 363–396. https://doi.org/10.1145/1089014.1089020

Lawrence Livermore National Laboratory. (s. f.). *SUNDIALS: IDA, Mathematical Considerations*. https://sundials.readthedocs.io/en/latest/ida/Mathematics_link.html

Lemmon, E. W., Huber, M. L., & Leachman, J. W. (2008).
Revised standardized equation for hydrogen gas densities for fuel consumption applications.
*Journal of Research of the National Institute of Standards and Technology, 113*(6), 341–350.
https://doi.org/10.6028/jres.113.028

Nuske, P., Ronneberger, O., Karadimitriou, N. K., Helmig, R., & Hassanizadeh, S. M. (2015).
Modeling two-phase flow in a micro-model with local thermal non-equilibrium on the Darcy scale.
*International Journal of Heat and Mass Transfer, 88*, 822–835.
https://doi.org/10.1016/j.ijheatmasstransfer.2015.04.057

Wakao, N., Kaguei, T., & Funazkri, T. (1979).
Effect of fluid dispersion coefficients on particle-to-fluid heat transfer coefficients in packed beds: Correlation of Nusselt numbers.
*Chemical Engineering Science, 34*, 325–336.
https://doi.org/10.1016/0009-2509(79)85064-2

Xiao, J., Hu, M., Bénard, P., & Chahine, R. (2013).
Simulation of hydrogen storage tank packed with metal-organic framework.
*International Journal of Hydrogen Energy, 38*(29), 13000–13010.
https://doi.org/10.1016/j.ijhydene.2013.03.140

Yagi, S., & Kunii, D. (1960).
Studies on heat transfer near wall surface in packed beds.
*AIChE Journal, 6*(1), 97–104.
https://doi.org/10.1002/aic.690060119

Zehner, P., & Schlünder, E. U. (1970).
Wärmeleitfähigkeit von Schüttungen bei mäßigen Temperaturen.
*Chemie Ingenieur Technik, 42*, 933–941.
https://doi.org/10.1002/cite.330421408
