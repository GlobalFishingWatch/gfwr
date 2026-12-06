# Parse a GFW API error response into a structured, user-friendly format

This function extracts detailed, structured error information from an
`httr2` response object. It supports:

- JSON error bodies that follow the GFW API error schema

- HTML error bodies (e.g., "413 Request Entity Too Large")

## Usage

``` r
parse_response_error(resp)
```

## Arguments

- resp:

  An `httr2` response object.

## Value

A list with:

- `status_code` – character string API/HTTP status code

- `error` – error name/description

- `messages` – list of `{title, detail}` entries

- `formatted` – pretty multi-line summary

## Details

Taken from httr2 docs:
https://httr2.r-lib.org/articles/wrapping-apis.html

## Examples

``` r
if (FALSE) { # \dontrun{
req <- httr2::request("https://gateway.api.globalfishingwatch.org/v3/4wings/report") |>
  httr2::req_headers(Authorization = paste("Bearer", "...")) |>
  httr2::req_error(body = \(resp) parse_response_error(resp)$formatted)

resp <- req |> httr2::req_perform()
} # }
```
