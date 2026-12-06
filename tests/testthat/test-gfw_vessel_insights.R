# Validate includes -----------------------------------------------------------

test_that("gfw_vessel_insights: missing includes triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_vessel_insights(
        includes = NULL,
        start_date = "2020-01-01",
        end_date = "2025-03-03",
        vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f")
      ),
      regexp = "`includes` is required"
    )
  })
})

test_that("gfw_vessel_insights: invalid includes triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_vessel_insights(
        includes = "INVALID-INCLUDE",
        start_date = "2020-01-01",
        end_date = "2025-03-03",
        vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f")
      ),
      regexp = "Invalid `includes` value"
    )
  })
})


# Validate dates -----------------------------------------------------------

test_that("gfw_vessel_insights: invalid start_date triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_vessel_insights(
        includes = "FISHING",
        start_date = "2020-01",
        end_date = "2025-03-03",
        vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f")
      ),
      regexp = 'must be in "YYYY-MM-DD" format'
    )
  })
})

test_that("gfw_vessel_insights: invalid end_date triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_vessel_insights(
        includes = "FISHING",
        start_date = "2020-01-01",
        end_date = "2025-03",
        vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f")
      ),
      regexp = 'must be in "YYYY-MM-DD" format'
    )
  })
})

test_that("gfw_vessel_insights: start_date > end_date triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_vessel_insights(
        includes = "FISHING",
        start_date = "2025-03-03",
        end_date = "2020-01-01",
        vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f")
      ),
      regexp = "must be less than or equal to `end_date`."
    )
  })
})


# Validate vessels ------------------------------------------------------------

test_that("gfw_vessel_insights: missing vessels triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_vessel_insights(
        includes = "FISHING",
        start_date = "2020-01-01",
        end_date = "2025-03-03",
        vessels = NULL
      ),
      regexp = "`vessels` is required"
    )
  })
})

test_that("gfw_vessel_insights: non-character vessels triggers error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_vessel_insights(
        includes = "FISHING",
        start_date = "2020-01-01",
        end_date = "2025-03-03",
        vessels = c(1, NA, NULL, list(), c())
      ),
      regexp = "must be a non-empty character vector"
    )
  })
})

test_that("gfw_vessel_insights: empty or NA or NULL vessels trigger error", {
  with_gfw_mocked_envvar({
    expect_error(
      gfw_vessel_insights(
        includes = "FISHING",
        start_date = "2020-01-01",
        end_date = "2025-03-03",
        vessels = c(" ", "", NA, NULL)
      ),
      regexp = "Invalid `vessels` value"
    )
  })
})

# Validate key ----------------------------------------------------------------

test_that("gfw_vessel_insights: NULL key triggers error", {
  expect_error(
    gfw_vessel_insights(
      includes = "FISHING",
      start_date = "2020-01-01",
      end_date = "2025-03-03",
      vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f"),
      key = NULL
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_vessel_insights: NA key triggers error", {
  expect_error(
    gfw_vessel_insights(
      includes = "FISHING",
      start_date = "2020-01-01",
      end_date = "2025-03-03",
      vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f"),
      key = NA_character_
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_vessel_insights: empty string key triggers error", {
  expect_error(
    gfw_vessel_insights(
      includes = "FISHING",
      start_date = "2020-01-01",
      end_date = "2025-03-03",
      vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f"),
      key = ""
    ),
    regexp = "No API token found"
  )
})

test_that("gfw_vessel_insights: NA `GFW_TOKEN` envvar key triggers error", {
  withr::with_envvar(c(GFW_TOKEN = NA_character_), {
    expect_error(
      gfw_vessel_insights(
        includes = "FISHING",
        start_date = "2020-01-01",
        end_date = "2025-03-03",
        vessels = c("785101812-2127-e5d2-e8bf-7152c5259f5f")
      ),
      regexp = "No API token found"
    )
  })
})


# API request -----------------------------------------------------------------

test_that("gfw_vessel_insights: returns vessel insights for multiple insight types", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- unlist(mocked_req_body$includes)
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_vessel_insights(
        includes = mocked_req_body$includes,
        start_date = mocked_req_body$start_date,
        end_date = mocked_req_body$end_date,
        vessels = mocked_req_body$vessels
      )

      # all
      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1L)
      expect_equal(ncol(resp), 7L)

      # period
      expect_s3_class(resp$period, "tbl_df")
      expect_equal(nrow(resp$period), 1L)
      expect_equal(ncol(resp$period), 2L)
      expect_identical(resp$period$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$period$endDate, mocked_resp_body$period$endDate)

      # vesselIdsWithoutIdentity
      expect_type(resp$vesselIdsWithoutIdentity, "list")
      expect_identical(resp$vesselIdsWithoutIdentity, mocked_resp_body$vesselIdsWithoutIdentity %||% list(list()))

      # gap
      expect_s3_class(resp$gap, "tbl_df")
      expect_equal(nrow(resp$gap), 1L)
      expect_equal(ncol(resp$gap), 12L)
      expect_identical(resp$gap$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$gap$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$gap$datasets, mocked_resp_body$gap$datasets[[1L]])
      expect_identical(resp$gap$historicalCounters_events, mocked_resp_body$gap$historicalCounters$events)
      expect_identical(resp$gap$historicalCounters_eventsGapOff, mocked_resp_body$gap$historicalCounters$eventsGapOff)
      expect_identical(resp$gap$historicalCounters_eventsInNoTakeMPAs, mocked_resp_body$gap$historicalCounters$eventsInNoTakeMPAs)
      expect_identical(resp$gap$historicalCounters_eventsInRFMOWithoutKnownAuthorization, mocked_resp_body$gap$historicalCounters$eventsInRFMOWithoutKnownAuthorization)
      expect_identical(resp$gap$periodSelectedCounters_events, mocked_resp_body$gap$periodSelectedCounters$events)
      expect_identical(resp$gap$periodSelectedCounters_eventsGapOff, mocked_resp_body$gap$periodSelectedCounters$eventsGapOff)
      expect_identical(resp$gap$periodSelectedCounters_eventsInNoTakeMPAs, mocked_resp_body$gap$periodSelectedCounters$eventsInNoTakeMPAs)
      expect_identical(resp$gap$periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization, mocked_resp_body$gap$periodSelectedCounters$eventsInRFMOWithoutKnownAuthorization)
      expect_identical(resp$gap$aisOff[[1L]], mocked_resp_body$gap$aisOff)

      # coverage
      expect_s3_class(resp$coverage, "tbl_df")
      expect_equal(nrow(resp$coverage), 1L)
      expect_equal(ncol(resp$coverage), 5L)
      expect_identical(resp$coverage$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$coverage$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$coverage$blocks, mocked_resp_body$coverage$blocks)
      expect_identical(resp$coverage$blocksWithPositions, mocked_resp_body$coverage$blocksWithPositions)
      expect_equal(resp$coverage$percentage, mocked_resp_body$coverage$percentage, tolerance = 1e-4)

      # apparentFishing
      expect_s3_class(resp$apparentFishing, "tbl_df")
      expect_equal(nrow(resp$apparentFishing), 1L)
      expect_equal(ncol(resp$apparentFishing), 11L)
      expect_identical(resp$apparentFishing$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$apparentFishing$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$apparentFishing$datasets, mocked_resp_body$apparentFishing$datasets[[1L]])
      expect_identical(resp$apparentFishing$historicalCounters_events, mocked_resp_body$apparentFishing$historicalCounters$events)
      expect_identical(resp$apparentFishing$historicalCounters_eventsInRFMOWithoutKnownAuthorization, mocked_resp_body$apparentFishing$historicalCounters$eventsInRFMOWithoutKnownAuthorization)
      expect_identical(resp$apparentFishing$historicalCounters_eventsInNoTakeMPAs, mocked_resp_body$apparentFishing$historicalCounters$eventsInNoTakeMPAs)
      expect_identical(resp$apparentFishing$periodSelectedCounters_events, mocked_resp_body$apparentFishing$periodSelectedCounters$events)
      expect_identical(resp$apparentFishing$periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization, mocked_resp_body$apparentFishing$periodSelectedCounters$eventsInRFMOWithoutKnownAuthorization)
      expect_identical(resp$apparentFishing$periodSelectedCounters_eventsInNoTakeMPAs, mocked_resp_body$apparentFishing$periodSelectedCounters$eventsInNoTakeMPAs)
      expect_identical(resp$apparentFishing$eventsInRfmoWithoutKnownAuthorization[[1L]], mocked_resp_body$apparentFishing$eventsInRfmoWithoutKnownAuthorization)
      expect_identical(resp$apparentFishing$eventsInNoTakeMpas[[1L]], mocked_resp_body$apparentFishing$eventsInNoTakeMpas)

      # vesselIdentity
      expect_s3_class(resp$vesselIdentity, "tbl_df")
      expect_equal(nrow(resp$vesselIdentity), 1L)
      expect_equal(ncol(resp$vesselIdentity), 15L)
      expect_identical(resp$vesselIdentity$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$vesselIdentity$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$vesselIdentity$datasets, mocked_resp_body$vesselIdentity$datasets[[1L]])
      expect_identical(resp$vesselIdentity$flagsChanges_totalTimesListed, mocked_resp_body$vesselIdentity$flagsChanges$totalTimesListed)
      expect_identical(resp$vesselIdentity$flagsChanges_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$flagsChanges$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$flagsChanges_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$flagsChanges$valuesInThePeriod)
      expect_identical(resp$vesselIdentity$iuuVesselList_totalTimesListed, mocked_resp_body$vesselIdentity$iuuVesselList$totalTimesListed)
      expect_identical(resp$vesselIdentity$iuuVesselList_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$iuuVesselList$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$iuuVesselList_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$iuuVesselList$valuesInThePeriod)
      expect_identical(resp$vesselIdentity$mouList_paris_totalTimesListed, mocked_resp_body$vesselIdentity$mouList$paris$totalTimesListed)
      expect_identical(resp$vesselIdentity$mouList_paris_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$mouList$paris$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$mouList_paris_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$mouList$paris$valuesInThePeriod)
      expect_identical(resp$vesselIdentity$mouList_tokyo_totalTimesListed, mocked_resp_body$vesselIdentity$mouList$tokyo$totalTimesListed)
      expect_identical(resp$vesselIdentity$mouList_tokyo_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$mouList$tokyo$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$mouList_tokyo_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$mouList$tokyo$valuesInThePeriod)

      # apparentLongLineSetEvents
      expect_s3_class(resp$apparentLongLineSetEvents, "tbl_df")
      expect_equal(nrow(resp$apparentLongLineSetEvents), 1L)
      expect_equal(ncol(resp$apparentLongLineSetEvents), 16L)
      expect_identical(resp$apparentLongLineSetEvents$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$apparentLongLineSetEvents$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$apparentLongLineSetEvents$datasets, mocked_resp_body$apparentLongLineSetEvents$datasets[[1L]])
      expect_identical(resp$apparentLongLineSetEvents$count, mocked_resp_body$apparentLongLineSetEvents$count)
      expect_identical(resp$apparentLongLineSetEvents$entirelyDay_count, mocked_resp_body$apparentLongLineSetEvents$entirelyDay$count)
      expect_identical(resp$apparentLongLineSetEvents$entirelyDay_entries[[1L]], mocked_resp_body$apparentLongLineSetEvents$entirelyDay$entries)
      expect_identical(resp$apparentLongLineSetEvents$mostlyDay_count, mocked_resp_body$apparentLongLineSetEvents$mostlyDay$count)
      expect_identical(resp$apparentLongLineSetEvents$mostlyDay_entries[[1L]], mocked_resp_body$apparentLongLineSetEvents$mostlyDay$entries)
      expect_identical(resp$apparentLongLineSetEvents$dayAndNight_count, mocked_resp_body$apparentLongLineSetEvents$dayAndNight$count)
      expect_identical(resp$apparentLongLineSetEvents$dayAndNight_entries[[1L]], mocked_resp_body$apparentLongLineSetEvents$dayAndNight$entries)
      expect_identical(resp$apparentLongLineSetEvents$mostlyNight_count, mocked_resp_body$apparentLongLineSetEvents$mostlyNight$count)
      expect_identical(resp$apparentLongLineSetEvents$mostlyNight_entries[[1L]], mocked_resp_body$apparentLongLineSetEvents$mostlyNight$entries)

      expect_identical(resp$apparentLongLineSetEvents$entirelyNight_count, mocked_resp_body$apparentLongLineSetEvents$entirelyNight$count)
      expect_identical(
        (if (rlang::is_na(resp$apparentLongLineSetEvents$entirelyNight_entries[[1L]])) NULL else resp$apparentLongLineSetEvents$entirelyNight_entries[[1L]]) %||% list(),
        mocked_resp_body$apparentLongLineSetEvents$entirelyNight$entries %||% list()
      )

      expect_identical(resp$apparentLongLineSetEvents$unclassified_count, mocked_resp_body$apparentLongLineSetEvents$unclassified$count)
      expect_identical(
        (if (rlang::is_na(resp$apparentLongLineSetEvents$unclassified_entries[[1L]])) NULL else resp$apparentLongLineSetEvents$unclassified_entries[[1L]]) %||% list(),
        mocked_resp_body$apparentLongLineSetEvents$unclassified$entries %||% list()
      )
    })
  })
})

test_that("gfw_vessel_insights: returns vessel insights for GAP insight type independently", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- c("GAP")
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")
    mocked_resp_body <- mocked_resp_body[c("period", "vesselIdsWithoutIdentity", "gap")]

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_vessel_insights(
        includes = mocked_req_body$includes,
        start_date = mocked_req_body$start_date,
        end_date = mocked_req_body$end_date,
        vessels = mocked_req_body$vessels
      )

      # all
      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1L)
      expect_equal(ncol(resp), 7L)

      # gap
      expect_s3_class(resp$gap, "tbl_df")
      expect_equal(nrow(resp$gap), 1L)
      expect_equal(ncol(resp$gap), 12L)
      expect_identical(resp$gap$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$gap$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$gap$datasets, mocked_resp_body$gap$datasets[[1L]])
      expect_identical(resp$gap$historicalCounters_events, mocked_resp_body$gap$historicalCounters$events)
      expect_identical(resp$gap$historicalCounters_eventsGapOff, mocked_resp_body$gap$historicalCounters$eventsGapOff)
      expect_identical(resp$gap$historicalCounters_eventsInNoTakeMPAs, mocked_resp_body$gap$historicalCounters$eventsInNoTakeMPAs)
      expect_identical(resp$gap$historicalCounters_eventsInRFMOWithoutKnownAuthorization, mocked_resp_body$gap$historicalCounters$eventsInRFMOWithoutKnownAuthorization)
      expect_identical(resp$gap$periodSelectedCounters_events, mocked_resp_body$gap$periodSelectedCounters$events)
      expect_identical(resp$gap$periodSelectedCounters_eventsGapOff, mocked_resp_body$gap$periodSelectedCounters$eventsGapOff)
      expect_identical(resp$gap$periodSelectedCounters_eventsInNoTakeMPAs, mocked_resp_body$gap$periodSelectedCounters$eventsInNoTakeMPAs)
      expect_identical(resp$gap$periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization, mocked_resp_body$gap$periodSelectedCounters$eventsInRFMOWithoutKnownAuthorization)
      expect_identical(resp$gap$aisOff[[1L]], mocked_resp_body$gap$aisOff)
    })
  })
})

test_that("gfw_vessel_insights: returns vessel insights for COVERAGE insight type independently", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- c("COVERAGE")
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")
    mocked_resp_body <- mocked_resp_body[c("period", "vesselIdsWithoutIdentity", "coverage")]

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_vessel_insights(
        includes = mocked_req_body$includes,
        start_date = mocked_req_body$start_date,
        end_date = mocked_req_body$end_date,
        vessels = mocked_req_body$vessels
      )

      # all
      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1L)
      expect_equal(ncol(resp), 7L)

      # coverage
      expect_s3_class(resp$coverage, "tbl_df")
      expect_equal(nrow(resp$coverage), 1L)
      expect_equal(ncol(resp$coverage), 5L)
      expect_identical(resp$coverage$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$coverage$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$coverage$blocks, mocked_resp_body$coverage$blocks)
      expect_identical(resp$coverage$blocksWithPositions, mocked_resp_body$coverage$blocksWithPositions)
      expect_equal(resp$coverage$percentage, mocked_resp_body$coverage$percentage, tolerance = 1e-4)
    })
  })
})

test_that("gfw_vessel_insights: returns vessel insights for FISHING insight type independently", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- c("FISHING")
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")
    mocked_resp_body <- mocked_resp_body[c("period", "vesselIdsWithoutIdentity", "apparentFishing")]

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_vessel_insights(
        includes = mocked_req_body$includes,
        start_date = mocked_req_body$start_date,
        end_date = mocked_req_body$end_date,
        vessels = mocked_req_body$vessels
      )

      # all
      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1L)
      expect_equal(ncol(resp), 7L)

      # apparentFishing
      expect_s3_class(resp$apparentFishing, "tbl_df")
      expect_equal(nrow(resp$apparentFishing), 1L)
      expect_equal(ncol(resp$apparentFishing), 11L)
      expect_identical(resp$apparentFishing$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$apparentFishing$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$apparentFishing$datasets, mocked_resp_body$apparentFishing$datasets[[1L]])
      expect_identical(resp$apparentFishing$historicalCounters_events, mocked_resp_body$apparentFishing$historicalCounters$events)
      expect_identical(resp$apparentFishing$historicalCounters_eventsInRFMOWithoutKnownAuthorization, mocked_resp_body$apparentFishing$historicalCounters$eventsInRFMOWithoutKnownAuthorization)
      expect_identical(resp$apparentFishing$historicalCounters_eventsInNoTakeMPAs, mocked_resp_body$apparentFishing$historicalCounters$eventsInNoTakeMPAs)
      expect_identical(resp$apparentFishing$periodSelectedCounters_events, mocked_resp_body$apparentFishing$periodSelectedCounters$events)
      expect_identical(resp$apparentFishing$periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization, mocked_resp_body$apparentFishing$periodSelectedCounters$eventsInRFMOWithoutKnownAuthorization)
      expect_identical(resp$apparentFishing$periodSelectedCounters_eventsInNoTakeMPAs, mocked_resp_body$apparentFishing$periodSelectedCounters$eventsInNoTakeMPAs)
      expect_identical(resp$apparentFishing$eventsInRfmoWithoutKnownAuthorization[[1L]], mocked_resp_body$apparentFishing$eventsInRfmoWithoutKnownAuthorization)
      expect_identical(resp$apparentFishing$eventsInNoTakeMpas[[1L]], mocked_resp_body$apparentFishing$eventsInNoTakeMpas)
    })
  })
})

test_that("gfw_vessel_insights: returns vessel insights for VESSEL-IDENTITY-FLAG-CHANGES independently", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- c("VESSEL-IDENTITY-FLAG-CHANGES")
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")
    mocked_resp_body$vesselIdentity <- mocked_resp_body$vesselIdentity[
      c("datasets", "flagsChanges")
    ]
    mocked_resp_body <- mocked_resp_body[
      c("period", "vesselIdsWithoutIdentity", "vesselIdentity")
    ]

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_vessel_insights(
        includes = mocked_req_body$includes,
        start_date = mocked_req_body$start_date,
        end_date = mocked_req_body$end_date,
        vessels = mocked_req_body$vessels
      )

      # all
      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1L)
      expect_equal(ncol(resp), 7L)

      # vesselIdentity
      expect_s3_class(resp$vesselIdentity, "tbl_df")
      expect_equal(nrow(resp$vesselIdentity), 1L)
      expect_equal(ncol(resp$vesselIdentity), 6L)
      expect_identical(resp$vesselIdentity$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$vesselIdentity$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$vesselIdentity$datasets, mocked_resp_body$vesselIdentity$datasets[[1L]])
      expect_identical(resp$vesselIdentity$flagsChanges_totalTimesListed, mocked_resp_body$vesselIdentity$flagsChanges$totalTimesListed)
      expect_identical(resp$vesselIdentity$flagsChanges_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$flagsChanges$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$flagsChanges_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$flagsChanges$valuesInThePeriod)
    })
  })
})

test_that("gfw_vessel_insights: returns vessel insights for VESSEL-IDENTITY-IUU-VESSEL-LIST independently", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- c("VESSEL-IDENTITY-IUU-VESSEL-LIST")
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")
    mocked_resp_body$vesselIdentity <- mocked_resp_body$vesselIdentity[
      c("datasets", "iuuVesselList")
    ]
    mocked_resp_body <- mocked_resp_body[
      c("period", "vesselIdsWithoutIdentity", "vesselIdentity")
    ]

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_vessel_insights(
        includes = mocked_req_body$includes,
        start_date = mocked_req_body$start_date,
        end_date = mocked_req_body$end_date,
        vessels = mocked_req_body$vessels
      )

      # all
      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1L)
      expect_equal(ncol(resp), 7L)

      # vesselIdentity
      expect_s3_class(resp$vesselIdentity, "tbl_df")
      expect_equal(nrow(resp$vesselIdentity), 1L)
      expect_equal(ncol(resp$vesselIdentity), 6L)
      expect_identical(resp$vesselIdentity$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$vesselIdentity$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$vesselIdentity$datasets, mocked_resp_body$vesselIdentity$datasets[[1L]])
      expect_identical(resp$vesselIdentity$iuuVesselList_totalTimesListed, mocked_resp_body$vesselIdentity$iuuVesselList$totalTimesListed)
      expect_identical(resp$vesselIdentity$iuuVesselList_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$iuuVesselList$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$iuuVesselList_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$iuuVesselList$valuesInThePeriod)
    })
  })
})

test_that("gfw_vessel_insights: returns vessel insights for VESSEL-IDENTITY-MOU-LIST independently", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- c("VESSEL-IDENTITY-MOU-LIST")
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")
    mocked_resp_body$vesselIdentity <- mocked_resp_body$vesselIdentity[
      c("datasets", "mouList")
    ]
    mocked_resp_body <- mocked_resp_body[
      c("period", "vesselIdsWithoutIdentity", "vesselIdentity")
    ]

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_vessel_insights(
        includes = mocked_req_body$includes,
        start_date = mocked_req_body$start_date,
        end_date = mocked_req_body$end_date,
        vessels = mocked_req_body$vessels
      )

      # all
      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1L)
      expect_equal(ncol(resp), 7L)

      # vesselIdentity
      expect_s3_class(resp$vesselIdentity, "tbl_df")
      expect_equal(nrow(resp$vesselIdentity), 1L)
      expect_equal(ncol(resp$vesselIdentity), 9L)
      expect_identical(resp$vesselIdentity$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$vesselIdentity$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$vesselIdentity$datasets, mocked_resp_body$vesselIdentity$datasets[[1L]])

      # Paris MOU
      expect_identical(resp$vesselIdentity$mouList_paris_totalTimesListed, mocked_resp_body$vesselIdentity$mouList$paris$totalTimesListed)
      expect_identical(resp$vesselIdentity$mouList_paris_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$mouList$paris$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$mouList_paris_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$mouList$paris$valuesInThePeriod)

      # Tokyo MOU
      expect_identical(resp$vesselIdentity$mouList_tokyo_totalTimesListed, mocked_resp_body$vesselIdentity$mouList$tokyo$totalTimesListed)
      expect_identical(resp$vesselIdentity$mouList_tokyo_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$mouList$tokyo$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$mouList_tokyo_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$mouList$tokyo$valuesInThePeriod)
    })
  })
})

test_that("gfw_vessel_insights: returns vessel insights for all VESSEL-IDENTITY insight types combined", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- c(
      "VESSEL-IDENTITY-FLAG-CHANGES",
      "VESSEL-IDENTITY-IUU-VESSEL-LIST",
      "VESSEL-IDENTITY-MOU-LIST"
    )
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")
    mocked_resp_body <- mocked_resp_body[
      c("period", "vesselIdsWithoutIdentity", "vesselIdentity")
    ]

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_vessel_insights(
        includes = mocked_req_body$includes,
        start_date = mocked_req_body$start_date,
        end_date = mocked_req_body$end_date,
        vessels = mocked_req_body$vessels
      )

      # all
      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1L)
      expect_equal(ncol(resp), 7L)

      # vesselIdentity
      expect_s3_class(resp$vesselIdentity, "tbl_df")
      expect_equal(nrow(resp$vesselIdentity), 1L)
      expect_equal(ncol(resp$vesselIdentity), 15L)
      expect_identical(resp$vesselIdentity$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$vesselIdentity$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$vesselIdentity$datasets, mocked_resp_body$vesselIdentity$datasets[[1L]])

      # flagsChanges
      expect_identical(resp$vesselIdentity$flagsChanges_totalTimesListed, mocked_resp_body$vesselIdentity$flagsChanges$totalTimesListed)
      expect_identical(resp$vesselIdentity$flagsChanges_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$flagsChanges$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$flagsChanges_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$flagsChanges$valuesInThePeriod)

      # iuuVesselList
      expect_identical(resp$vesselIdentity$iuuVesselList_totalTimesListed, mocked_resp_body$vesselIdentity$iuuVesselList$totalTimesListed)
      expect_identical(resp$vesselIdentity$iuuVesselList_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$iuuVesselList$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$iuuVesselList_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$iuuVesselList$valuesInThePeriod)

      # mouList - Paris
      expect_identical(resp$vesselIdentity$mouList_paris_totalTimesListed, mocked_resp_body$vesselIdentity$mouList$paris$totalTimesListed)
      expect_identical(resp$vesselIdentity$mouList_paris_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$mouList$paris$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$mouList_paris_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$mouList$paris$valuesInThePeriod)

      # mouList - Tokyo
      expect_identical(resp$vesselIdentity$mouList_tokyo_totalTimesListed, mocked_resp_body$vesselIdentity$mouList$tokyo$totalTimesListed)
      expect_identical(resp$vesselIdentity$mouList_tokyo_totalTimesListedInThePeriod, mocked_resp_body$vesselIdentity$mouList$tokyo$totalTimesListedInThePeriod)
      expect_identical(resp$vesselIdentity$mouList_tokyo_valuesInThePeriod[[1L]], mocked_resp_body$vesselIdentity$mouList$tokyo$valuesInThePeriod)
    })
  })
})

test_that("gfw_vessel_insights: returns vessel insights for LONGLINE-SETS insight type independently", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- c("LONGLINE-SETS")
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")
    mocked_resp_body <- mocked_resp_body[c("period", "vesselIdsWithoutIdentity", "apparentLongLineSetEvents")]

    mocked_resp <- function(req) {
      httr2::response_json(
        status_code = 200,
        url = mocked_url,
        body = mocked_resp_body
      )
    }

    httr2::with_mocked_responses(mocked_resp, {
      resp <- gfw_vessel_insights(
        includes = mocked_req_body$includes,
        start_date = mocked_req_body$start_date,
        end_date = mocked_req_body$end_date,
        vessels = mocked_req_body$vessels
      )

      # all
      expect_s3_class(resp, "tbl_df")
      expect_equal(nrow(resp), 1L)
      expect_equal(ncol(resp), 7L)

      # apparentLongLineSetEvents
      expect_s3_class(resp$apparentLongLineSetEvents, "tbl_df")
      expect_equal(nrow(resp$apparentLongLineSetEvents), 1L)
      expect_equal(ncol(resp$apparentLongLineSetEvents), 16L)
      expect_identical(resp$apparentLongLineSetEvents$startDate, mocked_resp_body$period$startDate)
      expect_identical(resp$apparentLongLineSetEvents$endDate, mocked_resp_body$period$endDate)
      expect_identical(resp$apparentLongLineSetEvents$datasets, mocked_resp_body$apparentLongLineSetEvents$datasets[[1L]])
      expect_identical(resp$apparentLongLineSetEvents$count, mocked_resp_body$apparentLongLineSetEvents$count)
      expect_identical(resp$apparentLongLineSetEvents$entirelyDay_count, mocked_resp_body$apparentLongLineSetEvents$entirelyDay$count)
      expect_identical(resp$apparentLongLineSetEvents$entirelyDay_entries[[1L]], mocked_resp_body$apparentLongLineSetEvents$entirelyDay$entries)
      expect_identical(resp$apparentLongLineSetEvents$mostlyDay_count, mocked_resp_body$apparentLongLineSetEvents$mostlyDay$count)
      expect_identical(resp$apparentLongLineSetEvents$mostlyDay_entries[[1L]], mocked_resp_body$apparentLongLineSetEvents$mostlyDay$entries)
      expect_identical(resp$apparentLongLineSetEvents$dayAndNight_count, mocked_resp_body$apparentLongLineSetEvents$dayAndNight$count)
      expect_identical(resp$apparentLongLineSetEvents$dayAndNight_entries[[1L]], mocked_resp_body$apparentLongLineSetEvents$dayAndNight$entries)
      expect_identical(resp$apparentLongLineSetEvents$mostlyNight_count, mocked_resp_body$apparentLongLineSetEvents$mostlyNight$count)
      expect_identical(resp$apparentLongLineSetEvents$mostlyNight_entries[[1L]], mocked_resp_body$apparentLongLineSetEvents$mostlyNight$entries)

      expect_identical(resp$apparentLongLineSetEvents$entirelyNight_count, mocked_resp_body$apparentLongLineSetEvents$entirelyNight$count)
      expect_identical(
        (if (rlang::is_na(resp$apparentLongLineSetEvents$entirelyNight_entries[[1L]])) NULL else resp$apparentLongLineSetEvents$entirelyNight_entries[[1L]]) %||% list(),
        mocked_resp_body$apparentLongLineSetEvents$entirelyNight$entries %||% list()
      )

      expect_identical(resp$apparentLongLineSetEvents$unclassified_count, mocked_resp_body$apparentLongLineSetEvents$unclassified$count)
      expect_identical(
        (if (rlang::is_na(resp$apparentLongLineSetEvents$unclassified_entries[[1L]])) NULL else resp$apparentLongLineSetEvents$unclassified_entries[[1L]]) %||% list(),
        mocked_resp_body$apparentLongLineSetEvents$unclassified$entries %||% list()
      )
    })
  })
})

test_that("gfw_vessel_insights: returns typed 1-row dataframes for NULL or absent insight types", {
  with_gfw_mocked_envvar({
    mocked_url <- curl::curl_modify_url(gfw_base_url(), path = "insights/vessels")

    mocked_req_body <- with_gfw_json_fixture("insights/vessel_insight_request_body.json")
    mocked_req_body$includes <- unlist(mocked_req_body$includes)
    mocked_req_body$vessels <- unlist(mocked_req_body$vessels)

    mocked_resp_body <- with_gfw_json_fixture("insights/vessel_insight_item.json")

    mocked_resp_scenarios <- list(
      `NULL insight types` = {
        resp_body <- mocked_resp_body
        resp_body[names(resp_body) != "period"] <- list(NULL)
        resp_body
      },
      `absent insight types` = {
        resp_body <- mocked_resp_body
        resp_body["period"]
      }
    )

    for (mocked_resp_scenario in names(mocked_resp_scenarios)) {
      mocked_resp <- function(req) {
        httr2::response_json(
          status_code = 200,
          url = mocked_url,
          body = mocked_resp_scenarios[[mocked_resp_scenario]]
        )
      }

      httr2::with_mocked_responses(mocked_resp, {
        resp <- gfw_vessel_insights(
          includes = mocked_req_body$includes,
          start_date = mocked_req_body$start_date,
          end_date = mocked_req_body$end_date,
          vessels = mocked_req_body$vessels
        )

        # all
        expect_s3_class(resp, "tbl_df")
        expect_equal(nrow(resp), 1L)
        expect_equal(ncol(resp), 7L)

        # period
        expect_s3_class(resp$period, "tbl_df")
        expect_equal(nrow(resp$period), 1L)
        expect_equal(ncol(resp$period), 2L)
        expect_identical(resp$period$startDate, mocked_resp_body$period$startDate)
        expect_identical(resp$period$endDate, mocked_resp_body$period$endDate)

        # vesselIdsWithoutIdentity
        expect_type(resp$vesselIdsWithoutIdentity, "list")
        expect_identical(resp$vesselIdsWithoutIdentity, list(list()))

        # gap
        expect_s3_class(resp$gap, "tbl_df")
        expect_equal(nrow(resp$gap), 1L)
        expect_equal(ncol(resp$gap), 11L)
        expect_named(resp$gap, c(
          "startDate",
          "endDate",
          "datasets",
          "historicalCounters_events",
          "historicalCounters_eventsGapOff",
          "historicalCounters_eventsInNoTakeMPAs",
          "historicalCounters_eventsInRFMOWithoutKnownAuthorization",
          "periodSelectedCounters_events",
          "periodSelectedCounters_eventsGapOff",
          "periodSelectedCounters_eventsInNoTakeMPAs",
          "periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization"
        ))

        # coverage
        expect_s3_class(resp$coverage, "tbl_df")
        expect_equal(nrow(resp$coverage), 1L)
        expect_equal(ncol(resp$coverage), 5L)
        expect_named(resp$coverage, c(
          "startDate",
          "endDate",
          "blocks",
          "blocksWithPositions",
          "percentage"
        ))

        # apparentFishing
        expect_s3_class(resp$apparentFishing, "tbl_df")
        expect_equal(nrow(resp$apparentFishing), 1L)
        expect_equal(ncol(resp$apparentFishing), 9L)
        expect_named(resp$apparentFishing, c(
          "startDate",
          "endDate",
          "datasets",
          "historicalCounters_events",
          "historicalCounters_eventsInRFMOWithoutKnownAuthorization",
          "historicalCounters_eventsInNoTakeMPAs",
          "periodSelectedCounters_events",
          "periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization",
          "periodSelectedCounters_eventsInNoTakeMPAs"
        ))

        # vesselIdentity
        expect_s3_class(resp$vesselIdentity, "tbl_df")
        expect_equal(nrow(resp$vesselIdentity), 1L)
        expect_equal(ncol(resp$vesselIdentity), 11L)
        expect_named(resp$vesselIdentity, c(
          "startDate",
          "endDate",
          "datasets",
          "flagsChanges_totalTimesListed",
          "flagsChanges_totalTimesListedInThePeriod",
          "iuuVesselList_totalTimesListed",
          "iuuVesselList_totalTimesListedInThePeriod",
          "mouList_paris_totalTimesListed",
          "mouList_paris_totalTimesListedInThePeriod",
          "mouList_tokyo_totalTimesListed",
          "mouList_tokyo_totalTimesListedInThePeriod"
        ))

        # apparentLongLineSetEvents
        expect_s3_class(resp$apparentLongLineSetEvents, "tbl_df")
        expect_equal(nrow(resp$apparentLongLineSetEvents), 1L)
        expect_equal(ncol(resp$apparentLongLineSetEvents), 10L)
        expect_named(resp$apparentLongLineSetEvents, c(
          "startDate",
          "endDate",
          "datasets",
          "count",
          "entirelyDay_events",
          "mostlyDay_events",
          "dayAndNight_events",
          "mostlyNight_events",
          "entirelyNight_events",
          "unclassified_events"
        ))
      })
    }
  })
})
