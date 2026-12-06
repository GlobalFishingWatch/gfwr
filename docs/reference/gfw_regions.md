# List of available regions in Global Fishing Watch platforms, EEZs, MPAs, and RFMOs

List of available regions in Global Fishing Watch platforms, EEZs, MPAs,
and RFMOs

## Usage

``` r
gfw_regions(region_source = "EEZ", key = gfw_auth())
```

## Arguments

- region_source:

  string, source of region data ("EEZ", "MPA", "RFMO')

- key:

  Character, API token. Defaults to
  [`gfw_auth()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_auth.md).

## Value

A dataframe with all region ids and names for specified region type

## Details

For detailed information about the Regions API, please refer to the
official Global Fishing Watch API documentation:

- https://globalfishingwatch.org/our-apis/documentation#regions

For more details on the Regions API data caveats, please refer to the
official Global Fishing Watch API documentation:

- https://globalfishingwatch.org/our-apis/documentation#exclusive-economic-zone-boundaries-definitions

- https://globalfishingwatch.org/our-apis/documentation#marine-protected-area-boundaries-definition

- https://globalfishingwatch.org/our-apis/documentation#what-does-it-mean-if-an-event-is-within-a-specific-geographic-area-such-as-an-eez-mpa-or-rfmo

- https://globalfishingwatch.org/our-apis/documentation#how-does-gfw-calculate-that-an-event-has-a-publicly-listed-authorization

- https://globalfishingwatch.org/our-apis/documentation#insights-api-rfmo-iuu-vessel-list

## See also

[`gfw_region_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_region_id.md)

## Examples

``` r
if (FALSE) { # \dontrun{
gfw_regions(region_source = "EEZ")
gfw_regions(region_source = "RFMO")
gfw_regions(region_source = "MPA")
} # }
```
