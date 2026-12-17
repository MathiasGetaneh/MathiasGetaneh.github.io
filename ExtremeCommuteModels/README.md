# Modeling Extreme Commutes
## Data Summary
 The data was sourced from the American Community Survey, also known as the ACS, from 2005-2019 and 2021-2024. This dataset contained approximately 3 million records per year. 

## Cities Chosen
This dataset had limited location specificity, due to privacy concerns. The ACS only goes down to the county level, and each county had to have at least 100,000 people to be read as its own county instead of merged with other counties for privacy reasons. As such, there were a limited number of cities available for selection due to most cities in the US not being independent cities, and therefore being hard to distinguish from the county. There were 5 cities chosen.

The cities placed on a map of the United States are shown below.
- New York City, NY
- Philadelphia, PA
- Washington, DC
- Denver, CO
- San Francisco, CA

![image](/ModelingExtremeCommutes/images/usMap.png)


## Methodology
Data was sourced from the US Census Bureau API, which contained data from the ACS, and saved in a CSV format using R. Data was modeled using the Generalized Pareto Distribution and the eva package to find the theoretical maximum commute in minutes. Theoretical maximums were found for the overall commuter population, drivers, and public transit users. These were then plotted on a yearly basis for each city.

## Findings
There was a large dropoff around 2008-2010, likely due to the Great Recession causing changes in people's transit habits. There was generally an increase in maximum commute times in the late 2010s, which correlated to news of population growth along with underinvestment in infrastructure across US Cities. The dropoff in 2021 correlates to the pandemic lockdowns reducing extreme commutes among wealthier workers, who were more likely to transit to remote work.

![image](/ModelingExtremeCommutes/images/US.png)

![image](/ModelingExtremeCommutes/images/USCars.png)

![image](/ModelingExtremeCommutes/images/USPublicTransit.png)

Pictures for specific cities are available below.

NYC: 

![image](/ModelingExtremeCommutes/images/NYC.png)

![image](/ModelingExtremeCommutes/images/NYCCars.png)

![image](/ModelingExtremeCommutes/images/NYCPublicTransit.png)

Philadelphia:

![image](/ModelingExtremeCommutes/images/Philadelphia.png)

![image](/ModelingExtremeCommutes/images/PhiladelphiaCars.png)

![image](/ModelingExtremeCommutes/images/PhiladelphiaPublicTransit.png)

DC:

![image](/ModelingExtremeCommutes/images/DC.png)

![image](/ModelingExtremeCommutes/images/DCCars.png)

![image](/ModelingExtremeCommutes/images/DCPublicTransit.png)

Denver:

![image](/ModelingExtremeCommutes/images/Denver.png)

![image](/ModelingExtremeCommutes/images/DenverCars.png)

![image](/ModelingExtremeCommutes/images/DenverPublicTransit.png)

San Francisco:

![image](/ModelingExtremeCommutes/images/San_Francisco.png)

![image](/ModelingExtremeCommutes/images/San_FranciscoCars.png)

![image](/ModelingExtremeCommutes/images/San_FranciscoPublicTransit.png)


[See the Code](https://github.com/MathiasGetaneh/MathiasGetaneh.github.io/tree/main/ModelingExtremeCommutes)

[Back to Home](https://mathiasgetaneh.github.io/)