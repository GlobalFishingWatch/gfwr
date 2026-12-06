# Get the Global Fishing Watch API base URL

Returns the `GFW_BASE_URL` environment variable if it is set and not
empty (ignoring leading/trailing whitespace). Otherwise, returns the
default production API base URL:
`"https://gateway.api.globalfishingwatch.org/v3/"`.

## Usage

``` r
gfw_base_url()
```
