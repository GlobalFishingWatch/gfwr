#' Get signed URL to download file of the previously created bulk report
#'
#' @description
#' Retrieve a signed URL that points to a downloadable
#' file hosted on Global Fishing Watch's cloud infrastructure to download file(s)
#' (i.e., `"DATA"`, `"README"`, or `"GEOM"`) of the previously created bulk report.
#'
#' @details
#' For detailed information about the Download bulk Report (URL File) API
#' endpoint, please refer to the official Global Fishing Watch API documentation:
#' - https://globalfishingwatch.org/our-apis/documentation#download-bulk-report-url-file
#' - https://globalfishingwatch.org/our-apis/documentation#bulk-download-api
#'
#' For more details on the Download bulk Report (URL File) data caveats, please refer to the
#' official Global Fishing Watch API documentation:
#' - https://globalfishingwatch.org/our-apis/documentation#sar-fixed-infrastructure-data-caveats
#'
#' @param id Required. Character. Unique identifier (ID) of the bulk report. Example:
#' `"adbb9b62-5c08-4142-82e0-b2b575f3e058"`.
#'
#' @param file Required. Character. Type of bulk report file. Defaults to `"DATA"`.
#' Allowed values: `"DATA"`, `"README"`, `"GEOM"`. Example: `"DATA"`.
#'
#' @param key Character. API token. Defaults to [gfw_auth()].
#'
#' @param print_request Boolean. Whether to print the request, for debugging
#' purposes. When contacting the GFW team it will be useful to send this string.
#'
#' @return
#' A single-row tibble with the signed URL to download bulk report file,
#' containing following columns:
#' \describe{
#'   \item{`url`}{The signed URL for downloading the requested file.}
#' }
#' @noRd
#' @examples
#' \dontrun{
#' library(gfwr)
#'
#' # Retrieve most recent successfully completed report
#' completed_reports <- gfw_bulk_report_get_all(
#'   limit = 1,
#'   sort = "-createdAt",
#'   status = "done"
#' )
#' report_id <- completed_reports$id[[1]]
#'
#' # Get signed URL for the main data file
#' data_url <- gfw_bulk_report_url(
#'   id = report_id,
#'   file = "DATA"
#' )
#'
#' # Get signed URL for the README documentation file
#' readme_url <- gfw_bulk_report_url(
#'   id = report_id,
#'   file = "README",
#'   print_request = TRUE
#' )
#' }
#'
gfw_bulk_report_url <- function(id = NULL,
                                file = NULL,
                                key = gfw_auth(),
                                print_request = FALSE) {
  ## Validate report id -------------------------------------------------------
  if (!rlang::is_string(id) || !nzchar(id)) {
    cli::cli_abort("`id` is required and must be a non-empty character string.")
  }

  ## Validate file ------------------------------------------------------------
  if (!rlang::is_string(file) || !nzchar(file)) {
    cli::cli_abort("`file` is required and must be a non-empty character string.")
  }

  file <- rlang::arg_match0(
    arg = toupper(trimws(as.character(file))),
    values = c("DATA", "README", "GEOM"),
    arg_nm = "file"
  )

  ## Validate key -------------------------------------------------------------
  if (!rlang::is_string(key) || !nzchar(key)) {
    cli::cli_abort("No API token found. Set `GFW_TOKEN` or pass `key`.")
  }

  ## Build API request --------------------------------------------------------
  req <- httr2::request(gfw_base_url()) |>
    httr2::req_url_path_append("bulk-reports", id, "download-file-url") |>
    httr2::req_url_query(file = file) |>
    httr2::req_auth_bearer_token(key) |>
    httr2::req_headers(
      `Content-Type` = "application/json"
    ) |>
    httr2::req_user_agent(gfw_user_agent()) |>
    httr2::req_error(body = \(x) parse_response_error(x)$formatted)

  if (print_request) {
    print(req)
  }

  # Perform request
  resp <- req |> httr2::req_perform()

  ## Build API response -------------------------------------------------------

  # Extract JSON response body
  resp_body <- httr2::resp_body_json(resp, check_type = TRUE, simplifyVector = FALSE)

  # Normalize and transform response body to dataframe
  resp_df <- resp_body |>
    purrr::map(\(val) {
      if (is.null(val)) NA else if (is.list(val) || length(val) > 1) list(val) else val
    }) |>
    tibble::as_tibble_row()

  cli::cli_inform(c(
    "v" = "Bulk report {.val {resp_df$id[[1]]}} created (status: {.val {resp_df$status[[1]]}}).",
    "i" = "Generation can take minutes to hours. Check progress with {.run gfwr::gfw_get_bulk_report_by_id(\"{resp_df$id[[1]]}\")}.",
    "i" = "When status is {.val done}, download with {.run gfwr::gfw_download_bulk_report(\"{resp_df$id[[1]]}\")}."
  ))

  return(resp_df)
}

