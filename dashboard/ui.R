library(shiny)

ui <- fluidPage(
  
  titlePanel("Hospital Market Concentration Dashboard"),
  
  sidebarLayout(
    
    sidebarPanel(
      
      h4("Market Share Metrics"),
      
      checkboxGroupInput(
        inputId = "metrics",
        label = "Select two metrics:",
        choices = c(
          "Total Hospital Beds" = "hospital_beds",
          "Staffed Beds" = "staffed_beds",
          "Adjusted Inpatient Admissions" = "adjusted_admissions",
          "Inpatient Days" = "inpatient_days"
        ),
        selected = c("hospital_beds", "admissions")
      ),
      
      hr(),
      
      selectInput(
        "competitor_type",
        "Who is considered a competitor?",
        choices = c(
          "Hospitals" = "hospital",
          "Health Care Systems" = "system"
        )
      ),
      
      selectInput(
        "market_type",
        "What is considered the market?",
        choices = c(
          "Hospital Referral Region" = "HRR",
          "State" = "state"
        )
      ),
      
      sliderInput(
        "year_range",
        "Select Year Range:",
        min = 1994,
        max = 2024,
        value = c(1994, 2024),
        step = 1,
        sep = ""
      )
    ),
    
    mainPanel(
      
      h3("Market Concentration Trends"),
      
      fluidRow(
        column(
          width = 6,
          h4("Metric 1"),
          plotOutput("plot1")
        ),
        
        column(
          width = 6,
          h4("Metric 2"),
          plotOutput("plot2")
        )
      )
      
    )
  )
)
       