# Statistical advice and interpretation for invasion biology

`inv_advise()` advises on invasion data before the analysis: which
method answers the question, what to check first and the code to run.
`inv_interpret()` explains a result in plain sentences, says what to do
next (and what not to), and how to report it in a paper.

## Usage

``` r
inv_advise(
  x,
  question = c("spread", "lag", "establishment", "dispersal", "detection", "impact"),
  ...
)

inv_interpret(x, ...)
```

## Arguments

- x:

  A data frame (to be advised) or a tidyinvadr result (to be
  interpreted).

- question:

  What is asked (see above).

- ...:

  Not used.

## Value

An `inv_advice` or an `inv_interpretation` object, printed as sentences,
with the advice in its `sections`.

## Details

With the tidyvisor package installed, `tidyvisor::tidyvisor()` hands
invasion data and results to these functions, so the same statistical
advisor covers every package of the family. tidyinvadr does not need
tidyvisor.

Questions:

- `"spread"`: how fast is the range expanding?

- `"lag"`: was there a lag phase before the expansion?

- `"establishment"`: how does establishment depend on propagule
  pressure?

- `"dispersal"`: which dispersal kernel fits the distances?

- `"detection"`: how likely is a survey to detect the species?

- `"impact"`: how severe are the impacts (EICAT)?

## Examples

``` r
toads <- inv_occurrence(cane_toad,
  lon = lon, lat = lat, time = year,
  species = species
)
inv_advise(toads, "spread")
#> 
#> ── tidyvisor: spread ───────────────────────────────────────────────────────────
#> 
#> ── What the data show ──
#> 
#> • Records: 6680
#> • Time span: 1935 to 2024 (90 time steps with records) - occurrence records
#>   grow with recording effort as well as with the invasion: a front built from
#>   the farthest records is more robust than counts
#> • Missing values: 2682
#> 
#> ── Recommended ──
#> 
#> Clean: Remove records with large coordinate uncertainty and duplicates
#> One stray record far beyond the front inflates the rate.
#> Origins: Every introduction site, not only the first
#> With releases at several sites, distances from one origin make the front jump
#> to the farthest site and understate the spread rate; give all sites and the
#> distance is to the nearest.
#> Estimate: Front distance from the nearest origin over time, using an upper
#> quantile
#> The 95th percentile of distances tracks the front while ignoring isolated
#> outliers; the slope is the spread rate.
#> inv_spread_rate(occ, origin = sites[c("lon", "lat")], quantile = 0.95)
#> Compare: Compare with Skellam's diffusion prediction
#> A rate faster than reaction-diffusion predicts points to long-distance
#> (human-assisted) dispersal.
#> inv_reaction_diffusion(...)
inv_interpret(inv_spread_rate(toads,
  origin = cane_toad_releases[c("lon", "lat")]
))
#> 
#> ── tidyvisor: what the results show ────────────────────────────────────────────
#> 
#> ── Spread ──
#> 
#> • The front advanced 41.6 km per year (95% CI 39.2 to 44.1; R^2 = 0.93, p <
#>   0.001, 90 time steps).
#> • Distances are to the nearest of 5 introduction sites.
#> 
#> ── What to do next ──
#> 
#> • Plot the front over time (autoplot(spread)) and check the line follows it; a
#>   front that speeds up suggests evolving dispersal (as in the cane toad) or
#>   human transport.
#> • Compare the rate with Skellam's diffusion prediction
#>   (inv_reaction_diffusion()) to judge whether long-distance dispersal is needed
#>   to explain it.
#> • Records reflect where people look: compare with a sampling-effort layer
#>   before reading slow-downs as biology.
#> 
#> ── For the paper ──
#> 
#> • Results: 'The range front expanded at 41.6 km per year (95% CI 39.2 to
#>   44.1).'
#> • Figure: front distance against time with the fitted line: autoplot(spread)
#> • Figure style for journals: one column (about 85 mm); axes with units; a
#>   colour-blind-safe palette; intervals defined in the caption; text at least 8
#>   pt; vector PDF.
#> • Methods: the origin, the quantile used for the front, record cleaning and
#>   thinning, and the regression, and the software (R 4.6.2, tidyinvadr 0.1.0;
#>   citation("tidyinvadr")).
```
