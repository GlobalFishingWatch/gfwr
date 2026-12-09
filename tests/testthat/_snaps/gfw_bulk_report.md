# gfw_bulk_report_create: region_source and region must go together

    Code
      gfw_bulk_report_create(name = "test", region_source = "EEZ")
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region_source` and `region` must be supplied together.
    Code
      gfw_bulk_report_create(name = "test", region = 8466)
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region_source` and `region` must be supplied together.

# gfw_bulk_report_create: invalid region_source triggers error

    Code
      gfw_bulk_report_create(name = "test", region_source = "OCEAN", region = 1)
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region_source` must be one of "EEZ", "MPA", "RFMO", or "USER_SHAPEFILE", not "OCEAN".
    Code
      gfw_bulk_report_create(name = "test", region_source = c("EEZ", "MPA"), region = 1)
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region_source` must be a single string.

# gfw_bulk_report_create: invalid region id triggers error

    Code
      gfw_bulk_report_create(name = "test", region_source = "EEZ", region = c(1, 2))
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` must be a single EEZ id (numeric or character).
    Code
      gfw_bulk_report_create(name = "test", region_source = "MPA", region = NA)
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` must be a single MPA id (numeric or character).
    Code
      gfw_bulk_report_create(name = "test", region_source = "RFMO", region = "")
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` must be a single RFMO id (numeric or character).
    Code
      gfw_bulk_report_create(name = "test", region_source = "EEZ", region = list(id = 1))
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` must be a single EEZ id (numeric or character).

# gfw_bulk_report_create: sf region needs USER_SHAPEFILE

    Code
      gfw_bulk_report_create(name = "test", region_source = "EEZ", region = gfw_test_shape)
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` is a spatial object but `region_source` is "EEZ".
      i Use `region_source = "USER_SHAPEFILE"` for custom polygons.

# gfw_bulk_report_create: invalid USER_SHAPEFILE region triggers error

    Code
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = 12345)
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` could not be parsed into a valid spatial object.
      i With `region_source = "USER_SHAPEFILE"`, supply an sf/sfc/sfg polygon, a GeoJSON string or a nested list representing GeoJSON.
      Caused by error in `gfw_bulk_report_geojson()`:
      ! unsupported type
    Code
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = "not-json")
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` could not be parsed into a valid spatial object.
      i With `region_source = "USER_SHAPEFILE"`, supply an sf/sfc/sfg polygon, a GeoJSON string or a nested list representing GeoJSON.
      Caused by error:
      ! Invalid JSON
    Code
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = list(
        type = "Polygon"))
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` could not be parsed into a valid spatial object.
      i With `region_source = "USER_SHAPEFILE"`, supply an sf/sfc/sfg polygon, a GeoJSON string or a nested list representing GeoJSON.
      Caused by error:
      ! No 'coordinates' member at object index 0 - invalid GeoJSON
    Code
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = sf::st_polygon())
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` is empty or not a valid geometry.
    Code
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = sf::st_point(
        c(0, 0)))
    Condition
      Error in `gfw_bulk_report_create()`:
      ! `region` must be a POLYGON or MULTIPOLYGON.

