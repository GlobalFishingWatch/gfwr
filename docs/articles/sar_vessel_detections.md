# Introduction to SAR vessel detections

``` r

library(gfwr)
```

``` r

library(dplyr)
library(ggplot2)
```

Function
[`gfw_sar_vessel_detections()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_sar_vessel_detections.md)
allows users to access Global Fishing Watch’s dataset containing vessels
detections using **Sentinel-1 Synthetic Aperture Radar (SAR)**,
initially published in [Paolo *et al.*
2024](https://doi.org/10.1038/s41586-023-06825-8).

> **Note:** See the
> [Datasets](https://globalfishingwatch.org/our-apis/documentation#api-dataset),
> [SAR Vessel Detections Data
> Caveats](https://globalfishingwatch.org/our-apis/documentation#sar-vessel-detections-data-caveats),
> and [Terms of
> Use](https://globalfishingwatch.org/our-apis/documentation#terms-of-use)
> pages in the [GFW API
> documentation](https://globalfishingwatch.org/our-apis/documentation#introduction)
> for details on GFW data, API licenses, and rate limits.

This dataset is available publicly in Global Fishing Watch platforms,
including our map, APIs, and R and python packages.

[`gfw_sar_vessel_detections()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_sar_vessel_detections.md)
has the same general structure of functions
[`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md)
and
[`gfw_ais_fishing_hours()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_fishing_hours.md),
with arguments for spatial and temporal resolution, start and end dates,
region options, and options for grouping and filtering the results.

For more details about the usage of these parameters, please refer to
the help menus in the function and to the [vessel
presence](https://globalfishingwatch.github.io/gfwr/articles/vessel-presence.html)
and [fishing
activity](https://globalfishingwatch.github.io/gfwr/articles/fishing_activity_maps.html)
vignettes.

``` r

gfw_sar_vessel_detections(spatial_resolution = NULL,
                          temporal_resolution = NULL,
                          start_date = NULL,
                          end_date = NULL,
                          region_source = NULL,
                          region = NULL,
                          group_by = NULL,
                          filter_by = NULL,
                          key = gfw_auth(),
                          print_request = FALSE)
```

## SAR and AIS matching

A key characteristic of the SAR vessel detections dataset is that SAR
vessel detections go through a **matching process** with AIS
transmissions. For details about the matching process, please refer to
[Paolo *et al.* 2024](https://doi.org/10.1038/s41586-023-06825-8).

Matched detections have therefore vessel identity information and other
characteristics available in Global Fishing Watch AIS pipelines.

Unmatched detections can happen for several reasons, including that:

- Not all vessels are required to use AIS devices, as regulations vary
  by country, vessel size, and activity.

- There are large “blind spots” along coastal waters, arising from
  restrictions to access AIS data by satellites, or from **poor
  reception** due to high vessel density and low-quality AIS devices.

- Vessels can turn off their AIS transponders or manipulate the
  locations they broadcast, operating “in the dark”, often against
  regulations. Not every vessel that turns off its transponder is
  necessarily engaging in suspicious or illicit activities, but the
  contrary tends to be true.

## Basic usage

A simple call, with no `group_by` or `filter_by` options will return a
simple `tibble` object with the number of `vesselIDs` detected and the
number of detections by pixel, at the requested resolution.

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

Let’s request the monthly detections in the Brazil EEZ for 2023.

``` r

id <- gfw_region_id(region = "Brazil", region_source = "EEZ") |> 
  # to select only the ids corresponding to EEZs
  filter(POL_TYPE == "200NM") |> 
  dplyr::pull(id)

(brazil_sar <- gfw_sar_vessel_detections(spatial_resolution = "LOW",
                                         temporal_resolution = "MONTHLY",
                                         start_date = "2023-01-01",
                                         end_date = "2024-01-01",
                                         region_source = "EEZ",
                                         region = id))
#> # A tibble: 11,522 × 5
#>      Lat   Lon `Time Range` `Vessel IDs` Detections
#>    <dbl> <dbl> <chr>               <dbl>      <dbl>
#>  1  -4.2 -36   2023-03                 1          1
#>  2  -9.2 -34.6 2023-01                 1          1
#>  3 -25.4 -45.9 2023-08                 1          1
#>  4 -32.5 -51.9 2023-11                 1          1
#>  5 -33.5 -52.1 2023-05                 1          1
#>  6   1.4 -48.2 2023-04                 1          1
#>  7 -10.1 -35.4 2023-02                 1          1
#>  8  -8.4 -34.8 2023-09                 1          1
#>  9  -6.6 -34.7 2023-10                 1          1
#> 10 -20.4 -39.9 2023-04                 1          1
#> # ℹ 11,512 more rows
```

### `group_by`

[`gfw_sar_vessel_detections()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_sar_vessel_detections.md)
has the same `group_by` options than
[`gfw_ais_presence()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_presence.md)
and
[`gfw_ais_fishing_hours()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_ais_fishing_hours.md):
`FLAG`, `GEARTYPE`, `FLAGANDGEARTYPE`, `MMSI` and `VESSEL_ID`.

Like in these other functions, `group_by = "VESSEL_ID"` returns all
available identity fields.

However,
[`gfw_sar_vessel_detections()`](https://globalfishingwatch.github.io/gfwr/reference/gfw_sar_vessel_detections.md)
results can contain `NA` values corresponding to unmatched detections.

Let’s repeat the request, this time grouping by MMSI:

``` r

(sar_by_mmsi <- gfw_sar_vessel_detections(spatial_resolution = "LOW",
                                          temporal_resolution = "MONTHLY",
                                          group_by = "MMSI",
                                          spatial_aggregation = TRUE,
                                          start_date = "2023-01-01",
                                          end_date = "2024-01-01",
                                          region_source = "EEZ",
                                          region = id))
#> # A tibble: 13,025 × 5
#>    `Time Range`      mmsi `Entry Timestamp`   `Exit Timestamp`    Detections
#>    <chr>            <dbl> <dttm>              <dttm>                   <dbl>
#>  1 2023-08      563150900 2023-02-12 08:31:56 2023-11-03 08:32:05          1
#>  2 2023-09      477528900 2023-08-25 08:09:09 2023-09-16 08:31:38          2
#>  3 2023-12      710024870 2023-12-09 08:32:29 2023-12-09 08:32:29          1
#>  4 2023-03      710004633 2023-03-01 08:40:15 2023-11-29 08:10:01          1
#>  5 2023-10      636093133 2023-10-30 08:57:54 2023-10-30 08:57:54          1
#>  6 2023-06      710004861 2023-04-27 08:14:32 2023-11-29 08:14:11          1
#>  7 2023-11      477392400 2023-02-24 08:31:29 2023-11-15 08:32:05          2
#>  8 2023-07      636018546 2023-02-08 21:17:36 2023-11-11 21:17:45          3
#>  9 2023-08      229449000 2023-02-08 21:17:36 2023-09-16 08:31:38          1
#> 10 2023-07      992631326 2023-07-30 08:32:03 2023-09-09 08:41:13          1
#> # ℹ 13,015 more rows
```

In this example in the Brazilian EEZ, roughly a fifth of the detections
were unmatched to AIS.

``` r

sar_by_mmsi |> dplyr::count(is.na(mmsi))
#> # A tibble: 2 × 2
#>   `is.na(mmsi)`     n
#>   <lgl>         <int>
#> 1 FALSE         13013
#> 2 TRUE             12
```

### `filter_by`

To filter only by matched or unmatched detections, the function allows
for options `"matched='true'"` and `"matched='false'"` in the
`filter_by` options:

> **Note:** When filters are applied, the API does not return any field
> indicating this, so we recommend adding a column to identify the
> datasets. Another option is to use `NA` values in the columns as
> indicators of unmatched detections.

Let’s fetch matched and unmatch detections, create a `matched` column
and bind the two tables to map matched and unmatched detections in the
region:

``` r

# matched ddetections 
matched_sar <- gfw_sar_vessel_detections(spatial_resolution = "LOW", 
                          temporal_resolution = "MONTHLY",
                          start_date = "2023-01-01",
                          end_date = "2024-01-01",
                          region_source = "EEZ", 
                          region = id, 
                          filter_by = "matched='true'"
                          ) |> 
  mutate(matched = "Matched")

matched_sar
#> # A tibble: 8,073 × 6
#>      Lat   Lon `Time Range` `Vessel IDs` Detections matched
#>    <dbl> <dbl> <chr>               <dbl>      <dbl> <chr>  
#>  1  -4.2 -36   2023-03                 1          1 Matched
#>  2  -9.2 -34.6 2023-01                 1          1 Matched
#>  3 -25.4 -45.9 2023-08                 1          1 Matched
#>  4 -33.5 -52.1 2023-05                 1          1 Matched
#>  5   1.4 -48.2 2023-04                 1          1 Matched
#>  6 -10.1 -35.4 2023-02                 1          1 Matched
#>  7  -6.6 -34.7 2023-10                 1          1 Matched
#>  8 -20.4 -39.9 2023-04                 1          1 Matched
#>  9 -15.4 -37   2023-03                 1          1 Matched
#> 10 -21.8 -40.3 2023-04                 1          1 Matched
#> # ℹ 8,063 more rows

# unmatched ddetections 

unmatched_sar <- gfw_sar_vessel_detections(spatial_resolution = "LOW",
                                           temporal_resolution = "MONTHLY",
                                           start_date = "2023-01-01",
                                           end_date = "2024-01-01",
                                           region_source = "EEZ",
                                           region = id,
                                           filter_by = "matched='false'") |>
  mutate(matched = "Unmatched")

# bind rows: 
(all_sar_detections <- dplyr::bind_rows(matched_sar, unmatched_sar))
#> # A tibble: 12,544 × 6
#>      Lat   Lon `Time Range` `Vessel IDs` Detections matched
#>    <dbl> <dbl> <chr>               <dbl>      <dbl> <chr>  
#>  1  -4.2 -36   2023-03                 1          1 Matched
#>  2  -9.2 -34.6 2023-01                 1          1 Matched
#>  3 -25.4 -45.9 2023-08                 1          1 Matched
#>  4 -33.5 -52.1 2023-05                 1          1 Matched
#>  5   1.4 -48.2 2023-04                 1          1 Matched
#>  6 -10.1 -35.4 2023-02                 1          1 Matched
#>  7  -6.6 -34.7 2023-10                 1          1 Matched
#>  8 -20.4 -39.9 2023-04                 1          1 Matched
#>  9 -15.4 -37   2023-03                 1          1 Matched
#> 10 -21.8 -40.3 2023-04                 1          1 Matched
#> # ℹ 12,534 more rows
```

Let’s plot the resulting dataset:

``` r

sar_effort_light <- rev(c("#ff4573", "#7b2e8d", "#093b76", "lightblue"))

all_sar_detections |>
   group_by(Lat, Lon, matched) |>
   summarize(detections = sum(Detections, na.rm = T)) |>
   ggplot() +
   geom_tile(aes(x = Lon, y = Lat, fill = detections)) +
   geom_sf(data = rnaturalearth::ne_countries(returnclass = "sf", scale = "medium")) +
   coord_sf(xlim = c(min(all_sar_detections$Lon), max(all_sar_detections$Lon)),
            ylim = c(min(all_sar_detections$Lat), max(all_sar_detections$Lat))) +
   scale_fill_gradientn(
      trans = "log10",
      colors = sar_effort_light,
      na.value = "lightblue",
      labels = scales::label_comma()
   ) +
   labs(title = "",
        subtitle = "",
        fill = "SAR Detections") +
   theme(
      panel.background = element_rect(fill = "aliceblue"),
      axis.text.x = element_text(angle = 90),
      plot.background = element_rect(fill = "white")
   ) + 
  facet_grid(~matched) + 
  theme_minimal()
#> `summarise()` has regrouped the output.
#> ℹ Summaries were computed grouped by Lat, Lon, and matched.
#> ℹ Output is grouped by Lat and Lon.
#> ℹ Use `summarise(.groups = "drop_last")` to silence this message.
#> ℹ Use `summarise(.by = c(Lat, Lon, matched))` for per-operation grouping
#>   (`?dplyr::dplyr_by`) instead.
```

![](sar_vessel_detections_files/figure-html/unnamed-chunk-2-1.png)

## References

Paolo, F., Kroodsma, D., Raynor, J., Hochberg, T., Davis, P., Cleary,
J., Marsaglia, L., Orofino, S., Thomas, C., Halpin, P., 2024. *Satellite
mapping reveals extensive industrial activity at sea.* Nature 625,
85–91. <https://doi.org/10.1038/s41586-023-06825-8>
