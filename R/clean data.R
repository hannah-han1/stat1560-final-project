library(dplyr)

aha_data <- read.csv("data/aha-market-1.csv")

colSums(is.na(aha_data))
nrow(aha_data)

cleaned_aha_data <- aha_data %>% 
  rename(any_of(c(
    id = "ID",
    year = "YEAR",
    state_code = "STCD",
    system_id = "SYSID",
    total_beds = "HOSPBD",
    staffed_beds = "BDTOT",
    inpatient_admits = "ADMTOT", 
    inpatient_days = "IPDTOT",
    adj_inpatient_admits = "ADJADM", 
    adj_inpatient_days = "ADJPD",
    hrr = "HRRCODE"
  ))) %>%
  select(-any_of(c("FYR", "MNGT", "MNGTNAME", "FTE"))) %>%
  filter(!is.na(id), !is.na(year)) %>%
  arrange(year) %>%
  ungroup()

cleaned_aha_data
