# Retrieve apparent fishing hours derived from AIS data and convert response to tibble

Retrieve apparent fishing hours derived from AIS data and convert
response to tibble

## Usage

``` r
gfw_ais_fishing_hours(
  spatial_resolution = NULL,
  temporal_resolution = NULL,
  start_date = NULL,
  end_date = NULL,
  region_source = NULL,
  region = NULL,
  group_by = "VESSEL_ID",
  spatial_aggregation = NULL,
  filter_by = NULL,
  key = gfw_auth(),
  print_request = FALSE
)
```

## Arguments

- spatial_resolution:

  Raster spatial resolution. Can be `"LOW"` (0.1 degree) or `"HIGH"`
  (0.01 degree).

- temporal_resolution:

  Raster temporal resolution. Can be `"HOURLY"`, `"DAILY"`, `"MONTHLY"`,
  `"YEARLY"`.

- start_date:

  Required. Start of date range to search events, in YYYY-MM-DD format
  and including this date.

- end_date:

  Required. End of date range to search events, in YYYY-MM-DD format and
  excluding this date.

- region_source:

  Required. Source of the region: `"EEZ"`, `"MPA"`, `"RFMO"` or
  `"USER_SHAPEFILE"`.

- region:

  Required. If `region_source` is set to `"EEZ"`, `"MPA"` or `"RFMO"`,
  GFW region code (see
  [`gfw_region_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_region_id.md)).
  If `region_source = "USER_SHAPEFILE"`, `sf` shapefile with the area of
  interest.

- group_by:

  Optional. Parameter to group by. Can be `"VESSEL_ID"`, `"FLAG"`,
  `"GEARTYPE"`, `"FLAGANDGEARTYPE"` or `"MMSI"`. If either `"VESSEL_ID"`
  or `"MMSI"` is chosen, `spatial_aggregation` must be set to `TRUE`.

- spatial_aggregation:

  Whether outputs should be aggregated. Must be `TRUE` if `group_by` is
  set to `"VESSEL_ID"` or `"MMSI"`

- filter_by:

  Fields to filter AIS-based apparent fishing effort. Possible options
  are `flag`, `shipname`, `geartype` and `id` (to filter for vessel
  ids). Receives SQL expressions like `filter_by = "flag IN ('ESP')"`.

- key:

  Character, API token. Defaults to
  [`gfw_auth()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_auth.md).

- print_request:

  Boolean. Whether to print the request, for debugging purposes. When
  contacting the GFW team it will be useful to send this string.

## Details

For detailed information about the 4Wings AIS apparent fishing hours
API, please refer to the official API Apparent Fishing Activity
[documentation](https://globalfishingwatch.org/our-apis/documentation#ais-apparent-fishing-effort)
and [Data
Caveats](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#apparent-fishing-activity)

See also [Datasets and Code: Apparent Fishing
Activity](https://globalfishingwatch.org/dataset-and-code-fishing-activity/)

## Examples

``` r
if (FALSE) { # \dontrun{
library(gfwr)
# using region codes
code_eez <- gfw_region_id(region = "CIV", region_source = "EEZ")
gfw_ais_fishing_hours(spatial_resolution = "LOW",
           temporal_resolution = "YEARLY",
           group_by = "FLAG",
           start_date = "2021-01-01",
           end_date = "2022-01-01",
           region = code_eez$id,
           region_source = "EEZ",
           print_request = TRUE)
code_mpa <- gfw_region_id(region = "Galapagos", region_source = "MPA")
gfw_ais_fishing_hours(spatial_resolution = "LOW",
           temporal_resolution = "MONTHLY",
           group_by = "FLAG",
           start_date = "2022-01-01",
           end_date = "2023-01-01",
           region = code_mpa$id[3],
           region_source = "MPA")
code_rfmo <- gfw_region_id(region = "IATTC", region_source = "RFMO")
gfw_ais_fishing_hours(spatial_resolution = "LOW",
           temporal_resolution = "MONTHLY",
           spatial_aggregation = TRUE,
           start_date = "2022-01-01",
           end_date = "2023-01-01",
           region = code_rfmo$id[1],
           region_source = "RFMO")
#using a sf from disk /loading a test sf object
data(gfw_test_shape)
gfw_ais_fishing_hours(spatial_resolution = "LOW",
            temporal_resolution = "YEARLY",
            start_date = "2021-01-01",
            end_date = "2021-10-01",
            region = gfw_test_shape,
            region_source = "USER_SHAPEFILE",
            print_request = TRUE)
} # }
```
