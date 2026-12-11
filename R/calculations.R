library(dplyr)

source("R/clean data.R")

# possible_metrics: hospital beds, staffed beds, adjusted inpatient admissions, 
# inpatient days converting what the user sees on the dashboard to the 
# associated columns
possible_metrics <- c("Total Beds" = "total_beds",
                      "Staffed Beds" = "staffed_beds",
                      "Inpatient Admissions" = "inpatient_admits",
                      "Inpatient Days" = "inpatient_days",
                      "Adjusted Inpatient Admissions" = "adj_inpatient_admits",
                      "Adjusted Inpatient Days" = "adj_inpatient_days")

# possible_markets: hospital referral region, state
possible_markets <- c("Hospital Referral Region" = "hrr",
                       "State" = "state_code")

# possible_competitors: hospitals, hospital systems
possible_competitors <- c("Hospitals", "Hospital Systems")

# hhi_classification: competitive, moderately concentrated, highly concentrated
hhi_classification <- function(hhi) {
  classification <- case_when (
    hhi > 1800 ~ "Highly Concentrated",
    hhi >= 1000 ~ "Moderately Concentrated",
    TRUE ~ "Competitive")
  return(classification)

}

# hhi_calculation: takes in data, metric, competitor type, market type, and year
# range. Returns classified HHI
hhi_calculation <- function(data, metric, competitor_type, 
                            market_type, start_year, end_year) {
  metric_column <- possible_metrics[[metric]]
  market_column <- possible_markets[[market_type]]
  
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
    summarize(size = sum(.data[[metric_column]]), .groups = "drop last") %>%
    
    # calculate market share of each competitor
    mutate(share = size/ sum(size) * 100) %>%
    
    # calculate HHI for market and year
    summarize(HHI = sum(share^2), .groups = "drop") %>%
    
    # adding label for each market
    mutate(concentration = hhi_classification(HHI))
  
  return(calc)
  
  }

# percent_concentrated: calculates percent of highly concentrated markets for
# each year in the specified range and for the 2 specified metrics
percent_concentrated <- function(hhi_results) {
  pct <- hhi_results %>%
    group_by(year) %>%
    summarize (n_markets = n(), 
               percent_concentrated = mean(concentration == 
                                             "Highly Concentrated") * 100, 
               .groups = "drop")
  return(pct)
}

# adding a function that runs previous functions once per metric and stacks the
# results
# returns a table with year, n_markets, percent_concentrated, and metric that 
# can then be used to create side-by-side plots
percent_by_metric <- function(data, metrics, competitor_type, market_type,
                              start_year, end_year) {
  
  # only keep rows valid for the chosen metrics
  metric_cols <- unname(possible_metrics[metrics])
  data <- data %>%
    filter(if_all(all_of(metric_cols), ~ is.na(.x) & .x > 0))
  
  parts <- list()
  for(m in metrics) {
    parts[[m]] <- hhi_calculation(data, m, competitor_type, market_type, 
                                  start_year, end_year) %>%
      percent_concentrated() %>%
      mutate(metric = m)
  }
  
  final_results <- bind_rows(parts)
  return(final_results)
}