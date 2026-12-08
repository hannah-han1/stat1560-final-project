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
    
    lapply(input$metrics, function(metric) {
      
      calculate_hhi(
        data = hospital_data,
        metric = metric,
        competitor_type = input$competitor_type,
        market_type = input$market_type,
        start_year = input$year_range[1],
        end_year = input$year_range[2]
      )
      
    })
    
  })
  
  # First plot
  output$plot1 <- renderPlot({
    
    req(length(input$metrics) == 2)
    
    plot_concentration_trend(
      summarize_concentration(results()[[1]])
    )
    
  })
  
  # Second plot
  output$plot2 <- renderPlot({
    
    req(length(input$metrics) == 2)
    
    plot_concentration_trend(
      summarize_concentration(results()[[2]])
    )
    
  })
  
}