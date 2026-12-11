library(dplyr)

clean_data <- function(data) {
  cleaned_aha_data <- data %>% 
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
      hrr = "HRRCODE",
      msa = "MSACD"
    ))) %>%
    select(-any_of(c("FYR", "MNGT", "MNGTNAME", "FTE"))) %>%
    filter(!is.na(id), !is.na(year)) %>%
    arrange(year) %>%
    ungroup()
  
  cleaned_aha_data$system_id <- as.character(cleaned_aha_data$system_id)
  
  return(cleaned_aha_data)
}
