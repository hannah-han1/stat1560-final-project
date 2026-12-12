library(testthat)
source("../stat1560-final-project/R")

make_test_data <- function() {
  # Market A, 2020: two hospitals, 50 beds each -> shares 50/50 -> HHI 5000
  a <- data.frame(year = 2020, id = 1:2, system_id = NA, hrr = "A",
                  state_code = "RI", total_beds = c(50, 50))
  # Market B, 2020: 20 hospitals, 5 beds each -> HHI 20 * 5^2 = 500
  b <- data.frame(year = 2020, id = 101:120, system_id = NA, hrr = "B",
                  state_code = "MA", total_beds = 5)
  bind_rows(a, b)
}


# HHI CALC ----------------------------------------------------------------

test_that("hhi_classification cutoffs", {
  expect_equal(hhi_classification(500),     "Competitive")
  expect_equal(hhi_classification(999),     "Competitive")
  expect_equal(hhi_classification(1000),    "Moderately Concentrated")
  expect_equal(hhi_classification(1800),    "Moderately Concentrated")
  expect_equal(hhi_classification(1800.01), "Highly Concentrated")
})

test_that("hhi_calculation gives the hand-computed HHI/market", {
  res <- hhi_calculation(make_test_data(), "total_beds", "Hospitals",
                         "hrr", 2020, 2020)
  
  expect_equal(nrow(res), 2) # one row of HHI for each HRR
  expect_equal(res$HHI[res$market == "A"], 5000)
  expect_equal(res$HHI[res$market == "B"], 500)
  expect_equal(res$concentration[res$market == "A"], "Highly Concentrated")
  expect_equal(res$concentration[res$market == "B"], "Competitive")
})

test_that("hhi_calculation respects the year range", {
  d <- make_test_data()
  d2 <- d %>% mutate(year = 2021)
  both <- bind_rows(d, d2)
  
  res <- hhi_calculation(both, "total_beds", "Hospitals", "hrr", 2021, 2021)
  expect_true(all(res$year == 2021))
})

test_that("hhi_calculation drops missing and zero metric values", {
  d <- data.frame(year = 2020, id = 1:3, system_id = NA, hrr = "A",
                  state_code = "RI", total_beds = c(100, 0, NA))
  res <- hhi_calculation(d, "total_beds", "Hospitals", "hrr", 2020, 2020)
  
  # only one hospital survives, so it holds 100% of the market
  expect_equal(res$HHI, 10000)
})

test_that("treating systems as competitors changes the HHI", {
  # Hospitals 1 and 2 belong to system 100; hospital 3 is independent
  d <- data.frame(year = 2020, id = 1:3, system_id = c(100, 100, NA),
                  hrr = "A", state_code = "RI",
                  total_beds = c(50, 50, 100))
  
  hosp <- hhi_calculation(d, "total_beds", "Hospitals", "hrr", 2020, 2020)
  sys  <- hhi_calculation(d, "total_beds", "Healthcare Systems", "hrr", 2020, 2020)
  
  expect_equal(hosp$HHI, 25^2 + 25^2 + 50^2)  # 3750
  expect_equal(sys$HHI,  50^2 + 50^2)         # 5000
})

test_that("percent_concentrated computes the share of highly concentrated markets", {
  fake <- data.frame(
    year = c(2020, 2020, 2021, 2021),
    concentration = c("Highly Concentrated", "Competitive",
                      "Competitive", "Competitive")
  )
  res <- percent_concentrated(fake)
  
  expect_equal(res$percent_concentrated, c(50, 0))
  expect_equal(res$n_markets, c(2, 2))
})

test_that("percent_by_metric stacks one block per metric with pretty labels", {
  d <- make_test_data() %>% mutate(staffed_beds = total_beds)
  res <- percent_by_metric(d, c("total_beds", "staffed_beds"), "Hospitals",
                           "hrr", 2020, 2020)
  
  expect_true(all(c("year", "n_markets", "percent_concentrated", "metric")
                  %in% names(res)))
  expect_equal(unique(res$metric), c("Total Beds", "Staffed Beds"))
  expect_equal(res$percent_concentrated, c(50, 50))
})
