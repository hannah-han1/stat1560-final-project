# Cleans the aha data set by renaming variables, removing unnecessary columns,
# and converting the system ID column to character type. 

#' Clean Data
#' 
#' @param data, a data frame of raw AHA data with columns ID, YEAR, STCD, SYSID,
#' HOSPBD, BDTOT, ADMTOT, IPDTOT, ADJADM, ADJPD, HRRCODE, and MSCAD and rows 
#' representing one healthcare facility per year.
#' 
#' @return cleaned_aha_data, a data frame sorted by year, with columns id, year, 
#' state_code, system_id, total_beds, staffed_beds, inpatient_admits, 
#' inpatient_days, adj_inpatient_admits, adj_inpatient_days, hrr, and msa.
#' 
#' @examples
#' raw_data <- read.csv("data/aha-market-1.csv")
#' cleaned_data <- clean_data(raw_data)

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
  # system ID is converted to character
  
  return(cleaned_aha_data)
}
