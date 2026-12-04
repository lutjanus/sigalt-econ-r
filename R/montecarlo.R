# Monte Carlo model of nature-based revenue and its exposure to habitat change, driven by the
# same YAML file as the Python version. Formulas may use the parameters, earlier formulas and
# min/max (element-wise), clip, where, exp, log, sqrt, abs, floor, ceil; ** works as power.

#' Draw n values from a distribution spec (list with dist and its parameters, or a number)
#' @export
sample_dist <- function(spec, n) {
  if (!is.list(spec)) return(rep(as.numeric(spec), n))
  d <- if (is.null(spec$dist)) "fixed" else spec$dist
  switch(d,
    fixed = rep(spec$value, n),
    uniform = stats::runif(n, spec$low, spec$high),
    normal = pmin(pmax(stats::rnorm(n, spec$mean, spec$sd), if (is.null(spec$low)) -Inf else spec$low),
                  if (is.null(spec$high)) Inf else spec$high),
    lognormal = spec$median * exp(stats::rnorm(n, 0, log(spec$gsd))),
    triangular = { a <- spec$low; m <- spec$mode; b <- spec$high; u <- stats::runif(n); fc <- (m - a) / (b - a)
                   ifelse(u < fc, a + sqrt(u * (b - a) * (m - a)), b - sqrt((1 - u) * (b - a) * (b - m))) },
    pert = { a <- spec$low; m <- spec$mode; b <- spec$high; lam <- if (is.null(spec$lambda)) 4 else spec$lambda
             a + stats::rbeta(n, 1 + lam * (m - a) / (b - a), 1 + lam * (b - m) / (b - a)) * (b - a) },
    poisson = as.numeric(stats::rpois(n, spec$mean)),
    choice = sample(as.numeric(unlist(spec$values)), n, replace = TRUE, prob = unlist(spec$p)),
    stop("unknown distribution ", d))
}

.SAFE <- list(min = pmin, max = pmax, clip = function(x, lo, hi) pmin(pmax(x, lo), hi), where = ifelse, exp = exp,
              log = log, sqrt = sqrt, abs = abs, floor = floor, ceil = ceiling)

#' Evaluate a formula string with the given variables
#' @export
evaluate_formula <- function(formula, env) {
  e <- list2env(c(.SAFE, env), parent = baseenv())
  as.numeric(eval(parse(text = formula), envir = e))
}

.RESPONSES <- list(
  proportional = function(h, p) pmax(1 + (if (is.null(p$elasticity)) 1 else p$elasticity) * h, 0),
  threshold = function(h, p) ifelse(h <= (if (is.null(p$threshold)) -0.5 else p$threshold), 1 - (if (is.null(p$drop)) 1 else p$drop), 1),
  none = function(h, p) rep(1, length(h)))

#' Run the model. Returns list(draws, summary)
#' @export
run_montecarlo <- function(cfg, n = NULL, seed = NULL) {
  if (is.character(cfg)) cfg <- yaml::yaml.load(paste(readLines(cfg, encoding = "UTF-8", warn = FALSE), collapse = "\n"))
  n <- if (is.null(n)) (if (is.null(cfg$n)) 10000 else cfg$n) else n
  set.seed(if (is.null(seed)) (if (is.null(cfg$seed)) 42 else cfg$seed) else seed)
  env <- lapply(cfg$parameters, sample_dist, n = n)
  for (k in names(cfg$formulas)) env[[k]] <- evaluate_formula(cfg$formulas[[k]], env) * rep(1, n)
  target <- if (is.null(cfg$target)) utils::tail(names(cfg$formulas), 1) else cfg$target
  results <- list(baseline = env[[target]])
  for (nm in names(cfg$scenarios)) {
    sc <- cfg$scenarios[[nm]]
    h <- sample_dist(sc$habitat_change, n)
    mult <- .RESPONSES[[if (is.null(sc$response)) "proportional" else sc$response]](h, sc)
    es <- c(env, list(demand_multiplier = mult, habitat_change = h))
    for (k in names(sc$formulas)) es[[k]] <- evaluate_formula(sc$formulas[[k]], es) * rep(1, n)
    v <- evaluate_formula(if (is.null(sc$value)) paste(target, "* demand_multiplier") else sc$value, es) * rep(1, n)
    results[[nm]] <- v; results[[paste0(nm, "_exposure")]] <- env[[target]] - v
  }
  draws <- as.data.frame(c(env, results))
  q <- t(vapply(results, function(x) c(mean = mean(x), stats::quantile(x, c(.05, .25, .5, .75, .95), type = 7)), numeric(6)))
  colnames(q) <- c("mean", "p05", "p25", "median", "p75", "p95")
  list(draws = draws, summary = as.data.frame(q))
}

#' Spearman correlation of each sampled parameter with the target (global sensitivity)
#' @export
tornado <- function(draws, target, params) {
  params <- params[vapply(params, function(p) length(unique(draws[[p]])) > 1, TRUE)]
  r <- data.frame(parameter = params, spearman_rho = vapply(params, function(p) stats::cor(draws[[p]], draws[[target]], method = "spearman"), 1))
  r[order(-abs(r$spearman_rho)), ]
}

#' Run and write summary, sensitivity and a sample of draws
#' @export
montecarlo_report <- function(config, n = NULL, seed = NULL, out = "results_econ") {
  cfg <- yaml::yaml.load(paste(readLines(config, encoding = "UTF-8", warn = FALSE), collapse = "\n"))
  r <- run_montecarlo(cfg, n, seed)
  dir.create(out, recursive = TRUE, showWarnings = FALSE)
  utils::write.csv(r$summary, file.path(out, "summary.csv"))
  utils::write.csv(tornado(r$draws, "baseline", names(cfg$parameters)), file.path(out, "sensitivity.csv"), row.names = FALSE)
  utils::write.csv(r$draws[sample(nrow(r$draws), min(nrow(r$draws), 5000)), ], file.path(out, "draws_sample.csv"), row.names = FALSE)
  r$summary
}
