#' Retrieve vessel insights for one or several vessel IDs
#'
#' @description
#' The Global Fishing Watch (GFW) Insights API provides a set of vessel-level
#' analytical indicators ("vessel insights") that combine information on a
#' vessel's observed activity (primarily derived from AIS), vessel identity
#' records, and publicly available authorizations.
#'
#' The primary objective of vessel insights is to support risk-based
#' decision-making, operational planning, and due diligence by helping users
#' identify vessel characteristics and behaviors that may indicate an increased
#' likelihood of involvement in Illegal, Unreported, or Unregulated (IUU)
#' fishing.
#'
#' This function retrieves vessel insights for one or more vessel identifiers (IDs)
#' over a specified time period. Users may specify which insight types to
#' include. The response summarizes detected events and indicators; detailed
#' event-level information can be retrieved separately using the
#' Events API: https://globalfishingwatch.org/our-apis/documentation/docs/v3/events.
#'
#' @details
#' The following insight types are supported via the `includes` argument:
#' - Any apparent fishing events in no-take MPAs (`"FISHING"`)
#' - Any apparent fishing events detected in areas with no known RFMO authorization (`"FISHING"`)
#' - The vessel's AIS coverage metric (`"COVERAGE"`)
#' - Any AIS off/disabling events (`"GAP"`)
#' - If the vessel is present on an RFMO IUU vessel list (`"VESSEL-IDENTITY-IUU-VESSEL-LIST"`)
#' - The vessel's flag changes (`"VESSEL-IDENTITY-FLAG-CHANGES"`)
#' - The vessel's flag state presence under the Tokyo/Paris MOU black or grey lists (`"VESSEL-IDENTITY-MOU-LIST"`)
#' - Longline Set events (`"LONGLINE-SETS"`)
#'
#' The function returns a single-row tibble containing the requested insights.
#' Each insight column contains a nested data frame, while `vesselIdsWithoutIdentity` is a list-column.
#'
#' For detailed information about the Insights API, please refer to the official
#' Global Fishing Watch API documentation:
#' - [Vessel Insights API](https://globalfishingwatch.org/our-apis/documentation/docs/v3/insights)
#'
#' For more details on the Insights API data caveats, please refer to the official
#' Global Fishing Watch API documentation:
#' - [Fishing detected in no-take mpas](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api-fishing-detected-in-no-take-mpas) # nolint: line_length_linter.
#' - [Fishing event detected outside known authorized areas](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api-fishing-event-detected-outside-known-authorized-areas) # nolint: line_length_linter.
#' - [Coverage](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api-coverage) # nolint: line_length_linter.
#' - [Longline Set events](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api---longline-set-events) # nolint: line_length_linter.
#' - [RFMO IUU vessel list](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#insights-api---rfmo-iuu-vessel-list) # nolint: line_length_linter.
#' - [What does it mean that an API dataset is in prototype stage?](https://globalfishingwatch.org/our-apis/documentation/docs/v3/general-api-doc/data-caveats#what-does-it-mean-that-an-api-dataset-is-in-prototype-stage) # nolint: line_length_linter.
#'
#' @param includes Required. Character vector of insight types to include in
#' the response. Allowed values: `"COVERAGE"`, `"FISHING"`, `"GAP"`, `"LONGLINE-SETS"`,
#' `"VESSEL-IDENTITY-FLAG-CHANGES"`, `"VESSEL-IDENTITY-IUU-VESSEL-LIST"`, `"VESSEL-IDENTITY-MOU-LIST"`.
#' Example: `c("FISHING", "GAP")`.
#'
#' @param start_date Required. The start date for the insights period in
#' `"YYYY-MM-DD"` format or Date. Example: `"2020-01-01"`.
#'
#' @param end_date Required. The end date for the insights period in
#' `"YYYY-MM-DD"` format or Date. Example: `"2025-03-03"`.
#'
#' @param vessels Required. Character vector of vessel IDs to retrieve insights for.
#' Each vessel ID must be a non-empty character string.
#' Example: `c("785101812-2127-e5d2-e8bf-7152c5259f5f", "3df6b8616-648d-385a-ec75-b9a0779f6d70")`.
#'
#' @param key Character, API token. Defaults to [gfw_auth()].
#'
#' @param print_request Boolean. Whether to print the request, for debugging
#' purposes. When contacting the GFW team it will be useful to send this string.
#'
#' @return
#' A single-row tibble containing the requested vessel insights,
#' with the following columns:
#' \describe{
#'   \item{`period`}{A nested tibble containing the requested insights period. See the `period` data-frame below.}
#'   \item{`vesselIdsWithoutIdentity`}{A list-column containing vessel IDs returned by the API without identity
#'   information. If the API field is absent or `NULL`, the list element is an empty list.}
#'   \item{`gap`}{A nested tibble containing AIS-off insights. See the `gap` data-frame below.}
#'   \item{`coverage`}{A nested tibble containing coverage insights. See the `coverage` data-frame below.}
#'   \item{`apparentFishing`}{A nested tibble containing apparent fishing insights. See the `apparentFishing`
#'   data-frame below.}
#'   \item{`vesselIdentity`}{A nested tibble containing FLAG CHANGES, IUU, and MOU insights. See the `vesselIdentity`
#'   data-frame below.}
#'   \item{`apparentLongLineSetEvents`}{A nested tibble containing apparent longline set insights. See the
#'   `apparentLongLineSetEvents` data-frame below.}
#' }
#'
#' The nested data frames have the following structures:
#'
#' **`period` data frame**
#' \describe{
#'   \item{`startDate`}{Start date of the insights period, as character.}
#'   \item{`endDate`}{End date of the insights period, as character.}
#' }
#'
#' **`gap` data frame**
#' \describe{
#'   \item{`startDate`}{Start date of the insights period, as character.}
#'   \item{`endDate`}{End date of the insights period, as character.}
#'   \item{`datasets`}{The datasets used for AIS off insights, as character. Each dataset occupies a separate row.}
#'   \item{`historicalCounters_events`}{The total number of historical events, as integer.}
#'   \item{`historicalCounters_eventsGapOff`}{The number of historical events with AIS gaps, as integer.}
#'   \item{`historicalCounters_eventsInNoTakeMPAs`}{The number of historical events in no-take MPAs, as integer.}
#'   \item{`historicalCounters_eventsInRFMOWithoutKnownAuthorization`}{The number of historical events in RFMOs without
#'   known authorization, as integer.}
#'   \item{`periodSelectedCounters_events`}{The total number of events in the selected period, as integer.}
#'   \item{`periodSelectedCounters_eventsGapOff`}{The number of events with AIS gaps in the selected period,
#'   as integer.}
#'   \item{`periodSelectedCounters_eventsInNoTakeMPAs`}{The number of events in no-take MPAs in the selected period,
#'   as integer.}
#'   \item{`periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization`}{The number of events in RFMOs without known
#'   authorization in the selected period, as integer.}
#' }
#'
#' **`coverage` data frame**
#' \describe{
#'   \item{`startDate`}{Start date of the insights period, as character.}
#'   \item{`endDate`}{End date of the insights period, as character.}
#'   \item{`blocks`}{The number of blocks covered, as character.}
#'   \item{`blocksWithPositions`}{The number of blocks with positions, as character.}
#'   \item{`percentage`}{The percentage of coverage, as double.}
#' }
#'
#' **`apparentFishing` data frame**
#' \describe{
#'   \item{`startDate`}{Start date of the insights period, as character.}
#'   \item{`endDate`}{End date of the insights period, as character.}
#'   \item{`datasets`}{The datasets used for apparent fishing insights, as character. Each dataset occupies a separate
#'   row.}
#'   \item{`historicalCounters_events`}{The total number of historical events, as integer.}
#'   \item{`historicalCounters_eventsInRFMOWithoutKnownAuthorization`}{The number of historical events in RFMOs without
#'   known authorization, as integer.}
#'   \item{`historicalCounters_eventsInNoTakeMPAs`}{The number of historical events in no-take MPAs, as integer.}
#'   \item{`periodSelectedCounters_events`}{The total number of events in the selected period, as integer.}
#'   \item{`periodSelectedCounters_eventsInNoTakeMPAs`}{The number of events in no-take MPAs in the selected period,
#'   as integer.}
#'   \item{`periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization`}{The number of events in RFMOs without known
#'   authorization in the selected period, as integer.}
#' }
#'
#' **`vesselIdentity` data frame**
#' \describe{
#'   \item{`startDate`}{Start date of the insights period, as character.}
#'   \item{`endDate`}{End date of the insights period, as character.}
#'   \item{`datasets`}{Vessel identity dataset identifier used for FLAG CHANGES, IUU, and MOU insights, as character.
#'   Each dataset occupies a separate row.}
#'   \item{`flagsChanges_totalTimesListed`}{The total times vessel FLAG CHANGES listed, as integer.}
#'   \item{`flagsChanges_totalTimesListedInThePeriod`}{The total times vessel FLAG CHANGES listed in the period,
#'   as integer.}
#'   \item{`iuuVesselList_totalTimesListed`}{The total times vessel listed in IUU, as integer.}
#'   \item{`iuuVesselList_totalTimesListedInThePeriod`}{The total times vessel listed in IUU in the period,
#'   as integer.}
#'   \item{`mouList_paris_totalTimesListed`}{The total times vessel listed in Paris MOU, as integer.}
#'   \item{`mouList_paris_totalTimesListedInThePeriod`}{The total times vessel listed in Paris MOU in the period,
#'   as integer.}
#'   \item{`mouList_tokyo_totalTimesListed`}{The total times vessel listed in Tokyo MOU, as integer.}
#'   \item{`mouList_tokyo_totalTimesListedInThePeriod`}{The total times vessel listed in Tokyo MOU in the period,
#'   as integer.}
#' }
#'
#' **`apparentLongLineSetEvents` data frame**
#' \describe{
#'   \item{`startDate`}{Start date of the insights period, as character.}
#'   \item{`endDate`}{End date of the insights period, as character.}
#'   \item{`datasets`}{The datasets used for apparent longline set events insights, as character. Each dataset occupies
#'   a separate row.}
#'   \item{`count`}{The total number of apparent longline set events, as integer.}
#'   \item{`entirelyDay_events`}{Number of longline set events classified as entirely during the day, as integer.}
#'   \item{`mostlyDay_events`}{Number of longline set events classified as mostly during the day, as integer.}
#'   \item{`dayAndNight_events`}{Number of longline set events classified as occurring during both day and night,
#'   as integer.}
#'   \item{`mostlyNight_events`}{Number of longline set events classified as mostly during the night, as integer.}
#'   \item{`entirelyNight_events`}{Number of longline set events classified as entirely during the night, as integer.}
#'   \item{`unclassified_events`}{Number of longline set events without a day/night classification, as integer.}
#' }
#'
#' All seven top-level columns are returned regardless of the requested
#' insight types. If an insight section is absent or `NULL` in the API
#' response, its corresponding nested tibble is returned as a typed
#' one-row tibble with `NA` values. The `vesselIdsWithoutIdentity` field
#' defaults to an empty list when absent or `NULL`.
#'
#' The `datasets` column in the `gap`, `apparentFishing`, `vesselIdentity`,
#' and `apparentLongLineSetEvents` data frames may contain multiple rows
#' when the API returns multiple dataset identifiers.
#'
#' @examples
#' \dontrun{
#' library(gfwr)
#'
#' # Retrieve apparent fishing-related insights for a single vessel
#' fishing_insights <- gfw_vessel_insights(
#'   includes = c("FISHING"),
#'   start_date = "2020-01-01",
#'   end_date = "2025-03-03",
#'   vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f"),
#'   print_request = TRUE
#' )
#'
#' # Retrieve AIS gap (AIS-off) insights for a single vessel
#' gap_insights <- gfw_vessel_insights(
#'   includes = c("GAP"),
#'   start_date = "2020-01-01",
#'   end_date = "2025-03-03",
#'   vessels = c("bc4a3e144-4222-1616-ead0-c80f153c7a8c")
#' )
#'
#' # Retrieve AIS coverage metrics insights for a single vessel
#' coverage_insights <- gfw_vessel_insights(
#'   includes = c("COVERAGE"),
#'   start_date = as.Date("2020-01-01"),
#'   end_date = as.Date("2025-03-03"),
#'   vessels = c("bc4a3e144-4222-1616-ead0-c80f153c7a8c")
#' )
#'
#' # Retrieve longline set insights for a single vessel
#' longline_set_insights <- gfw_vessel_insights(
#'   includes = c("LONGLINE-SETS"),
#'   start_date = as.Date("2020-01-01"),
#'   end_date = as.Date("2025-03-03"),
#'   vessels = c("2339c52c3-3a84-1603-f968-d8890f23e1ed")
#' )
#'
#' # Retrieve being listed in IUU list insights for a single vessel
#' iuu_insights <- gfw_vessel_insights(
#'   includes = c("VESSEL-IDENTITY-IUU-VESSEL-LIST"),
#'   start_date = "2020-01-01",
#'   end_date = "2025-03-03",
#'   vessels = c("3df6b8616-648d-385a-ec75-b9a0779f6d70")
#' )
#'
#' # Retrieve flag changes insights for a single vessel
#' flag_changes_insights <- gfw_vessel_insights(
#'   includes = c("VESSEL-IDENTITY-FLAG-CHANGES"),
#'   start_date = "2020-01-01",
#'   end_date = "2025-03-03",
#'   vessels = c("3df6b8616-648d-385a-ec75-b9a0779f6d70")
#' )
#'
#' # Retrieve flag state presence under the Tokyo/Paris MOU black or grey lists
#' # insights for a single vessel
#' mou_insights <- gfw_vessel_insights(
#'   includes = c("VESSEL-IDENTITY-MOU-LIST"),
#'   start_date = "2020-01-01",
#'   end_date = "2025-03-03",
#'   vessels = c("bc4a3e144-4222-1616-ead0-c80f153c7a8c")
#' )
#'
#' # Retrieve all available insights for multiple vessels
#' all_insights <- gfw_vessel_insights(
#'   includes = c(
#'     "COVERAGE",
#'     "FISHING",
#'     "GAP",
#'     "LONGLINE-SETS",
#'     "VESSEL-IDENTITY-FLAG-CHANGES",
#'     "VESSEL-IDENTITY-IUU-VESSEL-LIST",
#'     "VESSEL-IDENTITY-MOU-LIST"
#'   ),
#'   start_date = "2020-01-01",
#'   end_date = "2025-03-03",
#'   vessels = c(
#'     "785101812-2127-e5d2-e8bf-7152c5259f5f",
#'     "bc4a3e144-4222-1616-ead0-c80f153c7a8c",
#'     "3df6b8616-648d-385a-ec75-b9a0779f6d70"
#'   ),
#'   print_request = TRUE
#' )
#' }
#'
#' @export
gfw_vessel_insights <- function(includes = NULL,
                                start_date = NULL,
                                end_date = NULL,
                                vessels = NULL,
                                key = gfw_auth(),
                                print_request = FALSE) {
  # Validate includes ---------------------------------------------------------

  allowed_includes <- c(
    "COVERAGE",
    "FISHING",
    "GAP",
    "LONGLINE-SETS",
    "VESSEL-IDENTITY-FLAG-CHANGES",
    "VESSEL-IDENTITY-IUU-VESSEL-LIST",
    "VESSEL-IDENTITY-MOU-LIST"
  )

  if (!is.character(includes) || length(includes) == 0L) {
    cli::cli_abort("{.arg includes} is required and must be a non-empty character vector.")
  }

  includes <- trimws(toupper(includes))
  invalid_includes <- unique(setdiff(includes, allowed_includes))

  if (length(invalid_includes) > 0L) {
    cli::cli_abort(
      c(
        "Invalid {.arg includes} value(s).",
        "x" = "Unknown value(s): {.val {invalid_includes}}.",
        "i" = "Allowed values: {.or {.val {allowed_includes}}}."
      )
    )
  }

  includes <- unique(includes)

  # Validate dates ------------------------------------------------------------

  parse_date <- function(x, name) {
    if (inherits(x, "Date")) {
      return(x)
    }
    if (is.character(x)) {
      parsed <- suppressWarnings(lubridate::ymd(x))
      if (!is.na(parsed)) {
        return(parsed)
      }
    }

    cli::cli_abort(
      c(
        "Invalid {.arg {name}} value.",
        "x" = "Supplied value: {.val {x}}.",
        "i" = "{.arg {name}} must be in {.val YYYY-MM-DD} format or a {.cls Date} object."
      )
    )
  }

  start_date <- parse_date(start_date, "start_date")
  end_date <- parse_date(end_date, "end_date")

  if (start_date > end_date) {
    cli::cli_abort(
      c(
        "Invalid date range.",
        "x" = "{.arg start_date} must be less than or equal to {.arg end_date}.",
        "i" = "Supplied range: {.val {start_date}} to {.val {end_date}}."
      )
    )
  }

  # Validate vessels ----------------------------------------------------------

  if (!is.character(vessels) || length(vessels) == 0L) {
    cli::cli_abort("{.arg vessels} is required and must be a non-empty character vector.")
  }

  vessels <- trimws(vessels)
  invalid_vessels <- vessels[is.na(vessels) | vessels == ""]

  if (length(invalid_vessels) > 0L) {
    cli::cli_abort(
      c(
        "Invalid {.arg vessels} value(s).",
        "x" = "Invalid value(s): {.val {invalid_vessels}}.",
        "i" = "Each vessel ID must be a non-empty, non-NA character string."
      )
    )
  }

  vessels <- unique(vessels)

  # Validate key --------------------------------------------------------------
  if (is.null(key) || identical(key, "") || is.na(key)) {
    cli::cli_abort(
      c(
        "No API token found.",
        "i" = "Set {.envvar GFW_TOKEN} or pass a valid {.arg key}."
      )
    )
  }

  # Build API request body ----------------------------------------------------
  dataset_id <- "public-global-vessel-identity:latest"
  req_body <- list(
    includes = as.list(includes),
    startDate = format(start_date, "%Y-%m-%d"),
    endDate = format(end_date, "%Y-%m-%d"),
    vessels = purrr::map(vessels, \(x) list(datasetId = dataset_id, vesselId = x))
  )

  # Build API request ---------------------------------------------------------
  req <- httr2::request(gfw_base_url()) |>
    httr2::req_url_path_append("insights/vessels") |>
    httr2::req_auth_bearer_token(key) |>
    httr2::req_headers(
      `Content-Type` = "application/json"
    ) |>
    httr2::req_user_agent(gfw_user_agent()) |>
    httr2::req_body_json(req_body) |>
    httr2::req_error(body = \(x) parse_response_error(x)$formatted)

  if (print_request) {
    print(req)
  }

  # Perform request
  resp <- req |> httr2::req_perform()

  # Build API response --------------------------------------------------------

  # Extract JSON response body
  resp_body <- httr2::resp_body_json(resp, check_type = TRUE, simplifyVector = FALSE)

  # Normalize response body
  resp_body <- resp_body |>
    purrr::map(\(x) if (is.null(x) || identical(x, NA)) list() else x) |>
    purrr::map(\(x) list(x))

  # Transform response body to dataframe
  resp_df <- tibble::tibble(!!!resp_body)

  # Build API result ----------------------------------------------------------

  # Transform, unnest and normalize `period` to dataframe
  # or return a typed 1-row dataframe if `period` is absent or NULL
  period_df <- tibble::tibble(
    startDate = NA_character_,
    endDate = NA_character_
  )
  period_cols <- c("period")
  if (
    nrow(resp_df) > 0L &&
      all(period_cols %in% names(resp_df)) &&
      length(resp_df$period[[1L]]) > 0L
  ) {
    period_df <- resp_df |>
      dplyr::select(tidyselect::all_of(period_cols)) |>
      tidyr::unnest_wider(tidyselect::all_of(period_cols))
  }

  # Extract and normalize `vesselIdsWithoutIdentity`
  # or return a list of list if `vesselIdsWithoutIdentity` is absent or NULL
  vessel_ids_without_identity <- list(list())
  vessel_ids_without_identity_cols <- c("vesselIdsWithoutIdentity")
  if (
    nrow(resp_df) > 0L &&
      all(vessel_ids_without_identity_cols %in% names(resp_df)) &&
      length(resp_df$vesselIdsWithoutIdentity[[1L]]) > 0L
  ) {
    vessel_ids_without_identity <- resp_df |>
      dplyr::pull(tidyselect::all_of(vessel_ids_without_identity_cols))
  }

  # Transform, unnest and normalize `gap` (i.e., "GAP" insights) to dataframe
  # or return a typed 1-row dataframe if `gap` is absent or NULL
  gap_df <- tibble::tibble(
    startDate = NA_character_,
    endDate = NA_character_,
    datasets = NA_character_,
    historicalCounters_events = NA_integer_,
    historicalCounters_eventsGapOff = NA_integer_,
    historicalCounters_eventsInNoTakeMPAs = NA_integer_,
    historicalCounters_eventsInRFMOWithoutKnownAuthorization = NA_integer_,
    periodSelectedCounters_events = NA_integer_,
    periodSelectedCounters_eventsGapOff = NA_integer_,
    periodSelectedCounters_eventsInNoTakeMPAs = NA_integer_,
    periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization = NA_integer_
  )
  gap_cols <- c("period", "gap")
  if (
    nrow(resp_df) > 0L &&
      all(gap_cols %in% names(resp_df)) &&
      length(resp_df$gap[[1L]]) > 0L
  ) {
    gap_periodic_counters_cols <- c("historicalCounters", "periodSelectedCounters")
    gap_datasets_cols <- c("datasets")
    gap_df <- resp_df |>
      dplyr::select(tidyselect::all_of(gap_cols)) |>
      tidyr::unnest_wider(tidyselect::all_of(gap_cols)) |>
      tidyr::unnest_wider(tidyselect::any_of(gap_periodic_counters_cols), names_sep = "_") |>
      tidyr::unnest_longer(tidyselect::any_of(gap_datasets_cols))
  }

  # Transform, unnest and normalize `coverage` (i.e., "COVERAGE" insights) to dataframe
  # or return a typed 1-row dataframe if `coverage` is absent or NULL
  coverage_df <- tibble::tibble(
    startDate = NA_character_,
    endDate = NA_character_,
    blocks = NA_character_,
    blocksWithPositions = NA_character_,
    percentage = NA_real_
  )
  coverage_cols <- c("period", "coverage")
  if (
    nrow(resp_df) > 0L &&
      all(coverage_cols %in% names(resp_df)) &&
      length(resp_df$coverage[[1L]]) > 0L
  ) {
    coverage_df <- resp_df |>
      dplyr::select(tidyselect::all_of(coverage_cols)) |>
      tidyr::unnest_wider(tidyselect::all_of(coverage_cols))
  }

  # Transform, unnest and normalize `apparentFishing` (i.e., "FISHING" insights) to dataframe
  # or return a typed 1-row dataframe if `apparentFishing` is absent or NULL
  apparent_fishing_df <- tibble::tibble(
    startDate = NA_character_,
    endDate = NA_character_,
    datasets = NA_character_,
    historicalCounters_events = NA_integer_,
    historicalCounters_eventsInRFMOWithoutKnownAuthorization = NA_integer_,
    historicalCounters_eventsInNoTakeMPAs = NA_integer_,
    periodSelectedCounters_events = NA_integer_,
    periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization = NA_integer_,
    periodSelectedCounters_eventsInNoTakeMPAs = NA_integer_
  )
  apparent_fishing_cols <- c("period", "apparentFishing")
  if (
    nrow(resp_df) > 0L &&
      all(apparent_fishing_cols %in% names(resp_df)) &&
      length(resp_df$apparentFishing[[1L]]) > 0L
  ) {
    apparent_fishing_periodic_counters_cols <- c("historicalCounters", "periodSelectedCounters")
    apparent_fishing_datasets_cols <- c("datasets")
    apparent_fishing_df <- resp_df |>
      dplyr::select(tidyselect::all_of(apparent_fishing_cols)) |>
      tidyr::unnest_wider(tidyselect::all_of(apparent_fishing_cols)) |>
      tidyr::unnest_wider(tidyselect::any_of(apparent_fishing_periodic_counters_cols), names_sep = "_") |>
      tidyr::unnest_longer(tidyselect::any_of(apparent_fishing_datasets_cols))
  }

  # Transform, unnest and normalize `vesselIdentity` (i.e., "VESSEL-IDENTITY-FLAG-CHANGES",
  # "VESSEL-IDENTITY-IUU-VESSEL-LIST", "VESSEL-IDENTITY-MOU-LIST" insights) to dataframe
  # or return a typed 1-row dataframe if `vesselIdentity` is absent or NULL
  vessel_identity_df <- tibble::tibble(
    startDate = NA_character_,
    endDate = NA_character_,
    datasets = NA_character_,
    flagsChanges_totalTimesListed = NA_integer_,
    flagsChanges_totalTimesListedInThePeriod = NA_integer_,
    iuuVesselList_totalTimesListed = NA_integer_,
    iuuVesselList_totalTimesListedInThePeriod = NA_integer_,
    mouList_paris_totalTimesListed = NA_integer_,
    mouList_paris_totalTimesListedInThePeriod = NA_integer_,
    mouList_tokyo_totalTimesListed = NA_integer_,
    mouList_tokyo_totalTimesListedInThePeriod = NA_integer_
  )
  vessel_identity_cols <- c("period", "vesselIdentity")
  if (
    nrow(resp_df) > 0L &&
      all(vessel_identity_cols %in% names(resp_df)) &&
      length(resp_df$vesselIdentity[[1L]]) > 0L
  ) {
    vessel_identity_periodic_value_list_cols <- c("flagsChanges", "iuuVesselList", "mouList")
    vessel_identity_mou_list_cols <- c("mouList_tokyo", "mouList_paris")
    vessel_identity_datasets_cols <- c("datasets")
    vessel_identity_df <- resp_df |>
      dplyr::select(tidyselect::all_of(vessel_identity_cols)) |>
      tidyr::unnest_wider(tidyselect::all_of(vessel_identity_cols)) |>
      tidyr::unnest_wider(tidyselect::any_of(vessel_identity_periodic_value_list_cols), names_sep = "_") |>
      tidyr::unnest_wider(tidyselect::any_of(vessel_identity_mou_list_cols), names_sep = "_") |>
      tidyr::unnest_longer(tidyselect::any_of(vessel_identity_datasets_cols))
  }

  # Transform, unnest and normalize `apparentLongLineSetEvents` (i.e., "LONGLINE-SETS" insights) to dataframe
  # or return a typed 1-row dataframe if `apparentLongLineSetEvents` is absent or NULL
  apparent_longline_set_df <- tibble::tibble(
    startDate = NA_character_,
    endDate = NA_character_,
    datasets = NA_character_,
    count = NA_integer_,
    entirelyDay_events = NA_integer_,
    mostlyDay_events = NA_integer_,
    dayAndNight_events = NA_integer_,
    mostlyNight_events = NA_integer_,
    entirelyNight_events = NA_integer_,
    unclassified_events = NA_integer_
  )
  apparent_longline_set_cols <- c("period", "apparentLongLineSetEvents")
  if (
    nrow(resp_df) > 0L &&
      all(apparent_longline_set_cols %in% names(resp_df)) &&
      length(resp_df$apparentLongLineSetEvents[[1L]]) > 0L
  ) {
    apparent_longline_set_indicator_cols <- c(
      "entirelyDay", "mostlyDay", "dayAndNight", "mostlyNight", "entirelyNight",
      "unclassified"
    )
    apparent_longline_set_datasets_cols <- c("datasets")
    apparent_longline_set_df <- resp_df |>
      dplyr::select(tidyselect::all_of(apparent_longline_set_cols)) |>
      tidyr::unnest_wider(tidyselect::all_of(apparent_longline_set_cols)) |>
      tidyr::unnest_wider(tidyselect::any_of(apparent_longline_set_indicator_cols), names_sep = "_") |>
      tidyr::unnest_longer(tidyselect::any_of(apparent_longline_set_datasets_cols))
  }

  # Combine the insights into a typed, 1-row dataframe
  result_df <- tibble::tibble(
    period = period_df,
    vesselIdsWithoutIdentity = vessel_ids_without_identity,
    gap = gap_df,
    coverage = coverage_df,
    apparentFishing = apparent_fishing_df,
    vesselIdentity = vessel_identity_df,
    apparentLongLineSetEvents = apparent_longline_set_df
  )

  return(result_df)
}
