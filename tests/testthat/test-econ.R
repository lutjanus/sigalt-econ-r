test_that("Monte Carlo example config", {
  cfg <- system.file("examples", "econ_config.yaml", package = "sigaltEcon")
  if (cfg == "") cfg <- file.path("..", "..", "inst", "examples", "econ_config.yaml")
  r <- run_montecarlo(cfg, n = 5000)
  d <- r$draws; q <- r$summary
  vd <- d$boats * d$trips_per_boat * d$tourists_per_trip
  expect_true(all(d$visitors_day <= 2000 + 1e-9)); expect_true(any(vd > 2000))
  expect_equal(q["shorter_season_exposure", "median"], 0.2 * q["baseline", "median"], tolerance = 0.02)
  expect_lt(q["ssp126_proportional", "median"], q["baseline", "median"])
  expect_false("season_days" %in% tornado(d, "baseline", names(yaml::yaml.load(paste(readLines(cfg, encoding = "UTF-8", warn = FALSE), collapse = "\n"))$parameters))$parameter)
})

test_that("triangular and PERT samplers have the right means", {
  set.seed(3)
  expect_equal(mean(sample_dist(list(dist = "triangular", low = 0, mode = 1, high = 5), 2e5)), 2, tolerance = 0.01)
  expect_equal(mean(sample_dist(list(dist = "pert", low = 0, mode = 1, high = 5), 2e5)), (0 + 4 + 5) / 6, tolerance = 0.01)
})
