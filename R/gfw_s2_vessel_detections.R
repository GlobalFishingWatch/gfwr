#' Retrieve optical Sentinel-2 vessel detections and convert response to tibble
#'
#'
#'
#' @param spatial_resolution Raster spatial resolution. Can be `"LOW"` (0.1 degree)
#'  or `"HIGH"` (0.01 degree).
#' @param temporal_resolution Raster temporal resolution. Can be `"HOURLY"`,
#' `"DAILY"`, `"MONTHLY"`, `"YEARLY"` or `"ENTIRE"`.
#' @param start_date Required. Start of date range to search events, in
#' YYYY-MM-DD format and including this date. Importantly, Sentinel-2 vessel
#' detections are available since 2019-01-01.
#' @param end_date Required. End of date range to search events, in
#' YYYY-MM-DD format and excluding this date.
#' @param region_source Required. Source of the region: `"EEZ"`, `"MPA"`,
#' `"RFMO"` or `"USER_SHAPEFILE"`.
#' @param region Required. If `region_source` is set to `"EEZ"`, `"MPA"` or
#' `"RFMO"`, GFW region code (see [gfw_region_id()]). If
#' `region_source = "USER_SHAPEFILE"`, `sf` shapefile with the area of interest.
#' @param group_by Optional. Parameter to group by. Can be `"DETECT_ID"`,
#' `"VESSEL_ID"`, `"FLAG"`, `"GEARTYPE"`, `"FLAGANDGEARTYPE"` or `"MMSI"`.
#' If either `"VESSEL_ID"` or `"MMSI"` is chosen, `spatial_aggregation` must be
#' set to `TRUE`.
#' @param spatial_aggregation Whether outputs should be aggregated in space.
#' Must be `TRUE` if `group_by` is set to `"VESSEL_ID"` or `"MMSI"`. When
#' `spatial_aggregation = FALSE`, results will return with a `Lat` and `Lon`
#' column and when `spatial_aggregation = TRUE` results will not contain these columns.
#' @param filter_by Fields to filter Sentinel-2 vessel detections. Possible
#' parameters are `flag`, `geartype`, `vessel_id`, `shiptype`, `matched`,
#' `length`. See Details for usage.
#' @param key Character, API token. Defaults to [gfw_auth()].
#' @param print_request Boolean. Whether to print the request, for debugging
#' purposes. When contacting the GFW team it will be useful to send this string.
#' @importFrom readr read_csv
#' @importFrom httr2 resp_body_raw
#' @importFrom httr2 req_body_raw
#' @importFrom httr2 req_headers
#' @importFrom httr2 req_error
#' @importFrom httr2 req_perform
#' @importFrom lubridate interval
#' @importFrom lubridate date
#' @importFrom lubridate days
#' @importFrom utils unzip
#' @importFrom rjson toJSON
#' @importFrom methods is
#' @import class
#'
#' @export
#' @details
#' Possible filter options are:
#' - `matched` – Whether detection matched with AIS data Example:
#' `"matched='true'"` or `"matched='false'"`
#' - `flag` – Vessel flag state (when matched with AIS). Example:
#' `"flag in ('ESP', 'USA')"`
#' - `vessel_id` – Vessel identifier (when matched with AIS). See the identity
#' vignette for details about Vessel ID.
#' - `geartype` – Fishing gear type (when matched with AIS) → View
#' [supported gear types](https://globalfishingwatch.org/our-apis/documentation#gear-types-supported).
#'  Example: `"geartype in ('tuna_purse_seines', 'driftnets')"`
#' - `shiptype` – Vessel type classification (when matched with AIS) → See
#' [Vessel types](https://globalfishingwatch.org/our-apis/documentation#vessel-types)
#' - `length` - Vessel length bins, in meters:
#'   - `length = "<20"`
#'   - `length = "20-60"`
#'   - `length = "60-100"`
#'   - `length = ">100"`
#'
#' For detailed information about the Optical Sentinel 2 Vessel Detections
#' [documentation](https://globalfishingwatch.org/our-apis/documentation/docs/v3/4wings#optical-sentinel-2-vessel-detections)
#' and [Data Caveats](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#optical-sentinel-2-vessel-detections-data-caveats)
#'
#' @examples
#' \dontrun{
#' library(gfwr)
#' # using region codes
#' code_eez <- gfw_region_id(region = "Chile", region_source = "EEZ")
#' gfw_s2_vessel_detections(spatial_resolution = "LOW",
#'                          temporal_resolution = "YEARLY",
#'                          group_by = "FLAG",
#'                          start_date = "2019-01-01",
#'                          end_date = "2020-01-01",
#'                          region = code_eez$id,
#'                          region_source = "EEZ",
#'                          key = gfw_auth())
#' # filter by matched
#' gfw_s2_vessel_detections(spatial_resolution = "LOW",
#'                           temporal_resolution = "YEARLY",
#'                           group_by = "VESSEL_ID",
#'                           spatial_aggregation = TRUE,
#'                           filter_by = "matched = 'true'",
#'                           start_date = "2021-01-01",
#'                           end_date = "2022-01-01",
#'                           region = code_eez$id,
#'                           region_source = "EEZ",
#'                           key = gfw_auth())
#' ## Unmatched vessels will have no id information:
#' gfw_s2_vessel_detections(spatial_resolution = "LOW",
#'                           temporal_resolution = "YEARLY",
#'                           filter_by = "matched = 'false'",
#'                           start_date = "2021-01-01",
#'                           end_date = "2022-01-01",
#'                           region = code_eez$id,
#'                           region_source = "EEZ",
#'                           key = gfw_auth())

#' }
gfw_s2_vessel_detections <- function(spatial_resolution = NULL,
                                  temporal_resolution = NULL,
                                  start_date = NULL,
                                  end_date = NULL,
                                  region_source = NULL,
                                  region = NULL,
                                  group_by = NULL,
                                  spatial_aggregation = NULL,
                                  filter_by = NULL,
                                  key = gfw_auth(),
                                  print_request = FALSE) {


   s2_detections <- gfw_4wings(api_endpoint = "SENTINEL2",
                             spatial_resolution = spatial_resolution,
                             temporal_resolution = temporal_resolution,
                             start_date = start_date,
                             end_date = end_date,
                             region_source = region_source,
                             region = region,
                             group_by = group_by,
                             spatial_aggregation = spatial_aggregation,
                             filter_by = filter_by,
                             key = key,
                             print_request = print_request)
  return(s2_detections)
}
