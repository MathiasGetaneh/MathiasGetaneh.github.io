library(dplyr)
library(tidyr)
library(purrr)
library(ggplot2)
#This is a function to find the minimum actual value across all tables.
minActual = function(transportationList) {
  min = 300
  cityName = NULL
  yearName = NULL
  for (i in 1:length(transportationList)) {
    cityList = transportationList[[i]]
    for (j in 1:length(cityList)) {
      new_min = min(cityList[[j]]$Actual)
      if (new_min < min) {
        min = new_min
        cityName = names(transportationList)[i]
        yearName = names(cityList)[i]
      }
    }
  }
  minActual = list(City = cityName, Year = yearName, Min = min)
}

#This is a function to find the trend over time from years to theoretical and actual maximums.
dfMaker <- function(cityList, years) {
  #Getting changes over time, which may prove useful later.
  cityListWithChanges = lapply(cityList, function(x) {
    x = subset(x, SETheoretical != Inf)
    x[1,'dSETheoretical'] = NA
    for (i in 2:nrow(x)) {
      x[i,'dSETheoretical'] = x$SETheoretical[i] - x$SETheoretical[i-1]
    }
    x
  })
  maxLists = list_transpose(lapply(cityListWithChanges, findMax))
  maxLists$lowerbound = maxLists$theoreticalMax - qnorm(0.975) * maxLists$SE
  maxLists$upperbound = maxLists$theoreticalMax + qnorm(0.975) * maxLists$SE
  dfMaker = data.frame(Year = years,
                       Actual = unlist(lapply(cityListWithChanges, function(df) max(df$Actual))),
                       Theoretical = unlist(maxLists$theoreticalMax),
                       SE = unlist(maxLists$SE),
                       lowerbound = unlist(maxLists$lowerbound),
                       upperbound = unlist(maxLists$upperbound))
}

findMax = function(cityList) {
  cityList$Ratio = cityList$SETheoretical / cityList$Theoretical
  cityList$Ratio2 = cityList$SETheoretical / cityList$Actual
  ratioLimit = 0.05
  seHardLimit = 7.5
  #Ratios must not be -Inf or exceed a certain threshold.
  #SE must be beneath the limit given prior.
  truncatedList = subset(cityList, (Ratio != -Inf & Ratio2 != -Inf
                                    & Ratio <= ratioLimit & Ratio2 <= ratioLimit 
                                    & SETheoretical <= seHardLimit))
  maxVal = max(truncatedList$Theoretical)
  SEVal = truncatedList[which(truncatedList$Theoretical == maxVal),]$SETheoretical
  findMax = list(theoreticalMax = maxVal, SE = SEVal)
}

plotTheoretical = function(cityYearList) {
  cityYearList$Ratio = cityYearList$SETheoretical / cityYearList$Theoretical
  cityYearList = subset(cityYearList, Ratio != -Inf)
  ggplot(data = cityYearList, aes(x = Threshold, y = Ratio)) +
    geom_point()
}

subtitleMaker = function(name, subtitle) {
  name = sub(" for Public Transit", "", name)
  name = sub(" for Cars", "", name)
  if (subtitle == "general") {
    if (name != "US") {
      subtitleString = paste0("This data contains all commuter data in ", name, ".")
    }
    else {
      subtitleString = paste0("This data contains all commuter data in the United States.")
    }
  }
  else {
    subtitleString = paste0("This data contains all commuters using ", subtitle, " in ")
    if (name != "US") {
      subtitleString = paste0(subtitleString, name, ".")
    }
    else {
      subtitleString = paste0(subtitleString, "the United States.")
    }
  }
  subtitleMaker = subtitleString
}

cityPlotMaxByYear <- function(maxList, name, subtitle, withCI = FALSE) {
  maxList2 = maxList %>%
    pivot_longer(c(Actual, Theoretical), names_to = "Criteria", values_to = "Value")
  if (withCI) {
    maxVal = max(maxList2$Value, maxList2$upperbound)
  }
  else {
    maxVal = max(maxList2$Value)
  }
  maxVal2 = maxVal - (maxVal %% 20) + 20
  minVal = 120
  titleString = paste("Projected and Sample Maximum Commute Times in", name, "by Year")
  subtitleString = subtitleMaker(name, subtitle)
  maxPlot = ggplot(maxList2, aes(x = Year, y = Value, color = Criteria)) +
    geom_line() + 
    geom_point() + 
    labs(x = "Year", y = "Maximum Commute Time to Work (in minutes)", 
         title = titleString, subtitle = subtitleString) +
    scale_y_continuous(limits = c(minVal, maxVal2), breaks = c(seq(minVal, maxVal2, 20))) +
    scale_x_continuous(breaks = unique(maxList2$Year)) +
    theme_bw()
  if (withCI) {
    maxPlot = maxPlot +     
      geom_errorbar(aes(ymin = lowerbound, ymax = upperbound)) +
      labs(caption = "Error bars are the 95% Confidence Intervals.")
  }
  cityPlotMaxByYear = maxPlot
}

#This is a function to plot all years
cityplotsSEByYear <- function(transposedList, name, subtitle) {
  titleString = paste("Theoretical Standard Errors in", name, "by Threshold")
  subtitleString = subtitleMaker(name, subtitle)
  sePlot = transposedList %>%
    bind_rows(.id = "source") %>%
    filter(is.finite(SETheoretical)) %>%
    ggplot(aes(x = Threshold, y = SETheoretical, color = source)) +
    geom_line() +
    geom_point() +
    labs(y = "Standard Error (Theoretical)", title = titleString,
         subtitle = subtitleString) +
    scale_y_log10()
  cityplotsSEByYear = sePlot
}

makePlots <- function(citiesList, years, plotType) {
  cityMaxes <- lapply(citiesList, function(x) dfMaker(x,years))
  plotsSE = list()
  plotsMax = list()
  plotTypes = c("general", "public transit", "cars")
  for (i in 1:length(citiesList)) {
    cityName = names(citiesList)[i]
    cityName = sub("_", " ", cityName)
    if ((plotType == plotTypes[2]) || (plotType == plotTypes[3])) {
      if (plotType == plotTypes[2]) {
        temp = sub("PublicTransit", "", cityName)
        cityName = paste(temp, "for Public Transit")
      }
      else {
        temp = sub("Cars", "", cityName)
        cityName = paste(temp, "for Cars")
      }
    }
    plotsSE[[i]] = cityplotsSEByYear(citiesList[[i]], cityName, plotType)
    plotsMax[[i]] = cityPlotMaxByYear(cityMaxes[[i]], cityName, plotType)
  }
  names(plotsSE) = names(citiesList)
  names(plotsMax) = names(citiesList)
  makePlots = list(Max = plotsMax, SE = plotsSE, maxList = cityMaxes)
}

#Function to view created plots from generated list with minimal hassle.
viewPlot = function(plotList, type = "Max", city = "all") {
  #Extracting plot type (max or SE)
  if (type == "SE") {
    plotType = plotList$SE
  }
  else {
    plotType = plotList$Max
  }
  #Getting city plot
  plotNames = names(plotType)
  cityNames = stringCuts(plotNames)
  if (city == "all") {
    for (i in 1:length(plotType)) {
      print(plotType[i])
    }
  }
  else if (city %in% cityNames) {
    i = which(cityNames == city)
    print(plotType[i])
  }
  else {
    print("City Name does not match with known cities. Printing US plot.")
    print(plotType[1])
  }
}

stringCuts = function(cityNames) {
  temp = cityNames
  removeStrings = c("PublicTransit", "Cars")
  for (i in 1:length(temp)) {
    for (j in 1:length(removeStrings)) {
      temp[i] = sub(removeStrings[j], "", temp[i])
    }
  }
  stringCuts = temp
}

stringMaker = function(cityName) {
  copied = rep(cityName, 3)
  copied[2] = paste0(cityName, "Cars")
  copied[3] = paste0(cityName, "PublicTransit")
  stringCorrector = copied
}

savePlots = function(plotList) {
  maxes = plotList$Max
  SEs = plotList$SE
  for (i in 1:length(maxes)) {
    name = names(maxes)[i]
    saveString = paste0("maxPlots/", name, ".png")
    ggsave(saveString, plot = maxes[i], width = 18, height = 10)
  }
  for (i in 1:length(SEs)) {
    name = names(SEs)[i]
    saveString = paste0("sePlots/", name, ".png")
    ggsave(saveString, plot = SEs[i], width = 18, height = 10)
  }
}

#Plot Types
plotTypes = c("general", "public transit", "cars")
#Setup for all three values
citiesList <- readRDS("data/cities.rds")
yearsCities = as.numeric(names(readRDS("data/years.rds")))
transitList <- readRDS("data/citiesPublicTransit.rds")
yearsTransit = as.numeric(names(readRDS("data/yearsPublicTransit.rds")))
carsList <- readRDS("data/citiesCars.rds")
yearsCars = as.numeric(names(readRDS("data/yearsCars.rds")))
minCities = minActual(citiesList)
minTransit = minActual(transitList)
minCars = minActual(carsList)
#Plots for all commuters
cityPlots = makePlots(citiesList, yearsCities, plotTypes[1])
#Plots for all people using public transit
transitPlots = makePlots(transitList, yearsTransit, plotTypes[2])
#Plots for all people using cars
carPlots = makePlots(carsList, yearsCars, plotTypes[3])
#Example plot for SE
exampleSEPlot = cityplotsSEByYear(list("2005" = citiesList$US$`2005`), "US", "general")

#Method to view median SE of each city and year
medianCitySE = function(cityList) {
  medianCitySEList = list()
  for (i in 1:length(citiesList)) {
    medianCitySEList[[i]] = (mean(unlist(lapply(citiesList[[i]], function(x) median(x$SETheoretical)))))
  }
  names(medianCitySEList) = names(cityList)
  medianCitySE = medianCitySEList
}

#Saving plots
savePlots(cityPlots)
savePlots(transitPlots)
savePlots(carPlots)
