# Sets up the UI for the dashboard by setting up the layout of the panels 
# for input and plot display.

ui <- fluidPage(
  
  titlePanel("Hospital Market Concentration Dashboard"),
  
  # side bar to collect user input 
  sidebarLayout(
    
    sidebarPanel(
      
      h4("Market Share Metrics"),
      
      # pick two concentration metrics
      checkboxGroupInput(
        inputId = "metrics",
        label = "Select two concentration metrics:",
        choices = possible_metrics,
        selected = c("total_beds", "inpatient_admits")
      ),
      
      hr(),
      
      # pick one competitor type
      selectInput(
        "competitor_type",
        "Who is considered a competitor?",
        choices = possible_competitors
        ),
      
      # pick one market type
      
      selectInput(
        "market_type",
        "What is considered the market?",
        choices = possible_markets
      ),
      
      # pick a year range
      sliderInput(
        "year_range",
        "Select Year Range:",
        min = min(cleaned_aha_data$year),
        max = max(cleaned_aha_data$year),
        value = c(min(cleaned_aha_data$year), 
                  max(cleaned_aha_data$year)),
        step = 1,
        sep = ""
      )
    ),
    
    # Panel with plots and description
    mainPanel(
      
      h3("Market Concentration Trends"),

      h4("Plots"),
      plotOutput("plot1"),
      
      h4("About this plot"),
      p("INSERT TEXT HERE")
      
    )
    )
  
)
       