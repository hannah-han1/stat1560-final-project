library(dplyr)

source("R/clean_data.R")

# possible_metrics: total beds, staffed beds, inpatient admissions, inpatient 
# days, adjusted inpatient admissions, adjusted inpatient days, converting what 
# the user sees on the dashboard to the associated columns
possible_metrics <- c("Total Beds" = "total_beds",
                      "Staffed Beds" = "staffed_beds",
                      "Inpatient Admissions" = "inpatient_admits",
                      "Inpatient Days" = "inpatient_days",
                      "Adjusted Inpatient Admissions" = "adj_inpatient_admits",
                      "Adjusted Inpatient Days" = "adj_inpatient_days")

# possible_markets: hospital referral region, state
possible_markets <- c("Hospital Referral Region" = "hrr",
                       "State" = "state_code",
                      "MSA" = "msa")

# possible_competitors: hospitals, hospital systems
possible_competitors <- c("Hospitals", "Healthcare Systems")

metric_labels <- setNames(
  names(possible_metrics),
  possible_metrics
)

#' Classify HHI Values by Concentration
#' 
#' @param hhi, a numeric vector of Herfindahl-Hirschman Index (HHI) Values
#' 
#' @return classification, a character vector the same length as hhi with one of
#' three classifications: "Highly Concentrated" for an HHI above 1800, 
#' "Moderately Concentrated" for an HHI from 1000 to 1800, or "Competitive" for 
#' an HHI below 1000
#' 
#' @examples
#' hhi_classification(c(1200, 500))

hhi_classification <- function(hhi) {
  classification <- case_when (
    hhi > 1800 ~ "Highly Concentrated",
    hhi >= 1000 ~ "Moderately Concentrated",
    TRUE ~ "Competitive")
  return(classification)

}


#' Calculate HHI
#' 
#' Calculates and labels the HHI of each market in each year based on data, 
#' metric, competitor type, market type, and year 
#' 
#' @param data, a cleaned data frame with columns id, system_id, year, and the
#' metric and market columns 
#' @param metric, the name of the column used to measure market share, one of
#' possible_metrics
#' @param competitor_type, "Hospitals" to treat each hospital as a competitor,
#' "Healthcare Systems" to combine hospitals in the same system within a market
#' @param market_type, the name of the column defining the market, one of 
#' possible_markets
#' @param start_year, a whole number year giving the beginning of the
#' observation window, inclusive
#' @param end_year, a whole number year giving the end of the observation
#' window, inclusive
#' 
#' @return calc, a tibble with one row per year and market for columns year, 
#' market, HHI (sum of squared market shares), and concentration (label from 
#' hhi_classification() function)
#' 
#' @examples
#' hhi_calculation(cleaned_aha_data, "staffed_beds", "Hospitals", "hrr", 2000,
#' 2024)

hhi_calculation <- function(data, metric, competitor_type, 
                            market_type, start_year, end_year) {
  metric_column <- metric
  market_column <- market_type
  
  calc <- data %>%
    # filtering for the range of years needed and non-missing, non-zero values 
    # for market type and metric
    filter(year >= start_year, year <= end_year, !is.na(.data[[market_column]]),
           !is.na(.data[[metric_column]]), .data[[metric_column]] > 0) %>%
    
    # determining hospitals vs hospital systems as competitors
    mutate(competitor = if (competitor_type == "Hospitals") {
      id
      } else {
      if_else(is.na(system_id), id, system_id)
      }
    ) %>%
    
    # calculate "size" of competitor by market and year
    group_by(year, market = .data[[market_column]], competitor) %>%
    summarize(size = sum(.data[[metric_column]]), .groups = "drop_last") %>%
    
    # calculate market share of each competitor
    mutate(share = size/ sum(size) * 100) %>%
    
    # calculate HHI for market and year
    summarize(HHI = sum(share^2), .groups = "drop") %>%
    
    # adding label for each market
    mutate(concentration = hhi_classification(HHI))
  
  return(calc)
  
}

#' Calculate Percent of Highly Concentrated Markets Per Year
#' 
#' Calculates the percentage of highly concentrated markets per year using the 
#' HHI calculations and classifications in the tibble resulting from the 
#' hhi_calculation() function
#' 
#' @param hhi_results, a tibble returned by the hhi_calculation() function with
#' columns year and concentration
#' 
#' @return pct, a tibble with one row per year for the columns year, n_markets
#' (number of markets that year), and percent_concentrated (percent of those
#' markets labeled "Highly Concentrated")
#' 
#' @examples
#' hhi_calculation(cleaned_aha_data, "staffed_beds", "Hospitals", "hrr", 2000,
#' 2024) |>
#' percent_concentrated()

percent_concentrated <- function(hhi_results) {
  pct <- hhi_results %>%
    group_by(year) %>%
    summarize (n_markets = n(), 
               percent_concentrated = mean(concentration == 
                                             "Highly Concentrated") * 100, 
               .groups = "drop")
  return(pct)
}

#' Compare Percent of Highly Concentrated Markets Across Metrics
#' 
#' Runs the hhi_calculation() and percent_concentrated() functions once for each
#' metric and stacks the results, so the metric is the only thing that differs
#' between them
#' 
#' @param data, a cleaned data frame with columns id, system_id, year, and the
#' metric and market columns 
#' @param metricsm a character vector of column names from possible_metrics
#' @param competitor_type, "Hospitals" or "Healthcare Systems" 
#' @param market_type, the name of the column defining the market, one of 
#' possible_markets
#' @param start_year, a whole number year giving the beginning of the
#' observation window, inclusive
#' @param end_year, a whole number year giving the end of the observation
#' window, inclusive
#' 
#' @return final_results a tibble with one row per year and metric across the 
#' columns year, n_markets (number of markets that year), percent_concentrated 
#' (percent of those markets labeled "Highly Concentrated"), and metric that can
#' be used to create side-by-side plots
#' 
#' @examples
#' percent_by_metric(cleaned_aha_data, c("staffed_beds","inpatient days"),
#' "Healthcare Systems", "state_code", 2000, 2024)

percent_by_metric <- function(data, metrics, competitor_type, market_type,
                              start_year, end_year) {
  
  parts <- list()
  for(m in metrics) {
    parts[[m]] <- hhi_calculation(
      data,
      m, 
      competitor_type, 
      market_type, 
      start_year, 
      end_year
      ) %>%
      percent_concentrated() %>%
      mutate(metric = unname(metric_labels[m]))
  }
  
  final_results <- bind_rows(parts)
  return(final_results)
}