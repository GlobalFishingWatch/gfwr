# Exploring the vessel presence layer in \`gfwr\`

## Overview

The
[`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md)
function provides gridded vessel presence data from Global Fishing
Watch’s [4Wings Map Visualization
API](https://globalfishingwatch.org/our-apis/documentation#map-visualization-4wings-api).
Global Fishing Watch’s vessel presence layer includes all vessel types,
fishing or not, and summarizes their presence in hours, based on the
data transmitted by their AIS transponders.

In this vignette we will explore several ways to call this function, and
the filters that have been implemented in our APIs to support the
exploration of this layer.

> **Note:** See the
> [Datasets](https://globalfishingwatch.org/our-apis/documentation#api-dataset),
> [AIS Vessel Presence Data
> Caveats](https://globalfishingwatch.org/our-apis/documentation#ais-vessel-presence-caveats),
> and [Terms of
> Use](https://globalfishingwatch.org/our-apis/documentation#terms-of-use)
> pages in the [GFW API
> documentation](https://globalfishingwatch.org/our-apis/documentation#introduction)
> for details on GFW data, API licenses, and rate limits.

## Setup

To get started, first load the `gfwr` package and some of the packages
we will use

``` r

library(gfwr)
```

    ## ℹ Loading gfwr

``` r

library(dplyr)
library(tidyr)
library(ggplot2)
library(rnaturalearth)
library(rnaturalearthdata)
library(glue)
library(viridis)
library(forcats)
library(biscale)
library(patchwork)
```

We will fetch data for January-March 2024. **Remember the date intervals
in `gfwr` include the start of the interval and *exclude the last date*
of the interval**:

``` r

start_date <- '2024-01-01' # will be included
end_date <- '2024-04-01'   # will be excluded. search will be up to 2024-03-31
```

## Handling pre-built regions: MPAs, RFMOs, and EEZs

[`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md)
was designed to provide data for a specific region, offering users the
ability to select from multiple built-in region types by specifying a
specific Exclusive Economic Zone (EEZ), Marine Protected Area (MPA), or
Regional Fisheries Management Organization (RFMO).

> **Note:** The use of a region is mandatory, as the API is not designed
> to handle global requests

> **Note:** See the
> [Datasets](https://globalfishingwatch.org/our-apis/documentation#api-dataset),
> [Region
> Datasets](https://globalfishingwatch.org/our-apis/documentation#regions),
> [EEZs Data
> Caveats](https://globalfishingwatch.org/our-apis/documentation#exclusive-economic-zone-boundaries-definitions),
> [MPAs Data
> Caveats](https://globalfishingwatch.org/our-apis/documentation#marine-protected-area-boundaries-definition-2),
> [RFMOs Data
> Caveats](https://globalfishingwatch.org/our-apis/documentation#what-does-it-mean-if-an-event-is-within-a-specific-geographic-area-such-as-an-eez-mpa-or-rfmo)
> and [Terms of
> Use](https://globalfishingwatch.org/our-apis/documentation#terms-of-use)
> pages in the [GFW API
> documentation](https://globalfishingwatch.org/our-apis/documentation#introduction)
> for details on GFW data, API licenses, and rate limits.

The list of available regions for each type, and their `label` and `id`,
can be accessed with the
[`gfw_regions()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_regions.md)
function.

``` r

eez_regions <- gfw_regions(region_source = 'EEZ')
eez_regions
## # A tibble: 285 × 5
##    iso   label                          id GEONAME                      POL_TYPE
##    <chr> <chr>                       <dbl> <chr>                        <chr>   
##  1 ASM   American Samoa               8444 United States Exclusive Eco… 200NM   
##  2 SHN   Ascension                    8379 British Exclusive Economic … 200NM   
##  3 COK   Cook Islands                 8446 New Zealand Exclusive Econo… 200NM   
##  4 FLK   Falkland / Malvinas Islands  8389 Overlapping claim Falkland … Overlap…
##  5 PYF   French Polynesia             8440 French Exclusive Economic Z… 200NM   
##  6 PCN   Pitcairn                     8439 British Exclusive Economic … 200NM   
##  7 SHN   Saint Helena                 8380 British Exclusive Economic … 200NM   
##  8 WSM   Samoa                        8445 Samoan Exclusive Economic Z… 200NM   
##  9 TON   Tonga                        8448 Tongan Exclusive Economic Z… 200NM   
## 10 SHN   Tristan da Cunha             8382 British Exclusive Economic … 200NM   
## # ℹ 275 more rows
```

`gfwr` also includes the
[`gfw_region_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_region_id.md)
function to get the `label` and `id` for a specific region using the
`region` argument. For EEZs, `region` corresponds to the name or the
country or the ISO3 code. Note that, for some countries, the name will
return multiple regions. For RFMOs, `region` corresponds to the RFMO
abbreviation (e.g. `"ICCAT"`) and for MPAs it refers to the name of the
MPA.

To fetch the numeric code of the Senegal EEZ, let’s use
[`gfw_region_id()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_region_id.md)

``` r

# Use gfw_region_id function to get EEZ code for Senegal
senegal_eez_code <- gfw_region_id(region = "Senegal", region_source = "EEZ")
senegal_eez_code
## # A tibble: 2 × 5
##   iso3  label                                         id GEONAME        POL_TYPE
##   <chr> <chr>                                      <dbl> <chr>          <chr>   
## 1 NA    Joint regime area: Senegal / Guinea-Bissau 48964 Joint regime … Joint r…
## 2 SEN   Senegal                                     8371 Senegalese Ex… 200NM
```

The results show the EEZ and a Joint regime area. We will pick the EEZ
code, `8371`.

## Calling the function

The
[`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md)
function allows users to specify multiple criteria to customize the data
they download, including the date range, spatial and temporal
resolution, and grouping variables. See the documentation for
[`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md)
or the [GFW
APIs](https://globalfishingwatch.org/our-apis/documentation#report-url-parameters-for-both-post-and-get-requests)
for more info about these parameter options.

Spatial resolution can be LOW = 0.1 degree or HIGH = 0.01 degree,

The `Time Range` column will be expressed in the temporal units of the
temporal resolution selected. In this example, `MONTHLY` will create a
Time Range expressed in months: `YYYY-MM`

Explore other temporal resolution and how the results vary.

## Grouping variables

The outputs of
[`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md)
can be grouped by `FLAG`, `MMSI` or `VESSEL_ID`. This will create extra
grouping columns, and the number of vessel presence hours will be
expressed accordingly.

``` r

vp_senegal_flag <- gfw_ais_presence(spatial_resolution = "LOW",
                                    temporal_resolution = "MONTHLY",
                                    group_by = "FLAG",
                                    start_date = start_date,
                                    end_date = end_date,
                                    region_source = "EEZ",
                                    region = 8371)
vp_senegal_flag |> count(flag) |> arrange((desc(n)))
## # A tibble: 84 × 2
##    flag      n
##    <chr> <int>
##  1 MHL    2996
##  2 LBR    2963
##  3 PAN    2709
##  4 MLT    2162
##  5 SGP    1996
##  6 BHS    1764
##  7 HKG    1701
##  8 NOR    1348
##  9 ATG    1344
## 10 PRT    1322
## # ℹ 74 more rows
```

> **Note:** To get spatialized data, only `group_by = 'FLAG'` will work.
> `MMSI` and `VESSEL_ID` can be used only if
> `spatial_aggregation = TRUE` and will return regional summaries of
> active vessels in the area.

``` r

vp_senegal_VesselID <- gfw_ais_presence(spatial_resolution = "LOW",
                                    temporal_resolution = "MONTHLY",
                                    group_by = "VESSEL_ID",
                                    spatial_aggregation = TRUE,
                                    start_date = start_date,
                                    end_date = end_date,
                                    region_source = "EEZ",
                                    region = 8371)
vp_senegal_VesselID
## # A tibble: 4,848 × 15
##    `Time Range` `Vessel ID`              Flag  `Vessel Name` `Entry Timestamp`  
##    <chr>        <chr>                    <chr> <chr>         <dttm>             
##  1 2024-01      f8e3ef30f-f93b-949f-547… PAN   DREAM ORCHID  2024-01-23 11:00:00
##  2 2024-03      224f33edc-c936-e335-f3b… PRT   ANHOLT        2024-03-06 17:00:00
##  3 2024-03      0dbb6efd0-0490-1f24-dcc… MHL   DANK SILVER   2024-03-30 15:00:00
##  4 2024-01      3f733bbff-f3cc-abc9-65a… SEN   CASTLE TOWN   2024-01-01 08:00:00
##  5 2024-03      66304e17e-e06f-1d47-eca… LUX   BOURBON EVOL… 2024-02-29 00:00:00
##  6 2024-01      b4b6f1356-6786-a0f6-12d… PAN   7-WAVES       2024-01-03 08:00:00
##  7 2024-02      957142103-336a-ebe3-be4… HKG   MAPLE WISDOM  2024-02-13 08:00:00
##  8 2024-02      ad2360f10-0f0e-f66d-84e… CHN   FU YUAN YU 1… 2024-02-02 09:00:00
##  9 2024-02      f74d19f47-792b-ad7b-cd9… NLD   NUNALIK       2024-02-04 13:00:00
## 10 2024-02      b96155f8c-c2ce-bcc6-5ae… LBR   LEA I         2024-01-17 20:00:00
## # ℹ 4,838 more rows
## # ℹ 10 more variables: `Exit Timestamp` <dttm>, `Gear Type` <chr>,
## #   `Vessel Type` <chr>, MMSI <dbl>, IMO <dbl>, CallSign <chr>,
## #   `First Transmission Date` <dttm>, `Last Transmission Date` <dttm>,
## #   Speed <dbl>, `Vessel Presence Hours` <dbl>
```

The columns include Time Range, Vessel ID, Flag, Vessel Name, Entry
Timestamp, Exit Timestamp, Gear Type, Vessel Type, MMSI, IMO, CallSign,
First Transmission Date, Last Transmission Date, Speed, Vessel Presence
Hours and the geartype and vessel type information from GFW’s vessel
classification model.

``` r

vp_senegal_VesselID |> count(`Gear Type`, sort = TRUE)
## # A tibble: 18 × 2
##    `Gear Type`             n
##    <chr>               <int>
##  1 CARGO                2615
##  2 TANKER               1171
##  3 TRAWLERS              316
##  4 OTHER_NON_FISHING     221
##  5 INSUFFICIENT_DATA     194
##  6 CARRIER               109
##  7 PASSENGER              93
##  8 FISHING                37
##  9 TUNA_PURSE_SEINES      32
## 10 DRIFTING_LONGLINES     15
## 11 CARGO_OR_TANKER        12
## 12 BUNKER                 11
## 13 SEISMIC_VESSEL          8
## 14 DREDGE_NON_FISHING      6
## 15 GEAR                    5
## 16 FIXED_GEAR              1
## 17 PURSE_SEINE_SUPPORT     1
## 18 SET_LONGLINES           1
```

## Mapping vessel presence with ggplot2

Before mapping let’s define a theme using `ggplot2`

``` r

# Map theme with dark background
map_theme <- ggplot2::theme_minimal() + 
  ggplot2::theme(
    panel.border = element_blank(), 
    legend.position = "bottom", legend.box = "vertical", 
    legend.key.height = unit(3, "mm"), 
    legend.key.width = unit(15, "mm"),
    legend.text = element_text(color = "#848b9b", size = 8), 
    legend.title = element_text(face = "bold", color = "#363c4c", size = 8, hjust = 0.5), 
    plot.title = element_text(face = "bold", color = "#363c4c", size = 10), 
    plot.subtitle = element_text(color = "#363c4c", size = 10), 
    axis.title = element_blank(), 
    axis.text = element_text(color = "#848b9b", size = 8)
    )

map_speed_light <- viridis::turbo(3, begin = 0.5)
```

And let’s map the original vessel presence dataset for January-March
2024. To get spatialized data, we need to `group_by = 'FLAG'`.

``` r


vp_senegal <- gfw_ais_presence(spatial_resolution = "LOW",
                               temporal_resolution = "MONTHLY",
                               group_by = "FLAG",
                               start_date = start_date,
                               end_date = end_date,
                               region_source = "EEZ",
                               region = 8371)
```

We can use `ggplot2` and `geom_tile` to plot the data.

``` r

vp_senegal |> 
  group_by(Lat, Lon) |> 
  summarize(`Total Presence Hours` = sum(`Vessel Presence Hours`)) |> 
  ggplot() +
  geom_tile(aes(x = Lon,
                y = Lat,
                fill = `Total Presence Hours`)) +
  geom_sf(data = ne_countries(returnclass = "sf", scale = "medium")) +
  coord_sf(xlim = c(min(vp_senegal$Lon), max(vp_senegal$Lon)),
           ylim = c(min(vp_senegal$Lat), max(vp_senegal$Lat))) +
  scale_fill_gradientn(
    transform = 'log10',
    colors = map_speed_light, 
    na.value = NA,
    labels = scales::comma) +
  labs(title = "Vessel Presence hours in the Senegalese EEZ",
       subtitle = glue("{start_date} to {end_date}"),
       fill = "Vessel presence hours (log)") +
  map_theme
## `summarise()` has regrouped the output.
## ℹ Summaries were computed grouped by Lat and Lon.
## ℹ Output is grouped by Lat.
## ℹ Use `summarise(.groups = "drop_last")` to silence this message.
## ℹ Use `summarise(.by = c(Lat, Lon))` for per-operation grouping
##   (`?dplyr::dplyr_by`) instead.
```

![A map of Vessel Presence in the Senegalese EEZ. The scale is
logarithmic](gfw_vessel_presence_files/figure-html/sen_plot-1.png)

## Using the speed filter

`gfw_ais_vessel_presence()` supports filtering the vessels by speed
range (in knots) in the following categories :

- \<2 – Less than 2 knots
- 2-4 – 2 to 4 knots
- 4-6 – 4 to 6 knots
- 6-10 – 6 to 10 knots
- 10-15 – 10 to 15 knots
- 15-25 – 15 to 25 knots
- \>25 – Greater than 25 knots

The filter syntax is adding the category: `filter_by = "speed = '<2'"`

Using the filter will subset the activity raster to the activity that
happened in the speed range:

``` r

eez_vessel_presence_speed <- gfw_ais_presence(
  spatial_resolution = "LOW",
  temporal_resolution = "MONTHLY",
  group_by = "FLAG",
  filter_by = "speed = '6-10'",
  start_date = start_date,
  end_date = end_date,
  region = 8371,
  region_source = "EEZ"
  )
eez_vessel_presence_speed
## # A tibble: 10,351 × 6
##      Lat   Lon `Time Range` flag  `Vessel IDs` `Vessel Presence Hours`
##    <dbl> <dbl> <chr>        <chr>        <dbl>                   <dbl>
##  1  15   -17.8 2024-03      PRT              1                       1
##  2  12.4 -18.2 2024-01      MHL              1                       1
##  3  15.9 -17.8 2024-03      NOR              1                       1
##  4  12.1 -17.5 2024-02      GIB              1                       1
##  5  15.8 -17.8 2024-02      HKG              1                       2
##  6  12.3 -18.1 2024-02      CHN              1                       1
##  7  14.1 -19.5 2024-02      LBR              2                       2
##  8  15.2 -17.4 2024-03      NOR              2                       3
##  9  15.1 -17.9 2024-03      NOR              1                       1
## 10  15.6 -17   2024-02      SGP              2                       3
## # ℹ 10,341 more rows
```

> *Note:* The output won’t have an indication of the speed filter that
> was used, so a recommendation is to add a column `speed` to the output
> before merging with other speed bins. This is also a reason why using
> logical clauses like
> `filter_by = "speed = '6-10' AND speed = '10-15'"` is not very useful
> if you want to be able to keep the bins apart.

The speed filter will be a subset of the overall vessel presence

![Above, a map Vessel Presence in the Senegalese EEZ. Below, the same
map but only for vessels present and transiting at 6-10 knots average
speed. The scale is
logarithmic](gfw_vessel_presence_files/figure-html/unnamed-chunk-1-1.png)![Above,
a map Vessel Presence in the Senegalese EEZ. Below, the same map but
only for vessels present and transiting at 6-10 knots average speed. The
scale is
logarithmic](gfw_vessel_presence_files/figure-html/unnamed-chunk-1-2.png)

### Retrieving multiple speed classes

To retrieve data binned in multiple (or all) speed classes, we can loop
across the desired speed categories. Let’s make another example in the
Mexico EEZ.

``` r

id <- gfw_region_id("Mexico") |> 
  filter(POL_TYPE == "200NM") |> 
  dplyr::pull(id)
speed_categories <- c("<2",
                      "2-4",
                      "4-6",
                      "6-10",
                      "10-15",
                      "15-25",
                      ">25")

# we create the filters for each
sp <- paste0("speed = '" , speed_categories, "'")

vp_all_speeds <- purrr::map(sp,
                           ~gfw_ais_presence(
                             spatial_resolution = "LOW",
                             temporal_resolution = "MONTHLY",
                             group_by = "FLAG",
                             filter_by = .x,
                             start_date = start_date,
                             end_date = end_date,
                             region = id, 
                             region_source = "EEZ"))
# adding a speed column to help aggregate the data
vp_all_speeds <- purrr::map2(vp_all_speeds,
                             speed_categories, 
                             ~mutate(.x, speed = .y)) |>
  bind_rows()

# reorganizing factor levels 
vp_all_speeds <- vp_all_speeds |>
  mutate(speed = as.factor(speed)) |> 
  mutate(speed = forcats::fct_relevel(speed, c("<2",
                                               "2-4",
                                               "4-6",
                                               "6-10",
                                               "10-15",
                                               "15-25",
                                               ">25")))
  
vp_all_speeds |>   
ggplot() +
  geom_tile(aes(x = Lon,
                y = Lat,
                fill = `Vessel Presence Hours`)) +
  geom_sf(data = ne_countries(returnclass = "sf", scale = "medium")) +
  coord_sf(xlim = c(min(vp_all_speeds$Lon),
                    max(vp_all_speeds$Lon)),
           ylim = c(min(vp_all_speeds$Lat),
                    max(vp_all_speeds$Lat))) +
  scale_fill_gradientn(
    transform = 'log10',
    colors = map_speed_light, 
    na.value = NA,
    labels = scales::comma) +
  facet_wrap(~speed) +
  labs(title = "Vessel Presence hours by speed categories",
       subtitle = glue("{start_date} to {end_date}"),
       fill = "Presence hours (log10)") +
  map_theme
```

![](gfw_vessel_presence_files/figure-html/advanced_gfw_speed-1.png)

### Bivariate plots of speed and vessel presence hours

Vessel presence and speed may be better visualized using a bivariate
plot, to distinguish areas with different levels of vessel density from
areas where vessels transit at high or low speeds.

``` r

vp_all_speeds <- vp_all_speeds |> 
  mutate(speed_nb = case_when(
    speed == "<2" ~ 2, 
    speed == "2-4" ~ 4, 
    speed == "4-6" ~ 6, 
    speed == "6-10" ~ 10, 
    speed == "10-15" ~ 15, 
    speed == "15-25" ~ 25, 
    speed == ">25" ~ 50))

biscale_speeds <- vp_all_speeds |> 
  group_by(Lat, Lon, speed_nb) |> 
  summarize(vessel_presence_hours = sum(`Vessel Presence Hours`)) |>
  biscale::bi_class(x = vessel_presence_hours, 
                    y = speed_nb, style = "quantile")

speed_map <- biscale_speeds |> 
ggplot() +
  geom_tile(aes(x = Lon,
                y = Lat,
                fill = bi_class)) +
  geom_sf(data = ne_countries(returnclass = "sf", scale = "medium")) +
  coord_sf(xlim = c(min(biscale_speeds$Lon), 
                    max(biscale_speeds$Lon)),
           ylim = c(min(biscale_speeds$Lat),
                    max(biscale_speeds$Lat))) +
  bi_scale_fill(pal = "DkBlue2") + 
  theme_minimal() +
  theme(legend.position = "none")
  p_legend <- bi_legend(pal = "DkBlue2",
                        xlab = "Presence hours",
                        ylab = "Speed",
                        dim = 3,
                        size = 12)
p_combo <- (speed_map + p_legend) 
p_combo
```

![](gfw_vessel_presence_files/figure-html/bivariate-1.png)
