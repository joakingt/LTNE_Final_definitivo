# Modelo de almacenamiento de hidrógeno por adsorción (LTE y LTNE)

## Contexto y relevancia industrial

El almacenamiento de hidrógeno mediante fisisorción en materiales porosos constituye una alternativa tecnológica a los sistemas convencionales de almacenamiento mediante compresión y licuefacción. Esta tecnología aprovecha las interacciones intermoleculares entre el hidrógeno y la superficie interna de materiales adsorbentes, tales como carbones activados y estructuras metalorgánicas (MOFs), permitiendo incrementar la cantidad de hidrógeno almacenado bajo determinadas condiciones de presión y temperatura.

Uno de los principales desafíos de esta tecnología corresponde a la gestión térmica del sistema, debido al carácter exotérmico de la adsorción. El incremento de temperatura durante la carga puede disminuir la capacidad de almacenamiento y afectar el desempeño dinámico del sistema, tal como ha sido estudiado por Lamari et al. (2000) y Xiao et al. (2013).

En este contexto, el presente proyecto desarrolla un modelo numérico basado en el no equilibrio térmico local (LTNE), a partir del modelo unidimensional de Conradie et al. (2026), permitiendo representar independientemente las temperaturas de la fase gaseosa y del adsorbente sólido. Adicionalmente, se incorpora una estructura modular que permite seleccionar distintas configuraciones de modelación, incluyendo diferentes correlaciones de transferencia de calor interfacial, modelos de conductividad térmica efectiva y formulaciones de los mecanismos de transporte de energía.

Debido a que no se encontraron datos experimentales que permitieran distinguir las temperaturas de la fase gaseosa y del adsorbente sólido durante los procesos dinámicos de almacenamiento, se incorpora el cálculo de una temperatura promedio representativa del lecho adsorbente. Esta variable permite comparar los resultados del modelo LTNE con las curvas de temperatura de referencia disponibles y con las predicciones del modelo original basado en la hipótesis de equilibrio térmico local (LTE), bajo un criterio común de comparación.

De esta manera, se busca evaluar la influencia individual y conjunta de los fenómenos físicos considerados sobre la capacidad predictiva del modelo, analizar las diferencias térmicas entre ambas fases y desarrollar una herramienta numérica adaptable a distintos materiales adsorbentes y condiciones de operación.
Desde una perspectiva industrial, el hidrógeno verde constituye un vector energético estratégico para la transición energética y la descarbonización de sectores de difícil electrificación, tales como la industria química, siderúrgica y el transporte marítimo. Sin embargo, los elevados costos y el limitado desarrollo de infraestructura representan barreras para su adopción a gran escala (IEA, 2025, pp. 7, 18 y 28). En particular, el almacenamiento de hidrógeno permite compensar la variabilidad de las fuentes de energía renovable, desacoplando temporalmente su producción del consumo industrial y favoreciendo la continuidad operacional de los procesos productivos (IEA, 2025, p. 52).

En este escenario, el almacenamiento mediante fisisorción representa una alternativa tecnológica que podría reducir los requerimientos de presión y los costos energéticos asociados al almacenamiento, dependiendo del material adsorbente y de las condiciones de operación. El desarrollo de modelos térmicos de mayor capacidad predictiva proporcionaría herramientas para la optimización del diseño de los tanques, la mejora de la gestión térmica y la evaluación de los requerimientos de refrigeración. De esta manera, el presente proyecto busca contribuir a la viabilidad técnica del almacenamiento de hidrógeno mediante adsorción, favoreciendo indirectamente la incorporación del hidrógeno verde en la matriz energética y la transición hacia sistemas industriales de menores emisiones de carbono.

## Brecha identificada en la literatura y desarrollo del modelo propuesto

En la literatura sobre almacenamiento de hidrógeno mediante adsorción en materiales porosos, una de las simplificaciones utilizadas para representar el comportamiento térmico del sistema corresponde a la hipótesis de equilibrio térmico local (LTE, *Local Thermal Equilibrium*). Esta aproximación considera que la fase gaseosa y el adsorbente sólido presentan una misma temperatura en cada posición del lecho, permitiendo reducir la complejidad matemática y computacional del modelo. Sin embargo, durante los procesos transitorios de carga y descarga, fenómenos como la liberación de calor por adsorción, la compresión del gas y las limitaciones en la transferencia de calor entre ambas fases pueden generar diferencias térmicas que no son representadas explícitamente bajo esta hipótesis.

A partir de la revisión bibliográfica y del análisis del modelo desarrollado por Conradie et al. (2026), se identificó una oportunidad de mejora asociada a la representación de estos fenómenos térmicos. En particular, se planteó la necesidad de evaluar bajo qué condiciones la hipótesis de equilibrio térmico local resulta insuficiente y en qué medida una formulación de no equilibrio térmico local (LTNE, *Local Thermal Non-Equilibrium*) permite mejorar la capacidad predictiva del modelo.

Para abordar esta brecha, se modificó el código original mediante el desacoplamiento de las temperaturas de la fase gaseosa y de la fase sólida, formulando balances de energía independientes para cada una de ellas. Esta modificación requirió incorporar explícitamente un término de transferencia de calor interfacial, dependiente de las propiedades físicas del sistema, las características geométricas del adsorbente y las condiciones de operación.

Complementariamente, se desarrolló una estructura modular que permite seleccionar distintas configuraciones de modelación sin modificar la estructura principal del código. Las modificaciones implementadas incluyen:

- Correlaciones de Gunn (1978) y Wakao et al. (1979), junto con una formulación basada en Nuske et al. (2015), para representar la transferencia de calor entre las fases.
- Modelos alternativos de conductividad térmica efectiva, incluyendo el modelo de Zehner–Schlünder (1970).
- Incorporación del trabajo de presión en el balance de energía de la fase gaseosa.
- Consideración de la resistencia térmica intraparticular.
- Modelos alternativos de transferencia de calor entre el lecho adsorbente y la pared del tanque, incluyendo una adaptación de Yagi y Kunii (1960).
- Formulaciones alternativas para el cierre de presión y la conservación de masa.
- Incorporación del transporte advectivo radial de energía.
- Selección entre ecuaciones de estado de gas ideal y gas real, esta última basada en Lemmon et al. (2008).

Estas modificaciones permiten evaluar de manera individual y conjunta la influencia de los distintos mecanismos físicos sobre el comportamiento del sistema, manteniendo la estructura unidimensional radial del modelo original. Asimismo, la estructura modular permite seleccionar diferentes materiales adsorbentes, incluyendo el carbón activado AX-21 y la estructura metalorgánica MOF-5, aunque la evaluación comparativa final se concentra en el primero.

Una de las principales limitaciones identificadas durante la revisión bibliográfica fue la ausencia, entre los estudios experimentales recopilados, de mediciones que permitieran distinguir simultáneamente las temperaturas de la fase gaseosa y del adsorbente sólido. Para abordar esta limitación, se define una temperatura representativa local del lecho mediante el promedio aritmético de las temperaturas de ambas fases, estableciendo un criterio común de comparación entre las curvas de referencia, el modelo LTE original y el modelo LTNE propuesto. Esta temperatura se evalúa en las posiciones radiales correspondientes al centro y al radio medio del tanque, mientras que la temperatura de pared se obtiene directamente de su respectivo balance de energía. Adicionalmente, se calculan las temperaturas promedio volumétricas de ambas fases para caracterizar el comportamiento térmico global del sistema.

El objetivo central del proyecto corresponde a la evaluación comparativa del desempeño térmico del modelo original de Conradie et al. (2026) y de las distintas configuraciones del modelo LTNE desarrollado. Para ello, se utiliza la raíz del error cuadrático medio (RMSE) como indicador cuantitativo de la capacidad predictiva. Esta comparación permite identificar las configuraciones que presentan un mejor ajuste a las curvas de referencia, evaluar la influencia de los distintos mecanismos físicos y determinar si el incremento de complejidad matemática y computacional se traduce en una mejora de la precisión del modelo.

Finalmente, la formulación LTNE permite estudiar la magnitud, duración y distribución espacial del desequilibrio térmico entre la fase gaseosa y el adsorbente sólido, proporcionando información que no puede obtenerse directamente mediante una formulación LTE. No obstante, debido a las limitaciones experimentales mencionadas, la evaluación de la capacidad predictiva se restringe a las temperaturas representativas del lecho y de la pared del tanque. Por consiguiente, las diferencias de temperatura entre ambas fases constituyen predicciones numéricas cuya validación directa requiere evidencia experimental adicional.

## Instalación y ejecución de los modelos

### 1. Requisitos generales

Ambos modelos fueron desarrollados utilizando el lenguaje de programación Julia. Para su ejecución se requiere:

- Julia.
- Los archivos correspondientes al modelo original (LTE).
- Los archivos correspondientes al modelo modificado (LTNE).
- Conexión a Internet para la instalación inicial de las dependencias.

Julia puede descargarse desde su página oficial:

https://julialang.org/downloads/

Para verificar que Julia se encuentra correctamente instalado, ejecutar desde una terminal:

```powershell
julia --version
```

### 2. Instalación y ejecución del modelo original (LTE)

El código original desarrollado por Conradie et al. (2026) se encuentra disponible en el siguiente repositorio:

https://github.com/Kieraan/HydrogenAdsorption.jl

Descargar y descomprimir el repositorio original.

Posteriormente, abrir una terminal en la carpeta raíz del modelo original e instalar las dependencias mediante:

```powershell
julia --project=. -e "using Pkg; Pkg.instantiate(); Pkg.precompile()"
```

Para ejecutar el caso de referencia de Xiao (AX-21), desde la carpeta raíz del repositorio original ejecutar:

```powershell
julia --project=. finite_model_xiao.jl
```

El tiempo de carga de 1042 s y los demás parámetros de esta versión se encuentran definidos en el archivo fuente.

El modelo original considera la hipótesis de equilibrio térmico local (LTE), utilizando una única temperatura para representar el comportamiento térmico del gas y del adsorbente sólido en cada posición radial del lecho.

### 3. Instalación del modelo modificado (LTNE)

Descomprimir la carpeta HydrogenAdsorption_LTNE y abrir una terminal en su directorio raíz, donde se encuentran los archivos main.jl, Project.toml y Manifest.toml.

Ejecutar:

```powershell
julia --project=. -e "using Pkg; Pkg.instantiate(); Pkg.precompile()"
```

Las principales dependencias utilizadas por el modelo son:

- Sundials.jl: resolución del sistema de ecuaciones diferenciales-algebraicas mediante IDA (Hindmarsh et al., 2005).
- SciMLBase.jl: formulación del problema numérico y gestión de la solución.
- Plots.jl: generación de gráficos y visualización de resultados.

Los archivos Project.toml y Manifest.toml permiten reproducir el entorno computacional utilizado durante el desarrollo del proyecto.

### 4. Ejecución básica del modelo LTNE

Si se han modificado las variables de entorno en la sesión actual, restablecerlas según la sección 10 antes de ejecutar los comandos de esta sección.

Para realizar una simulación inicial y comprobar el funcionamiento del código, ejecutar:

```powershell
julia --project=. main.jl
```

Este comando ejecuta una simulación de un segundo utilizando las configuraciones predeterminadas.

Para simular el proceso completo de carga del tanque, ejecutar:

```powershell
julia --project=. main.jl auto
```

El argumento auto selecciona automáticamente el tiempo de carga definido para el material adsorbente correspondiente.

También es posible definir manualmente el tiempo de simulación en segundos. Por ejemplo:

```powershell
julia --project=. main.jl 100
```
### 5. Configuración avanzada del modelo LTNE

El modelo desarrollado permite seleccionar diferentes formulaciones físicas y parámetros numéricos mediante argumentos de ejecución, sin necesidad de modificar el código fuente.

La estructura general del comando es:

```powershell
julia --project=. main.jl tiempo tolerancia dr H_factor conductividad material correlacion energia resistencia
```

Los argumentos disponibles se presentan en la siguiente tabla:

| Posición | Parámetro | Opciones | Valor predeterminado |
|---|---|---|---|
| 1 | Tiempo de simulación [s] | Valor numérico o `auto` | 1.0 |
| 2 | Tolerancia relativa | Valor numérico | 1e-6 |
| 3 | Espaciamiento radial solicitado [m] | Valor numérico positivo | 0.0005 |
| 4 | Factor de transferencia interfacial | Valor numérico positivo | 1.0 |
| 5 | Conductividad térmica efectiva | `parallel`, `zs` | `parallel` |
| 6 | Material adsorbente | `ax21`, `xiao_mof5` | `ax21` |
| 7 | Correlación de transferencia interfacial | `gunn`, `wakao`, `nuske` | `gunn` |
| 8 | Balance de energía del gas | `original`, `pressure` | `original` |
| 9 | Resistencia térmica intraparticular | `none`, `internal` | `none` |

Los argumentos deben ingresarse respetando el orden indicado.

### 6. Selección de configuraciones físicas adicionales

El modelo también permite modificar determinadas formulaciones mediante variables de entorno.

| Variable de entorno | Opciones | Valor predeterminado |
|---|---|---|
| LTNE_WALL_MODEL | `original`, `contact`, `yagi_kunii` | `original` |
| LTNE_WALL_FS | Factor positivo de contacto sólido-pared | 1.0 |
| LTNE_WALL_FG | Factor positivo de contacto gas-pared | 1.0 |
| LTNE_PRESSURE_CLOSURE | `legacy`, `local` | `legacy` |
| LTNE_ADVECTION_MODEL | `none`, `radial` | `none` |
| LTNE_EOS_MODEL | `ideal`, `real` | `ideal` |

Estas variables se configuran desde PowerShell antes de ejecutar el modelo.

Por ejemplo:

```powershell
$env:LTNE_WALL_MODEL = "contact"
$env:LTNE_WALL_FS = "1.0"
$env:LTNE_WALL_FG = "1.0"
$env:LTNE_PRESSURE_CLOSURE = "local"
$env:LTNE_ADVECTION_MODEL = "radial"
$env:LTNE_EOS_MODEL = "ideal"
```

### 7. Ejemplos de ejecución

**Importante:** antes de ejecutar cada ejemplo, restablecer las variables de entorno siguiendo las instrucciones de la sección [10. Restablecimiento de las configuraciones predeterminadas](#10-restablecimiento-de-las-configuraciones-predeterminadas). Luego, aplicar únicamente las variables de entorno indicadas en el ejemplo correspondiente. Esto evita conservar configuraciones de simulaciones anteriores en la misma sesión de PowerShell.

#### 7.1. Modelo LTNE base para AX-21

```powershell
julia --project=. main.jl auto 1e-6 0.0005 1.0 parallel ax21 gunn original none
```

#### 7.2. Modelo LTNE con conductividad de Zehner–Schlünder

```powershell
julia --project=. main.jl auto 1e-6 0.0005 1.0 zs ax21 gunn original none
```

#### 7.3. Modelo LTNE con correlación de Wakao

```powershell
julia --project=. main.jl auto 1e-6 0.0005 1.0 zs ax21 wakao original none
```

#### 7.4. Modelo LTNE con formulación basada en Nuske

```powershell
julia --project=. main.jl auto 1e-6 0.0005 1.0 zs ax21 nuske original none
```

#### 7.5. Modelo LTNE con trabajo de presión

```powershell
julia --project=. main.jl auto 1e-6 0.0005 1.0 zs ax21 gunn pressure none
```

#### 7.6. Modelo LTNE con resistencia térmica intraparticular

```powershell
julia --project=. main.jl auto 1e-6 0.0005 1.0 zs ax21 gunn pressure internal
```

#### 7.7. Modelo LTNE con transporte advectivo radial

```powershell
$env:LTNE_PRESSURE_CLOSURE = "local"
$env:LTNE_ADVECTION_MODEL = "radial"
$env:LTNE_EOS_MODEL = "ideal"

julia --project=. main.jl auto 1e-6 0.0005 1.0 zs ax21 gunn pressure none
```

#### 7.8. Modelo LTNE con ecuación de estado de gas real

```powershell
$env:LTNE_PRESSURE_CLOSURE = "local"
$env:LTNE_ADVECTION_MODEL = "none"
$env:LTNE_EOS_MODEL = "real"

julia --project=. main.jl auto 1e-6 0.0005 1.0 zs ax21 gunn pressure none
```

#### 7.9. Modelo LTNE para MOF-5

```powershell
$env:LTNE_PRESSURE_CLOSURE = "legacy"
$env:LTNE_ADVECTION_MODEL = "none"
$env:LTNE_EOS_MODEL = "ideal"

julia --project=. main.jl auto 1e-6 0.0005 1.0 zs xiao_mof5 gunn original none
```

### 8. Materiales adsorbentes disponibles

| Material | Argumento | Tiempo de carga |
|---|---|---:|
| Carbón activado AX-21 | `ax21` | 1042 s |
| Estructura metalorgánica MOF-5 | `xiao_mof5` | 953 s |

La selección del material modifica automáticamente las propiedades físicas, los parámetros de adsorción, las condiciones iniciales y las condiciones de operación correspondientes a cada caso.

### 9. Restricciones de compatibilidad

No todas las configuraciones pueden combinarse simultáneamente.

- El transporte advectivo radial requiere el cierre de presión local.
- La ecuación de estado de gas real requiere el cierre de presión local.
- La implementación actual no permite activar simultáneamente la ecuación de estado de gas real y el transporte advectivo radial.
- La combinación de la formulación de Nuske con resistencia térmica intraparticular adicional constituye un caso de sensibilidad no validado.
- Las correlaciones deben utilizarse considerando sus respectivos rangos de validez.
- Para el caso MOF-5, solamente se encuentra implementada la etapa de carga.

### 10. Restablecimiento de las configuraciones predeterminadas

Las variables de entorno permanecen activas durante la sesión de PowerShell. Para restablecer los valores predeterminados antes de realizar una nueva simulación, ejecutar:

```powershell
$env:LTNE_WALL_MODEL = "original"
$env:LTNE_WALL_FS = "1.0"
$env:LTNE_WALL_FG = "1.0"
$env:LTNE_PRESSURE_CLOSURE = "legacy"
$env:LTNE_ADVECTION_MODEL = "none"
$env:LTNE_EOS_MODEL = "ideal"
```

### 11. Archivos de salida

Una vez finalizada correctamente la simulación, los resultados se almacenan automáticamente en la carpeta `outputs/`.

Los archivos generados incluyen:

| Archivo | Contenido |
|---|---|
| `*_summary.csv` | Evolución temporal de las principales variables del sistema. |
| `*_profiles.csv` | Distribución radial de las variables del modelo. |
| `*_energy.csv` | Diagnóstico de los mecanismos de transporte de energía. |
| `*_energy_profiles.csv` | Distribución espacial de los términos energéticos. |
| `*_plots/` | Gráficos generados automáticamente. |

Los nombres de los archivos identifican las configuraciones físicas y numéricas utilizadas, facilitando la comparación entre simulaciones.

Entre los resultados obtenidos se encuentran:

- Temperatura del adsorbente sólido.
- Temperatura de la fase gaseosa.
- Temperatura de la pared del tanque.
- Diferencia de temperatura entre ambas fases.
- Perfiles radiales de temperatura.
- Temperaturas promedio volumétricas.
- Evolución temporal de la presión.
- Cantidad de hidrógeno adsorbido.
- Masa total de hidrógeno.
- Error de conservación de masa.
- Diagnósticos de los balances de energía.
- Tiempo computacional de resolución.

### 12. Reproducibilidad de las simulaciones

Para asegurar la reproducibilidad de los resultados, se recomienda registrar las configuraciones físicas seleccionadas, las tolerancias numéricas, el espaciamiento radial y el material adsorbente utilizado en cada simulación.

La estructura modular del código permite realizar estudios comparativos y análisis de sensibilidad sin modificar directamente las ecuaciones implementadas en los archivos fuente.

### 13. Búsqueda combinatoria y selección de las diez mejores configuraciones

Para evaluar sistemáticamente las formulaciones físicas disponibles para AX-21, se dispone del script de PowerShell `buscar_top10.ps1`, que recorre las 288 configuraciones posibles y conserva únicamente los archivos de salida de las diez configuraciones con menor RMSE térmico conjunto. En caso de empate, se utiliza el RMSE de presión como criterio secundario.

Desde la carpeta raíz del modelo LTNE, donde se encuentra el archivo `main.jl`, restablecer las variables de entorno según la sección 10 y ejecutar:

```powershell
powershell -ExecutionPolicy Bypass -File .\buscar_top10.ps1
```

El script debe encontrarse en esa misma carpeta. La búsqueda parcial documentada en la sección de resultados se realizó con 120 nodos radiales. Para realizar la búsqueda con 140 nodos, se debe configurar el espaciamiento radial en el script como `$dr = "0.00032"` y comprobar que el número de nodos informado por el modelo sea efectivamente 140. La identificación del número de nodos en el nombre de la carpeta de salida y en los registros debe ser consistente con la discretización utilizada.

Los resultados de la búsqueda se organizan en una carpeta dentro de `outputs/`, identificada por el número de nodos y la fecha de ejecución. Por ejemplo, `outputs/Busqueda_AX21_N120_<fecha>/` o `outputs/Busqueda_AX21_N140_<fecha>/`, según la configuración del script.

| Archivo o carpeta | Contenido |
|---|---|
| `historial_completo.csv` | Registro de las configuraciones evaluadas y sus resultados. |
| `ranking_top10.csv` | Clasificación de las diez mejores configuraciones. |
| `TOP10/` | Archivos de salida de las configuraciones seleccionadas. |

La conservación de únicamente diez configuraciones reduce el espacio de almacenamiento requerido, pero no elimina la necesidad de ejecutar las demás combinaciones. Los resultados de una búsqueda parcial no deben interpretarse como el óptimo global del espacio de búsqueda.

## Resultados y discusión

### 1. Evaluación de configuraciones

Con el objetivo de evaluar la influencia individual y conjunta de los diferentes mecanismos físicos incorporados al modelo LTNE, se realizó una búsqueda combinatoria de las configuraciones disponibles para el carbón activado AX-21.

Se evaluaron satisfactoriamente las 288 configuraciones posibles dentro del espacio de búsqueda definido, utilizando 120 nodos radiales y una tolerancia relativa de $10^{-8}$. Cada simulación considera la resolución de un sistema de 483 ecuaciones diferenciales-algebraicas durante el proceso completo de carga del tanque.

| Parámetro | Valor |
|---|---:|
| Configuraciones posibles | 288 |
| Configuraciones completadas | 288 |
| Simulaciones exitosas | 100% |
| Nodos radiales | 120 |
| Ecuaciones diferenciales | 239 |
| Ecuaciones algebraicas | 244 |
| Total de ecuaciones | 483 |
| Tolerancia relativa | $10^{-8}$ |
| Tiempo de carga | 1042 s |

Las configuraciones evaluadas corresponden a las combinaciones compatibles de los modelos de conductividad térmica efectiva, transferencia de calor interfacial, formulación energética del gas, resistencia térmica intraparticular, transferencia térmica lecho–pared, cierre de presión, transporte advectivo y ecuación de estado.

Para la evaluación comparativa se utilizaron las curvas de referencia de Xiao et al. (2013), disponibles en el repositorio original de Conradie et al. (2026). Los archivos utilizados corresponden a:

- `xiao_center_temp_finite_element.csv`
- `xiao_middle_temp_finite_element.csv`
- `xiao_wall_temp_finite_element.csv`
- `xiao_pressure_finite_element.csv`

Los datos de referencia fueron obtenidos directamente del repositorio original de Conradie et al. (2026), quienes utilizaron los resultados de Xiao et al. (2013) para evaluar su modelo. En el presente trabajo se conservan estos mismos datos, garantizando un criterio de comparación consistente entre el modelo original y las configuraciones desarrolladas.

La selección de las mejores configuraciones se realizó utilizando como criterio principal la raíz del error cuadrático medio (RMSE) térmico conjunto, calculado a partir de los errores correspondientes a las temperaturas del centro, radio medio y pared del tanque:

```math
RMSE_T =
\sqrt{
\frac{
RMSE_{centro}^{2}
+
RMSE_{medio}^{2}
+
RMSE_{pared}^{2}
}{3}
}
```

En caso de empate, se utiliza el RMSE de presión como criterio secundario.

La reducción relativa del error respecto del modelo LTE original se determina mediante:

```math
\eta_{RMSE} =
100\left(
1-\frac{RMSE_{LTNE}}{RMSE_{LTE}}
\right)
```

Un valor positivo representa una disminución del error, mientras que un valor negativo representa un deterioro del ajuste respecto de las curvas de referencia.

### 2. Resultados de la búsqueda combinatoria

De las 288 configuraciones evaluadas, 258 presentan un RMSE térmico inferior al modelo LTE original. Sin embargo, solamente 18 configuraciones mejoran simultáneamente las predicciones térmicas y de presión.

| Indicador | Configuraciones | Porcentaje |
|---|---:|---:|
| Simulaciones exitosas | 288 | 100% |
| Mejora del RMSE térmico | 258 | 89.58% |
| Deterioro del RMSE térmico | 30 | 10.42% |
| Mejora simultánea de temperatura y presión | 18 | 6.25% |

Estos resultados evidencian que la incorporación de mecanismos físicos adicionales permite mejorar considerablemente las predicciones térmicas del modelo, aunque dichas mejoras no se traducen necesariamente en una representación más precisa de todas las variables del sistema.

#### 2.1. Diez mejores configuraciones

Las diez configuraciones que presentan el menor RMSE térmico conjunto corresponden a:

| Ranking | Simulación | Correlación interfacial | Resistencia intraparticular | Modelo de pared | RMSE térmico (K) | Reducción |
|---:|---|---|---|---|---:|---:|
| 1 | SIM_152 | Gunn | No | Contacto | 1.70438 | 43.357% |
| 2 | SIM_164 | Gunn | Sí | Contacto | 1.70441 | 43.356% |
| 3 | SIM_200 | Wakao | No | Contacto | 1.70453 | 43.352% |
| 4 | SIM_212 | Wakao | Sí | Contacto | 1.70456 | 43.351% |
| 5 | SIM_248 | Nuske | No | Contacto | 1.70463 | 43.349% |
| 6 | SIM_260 | Nuske | Sí | Contacto | 1.70466 | 43.348% |
| 7 | SIM_156 | Gunn | No | Yagi–Kunii | 1.80805 | 39.912% |
| 8 | SIM_168 | Gunn | Sí | Yagi–Kunii | 1.80808 | 39.911% |
| 9 | SIM_204 | Wakao | No | Yagi–Kunii | 1.80822 | 39.906% |
| 10 | SIM_216 | Wakao | Sí | Yagi–Kunii | 1.80826 | 39.905% |

Las diez mejores configuraciones presentan las siguientes características comunes:

- Conductividad térmica efectiva mediante el modelo de Zehner–Schlünder.
- Formulación energética original del gas.
- Cierre local de presión.
- Ecuación de estado de gas real.
- Transporte advectivo radial desactivado.

Las diferencias entre estas configuraciones se concentran principalmente en el modelo de transferencia térmica entre el lecho y la pared, mientras que las correlaciones interfaciales y la resistencia térmica intraparticular presentan una influencia considerablemente menor.

El historial completo y la clasificación de las diez mejores configuraciones se encuentran disponibles en los archivos `historial_completo.csv` y `ranking_top10.csv`, respectivamente.

### 3. Mejor configuración obtenida

La configuración SIM_152 presentó el menor RMSE térmico dentro de las 288 configuraciones evaluadas.

| Fenómeno físico | Configuración seleccionada |
|---|---|
| Formulación térmica | LTNE |
| Material adsorbente | AX-21 |
| Conductividad térmica efectiva | Zehner–Schlünder |
| Intercambio térmico gas–sólido | Gunn |
| Formulación energética del gas | Original |
| Trabajo de presión adicional | Desactivado |
| Resistencia intraparticular | Desactivada |
| Transferencia térmica lecho–pared | Resistencia de contacto |
| Cierre de presión | Local |
| Transporte advectivo radial | Desactivado |
| Ecuación de estado | Gas real |

Además de presentar el menor RMSE térmico, esta configuración utiliza la correlación de Gunn (1978), cuya aplicación resulta más apropiada para las condiciones de bajo número de Reynolds presentes en el sistema, en comparación con las extrapolaciones de Wakao y Nuske.

#### 3.1. Comparación cuantitativa con el modelo original

| Variable | LTE original | LTNE SIM_152 | Reducción del RMSE |
|---|---:|---:|---:|
| Temperatura central (K) | 4.0641 | 2.3524 | 42.12% |
| Temperatura radio medio (K) | 3.1571 | 1.6257 | 48.51% |
| Temperatura de pared (K) | 0.8232 | 0.7336 | 10.89% |
| **RMSE térmico conjunto (K)** | **3.0090** | **1.7044** | **43.36%** |
| Presión (MPa) | 0.09425 | 0.20937 | -122.15% |

La configuración seleccionada permite reducir el RMSE térmico conjunto en un 43.36%, mejorando las predicciones de temperatura en las tres posiciones evaluadas.

Sin embargo, el RMSE de presión aumenta en un 122.15%. Por consiguiente, la configuración SIM_152 constituye el óptimo térmico dentro del espacio de búsqueda evaluado, pero no necesariamente la configuración más adecuada cuando se requiere representar simultáneamente el comportamiento térmico y la evolución de la presión.

Entre las configuraciones que mejoran simultáneamente ambas variables, la SIM_003 presenta el menor RMSE térmico, con una reducción del 0.86% respecto del modelo original y un RMSE de presión de 0.09215 MPa.

Este resultado evidencia la existencia de un compromiso entre la precisión térmica y la precisión de presión, cuya importancia depende de los objetivos de aplicación del modelo.

### 4. Influencia individual y conjunta de los mecanismos físicos

Para evaluar la influencia de las modificaciones incorporadas, se realizaron comparaciones entre pares de configuraciones equivalentes, modificando únicamente el mecanismo estudiado y manteniendo constantes las demás formulaciones.

La siguiente tabla presenta las reducciones relativas promedio del RMSE térmico obtenidas para las principales modificaciones.

| Modificación | Pares evaluados | Reducción promedio del RMSE |
|---|---:|---:|
| Zehner–Schlünder con formulación energética original | 72 | 27.173% |
| Trabajo de presión con conductividad paralela | 72 | 20.264% |
| Resistencia de contacto lecho–pared con ZS y energía original | 24 | 18.145% |
| Gas real con ZS y energía original | 18 | 6.677% |
| Resistencia térmica intraparticular | 144 | -0.0013% |
| Sustitución de Gunn por Wakao | 96 | -0.0074% |
| Sustitución de Gunn por Nuske | 96 | -0.0122% |
| Transporte advectivo radial | 72 | -0.0337% |
| Zehner–Schlünder con trabajo de presión | 72 | -32.947% |
| Trabajo de presión con Zehner–Schlünder | 72 | -46.457% |

Los porcentajes corresponden a promedios de comparaciones individuales bajo determinadas configuraciones, por lo que sus efectos no deben interpretarse como independientes ni aditivos.

#### 4.1. Formulación LTNE

La incorporación inicial del LTNE, manteniendo las configuraciones físicas de referencia del modelo desarrollado, permite reducir el RMSE térmico de 3.0090 K a 2.9856 K, equivalente a una mejora del 0.778%.

Esta mejora resulta considerablemente inferior a la obtenida mediante la modificación de los modelos de conductividad térmica efectiva y transferencia de calor hacia la pared.

Para la configuración SIM_152 se obtuvieron los siguientes indicadores:

| Indicador | Resultado |
|---|---:|
| Máxima diferencia térmica local gas–sólido | 0.003299 K |
| Máxima diferencia entre temperaturas promedio | 0.002631 K |
| Máxima diferencia térmica radial del sólido | 13.61149 K |
| Máxima diferencia térmica radial del gas | 13.60986 K |
| Coeficiente interfacial gas–sólido | 562.859 W/(m²·K) |
| Área interfacial volumétrica | 1530 m²/m³ |
| Coeficiente volumétrico de intercambio térmico | 861174.55 W/(m³·K) |

El intercambio energético entre ambas fases se encuentra representado mediante:

```math
Q_{gs}=h_{gs}a_{gs}(T_g-T_s)
```

Definiendo el coeficiente volumétrico de intercambio térmico como:

```math
H_{gs}=h_{gs}a_{gs}
```

El elevado valor de este coeficiente favorece una rápida transferencia de energía entre el gas y el sólido, limitando el desarrollo de diferencias térmicas locales significativas.

La máxima diferencia térmica radial del sólido resulta aproximadamente 4126 veces superior a la máxima diferencia térmica local entre ambas fases.

Por consiguiente, para las condiciones estudiadas, el sistema permanece próximo al equilibrio térmico local, aunque presenta diferencias importantes de temperatura a lo largo del radio del tanque.

Estos resultados permiten concluir que la hipótesis LTE constituye una aproximación razonable para el caso AX-21 evaluado. No obstante, la formulación LTNE permite cuantificar explícitamente el grado de validez de dicha hipótesis, lo cual no resulta posible mediante el modelo original.

#### 4.2. Conductividad térmica efectiva

La incorporación del modelo de Zehner–Schlünder (1970) permite representar la conductividad térmica efectiva del lecho considerando las características de las fases presentes y su disposición dentro del medio poroso.

Para el material AX-21 se obtuvieron los siguientes valores:

| Modelo | Conductividad efectiva (W/(m·K)) |
|---|---:|
| Paralelo | 0.4304 |
| Zehner–Schlünder | 0.36694 |
| Reducción relativa | 14.74% |

La conductividad térmica efectiva determina la redistribución radial de energía y, por consiguiente, influye directamente sobre las diferencias de temperatura entre el centro del lecho y las regiones próximas a la pared.

La incorporación de Zehner–Schlünder en configuraciones que utilizan la formulación energética original permite reducir el RMSE térmico promedio en un 27.17%.

Sin embargo, al combinarse con la formulación energética que incorpora el trabajo de presión, se observa un deterioro promedio del ajuste térmico.

Esto evidencia que la influencia de la conductividad térmica efectiva depende de los demás mecanismos energéticos considerados.

#### 4.3. Interacción entre conductividad térmica y trabajo de presión

Una de las principales observaciones de la búsqueda combinatoria corresponde a la interacción entre el modelo de conductividad térmica efectiva y la formulación energética del gas.

La formulación alternativa incorpora el término:

```math
Q_P=\varepsilon_b\frac{dP}{dt}
```

Este término permite representar una contribución energética asociada a la variación de presión durante el proceso de carga.

Adicionalmente, esta formulación reemplaza la capacidad calorífica a volumen constante por la capacidad calorífica a presión constante. Por consiguiente, las diferencias obtenidas corresponden al cambio conjunto de formulación energética y no exclusivamente a la incorporación del trabajo de presión.

Los resultados promedio se presentan a continuación:

| Conductividad efectiva | Energía original (RMSE) | Energía con trabajo de presión (RMSE) |
|---|---:|---:|
| Paralelo | 2.6981 K | 2.1317 K |
| Zehner–Schlünder | 1.9675 K | 2.8381 K |

Cada valor corresponde al promedio de 72 configuraciones.

La incorporación de la formulación energética con trabajo de presión mejora las 72 configuraciones que utilizan conductividad paralela, mientras que deteriora las 72 configuraciones correspondientes al modelo de Zehner–Schlünder.

Este comportamiento demuestra que los efectos de ambas modificaciones no son independientes.

Una posible interpretación corresponde a la existencia de compensaciones de errores entre los mecanismos de generación y transporte de energía. Sin embargo, se requiere una revisión adicional de la consistencia termodinámica de las formulaciones para establecer el origen específico de esta interacción.

El hecho de que la mejor configuración no incorpore explícitamente el trabajo de presión no implica que este mecanismo sea físicamente despreciable, sino que la formulación implementada no necesariamente proporciona una mejora predictiva bajo todas las combinaciones estudiadas.

#### 4.4. Transferencia térmica lecho–pared

La incorporación de modelos alternativos de transferencia térmica entre el lecho y la pared modifica las condiciones de intercambio energético entre el medio poroso, la pared del tanque y el sistema externo de refrigeración.

Para las configuraciones que utilizan Zehner–Schlünder y la formulación energética original, la incorporación de la resistencia térmica de contacto permite reducir el RMSE térmico promedio en un 18.15%.

Asimismo, las configuraciones que utilizan la adaptación de Yagi y Kunii (1960) presentan resultados favorables dentro de la clasificación general.

Las diez mejores configuraciones utilizan alguno de estos dos modelos de transferencia térmica lecho–pared.

Esto permite identificar las condiciones de borde térmicas como uno de los mecanismos de mayor relevancia para la representación de las temperaturas dentro del tanque.

#### 4.5. Transferencia interfacial y resistencia intraparticular

Las diferencias obtenidas al utilizar las correlaciones de Gunn, Wakao y Nuske resultan considerablemente menores que las asociadas a la conductividad térmica efectiva y al intercambio energético con la pared.

Asimismo, la incorporación de resistencia térmica intraparticular presenta una influencia prácticamente despreciable sobre el RMSE térmico conjunto de las configuraciones evaluadas.

Este comportamiento resulta consistente con las reducidas diferencias de temperatura entre ambas fases y el elevado coeficiente volumétrico de intercambio interfacial.

Debe considerarse que el número de Reynolds de partícula correspondiente al caso AX-21 es:

```math
Re_p=0.7544
```

Este valor se encuentra fuera del intervalo experimental de Wakao:

```math
15\leq Re_p\leq8500
```

Por consiguiente, la aplicación de dicha correlación constituye una extrapolación. La formulación adaptada de Nuske también debe interpretarse considerando las diferencias entre las condiciones del estudio original y el sistema analizado.

La correlación de Gunn presenta una justificación física más apropiada para las condiciones de bajo Reynolds estudiadas.

No obstante, la reducida sensibilidad de las temperaturas globales frente a la resistencia intraparticular no demuestra necesariamente la ausencia de gradientes térmicos dentro de las partículas individuales.

#### 4.6. Transporte advectivo y ecuación de estado de gas real

La incorporación del transporte advectivo radial presenta una influencia reducida sobre las temperaturas predichas, obteniéndose una variación promedio del RMSE térmico inferior al 0.04%.

Este comportamiento resulta compatible con las condiciones de alimentación y las hipótesis de redistribución radial de masa consideradas en el modelo.

Por otra parte, la incorporación de una ecuación de estado de gas real permite reducir el RMSE térmico promedio en un 6.68% para las configuraciones que utilizan Zehner–Schlünder y la formulación energética original.

La ecuación de estado se expresa mediante:

```math
P=Z\rho_gR_{H_2}T_g
```

Para la configuración SIM_152, el factor de compresibilidad presenta los siguientes valores:

| Indicador | Factor de compresibilidad |
|---|---:|
| Inicial | 1.00020 |
| Mínimo al finalizar la carga | 1.05591 |
| Máximo al finalizar la carga | 1.05764 |

Estos resultados evidencian que las desviaciones respecto del comportamiento de gas ideal aumentan durante el proceso de carga.

Sin embargo, la incorporación de gas real no garantiza una mejora de las predicciones de presión. Esto puede explicarse parcialmente porque se modifica la ecuación de estado, manteniendo constantes las capacidades caloríficas y conservando una isoterma de adsorción formulada en función de la presión en lugar de la fugacidad.

### 5. Rendimiento del sistema de almacenamiento

Además del error respecto de las curvas de referencia, se evaluaron indicadores relacionados con el almacenamiento de hidrógeno al finalizar los 1042 segundos de carga.

| Indicador | LTE original | LTNE SIM_152 | Variación relativa |
|---|---:|---:|---:|
| Presión final (MPa) | 9.0726 | 9.4042 | +3.66% |
| Temperatura promedio del lecho (K) | 293.6087 | 295.7088 | +0.72% |
| Temperatura de pared (K) | 287.9014 | 287.8027 | -0.03% |
| Masa total almacenada (g) | 21.2473 | 21.1277 | -0.56% |
| Capacidad volumétrica (kg/m³) | 8.5173 | 8.4694 | -0.56% |

La configuración SIM_152 predice una temperatura promedio del lecho superior en aproximadamente 2.10 K respecto del modelo LTE original, mientras que la temperatura final de la pared permanece prácticamente constante.

El incremento de temperatura desfavorece el equilibrio de adsorción debido al carácter exotérmico del fenómeno. Sin embargo, las modificaciones simultáneas en la presión y en la ecuación de estado también influyen sobre la distribución del hidrógeno entre las fases gaseosa y adsorbida.

Por consiguiente, las variaciones en la capacidad de adsorción no pueden atribuirse exclusivamente a las diferencias térmicas.

Respecto de la conservación de masa, la configuración SIM_152 presenta los siguientes indicadores:

| Indicador | Resultado |
|---|---:|
| Masa inicial de hidrógeno | 0.047994 g |
| Masa final esperada | 21.127654 g |
| Masa final calculada | 21.127654 g |
| Máximo error absoluto de conservación de masa | $3.87\times10^{-10}$ kg |
| Error relativo de conservación de masa | $1.83\times10^{-6}$ % |

Estos resultados evidencian una elevada consistencia numérica del balance de masa respecto de la masa esperada calculada por el modelo.

La diferencia observada en la masa total almacenada entre el modelo original y el modelo modificado debe interpretarse considerando las diferencias existentes entre las implementaciones de sus balances de masa.

Dado que se mantiene constante el flujo másico de alimentación y el tiempo de carga, esta diferencia no puede atribuirse directamente a una pérdida física de capacidad causada por la incorporación del LTNE.

### 6. Distribución energética

La formulación LTNE permite evaluar independientemente los mecanismos de generación, acumulación e intercambio de energía correspondientes a la fase gaseosa, el adsorbente sólido y la pared del tanque.

La integración temporal de los principales términos energéticos de la configuración SIM_152 entrega los siguientes resultados:

| Mecanismo | Energía acumulada (kJ) |
|---|---:|
| Generación de calor por adsorción | 32.767 |
| Aporte energético neto de alimentación | 1.490 |
| Trabajo de presión incorporado | 0.000 |
| Trabajo de presión estimado, no incorporado | 11.455 |
| Transferencia hacia el medio externo | 13.653 |
| Acumulación energética en el sólido | 8.520 |
| Acumulación energética en el gas | 0.258 |
| Acumulación energética en la pared | 11.824 |
| Transferencia neta del sólido hacia el gas | 4.733 |

Considerando exclusivamente los aportes energéticos netos incorporados en esta configuración, la adsorción representa aproximadamente el 95.65%, mientras que la alimentación representa el 4.35% restante.

| Fuente energética | Participación relativa |
|---|---:|
| Adsorción | 95.65% |
| Alimentación | 4.35% |

Esto permite identificar el calor de adsorción como la principal fuente energética explícita del sistema durante el proceso de carga.

Respecto de la distribución de energía acumulada entre los componentes del tanque, se obtuvieron los siguientes resultados:

| Componente | Energía acumulada (kJ) | Participación |
|---|---:|---:|
| Adsorbente sólido | 8.520 | 41.35% |
| Fase gaseosa | 0.258 | 1.25% |
| Pared del tanque | 11.824 | 57.39% |

La pared del tanque representa una fracción considerable de la acumulación energética total, lo que permite comprender la importancia observada de los modelos de transferencia térmica lecho–pared.

Adicionalmente, se obtiene una transferencia energética neta de 4.733 kJ desde el sólido hacia el gas. Este comportamiento resulta consistente con la generación de calor por adsorción en la fase sólida.

El trabajo de presión estimado corresponde a 11.455 kJ. Aunque este término no se incorpora explícitamente en la configuración seleccionada, su magnitud evidencia que no debe descartarse a priori su relevancia física y que resulta conveniente continuar estudiando su implementación.

Los intercambios energéticos internos entre fases no deben sumarse como fuentes externas de energía, puesto que representan una redistribución de energía dentro del sistema.

El máximo residuo instantáneo del balance energético global obtenido para esta configuración corresponde a 0.03837 W, mientras que su residuo integrado durante la simulación corresponde aproximadamente a -1.55 J.

### 7. Comparación con configuraciones evaluadas previamente

Durante el desarrollo del proyecto se realizaron distintas simulaciones antes de completar la búsqueda combinatoria.

La configuración SIM_026, obtenida durante la búsqueda parcial, presentaba una reducción del RMSE térmico del 34.77%, utilizando conductividad paralela y la formulación energética que incorpora el trabajo de presión.

Adicionalmente, se evaluó una configuración utilizando 571 nodos radiales, conductividad Zehner–Schlünder, adaptación de Nuske, transferencia térmica lecho–pared basada en Yagi–Kunii, cierre local de presión y gas real, sin trabajo de presión ni transporte advectivo.

| Indicador | LTE original | LTNE base | SIM_026 | LTNE 571 nodos | SIM_152 |
|---|---:|---:|---:|---:|---:|
| RMSE térmico (K) | 3.0090 | 2.9856 | 1.9628 | 1.8083 | 1.7044 |
| RMSE presión (MPa) | 0.09425 | 0.09226 | 0.15579 | 0.20185 | 0.20937 |
| Reducción del RMSE térmico | — | 0.78% | 34.77% | 39.90% | 43.36% |

Una vez completada la búsqueda combinatoria, la SIM_026 ocupa la posición 49 de las 288 configuraciones evaluadas.

La comparación evidencia la importancia de evaluar conjuntamente los mecanismos físicos, puesto que las configuraciones que presentan resultados favorables durante una búsqueda parcial no necesariamente corresponden a las mejores combinaciones disponibles.

La configuración evaluada con 571 nodos presenta resultados cercanos a los obtenidos mediante las configuraciones que utilizan Yagi–Kunii dentro de la búsqueda completa.

Sin embargo, al utilizar diferentes discretizaciones espaciales y formulaciones físicas, esta comparación no permite establecer de manera independiente la influencia del número de nodos sobre los resultados.

### 8. Conclusiones

A partir de los resultados obtenidos durante el desarrollo del modelo y la evaluación de las 288 configuraciones, se establecen las siguientes conclusiones:

- La incorporación inicial de la formulación LTNE genera una reducción del RMSE térmico inferior al 1%.
- Para las condiciones estudiadas del AX-21, el sistema permanece próximo al equilibrio térmico local, presentando diferencias máximas entre las temperaturas del gas y del sólido inferiores a 0.004 K en la configuración seleccionada.
- A pesar de la proximidad al equilibrio térmico local, se observan diferencias térmicas radiales superiores a 13 K, evidenciando la importancia del transporte espacial de energía.
- La conductividad térmica efectiva, la formulación energética del gas y la transferencia térmica entre el lecho y la pared constituyen los mecanismos de mayor influencia sobre las predicciones térmicas.
- La influencia de los mecanismos físicos no es necesariamente independiente ni aditiva. En particular, se identifica una interacción considerable entre el modelo de conductividad efectiva y la formulación energética que incorpora el trabajo de presión.
- La mejor configuración obtenida permite reducir el RMSE térmico conjunto en un 43.36%, mejorando las predicciones de temperatura en las tres posiciones evaluadas.
- La mejora térmica no implica necesariamente una mejora de las predicciones de presión. Solamente 18 de las 288 configuraciones evaluadas mejoran simultáneamente ambas variables.
- Las correlaciones de transferencia térmica interfacial, la resistencia intraparticular y el transporte advectivo radial presentan una influencia reducida sobre el RMSE térmico para las condiciones estudiadas.
- El calor de adsorción constituye la principal fuente energética explícita del sistema, mientras que la pared del tanque desempeña un papel relevante tanto en la acumulación como en la transferencia de energía hacia el medio externo.

La hipótesis inicial de que el desacoplamiento de las temperaturas de ambas fases podría mejorar considerablemente la capacidad predictiva del modelo no se confirma de manera aislada para el material y las condiciones de operación estudiadas.

No obstante, la formulación LTNE permite cuantificar las diferencias térmicas entre las fases, identificar las condiciones bajo las cuales la hipótesis LTE resulta adecuada y analizar independientemente los mecanismos de generación, acumulación y transporte de energía.

Por consiguiente, la principal contribución del proyecto no corresponde exclusivamente a la reducción del error térmico obtenida, sino al desarrollo de una herramienta numérica modular que permite evaluar sistemáticamente diferentes hipótesis físicas y determinar la influencia individual y conjunta de los mecanismos considerados.

### 9. Limitaciones

Si bien se completó la totalidad de las configuraciones discretas definidas para el estudio, los resultados presentan las siguientes limitaciones:

- La búsqueda combinatoria se concentra en el carbón activado AX-21 y en determinadas condiciones de operación. Por consiguiente, sus conclusiones no necesariamente son extrapolables a otros materiales adsorbentes o condiciones de carga.
- La selección de la mejor configuración se realiza principalmente mediante el RMSE térmico conjunto, sin establecer una ponderación simultánea de los errores de temperatura y presión.
- No se dispone de mediciones experimentales independientes de las temperaturas de la fase gaseosa y del adsorbente sólido, por lo que no resulta posible validar directamente las diferencias térmicas predichas mediante el LTNE.
- La evaluación comparativa se realiza utilizando las curvas de referencia de Xiao et al. (2013), disponibles en el repositorio de Conradie et al. (2026). La ampliación del conjunto de datos de referencia permitiría evaluar la capacidad predictiva del modelo bajo diferentes materiales adsorbentes y condiciones de operación.
- La temperatura representativa del lecho se obtiene mediante el promedio aritmético de las temperaturas de ambas fases. Esta aproximación resulta razonable para las reducidas diferencias térmicas obtenidas, pero podría requerir modificaciones en sistemas con un mayor grado de no equilibrio térmico.
- Algunas correlaciones constitutivas se utilizan fuera de sus intervalos originales de aplicación o se adaptan desde sistemas físicos diferentes.
- La incorporación de gas real modifica la ecuación de estado, pero no considera de manera completa la dependencia de las propiedades termodinámicas del hidrógeno con la presión y la temperatura ni la utilización de fugacidad en las isotermas de adsorción.
- La búsqueda permite identificar el óptimo térmico dentro del conjunto discreto de configuraciones evaluadas, sin garantizar que corresponda a un óptimo universal ni establecer de forma independiente la influencia de la discretización espacial.

Finalmente, una reducción del RMSE representa una mejora del ajuste respecto de las curvas de referencia utilizadas, sin implicar necesariamente una mejora física del rendimiento del sistema de almacenamiento.

### 10. Trabajo futuro

#### 10.1. Evaluación de materiales con menor área interfacial gas–sólido

Una de las principales líneas de investigación futura corresponde a la evaluación del modelo LTNE utilizando materiales adsorbentes y configuraciones de lecho que presenten una menor área interfacial efectiva de intercambio térmico entre la fase gaseosa y el sólido.

Para el caso AX-21 estudiado, el elevado coeficiente volumétrico de intercambio térmico favorece una rápida aproximación al equilibrio térmico local, limitando las diferencias de temperatura entre ambas fases.

Considerando partículas esféricas, el área interfacial por unidad de volumen del lecho puede aproximarse mediante:

```math
a_{gs}=\frac{6(1-\varepsilon_b)}{d_p}
```

Por consiguiente, un aumento del diámetro de partícula o una modificación de la porosidad del lecho puede reducir el área interfacial volumétrica disponible para el intercambio térmico.

Dado que:

```math
H_{gs}=h_{gs}a_{gs}
```

Una reducción del área interfacial efectiva, dependiendo también de la variación del coeficiente convectivo, podría disminuir el intercambio térmico entre ambas fases y favorecer la aparición de diferencias de temperatura más significativas.

En este contexto, se propone evaluar materiales adsorbentes con menor superficie específica, diferentes tamaños de partícula, distintas estructuras porosas y menores conductividades térmicas, distinguiendo explícitamente la superficie interna disponible para la adsorción del área interfacial efectiva utilizada para representar el intercambio térmico gas–sólido.

Una menor superficie específica interna no garantiza por sí sola un mayor grado de no equilibrio térmico, puesto que también modifica la capacidad de adsorción y la cantidad de energía liberada durante el proceso.

El objetivo de esta línea de investigación consiste en identificar materiales y condiciones bajo los cuales la hipótesis de equilibrio térmico local pueda resultar insuficiente y la formulación LTNE proporcione una mejora predictiva más significativa.

#### 10.2. Determinación de las condiciones de validez del LTE

Se propone realizar un análisis paramétrico del coeficiente volumétrico de intercambio térmico, las propiedades físicas del adsorbente y las condiciones de operación.

Una aproximación para caracterizar el tiempo de relajación térmica entre ambas fases, considerando exclusivamente el intercambio interfacial y propiedades constantes, corresponde a:

```math
\tau_{gs}=
\left[
H_{gs}
\left(
\frac{1}{C_g}+
\frac{1}{C_s}
\right)
\right]^{-1}
```

Donde:

```math
C_g=\varepsilon_b\rho_gc_{v,g}
```

```math
C_s=(1-\varepsilon_b)\rho_sc_{p,s}
```

La comparación entre el tiempo de relajación térmica y los tiempos característicos de los procesos de adsorción, alimentación y transporte de energía permitiría establecer criterios para determinar cuándo resulta apropiado utilizar una formulación LTE o LTNE.

Adicionalmente, se propone estudiar diferentes velocidades de carga, presiones de operación, temperaturas iniciales y condiciones de refrigeración, incluyendo sistemas sin refrigeración externa activa.

Esto permitiría identificar situaciones en las cuales el intercambio térmico interfacial resulte insuficiente para compensar las diferencias en la generación y acumulación de energía entre ambas fases.

#### 10.3. Ampliación de la validación experimental

Se propone identificar estudios experimentales que permitan medir independientemente las temperaturas de la fase gaseosa y del adsorbente sólido durante procesos dinámicos de carga y descarga.

La disponibilidad de estos datos permitiría validar directamente las predicciones del modelo LTNE y evaluar si las diferencias térmicas obtenidas numéricamente representan adecuadamente el comportamiento físico del sistema.

Asimismo, se propone realizar comparaciones con otros materiales adsorbentes, incluyendo MOF-5 y diferentes carbones activados, con el objetivo de ampliar el rango de aplicación del modelo.

#### 10.4. Reformulación termodinámica del balance energético

La interacción observada entre la conductividad térmica efectiva y el trabajo de presión evidencia la necesidad de revisar la consistencia termodinámica de las formulaciones energéticas implementadas.

Se propone incorporar una descripción más completa de las propiedades termodinámicas del hidrógeno, considerando:

- Capacidades caloríficas dependientes de presión y temperatura.
- Relaciones termodinámicas consistentes con la ecuación de estado de gas real.
- Formulación de las isotermas de adsorción en función de la fugacidad.
- Revisión del trabajo de presión y de los términos de transporte de entalpía.
- Evaluación de posibles compensaciones de errores entre mecanismos energéticos.

Estas modificaciones podrían permitir mejorar simultáneamente las predicciones térmicas y de presión.

#### 10.5. Optimización multicriterio y rendimiento computacional

Se propone ampliar la metodología de selección de configuraciones mediante una optimización multicriterio que considere simultáneamente el error térmico, el error de presión, la conservación de masa y el costo computacional.

La construcción de un frente de Pareto permitiría identificar configuraciones que presenten diferentes compromisos entre precisión y complejidad, evitando seleccionar una formulación únicamente por su desempeño térmico.

Asimismo, se propone comparar el costo computacional de formulaciones LTE y LTNE físicamente equivalentes, con el objetivo de determinar si el incremento en la complejidad del modelo se encuentra justificado por las mejoras obtenidas.

Finalmente, la estructura modular desarrollada constituye una base para incorporar nuevos materiales, correlaciones y mecanismos físicos, permitiendo extender el estudio hacia sistemas de almacenamiento de hidrógeno donde las hipótesis de equilibrio térmico local puedan presentar mayores limitaciones.


## Modelo físico, matemático y numérico

La descripción detallada del modelo físico, las ecuaciones
constitutivas, los supuestos de modelación, los métodos
numéricos y sus respectivas referencias bibliográficas
se encuentran disponibles en el siguiente documento:

[Modelo físico, matemático y numérico](modelo_final.md).

## Referencias bibliográficas

Conradie, K. (s. f.). *HydrogenAdsorption.jl* [Código fuente en Julia, versión 0.1.0; repositorio original]. GitHub. https://github.com/Kieraan/HydrogenAdsorption.jl

Conradie, K., Blanco, E., & Huerta, F. (2026).
A realistic one-dimensional heat transfer model of hydrogen charge-discharge cycles in storage tanks with porous adsorbents. *SSRN*.
https://doi.org/10.2139/ssrn.6214568

Gunn, D. J. (1978).
Transfer of heat or mass to particles in fixed and fluidised beds.
*International Journal of Heat and Mass Transfer, 21*(4), 467–476.
https://doi.org/10.1016/0017-9310(78)90080-7

Hindmarsh, A. C., Brown, P. N., Grant, K. E., Lee, S. L., Serban, R., Shumaker, D. E., & Woodward, C. S. (2005). SUNDIALS: Suite of nonlinear and differential/algebraic equation solvers. *ACM Transactions on Mathematical Software, 31*(3), 363–396. https://doi.org/10.1145/1089014.1089020

International Energy Agency (IEA). (2025). *Global Hydrogen Review 2025*. https://www.iea.org/reports/global-hydrogen-review-2025

Lamari, M., Aoufi, A., & Malbrunot, P. (2000). Thermal effects in dynamic storage of hydrogen by adsorption. *AIChE Journal, 46*(3), 632–646. https://doi.org/10.1002/aic.690460322

Lemmon, E. W., Huber, M. L., & Leachman, J. W. (2008).
Revised standardized equation for hydrogen gas densities for fuel consumption applications.
*Journal of Research of the National Institute of Standards and Technology, 113*(6), 341–350.
https://doi.org/10.6028/jres.113.028

Nuske, P., Ronneberger, O., Karadimitriou, N. K., Helmig, R., & Hassanizadeh, S. M. (2015).
Modeling two-phase flow in a micro-model with local thermal non-equilibrium on the Darcy scale.
*International Journal of Heat and Mass Transfer, 88*, 822–835.
https://doi.org/10.1016/j.ijheatmasstransfer.2015.04.057

Wakao, N., Kaguei, S., & Funazkri, T. (1979).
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
## Declaración de uso de IA

**Nombre:** Joaquín Trujillo   
**Proyecto:** P07 
**Fecha:** 09/12/2026

### Usos de inteligencia artificial

- [ ] No usé IA en este proyecto.
- [x] Usé IA para escribir, depurar o modificar el código.
- [x] Usé IA para documentar el código (comentarios, docstrings, instrucciones de ejecución).
- [x] Usé IA para elaborar o mejorar figuras o el esquema físico.
- [x] Usé IA para mejorar la estructura o la redacción del texto (uso desaconsejado; detalle abajo).
- [x] Otro uso (detalle abajo).

### Herramientas utilizadas y verificación

| Herramienta (nombre y versión) | Para qué se usó | Archivos o secciones afectadas | Cómo verifiqué el resultado |
|---|---|---|---|
| ChatGPT (GPT-6.2) | Desarrollo, modificación y depuración del código en Julia. | `HydrogenAdsorption_LTNE/` | Ejecución del código, revisión y corrección de errores. |
| ChatGPT (GPT-6.2) | Implementación del modelo LTNE y de los mecanismos físicos adicionales. | Código fuente del modelo. | Revisión de las ecuaciones implementadas y comparación con el modelo original. |
| ChatGPT (GPT-6.2) | Evaluación e implementación de alternativas físicas y relaciones constitutivas. | Módulos de transferencia de calor, masa y propiedades termofísicas. | Comparación de las distintas configuraciones y revisión de las referencias originales. |
| ChatGPT (GPT-6.2) | Verificación numérica y desarrollo de pruebas del modelo. | Archivos de pruebas y balances de conservación. | Ejecución de pruebas individuales y revisión de los resultados numéricos. |
| ChatGPT (GPT-6.2) | Implementación de procedimientos de validación y comparación con datos de referencia. | `validation_data/` y rutinas de cálculo de errores. | Comparación de curvas de temperatura, presión y métricas de error. |
| ChatGPT (GPT-6.2) | Automatización de la búsqueda de las 288 configuraciones y selección de las diez mejores. | `buscar_top10.ps1` y `outputs/`. | Ejecución de las simulaciones y revisión de los resultados obtenidos. |
| ChatGPT (GPT-6.2) | Búsqueda, organización y traducción de bibliografía científica. | Referencias bibliográficas y fundamentos del modelo. | Consulta de las publicaciones originales disponibles y selección según su pertinencia. |
| ChatGPT (GPT-6.2) | Detección de posibles errores en la transcripción de ecuaciones, parámetros y datos desde las referencias bibliográficas. Identificación de inconsistencias en las citas y mejora del formato Markdown para GitHub. | `README.md` y `modelo_final.md`. | Contraste de las observaciones entregadas por la IA con las publicaciones originales y los resultados del modelo, conservando la redacción y el contenido técnico propio. |
| ChatGPT (GPT-6.2) | Creación y mejora del esquema visual del sistema físico. | Esquema físico del modelo. | Revisión de la representación de los flujos, mecanismos físicos y nomenclatura utilizada. |
| ChatGPT (GPT-6.2) | Recordar y recopilar las distintas líneas de investigación exploradas durante el proyecto, especialmente aquellas que se alejaron del objetivo original. | Reflexión personal sobre el uso de IA (`README.md`), únicamente como recordatorio de las conversaciones previas. | Contraste con mi propia experiencia y las investigaciones realizadas durante el proyecto. |

### a) Prompts o conversaciones utilizados

Para el uso de IA relacionado con el código, se indican la herramienta y su finalidad en la tabla anterior, sin necesidad de adjuntar los prompts correspondientes.

Para los demás usos de IA, se adjunta una recopilación parcial de conversaciones y resúmenes en la carpeta `ia/`, cuyos enlaces se indican en el apartado b).



### b) Cómo se utilizó la información entregada por la IA para mejorar la entrega

La IA se utilizó como herramienta de apoyo para explorar formulaciones alternativas del modelo LTNE, implementar y depurar modificaciones en el código, organizar las pruebas numéricas y facilitar la comparación de las configuraciones evaluadas. También se utilizó para apoyar la búsqueda bibliográfica, revisar la presentación de las ecuaciones, mejorar la estructura y redacción de la documentación y representar el esquema físico del sistema. Se utilizó además como apoyo en la interpretación de los resultados y en la identificación de limitaciones del modelo.

Debido a la extensión y cantidad de conversaciones mantenidas durante el desarrollo del proyecto, se adjunta en la carpeta `ia/` una recopilación parcial de las conversaciones y resúmenes representativos de los usos declarados anteriormente:

- [Resumen de bibliografía solicitada](ia/Resumen%20bibliograf%C3%ADa%20solicitada.pdf).
- [Comprobación de fórmulas, parámetros y datos](ia/Revisar%20f%C3%B3rmulas%20y%20datos.pdf).
- [Creación del esquema visual del sistema](ia/Esquema%20visual%20del%20sistema.pdf).
- [Recopilación de las desviaciones respecto del objetivo del proyecto](ia/Evaluar%20desv%C3%ADo%20del%20objetivo.pdf).

Estos documentos no constituyen un registro exhaustivo de todas las interacciones mantenidas con la IA durante el proyecto, sino una selección representativa de ellas.

### c) Reflexión personal sobre el uso de IA

En general, considero que las respuestas de la IA fueron de buena calidad y que su utilización permitió agilizar considerablemente la implementación del código, la búsqueda bibliográfica y la comprensión de los fenómenos físicos involucrados. En términos de precisión, exactitud y especificidad, las respuestas fueron generalmente satisfactorias, aunque fue necesario contrastar las formulaciones matemáticas, las correlaciones y los parámetros utilizados con las fuentes bibliográficas originales. Sin embargo, la principal dificultad que experimenté durante el proyecto no estuvo necesariamente relacionada con la calidad de las respuestas de la IA, sino con mi forma de utilizarla. Personalmente, no cuento con un método de estudio estructurado y reconozco que tengo dificultades para organizarme, administrar mi tiempo y establecer prioridades. Esto, sumado a que tengo TDAH y suelo entusiasmarme bastante con nuevas ideas, generó una dinámica de trabajo en la que constantemente ampliaba el alcance del proyecto en lugar de cerrar las etapas que ya había comenzado. Cada vez que planteaba una idea, la IA desarrollaba su potencial, proponía nuevas formulaciones, entregaba bibliografía y sugería posibles aplicaciones, lo que despertaba aún más mi interés y generaba nuevas preguntas. El problema no era que estas ideas fueran necesariamente malas o que las respuestas fueran incorrectas, sino que muchas de ellas, pese a tener un fundamento científico y un potencial interesante, no eran realistas considerando los objetivos y los tiempos disponibles. Por ejemplo, durante el desarrollo del proyecto llegué a investigar la integración térmica con hidrógeno líquido, el aprovechamiento del calor latente durante su regasificación, la optimización de geometrías de tanques, los sistemas de almacenamiento en cascada e incluso la optimización económica de plantas de hidrógeno. Si bien esto evidencia una limitación de la IA para contextualizar sus recomendaciones en función de los recursos disponibles, considero que la responsabilidad fue principalmente mía, ya que tampoco establecí límites claros ni evalué adecuadamente el costo de oportunidad de continuar explorando estas ideas. Probablemente, sin la IA, nunca habría dedicado tanto tiempo a pensar e investigar muchas de estas propuestas, debido a que la dificultad de acceder a la información y desarrollar cada idea habría actuado como un filtro natural. Paradójicamente, una parte importante del tiempo que ahorré utilizando la IA para programar la terminé invirtiendo en investigaciones cuyo aporte al resultado final fue marginal o inexistente. Para corregir esta situación, durante la etapa final del proyecto volví a centrarme en los objetivos originales, priorizando la implementación, verificación y comparación del modelo LTNE con el modelo LTE de referencia, y dejando otras propuestas como posibles líneas de investigación futura. Esta experiencia me permitió comprender que la IA no solo amplifica las capacidades del usuario, sino también sus hábitos de trabajo y sus dificultades. En mi caso, potenció tanto mi curiosidad y capacidad de generar ideas como mi tendencia a dispersarme y mi falta de organización. Por lo tanto, más que atribuir estas dificultades a la herramienta, considero que debo mejorar mi método de estudio, mi planificación y mi capacidad de establecer prioridades para aprovecharla de manera eficiente. Uno de los principales aprendizajes que obtuve de este proyecto es que tener la capacidad de investigar más, desarrollar modelos más complejos y acceder rápidamente a una gran cantidad de información no implica necesariamente estar avanzando de manera más eficiente hacia el objetivo planteado.

### Declaración de autoría

Declaro que el texto de esta entrega es de mi autoría, que la información anterior es completa y veraz, y que puedo explicar todo el código entregado.
**Firma:** ![Firma](firma/firma.jpeg)
