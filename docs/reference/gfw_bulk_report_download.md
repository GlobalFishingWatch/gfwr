# Download files of a previously created bulk report

Checks the status of a previously created bulk report and, if it is
`"done"`, downloads the requested file(s) (i.e., `"DATA"`, `"README"`,
or `"GEOM"`).

Downloaded files are stored locally in a structured cache directory:
`data_dir/bulk-reports/<report_id>/`.

**Important:** Generating a bulk report can take several minutes to
several hours. By default this function does not wait: if the report
status is `"pending"` or `"processing"`, it informs the user and returns
`NULL` invisibly, so the user can come back later. Use
[`gfw_bulk_report_by_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_bulk_report_by_id.md)
or
[`gfw_bulk_report_get_all()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_bulk_report_get_all.md)
to check the status, or set `wait = TRUE` to poll until the report is
`"done"` or `"failed"`.

The function will throw an error if:

- The bulk report status is `"failed"`.

- `wait = TRUE` and the `max_runtime` is exceeded.

- A file download fails.

## Usage

``` r
gfw_bulk_report_download(
  id,
  files = c("DATA", "README", "GEOM"),
  data_dir = NULL,
  overwrite = FALSE,
  wait = FALSE,
  max_runtime = 3600L,
  key = gfw_auth(),
  print_request = FALSE
)
```

## Arguments

- id:

  Required. Character. Unique identifier (ID) of the bulk report, as
  returned by
  [`gfw_bulk_report_create()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_bulk_report_create.md).
  Example: `"adbb9b62-5c08-4142-82e0-b2b575f3e058"`.

- files:

  Optional. Character vector. Type(s) of bulk report file to download.
  Defaults to `c("DATA", "README", "GEOM")`. Allowed values: `"DATA"`,
  `"README"`, `"GEOM"`. Example: `"DATA"`.

- data_dir:

  Optional. Character. Directory where downloaded files should be
  stored. Defaults to `GFW_DATA_DIR` or a package-specific cache
  directory (see
  [`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html)).

- overwrite:

  Optional. Logical. If `TRUE`, previously downloaded files are
  replaced. If `FALSE`, files already in `data_dir` are reused. Defaults
  to `FALSE`.

- wait:

  Optional. Logical. If `TRUE`, polls the bulk report status with
  exponential backoff until it is `"done"` or `"failed"` before
  downloading. If `FALSE`, checks the status once and returns
  immediately if the report is not ready. Defaults to `FALSE`.

- max_runtime:

  Optional. Integer. Maximum time in seconds to wait for the report when
  `wait = TRUE`. Ignored when `wait = FALSE`. Defaults to `3600` (1
  hour). Example: `3600`.

- key:

  Character. API token. Defaults to
  [`gfw_auth()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_auth.md).

- print_request:

  Boolean. Whether to print the request, for debugging purposes. When
  contacting the GFW team it will be useful to send this string.

## Value

If the bulk report is `"done"`, a named character vector, invisibly,
with the local paths of the downloaded files, named by file type:

- `DATA`:

  Path to the bulk report data file.

- `README`:

  Path to the bulk report README documentation file.

- `GEOM`:

  Path to the bulk report geometry file.

If the bulk report is not ready yet (`"pending"` or `"processing"`) and
`wait = FALSE`, `NULL`, invisibly.

## Details

For detailed information about the Bulk Download API endpoints, please
refer to the official Global Fishing Watch API documentation:

- https://globalfishingwatch.org/our-apis/documentation#get-bulk-report-by-id

- https://globalfishingwatch.org/our-apis/documentation#download-bulk-report-url-file

- https://globalfishingwatch.org/our-apis/documentation#bulk-download-api

For more details on the bulk report data caveats, please refer to the
official Global Fishing Watch API documentation:

- https://globalfishingwatch.org/our-apis/documentation#sar-fixed-infrastructure-data-caveats

## Examples

``` r
if (FALSE) { # \dontrun{
library(gfwr)

# Create a bulk report for SAR fixed infrastructure with oil structure filters in Argentina EEZ
report_created <- gfw_bulk_report_create(
  name = "sar-fixed-infrastructure-gfwr-package-example-download-1",
  dataset = "public-fixed-infrastructure-data:latest",
  format = "CSV",
  region = list(
    dataset = "public-eez-areas",
    id = "8466"
  ),
  filters = c(
    "label = 'oil'",
    "structure_start_date between '2020-01-01' and '2025-01-01'"
  )
)
report_id <- report_created$id[[1]]

# Later: check the status of the bulk report
gfw_bulk_report_by_id(id = report_id)$status

# Or list your most recent bulk reports and their status
gfw_bulk_report_get_all(limit = 5)

# Download all files once the report is "done"
# (returns NULL with a message if it is not ready yet)
report_files <- gfw_bulk_report_download(id = report_id)

# Download only the data file and read it
data_file <- gfw_bulk_report_download(id = report_id, files = "DATA")
report_data <- readr::read_csv(data_file[["DATA"]])

# Alternatively, wait until the report is ready (up to 30 minutes) and then download
report_files <- gfw_bulk_report_download(
  id = report_id,
  wait = TRUE,
  max_runtime = 1800,
  print_request = TRUE
)
} # }
```
