toads <- inv_occurrence(cane_toad, lon = lon, lat = lat, time = year, species = species)

test_that("inv_advise() recommends an analysis for each question", {
  for (q in c("spread", "lag", "establishment", "dispersal", "detection", "impact")) {
    a <- inv_advise(toads, q)
    expect_s3_class(a, "inv_advice")
    expect_gt(nrow(a$advice), 1)
  }
  expect_true(any(grepl("recording effort", inv_advise(toads)$checks$meaning)))
  expect_error(inv_advise(1:3), "data frame")
  expect_message(print(inv_advise(toads)), "tidyvisor")
})

test_that("inv_interpret() explains spread, lags, establishment and kernels", {
  sites <- cane_toad_releases[c("lon", "lat")]
  s <- inv_interpret(inv_spread_rate(toads, origin = sites, quantile = 0.95))
  expect_match(s$sections$Spread[1], "front advanced 17.7 km")
  expect_true(any(grepl("nearest of 5", s$sections$Spread)))
  l <- inv_interpret(inv_lag_phase(toads))
  expect_true(any(grepl("not a lag phase", l$sections$`Lag phase`)))
  expect_true(any(grepl("1937.4", l$sections$`Lag phase`)))
  e <- inv_interpret(inv_establishment_prob(inv_introductions, established, propagule_size, model = "weibull"))
  expect_true(any(grepl("n50", e$sections$Establishment)))
  k <- inv_interpret(inv_dispersal_kernel(inv_dispersal, distance_m))
  expect_true(any(grepl("weibull", k$sections$Dispersal)))
  expect_error(inv_interpret(1), "cannot explain")
  expect_message(print(s), "what the results show")
})
