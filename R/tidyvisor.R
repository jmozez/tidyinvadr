# nolint start: line_length_linter. Advice strings read better unbroken.
#' Statistical advice and interpretation for invasion biology
#'
#' `inv_advise()` advises on invasion data before the analysis: which method
#' answers the question, what to check first and the code to run.
#' `inv_interpret()` explains a result in plain sentences, says what to do
#' next (and what not to), and how to report it in a paper.
#'
#' With the tidyvisor package installed, `tidyvisor::tidyvisor()` hands
#' invasion data and results to these functions, so the same statistical
#' advisor covers every package of the family. tidyinvasion does not need
#' tidyvisor.
#'
#' Questions:
#' * `"spread"`: how fast is the range expanding?
#' * `"lag"`: was there a lag phase before the expansion?
#' * `"establishment"`: how does establishment depend on propagule pressure?
#' * `"dispersal"`: which dispersal kernel fits the distances?
#' * `"detection"`: how likely is a survey to detect the species?
#' * `"impact"`: how severe are the impacts (EICAT)?
#'
#' @param x A data frame (to be advised) or a tidyinvasion result (to be
#'   interpreted).
#' @param question What is asked (see above).
#' @param ... Not used.
#' @return An `inv_advice` or an `inv_interpretation` object, printed as
#'   sentences, with the advice in its `sections`.
#' @examples
#' toads <- inv_occurrence(cane_toad,
#'   lon = lon, lat = lat, time = year,
#'   species = species
#' )
#' inv_advise(toads, "spread")
#' inv_interpret(inv_spread_rate(toads,
#'   origin = cane_toad_releases[c("lon", "lat")]
#' ))
#' @export
inv_advise <- function(x, question = c("spread", "lag", "establishment", "dispersal", "detection", "impact"), ...) {
  question <- rlang::arg_match(question)
  if (!is.data.frame(x)) cli::cli_abort("{.arg x} must be a data frame.")
  ck <- new.env()
  ck$rows <- list(inv_check("Records", nrow(x)))
  add <- function(check, value, meaning = "") ck$rows[[length(ck$rows) + 1]] <- inv_check(check, value, meaning)
  if (inherits(x, "inv_occurrence")) {
    tm <- inv_meta(x)$time
    if (!is.null(tm) && tm %in% names(x)) {
      yrs <- x[[tm]]
      add(
        "Time span", sprintf("%s to %s (%d time steps with records)", min(yrs, na.rm = TRUE), max(yrs, na.rm = TRUE), length(unique(yrs))),
        "occurrence records grow with recording effort as well as with the invasion: a front built from the farthest records is more robust than counts"
      )
    }
  }
  if (anyNA(x)) add("Missing values", sum(is.na(x)))
  step <- function(s, rec, why, code = "") tibble::tibble(step = s, recommendation = rec, reason = why, code = code)
  adv <- switch(question,
    spread = rbind(
      step("Clean", "Remove records with large coordinate uncertainty and duplicates", "One stray record far beyond the front inflates the rate.", ""),
      step("Origins", "Every introduction site, not only the first", "With releases at several sites, distances from one origin make the front jump to the farthest site and understate the spread rate; give all sites and the distance is to the nearest.", ""),
      step("Estimate", "Front distance from the nearest origin over time, using an upper quantile", "The 95th percentile of distances tracks the front while ignoring isolated outliers; the slope is the spread rate.", "inv_spread_rate(occ, origin = sites[c(\"lon\", \"lat\")], quantile = 0.95)"),
      step("Compare", "Compare with Skellam's diffusion prediction", "A rate faster than reaction-diffusion predicts points to long-distance (human-assisted) dispersal.", "inv_reaction_diffusion(...)")
    ),
    lag = rbind(
      step("Fit", "One-phase against two-phase (broken-stick) growth", "A lag needs slow growth followed by faster growth, and better support for two phases (lower AIC).", "inv_lag_phase(occ)"),
      step("Check", "Recording effort", "Records rise when people start looking; a 'lag' may be a lag in recording.", "")
    ),
    establishment = rbind(
      step("Fit", "Dose-response of establishment on propagule size", "The Weibull (or exponential) model gives n50, the propagule size at which half of introductions establish.", "inv_establishment_prob(data, established, propagule_size, model = \"weibull\")"),
      step("Check", "Compare models by AIC and look at the fitted curve", "", "autoplot(fit)")
    ),
    dispersal = rbind(
      step("Fit", "Compare kernel families by AIC", "Families that fit the bulk equally well can differ in the tail, which drives spread.", "inv_dispersal_kernel(data, distance)"),
      step("Report", "Mean and 99th-percentile distance from each well-supported family", "Long-distance dispersal sets the spread rate; report the tail, not only the mean.", "autoplot(kernel, type = \"tail\")")
    ),
    detection = rbind(
      step("Design", "Repeat visits to the same sites within a season", "Detection probability is estimated from repeated visits while occupancy is assumed not to change.", ""),
      step("Estimate", "Single-season occupancy model", "Naive occupancy (sites where it was seen) underestimates true occupancy when detection is imperfect.", "inv_detection_prob(data, surveys = starts_with(\"visit\"), .by = habitat)"),
      step("Plan", "Surveys needed for 95% confidence of absence", "Use the estimate to plan surveillance effort.", "")
    ),
    impact = rbind(
      step("Score", "EICAT category from the most severe documented impact", "EICAT uses the maximum impact with its confidence, not the average.", "inv_eicat_score(...)"),
      step("Report", "The category with the confidence and the mechanism", "", "")
    )
  )
  structure(list(question = question, checks = do.call(rbind, ck$rows), advice = adv), class = "inv_advice")
}

inv_check <- function(check, value, meaning = "") tibble::tibble(check = check, value = as.character(value), meaning = meaning)

#' @export
print.inv_advice <- function(x, ...) {
  cli::cli_h1(paste("tidyvisor:", x$question))
  cli::cli_h2("What the data show")
  for (i in seq_len(nrow(x$checks))) {
    r <- x$checks[i, ]
    note <- if (nzchar(r$meaning)) paste0(" - ", r$meaning) else ""
    cli::cli_bullets(c("*" = gsub("([{}])", "\\1\\1", paste0(r$check, ": ", r$value, note))))
  }
  cli::cli_h2("Recommended")
  for (i in seq_len(nrow(x$advice))) {
    r <- x$advice[i, ]
    cli::cli_text("{.strong {r$step}}: {r$recommendation}")
    if (nzchar(r$reason)) cli::cli_text("  {.emph {r$reason}}")
    if (nzchar(r$code)) cli::cli_code(strsplit(r$code, "\n")[[1]])
  }
  invisible(x)
}

#' @rdname inv_advise
#' @export
inv_interpret <- function(x, ...) UseMethod("inv_interpret")

#' @export
inv_interpret.default <- function(x, ...) {
  cli::cli_abort(c(
    "tidyinvasion cannot explain an object of class {.cls {class(x)}}.",
    i = "It explains the results of {.fn inv_spread_rate}, {.fn inv_lag_phase}, {.fn inv_establishment_prob} and {.fn inv_dispersal_kernel}."
  ))
}

inv_num <- function(x) trimws(formatC(signif(x, 3), digits = 3, format = "fg"))
inv_time <- function(x) format(round(x, 1), nsmall = 1)
inv_p <- function(p) if (is.na(p)) "p = NA" else if (p < 0.001) "p < 0.001" else sprintf("p = %.3f", p)
inv_fig_rules <- "Figure style for journals: one column (about 85 mm); axes with units; a colour-blind-safe palette; intervals defined in the caption; text at least 8 pt; vector PDF."
inv_methods <- function(what) sprintf("Methods: %s, and the software (R %s, tidyinvasion %s; citation(\"tidyinvasion\")).", what, paste(R.version$major, R.version$minor, sep = "."), as.character(utils::packageVersion("tidyinvasion")))

inv_interp <- function(sections, after = NULL, paper = NULL) {
  sections$`What to do next` <- after
  sections$`For the paper` <- paper
  structure(list(sections = sections), class = "inv_interpretation")
}

#' @export
print.inv_interpretation <- function(x, ...) {
  cli::cli_h1("tidyvisor: what the results show")
  for (s in names(x$sections)) {
    cli::cli_h2(s)
    for (line in x$sections[[s]]) cli::cli_bullets(c("*" = gsub("([{}])", "\\1\\1", line)))
  }
  invisible(x)
}

#' @export
inv_interpret.inv_spread <- function(x, ...) {
  g <- generics::glance(x)
  u <- inv_meta(x)$units
  lines <- c(
    sprintf("The front advanced %s %s per year (95%% CI %s to %s; R^2 = %s, %s, %d time steps).", inv_num(g$rate_km), u, inv_num(g$conf.low), inv_num(g$conf.high), inv_num(g$r.squared), inv_p(g$p.value), g$n),
    if (g$r.squared < 0.7) "The straight line explains the front poorly: if the species was released at several sites, give them all as origin; otherwise the rate probably changed over time, so fit shorter periods or look for a lag phase (inv_lag_phase()).",
    if (!is.null(g$n_origins) && g$n_origins > 1) sprintf("Distances are to the nearest of %d introduction sites.", g$n_origins)
  )
  after <- c(
    "Plot the front over time (autoplot(spread)) and check the line follows it; a front that speeds up suggests evolving dispersal (as in the cane toad) or human transport.",
    "Compare the rate with Skellam's diffusion prediction (inv_reaction_diffusion()) to judge whether long-distance dispersal is needed to explain it.",
    "Records reflect where people look: compare with a sampling-effort layer before reading slow-downs as biology."
  )
  paper <- c(
    sprintf("Results: 'The range front expanded at %s %s per year (95%% CI %s to %s).'", inv_num(g$rate_km), u, inv_num(g$conf.low), inv_num(g$conf.high)),
    "Figure: front distance against time with the fitted line: autoplot(spread)", inv_fig_rules,
    inv_methods("the origin, the quantile used for the front, record cleaning and thinning, and the regression")
  )
  inv_interp(list(Spread = Filter(Negate(is.null), lines)), after, paper)
}

#' @export
inv_interpret.inv_lag <- function(x, ...) {
  d_aic <- x$aic_single - x$aic_two_phase
  two <- d_aic > 2
  lines <- c(
    sprintf("A two-phase model is %s supported than one phase (delta AIC = %s), with a break at %s.", if (two) "better" else "not better", inv_num(d_aic), inv_time(x$breakpoint)),
    if (x$lag_detected) {
      sprintf("Growth was slow until %s (rate %s), then faster (rate %s): a lag phase of %s time units.", inv_time(x$breakpoint), inv_num(x$rate_lag), inv_num(x$rate_expansion), inv_num(x$breakpoint - x$start))
    } else if (identical(x$pattern, "slowdown") || two) {
      sprintf("But growth was faster before the break (rate %s) than after it (rate %s): the population slowed, it did not lag. This is not a lag phase.", inv_num(x$rate_lag), inv_num(x$rate_expansion))
    } else {
      "There is no evidence of a lag phase."
    }
  )
  after <- c(
    if (x$breakpoint - x$start < 3) "The break falls in the first few time steps, where records are sparse: it may reflect early recording, not the invasion.",
    "Check whether recording effort changed at the break (new surveys, citizen science) before interpreting it."
  )
  paper <- c(
    "Results: report both models' AIC, the break point and the growth rates before and after it.",
    "Figure: log records against time with both phases: autoplot(lag)", inv_fig_rules,
    inv_methods("the broken-stick model, the minimum points per phase, the AIC threshold")
  )
  inv_interp(list(`Lag phase` = lines), Filter(Negate(is.null), after), paper)
}

#' @export
inv_interpret.inv_establishment <- function(x, ...) {
  g <- generics::glance(x)
  lines <- c(
    sprintf("%s model of establishment from %d introductions: half of introductions establish at a propagule size of %s (n50).", g$model, g$n, inv_num(g$n50)),
    if (!g$converged) "The fit did not converge: check the data and try another model."
  )
  after <- c(
    "Compare models (exponential, Weibull, logistic) by AIC before reporting n50.",
    "Propagule pressure is confounded with pathway and species: model them together where the data allow."
  )
  paper <- c(
    sprintf("Results: 'Half of introductions established at about %s individuals (n50).'", inv_num(g$n50)),
    "Figure: probability of establishment against propagule size, with the fitted curve and the observed outcomes.", inv_fig_rules,
    inv_methods("the dose-response model (Leung et al. 2004) and how establishment was defined")
  )
  inv_interp(list(Establishment = Filter(Negate(is.null), lines)), after, paper)
}

#' @export
inv_interpret.inv_kernel <- function(x, ...) {
  g <- generics::glance(x)
  g <- g[order(g$AIC), ]
  good <- g[g$delta_AIC <= 2, ]
  lines <- c(
    sprintf("Best supported: %s (AIC weight %s).", paste(good$family, collapse = " and "), paste(inv_num(good$weight), collapse = " and ")),
    sprintf("%s: mean distance %s, 99th percentile %s.", good$family, inv_num(good$mean_distance), inv_num(good$q99_distance))
  )
  after <- c(
    if (nrow(good) > 1) "Several families fit equally well but differ in the tail: report the tail (99th percentile) from each, since the tail sets the speed of spread.",
    "Plot the tails on a log scale (autoplot(kernel, type = \"tail\")) to see where the families part."
  )
  paper <- c(
    sprintf("Results: 'Dispersal distances were best described by a %s kernel (mean %s, 99th percentile %s).'", good$family[1], inv_num(good$mean_distance[1]), inv_num(good$q99_distance[1])),
    "Figure: the observed distances with the fitted kernels: autoplot(kernel)", inv_fig_rules,
    inv_methods("the kernel families, maximum likelihood fitting and model selection by AIC")
  )
  inv_interp(list(Dispersal = lines), Filter(Negate(is.null), after), paper)
}
# nolint end
