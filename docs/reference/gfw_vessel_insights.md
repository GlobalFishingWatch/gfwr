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
https://globalfishingwatch.org/our-apis/documentation/docs/v3/events.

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
  `"LONGLINE-SETS"`, `"VESSEL-IDENTITY-FLAG-CHANGES"`,
  `"VESSEL-IDENTITY-IUU-VESSEL-LIST"`, `"VESSEL-IDENTITY-MOU-LIST"`.
  Example: `c("FISHING", "GAP")`.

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

A single-row tibble containing the requested vessel insights, with the
following columns:

- `period`:

  A nested tibble containing the requested insights period. See the
  `period` data-frame below.

- `vesselIdsWithoutIdentity`:

  A list-column containing vessel IDs returned by the API without
  identity information. If the API field is absent or `NULL`, the list
  element is an empty list.

- `gap`:

  A nested tibble containing AIS-off insights. See the `gap` data-frame
  below.

- `coverage`:

  A nested tibble containing coverage insights. See the `coverage`
  data-frame below.

- `apparentFishing`:

  A nested tibble containing apparent fishing insights. See the
  `apparentFishing` data-frame below.

- `vesselIdentity`:

  A nested tibble containing FLAG CHANGES, IUU, and MOU insights. See
  the `vesselIdentity` data-frame below.

- `apparentLongLineSetEvents`:

  A nested tibble containing apparent longline set insights. See the
  `apparentLongLineSetEvents` data-frame below.

The nested data frames have the following structures:

**`period` data frame**

- `startDate`:

  Start date of the insights period, as character.

- `endDate`:

  End date of the insights period, as character.

**`gap` data frame**

- `startDate`:

  Start date of the insights period, as character.

- `endDate`:

  End date of the insights period, as character.

- `datasets`:

  The datasets used for AIS off insights, as character. Each dataset
  occupies a separate row.

- `historicalCounters_events`:

  The total number of historical events, as integer.

- `historicalCounters_eventsGapOff`:

  The number of historical events with AIS gaps, as integer.

- `historicalCounters_eventsInNoTakeMPAs`:

  The number of historical events in no-take MPAs, as integer.

- `historicalCounters_eventsInRFMOWithoutKnownAuthorization`:

  The number of historical events in RFMOs without known authorization,
  as integer.

- `periodSelectedCounters_events`:

  The total number of events in the selected period, as integer.

- `periodSelectedCounters_eventsGapOff`:

  The number of events with AIS gaps in the selected period, as integer.

- `periodSelectedCounters_eventsInNoTakeMPAs`:

  The number of events in no-take MPAs in the selected period, as
  integer.

- `periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization`:

  The number of events in RFMOs without known authorization in the
  selected period, as integer.

**`coverage` data frame**

- `startDate`:

  Start date of the insights period, as character.

- `endDate`:

  End date of the insights period, as character.

- `blocks`:

  The number of blocks covered, as character.

- `blocksWithPositions`:

  The number of blocks with positions, as character.

- `percentage`:

  The percentage of coverage, as double.

**`apparentFishing` data frame**

- `startDate`:

  Start date of the insights period, as character.

- `endDate`:

  End date of the insights period, as character.

- `datasets`:

  The datasets used for apparent fishing insights, as character. Each
  dataset occupies a separate row.

- `historicalCounters_events`:

  The total number of historical events, as integer.

- `historicalCounters_eventsInRFMOWithoutKnownAuthorization`:

  The number of historical events in RFMOs without known authorization,
  as integer.

- `historicalCounters_eventsInNoTakeMPAs`:

  The number of historical events in no-take MPAs, as integer.

- `periodSelectedCounters_events`:

  The total number of events in the selected period, as integer.

- `periodSelectedCounters_eventsInNoTakeMPAs`:

  The number of events in no-take MPAs in the selected period, as
  integer.

- `periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization`:

  The number of events in RFMOs without known authorization in the
  selected period, as integer.

**`vesselIdentity` data frame**

- `startDate`:

  Start date of the insights period, as character.

- `endDate`:

  End date of the insights period, as character.

- `datasets`:

  Vessel identity dataset identifier used for FLAG CHANGES, IUU, and MOU
  insights, as character. Each dataset occupies a separate row.

- `flagsChanges_totalTimesListed`:

  The total times vessel FLAG CHANGES listed, as integer.

- `flagsChanges_totalTimesListedInThePeriod`:

  The total times vessel FLAG CHANGES listed in the period, as integer.

- `iuuVesselList_totalTimesListed`:

  The total times vessel listed in IUU, as integer.

- `iuuVesselList_totalTimesListedInThePeriod`:

  The total times vessel listed in IUU in the period, as integer.

- `mouList_paris_totalTimesListed`:

  The total times vessel listed in Paris MOU, as integer.

- `mouList_paris_totalTimesListedInThePeriod`:

  The total times vessel listed in Paris MOU in the period, as integer.

- `mouList_tokyo_totalTimesListed`:

  The total times vessel listed in Tokyo MOU, as integer.

- `mouList_tokyo_totalTimesListedInThePeriod`:

  The total times vessel listed in Tokyo MOU in the period, as integer.

**`apparentLongLineSetEvents` data frame**

- `startDate`:

  Start date of the insights period, as character.

- `endDate`:

  End date of the insights period, as character.

- `datasets`:

  The datasets used for apparent longline set events insights, as
  character. Each dataset occupies a separate row.

- `count`:

  The total number of apparent longline set events, as integer.

- `entirelyDay_events`:

  Number of longline set events classified as entirely during the day,
  as integer.

- `mostlyDay_events`:

  Number of longline set events classified as mostly during the day, as
  integer.

- `dayAndNight_events`:

  Number of longline set events classified as occurring during both day
  and night, as integer.

- `mostlyNight_events`:

  Number of longline set events classified as mostly during the night,
  as integer.

- `entirelyNight_events`:

  Number of longline set events classified as entirely during the night,
  as integer.

- `unclassified_events`:

  Number of longline set events without a day/night classification, as
  integer.

All seven top-level columns are returned regardless of the requested
insight types. If an insight section is absent or `NULL` in the API
response, its corresponding nested tibble is returned as a typed one-row
tibble with `NA` values. The `vesselIdsWithoutIdentity` field defaults
to an empty list when absent or `NULL`.

The `datasets` column in the `gap`, `apparentFishing`, `vesselIdentity`,
and `apparentLongLineSetEvents` data frames may contain multiple rows
when the API returns multiple dataset identifiers.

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

- Longline Set events (`"LONGLINE-SETS"`)

The function returns a single-row tibble containing the requested
insights. Each insight column contains a nested data frame, while
`vesselIdsWithoutIdentity` is a list-column.

For detailed information about the Insights API, please refer to the
official Global Fishing Watch API documentation:

- [Vessel Insights
  API](https://globalfishingwatch.org/our-apis/documentation/docs/v3/insights)

For more details on the Insights API data caveats, please refer to the
official Global Fishing Watch API documentation:

- [Fishing detected in no-take
  mpas](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api-fishing-detected-in-no-take-mpas)
  \# nolint: line_length_linter.

- [Fishing event detected outside known authorized
  areas](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api-fishing-event-detected-outside-known-authorized-areas)
  \# nolint: line_length_linter.

- [Coverage](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api-coverage)
  \# nolint: line_length_linter.

- [Longline Set
  events](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api---longline-set-events)
  \# nolint: line_length_linter.

- [RFMO IUU vessel
  list](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api---rfmo-iuu-vessel-list)
  \# nolint: line_length_linter.

- [What does it mean that an API dataset is in prototype
  stage?](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#what-does-it-mean-that-an-api-dataset-is-in-prototype-stage)
  \# nolint: line_length_linter.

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

# Retrieve longline set insights for a single vessel
longline_set_insights <- gfw_vessel_insights(
  includes = c("LONGLINE-SETS"),
  start_date = as.Date("2020-01-01"),
  end_date = as.Date("2025-03-03"),
  vessels = c("2339c52c3-3a84-1603-f968-d8890f23e1ed")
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
    "LONGLINE-SETS",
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
