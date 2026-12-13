# Get started with tidyinvadr

tidyinvadr follows a biological invasion from introduction to impact:
how many individuals arrive, whether they establish, how fast the
population spreads, and what it does to native communities. Every
function takes a data frame and returns a tibble.

``` r

library(tidyinvadr)
library(dplyr)
library(ggplot2)
```

## The cane toad in Australia

`cane_toad` holds 6,680 real, openly licensed GBIF records of the cane
toad (*Rhinella marina*), released at Gordonvale, Queensland, in 1935.
Declare the coordinates and the time once:

``` r

toads <- inv_occurrence(cane_toad, lon = lon, lat = lat, time = year,
  species = species
)
toads
#> # A <inv_occurrence>: 6,680 × 11
#> # Coordinates:        lon, lat (EPSG:4326)
#> # Time:               year
#> # Species:            Rhinella marina
#>    gbif_id    species          year month   lon   lat state      basis_of_record
#>    <chr>      <chr>           <int> <int> <dbl> <dbl> <chr>      <chr>          
#>  1 3779737797 Rhinella marina  1935     6  146. -17.1 Queensland OCCURRENCE     
#>  2 3778768717 Rhinella marina  1936    NA  146. -17.9 Queensland OCCURRENCE     
#>  3 3778772911 Rhinella marina  1936    NA  146. -17.1 Queensland OCCURRENCE     
#>  4 3779026696 Rhinella marina  1936    NA  146. -18.6 Queensland OCCURRENCE     
#>  5 3779308017 Rhinella marina  1936    NA  146. -16.9 Queensland OCCURRENCE     
#>  6 3779431297 Rhinella marina  1936    NA  146. -18.6 Queensland OCCURRENCE     
#>  7 3779762508 Rhinella marina  1936    NA  146. -17.2 Queensland OCCURRENCE     
#>  8 3779791887 Rhinella marina  1936    NA  146. -17.5 Queensland OCCURRENCE     
#>  9 3780084613 Rhinella marina  1936    NA  146. -18.2 Queensland OCCURRENCE     
#> 10 3780306368 Rhinella marina  1936    NA  146. -16.9 Queensland OCCURRENCE     
#> # ℹ 6,670 more rows
#> # ℹ 3 more variables: coordinate_uncertainty_m <dbl>, dataset_key <chr>,
#> #   licence <chr>
```

``` r

autoplot(toads)
```

![](tidyinvadr_files/figure-html/map-1.png)

## How fast is the front moving?

Toads were first released at Gordonvale in 1935, and toads bred there
were released in four more sugar-growing districts by 1937
(`cane_toad_releases`). Measuring from Gordonvale alone would make the
front jump 1,100 km in 1937, when the Bundaberg toads are first
recorded, so each record’s distance is taken from the nearest release
site. The 95th percentile of these distances tracks the front while
ignoring stray records:

``` r

cane_toad_releases
#> # A tibble: 5 × 4
#>   site         lon   lat first_record
#>   <chr>      <dbl> <dbl>        <int>
#> 1 Gordonvale  146. -17.1         1935
#> 2 Ingham      146. -18.6         1936
#> 3 Ayr         147. -19.6         1937
#> 4 Mackay      149. -21.1         1937
#> 5 Bundaberg   152. -24.9         1937
spread <- inv_spread_rate(toads,
  origin = cane_toad_releases[c("lon", "lat")], quantile = 0.95
)
glance(spread)
#> # A tibble: 1 × 11
#>   method rate_km std.error conf.low conf.high r.squared  p.value     n origin_x
#>   <chr>    <dbl>     <dbl>    <dbl>     <dbl>     <dbl>    <dbl> <int>    <dbl>
#> 1 front     17.7     0.816     16.1      19.3     0.843 4.40e-37    90     146.
#> # ℹ 2 more variables: origin_y <dbl>, n_origins <int>
autoplot(spread)
```

![](tidyinvadr_files/figure-html/unnamed-chunk-4-1.png)

## Was there a lag phase?

``` r

lag <- inv_lag_phase(toads)
glance(lag)
#> # A tibble: 1 × 9
#>   pattern  lag_detected lag_end lag_duration doubling_time aic_single
#>   <chr>    <lgl>          <dbl>        <dbl>         <dbl>      <dbl>
#> 1 slowdown FALSE             NA           NA          12.1      -107.
#> # ℹ 3 more variables: aic_two_phase <dbl>, delta_aic <dbl>, n_times <int>
```

Two phases fit far better than one, but growth slowed after the break
rather than speeding up, so it is not a lag.
[`inv_interpret()`](https://tidyinvadr.in4metrix.dev/reference/inv_advise.md)
says so in plain words:

``` r

inv_interpret(lag)
```

## Introduction and establishment

How does the chance of establishment rise with propagule size? A Weibull
dose-response model gives n50, the propagule size at which half of
introductions establish (Leung et al. 2004):

``` r

est <- inv_establishment_prob(inv_introductions, established, propagule_size,
  model = "weibull"
)
glance(est)
#> # A tibble: 1 × 7
#>   model       n logLik   AIC   BIC   n50 converged
#>   <chr>   <int>  <dbl> <dbl> <dbl> <dbl> <lgl>    
#> 1 weibull   240  -79.7  163.  170.  16.7 TRUE
autoplot(est)
```

![](tidyinvadr_files/figure-html/unnamed-chunk-7-1.png)

## Imperfect detection

Repeat surveys separate whether a species is present from whether it was
seen (single-season occupancy):

``` r

inv_detection_prob(inv_surveys, surveys = starts_with("visit"), .by = habitat) |>
  select(habitat, naive_occupancy, psi, p, surveys_needed)
#> # A tibble: 3 × 5
#>   habitat   naive_occupancy   psi     p surveys_needed
#>   <chr>               <dbl> <dbl> <dbl>          <dbl>
#> 1 urban               0.312 0.349 0.416              6
#> 2 grassland           0.465 0.550 0.339              8
#> 3 forest              0.237 0.316 0.263             10
```

## Dispersal kernels

``` r

kern <- inv_dispersal_kernel(inv_dispersal, distance_m)
glance(kern) |> select(family, AIC, delta_AIC, mean_distance, q99_distance)
#> # A tibble: 5 × 5
#>   family        AIC delta_AIC mean_distance q99_distance
#>   <chr>       <dbl>     <dbl>         <dbl>        <dbl>
#> 1 weibull     5166.    0               68.5         442.
#> 2 lognormal   5166.    0.0808          86.3         914.
#> 3 gamma       5194.   28.3             70.4         400.
#> 4 exponential 5257.   90.5             70.4         324.
#> 5 halfnormal  5656.  490.             110.          356.
```

## Ask tidyvisor

[`inv_interpret()`](https://tidyinvadr.in4metrix.dev/reference/inv_advise.md)
explains a result, says what to check next and how to report it;
[`inv_advise()`](https://tidyinvadr.in4metrix.dev/reference/inv_advise.md)
recommends the analysis before it is run. With
[tidyvisor](https://tidyvisor.in4metrix.dev) installed, `tidyvisor()`
calls them for you.

``` r

inv_interpret(spread)
```

## Data

`cane_toad` and `cane_toad_sources` are real GBIF data (CC0 1.0 and CC
BY 4.0; credit the datasets in `cane_toad_sources`). The other example
data are simulated to show the methods.
