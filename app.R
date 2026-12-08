library(shiny)

source("R/clean_data.R")
source("R/calculations.R")
source("R/visualization.R")

aha_data <- readRDS("data/aha-market-1.csv")

source("dashboard/ui.R")
source("dashboard/server.R")

shinyApp(
  ui = ui,
  server = server
)
