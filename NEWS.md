# gfwr 4.0.0

This is a major release of the package, with one key breaking change and many 
additions and corrections.

## Breaking change

- `gfw_ais_presence()`, `gfw_ais_fishing_hours()`, `gfw_sar_vessel_detections()`
and `gfw_s2_vessel_detections()` (all 4Wings API functions) have a new 
`spatial-aggregation` parameter

- Due to infrastructure constraints and an upstream data dependency issue, we 
have paused the following specific query parameters: `group-by = MMSI` and 
`group-by = VESSEL_ID` when `spatial-aggregation=false` in `gfw_ais_presence()`,
 `gfw_ais_fishing_hours()` and `gfw_sar_vessel_detections()`.

- The API parameter `spatial-aggregation` was not previously exposed in the 
package, and its default is `false`, so requests in previous versions of the 
package will fail. 

- This version has been updated to implement `spatial_aggregation` and reflect 
these changes. The main effect of this change is that __4Wings requests grouped by
`MMSI` and `VESSEL_ID` require `spatial_aggregation = TRUE`, and these results 
will no longer have `lat` and `lon` columns__. Only requests grouped by other 
parameters (`FLAG`, `GEARTYPE`, `FLAGANDGEARTYPE`) will have spatialized results. 


## New functions and endpoints 

- **`gfw_s2_vessel_detections()`** — new function implementing the Sentinel-2 
vessel detections dataset. Works similarly to other 4Wings functions, and 
includes a `filter_by` option to filter by vessel length (in meters):
  - `length = "<20"`
  - `length = "20-60"`
  - `length = "60-100"`
  - `length = ">100"`
  
  See the [Optical Sentinel 2 Vessel Detections](https://globalfishingwatch.org/our-apis/documentation/docs/v3/4wings#optical-sentinel-2-vessel-detections) documentation for more details 
  

- **`gfw_vessel_insights()`** — new function implementing the GFW Insights API. 
Returns analytical indicators for one or more vessels. The `includes` parameter
accepts up to six insight types:

  - `"FISHING"` — apparent fishing events
  - `"GAP"` — AIS-off gap events
  - `"COVERAGE"` — AIS coverage percentage
  - `"VESSEL-IDENTITY-IUU-VESSEL-LIST"` — RFMO IUU vessel list status
  - `"VESSEL-IDENTITY-FLAG-CHANGES"` — flag state changes over time
  - `"VESSEL-IDENTITY-MOU-LIST"` — Paris/Tokyo MOU black and grey list status
  - `"LONGLINE-SETS"` - Longline set events, to check nightsetting as a bycatch
  mitigation measure

  Insights `"VESSEL-IDENTITY-IUU-VESSEL-LIST"`, `"VESSEL-IDENTITY-FLAG-CHANGES"` 
and `"VESSEL-IDENTITY-MOU-LIST"` are not publicly available. Please reach out to
apis@globalfishingwatch.org in case you want access to them.

  An accompanying vignette has been added to the package website.
 See the [Insights API](https://globalfishingwatch.org/our-apis/documentation/docs/v3/insights) documentation for more details

- __`gfw_bulk_report_xxx()`__ — __[Bulk Download API](https://globalfishingwatch.org/our-apis/documentation/docs/v3/bulk-download#create-a-bulk-report)__ Implements downloading reports from the Bulk Download API endpoint,
giving access to the fixed infrastructure data derived from Sentinel-1 and Sentinel-2.

  - `gfw_bulk_report_create()`: create a report based on specified filters 
      and spatial parameters, and returns its ID
  - `gfw_bulk_report_download()`: Download the requested report. 

The two step process (`gfw_bulk_report_create()`, then 
  `gfw_bulk_report_download()`) frees the session until the report is ready.
  The `"wait"` parameter in `gfw_bulk_report_download()` allows the user to run
  both functions in sequence and wait until the report is done if preferred.

Two auxiliary functions help access reports ID if needed 
  - `gfw_bulk_report_get_all()`: fetch all reports created previously
  - `gfw_bulk_report_by_id()`: fetch a specific report by its ID

## Bug fixes

- **`gfw_vessel_info()`** 

  - `$matchCriteria` was implemented in `gfw_vessel_info()`. It was previously 
    missing from the function response this addition could break some workflows 
    that rely on the number of elements of the response. This slot adds key 
    information about the matching between AIS and registry information
    - the `includes` parameter now behaves correctly depending on `search_type` 
    (#231). When `search_type = "search"`, valid values are `"OWNERSHIP"`, 
    `"AUTHORIZATIONS"`, and `"MATCH_CRITERIA"`. When `search_type = "id"`, the 
    valid value is `"POTENTIAL_RELATED_SELF_REPORTED_INFO"`. Previously, 
    `includes` was not validated against `search_type` and could produce 
    silently incorrect API requests.
    
- **`gfw_api_request()`** internal fix of pagination loop

## Improvements

- **Update to raw data from Marine Regions** - Information about the [Antarctic
200 NM zone beyond the coastline](https://www.marineregions.org/gazetteer.php?p=details&id=8489)
(iso code: ATA, Marine Regions id: 8489 and Polygon Type: 200NM beyond the coastline) was included in 
`gfw_marine_regions` and is now available when using `gfw_regions()` and 
`gfw_region_id()`. This polygon was present in Marine Regions v11, and is no 
longer present in Marine Regions v12, but users have requested its inclusion due
to the importance of this region. This is the only added polygon from Marine 
Regions v12 and the addition was done using package [`mregions2`](https://docs.ropensci.org/mregions2/)

- **Documentation** — all endpoint functions now have a `Details` section
linking to the relevant GFW API documentation page and data-caveats reference. 
Vignettes were similarly updated with `Note` sections pointing to datasets, data
caveats, and terms of use.

- **`gfw_vessel_info()`** — vessel name searches now explicitly note that fuzzy 
matching is used to account for spelling variation. `ids` parameter clarified to
accept a vector of one or more `vesselId`s.

# gfwr 3.0.0


This is a major release of the package, with several changes and additions.


## Breaking changes

- __Prefix change: All `gfwr` functions are now prefixed with `gfw_` to make a
direct reference to the package. This replaces the prefix `get_`.__
This allows functions from the package to appear together in searches and menus,
and avoids possible confusion with other functions starting with `"get_"` in 
other R packages


- In addition to the prefix change, `get_raster()` was __renamed__ to
`gfw_ais_fishing_hours()` to avoid confusion with the new incoming "raster"
datasets implemented in this version and to be consistent with the output of the
model, which is *expressed in (apparent) fishing hours*.

- The two datasets in the package were also renamed to `gfw_`: 
`gfw_marine_regions` and `gfw_test_shape`

- In `gfw_region_id()`, the parameter `region_name` was renamed to `region` for
precision, since it accepts both region names and ISO codes. (#196)


## New functions and endpoints 

- `gfw_ais_presence()` implements the __AIS-based Vessel presence__ dynamic
dataset, which can be found in the [Global Fishing Watch map](https://globalfishingwatch.org/map/).
This dataset aggregates the presence of all vessels (fishing and non-fishing), 
expressed in hours of activity in each cell.
- `gfw_sar_vessel_detections()` incorporates the __SAR-based vessel detections__
(presence), also found in the map. See 
[Paolo et al 2024](https://doi.org/10.1038/s41586-023-06825-8) for more details. 


## Non-breaking changes

- `gfw_event()` has no longer the `gap_intentional_disabling` parameter because 
all gaps returned are high confidence and considered to be intentional: 
    - The gap event must be at least 12 hours
    - It must start at least 50 nautical miles from shore
    - It must start in an area with a satellite reception quality greater than 
    10 positions per day
    - The vessel must have at least 14 satellite positions in the 12 hours prior
    to the gap

See the [gap events documentation](https://globalfishingwatch.org/our-apis/documentation#ais-off-event-aka-gap) for more details behind these rules. 
    
## Bug fixes

- fixed `gfw_event_stats()` (previously `get_event_stats()`) filter by flag (#215) 
- fixed #224 and `gfw_marine_regions` dataset (previously `marine_regions`)  is 
available without attaching `gfwr` (thanks to @jaseeverett)
- fixes the `includes` parameter of `gfw_vessel_info()`, reported in #231 

# gfwr 2.0.4

Aug 5 2025

- No breaking changes 

- Adds a new dataset, `marine_regions`, an in-package version of the modified 
Marine Regions v12 table to retrieve IDs when `region_source = "EEZ"`. 
- Fixes issue #208 with `marine_regions`. This should not pose any breaking change
on the user side.
- Improves documentation for `filter_by` in `get_raster()` (#209)

# gfwr 2.0.3

No  breaking changes 

## Bug fixes

- `geartypes` and `shiptypes` will be unnested only when they are returned in the 
responses--this was causing an error reported in #193
- `get_region_id()`:
  - MPA, EEZ, RFMO ids are no longer enforced to be numeric, 
this was causing errors for character and alphanumeric ids in RFMOS and MPAs
  - `get_region_id()` can now process empty id strings (`""`) and return `NA` 
  tibbles instead of returning an error, this allows to process events happening
  in the high-seas (#201)

## Documentation improvements

- `get_event()` can receive a string of several `vesselIds` (not twenty as 
previously stated). However, requests that are too long in character length will
fail with error HTTP `422: Unprocessable entity`. This means around 2,000 
`vesselIDs` can be sent per request. 
- RFMO documentation was improved to clarify that we have the complete list of 
RFMOs #194
- The readme has more subsections for easier reference and explicit calls to 
`gfw_auth()` are no longer suggested.


# gfwr 2.0.2 

Minor updates in documentation, parameter reordering and improving descriptions. 
No breaking changes.

# gfwr 2.0.1 

2024-11-28

## Major change - bug fix

- We updated the parsing of the output of `get_vessel_info()`. For some advanced
queries using `where`, the function was returning only a subset of the vessels. 
This issue is now solved and the number of results should be equal to the number
of vessels returned by Vessel Viewer on our map. (solves #176)

## Breaking changes

- Some fields in the response were renamed across outputs (addressing issue #146):

  - `get_vessel_info()`: in `$registryInfo` we renamed `id` to `registryId` 
  - `get_event()`: we renamed `id` to `eventId` and `type` to `eventType`


## New features

- `get_vessel_info()`: We added an `index` column to indicate which `vesselIds` 
are grouped together and belong to the same vessel. This should help associate 
information from the returned datasets and guide the user when requesting events
for a single vessel or a group of vessels.

- `get_event()`: We unnested the column-list `"vessel"` to give more visibility to 
the vessels each event corresponds to.

## Minor changes

- We updated the `get_event()` section in the README to improve the workflow and 
send groups of `vesselIds` corresponding to one or multiple vessels.


# gfwr 2.0.0


__`gfwr` was updated to work with version 3 of our APIs.__ This results in various breaking changes in 
parameter names and output formats. We aim to list here the major modifications but please also
check [the API documentation](https://globalfishingwatch.org/our-apis/documentation#version-3-api)
and the [migration guide](https://globalfishingwatch.org/our-apis/assets/GFW_API.Migration_Guide_to_v3.pdf)
if anything is new or missing.

## Endpoints

- Same endpoints as in `v1.1.0`
  + `get_raster()` communicates with the 4Wings API to get fishing effort
  + `get_vessel_info()` communicates with the Vessels API
  + `get_event()` communicates with the Events API
  
- New endpoints: 
  + `get_events_stats()` to get events statistics worldwide or for a specific
  region 
  + `get_last_report()` to check status of last API request to `get_raster()`
  
**Note:** Some [APIs](https://globalfishingwatch.org/our-apis/documentation#version-3-api) were not implemented because they were primarily designed for a frontend application rather than for data download. These APIs are:

* `/v3/4wings/generate-png`
* `/v3/4wings/tile/:type/:z/:x/:y`
* `/v3/4wings/interaction/{z}/{x}/{y}/{cells}`
* `/v3/4wings/bins/:z`

## Major changes and new features

- General
  - Improved documentation in-package, including two vignettes that can be accessed 
  in our website https://globalfishingwatch.github.io/gfwr/ 
  - Functions have a new parameter `print_request` that will print the API request and 
will be useful when requesting support. Please describe the problem, send a simplified 
script and copy the string of the request when [filling an issue](https://github.com/GlobalFishingWatch/gfwr/issues). 
  - The `region` argument for `get_raster()` and` get_event()` now accepts `sf` polygons rather than GeoJSON strings
- `get_vessel_info()`
  + Incorporated non-fishing vessel types to the datasets. A simple search will return 
  vessels of all vessel types ("CARRIER", "SUPPORT", "PASSENGER", "OTHER_NON_FISHING", "SEISMIC_VESSEL", "BUNKER_OR_TANKER", and "CARGO" in addition to "FISHING")
  + `search_type = search` replaces `search type = "basic"` and `"advanced"`. Instead, use parameter `query` for basic search or parameter `where` for advanced search (i.e. when using SQL expressions)
  + Registry information is now available: Parameter `includes` allows the search to include ownership information, public authorizations from public registries, and the criteria for matching with AIS data
- `get_event()`
  + Vessel types supported now include non-fishing vessels: "FISHING", "CARRIER", "SUPPORT", "PASSENGER", "OTHER_NON_FISHING", "SEISMIC_VESSEL", "BUNKER_OR_TANKER", and "CARGO"
  + Event types now include fishing, gaps in AIS transmission, encounters, loitering events and port visits. Fishing events are specific to fishing vessels, loitering events are specific to carrier vessels. Port visits and encounters are available for all vessel types. Parameter `confidence` (1 to 4) allows filtering for high confidence port visits. 
  + All parameters must now be specified using UPPER CASE (ex. `event_type = "FISHING"` instead of `event_type = "fishing"`)
  + A user-defined shapefile can now be sent in the requests, as an `sf` object

- `get_raster()`
  + All parameters must now be specified using UPPER CASE (ex. `spatial_resolution = "LOW"` instead of `spatial_resolution = "low"`)
  + The `region` argument now accepts `sf` polygons rather than a GeoJSON string
  + Parameters `start_date` and `end_date` replace `date_range` for consistency with other functions
  
### Additional changes 

- Option `USER_JSON` has been renamed to `USER_SHAPEFILE` for clarity (addresses #161)


# gfwr 1.1.0

## New features:

-   In addition to your own JSON region, can now pass EEZ or MPA id to `get_raster()` function to query specific region

-   `get_region_id()` now takes id and returns label. This allows you to get the label for the id values returned by certain endpoints (e.g. `get_event()`)

-   Considerable speed increases in `get_event()` function

## Bug fixes:

-   `get_event()` prints `"Your request returned zero results"` and returns `NULL` when the API response contains no results instead of causing an error.

## Other news:

### Updated documentation

-   `get_raster()`: requires `group_by` and appropriate parameter name is `gearType`

-   Added a `NEWS.md` file to track changes to the package.

# gfwr 1.0.0

-   Initial release of the `gfwr` package. It includes functions to access three GFW APIs - Vessels API, Events API, and Map Visualization (4Wings) API.
