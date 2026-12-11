source("../stat1560-final-project/R")

test_results <- percent_by_metric(
  data = cleaned_aha_data,
  metrics = c("total_beds", "inpatient_admits"),
  competitor_type = "Hospitals",
  market_type = "hrr",
  start_year = 1994,
  end_year = 2024
)

print(test_results)

test_plot <- plot_percent_concentrated(
  results = test_results,
  competitor_type = "Hospitals",
  market_type = "hrr"
)

print(test_plot)
