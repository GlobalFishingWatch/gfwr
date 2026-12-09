#' Retrieve apparent fishing hours derived from AIS data and convert response to tibble
#'
#' @param spatial_resolution Raster spatial resolution. Can be `"LOW"` (0.1 degree)
#'  or `"HIGH"` (0.01 degree).
#' @param temporal_resolution Raster temporal resolution. Can be `"HOURLY"`,
#' `"DAILY"`, `"MONTHLY"`, `"YEARLY"`.
#' @param start_date Required. Start of date range to search events, in
#' YYYY-MM-DD format and including this date.
#' @param end_date Required. End of date range to search events, in
#' YYYY-MM-DD format and excluding this date.
#' @param region_source Required. Source of the region: `"EEZ"`, `"MPA"`,
#' `"RFMO"` or `"USER_SHAPEFILE"`.
#' @param region Required. If `region_source` is set to `"EEZ"`, `"MPA"` or
#' `"RFMO"`, GFW region code (see [gfw_region_id()]). If
#' `region_source = "USER_SHAPEFILE"`, `sf` shapefile with the area of interest.
#' @param group_by Optional. Parameter to group by. Can be `"VESSEL_ID"`, `"FLAG"`,
#' `"GEARTYPE"`, `"FLAGANDGEARTYPE"` or `"MMSI"`. If either `"VESSEL_ID"` or
#' `"MMSI"` is chosen, `spatial_aggregation` must be set to `TRUE`.
#' @param spatial_aggregation Whether outputs should be aggregated in space.
#' Must be `TRUE` if `group_by` is set to `"VESSEL_ID"` or `"MMSI"`. When
#' `spatial_aggregation = FALSE`, results will return with a `Lat` and `Lon`
#' column and when `spatial_aggregation = TRUE` results will not contain these columns.
#' @param filter_by Fields to filter AIS-based apparent fishing effort. Possible
#' options are `flag`, `shipname`, `geartype` and `id` (to filter for vessel ids).
#'  Receives SQL expressions like `filter_by = "flag IN ('ESP')"`.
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
#'
#' @details
#' For detailed information about the 4Wings AIS apparent fishing hours API,
#' please refer to the official API Apparent Fishing Activity [documentation](https://globalfishingwatch.org/our-apis/documentation#ais-apparent-fishing-effort) and
#' [Data Caveats](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#apparent-fishing-activity)
#'
#' See also [Datasets and Code: Apparent Fishing Activity](https://globalfishingwatch.org/dataset-and-code-fishing-activity/)

#'
#' @examples
#' \dontrun{
#' library(gfwr)
#' # using region codes
#' code_eez <- gfw_region_id(region = "CIV", region_source = "EEZ")
#' # With grouping and `spatial_aggregation = NULL` or `FALSE`: Lat and Lon
#' gfw_ais_fishing_hours(spatial_resolution = "LOW",
#'            temporal_resolution = "YEARLY",
#'            group_by = "FLAG",
#'            spatial_aggregation = FALSE,
#'            start_date = "2021-01-01",
#'            end_date = "2022-01-01",
#'            region = code_eez$id,
#'            region_source = "EEZ",
#'            print_request = TRUE)
#' # With spatial_aggregation = TRUE, no lat lon columns:
#' gfw_ais_fishing_hours(spatial_resolution = "LOW",
#'            temporal_resolution = "YEARLY",
#'            group_by = "FLAG",
#'            spatial_aggregation = TRUE,
#'            start_date = "2021-01-01",
#'            end_date = "2022-01-01",
#'            region = code_eez$id,
#'            region_source = "EEZ",
#'            print_request = TRUE)
#'  # If group_by = 'VESSEL_ID' or 'MMSI', spatial_aggregation needs to be TRUE,
#'  # otherwise will fail with error 404 Not Found.
#' code_mpa <- gfw_region_id(region = "Galapagos", region_source = "MPA")
#' gfw_ais_fishing_hours(spatial_resolution = "LOW",
#'            temporal_resolution = "MONTHLY",
#'            group_by = "MMSI",
#'            spatial_aggregation = TRUE,
#'            start_date = "2022-01-01",
#'            end_date = "2023-01-01",
#'            region = code_mpa$id[3],
#'            region_source = "MPA")
#' #using a sf from disk /loading a test sf object
#' data(gfw_test_shape)
#' gfw_ais_fishing_hours(spatial_resolution = "LOW",
#'             temporal_resolution = "YEARLY",
#'             start_date = "2021-01-01",
#'             end_date = "2021-10-01",
#'             region = gfw_test_shape,
#'             region_source = "USER_SHAPEFILE",
#'             print_request = TRUE)
#' }
gfw_ais_fishing_hours <- function(spatial_resolution = NULL,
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

  ais_effort <- gfw_4wings(api_endpoint = "AIS",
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
  return(ais_effort)
}
