# Release sites of the cane toad in Queensland, 1935 to 1937

In 1935 the cane toad (*Rhinella marina*) was released at Meringa, near
Gordonvale, and from 1935 to 1937 toads bred there were released in the
sugar-growing districts along the Queensland coast. Measure the spread
from the nearest of these sites
(`inv_spread_rate(..., origin = cane_toad_releases[c("lon", "lat")])`);
measured from Gordonvale alone, the front jumps about 1,100 km in 1937,
when the toads released at Bundaberg are first recorded, and the spread
rate is underestimated.

## Usage

``` r
cane_toad_releases
```

## Format

A tibble with 5 rows and 4 columns:

- site:

  Release district.

- lon, lat:

  Approximate coordinates of the town (WGS84).

- first_record:

  Year of the first record in
  [cane_toad](https://tidyinvadr.in4metrix.dev/reference/cane_toad.md)
  within about 50 km of the site.

## Source

Easteal, S. (1981). The history of introductions of *Bufo marinus*
(Amphibia: Anura); a natural experiment in evolution. *Biological
Journal of the Linnean Society*, 16, 93-113.
[doi:10.1111/j.1095-8312.1981.tb01645.x](https://doi.org/10.1111/j.1095-8312.1981.tb01645.x)
. Coordinates are town centres; `first_record` is computed from
[cane_toad](https://tidyinvadr.in4metrix.dev/reference/cane_toad.md) in
`data-raw/make_data.R`.

## Examples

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
```
