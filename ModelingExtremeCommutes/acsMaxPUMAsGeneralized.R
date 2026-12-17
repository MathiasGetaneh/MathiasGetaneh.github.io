#Helper Function to get ACS Data for a specific year
library(dplyr)
library(readxl)
acsExtractor = function(year) {
  tempString = paste0("data/acs", year, "_commuters.csv")
  acsData = read.csv(tempString, colClasses = "character")
  acsData$POWSP = as.numeric(acsData$POWSP)
  acsData$POWPUMA = as.numeric(acsData$POWPUMA)
  acsExtractor = acsData
}

#Helper Function to get POWPUMA Data for a specific year
codeExtractor = function(year) {
  #These areas are for code that specifically was PDF-extracted.
  #Years: 2005-2012.
  if (year == 2005) {
    codeList = read_excel("data/Place_Of_Work_PUMA2005.xlsx", col_types = "text")
    codeList = rename(codeList, AreaName = "Detailed Area Name")
  }
  else if (year %in% c(2006:2012)) {
    tempString = paste0("data/Place_Of_Work_PUMA", year, ".xls")
    if (year == 2012) {
      tempString = paste0(tempString, "x")
      codeList = read_excel(tempString, col_types = "text", skip = 4)
      codeList = rename(codeList, POWPUMA = "POWPUMA12")
      codeList = codeList[,1:7]
    }
    else {
      codeList = read_excel(tempString, col_types = "text", skip = 3)
    }
    codeList = rename(codeList, AreaName = "Detailed Area Name")
  }
  #This part of the code is for things in xls files.
  #Years: 2013-2024.
  else if (year %in% setdiff(2013:2023, 2020)) {
    tempString = paste0("data/ACSPUMS", year, "CodeLists.xls")
    #This code is working incorrectly right now.
    if (year %in% c(2013:2016)) {
      sheetString = paste0("POWPUMA-", year, "-lookup")
      codeList = read_excel(tempString, sheet = sheetString, skip = 4)
      codeList = codeList[,1:7]
      num = year - 2000
      if (year == 2016) {
        num = 15
      }
      codeList = rename(codeList, POWPUMA = paste0("POWPUMA", num))
      codeList = rename(codeList, AreaName = "Detailed Area Name")
    }
    else if (year %in% c(2017:2021)) {
      sheetString = paste0("MIGPUMA-POWPUMA ", year)
      if (year < 2019) {
        sheetString = paste0(sheetString, " lookup")
      }
      else {
        sheetString = paste0(sheetString, " Lookup")
      }
      codeList = read_excel(tempString, sheet = sheetString, skip = 3)
      codeList = rename(codeList, POWPUMA = "MIGPUMA\nPOWPUMA")
      codeList = rename(codeList, POWSP = "MIGSP Migration (3-digit) and POWSP (3-digit) State Code")
      codeList = rename(codeList, AreaName = "Area Name")
    }
    #These two years (2022-23) require special treatment due to the missing county names.
    else if (year %in% c(2022,2023)) {
      usCodes = read.csv("data/national_place_by_county2020.txt", sep = "|")
      usCodes2 = distinct(usCodes[,c("STATEFP", "COUNTYFP", "COUNTYNAME")])
      colnames(usCodes2) = c("FIPS_State", "FIPS_County", "AreaName")
      usCodes2$FIPS_State = as.numeric(usCodes2$FIPS_State)
      usCodes2$FIPS_County = as.numeric(usCodes2$FIPS_County)
      tempString = paste0("data/ACSPUMS", year, "CodeLists.xls")
      sheetString = paste0("MIGPUMA-POWPUMA ", year)
      sheetString = paste0(sheetString, " Lookup")
      codeList = read_excel(tempString, sheet = sheetString, skip = 3)
      colnames(codeList) = c("FIPS_State", "FIPS_County", "POWSP", "POWPUMA")
      codeList$FIPS_State = as.numeric(codeList$FIPS_State)
      codeList$FIPS_County = as.numeric(codeList$FIPS_County)
      codeList = codeList %>%
        left_join(usCodes2, select("FIPS_State", "FIPS_County"), by = c("FIPS_State", "FIPS_County"))
    }
    else {
      sheetString == "Geography Lookup List"
      codeList = read_excel(tempString, sheet = sheetString, skip = 4)
      colnames(codeList) = c("FIPS_State", "FIPS_County", "AreaName", 
                             "State_Code", "PUMA", "POWSP", "POWPUMA")
    }
  }
  else if (year == 2024) {
    codeList = read_excel("data/ACSPUMS2024CodeLists.xls",
                          sheet = "Geography Lookup List", skip = 2)
    colnames(codeList) = c("FIPS_State", "FIPS_County", "AreaName", 
                           "State_Code", "PUMA", "POWSP", "POWPUMA")
  }
  #Changing types of codeList for comparison
  codeList$POWSP = as.numeric(codeList$POWSP)
  codeList$POWPUMA = as.numeric(codeList$POWPUMA)
  codeExtractor = distinct(codeList[,c("POWSP", "POWPUMA", "AreaName")])
}

#Function to check what each POWPUMA represents as of a specific year
#This includes the number of people who work in that POWPUMA according to the ACS.
PUMACommuterTable = function(year) {
  acsData = acsExtractor(year)
  codes = codeExtractor(year)
  #FIXME: Summary returns duplicates of counties.
  acsDataPUMASummary <- acsData %>%
    group_by(POWSP, POWPUMA) %>%
    summarise(
      commuters = n()
    ) %>%
    arrange(desc(commuters)) %>%
    left_join(codes, select("POWSP", "POWPUMA"), by = c("POWSP", "POWPUMA"))
  PUMACommuterTable = acsDataPUMASummary[,c("AreaName", "POWSP", "POWPUMA", "commuters")]
}

#Function to get Chicago Data
getChicago = function(PUMAData) {
  #"Chicago city (part)" is the string for older ACS functions.
  #Newer ACS classify by county.
  relevantNames = c("Chicago city (part)", "Cook County")
  getChicago = subset(PUMAData, POWSP == 17 & AreaName %in% relevantNames)
}

#Function to get NYC Data
getNYC = function(PUMAData) {
  #"New York city (part)" is the string for older ACS functions.
  #Newer ACS classify by county.
  relevantNames = c("New York city (part)", "Bronx County", "Kings County", "New York County", 
                    "Queens County", "Richmond County")
  getNYC = subset(PUMAData, POWSP == 36 & AreaName %in% relevantNames)
}

#Function to get Denver Data
getDenver = function(PUMAData) {
  #"Denver city" is the string for older ACS functions.
  #Newer ACS classify by county.
  relevantNames = c("Denver city", "Denver County")
  getDenver = subset(PUMAData, POWSP == 8 & AreaName %in% relevantNames)
}

#Function to get San Francisco Data
getSanFrancisco = function(PUMAData) {
  #"San Francisco city" is the string for older ACS functions.
  #Newer ACS classify by county.
  relevantNames = c("San Francisco city", "San Francisco County")
  getSanFrancisco = subset(PUMAData, POWSP == 6 & AreaName %in% relevantNames)
}

#Function to get Philadelphia Data
getPhiladelphia = function(PUMAData) {
  #"Philadelphia city" is the string for older ACS functions.
  #Newer ACS classify by county.
  relevantNames = c("Philadelphia city", "Philadelphia County")
  getPhiladelphia = subset(PUMAData, POWSP == 42 & AreaName %in% relevantNames)
}

#Find where cities are equal. Takes in a list of cities and returns outputs.
findCityEqualities = function(pumaList) {
  n = length(pumaList)
  retMat = matrix(data = TRUE, nrow = n, ncol = n)
  colnames(retMat) = names(pumaList)
  rownames(retMat) = names(pumaList)
  for (i in 1:length(pumaList)) {
    listA = pumaList[[i]]
    for (j in 1:length(pumaList)) {
      if (i != j) {
        retMat[i,j] = isTRUE(all.equal(listA, pumaList[[j]]))
      }
    }
  }
  #The following code was found using Gemini in Search.
  #This was done to quickly turn the boolean matrix into a list of years.
  obj_names <- rownames(retMat)
  eq_list <- lapply(seq_len(nrow(retMat)), function(i) {
    obj_names[retMat[i, ]]
  })
  names(eq_list) <- obj_names
  
  # To remove duplicate/redundant sets (since the matrix is symmetric):
  findCityEqualities = unique(lapply(eq_list, sort))
}

years = setdiff(2005:2024, c(2020))
pumasList = lapply(years, codeExtractor)
#This name change propagates across all other years.
names(pumasList) = years
chicagoList = lapply(pumasList, getChicago)
chicagoEqualities = findCityEqualities(chicagoList)
nycList = lapply(pumasList, getNYC)
nycEqualities = findCityEqualities(nycList)
denverList = lapply(pumasList, getDenver)
denverEqualities = findCityEqualities(denverList)
sanFranciscoList = lapply(pumasList, getSanFrancisco)
sanFranciscoEqualities = findCityEqualities(sanFranciscoList)
philadelphiaList = lapply(pumasList, getPhiladelphia)
philadelphiaEqualities = findCityEqualities(philadelphiaList)
