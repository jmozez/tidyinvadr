# Gallery

Every plot tidyinvadr draws, with the code. All are ggplot2 objects.

``` r

library(tidyinvadr)
library(ggplot2)
toads <- inv_occurrence(cane_toad, lon = lon, lat = lat, time = year, species = species)
```

## Occurrence records

``` r

autoplot(toads)
```

![](gallery_files/figure-html/occ-1.png)

## Spread of the range front

``` r

autoplot(inv_spread_rate(toads,
  origin = cane_toad_releases[c("lon", "lat")], quantile = 0.95
))
```

![](gallery_files/figure-html/spread-1.png)

## Lag phase

``` r

autoplot(inv_lag_phase(toads))
```

![](gallery_files/figure-html/lag-1.png)

## Establishment and propagule pressure

``` r

autoplot(inv_establishment_prob(inv_introductions, established, propagule_size, model = "weibull"))
```

![](gallery_files/figure-html/establishment-1.png)

## Dispersal kernels

``` r

kern <- inv_dispersal_kernel(inv_dispersal, distance_m)
autoplot(kern)
```

![](gallery_files/figure-html/kernel-1.png)

``` r

autoplot(kern, type = "tail")
```

![](gallery_files/figure-html/kernel-2.png)

## Spatial block cross-validation

Folds for species distribution models, blocked in space so that test
points are not next to training points:

``` r

set.seed(1)
autoplot(inv_spatial_block_cv(inv_sdm_data, lon = lon, lat = lat, v = 5, block_size = 1.5))
```

![](gallery_files/figure-html/blocks-1.png)
