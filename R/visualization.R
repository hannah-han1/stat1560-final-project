library(dplyr)
library(ggplot2)

#' Plot Percent of Highly Concentrated Markets Over Time
#' 
#' Creates side-by-side line plots using the results of the percent_by_metric()
#' function, keeping the axes consistent so that the metric used to calculate 
#' HHI is the only thing that differs between panels
#' 
#' @param results, a tibble returned by the percent_by_metric() function, with
#' columns year, percent_concentrated, and metric
#' @param competitor_type, the competitor type used in the HHI calculation, 
#' displayed in the plot subtitle
#' @param market_type, the market_type used in the HHI calculation, displayed in
#' the plot subtitle
#' 
#' @return a ggplot object with one line plot per metric in a single row, side-
#' by-side
#' 
#' @examples
#' results <- percent_by_metric(cleaned_aha_data, c("staffed_beds","inpatient days"),
#' "Healthcare Systems", "state_code", 2000, 2024)
#' plot_percent_concentrated(results, "Healthcare Systems, "State")
#' 
plot_percent_concentrated <- function(results, 
                                      competitor_type, market_type) {
  
  # arrange the panels in the order input by the user
  results <- results %>%
    mutate(metric = factor(metric, levels = unique(metric)))
  
  # creating the plot
  conc_plot <- ggplot(results, aes(x = year, y = percent_concentrated)) +
    geom_line(linewidth = 1) + 
    geom_point(size = 2) + 
    facet_wrap(~ metric, nrow = 1) + # splits the data by the metric column,
    # using the same axes, and nrow = 1 puts the panels in the same row so they
    # appear side-by-side
    scale_y_continuous(limits = c(0, 100),
                       labels = function(x) paste0(x, "%")) + # adds % to labels
    scale_x_continuous(breaks = scales::breaks_pretty()) +
    # plot and axes titles
    labs(title = "Concentration of Hospital Markets Over Time", 
         subtitle = paste0("Market Type: ", market_type, 
                           " || Competitor Type: ", competitor_type),
         x = "Year",
         y = "Percent of Highly Concentrated Markets (HHI > 1,800)") +
    # making the plots prettier/more readable
    theme_minimal(base_size = 12) +
    theme(panel.spacing = unit (1, "lines"), 
          plot.title = element_text(face = "bold"))
  
  return(conc_plot)
}
