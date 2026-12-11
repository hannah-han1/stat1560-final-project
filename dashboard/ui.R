library(shiny)


ui <- fluidPage(
  
  titlePanel("Hospital Market Concentration Dashboard"),
  
  sidebarLayout(
    
    sidebarPanel(
      
      h4("Market Share Metrics"),
      
      checkboxGroupInput(
        inputId = "metrics",
        label = "Select two metrics:",
        choices = possible_metrics,
        selected = c("hospital_beds", "admissions")
      ),
      
      hr(),
      
      selectInput(
        "competitor_type",
        "Who is considered a competitor?",
        choices = possible_competitors
        ),
      
      selectInput(
        "market_type",
        "What is considered the market?",
        choices = possible_markets
      ),
      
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
    
    mainPanel(
      
      h3("Market Concentration Trends"),
      
      column(
        width = 12,
        h4("Plots"),
        plotOutput("plot1")
    )
    )
  )
)
       