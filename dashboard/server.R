# Handles server logic for R Shiny Dashboard

#' SERVER
#' 
#' @description Handles input logic for selecting maximum
#' 2 metrics and calls the functions from the visualization
#' r script to create two plots.
#' 
#' @param input,output,session parameters for `{shiny}` -- do not change
#' @import shiny
server <- function(input, output, session) {
  
  # If more than two boxes are checked off, then update the input to be the
  # first two metrics
  observe({
    if (length(input$metrics) > 2) {
      updateCheckboxGroupInput(
        session,
        "metrics",
        selected = head(input$metrics, 2)
      )
    }
  })
  
  # Calculate results for each selected metric
  results <- reactive({
    
    req(length(input$metrics) == 2)
    
    percent_by_metric(
      data = cleaned_aha_data,
      metrics = input$metrics,
      competitor_type = input$competitor_type,
      market_type = input$market_type,
      start_year = input$year_range[1],
      end_year = input$year_range[2]
    )
    
  })
  
  # First plot
  output$plot1 <- renderPlot({
    
    req(nrow(results()) > 0)
    
    plot_percent_concentrated(
      results(), 
      input$competitor_type, 
      # makes subtitles pretty
      names(possible_markets)[possible_markets == input$market_type])
  })
  
}