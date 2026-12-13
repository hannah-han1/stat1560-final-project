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
      
      markdown("
      #### About the Plots
      One widely accepted measure of concentration and competition is the 
      Herfindahl-Hirschman Index (HHI), which is calculated by summing the 
      square of each seller’s market share. 
      
      * HHI ranges between 0, indicating perfect competition, 
      and 10,000, indicating that only one seller controls the market.
      * An HHI below 1,000 is considered competitive.
      * An HHI from 1,000 to 1,800 is considered moderately concentrated.
      * An HHI above 1,800 is considered highly concentrated.
      
      This plot shows the trend over time for the percent of healthcare 
      competitors that are highly concentrated in each year based off of your
      selected inputs. There are two plots displayed to show the difference
      in trends for the two different metrics selected, holding the 
      competitor type and market type constant for both graphs.
               
      <span style='color: red;'>There is no data available when MSA is selected 
               for market region because after 2003 the U.S. government replaced
               the old MSA system with Core Based Statistical Areas (CBSAs) 
               following the 2000 Census. However, we chose to include it 
               regardless because it is commonly used as the geographic market 
               boundary in U.S. economics and antitrust research.</span>"
    ),
    
      h3("Market Concentration Trends"),

      h4("Plots"),
      plotOutput("plot1")

  )
  )
  
)
       