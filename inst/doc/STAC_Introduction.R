## ----include = FALSE----------------------------------------------------------
knitr::opts_chunk$set(
  collapse = TRUE,
  comment = "#>",
  message = FALSE,
  warning = FALSE
)
library(dataRetrieval)
library(duckdb)
library(dplyr)

## ----continous, eval=FALSE----------------------------------------------------
# library(dataRetrieval)
# 
# system.time({
#   df <- read_waterdata_continuous_bulk(
#     monitoring_location_id = "USGS-0208458892"
# )
# })
# #> user  system elapsed
# #> 4.21    0.69    6.74
# 
# nrow(df)
# #> [1] 3104851

## ----showError, eval=FALSE----------------------------------------------------
# dane_data <- read_waterdata_continuous_bulk(
#     state_name = "Wisconsin"
# )

## ----showAnotherError, eval=FALSE---------------------------------------------
# wisconsin_data <- read_waterdata_continuous_bulk(
#     state_name = "Wisconsin",
#     county_name = "Dane County",
#     parameter_code = "00060",
#     site_type = "Stream",
#     site_limits = 300
# )
# 

## ----hucDaily, eval=FALSE-----------------------------------------------------
# df_huc <- read_waterdata_daily_bulk(
#     hydrologic_unit_code = "07090002",
#     parameter_code = "00060"
# )
# nrow(df_huc)

## ----OGCfill, eval=FALSE------------------------------------------------------
# df <- read_waterdata_continuous_bulk(
#   monitoring_location_id = "USGS-01435000",
#   parameter_code = "00060")
# 
# latest_modified <- max(df$last_modified)
# latest_modified
# #> [1] "2026-12-01 05:27:17 UTC"
# 
# df_new <- read_waterdata_continuous(
#   monitoring_location_id = "USGS-01435000",
#   parameter_code = "00060",
#   # get everything modified after "latest_modified"
#   # here we do that by adding a second and
#   # leaving the second entry open-ended (NA):
#   last_modified = c(latest_modified + 1, NA)
# )
# 
# range(df_new$time)
# #> [1] "2026-12-01 05:30:00 UTC" "2026-12-01 18:15:00 UTC"
# 
# df_all <- df |>
#   dplyr::bind_rows(df_new)
# 
# range(df_all$time)
# #> [1] "1987-04-01 05:15:00 UTC" "2026-12-01 18:15:00 UTC"

## ----search1, eval=FALSE------------------------------------------------------
# features_county <- search_stac(
#     county_name = "Dane County",
#     state_name = "Wisconsin",
#     site_type = "Stream",
#     collections = "daily"
# )

## ----search2, eval=FALSE------------------------------------------------------
# just_ortho <- read_waterdata_combined_meta(
#     county_name = "Dane County",
#     state_name = "Wisconsin",
#     site_type = "Stream",
#     data_type = "Daily values",
#     parameter_code = "00671"
# )
# 
# ortho_stac <- search_stac(
#   monitoring_location_id = unique(just_ortho$monitoring_location_id),
#   collections = "daily"
# )
# 

## ----openCon, eval=FALSE------------------------------------------------------
# con_1 <- initial_connection()
# 
# data_tbl <- open_stac_parquet(features = features_county,
#                       con = con_1)
# 

## ----lazytibble, eval=FALSE---------------------------------------------------
# data_tbl

## ----lazytibble2, eval=FALSE--------------------------------------------------
# data_tbl |>
#   dplyr::summarise(
#     min_date = min(time, na.rm = TRUE),
#     mean_val = mean(as.numeric(value), na.rm = TRUE),
#     count = dplyr::n(),
#     .by = c(monitoring_location_id, parameter_code)
#   )
# 

## ----nonlazy, eval=FALSE------------------------------------------------------
# data_summary <- data_tbl |>
#   dplyr::summarise(
#     min_date = min(time, na.rm = TRUE),
#     mean_val = mean(as.numeric(value), na.rm = TRUE),
#     count = dplyr::n(),
#     .by = c(monitoring_location_id, parameter_code)
#   ) |>
#   dplyr::collect()

## ----getsub, eval=FALSE-------------------------------------------------------
# df_subset <- data_tbl |>
#   dplyr::filter(
#     monitoring_location_id %in% c("USGS-05427945",
#                                   "USGS-05406483")
#   ) |>
#   dplyr::collect()
# 

## ----loadall, eval=FALSE------------------------------------------------------
# df <- data_tbl |> dplyr::collect()
# 

## ----close, eval=FALSE--------------------------------------------------------
# DBI::dbDisconnect(con_1)

## ----nyc_download, eval=FALSE-------------------------------------------------
# features_nyc <- search_stac(
#     county_name = c("New York County",
#                     "Kings County",
#                     "Queens County",
#                     "Bronx County",
#                     "Richmond County"),
#     state_name = "New York",
#     collections = "continuous"
# )
# 
# dir.create("nyc", showWarnings = FALSE)
# 
# download_path <- download_stac(
#   features = features_nyc,
#   file_directory = "nyc",
#   output_returned = "directory",
#   download_structure = "hive"
# )
# 
# download_path
# #> "nyc/continuous"

## ----nyc_download_flat, eval=FALSE--------------------------------------------
# dir.create("nyc_collection", showWarnings = FALSE)
# 
# download_path_flat <- download_stac(
#   features = features_nyc,
#   file_directory = "nyc_collection",
#   output_returned = "directory",
#   download_structure = "collection_folder"
# )
# 
# download_path_flat
# #> "nyc_collection/continuous"

## ----nyc_files_flat, eval=FALSE-----------------------------------------------
# files_flat <- download_stac(
#   features = features_nyc,
#   file_directory = "nyc_collection",
#   output_returned = "files",
#   download_structure = "collection_folder",
#   showWarnings = FALSE
# )
# 
# head(files_flat, 3)
# #> [1] "nyc_collection/continuous/historical_USGS-01302020.parquet"
# #> [2] "nyc_collection/continuous/historical_USGS-01372043.parquet"
# #> [3] "nyc_collection/continuous/current_USGS-01372043.parquet"

## ----nyc_open_flat, eval=FALSE------------------------------------------------
# con_flat <- initial_connection()
# 
# nyc_flat_tbl <- open_stac_parquet(
#   features = download_path_flat,
#   con = con_flat
# )
# 
# DBI::dbDisconnect(con_flat)

## ----openLocal, eval=FALSE----------------------------------------------------
# con_nyc <- initial_connection()
# 
# nyc_tbl <- open_stac_parquet(
#   features = download_path,
#   con = con_nyc
# )
# 
# nyc_tbl

## ----openLocalQuery, eval=FALSE-----------------------------------------------
# nyc_summary <- nyc_tbl |>
#   dplyr::filter(
#     monitoring_location_id == "USGS-01302020",
#     parameter_code == "00060"
#   ) |>
#   dplyr::mutate(value = as.numeric(value)) |>
#   dplyr::summarise(
#     min_val = min(value, na.rm = TRUE),
#     mean_val = mean(value, na.rm = TRUE),
#     max_val = max(value, na.rm = TRUE),
#     count = dplyr::n()
#   ) |>
#   dplyr::collect()

## ----openLocalCollect, eval=FALSE---------------------------------------------
# df_site <- nyc_tbl |>
#   dplyr::filter(
#     monitoring_location_id == "USGS-01302020",
#     parameter_code == "00060"
#   ) |>
#   dplyr::collect()

## ----closeLocal, eval=FALSE---------------------------------------------------
# DBI::dbDisconnect(con_nyc)

## ----twoCollections, eval=FALSE-----------------------------------------------
# features_county <- search_stac(
#     county_name = "Dane County",
#     state_name = "Wisconsin",
#     site_type = "Stream",
#     collections = c("daily", "continuous")
# )
# 
# dir.create("Dane", showWarnings = FALSE)
# 
# partition_output <- download_stac(features = features_county,
#                                   file_directory = "Dane",
#                                   output_returned = "directory")
# 
# partition_output
# #> "Dane/continuous" "Dane/daily"
# 
# con_dane <- initial_connection()
# 
# dane_tbl <- open_stac_parquet(
#   features = "Dane/daily", #or partition_output[2]
#   con = con_dane
# )
# 
# dane_tbl
# 
# DBI::dbDisconnect(con_dane)

## ----sqlCon, eval=FALSE-------------------------------------------------------
# con_sql <- initial_connection()
# 
# # Count the rows in the downloaded files:
# DBI::dbGetQuery(
#   con_sql,
#   "SELECT COUNT(*) AS n_rows
#    FROM read_parquet('nyc/continuous/**/*.parquet')"
# )

## ----sqlSummary, eval=FALSE---------------------------------------------------
# sql_summary <- DBI::dbGetQuery(
#   con_sql,
#   "SELECT
#      monitoring_location_id,
#      parameter_code,
#      MIN(time) AS start_time,
#      MAX(time) AS end_time,
#      COUNT(*) AS n_obs,
#      AVG(TRY_CAST(value AS DOUBLE)) AS mean_val
#    FROM read_parquet('nyc/continuous/**/*.parquet')
#    GROUP BY monitoring_location_id, parameter_code
#    ORDER BY monitoring_location_id, parameter_code"
# )
# head(sql_summary, 3)

## ----sqlParams, eval=FALSE----------------------------------------------------
# df_site <- DBI::dbGetQuery(
#   con_sql,
#   "SELECT *
#    FROM read_parquet('nyc/continuous/**/*.parquet')
#    WHERE monitoring_location_id = ?
#      AND parameter_code = ?",
#   params = list("USGS-01302020", "00060")
# )
# head(df_site, 3)

## ----sqlView, eval=FALSE------------------------------------------------------
# DBI::dbExecute(
#   con_sql,
#   "CREATE OR REPLACE VIEW nyc_continuous AS
#    SELECT * FROM read_parquet('nyc/continuous/**/*.parquet')"
# )
# 
# DBI::dbGetQuery(
#   con_sql,
#   "SELECT parameter_code, COUNT(*) AS n_obs
#    FROM nyc_continuous
#    GROUP BY parameter_code
#    ORDER BY n_obs DESC"
# )

## ----sqlClose, eval=FALSE-----------------------------------------------------
# DBI::dbDisconnect(con_sql)

## ----arrow, eval=FALSE--------------------------------------------------------
# library(arrow)
# library(dplyr)
# 
# # Point to the collection folder inside the download directory:
# nyc_ds <- open_dataset(
#   "nyc/continuous",
#   format = "parquet",
#   partitioning = hive_partition(monitoring_location_id = large_utf8())
# )
# 
# nyc_ds

## ----arrowQuery, eval=FALSE---------------------------------------------------
# nyc_summary <- nyc_ds |>
#   dplyr::mutate(value = as.numeric(value)) |>
#   dplyr::summarise(
#     min_val = min(value, na.rm = TRUE),
#     mean_val = mean(value, na.rm = TRUE),
#     max_val = max(value, na.rm = TRUE),
#     count = dplyr::n(),
#     .by = c(monitoring_location_id, parameter_code)
#   ) |>
#   dplyr::collect()

## ----arrowCollect, eval=FALSE-------------------------------------------------
# df_site <- nyc_ds |>
#   dplyr::filter(
#     monitoring_location_id == "USGS-01302020",
#     parameter_code == "00060"
#   ) |>
#   dplyr::collect()

## ----understandOutput, eval=FALSE---------------------------------------------
# features_county <- search_stac(
#     county_name = "Dane County",
#     state_name = "Wisconsin",
#     site_type = "Stream",
#     collections = "daily"
# )
# 
# dir.create("Dane", showWarnings = FALSE)
# 
# partition_output <- download_stac(features = features_county,
#                                   file_directory = "Dane",
#                                   output_returned = "directory")
# 
# partition_output
# #> "Dane/daily"
# 
# files_output <- download_stac(features = features_county,
#                               file_directory = "Dane",
#                               output_returned = "files")
# 
# files_output
# #> [1] "Dane/daily/monitoring_location_id=USGS-05406497/data.parquet"
# #> [2] "Dane/daily/monitoring_location_id=USGS-05406476/data.parquet"
# #> [3] "Dane/daily/monitoring_location_id=USGS-05406483/data.parquet"
# #> ....etc....
# 

## ----moreData, eval=FALSE-----------------------------------------------------
# monitoring_location_id <- c("USGS-01435000", "USGS-05406360")
# 
# features <- search_stac(
#     monitoring_location_id = monitoring_location_id,
#     collections = c("daily"))
# 
# dir.create("specific_sites", showWarnings = FALSE)
# 
# local_path <- download_stac(
#   features = features,
#   file_directory = "specific_sites",
#   output_returned = "directory")
# 
# more_features <- search_stac(
#     monitoring_location_id = c("USGS-05429120", "USGS-05406457"),
#     collections = c("daily"))
# 
# more_local_path <- download_stac(
#   features = more_features,
#   file_directory = "specific_sites",
#   output_returned = "directory")
# 
# local_path
# #> [1] "specific_sites/daily"
# more_local_path
# #> [1] "specific_sites/daily"
# 
# con <- initial_connection()
# 
# site_tbl <- open_stac_parquet(
#   features = more_local_path,
#   con = con
# )
# 
# # So even though we input `more_local_path`,
# # we see all 4 sites from both `local_path` and `more_local_path`
# site_tbl |> dplyr::pull(monitoring_location_id) |> unique()
# #> [1] "USGS-01435000" "USGS-05406360" "USGS-05406457" "USGS-05429120"
# 
# DBI::dbDisconnect(con)
# 
# 

## ----targetsTwo, eval=FALSE---------------------------------------------------
# 
# monitoring_location_id <- c("USGS-01435000", "USGS-05406360")
# 
# features <- search_stac(
#     monitoring_location_id = monitoring_location_id,
#     collections = c("daily"))
# 
# dir.create("specific_sites_2", showWarnings = FALSE)
# 
# local_path <- download_stac(
#   features = features,
#   file_directory = "specific_sites_2",
#   output_returned = "files")
# 
# more_features <- search_stac(
#     monitoring_location_id = c("USGS-05429120", "USGS-05406457"),
#     collections = c("daily"))
# 
# more_local_path <- download_stac(
#   features = more_features,
#   file_directory = "specific_sites_2",
#   output_returned = "files")
# 
# local_path
# #> [1] "specific_sites_2/daily/monitoring_location_id=USGS-05406360/data.parquet"
# #> [2] "specific_sites_2/daily/monitoring_location_id=USGS-01435000/data.parquet"
# more_local_path
# #> [1] "specific_sites_2/daily/monitoring_location_id=USGS-05406457/data.parquet"
# #> [2] "specific_sites_2/daily/monitoring_location_id=USGS-05429120/data.parquet"
# 
# con <- initial_connection()
# 
# site_tbl <- open_stac_parquet(
#   features = more_local_path,
#   con = con
# )
# 
# # Now since we used the "targets" output, using `more_local_path`
# # only gives us the sites that were requested in `more_features`
# site_tbl |> dplyr::pull(monitoring_location_id) |> unique()
# #> [1] "USGS-05406457" "USGS-05429120"
# 
# DBI::dbDisconnect(con)
# 

## ----updateCurrent, eval=FALSE------------------------------------------------
# features_nyc <- search_stac(
#     county_name = c("New York County",
#                     "Kings County",
#                     "Queens County",
#                     "Bronx County",
#                     "Richmond County"),
#     state_name = "New York",
#     collections = "continuous"
# )
# 
# # Keep only the "current" asset for each feature:
# features_current <- lapply(features_nyc, function(f) {
#   keep <- intersect("current", names(f[["assets"]]))
#   f[["assets"]] <- f[["assets"]][keep]
#   f
# })
# 
# download_path <- download_stac(
#   features = features_current,
#   file_directory = "nyc",
#   output_returned = "directory",
#   showWarnings = FALSE # we expect the folder to already exist
# )

## ----checkFiles, eval=FALSE---------------------------------------------------
# files <- list.files(
#   "nyc/continuous",
#   pattern = "\\.parquet$",
#   recursive = TRUE,
#   full.names = TRUE
# )
# 
# file.info(files)[, c("size", "mtime")]

## ----readUpdated, eval=FALSE--------------------------------------------------
# con <- initial_connection()
# 
# nyc_tbl <- open_stac_parquet(
#   features = download_path,
#   con = con
# )
# 
# df_site <- nyc_tbl |>
#   dplyr::filter(
#     monitoring_location_id == "USGS-01302020",
#     parameter_code == "00060"
#   ) |>
#   dplyr::collect() |>
#   fix_continuous_overlap()
# 
# DBI::dbDisconnect(con)
# range(df_site$time)

## ----repartition, eval=FALSE--------------------------------------------------
# library(duckdb)
# library(dplyr)
# library(dataRetrieval)
# 
# con_1 <- initial_connection()
# 
# sites <- read_waterdata_combined_meta(
#   state_name = c("Alaska", "Wisconsin"),
#   parameter_code = "00060",
#   statistic_id = "00003",
#   skipGeometry = TRUE
# )
# 
# site_features <- search_stac(
#   monitoring_location_id = unique(sites$monitoring_location_id),
#   collections = "daily"
# )
# 
# dir.create("pqts", showWarnings = FALSE)
# 
# # Default is partitioned folder:
# dwnlwd <- download_stac(
#   site_features,
#   file_directory = here::here("pqts"),
#   overwrite = FALSE
# )
# 
# con_1 <- initial_connection()
# 
# # By default, duckdb will go up to 80% of system RAM
# # If you want to change that, you can do it like this:
# # dbExecute(con_1, "SET memory_limit = '1GB';")
# # My regular laptop has 32GB installed RAM
# 
# register_data <- open_stac_parquet(features = dwnlwd,
#                       con = con_1) |>
#   filter(time_series_id %in% sites$combined_meta_id) |>
#   left_join(sites |>
#               select(monitoring_location_id, state_name),
#             by = "monitoring_location_id",
# #copy = "inline" is OK if sites df is smallish,
# # if it's bigger use copy = "temp-table":
#             copy = "inline") |>
#   duckdb::duckdb_register(conn = con_1, name = "state_partitions")
# 
# dir.create("state_discharge", showWarnings = FALSE)
# 
# DBI::dbExecute(con_1, dplyr::sql("COPY (
#     SELECT *
#     FROM state_partitions
#   ) TO 'state_discharge' (FORMAT PARQUET, PARTITION_BY (state_name))
# "))
# 
# duckdb::duckdb_unregister(con_1, "state_partitions")
# DBI::dbDisconnect(con_1, shutdown = TRUE)
# 

## ----target, eval=FALSE-------------------------------------------------------
# library(targets)
# library(tarchetypes)
# 
# tar_option_set(
#   packages = c(
#     "tidyverse",
#     "dataRetrieval",
#     "here"
#   )
# )
# 
# model_data <- function(x) {
#   df <- arrow::read_parquet(x)
#   discharge <- df |>
#     dplyr::filter(
#       parameter_code == "00060",
#       statistic_id == "00003"
#     )
#   model_out <- lm(data = discharge, formula = value ~ time)
# 
#   slope <- coef(model_out)[["time"]]
#   return(slope)
# }
# 
# 
# dir.create("pqts", showWarnings = FALSE)
# 
# list(
#   tar_target(
#     name = sites,
#     command = read_waterdata_combined_meta(
#       state_name = "Alaska",
#       parameter_code = "00060",
#       statistic_id = "00003",
#       skipGeometry = TRUE
#     )
#   ),
#   tar_target(
#     name = site_features,
#     command = search_stac(
#       monitoring_location_id = unique(sites$monitoring_location_id),
#       collections = "daily"
#     )
#   ),
#   tar_target(
#     name = dwnlwd,
#     command = download_stac(
#       site_features,
#       file_directory = here("pqts"),
#       output_returned = "files"
#     )
#   ),
#   # A dynamic branch based on the individual files in dwnlwd
#   # In this example, a model is run on each individual file:
#   tar_target(
#     modeled_data,
#     model_data(x = dwnlwd),
#     pattern = map(dwnlwd),
#     iteration = "vector"
#   )
# )
# 

