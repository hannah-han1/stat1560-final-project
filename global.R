library(dplyr)
library(ggplot2)

source("R/clean_data.R")
source("R/calculations.R")
source("R/visualization.R")

aha_data <- read.csv("data/aha-data-2.csv")
cleaned_aha_data <- clean_data(aha_data)
