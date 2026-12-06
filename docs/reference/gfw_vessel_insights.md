# Retrieve vessel insights for one or several vessel IDs

The Global Fishing Watch (GFW) Insights API provides a set of
vessel-level analytical indicators ("vessel insights") that combine
information on a vessel's observed activity (primarily derived from
AIS), vessel identity records, and publicly available authorizations.

The primary objective of vessel insights is to support risk-based
decision-making, operational planning, and due diligence by helping
users identify vessel characteristics and behaviors that may indicate an
increased likelihood of involvement in Illegal, Unreported, or
Unregulated (IUU) fishing.

This function retrieves vessel insights for one or more vessel
identifiers (IDs) over a specified time period. Users may specify which
insight types to include. The response summarizes detected events and
indicators; detailed event-level information can be retrieved separately
using the Events API:
https://globalfishingwatch.org/our-apis/documentation#events-api.

## Usage

``` r
gfw_vessel_insights(
  includes = NULL,
  start_date = NULL,
  end_date = NULL,
  vessels = NULL,
  key = gfw_auth(),
  print_request = FALSE
)
```

## Arguments

- includes:

  Required. Character vector of insight types to include in the
  response. Allowed values: `"COVERAGE"`, `"FISHING"`, `"GAP"`,
  `"VESSEL-IDENTITY-FLAG-CHANGES"`, `"VESSEL-IDENTITY-IUU-VESSEL-LIST"`,
  `"VESSEL-IDENTITY-MOU-LIST"`. Example: `c("FISHING", "GAP")`.

- start_date:

  Required. The start date for the insights period in `"YYYY-MM-DD"`
  format or Date. Example: `"2020-01-01"`.

- end_date:

  Required. The end date for the insights period in `"YYYY-MM-DD"`
  format or Date. Example: `"2025-03-03"`.

- vessels:

  Required. Character vector of vessel IDs to retrieve insights for.
  Each vessel ID must be a non-empty character string. Example:
  `c("785101812-2127-e5d2-e8bf-7152c5259f5f", "3df6b8616-648d-385a-ec75-b9a0779f6d70")`.

- key:

  Character, API token. Defaults to
  [`gfw_auth()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_auth.md).

- print_request:

  Boolean. Whether to print the request, for debugging purposes. When
  contacting the GFW team it will be useful to send this string.

## Value

A single-row tibble where each column corresponds to a requested insight
type. Columns are list-columns containing the data returned by the
Insights API.

## Details

The following insight types are supported via the `includes` argument:

- Any apparent fishing events in no-take MPAs (`"FISHING"`)

- Any apparent fishing events detected in areas with no known RFMO
  authorization (`"FISHING"`)

- The vessel's AIS coverage metric (`"COVERAGE"`)

- Any AIS off/disabling events (`"GAP"`)

- If the vessel is present on an RFMO IUU vessel list
  (`"VESSEL-IDENTITY-IUU-VESSEL-LIST"`)

- The vessel's flag changes (`"VESSEL-IDENTITY-FLAG-CHANGES"`)

- The vessel's flag state presence under the Tokyo/Paris MOU black or
  grey lists (`"VESSEL-IDENTITY-MOU-LIST"`)

The function returns a single-row tibble with one list-column per
insight type requested. Each list-column contains the data corresponding
to that insight type.

For detailed information about the Insights API, please refer to the
official Global Fishing Watch API documentation:

- [Vessel Insights
  API](https://globalfishingwatch.org/our-apis/documentation#insights-api)

For more details on the Insights API data caveats, please refer to the
official Global Fishing Watch API documentation:

- [Fishing detected in no-take
  mpas](https://globalfishingwatch.org/our-apis/documentation#insights-api-fishing-detected-in-no-take-mpas)

- [Fishing event detected outside known authorized
  areas](https://globalfishingwatch.org/our-apis/documentation#insights-api-fishing-event-detected-outside-known-authorized-areas)

- [Coverage](https://globalfishingwatch.org/our-apis/documentation#insights-api-coverage)

- [RFMO IUU vessel
  list](https://globalfishingwatch.org/our-apis/documentation#insights-api-rfmo-iuu-vessel-list)

- [What does it mean that an API dataset is in prototype
  stage?](https://globalfishingwatch.org/our-apis/documentation#what-does-it-mean-that-an-api-dataset-is-in-prototype-stage)

## Examples

``` r
if (FALSE) { # \dontrun{
library(gfwr)

# Retrieve apparent fishing-related insights for a single vessel
fishing_insights <- gfw_vessel_insights(
  includes = c("FISHING"),
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f"),
  print_request = TRUE
)

# Retrieve AIS gap (AIS-off) insights for a single vessel
gap_insights <- gfw_vessel_insights(
  includes = c("GAP"),
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = c("bc4a3e144-4222-1616-ead0-c80f153c7a8c")
)

# Retrieve AIS coverage metrics insights for a single vessel
coverage_insights <- gfw_vessel_insights(
  includes = c("COVERAGE"),
  start_date = as.Date("2020-01-01"),
  end_date = as.Date("2025-03-03"),
  vessels = c("bc4a3e144-4222-1616-ead0-c80f153c7a8c")
)

# Retrieve being listed in IUU list insights for a single vessel
iuu_insights <- gfw_vessel_insights(
  includes = c("VESSEL-IDENTITY-IUU-VESSEL-LIST"),
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = c("3df6b8616-648d-385a-ec75-b9a0779f6d70")
)

# Retrieve flag changes insights for a single vessel
flag_changes_insights <- gfw_vessel_insights(
  includes = c("VESSEL-IDENTITY-FLAG-CHANGES"),
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = c("3df6b8616-648d-385a-ec75-b9a0779f6d70")
)

# Retrieve flag state presence under the Tokyo/Paris MOU black or grey lists
# insights for a single vessel
mou_insights <- gfw_vessel_insights(
  includes = c("VESSEL-IDENTITY-MOU-LIST"),
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = c("bc4a3e144-4222-1616-ead0-c80f153c7a8c")
)

# Retrieve all available insights for multiple vessels
all_insights <- gfw_vessel_insights(
  includes = c(
    "COVERAGE",
    "FISHING",
    "GAP",
    "VESSEL-IDENTITY-FLAG-CHANGES",
    "VESSEL-IDENTITY-IUU-VESSEL-LIST",
    "VESSEL-IDENTITY-MOU-LIST"
  ),
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = c(
    "785101812-2127-e5d2-e8bf-7152c5259f5f",
    "bc4a3e144-4222-1616-ead0-c80f153c7a8c",
    "3df6b8616-648d-385a-ec75-b9a0779f6d70"
  ),
  print_request = TRUE
)
} # }
```
