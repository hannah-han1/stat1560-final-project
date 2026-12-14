------------------------------------------------------------------------

# Final Project

## Research Question

How Does Using Different Metrics to Measure Market Competitiveness Affect the Percentage of Highly Concentrated Healthcare Systems?

## Healthcare Market Concentration Dashboard

Market competition drives how hospitals/healthcare systems, insurance companies, and suppliers compete in terms of healthcare service cost, quality, and access. Greater competition is generally associated with lower prices for patients/consumers of healthcare services.

A major determinant of competition in healthcare markets is concentration, which refers to the proportion of the market controlled by a small number of sellers. Higher concentration thus means that a greater proportion of the market is controlled by a small number of sellers. Notably, healthcare markets are becoming increasingly concentrated; this reduces market competition, which is associated with higher prices for patients.

One widely accepted measure of concentration and competition is the Herfindahl-Hirschman Index (HHI), which is calculated by squaring each seller’s market share and finding the sum of those numbers. However, there is no widely accepted metric that is used to calculate the market share of a given hospital or healthcare system. Common metrics include total beds, staffed beds, inpatient admissions, inpatient days, adjusted inpatient admissions, and adjusted inpatient days.

This repository measures how concentrated US hospital markets are based on the use of different metrics to calculate HHI. For each market and year, we calculate the HHI from the American Hospital Association (AHA) Annual Survey Data (1994-2024). We label the market as competitive, moderately concentrated, or highly concentrated as per the 2023 U.S. Department of Justice & Federal Trade Commission guidelines:

- HHI ranges between 0, indicating perfect competition, and 10,000, indicating that only one seller controls the market.
- An HHI below 1,000 is considered competitive.
- An HHI from 1,000 to 1,800 is considered moderately concentrated.
- An HHI above 1,800 is considered highly concentrated.

We then compute the percent of markets that are highly concentrated in each year.

The Shiny dashboard allows the user to choose the market type, competitor type, range of years, and two different metrics. It then displays two side-by-side plots, which differ only in the metric used to calculate HHI, allowing the user to compare the impact of each metric on demonstrated concentration.

## Repository Structure

- `R/`
  - `clean_data.R`: cleans and standardizes the raw AHA data
  - `calculations.R`: HHI calculations and dashboard choices
  - `visualization.R`: plotting results for each metric side-by-side
- `dashboard/`
  - `ui.R`
  - `server.R`
- `data/:`
  - raw AHA data file
- `tests/`
  - `tests.R` : tests for the functions
- `global.R` : contains global libraries and
- `app.R` : runs the dashboard
- `.gitignore`

## Functions

`R/clean_data.R` - `clean_data()` renames the raw AHA columns to standard names, drops unused columns, removes rows missing an ID or year, sorts by year, and converts system_id to character

`R/calculations.R` - `hhi_classification()` labels HHI values are competitive, moderately concentrated, or highly concentrated

- `hhi_calculation()` calculates the HHI of each market in each year for one metric, competitor types, and market type

- `percent_concentrated()` calculates the percent of highly concentrated markets in each year

- `percent_by_metric()` runs hhi_calculation() and percent_concentrated() once per metric and stacks the results into one summary table that can be used to create plots for the dashboard

`R/visualization.R` - `plot_percent_concentrated()` plots the output of percent_by_metric() as one plot per metric, side by side, with the same axes

`dashboard/server.R` - `server()` is the Shiny server function which connects the inputs to the calculations and plots

## Set up your environment

Minimum R version = 4.6.1

Run this code to install necessary packages:

```         
install.packages(c("dplyr", "ggplot2", "shiny"))
```

Update file path to your file name in the global file:

```         
aha_data <- read.csv("data/aha-data-2.csv")
```

To run the dashboard, open the project in RStudio and run

```         
runApp()
```

## Student Contributions

### Together

- Thought of the idea for the project, how we should organize our files, and what functions we would need.

- Iteratively reviewed the dashboard and tinkered with the inputs to confirm that all the different pieces were working together

### Hannah

- `tests.R`, `app.R`, `ui.R`,and `server.R`

- Created the functions needed to launch the dashboard

- Combined the functions that Ishita created with the dashboard scripts

- Wrote tests to ensure that the calculations were done correctly

### Ishita

- `calculations.R`, `clean_data.R`, `visualization.R`, and `README.md`

- Created the functions to calculate the HHIs and clean the data



