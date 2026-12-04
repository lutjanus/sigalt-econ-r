# sigalt-econ-r

*[Read in English](README.md)* · Versión en Python: [sigalt-econ-py](https://github.com/lutjanus/sigalt-econ-py)

**Modelos Monte Carlo de ingresos por actividades basadas en la naturaleza y su exposición al cambio de hábitat**

Declara los parámetros como distribuciones de probabilidad y el ingreso como fórmulas en un YAML, y agrega escenarios de exposición que aplican una respuesta de la demanda (proporcional, umbral, ninguna o fórmulas propias como topes o temporadas más cortas) a un cambio en el hábitat. Entrega cuantiles y un orden de sensibilidad global. La exposición es un índice de sensibilidad, no un pronóstico de pérdidas.

## Instalación

```r
# install.packages("remotes")
remotes::install_github("lutjanus/sigalt-econ-r")
library(sigaltEcon)
```

Dependencias: yaml.

## Uso

```r
library(sigaltEcon)
montecarlo_report(system.file("examples", "econ_config.yaml", package = "sigaltEcon"), n = 20000)
```

Desde la terminal:

```bash
Rscript "$(Rscript -e 'cat(system.file("scripts", "montecarlo.R", package = "sigaltEcon"))')" ...
```

Cada función está documentada en su archivo dentro de `R/`.

## Notas

- Hace los mismos cálculos que la versión en Python, escritos en R. Con los mismos datos de entrada ambas dan las mismas cifras (comprobado hasta ~1e-7 o mejor en cada función determinista).
- Los pasos con números aleatorios (puntos de fondo, particiones, bootstrap, Monte Carlo) usan el generador de cada lenguaje, así que coinciden en distribución, no valor por valor.
- Random Forest y BRT usan los paquetes randomForest y gbm de R (scikit-learn en Python): misma configuración y balanceo, distinta implementación.
- El YAML es el mismo que en Python. Las fórmulas pueden usar min/max (elemento a elemento), clip, where, exp, log, sqrt, abs, floor, ceil y `**`.

## Pruebas

```r
testthat::test_local()   # solo datos sintéticos
```

## Repositorios relacionados

[visión](https://github.com/lutjanus/sigalt-vision-py), [distribución de especies](https://github.com/lutjanus/sigalt-sdm-py) · [R](https://github.com/lutjanus/sigalt-sdm-r), [nicho](https://github.com/lutjanus/sigalt-niche-py) · [R](https://github.com/lutjanus/sigalt-niche-r), [hábitats](https://github.com/lutjanus/sigalt-habitats-py) · [R](https://github.com/lutjanus/sigalt-habitats-r), [mallas 3D](https://github.com/lutjanus/sigalt-mesh3d-py) · [R](https://github.com/lutjanus/sigalt-mesh3d-r), [estadística](https://github.com/lutjanus/sigalt-stats-py) · [R](https://github.com/lutjanus/sigalt-stats-r)

## Cita y licencia

Licencia MIT. Cita este software como indica [CITATION.cff](CITATION.cff) (agrega el DOI de Zenodo después de la primera versión), junto con los métodos que usaste: Vose (2008) for Monte Carlo risk analysis.
