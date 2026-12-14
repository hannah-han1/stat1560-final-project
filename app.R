# - This script calls the shiny package to be used to put together
# the dashboard.
# - Sources the global file and the r scripts in the dashboard
# directory.
# - Combines the UI and server to create a web application

library(shiny)

source("global.R")
source("dashboard/ui.R")
source("dashboard/server.R")

shinyApp(
  ui = ui,
  server = server
)