# Base function to get vessel information from API and convert response to tibble

Base function to get vessel information from API and convert response to
tibble

## Usage

``` r
gfw_vessel_info(
  query = NULL,
  where = NULL,
  search_type = "search",
  ids = NULL,
  includes = NULL,
  match_fields = NULL,
  registries_info_data = c("ALL"),
  key = gfw_auth(),
  quiet = FALSE,
  print_request = FALSE,
  ...
)
```

## Arguments

- query:

  When `search_type = "search"`, a length-1 vector with the identity
  variable of interest, MMSI, IMO, call sign or ship name. A search by
  vessel name will return fuzzy results to account for variation in
  vessel names and potential misspellings

- where:

  When `search_type = "search"`, an SQL expression to find the vessel of
  interest.

- search_type:

  Type of vessel search to perform. Can be `"search"` (the default) to
  search for identity markers or `"id"` to search per `vesselId`.
  (Note:`"advanced"` and `"basic"` are no longer in use as of
  `gfwr 2.0.0.`).

- ids:

  When `search_type = "id"`, a vector with one or more `vesselId`s of
  interest.

- includes:

  Optional. Enhances the response with additional information depending
  on the selected `search_type`. If not specified, all supported values
  for the selected `search_type` will be returned. See **Details** below

- match_fields:

  Optional. Allows to filter by `matchFields` levels. Possible values:
  `"SEVERAL_FIELDS"`, `"NO_MATCH"`, `"ALL"`. Incompatible with `where`

- registries_info_data:

  when `search_type == "id"`, gets all the registry objects, only the
  delta or the latest. Defaults to "ALL".

  `"NONE"`

  : The API will return the most recent object only

  `"DELTA"`

  : The API will return only the objects when the vessel changed one or
    more identity properties

  `"ALL"`

  : The `registryInfo` array will return all objects we have in the
    vessel database

- key:

  Character, API token. Defaults to
  [`gfw_auth()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_auth.md).

- quiet:

  Boolean. Whether to print the number of vessels returned by the
  request and progress. Default is FALSE.

- print_request:

  Boolean. Whether to print the request, for debugging purposes. When
  contacting the GFW team it will be useful to send this string.

- ...:

  Other parameters, see API documentation.

## Details

- When `search_type = "search"` the search takes basic identity features
  like MMSI, IMO, callsign, shipname as inputs, using parameter
  `"query"`. For more advanced SQL searches, use parameter `"where"`.
  You can combine logic operators like `AND`, `OR`, `=`, `>=` , \<,
  `LIKE` (for fuzzy matching).

- Parameter **`includes`**: When `search_type = "search"`, supported
  values are:

  - `"OWNERSHIP"`:

    returns ownership information

  - `"AUTHORIZATIONS"`:

    lists public authorizations for the vessel

  - `"MATCH_CRITERIA"`:

    adds information about the reason why a vessel is returned. This
    provides related `vesselId`s identified through matching with vessel
    registry records and represents Global Fishing Watch's best estimate
    for linking AIS (self-reported) vessel positions to Vessel Identity
    information derived from public registries.

  When `search_type = "id"`, the supported value is
  `"POTENTIAL_RELATED_SELF_REPORTED_INFO"` and will returns all
  potential related self-reported vessel information mentioned above.

For detailed information about the Vessels API, please refer to the
official Global Fishing Watch API documentation:

- https://globalfishingwatch.org/our-apis/documentation#vessels-api

For more details on the Vessels API data caveats, please refer to the
official Global Fishing Watch API documentation:

- https://globalfishingwatch.org/our-apis/documentation#vessel-api-vessel-identity-information

- https://globalfishingwatch.org/our-apis/documentation#api-dataset

## References

Park, J., Van Osdel, J., Turner, J., Farthing, C.M., Miller, N.A.,
Linder, H.L., Ortuño Crespo, G., Carmine, G., Kroodsma, D.A., 2023.
Tracking elusive and shifting identities of the global fishing fleet.
Science Advances 9, eabp8200. <https://doi.org/10.1126/sciadv.abp8200>

## See also

For more details check the [Vessel identity
vignette](https://globalfishingwatch.github.io/gfwr/articles/identity.html)

See also how the Vessel API is used in [Vessel
Viewer](https://globalfishingwatch.org/our-apis/assets/2024_Vessel_Viewer_and_APIs_behind_It.pdf)

## Examples

``` r
if (FALSE) { # \dontrun{
library(gfwr)

# Simple search

gfw_vessel_info(query = 224224000, search_type = "search")

# Advanced search with where instead of query:
gfw_vessel_info(where = "ssvid = '441618000' OR imo = '9047271'",
                search_type = "search")

 # Vessel id search

 gfw_vessel_info(search_type = "id",
 ids = c("8c7304226-6c71-edbe-0b63-c246734b3c01",
 "6583c51e3-3626-5638-866a-f47c3bc7ef7c"))
 } # }
```
