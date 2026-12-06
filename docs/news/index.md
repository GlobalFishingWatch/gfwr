# Changelog

## gfwr 4.0

This is a major release of the package, with one key breaking change and
many additions and corrections.

### Breaking change

#### `group-by = MMSI` and `group-by = VESSEL_ID` and new `spatial-aggregation` parameter

- Due to infrastructure constraints and an upstream data dependency
  issue, we have paused the following specific query parameters:
  `group-by = MMSI` and `group-by = VESSEL_ID` when
  `spatial-aggregation=false` in
  [`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md),
  [`gfw_ais_fishing_hours()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_fishing_hours.md)
  and `gfw_sar_detections()`.

- The API parameter `spatial-aggregation` was not previously exposed in
  the package, and its default is `false`, so requests in previous
  versions of the package will fail.

- This version has been updated to implement `spatial_aggregation` and
  reflect these changes. The main effect of this change is that **4Wings
  requests grouped by `MMSI` and `VESSEL_ID` require
  `spatial_agreggation = TRUE`, and these results will no longer have
  `lat` and `lon` columns**. Only requests grouped by other parameters
  (`FLAG`, `GEARTYPE`, `FLAGANDGEARTYPE`) will have spatialized results.

### New functions and endpoints

- **[`gfw_s2_vessel_detections()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_s2_vessel_detections.md)**
  — new function implementing the Sentinel-2 vessel detections dataset.
  Works similarly to other 4Wings functions, and includes a `filter_by`
  option to filter by vessel length (in meters):

  - `length = "<20"`
  - `length = "20-60"`
  - `length = "60-100"`
  - `length = ">100"`

  See the [Optical Sentinel 2 Vessel
  Detections](https://globalfishingwatch.org/our-apis/documentation/docs/v3/4wings#optical-sentinel-2-vessel-detections)
  documentation for more details

- **[`gfw_vessel_insights()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_insights.md)**
  — new function implementing the GFW Insights API. Returns analytical
  indicators for one or more vessels. The `includes` parameter accepts
  up to six insight types:

  - `"FISHING"` — apparent fishing events
  - `"GAP"` — AIS-off gap events
  - `"COVERAGE"` — AIS coverage percentage
  - `"VESSEL-IDENTITY-IUU-VESSEL-LIST"` — RFMO IUU vessel list status
  - `"VESSEL-IDENTITY-FLAG-CHANGES"` — flag state changes over time
  - `"VESSEL-IDENTITY-MOU-LIST"` — Paris/Tokyo MOU black and grey list
    status

Insights `"VESSEL-IDENTITY-IUU-VESSEL-LIST"`,
`"VESSEL-IDENTITY-FLAG-CHANGES"` and `"VESSEL-IDENTITY-MOU-LIST"` are
not publicly available. Please reach out to
<apis@globalfishingwatch.org> in case you want access to them.

An accompanying vignette has been added to the package website.

See the [Insights
API](https://globalfishingwatch.org/our-apis/documentation/docs/v3/insights)
documentation for more details

### Bug fixes

- **[`gfw_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_info.md)**
  - `$matchCriteria` was implemented in
    [`gfw_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_info.md).
    It was previously missing from the function response this addition
    could break some workflows that rely on the number of elements of
    the response. This slot adds key information about the matching
    between AIS and registry information
  - the `includes` parameter now behaves correctly depending on
    `search_type`
    ([\#231](https://github.com/GlobalFishingWatch/gfwr/issues/231)).
    When `search_type = "search"`, valid values are `"OWNERSHIP"`,
    `"AUTHORIZATIONS"`, and `"MATCH_CRITERIA"`. When
    `search_type = "id"`, the valid value is
    `"POTENTIAL_RELATED_SELF_REPORTED_INFO"`. Previously, `includes` was
    not validated against `search_type` and could produce silently
    incorrect API requests.

### Improvements

- **Documentation** — all endpoint functions (`gfw_4wings()`,
  [`gfw_ais_fishing_hours()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_fishing_hours.md),
  [`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md),
  [`gfw_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_event.md),
  [`gfw_event_stats()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_event_stats.md),
  [`gfw_last_report()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_last_report.md),
  [`gfw_region_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_region_id.md),
  [`gfw_regions()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_regions.md),
  [`gfw_sar_vessel_detections()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_sar_vessel_detections.md),
  [`gfw_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_info.md))
  now have a `Details` section linking to the relevant GFW API
  documentation page and data-caveats reference. Vignettes were
  similarly updated with `Note` sections pointing to datasets, data
  caveats, and terms of use. This applies to all four vignettes: fishing
  activity maps, vessel presence, vessel identity, and SAR vessel
  detections.

- **[`gfw_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_info.md)**
  — vessel name searches now explicitly note that fuzzy matching is used
  to account for spelling variation. `ids` parameter clarified to accept
  a vector of one or more `vesselId`s.

- **Error handling** —
  [`parse_response_error()`](https://globalfishingwatch.github.io/gfwr/reference/parse_response_error.md)
  now handles both structured API error objects (with `title`/`detail`
  fields) and plain character error messages, and includes the API
  `transaction-id` in parsed error responses to aid support requests.

## gfwr 3.0

This is a major release of the package, with several changes and
additions.

### Breaking changes

- **Prefix change: All `gfwr` functions are now prefixed with `gfw_` to
  make a direct reference to the package. This replaces the prefix
  `get_`.** This allows functions from the package to appear together in
  searches and menus, and avoids possible confusion with other functions
  starting with `"get_"` in other R packages

- In addition to the prefix change,
  [`get_raster()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  was **renamed** to
  [`gfw_ais_fishing_hours()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_fishing_hours.md)
  to avoid confusion with the new incoming “raster” datasets implemented
  in this version and to be consistent with the output of the model,
  which is *expressed in (apparent) fishing hours*.

- The two datasets in the package were also renamed to `gfw_`:
  `gfw_marine_regions` and `gfw_test_shape`

- In
  [`gfw_region_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_region_id.md),
  the parameter `region_name` was renamed to `region` for precision,
  since it accepts both region names and ISO codes.
  ([\#196](https://github.com/GlobalFishingWatch/gfwr/issues/196))

### New functions and endpoints

- [`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md)
  implements the **AIS-based Vessel presence** dynamic dataset, which
  can be found in the [Global Fishing Watch
  map](https://globalfishingwatch.org/map/). This dataset aggregates the
  presence of all vessels (fishing and non-fishing), expressed in hours
  of activity in each cell.
- [`gfw_sar_vessel_detections()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_sar_vessel_detections.md)
  incorporates the **SAR-based vessel detections** (presence), also
  found in the map. See [Paolo et al
  2024](https://doi.org/10.1038/s41586-023-06825-8) for more details.

### Non-breaking changes

- [`gfw_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_event.md)
  has no longer the `gap_intentional_disabling` parameter because all
  gaps returned are high confidence and considered to be intentional:
  - The gap event must be at least 12 hours
  - It must start at least 50 nautical miles from shore
  - It must start in an area with a satellite reception quality greater
    than 10 positions per day
  - The vessel must have at least 14 satellite positions in the 12 hours
    prior to the gap

See the [gap events
documentation](https://globalfishingwatch.org/our-apis/documentation#ais-off-event-aka-gap)
for more details behind these rules.

### Bug fixes

- fixed
  [`gfw_event_stats()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_event_stats.md)
  (previously
  [`get_event_stats()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md))
  filter by flag
  ([\#215](https://github.com/GlobalFishingWatch/gfwr/issues/215))
- fixed [\#224](https://github.com/GlobalFishingWatch/gfwr/issues/224)
  and `gfw_marine_regions` dataset (previously `marine_regions`) is
  available without attaching `gfwr` (thanks to
  [@jaseeverett](https://github.com/jaseeverett))
- fixes the `includes` parameter of
  [`gfw_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_info.md),
  reported in
  [\#231](https://github.com/GlobalFishingWatch/gfwr/issues/231)

## gfwr 2.0.4

Aug 5 2025

- No breaking changes

- Adds a new dataset, `marine_regions`, an in-package version of the
  modified Marine Regions v12 table to retrieve IDs when
  `region_source = "EEZ"`.

- Fixes issue
  [\#208](https://github.com/GlobalFishingWatch/gfwr/issues/208) with
  `marine_regions`. This should not pose any breaking change on the user
  side.

- Improves documentation for `filter_by` in
  [`get_raster()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  ([\#209](https://github.com/GlobalFishingWatch/gfwr/issues/209))

## gfwr 2.0.3

No breaking changes

### Bug fixes

- `geartypes` and `shiptypes` will be unnested only when they are
  returned in the responses–this was causing an error reported in
  [\#193](https://github.com/GlobalFishingWatch/gfwr/issues/193)
- [`get_region_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md):
  - MPA, EEZ, RFMO ids are no longer enforced to be numeric, this was
    causing errors for character and alphanumeric ids in RFMOS and MPAs
  - [`get_region_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
    can now process empty id strings (`""`) and return `NA` tibbles
    instead of returning an error, this allows to process events
    happening in the high-seas
    ([\#201](https://github.com/GlobalFishingWatch/gfwr/issues/201))

### Documentation improvements

- [`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  can receive a string of several `vesselIds` (not twenty as previously
  stated). However, requests that are too long in character length will
  fail with error HTTP `422: Unprocessable entity`. This means around
  2,000 `vesselIDs` can be sent per request.
- RFMO documentation was improved to clarify that we have the complete
  list of RFMOs
  [\#194](https://github.com/GlobalFishingWatch/gfwr/issues/194)
- The readme has more subsections for easier reference and explicit
  calls to
  [`gfw_auth()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_auth.md)
  are no longer suggested.

## gfwr 2.0.2

Minor updates in documentation, parameter reordering and improving
descriptions. No breaking changes.

## gfwr 2.0.1

2024-11-28

### Major change - bug fix

- We updated the parsing of the output of
  [`get_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md).
  For some advanced queries using `where`, the function was returning
  only a subset of the vessels. This issue is now solved and the number
  of results should be equal to the number of vessels returned by Vessel
  Viewer on our map. (solves
  [\#176](https://github.com/GlobalFishingWatch/gfwr/issues/176))

### Breaking changes

- Some fields in the response were renamed across outputs (addressing
  issue [\#146](https://github.com/GlobalFishingWatch/gfwr/issues/146)):

  - [`get_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md):
    in `$registryInfo` we renamed `id` to `registryId`
  - [`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md):
    we renamed `id` to `eventId` and `type` to `eventType`

### New features

- [`get_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md):
  We added an `index` column to indicate which `vesselIds` are grouped
  together and belong to the same vessel. This should help associate
  information from the returned datasets and guide the user when
  requesting events for a single vessel or a group of vessels.

- [`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md):
  We unnested the column-list `"vessel"` to give more visibility to the
  vessels each event corresponds to.

### Minor changes

- We updated the
  [`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  section in the README to improve the workflow and send groups of
  `vesselIds` corresponding to one or multiple vessels.

## gfwr 2.0.0

**`gfwr` was updated to work with version 3 of our APIs.** This results
in various breaking changes in parameter names and output formats. We
aim to list here the major modifications but please also check [the API
documentation](https://globalfishingwatch.org/our-apis/documentation#version-3-api)
and the [migration
guide](https://globalfishingwatch.org/our-apis/assets/GFW_API.Migration_Guide_to_v3.pdf)
if anything is new or missing.

### Endpoints

- Same endpoints as in `v1.1.0`
  - [`get_raster()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
    communicates with the 4Wings API to get fishing effort
  - [`get_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
    communicates with the Vessels API
  - [`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
    communicates with the Events API
- New endpoints:
  - `get_events_stats()` to get events statistics worldwide or for a
    specific region
  - [`get_last_report()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
    to check status of last API request to
    [`get_raster()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)

**Note:** Some
[APIs](https://globalfishingwatch.org/our-apis/documentation#version-3-api)
were not implemented because they were primarily designed for a frontend
application rather than for data download. These APIs are:

- `/v3/4wings/generate-png`
- `/v3/4wings/tile/:type/:z/:x/:y`
- `/v3/4wings/interaction/{z}/{x}/{y}/{cells}`
- `/v3/4wings/bins/:z`

### Major changes and new features

- General
  - Improved documentation in-package, including two vignettes that can
    be accessed in our website
    <https://globalfishingwatch.github.io/gfwr/>
  - Functions have a new parameter `print_request` that will print the
    API request and will be useful when requesting support. Please
    describe the problem, send a simplified script and copy the string
    of the request when [filling an
    issue](https://github.com/GlobalFishingWatch/gfwr/issues).
  - The `region` argument for
    [`get_raster()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
    and[`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
    now accepts `sf` polygons rather than GeoJSON strings
- [`get_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  - Incorporated non-fishing vessel types to the datasets. A simple
    search will return vessels of all vessel types (“CARRIER”,
    “SUPPORT”, “PASSENGER”, “OTHER_NON_FISHING”, “SEISMIC_VESSEL”,
    “BUNKER_OR_TANKER”, and “CARGO” in addition to “FISHING”)
  - `search_type = search` replaces `search type = "basic"` and
    `"advanced"`. Instead, use parameter `query` for basic search or
    parameter `where` for advanced search (i.e. when using SQL
    expressions)
  - Registry information is now available: Parameter `includes` allows
    the search to include ownership information, public authorizations
    from public registries, and the criteria for matching with AIS data
- [`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  - Vessel types supported now include non-fishing vessels: “FISHING”,
    “CARRIER”, “SUPPORT”, “PASSENGER”, “OTHER_NON_FISHING”,
    “SEISMIC_VESSEL”, “BUNKER_OR_TANKER”, and “CARGO”
  - Event types now include fishing, gaps in AIS transmission,
    encounters, loitering events and port visits. Fishing events are
    specific to fishing vessels, loitering events are specific to
    carrier vessels. Port visits and encounters are available for all
    vessel types. Parameter `confidence` (1 to 4) allows filtering for
    high confidence port visits.
  - All parameters must now be specified using UPPER CASE (ex.
    `event_type = "FISHING"` instead of `event_type = "fishing"`)
  - A user-defined shapefile can now be sent in the requests, as an `sf`
    object
- [`get_raster()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  - All parameters must now be specified using UPPER CASE (ex.
    `spatial_resolution = "LOW"` instead of
    `spatial_resolution = "low"`)
  - The `region` argument now accepts `sf` polygons rather than a
    GeoJSON string
  - Parameters `start_date` and `end_date` replace `date_range` for
    consistency with other functions

#### Additional changes

- Option `USER_JSON` has been renamed to `USER_SHAPEFILE` for clarity
  (addresses
  [\#161](https://github.com/GlobalFishingWatch/gfwr/issues/161))

## gfwr 1.1.0

### New features:

- In addition to your own JSON region, can now pass EEZ or MPA id to
  [`get_raster()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  function to query specific region

- [`get_region_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  now takes id and returns label. This allows you to get the label for
  the id values returned by certain endpoints
  (e.g. [`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md))

- Considerable speed increases in
  [`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  function

### Bug fixes:

- [`get_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md)
  prints `"Your request returned zero results"` and returns `NULL` when
  the API response contains no results instead of causing an error.

### Other news:

#### Updated documentation

- [`get_raster()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_renamed.md):
  requires `group_by` and appropriate parameter name is `gearType`

- Added a `NEWS.md` file to track changes to the package.

## gfwr 1.0.0

- Initial release of the `gfwr` package. It includes functions to access
  three GFW APIs - Vessels API, Events API, and Map Visualization
  (4Wings) API.
