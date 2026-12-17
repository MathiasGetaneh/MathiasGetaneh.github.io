library(eva)
library(extremefit)
library(car)
library(dplyr)
library(tidyr)
#This library allows us to easily turn a list "inside-out".
library(purrr)

#I could probably build the finder as a single function.

#All functions currently only work for a certain number of years.
#All functions called "Finder" get information for all, cars, and public transit.

#This function is the general function that gets the GPD functions.
#Defaults to getting generalized information on thresholds for cars.
#getCars filters for car data.
#getPublicTransit filters for public transit.
#getExtra gets you both generalized, cars, and transit gpd info. Overrides other booleans.
#Default function returns generalized information.
gpdFinder <- function(acsData, year, getExtra = FALSE, getCars = FALSE, 
                      getPublicTransit = FALSE) {
  if (getExtra) {
    all = wantedThresholdMakerWithWeightsAutomated("1Step90", acsData)$wantedThresholds
    cars = carFinderWithWeights("95Percent", acsData, year)$wantedThresholds
    publicTransit = publicTransitFinderWithWeights("1Step90", acsData, year)$wantedThresholds
    gpdFinder =  list(
      All = all,
      Cars = cars,
      PublicTransit = publicTransit
    )
  }
  else if (getCars) {
    cars = carFinderWithWeights("95Percent", acsData, year)$wantedThresholds
    gpdFinder = list(
      Cars = cars
    )
  }
  else if (getPublicTransit) {
    publicTransit = publicTransitFinderWithWeights("1Step90", acsData, year)$wantedThresholds
    gpdFinder =  list(
      PublicTransit = publicTransit
    )
  }
  else {
    all = wantedThresholdMakerWithWeightsAutomated("1Step90", acsData)$wantedThresholds
    gpdFinder =  list(
      All = all
    )
  }
}

#Function to find information for the United States.
usFinder <- function(acsData, year, getExtra = FALSE, getCars = FALSE, 
                     getPublicTransit = FALSE) {
  if (getExtra) {
    all = wantedThresholdMakerAutomated("1Step90", acsData)$wantedThresholds
    cars = carFinder("95Percent", acsData, year)$wantedThresholds
    publicTransit = publicTransitFinder("1Step90", acsData, year)$wantedThresholds
    gpdFinder =  list(
      All = all,
      Cars = cars,
      PublicTransit = publicTransit
    )
  }
  else if (getCars) {
    cars = carFinder("95Percent", acsData, year)$wantedThresholds
    gpdFinder = list(
      Cars = cars
    )
  }
  else if (getPublicTransit) {
    publicTransit = publicTransitFinder("1Step90", acsData, year)$wantedThresholds
    gpdFinder =  list(
      PublicTransit = publicTransit
    )
  }
  else {
    all = wantedThresholdMakerAutomated("1Step90", acsData)$wantedThresholds
    gpdFinder =  list(
      All = all
    )
  }
}

#This function finds the data for Chicago.
chicagoFinder <- function(acsData, year, getExtra = FALSE, getCars = FALSE, 
                          getPublicTransit = FALSE) {
  stateData = subset(acsData, POWSP %in% c("17", "017"))
  if (year %in% c(2005:2011)) {
    cityData = subset(stateData, POWPUMA %in% c("3500", "3200"))
  }
  else if (year %in% c(2012:2016)) {
    cityData = subset(stateData,  POWPUMA %in% c("3400", "3200") | 
                        POWPUMA %in% c("03400", "03200"))
  }
  #This is where counties started coming into the picture.
  else if (year %in% setdiff(2017:2021, 2020)) {
    cityData = subset(stateData,  POWPUMA == "3400" | POWPUMA == "03400")
  }
  else if (year %in% c(2022:2024)) {
    cityData = subset(stateData,  POWPUMA == "3100" | POWPUMA == "03100")
  }
  chicagoFinder = gpdFinder(cityData, year, getExtra, getCars, getPublicTransit)
}

#This function finds the data for NYC.
#Alter all other code to look like this (getExtra introduction)
nycFinder <- function(acsData, year, getExtra = FALSE, getCars = FALSE, 
                      getPublicTransit = FALSE) {
  stateData = subset(acsData, POWSP %in% c("36", "036"))
  if (year %in% c(2005:2016)) {
    cityData = subset(stateData, POWPUMA %in% c("3700", "3800", "3900", "4000", "4100") |
                        POWPUMA %in% c("03700", "03800", "03900", "04000", "04100"))
  }
  #This is where counties started coming into the picture.
  else if (year %in% setdiff(2017:2021, 2020)) {
    cityData = subset(stateData, POWPUMA %in% c("3700", "3800", "3900", "4000", "4100") |
                        POWPUMA %in% c("03700", "03800", "03900", "04000", "04100"))
  }
  else if (year %in% c(2022:2024)) {
    cityData = subset(stateData, POWPUMA %in% c("4100", "4200", "4300", "4400", "4500") |
                        POWPUMA %in% c("04100", "04200", "04300", "04400", "04500"))
  }
  nycFinder = gpdFinder(cityData, year, getExtra, getCars, getPublicTransit)
}

#This function finds the data for DC. Note that DC is listed as a state.
dcFinder <- function(acsData, year, getExtra = FALSE, getCars = FALSE, 
                     getPublicTransit = FALSE) {
  cityData = subset(acsData, POWSP %in% c("11", "011"))
  dcFinder = gpdFinder(cityData, year, getExtra, getCars, getPublicTransit)
}

#This function finds the data for Denver.
denverFinder <- function(acsData, year, getExtra = FALSE, getCars = FALSE, 
                         getPublicTransit = FALSE) {
  stateData = subset(acsData, POWSP %in% c("8", "008"))
  if (year %in% c(2005:2011)) {
    cityData = subset(stateData, POWPUMA == "800" | POWPUMA == "00800")
  }
  else if (year %in% c(2012:2016)) {
    cityData = subset(stateData,  POWPUMA == "190" | POWPUMA == "00190")
  }
  #This is where counties started coming into the picture.
  else if (year %in% setdiff(2017:2021, 2020)) {
    cityData = subset(stateData,  POWPUMA == "190" | POWPUMA == "00190")
  }
  else if (year %in% c(2022:2024)) {
    cityData = subset(stateData,  POWPUMA == "490" | POWPUMA == "00490")
  }
  denverFinder = gpdFinder(cityData, year, getExtra, getCars, getPublicTransit)
}

#This function finds the data for San Francisco.
sanFranciscoFinder <- function(acsData, year, getExtra = FALSE, getCars = FALSE, 
                               getPublicTransit = FALSE) {
  stateData = subset(acsData, POWSP %in% c("6", "006"))
  if (year %in% c(2005:2011)) {
    cityData = subset(stateData, POWPUMA == "2200" | POWPUMA == "02200")
  }
  else if (year %in% c(2012:2016)) {
    cityData = subset(stateData,  POWPUMA == "7500" | POWPUMA == "07500")
  }
  #This is where counties started coming into the picture.
  else if (year %in% setdiff(2017:2024, 2020)) {
    cityData = subset(stateData,  POWPUMA == "7500" | POWPUMA == "07500")
  }
  sanFranciscoFinder = gpdFinder(cityData, year, getExtra, getCars, getPublicTransit)
}

#This function finds the data for Philadelphia.
philadelphiaFinder <- function(acsData, year, getExtra = FALSE, getCars = FALSE, 
                               getPublicTransit = FALSE) {
  stateData = subset(acsData, POWSP %in% c("42", "042"))
  if (year %in% c(2005:2011)) {
    cityData = subset(stateData, POWPUMA == "4100" | POWPUMA == "04100")
  }
  else if (year %in% c(2012:2016)) {
    cityData = subset(stateData,  POWPUMA == "3200" | POWPUMA == "03200")
  }
  #This is where counties started coming into the picture.
  else if (year %in% setdiff(2017:2024, 2020)) {
    cityData = subset(stateData,  POWPUMA == "3200" | POWPUMA == "03200")
  }
  philadelphiaFinder = gpdFinder(cityData, year, getExtra, getCars, getPublicTransit)
}

#Function to easily read ACS lists for a particular year.
acsReader <- function(year) {
  acsData = read.csv(paste0("data/acs", year, "_commuters.csv"))
  #This is to remove any outlier data. 
  #The ACS top-codes their data at 200 minutes. 888 minutes (apparently) denotes an error.
  #The only year this currently applies to is 2023.
  acsReader = subset(acsData, JWMNP <= 210)
}

#This function takes in ACS Data and outputs the wantedThreshold lists.
#This is basically a generalized version of what is done in the specific files.
#This is currently only intended to find relevant information for cities, not the population.
acsDataFinder <- function(year) {
  acsData = acsReader(year)
  #Loading used functions
  source("acsFunctions.R")
  acsReturnVals = usFinder(acsData, year)
  nycReturnVals = nycFinder(acsData, year)
  dcReturnVals = dcFinder(acsData, year)
  denverReturnVals = denverFinder(acsData, year)
  sanFranciscoReturnVals = sanFranciscoFinder(acsData, year)
  philadelphiaReturnVals = philadelphiaFinder(acsData, year)
  acsDataFinder = list(US = acsReturnVals,
                       NYC = nycReturnVals$All, 
                       DC = dcReturnVals$All,
                       Denver = denverReturnVals$All,
                       San_Francisco = sanFranciscoReturnVals$All,
                       Philadelphia = philadelphiaReturnVals$All)
}

acsDataFinderCars <- function(year) {
  acsData = acsReader(year)
  #Loading used functions
  source("acsFunctions.R")
  print(year)
  acsReturnVals = usFinder(acsData, year, getCars = TRUE)
  print("NYC")
  nycReturnVals = nycFinder(acsData, year, getCars = TRUE)
  print("DC")
  dcReturnVals = dcFinder(acsData, year, getCars = TRUE)
  print("Denver")
  denverReturnVals = denverFinder(acsData, year, getCars = TRUE)
  print("SanFrancisco")
  sanFranciscoReturnVals = sanFranciscoFinder(acsData, year, getCars = TRUE)
  print("Philadelphia")
  philadelphiaReturnVals = philadelphiaFinder(acsData, year, getCars = TRUE)
  acsDataFinder = list(USCars = acsReturnVals$Cars,
                       NYCCars = nycReturnVals$Cars, 
                       DCCars = dcReturnVals$Cars,
                       DenverCars = denverReturnVals$Cars,
                       San_FranciscoCars = sanFranciscoReturnVals$Cars,
                       PhiladelphiaCars = philadelphiaReturnVals$Cars)
}

acsDataFinderPublicTransit <- function(year) {
  acsData = acsReader(year)
  #Loading used functions
  source("acsFunctions.R")
  acsReturnVals = usFinder(acsData, year, getPublicTransit = TRUE)
  nycReturnVals = nycFinder(acsData, year, getPublicTransit = TRUE)
  dcReturnVals = dcFinder(acsData, year, getPublicTransit = TRUE)
  denverReturnVals = denverFinder(acsData, year, getPublicTransit = TRUE)
  sanFranciscoReturnVals = sanFranciscoFinder(acsData, year, getPublicTransit = TRUE)
  philadelphiaReturnVals = philadelphiaFinder(acsData, year, getPublicTransit = TRUE)
  acsDataFinder = list(USPublicTransit = acsReturnVals$PublicTransit,
                       NYCPublicTransit = nycReturnVals$PublicTransit, 
                       DCPublicTransit = dcReturnVals$PublicTransit,
                       DenverPublicTransit = denverReturnVals$PublicTransit,
                       San_FranciscoPublicTransit = sanFranciscoReturnVals$PublicTransit,
                       PhiladelphiaPublicTransit = philadelphiaReturnVals$PublicTransit)
}

#This function takes in ACS Data and outputs the wantedThreshold lists.
#This is basically a generalized version of what is done in the specific files.
#On top of the original data, this gets info for public transit and cars.
acsDataFinderFull <- function(year) {
  acsData = acsReader(year)
  #Loading used functions
  source("acsFunctions.R")
  acsReturnVals = usFinder(acsData, year, getExtra = TRUE)
  nycReturnVals = nycFinder(acsData, year, getExtra = TRUE)
  dcReturnVals = dcFinder(acsData, year, getExtra = TRUE)
  denverReturnVals = denverFinder(acsData, year, getExtra = TRUE)
  sanFranciscoReturnVals = sanFranciscoFinder(acsData, year, getExtra = TRUE)
  philadelphiaReturnVals = philadelphiaFinder(acsData, year, getExtra = TRUE)
  acsDataFinder = list(US = acsReturnVals$All,
                       USPublicTransit = acsReturnVals$PublicTransit,
                       USCars = acsReturnVals$Cars,
                       NYC = nycReturnVals$All, 
                       NYCPublicTransit = nycReturnVals$PublicTransit, 
                       NYCCars = nycReturnVals$Cars, 
                       DC = dcReturnVals$All,
                       DCPublicTransit = dcReturnVals$PublicTransit,
                       DCCars = dcReturnVals$Cars,
                       Denver = denverReturnVals$All,
                       DenverPublicTransit = denverReturnVals$PublicTransit,
                       DenverCars = denverReturnVals$Cars,
                       San_Francisco = sanFranciscoReturnVals$All,
                       San_FranciscoPublicTransit = sanFranciscoReturnVals$PublicTransit,
                       San_FranciscoCars = sanFranciscoReturnVals$Cars,
                       Philadelphia = philadelphiaReturnVals$All,
                       PhiladelphiaPublicTransit = philadelphiaReturnVals$PublicTransit,
                       PhiladelphiaCars = philadelphiaReturnVals$Cars)
}

newSession = TRUE
years = setdiff(2005:2024, c(2020))
if (newSession) {
  getExtra = FALSE
  getCars = FALSE
  getPublicTransit = TRUE
  if (getExtra) {
    citiesList = lapply(years, acsDataFinderFull)
    yearString = "data/yearsFull.rds"
    cityString = "data/citiesFull.rds"
  }
  else if (getCars) {
    #This code is specifically failing in 2011 for San Francisco (svd: a dimension is zero). Explore this.
    #This code also fails in 2019, for some reason.
    citiesList = lapply(years, acsDataFinderCars)
    yearString = "data/yearsCars.rds"
    cityString = "data/citiesCars.rds"
  }
  else if (getPublicTransit) {
    citiesList = lapply(years, acsDataFinderPublicTransit)
    yearString = "data/yearsPublicTransit.rds"
    cityString = "data/citiesPublicTransit.rds"
  }
  else {
    citiesList = lapply(years, acsDataFinder)
    yearString = "data/years.rds"
    cityString = "data/cities.rds"
  }
  names(citiesList) = years
  #Turning the list from a list of years with cities to a list of cities with years
  citiesList2 = list_transpose(citiesList)
  #Save lists for later, in both formats.
  saveRDS(citiesList, yearString)
  saveRDS(citiesList2, cityString)
  rm(citiesList, citiesList2)
}

#This code fails in 2019 for cars (either no car route takes over 90min).
#philadelphiaHelper = function(year) {
#  philadelphiaHelper = philadelphiaFinder(acsReader(year), year)
#}
#philadelphiaList = lapply(years, philadelphiaHelper) 
