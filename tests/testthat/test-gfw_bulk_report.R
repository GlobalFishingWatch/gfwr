# gfw_bulk_report_create ------------------------------------------------------

## Validate name --------------------------------------------------------------

test_that("gfw_bulk_report_create: missing name triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_create(
        name = NULL,
        dataset = "public-fixed-infrastructure-data:latest",
        format = "JSON"
      ),
      regexp = "`name` is required"
    )
  })
})

test_that("gfw_bulk_report_create: empty or NA name triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_create(
        name = "",
        dataset = "public-fixed-infrastructure-data:latest",
        format = "JSON"
      ),
      regexp = "`name` is required"
    )

    expect_error(
      gfw_bulk_report_create(
        name = NA_character_,
        dataset = "public-fixed-infrastructure-data:latest",
        format = "JSON"
      ),
      regexp = "`name` is required"
    )
  })
})

## Validate dataset -----------------------------------------------------------

test_that("gfw_bulk_report_create: missing dataset triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_create(
        name = "test",
        dataset = NULL,
        format = "JSON"
      ),
      regexp = "`dataset` is required"
    )
  })
})

test_that("gfw_bulk_report_create: invalid dataset triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_create(
        name = "test",
        dataset = "INVALID-DATASET",
        format = "JSON"
      ),
      regexp = "`dataset` must be one of"
    )
  })
})

## Validate format ------------------------------------------------------------

test_that("gfw_bulk_report_create: missing format triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_create(
        name = "test",
        dataset = "public-fixed-infrastructure-data:latest",
        format = NULL
      ),
      regexp = "`format` is required"
    )
  })
})

test_that("gfw_bulk_report_create: invalid format triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_create(
        name = "test",
        dataset = "public-fixed-infrastructure-data:latest",
        format = "INVALID-FORMAT"
      ),
      regexp = "`format` must be one of"
    )
  })
})

## Validate region_source and region ----------------------------------------

test_that("gfw_bulk_report_create: region_source and region must go together", {
  with_gfw_mocked_envvar({
    expect_snapshot(error = TRUE, {
      gfw_bulk_report_create(name = "test", region_source = "EEZ")
      gfw_bulk_report_create(name = "test", region = 8466)
    })
  })
})

test_that("gfw_bulk_report_create: invalid region_source triggers error", {
  with_gfw_mocked_envvar({
    expect_snapshot(error = TRUE, {
      gfw_bulk_report_create(name = "test", region_source = "OCEAN", region = 1)
      gfw_bulk_report_create(name = "test", region_source = c("EEZ", "MPA"), region = 1)
    })
  })
})

test_that("gfw_bulk_report_create: invalid region id triggers error", {
  with_gfw_mocked_envvar({
    expect_snapshot(error = TRUE, {
      gfw_bulk_report_create(name = "test", region_source = "EEZ", region = c(1, 2))
      gfw_bulk_report_create(name = "test", region_source = "MPA", region = NA)
      gfw_bulk_report_create(name = "test", region_source = "RFMO", region = "")
      gfw_bulk_report_create(name = "test", region_source = "EEZ", region = list(id = 1))
    })
  })
})

test_that("gfw_bulk_report_create: sf region needs USER_SHAPEFILE", {
  with_gfw_mocked_envvar({
    expect_snapshot(error = TRUE, {
      gfw_bulk_report_create(name = "test", region_source = "EEZ", region = gfw_test_shape)
    })
  })
})

test_that("gfw_bulk_report_create: invalid USER_SHAPEFILE region triggers error", {
  with_gfw_mocked_envvar({
    expect_snapshot(error = TRUE, {
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = 12345)
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = "not-json")
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = list(type = "Polygon"))
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = sf::st_polygon())
      gfw_bulk_report_create(name = "test", region_source = "USER_SHAPEFILE", region = sf::st_point(c(0, 0)))
    })
  })
})

## Request body ---------------------------------------------------------------

capture_bulk_body <- function(...) {
  body <- NULL
  mocked_resp <- function(req) {
    body <<- req$body$data
    httr2::response_json(
      body = with_gfw_json_fixture("bulk_downloads/bulk_report_item.json")
    )
  }
  with_gfw_mocked_envvar({
    httr2::with_mocked_responses(mocked_resp, {
      suppressMessages(gfw_bulk_report_create(name = "test", ...))
    })
  })
  body
}

test_that("gfw_bulk_report_create: EEZ, MPA and RFMO map to region datasets", {
  expect_equal(
    capture_bulk_body(region_source = "EEZ", region = 8466)$region,
    list(dataset = "public-eez-areas", id = "8466")
  )
  expect_equal(
    capture_bulk_body(region_source = "mpa", region = "555635930")$region,
    list(dataset = "public-mpa-all", id = "555635930")
  )
  expect_equal(
    capture_bulk_body(region_source = "RFMO", region = "ICCAT")$region,
    list(dataset = "public-rfmo", id = "ICCAT")
  )
  expect_null(capture_bulk_body(region_source = "EEZ", region = 8466)$geojson)
})

test_that("gfw_bulk_report_create: USER_SHAPEFILE sends geojson", {
  body <- capture_bulk_body(region_source = "USER_SHAPEFILE", region = gfw_test_shape)
  expect_null(body$region)
  expect_in(body$geojson$type, c("Polygon", "MultiPolygon"))
})

test_that("gfw_bulk_report_create: no region sends no spatial filter", {
  body <- capture_bulk_body()
  expect_named(body, c("name", "dataset", "format"))
})

## Validate filters -----------------------------------------------------------

test_that("gfw_bulk_report_create: invalid filters type triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_create(
        name = "test",
        dataset = "public-fixed-infrastructure-data:latest",
        format = "JSON",
        filters = list("label = 'oil'")
      ),
      regexp = "`filters` must be a non-empty character vector"
    )
  })
})

test_that("gfw_bulk_report_create: empty or NA filters trigger error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_create(
        name = "test",
        dataset = "public-fixed-infrastructure-data:latest",
        format = "JSON",
        filters = c("", NA)
      ),
      regexp = "`filters` must be a non-empty character vector with valid strings"
    )
  })
})

## Validate key ---------------------------------------------------------------

test_that("gfw_bulk_report_create: NULL key triggers error", {
  expect_error(
    gfw_bulk_report_create(
      name = "test",
      dataset = "public-fixed-infrastructure-data:latest",
      format = "JSON",
      key = NULL
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_bulk_report_create: empty key triggers error", {
  expect_error(
    gfw_bulk_report_create(
      name = "test",
      dataset = "public-fixed-infrastructure-data:latest",
      format = "JSON",
      key = ""
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_bulk_report_create: NA envvar token triggers error", {
  withr::with_envvar(c(GFW_TOKEN = NA_character_), {
    expect_error(
      gfw_bulk_report_create(
        name = "test",
        dataset = "public-fixed-infrastructure-data:latest",
        format = "JSON"
      ),
      regexp = "No API token found"
    )
  })
})

## API request ----------------------------------------------------------------

test_that("gfw_bulk_report_create: returns bulk report tibble", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "bulk-reports")

    mocked_req_body <- with_gfw_json_fixture("bulk_downloads/bulk_report_create_request_body.json")

    mocked_resp_body <- with_gfw_json_fixture("bulk_downloads/bulk_report_item.json")

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_bulk_report_create(
        name = mocked_req_body$name,
        dataset = mocked_req_body$dataset,
        format = mocked_req_body$format,
        filters = unlist(mocked_req_body$filters)
      )

      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1)
      expect_named(resp, names(mocked_resp_body), ignore.order = TRUE)

      expect_identical(resp$id[[1]], mocked_resp_body$id)
      expect_identical(resp$name[[1]], mocked_resp_body$name)
      expect_identical(resp$filepath[[1]], mocked_resp_body$filepath)
      expect_identical(resp$format[[1]], mocked_resp_body$format)
      expect_identical(resp$status[[1]], mocked_resp_body$status)
      expect_identical(resp$filters[[1]], mocked_resp_body$filters)

      expect_true(!is.null(resp$geom))
      expect_identical(resp$geom[[1]]$dataset, mocked_resp_body$geom$dataset)
      expect_identical(resp$geom[[1]]$id, mocked_resp_body$geom$id)

      expect_identical(resp$ownerId[[1]], mocked_resp_body$ownerId)
      expect_identical(resp$ownerType[[1]], mocked_resp_body$ownerType)

      expect_identical(resp$createdAt[[1]], mocked_resp_body$createdAt)
      expect_identical(resp$updatedAt[[1]], mocked_resp_body$updatedAt)

      expect_equal(resp$fileSize[[1]], mocked_resp_body$fileSize)
    })
  })
})

# gfw_bulk_report_by_id ---------------------------------------------------

## Validate id ----------------------------------------------------------------

test_that("gfw_bulk_report_by_id: missing id triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_by_id(
        id = NULL,
      ),
      regexp = "`id` is required"
    )
  })
})

test_that("gfw_bulk_report_by_id: empty or NA id triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_by_id(
        id = "",
      ),
      regexp = "`id` is required"
    )

    expect_error(
      gfw_bulk_report_by_id(
        id = NA_character_,
      ),
      regexp = "`id` is required"
    )
  })
})

## Validate key ---------------------------------------------------------------

test_that("gfw_bulk_report_by_id: NULL key triggers error", {
  expect_error(
    gfw_bulk_report_by_id(
      id = "adbb9b62-5c08-4142-82e0-b2b575f3e058",
      key = NULL
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_bulk_report_by_id: empty key triggers error", {
  expect_error(
    gfw_bulk_report_by_id(
      id = "adbb9b62-5c08-4142-82e0-b2b575f3e058",
      key = ""
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_bulk_report_by_id: NA envvar token triggers error", {
  withr::with_envvar(c(GFW_TOKEN = NA_character_), {
    expect_error(
      gfw_bulk_report_by_id(
        id = "adbb9b62-5c08-4142-82e0-b2b575f3e058",
      ),
      regexp = "No API token found"
    )
  })
})

## API request ----------------------------------------------------------------

test_that("gfw_bulk_report_by_id: returns bulk report tibble", {
  with_gfw_mocked_envvar({
    mocked_id <- "adbb9b62-5c08-4142-82e0-b2b575f3e058"
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = glue::glue("bulk-reports/{mocked_id}"))

    mocked_resp_body <- with_gfw_json_fixture("bulk_downloads/bulk_report_item.json")

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_bulk_report_by_id(
        id = mocked_id,
      )

      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1)
      expect_named(resp, names(mocked_resp_body), ignore.order = TRUE)

      expect_type(resp$id, "character")
      expect_type(resp$ownerId, "integer")
      expect_type(resp$geom, "list")
      expect_type(resp$filters, "list")

      expect_identical(resp$id[[1]], mocked_resp_body$id)
      expect_identical(resp$name[[1]], mocked_resp_body$name)
      expect_identical(resp$filepath[[1]], mocked_resp_body$filepath)
      expect_identical(resp$format[[1]], mocked_resp_body$format)
      expect_identical(resp$status[[1]], mocked_resp_body$status)
      expect_identical(resp$filters[[1]], mocked_resp_body$filters)

      expect_true(!is.null(resp$geom))
      expect_identical(resp$geom[[1]]$dataset, mocked_resp_body$geom$dataset)
      expect_identical(resp$geom[[1]]$id, mocked_resp_body$geom$id)

      expect_identical(resp$ownerId[[1]], mocked_resp_body$ownerId)
      expect_identical(resp$ownerType[[1]], mocked_resp_body$ownerType)

      expect_identical(resp$createdAt[[1]], mocked_resp_body$createdAt)
      expect_identical(resp$updatedAt[[1]], mocked_resp_body$updatedAt)

      expect_equal(resp$fileSize[[1]], mocked_resp_body$fileSize)
    })
  })
})

# gfw_bulk_report_url ---------------------------------------

## Validate id ----------------------------------------------------------------

test_that("gfw_bulk_report_url: missing id triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_url(
        id = NULL,
        file = "DATA"
      ),
      regexp = "`id` is required"
    )
  })
})

test_that("gfw_bulk_report_url: empty or NA id triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_url(
        id = "",
        file = "DATA"
      ),
      regexp = "`id` is required"
    )

    expect_error(
      gfw_bulk_report_url(
        id = NA_character_,
        file = "DATA"
      ),
      regexp = "`id` is required"
    )
  })
})

## Validate file ------------------------------------------------------------

test_that("gfw_bulk_report_url: missing file triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_url(
        id = "adbb9b62-5c08-4142-82e0-b2b575f3e058",
        file = NULL
      ),
      regexp = "`file` is required"
    )
  })
})

test_that("gfw_bulk_report_url: invalid file triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_url(
        id = "adbb9b62-5c08-4142-82e0-b2b575f3e058",
        file = "INVALID-FILE"
      ),
      regexp = "`file` must be one of"
    )
  })
})

## Validate key ---------------------------------------------------------------

test_that("gfw_bulk_report_url: NULL key triggers error", {
  expect_error(
    gfw_bulk_report_url(
      id = "adbb9b62-5c08-4142-82e0-b2b575f3e058",
      file = "DATA",
      key = NULL
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_bulk_report_url: empty key triggers error", {
  expect_error(
    gfw_bulk_report_url(
      id = "adbb9b62-5c08-4142-82e0-b2b575f3e058",
      file = "DATA",
      key = ""
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_bulk_report_url: NA envvar token triggers error", {
  withr::with_envvar(c(GFW_TOKEN = NA_character_), {
    expect_error(
      gfw_bulk_report_url(
        id = "adbb9b62-5c08-4142-82e0-b2b575f3e058",
        file = "DATA"
      ),
      regexp = "No API token found"
    )
  })
})

## API request ----------------------------------------------------------------

test_that("gfw_bulk_report_url: returns bulk report tibble", {
  with_gfw_mocked_envvar({
    mocked_id <- "adbb9b62-5c08-4142-82e0-b2b575f3e058"
    mocked_file <- "DATA"
    mocked_url <- curl::curl_modify_url(
      gfw_base_url(),
      path = glue::glue("bulk-reports/{mocked_id}/download-file-url?file={mocked_file}")
    )

    mocked_resp_body <- with_gfw_json_fixture("bulk_downloads/bulk_report_file_item.json")

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_bulk_report_url(
        id = mocked_id,
        file = mocked_file
      )

      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1)
      expect_named(resp, names(mocked_resp_body), ignore.order = TRUE)

      expect_type(resp$url, "character")
      expect_identical(resp$url[[1]], mocked_resp_body$url)
    })
  })
})

# gfw_bulk_report_get_all ------------------------------------------------

## Validate limit -------------------------------------------------------------

test_that("gfw_bulk_report_get_all: invalid limit triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_get_all(
        limit = "INVALID-LIMIT",
      ),
      regexp = "`limit` must be a non-negative integer value"
    )
  })
})

## Validate offset ------------------------------------------------------------

test_that("gfw_bulk_report_get_all: invalid offset triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_get_all(
        offset = "INVALID-OFFSET",
      ),
      regexp = "`offset` must be a non-negative integer value"
    )
  })
})

## Validate sort --------------------------------------------------------------

test_that("gfw_bulk_report_get_all: empty or NA sort triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_get_all(
        sort = ""
      ),
      regexp = "`sort` must be a non-empty character string"
    )

    expect_error(
      gfw_bulk_report_get_all(
        sort = NA_character_
      ),
      regexp = "`sort` must be a non-empty character string"
    )
  })
})

test_that("gfw_bulk_report_get_all: invalid sort triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_get_all(
        sort = 123
      ),
      regexp = "`sort` must be a non-empty character string"
    )
  })
})

## Validate status ------------------------------------------------------------

test_that("gfw_bulk_report_get_all: empty or NA status triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_get_all(
        status = ""
      ),
      regexp = "`status` must be one of"
    )

    expect_error(
      gfw_bulk_report_get_all(
        status = NA_character_
      ),
      regexp = "`status` must be a single string, not a character `NA`"
    )
  })
})

test_that("gfw_bulk_report_get_all: invalid status triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_get_all(
        status = "INVALID-STATUS"
      ),
      regexp = "`status` must be one of"
    )
  })
})

## Validate key ---------------------------------------------------------------

test_that("gfw_bulk_report_get_all: NULL key triggers error", {
  expect_error(
    gfw_bulk_report_get_all(
      status = "done",
      key = NULL
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_bulk_report_get_all: empty key triggers error", {
  expect_error(
    gfw_bulk_report_get_all(
      status = "done",
      key = ""
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_bulk_report_get_all: NA envvar token triggers error", {
  withr::with_envvar(c(GFW_TOKEN = NA_character_), {
    expect_error(
      gfw_bulk_report_get_all(
        status = "done"
      ),
      regexp = "No API token found"
    )
  })
})

## API request ----------------------------------------------------------------

test_that("gfw_bulk_report_get_all: returns bulk reports tibble", {
  with_gfw_mocked_envvar({
    mocked_params <- with_gfw_json_fixture("bulk_downloads/bulk_report_list_request_params.json")
    mocked_url <- curl::curl_modify_url(
      gfw_base_url(),
      path = "bulk-reports",
      query = mocked_params
    )

    mocked_item <- with_gfw_json_fixture("bulk_downloads/bulk_report_item.json")
    mocked_resp_body <- list(entries = list(mocked_item))

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_bulk_report_get_all(
        limit = mocked_params$limit,
        offset = mocked_params$offset,
        sort = mocked_params$sort,
        status = mocked_params$status
      )

      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1)
      expect_named(resp, names(mocked_item), ignore.order = TRUE)

      expect_type(resp$id, "character")
      expect_type(resp$ownerId, "integer")
      expect_type(resp$geom, "list")
      expect_type(resp$filters, "list")

      expect_identical(resp$id[[1]], mocked_item$id)
      expect_identical(resp$name[[1]], mocked_item$name)
      expect_identical(resp$filepath[[1]], mocked_item$filepath)
      expect_identical(resp$format[[1]], mocked_item$format)
      expect_identical(resp$status[[1]], mocked_item$status)
      expect_identical(resp$filters[[1]], mocked_item$filters)

      expect_true(!is.null(resp$geom))
      expect_identical(resp$geom[[1]]$dataset, mocked_item$geom$dataset)
      expect_identical(resp$geom[[1]]$id, mocked_item$geom$id)

      expect_identical(resp$ownerId[[1]], mocked_item$ownerId)
      expect_identical(resp$ownerType[[1]], mocked_item$ownerType)

      expect_identical(resp$createdAt[[1]], mocked_item$createdAt)
      expect_identical(resp$updatedAt[[1]], mocked_item$updatedAt)

      expect_equal(resp$fileSize[[1]], mocked_item$fileSize)
    })
  })
})

test_that("gfw_bulk_report_get_all: empty entries returns empty tibble", {
  with_gfw_mocked_envvar({
    mocked_params <- with_gfw_json_fixture("bulk_downloads/bulk_report_list_request_params.json")

    mocked_resp_body <- list(entries = list())

    mocked_url <- curl::curl_modify_url(
      gfw_base_url(),
      path = "bulk-reports",
      query = mocked_params
    )

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_bulk_report_get_all(
        status = mocked_params$status
      )

      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 0)
    })
  })
})

# gfw_bulk_report_wait ----------------------------------------------------

test_that("gfw_bulk_report_wait: returns bulk report tibble when status is 'done'", {
  with_gfw_mocked_envvar({
    mocked_id <- "adbb9b62-5c08-4142-82e0-b2b575f3e058"
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = glue::glue("bulk-reports/{mocked_id}"))

    mocked_resp_body <- with_gfw_json_fixture("bulk_downloads/bulk_report_item.json")
    mocked_resp_body$status <- "done"

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_bulk_report_wait(
        id = mocked_id,
        initial_delay = 1
      )

      expect_equal(resp$status[[1]], "done")
    })
  })
})

test_that("gfw_bulk_report_wait: returns bulk report tibble when status is 'failed'", {
  with_gfw_mocked_envvar({
    mocked_id <- "adbb9b62-5c08-4142-82e0-b2b575f3e058"
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = glue::glue("bulk-reports/{mocked_id}"))

    mocked_resp_body <- with_gfw_json_fixture("bulk_downloads/bulk_report_item.json")
    mocked_resp_body$status <- "failed"

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_bulk_report_wait(
        id = mocked_id,
        initial_delay = 1
      )

      expect_equal(resp$status[[1]], "failed")
    })
  })
})

test_that("gfw_wait_for_report: polls and returns bulk report tibble when status is 'failed'", {
  with_gfw_mocked_envvar({
    mocked_id <- "adbb9b62-5c08-4142-82e0-b2b575f3e058"
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = glue::glue("bulk-reports/{mocked_id}"))

    mocked_resp_body <- with_gfw_json_fixture("bulk_downloads/bulk_report_item.json")

    poll_counter <- 0

    mocked_resp <- function(req) {
      poll_counter <<- poll_counter + 1
      poll_status <- if (poll_counter == 1) "processing" else "done"
      mocked_resp_body$status <- poll_status
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_bulk_report_wait(
        id = mocked_id,
        initial_delay = 1
      )

      expect_equal(resp$status[[1]], "done")
      expect_equal(poll_counter, 2)
    })
  })
})

test_that("gfw_bulk_report_wait: `max_runtime` triggers error", {
  with_gfw_mocked_envvar({
    mocked_id <- "adbb9b62-5c08-4142-82e0-b2b575f3e058"
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = glue::glue("bulk-reports/{mocked_id}"))

    mocked_resp_body <- with_gfw_json_fixture("bulk_downloads/bulk_report_item.json")
    mocked_resp_body$status <- "processing"

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      expect_error(
        gfw_bulk_report_wait(
          id = mocked_id,
          max_runtime = 1,
          initial_delay = 1
        ),
        regexp = "Max runtime"
      )
    })
  })
})

# gfw_bulk_report_get_file -----------------------------------------------

## Validate url ---------------------------------------------------------------

test_that("gfw_bulk_report_get_file: missing url triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_get_file(
        url = NULL
      ),
      regexp = "`url` is required"
    )
  })
})

test_that("gfw_bulk_report_get_file: empty or NA url triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_get_file(
        url = ""
      ),
      regexp = "`url` is required"
    )

    expect_error(
      gfw_bulk_report_get_file(
        url = NA_character_
      ),
      regexp = "`url` is required"
    )
  })
})

test_that("gfw_bulk_report_get_file: invalid url triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_bulk_report_get_file(
        url = "INVALID-URL"
      ),
      regexp = "`url` must be a valid"
    )
  })
})

test_that("gfw_bulk_report_get_file: invalid url path triggers error", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "data.csv.gz")

    expect_error(
      gfw_bulk_report_get_file(
        url = mocked_url
      ),
      regexp = "`url` path structure must follow"
    )
  })
})

## API request ----------------------------------------------------------------

test_that("gfw_bulk_report_get_file: download file into `data_dir`", {
  with_gfw_mocked_envvar({
    mocked_id <- "adbb9b62-5c08-4142-82e0-b2b575f3e058"
    mocked_file <- "README.md"
    mocked_url <- curl::curl_modify_url(
      gfw_base_url(),
      path = glue::glue("bulk-reports/{mocked_id}/{mocked_file}")
    )
    mocked_data_dir <- withr::local_tempdir()

    mocked_resp_body <- with_gfw_file_fixture("bulk_downloads/build_report_readme.md")

    mock_req_perform <- function(req, path = NULL, ...) {
      if (!is.null(path)) {
        writeBin(mocked_resp_body, path)
      }

      resp <- httr2::response(
        status_code = 200,
        url = mocked_url,
        headers = list("Content-Type" = "text/plain; charset=utf-8"),
        body = mocked_resp_body
      )

      return(resp)
    }

    with_mocked_bindings(
      req_perform = mock_req_perform,
      {
        file_path <- gfw_bulk_report_get_file(
          url = mocked_url,
          data_dir = mocked_data_dir
        )

        expect_match(file_path, regexp = glue::glue("{mocked_id}/{mocked_file}"))
        expect_match(file_path, regexp = mocked_data_dir)
        expect_true(dir.exists(dirname(file_path)))
        expect_true(startsWith(file_path, mocked_data_dir))
        expect_true(dir.exists(file.path(mocked_data_dir, "bulk-reports")))
        expect_true(dir.exists(file.path(mocked_data_dir, "bulk-reports", mocked_id)))
        expect_true(file.exists(file_path), info = file_path)
        expect_identical(readBin(file_path, what = "raw", n = file.info(file_path)$size), mocked_resp_body)
      },
      .package = "httr2"
    )
  })
})


test_that("gfw_bulk_report_get_file: download file into `GFW_DATA_DIR`", {
  with_gfw_mocked_envvar({
    mocked_id <- "adbb9b62-5c08-4142-82e0-b2b575f3e058"
    mocked_file <- "README.md"
    mocked_url <- curl::curl_modify_url(
      gfw_base_url(),
      path = glue::glue("bulk-reports/{mocked_id}/{mocked_file}")
    )

    mocked_resp_body <- with_gfw_file_fixture("bulk_downloads/build_report_readme.md")

    mock_req_perform <- function(req, path = NULL, ...) {
      if (!is.null(path)) {
        writeBin(mocked_resp_body, path)
      }

      resp <- httr2::response(
        status_code = 200,
        url = mocked_url,
        headers = list("Content-Type" = "text/plain; charset=utf-8"),
        body = mocked_resp_body
      )

      return(resp)
    }

    with_mocked_bindings(
      req_perform = mock_req_perform,
      {
        file_path <- gfw_bulk_report_get_file(
          url = mocked_url
        )

        expect_match(file_path, regexp = glue::glue("{mocked_id}/{mocked_file}"))
        expect_match(file_path, regexp = MOCK_GFW_DATA_DIR)
        expect_true(dir.exists(dirname(file_path)))
        expect_true(startsWith(file_path, MOCK_GFW_DATA_DIR))
        expect_true(dir.exists(file.path(MOCK_GFW_DATA_DIR, "bulk-reports")))
        expect_true(dir.exists(file.path(MOCK_GFW_DATA_DIR, "bulk-reports", mocked_id)))
        expect_true(file.exists(file_path), info = file_path)
        expect_identical(readBin(file_path, what = "raw", n = file.info(file_path)$size), mocked_resp_body)
      },
      .package = "httr2"
    )
  })
})

test_that("gfw_bulk_report_get_file: download file into `R_user_dir` cache", {
  with_gfw_mocked_envvar({
    mocked_id <- "adbb9b62-5c08-4142-82e0-b2b575f3e058"
    mocked_file <- "README.md"
    mocked_url <- curl::curl_modify_url(
      gfw_base_url(),
      path = glue::glue("bulk-reports/{mocked_id}/{mocked_file}")
    )
    mocked_data_dir <- withr::local_tempdir()

    mocked_resp_body <- with_gfw_file_fixture("bulk_downloads/build_report_readme.md")

    mock_req_perform <- function(req, path = NULL, ...) {
      if (!is.null(path)) {
        writeBin(mocked_resp_body, path)
      }

      resp <- httr2::response(
        status_code = 200,
        url = mocked_url,
        headers = list("Content-Type" = "text/plain; charset=utf-8"),
        body = mocked_resp_body
      )

      return(resp)
    }

    local_mocked_bindings(R_user_dir = function(...) mocked_data_dir, .package = "tools")

    with_mocked_bindings(
      req_perform = mock_req_perform,
      {
        file_path <- gfw_bulk_report_get_file(
          url = mocked_url,
          data_dir = mocked_data_dir
        )

        expect_match(file_path, regexp = glue::glue("{mocked_id}/{mocked_file}"))
        expect_match(file_path, regexp = mocked_data_dir)
        expect_true(dir.exists(dirname(file_path)))
        expect_true(startsWith(file_path, mocked_data_dir))
        expect_true(dir.exists(file.path(mocked_data_dir, "bulk-reports")))
        expect_true(dir.exists(file.path(mocked_data_dir, "bulk-reports", mocked_id)))
        expect_true(file.exists(file_path), info = file_path)
        expect_identical(readBin(file_path, what = "raw", n = file.info(file_path)$size), mocked_resp_body)
      },
      .package = "httr2"
    )
  })
})

#---test loop
test_that("gfw_bulk_report_wait: missing or empty id triggers error", {
  expect_error(gfw_bulk_report_wait(id = NULL, key = "x"), regexp = "`id` is required")
  expect_error(gfw_bulk_report_wait(id = "",   key = "x"), regexp = "`id` is required")
})
