# Using \`gfw_vessel_insights()\`: vessel-level indicators from the Global Fishing Watch Insights API

``` r

library(gfwr)
```

``` r

library(dplyr)
library(purrr)
library(tidyr)
```

This vignette explains how to use
[`gfw_vessel_insights()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_insights.md)
to retrieve vessel-level indicators from the Global Fishing Watch (GFW)
Insights API. It shows how to get the `vesselId`s that the function
needs, what the response contains, how to turn it into a table with one
row per vessel, and how to move from a count in the insights to the
events behind it with
[`gfw_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_event.md).

> **Note:** Insights are meant to support risk-based decision-making.
> They are indicators, not conclusions. See the [Insights API
> documentation](https://globalfishingwatch.org/our-apis/documentation#insights-api),
> and the [Terms of
> Use](https://globalfishingwatch.org/our-apis/documentation#terms-of-use)
> in the [GFW API
> documentation](https://globalfishingwatch.org/our-apis/documentation#introduction)
> before drawing conclusions from them.

You need a GFW API access token stored in the `GFW_TOKEN` environment
variable (see the [Authorization section of the
README](https://github.com/GlobalFishingWatch/gfwr#authorization) to
request and save a token).
[`gfw_auth()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_auth.md)
reads it for you.

## What are vessel insights?

The Insights API combines information on a vessel’s observed activity
(mostly derived from AIS), vessel identity records, and public
authorizations into a set of indicators. The idea is to help you decide
which vessels deserve a closer look, for example for due diligence or
for planning an inspection.

With
[`gfw_vessel_insights()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_insights.md)
you choose which indicators to request with the `includes` argument:

| `includes` value | Question it helps answer |
|:---|:---|
| `"FISHING"` | Did the vessel have apparent fishing events inside no-take MPAs, or in areas with no known RFMO authorization? |
| `"GAP"` | Did the vessel have AIS disabling events (“gaps”)? |
| `"COVERAGE"` | How well was the vessel tracked by AIS receivers? |
| `"VESSEL-IDENTITY-IUU-VESSEL-LIST"` | Is the vessel present on an RFMO IUU vessel list? |
| `"VESSEL-IDENTITY-FLAG-CHANGES"` | Did the vessel change flag? (see [Access to some insights](#access-to-some-insights)) |
| `"VESSEL-IDENTITY-MOU-LIST"` | Is the vessel’s flag state on a Tokyo or Paris MOU black or grey list? (see [Access to some insights](#access-to-some-insights)) |
| `"LONGLINE-SETS"` | How many apparent longline set events were detected, and how were they classified by day/night activity? |

You also have to give a period (`start_date` and `end_date`, as
`"YYYY-MM-DD"` or `Date`) and one or more `vessels`, a character vector
of `vesselId`s. At the time of writing, the API rejects a `start_date`
before 1 January 2020.

## Step 1: get the `vesselId`s

[`gfw_vessel_insights()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_insights.md)
works with `vesselId`s, not with MMSI or ship names. If you only know an
MMSI, an IMO number or a ship name, find the `vesselId` first with
[`gfw_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_info.md).
See the [identity
vignette](https://globalfishingwatch.github.io/gfwr/articles/identity.html)
for details on what a `vesselId` is and why one vessel can have several.

[`gfw_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_info.md)
accepts several `vesselId`s in a single call, so there is no need to
loop over them. In this vignette we use three vessels that are also used
in the examples of the function documentation: SHUN SHENG NO.398, ZUMAYA
DOUS and ISRAR2, a vessel that appears on an RFMO IUU vessel list:

``` r

shun_id <- "bc4a3e144-4222-1616-ead0-c80f153c7a8c"
zumaya_id <- "785101812-2127-e5d2-e8bf-7152c5259f5f"
israr_id <- "3df6b8616-648d-385a-ec75-b9a0779f6d70"

vessel_info <- gfw_vessel_info(
  ids = c(shun_id, zumaya_id, israr_id),
  search_type = "id",
  quiet = TRUE
)

vessel_ids <- vessel_info$selfReportedInfo |>
  distinct(vesselId, shipname, flag, ssvid, transmissionDateFrom, transmissionDateTo) |>
  mutate(across(starts_with("transmissionDate"), \(x) substr(x, 1, 10)))

vessel_ids
# # A tibble: 4 × 6
#   vesselId          shipname flag  ssvid transmissionDateFrom transmissionDateTo
#   <chr>             <chr>    <chr> <chr> <chr>                <chr>             
# 1 3df6b8616-648d-3… ISRAR2   OMN   4610… 2021-05-20           2022-05-24        
# 2 bc4a3e144-4222-1… SHUN SH… TWN   4160… 2022-12-22           2026-10-20        
# 3 785101812-2127-e… ZUMAYA … ESP   2241… 2014-10-09           2026-12-04        
# 4 6b818d8fc-cb0e-1… ZUMAYA … ESP   2241… 2012-02-16           2014-10-05
```

We asked for three `vesselId`s and received four. This is because of how
`vesselId`s work, which matters a lot for insights.

## A `vesselId` is not a vessel

A `vesselId` identifies a vessel **during a specific period of time**. A
vessel can have several `vesselId`s over its life, for example when its
identity information changes. In the table above SHUN SHENG NO.398 and
ISRAR2 have a single `vesselId` each, while ZUMAYA DOUS has two:
[`gfw_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_info.md)
returned the second one even though we only asked for one of them. They
cover different periods, as you can see in `transmissionDateFrom` and
`transmissionDateTo`.

> **Important:** Insights are calculated for the `vesselId`s you send.
> To get insights for the **whole history of a vessel** that has several
> `vesselId`s, you have to send **all** of them. If you send only one,
> the result only covers what that `vesselId` covers.

In this example, the older `vesselId` of ZUMAYA DOUS stopped
transmitting before the period we use below, so it does not change the
numbers. For a vessel whose `vesselId` changed during your period,
sending only one of them would give you an incomplete result.

A simple way to keep track of this is to build a table with one row per
vessel and the list of all its `vesselId`s:

``` r

vessels <- vessel_ids |>
  group_by(ssvid, shipname, flag) |>
  summarise(vesselIds = list(vesselId), n_vesselIds = n(), .groups = "drop")

vessels
# # A tibble: 3 × 5
#   ssvid     shipname          flag  vesselIds n_vesselIds
#   <chr>     <chr>             <chr> <list>          <int>
# 1 224132000 ZUMAYA DOUS       ESP   <chr [2]>           2
# 2 416009215 SHUN SHENG NO.398 TWN   <chr [1]>           1
# 3 461000127 ISRAR2            OMN   <chr [1]>           1
```

## Step 2: request insights for one vessel

We ask for four insights over a period of five years for ISRAR2, a
vessel with a single `vesselId` that has been listed on an RFMO IUU
vessel list.

``` r

insights <- gfw_vessel_insights(
  includes = c("COVERAGE", "FISHING", "GAP", "VESSEL-IDENTITY-IUU-VESSEL-LIST"),
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = israr_id
)

insights
# # A tibble: 1 × 7
#   period$startDate vesselIdsWithoutIdentity gap$startDate coverage$startDate
#   <chr>            <list>                   <chr>         <chr>             
# 1 2020-01-01       <list [0]>               2020-01-01    2020-01-01        
# # ℹ 13 more variables: period$endDate <chr>, gap$endDate <chr>,
# #   $datasets <chr>, $periodSelectedCounters_events <int>,
# #   $periodSelectedCounters_eventsGapOff <int>, $aisOff <list>,
# #   coverage$endDate <chr>, $blocks <chr>, $blocksWithPositions <chr>,
# #   $percentage <dbl>, apparentFishing <tibble[,8]>,
# #   vesselIdentity <tibble[,6]>, apparentLongLineSetEvents <tibble[,10]>
```

The result is a one-row tibble. Each column is an insight, and each
column is a **tibble**, so the content of each insight sits inside the
cell. The columns are:

- `period`: A nested tibble containing the requested start and end
  dates.
- `vesselIdsWithoutIdentity`: A list-column meant for `vesselId`s
  without an identity record. It was empty in all our examples,
  including a request with an ID that does not exist, so do not rely on
  it to detect wrong IDs (see [Common errors](#common-errors)).
- `gap`: A nested tibble containing gap insights.
- `coverage` A nested tibble containing coverage insights.
- `apparentFishing`: A nested tibble containing apparent fishing
  insights.
- `vesselIdentity`: A nested tibble containing flag changes, IUU, and
  MOU list insights.
- `apparentLongLineSetEvents`: A nested tibble containing apparent
  longline set insights.

You can inspect the returned insights using:

``` r

str(insights)
# tibble [1 × 7] (S3: tbl_df/tbl/data.frame)
#  $ period                   : tibble [1 × 2] (S3: tbl_df/tbl/data.frame)
#   ..$ startDate: chr "2020-01-01"
#   ..$ endDate  : chr "2025-03-03"
#  $ vesselIdsWithoutIdentity :List of 1
#   ..$ : list()
#  $ gap                      : tibble [1 × 6] (S3: tbl_df/tbl/data.frame)
#   ..$ startDate                          : chr "2020-01-01"
#   ..$ endDate                            : chr "2025-03-03"
#   ..$ datasets                           : chr "public-global-gaps-events:v5.0"
#   ..$ periodSelectedCounters_events      : int 3
#   ..$ periodSelectedCounters_eventsGapOff: int 3
#   ..$ aisOff                             :List of 1
#   .. ..$ :List of 3
#   .. .. ..$ : chr "89856fb4e0a80b3fa6ce4a1f7d856dc0"
#   .. .. ..$ : chr "55cc3cfe3d69b5e8bb6ad608572078e9"
#   .. .. ..$ : chr "a9e2164ac50888a12c478d93f874b404"
#  $ coverage                 : tibble [1 × 5] (S3: tbl_df/tbl/data.frame)
#   ..$ startDate          : chr "2020-01-01"
#   ..$ endDate            : chr "2025-03-03"
#   ..$ blocks             : chr "7967"
#   ..$ blocksWithPositions: chr "5884"
#   ..$ percentage         : num 73.9
#  $ apparentFishing          : tibble [1 × 8] (S3: tbl_df/tbl/data.frame)
#   ..$ startDate                                                   : chr "2020-01-01"
#   ..$ endDate                                                     : chr "2025-03-03"
#   ..$ datasets                                                    : chr "public-global-fishing-events:v5.0"
#   ..$ periodSelectedCounters_events                               : int 319
#   ..$ periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization: int 0
#   ..$ periodSelectedCounters_eventsInNoTakeMPAs                   : int 0
#   ..$ eventsInRfmoWithoutKnownAuthorization                       : logi NA
#   ..$ eventsInNoTakeMpas                                          : logi NA
#  $ vesselIdentity           : tibble [1 × 6] (S3: tbl_df/tbl/data.frame)
#   ..$ startDate                                : chr "2020-01-01"
#   ..$ endDate                                  : chr "2025-03-03"
#   ..$ datasets                                 : chr "public-global-vessel-identity:v5.0"
#   ..$ iuuVesselList_valuesInThePeriod          :List of 1
#   .. ..$ :List of 1
#   .. .. ..$ :List of 2
#   .. .. .. ..$ from: chr "2022-01-01T00:00:00Z"
#   .. .. .. ..$ to  : chr "2022-11-01T00:00:00Z"
#   ..$ iuuVesselList_totalTimesListed           : int 2
#   ..$ iuuVesselList_totalTimesListedInThePeriod: int 1
#  $ apparentLongLineSetEvents: tibble [1 × 10] (S3: tbl_df/tbl/data.frame)
#   ..$ startDate           : chr NA
#   ..$ endDate             : chr NA
#   ..$ datasets            : chr NA
#   ..$ count               : int NA
#   ..$ entirelyDay_events  : int NA
#   ..$ mostlyDay_events    : int NA
#   ..$ dayAndNight_events  : int NA
#   ..$ mostlyNight_events  : int NA
#   ..$ entirelyNight_events: int NA
#   ..$ unclassified_events : int NA
```

To open an insight, take the column:

``` r

str(insights$gap)
# tibble [1 × 6] (S3: tbl_df/tbl/data.frame)
#  $ startDate                          : chr "2020-01-01"
#  $ endDate                            : chr "2025-03-03"
#  $ datasets                           : chr "public-global-gaps-events:v5.0"
#  $ periodSelectedCounters_events      : int 3
#  $ periodSelectedCounters_eventsGapOff: int 3
#  $ aisOff                             :List of 1
#   ..$ :List of 3
#   .. ..$ : chr "89856fb4e0a80b3fa6ce4a1f7d856dc0"
#   .. ..$ : chr "55cc3cfe3d69b5e8bb6ad608572078e9"
#   .. ..$ : chr "a9e2164ac50888a12c478d93f874b404"

insights$gap$periodSelectedCounters_eventsGapOff
# [1] 3
```

`periodSelectedCounters_` gives counts for the period you requested.
Here `periodSelectedCounters_eventsGapOff` is the number of AIS
disabling events in that period.

The other insights follow the same pattern:

``` r

# Counts of apparent fishing events, including events in no-take MPAs and in
# areas with no known RFMO authorization
insights$apparentFishing$periodSelectedCounters_eventsInNoTakeMPAs
# [1] 0

insights$apparentFishing$periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization
# [1] 0

# AIS coverage
insights$coverage
# # A tibble: 1 × 5
#   startDate  endDate    blocks blocksWithPositions percentage
#   <chr>      <chr>      <chr>  <chr>                    <dbl>
# 1 2020-01-01 2025-03-03 7967   5884                      73.9

# Presence on an RFMO IUU vessel list
insights$vesselIdentity$iuuVesselList_totalTimesListedInThePeriod
# [1] 1
```

**How to read each one**

- **`apparentFishing`** gives the number of *apparent* fishing events.
  They are model-based detections, not confirmed fishing.
  `eventsInNoTakeMPAs` and `eventsInRFMOWithoutKnownAuthorization` are
  the subset that fall inside no-take MPAs or in RFMO areas where GFW
  has no record of an authorization for the vessel. A missing
  authorization can also mean that the authorization data is incomplete,
  so treat it as a reason to look further and not as proof of a
  violation.
- **`gap`** counts AIS disabling events. A gap can have many causes,
  including poor satellite reception and equipment problems, and it does
  not by itself mean that a vessel was hiding its activity.
- **`coverage`** is the AIS coverage metric for the vessel. It is
  reported as a `percentage`, together with the counts of `blocks` and
  `blocksWithPositions` it is based on. Check the Insights API
  documentation for how it is defined before you use it to compare
  vessels.
- **`iuuVesselList`** reports how many times the vessel has been listed
  (`iuuVesselList_totalTimesListed`) and how many of those fall inside
  your period (`iuuVesselList_totalTimesListedInThePeriod`).
  `iuuVesselList_valuesInThePeriod` gives the `from` and `to` dates of
  each listing in the period.

The datasets used for each insight are shown in the `datasets` column of
each insight tibble, which is useful to cite and to detect changes in
dataset versions.

> **Note: Pipeline 5 (v5.0 datasets)** Since 21 October 2026 the
> datasets behind the insights are the v5.0 versions
> (`public-global-fishing-events:v5.0`, `public-global-gaps-events:v5.0`
> and `public-global-vessel-identity:v5.0`). Apparent fishing events in
> v5.0 are fewer and shorter than in v4.0, and events in ports are
> largely removed, so counts requested before that date can differ from
> the ones you get now. Do not compare numbers across dataset versions,
> and cite the version shown in `datasets`. The fishing model in v5.0 is
> also more conservative and can miss some real fishing, especially for
> seines, fixed gear, pots and traps, set gillnets, set longlines,
> trollers and shallow nearshore activity (see the stated limitations in
> the [Pipeline 5 release
> notes](https://globalfishingwatch.org/our-apis/documentation/docs/release-notes/pipeline-v5)),
> so a low count is not proof of low activity. The `vesselId`s do not
> change between v4.0 and v5.0, so IDs you saved earlier are still
> valid.

## One row per vessel, or one combined result?

You can pass several `vesselId`s to `vessels`, but be careful: **the API
returns one combined result for all the `vesselId`s you send, not one
result per `vesselId`**, even when they belong to different vessels.

To compare vessels, send one request per vessel, with **all** the
`vesselId`s of that vessel (see [A `vesselId` is not a
vessel](#a-vesselid-is-not-a-vessel)), and bind the results into a
table:

``` r

requested_insights <- c("COVERAGE", "FISHING", "GAP", "VESSEL-IDENTITY-IUU-VESSEL-LIST")

summarise_insights <- function(vessel_ids) {
  x <- gfw_vessel_insights(
    includes = requested_insights,
    start_date = "2020-01-01",
    end_date = "2025-03-03",
    vessels = vessel_ids
  )

  tibble(
    coverage_pct = x$coverage$percentage,
    fishing_events = x$apparentFishing$periodSelectedCounters_events,
    fishing_in_no_take_mpas = x$apparentFishing$periodSelectedCounters_eventsInNoTakeMPAs,
    fishing_without_rfmo_auth = x$apparentFishing$periodSelectedCounters_eventsInRFMOWithoutKnownAuthorization,
    ais_off_events = x$gap$periodSelectedCounters_eventsGapOff,
    iuu_listings_in_period = x$vesselIdentity$iuuVesselList_totalTimesListedInThePeriod
  )
}

per_vessel <- vessels |>
  mutate(insights = map(vesselIds, summarise_insights)) |>
  unnest(insights) |>
  select(shipname, flag, n_vesselIds, coverage_pct, fishing_events,
         ais_off_events, iuu_listings_in_period)

per_vessel
# # A tibble: 3 × 7
#   shipname          flag  n_vesselIds coverage_pct fishing_events ais_off_events
#   <chr>             <chr>       <int>        <dbl>          <int>          <int>
# 1 ZUMAYA DOUS       ESP             2         99.0            858              4
# 2 SHUN SHENG NO.398 TWN             1         75.5            573              7
# 3 ISRAR2            OMN             1         73.9            319              3
# # ℹ 1 more variable: iuu_listings_in_period <int>
```

If instead we send the `vesselId`s of all the vessels in a single
request, we get one result for the vessels together:

``` r

combined <- gfw_vessel_insights(
  includes = requested_insights,
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = vessel_ids$vesselId
)

combined$apparentFishing$periodSelectedCounters_events
# [1] 1750
combined$gap$periodSelectedCounters_eventsGapOff
# [1] 14
combined$coverage$percentage
# [1] 89.75731

# Compare with the sum of the per-vessel results
sum(per_vessel$fishing_events)
# [1] 1750
sum(per_vessel$ais_off_events)
# [1] 14
sum(per_vessel$coverage_pct)
# [1] 248.3997
```

The counts of the combined request match the sums of the per-vessel
results. Percentages such as `coverage` are not summed: the combined
value is a single figure for the request, not the sum of the individual
ones.

This gives you two ways of working, depending on your question:

- To **compare vessels**, send one request per vessel, as in
  `summarise_insights()` above.
- To **summarise a vessel that has several `vesselId`s** over time (see
  [A `vesselId` is not a vessel](#a-vesselid-is-not-a-vessel) and the
  [identity
  vignette](https://globalfishingwatch.github.io/gfwr/articles/identity.html)),
  send all its `vesselId`s in one request to get a single combined
  result for the whole vessel.

> **Note:** Each request counts against your API rate limits. When you
> loop over many vessels, avoid running the loop repeatedly. See the
> [GFW API
> documentation](https://globalfishingwatch.org/our-apis/documentation#introduction)
> for the current limits.

## From counts to events

The insights give you counts and lists of event identifiers, not the
details of each event. To find out when and where something happened,
use
[`gfw_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_event.md)
with the same vessel and period. As with insights, send all the
`vesselId`s of the vessel. For example, ZUMAYA DOUS has 4 AIS disabling
events in the period:

``` r

zumaya_ids <- vessels |>
  filter(shipname == "ZUMAYA DOUS") |>
  pull(vesselIds) |>
  unlist()

gaps <- gfw_event(
  event_type = "GAP",
  vessels = zumaya_ids,
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  quiet = TRUE
)

gaps |>
  select(eventId, start, end, lat, lon)
# # A tibble: 4 × 5
#   eventId                    start               end                   lat   lon
#   <chr>                      <dttm>              <dttm>              <dbl> <dbl>
# 1 9e9eaa11b2f5c2e53e98cf137… 2022-08-15 05:28:59 2022-08-22 08:08:23 -30.1  42.1
# 2 47f44072f6724eb94df3e2e58… 2022-09-26 14:49:09 2022-09-27 17:41:34 -30.4  39.0
# 3 d691a2ddacb0cf1c38c206bee… 2023-10-09 08:05:06 2023-10-11 17:29:11 -28.8  37.5
# 4 0672df0d31d86e75b4f033c9a… 2024-05-01 21:19:03 2024-05-04 12:10:02 -32.0  42.6
```

The number of rows matches `eventsGapOff` in the insights. The other
event types available in
[`gfw_event()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_event.md)
(fishing, port visits, encounters and loitering) are described in the
[events
vignette](https://globalfishingwatch.github.io/gfwr/articles/fishing_activity_maps.html).

## Access to some insights

The `"VESSEL-IDENTITY-FLAG-CHANGES"` and `"VESSEL-IDENTITY-MOU-LIST"`
insights are accepted by
[`gfw_vessel_insights()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_insights.md),
but they may not be available to all users. With a standard API token
the API can answer with a `403 Forbidden` error stating that you do not
have permission to request those insights. If this happens, remove them
from `includes` and request the other insights. If you need them,
contact the GFW API team.

``` r

gfw_vessel_insights(
  includes = c("VESSEL-IDENTITY-FLAG-CHANGES", "VESSEL-IDENTITY-MOU-LIST"),
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = vessel_ids[1]
)
```

## Common errors

[`gfw_vessel_insights()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_insights.md)
checks your input before it contacts the API, so most mistakes return a
clear message:

``` r

# An insight type that does not exist
gfw_vessel_insights(
  includes = "FOO",
  start_date = "2020-01-01",
  end_date = "2025-03-03",
  vessels = vessel_ids[1]
)
# Error in `gfw_vessel_insights()`:
# ! Invalid `includes` value(s).
# ✖ Unknown value(s): "FOO".
# ℹ Allowed values: "COVERAGE", "FISHING", "GAP", "LONGLINE-SETS",
#   "VESSEL-IDENTITY-FLAG-CHANGES", "VESSEL-IDENTITY-IUU-VESSEL-LIST", or
#   "VESSEL-IDENTITY-MOU-LIST".

# Start date after end date
gfw_vessel_insights(
  includes = "GAP",
  start_date = "2025-03-03",
  end_date = "2020-01-01",
  vessels = vessel_ids[1]
)
# Error in `gfw_vessel_insights()`:
# ! Invalid date range.
# ✖ `start_date` must be less than or equal to `end_date`.
# ℹ Supplied range: 2025-03-03 to 2020-01-01.
```

**Check your `vesselId`s**. The function only checks that `vessels` is a
non-empty character vector, not that the IDs exist. With some
combinations of insights, an ID that does not exist returns empty
results and zero counts, with no error, which looks the same as a vessel
with nothing to report. With other combinations (for example when
`"COVERAGE"` is requested) the API returns an error. Always get your
`vesselId`s from
[`gfw_vessel_info()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_vessel_info.md)
and treat a vessel with all zeros and no coverage with suspicion until
you have checked its ID.

If you contact the GFW team about a problem, use `print_request = TRUE`
and send the printed request.
