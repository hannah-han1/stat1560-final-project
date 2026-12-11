library(shiny)
library(dplyr)
library(ggplot2)

source("global.R")

source("dashboard/ui.R")
source("dashboard/server.R")

shinyApp(
  ui = ui,
  server = server
)