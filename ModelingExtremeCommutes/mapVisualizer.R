library(ggplot2)
library(maps)
map = map_data("state")
us_cities = us.cities
desired_cities = c("Philadelphia PA",
                   "Denver CO",
                   "San Francisco CA",
                   "New York NY",
                   "WASHINGTON DC")
cities = subset(us_cities, name %in% desired_cities)
cities$city = cities$name
for (i in 1:nrow(cities)) {
  cityName = ""
  if (cities$name[i] == "WASHINGTON DC") {
    cityName = "Washington, DC"
  }
  else {
    stringA = paste0(" ", cities$country.etc[i])
    stringB = paste0(", ", cities$country.etc[i])
    cityName = sub(stringA, stringB, cities$name[i])
  }
  cities$city[i] = cityName
}

usMap = ggplot() + 
  geom_polygon(data = map, 
               mapping = aes(long, lat, group = group), 
               fill = "white", 
               color = "darkgrey") + 
  geom_point(data = cities,
             mapping = aes(long, lat),
             color = "red") + 
  geom_text(data = cities,
            mapping = aes(long, lat, label = city),
            vjust = -1, 
            size = 3.5,
            color = "black") +
  labs(caption = "This plot was generated in R using the ggplot2 and maps packages.") +
  theme_void() +
  theme(plot.caption = element_text(size = 14))
usMap
ggsave("usMap.png", usMap, width = 18, height = 10)
