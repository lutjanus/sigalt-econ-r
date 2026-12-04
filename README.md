# sigalt-econ-r

*[Leer en español](README.es.md)* · Python version: [sigalt-econ-py](https://github.com/lutjanus/sigalt-econ-py)

**Monte Carlo models of nature-based revenue and its exposure to habitat change**

Declare parameters as probability distributions and revenue as formulas in a YAML file, then add exposure scenarios that apply a demand response (proportional, threshold, none, or custom formulas such as caps or shorter seasons) to a change in habitat. Outputs quantiles and a global sensitivity ranking. Exposure is a sensitivity index, not a loss forecast.

## Installation

```r
# install.packages("remotes")
remotes::install_github("lutjanus/sigalt-econ-r")
library(sigaltEcon)
```

Dependencies: yaml.

## Usage

```r
library(sigaltEcon)
montecarlo_report(system.file("examples", "econ_config.yaml", package = "sigaltEcon"), n = 20000)
```

From the terminal:

```bash
Rscript "$(Rscript -e 'cat(system.file("scripts", "montecarlo.R", package = "sigaltEcon"))')" ...
```

Each function is documented in its source file under `R/`.

## Notes

- Same calculations as the Python version, written in R. On identical inputs both give the same numbers (checked to ~1e-7 or better for every deterministic function).
- Steps that draw random numbers (background points, folds, bootstraps, Monte Carlo) use each language's own generator, so they match in distribution, not draw by draw.
- Random Forest and BRT use the R packages randomForest and gbm (scikit-learn in Python): same settings and balancing, different implementations.
- The YAML file is the same as in Python. Formulas may use min/max (element-wise), clip, where, exp, log, sqrt, abs, floor, ceil and `**`.

## Tests

```r
testthat::test_local()   # synthetic data only
```

## Related repositories

[computer vision](https://github.com/lutjanus/sigalt-vision-py), [species distribution](https://github.com/lutjanus/sigalt-sdm-py) · [R](https://github.com/lutjanus/sigalt-sdm-r), [niche](https://github.com/lutjanus/sigalt-niche-py) · [R](https://github.com/lutjanus/sigalt-niche-r), [habitats](https://github.com/lutjanus/sigalt-habitats-py) · [R](https://github.com/lutjanus/sigalt-habitats-r), [3D meshes](https://github.com/lutjanus/sigalt-mesh3d-py) · [R](https://github.com/lutjanus/sigalt-mesh3d-r), [statistics](https://github.com/lutjanus/sigalt-stats-py) · [R](https://github.com/lutjanus/sigalt-stats-r)

## Citation and licence

MIT licence. Cite this software as in [CITATION.cff](CITATION.cff) (add the Zenodo DOI after the first release), together with the methods you used: Vose (2008) for Monte Carlo risk analysis.
