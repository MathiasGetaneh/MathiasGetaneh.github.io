library("tidycensus")
library("purrr")
library("dplyr")
library("sf")

#censusKey should be defined coming in. Get a Census Key from the Census Bureau.
census_api_key(censusKey, install = TRUE, overwrite = TRUE)

#Function to download older ACS Data (2005-2007)
oldStyleDownload <- function(year) {
  acsData = get_pums(variables = c(JWMNP = "JWMNP", PWGTP = "PWGTP", 
                                   POWPUMA = "POWPUMA",POWSP = "POWSP",
                                   HINCP = "HINCP", 
                                   GRNTP = "GRNTP", MRGP = "MRGP",
                                   JWTR = "JWTR",
                                   VAL = "VAL", TAXP = "TAXP"),
                     survey = "acs1",
                     state = "all",
                     year = year) %>%
    mutate(JWMNP = as.numeric(JWMNP),
           SPORDER = as.numeric(SPORDER)) %>%
    filter(POWSP != "bbb") #remove non-commuters
  csvFile = paste0("data/acs", year, "_commuters.csv")
  write.csv(acsData, csvFile)
}

#Function to download mid-range ACS Data (2008-2017)
midStyleDownload <- function(year) {
  acsData = get_pums(variables = c(JWMNP = "JWMNP", PWGTP = "PWGTP", 
                                   POWPUMA = "POWPUMA",POWSP = "POWSP",
                                   HINCP = "HINCP", 
                                   GRNTP = "GRNTP", MRGP = "MRGP",
                                   JWTR = "JWTR", TAXP = "TAXP"),
                     survey = "acs1",
                     state = "all",
                     year = year) %>%
    mutate(JWMNP = as.numeric(JWMNP),
           SPORDER = as.numeric(SPORDER)) %>%
    filter(POWSP != "bbb") #remove non-commuters
  csvFile = paste0("data/acs", year, "_commuters.csv")
  write.csv(acsData, csvFile)
}

#Function to download 2018 Data
midStyleDownload2018 <- function(year) {
  acsData = get_pums(variables = c(JWMNP = "JWMNP", PWGTP = "PWGTP", 
                                   POWPUMA = "POWPUMA",POWSP = "POWSP",
                                   HINCP = "HINCP", 
                                   GRNTP = "GRNTP", MRGP = "MRGP",
                                   JWTR = "JWTR", TAXAMT = "TAXAMT"),
                     survey = "acs1",
                     state = "all",
                     year = year) %>%
    mutate(JWMNP = as.numeric(JWMNP),
           SPORDER = as.numeric(SPORDER)) %>%
    filter(POWSP != "bbb") #remove non-commuters
  csvFile = paste0("data/acs", year, "_commuters.csv")
  write.csv(acsData, csvFile)
}


#Function to download newer ACS Data (2019-2024)
newStyleDownload <- function(year) {
  acsData = get_pums(variables = c(JWMNP = "JWMNP", PWGTP = "PWGTP", 
                                   POWPUMA = "POWPUMA",POWSP = "POWSP",
                                   HINCP = "HINCP", 
                                   GRNTP = "GRNTP", MRGP = "MRGP",
                                   JWTRNS = "JWTRNS", TAXAMT = "TAXAMT"),
                     survey = "acs1",
                     state = "all",
                     year = year) %>%
    mutate(JWMNP = as.numeric(JWMNP),
           SPORDER = as.numeric(SPORDER)) %>%
    filter(POWSP != "bbb") #remove non-commuters
  csvFile = paste0("data/acs", year, "_commuters.csv")
  write.csv(acsData, csvFile)
}

#Generalized downloader for the ACS. Takes years from 2005-2024 (excluding 2020),
#and downloads them on PC as a csv file.
#Note that each year appears to take 4-5 minutes to download.
#Estimated Download Time: 72-90min for 2005-2024 data, excluding 2020
acsDownload <- function(year) {
  oldYears = c(2005:2007)
  midYears = c(2008:2017)
  newYears = setdiff(2019:2023, 2020)
  if (year %in% oldYears) {
    oldStyleDownload(year)
  }
  if (year %in% midYears) {
    midStyleDownload(year)
  }
  if (year == 2018) {
    midStyleDownload2018(year)
  }
  if (year %in% newYears) {
    newStyleDownload(year)
  }
}

years = setdiff(2005:2024, 2020)
for (i in 1:length(years)) {
  acsDownload(years[i])
}