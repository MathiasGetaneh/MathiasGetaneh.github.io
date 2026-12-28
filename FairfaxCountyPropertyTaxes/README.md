# Property Taxes in Fairfax County
## Goal
This project was made on the onset of Fairfax County announcing mixed-use plans for multiple locations within Fairfax County as of Summer 2026. The goal was to see how much properties are worth in each general location in Fairfax County.

## Data Summary
Data was sourced from multiple sources. The tax dataset made consisted of three sources, which were combined and altered into new data sources: [Assessed Values](https://data.virginia.gov/dataset/tax-administrations-real-estate-assessed-values), [Legal Data](https://data.virginia.gov/dataset/tax-administrations-real-estate-legal-data), and [Parcels Data](https://data.virginia.gov/dataset/tax-administrations-real-estate-parcels-data), all of which contained property tax data for every parcel in Fairfax County as of tax year 2026. These datasets included multiple avenues of information, mentioned below.

- Assessed Values
- Parcel ID
- Size of Parcel
- Zip Code
- City
- Tax District

The property tax rates were extracted from a PDF containing the taxes for every tax district in Fairfax County, found [here](https://www.fairfaxcounty.gov/taxes/sites/taxes/files/Assets/Documents/PDF/real-estate/2026-tax-fee-table-compliant.pdf), and extracted using camelot in Python. Location data was found in GeoJSON files, with both [Census-Designated Places](https://odgavaprod.ogopendata.com/dataset/census-2020-designated-places) and [Zip Codes](https://odgavaprod.ogopendata.com/dataset/zip-codes) being found for this purpose.

## Data Exploration
The three tax datasets mentioned prior, as well as the tax rates, were combined in order to calculate the property taxes owed by each property. This takes all mentioned taxes on property 

## Methodology
Python was used for the entire workflow of this project. The tax rate downloader was run first, due to its necessity in calculating property values. This took a PDF file containing the tax rates for every location, and through extraction and cleaning turned it into a CSV file that was able to be used in calculating property taxes for the role. 

All tax data was collected in a CSV format, and cleaned to remove extraneous rows unnecessary to processing. This tax data was joined together using the parcel IDs, which were constant across all datasets regarding taxes. This was also joined with the tax rates based on the tax district, giving us a complete dataset for processing after further cleaning and standardization was done. Property taxes were calculated both for the parcel generally and by tax paid per acre.

Data was aggregated by location, with multiple different avenues to this done. Locations included by city and by Zip Code. Aggregations were of both how much property tax was paid by each location, and of how much each location paid in property tax per acre. 

## Findings
The resulting aggregations were plotted both on a real map and using bar plots. The bar plots depict each city, and depict property taxes paid by each city, the average property tax paid per acre, the average property tax paid per property, and the average property tax paid per property excluding exceptions.

![image](/FairfaxCountyPropertyTaxes/images/totalTaxPaidByCity.png)

![image](/FairfaxCountyPropertyTaxes/images/totalTaxPaidByCityPerAcre.png)

![image](/FairfaxCountyPropertyTaxes/images/totalTaxPaidByCityPerProperty.png)

![image](/FairfaxCountyPropertyTaxes/images/totalTaxPaidByCityPerPropertyExcludingZeroes.png)

The maps depicting cities are below, and show both the total property taxes paid and property tax paid per acre for each city in Fairfax County.

![image](/FairfaxCountyPropertyTaxes/images/PropertyTaxTotalCity.png)

![image](/FairfaxCountyPropertyTaxes/images/PropertyTaxByAcreCity.png)

The maps depicting Zip Codes are below, and show both the total property taxes paid and property tax paid per acre for each Zip Code in Fairfax County.

![image](/FairfaxCountyPropertyTaxes/images/PropertyTaxTotalZip.png)

![image](/FairfaxCountyPropertyTaxes/images/PropertyTaxByAcreZip.png)

As can be seen here, the places that paid the most in property taxes were places such as Mclean or Alexandria. However, the place that paid the most per acre was Merrifield, which contains places such as the Mosaic District, while the highest payers such as Mclean and Alexandria both paid far less per acre. Due to the tax rates being very similar, this likely means that locations such as Mclean and Alexandria are underutilized economically due to their low tax revenue per acre. This may be addressed in the future by Fairfax County by attempted redevelopment plans to make these locations bigger economic hubs, increasing property values and the taxes by extension. It could also be the case that there is a large number of residential single-family homes and/or low-value commercial properties in the area, and few high-value and dense commercial properties, which would lower overall property taxes.

[See the Code](https://github.com/MathiasGetaneh/MathiasGetaneh.github.io/tree/main/FairfaxCountyPropertyTaxes)

[Back to Home](https://mathiasgetaneh.github.io/)