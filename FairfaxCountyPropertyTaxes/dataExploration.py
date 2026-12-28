# -*- coding: utf-8 -*-
"""
Created on Sat May 23 16:13:23 2026

@author: mathi
"""

import pandas as pd  # for data frame creation
import numpy as np
# import graphing library
import matplotlib.pyplot as plt
import seaborn as sns
#import numpy as np # for numeric library

#Importing data
assessedValues = pd.read_csv("Tax_Administration_s_Real_Estate_-_Assessed_Values.csv")
parcelData = pd.read_csv("Tax_Administration_s_Real_Estate_-_Parcel_Data.csv")
legalData = pd.read_csv("Tax_Administration_s_Real_Estate_-_Legal_Data.csv")
#Data from extracted file of tax rates
taxData = pd.read_csv("fairfax_2026_tax_fee_table.csv")
#taxData.groupby('Tax District')['Tax Rate'].max()
#Cleaning datasets
assessedValues = assessedValues.drop(['OBJECTID'], axis = 1)
parcelData = parcelData.drop(['OBJECTID', 'TAXYR'], axis = 1)
legalData = legalData.drop(['OBJECTID', 'TAXYR', 'TAXDIST_DESC','ESRI_OID','CreationDate', 'Creator', 'EditDate', 'Editor'], axis = 1)
#Cleaning and preparing tax data
#Removing dollar signs from fees
taxData['Water Fee'] = taxData['Water Fee'].str.replace('$','')
taxData['Refuse Fee'] = taxData['Refuse Fee'].str.replace('$','')
taxDict = {
    'Tax Rate': "float64",
    'Water Fee': "float64",
    'Refuse Fee': "float64",
    }
taxData = taxData.astype(taxDict)
#Replacing nans in fees with 0
taxData['Water Fee'] = taxData['Water Fee'].replace(np.nan,0)
taxData['Refuse Fee'] = taxData['Refuse Fee'].replace(np.nan,0)
#Calculating taxes for each district
taxDistrictData = pd.DataFrame(taxData['Tax District'].unique(), columns = ['TAXDIST'])
index = 0
for district in taxDistrictData['TAXDIST']:
    temp = taxData[taxData['Tax District'] == district]
    taxDistrictData.loc[index, 'RATE'] = temp['Tax Rate'].max()/100
    taxDistrictData.loc[index, 'FEES'] = temp['Water Fee'].sum() + temp['Refuse Fee'].sum()
    index = index + 1

#Merging data into complete information
completeParcelData = assessedValues.merge(parcelData, how = 'inner', on = 'PARID')
completeParcelData = completeParcelData.merge(legalData, how = 'inner', on = 'PARID')
completeParcelData = completeParcelData.merge(taxDistrictData, how = 'inner', on = 'TAXDIST')
#Standardizing PARID
parID = completeParcelData['PARID']
#00 is used as a placeholder if no block data is given
parID = parID.apply(lambda x: x.replace('  ', '00'))
#Removing all other spaces
parID = parID.apply(lambda x: x.replace(' ', ''))
#Reapplying spaces in a standardized manner
parID = parID.apply(lambda x: x[:4] + ' ' + x[4:6] + ' ' + x[6:8] + ' ' + x[8:12] + ' ' + x[12:])
completeParcelData['PARID'] = parID
#Adding Tax Map Number
completeParcelData.insert(loc=1, column = 'taxMap', value = parID.apply(lambda x: x.split(' ')[0]))
#Adding subdivision number
completeParcelData.insert(loc=2, column = 'subdivision', value = parID.apply(lambda x: x.split(' ')[1]))
#Adding block
completeParcelData.insert(loc=3, column = 'block', value = parID.apply(lambda x: x.split(' ')[2]))
#Adding lot
completeParcelData.insert(loc=4, column = 'lot', value = parID.apply(lambda x: x.split(' ')[3]))
#Adding sublot (some areas do not have this)
completeParcelData.insert(loc=5, column = 'sublot', value = parID.apply(lambda x: x.split(' ')[4]))
#Sorting data by tax map, subdivision, lot, and block
#Note that blocks and sublots only come when needed to avoid issues with other PARIDs, hence their lower priorities
completeParcelData = completeParcelData.sort_values(by=['TAXDIST', 'taxMap', 'subdivision', 'lot', 'block'])
#Finding number of acres left as nulls
numNullAcres = completeParcelData['ACRES'].isna().sum()
numNullSQFT = completeParcelData['SQFT'].isna().sum()
#Measuring property taxes
housingCalcs = pd.DataFrame(completeParcelData['APRTOT'])
housingCalcs['PRITOT'] = completeParcelData['PRITOT']
housingCalcs['TAXDIST'] = completeParcelData['TAXDIST']
housingCalcs['ACRES'] = completeParcelData['ACRES']
housingCalcs['SQFT'] = completeParcelData['SQFT']
#FIXME: Tax Rate is inaccurate at this time.
#FIXME: Tax Rate does not take exemptions into account.
housingCalcs['EXEMPTIONS'] = completeParcelData['FLAG4_DESC']
housingCalcs['TAXRATE'] = completeParcelData['RATE']
housingCalcs['FEES'] = completeParcelData['FEES']
housingCalcs['TotalPropertyTax'] = np.where(housingCalcs['EXEMPTIONS'] == 'No Exemption', 
                                            housingCalcs['TAXRATE']*housingCalcs['APRTOT'] + completeParcelData['FEES'],
                                            0)
#housingCalcs['TotalPropertyTax'] = housingCalcs['TAXRATE']*housingCalcs['APRTOT'] + completeParcelData['FEES']
housingCalcs['TaxPerAcre'] = housingCalcs['TotalPropertyTax']/housingCalcs['ACRES']
#Note: 1 Acre = 43560 ft^2
housingCalcs['TaxPer43560SqFt'] = housingCalcs['TotalPropertyTax']/(housingCalcs['SQFT']/43560)
#Filtering taxes to find property tax (removes all NAs, as all possible property taxes were calculated)
housingCalcs['TaxPerAcreAll'] = housingCalcs[['TaxPerAcre', 'TaxPer43560SqFt']].max(axis = 1)
housingCalcs['TaxPerAcreAll'] = housingCalcs['TaxPerAcreAll'].replace(np.nan,0)
#Calculating previous year's taxes as well (tax rates also change)
#These may or may not be used later.
#housingCalcs['PRITAXRATE'] = 0.011225
#housingCalcs['PriTotalPropertyTax'] = housingCalcs['PRITAXRATE']*housingCalcs['PRITOT']
#housingCalcs['PriTaxPerAcre'] = housingCalcs['PriTotalPropertyTax']/housingCalcs['ACRES']
#housingCalcs['PriTaxPer43560SqFt'] = housingCalcs['PriTotalPropertyTax']/(housingCalcs['SQFT']/43560)
#housingCalcs['PriTaxPerAcreAll'] = housingCalcs[['PriTaxPerAcre', 'PriTaxPer43560SqFt']].max(axis = 1)
#Removing duplicate data
completeParcelData = completeParcelData.drop(columns = ['RATE','FEES'])
#Adding calculated data to original dataframe
completeParcelData.insert(loc=10, column = 'TAXRATE', value = housingCalcs['TAXRATE'])
completeParcelData.insert(loc=11, column = 'FEES', value = housingCalcs['FEES'])
completeParcelData.insert(loc=12, column = 'PROPERTYTAX', value = housingCalcs['TotalPropertyTax'])
completeParcelData.insert(loc=13, column = 'TAXPERACRE', value = housingCalcs['TaxPerAcreAll'])
#completeParcelData.insert(loc=16, column = 'PRITAXRATE', value = housingCalcs['PRITAXRATE'])
#completeParcelData.insert(loc=17, column = 'PRIPROPERTYTAX', value = housingCalcs['PriTotalPropertyTax'])
#completeParcelData.insert(loc=18, column = 'PRITAXPERACRE', value = housingCalcs['PriTaxPerAcreAll'])

#Finding average taxes by tax district
taxByDistrict = pd.DataFrame(completeParcelData['TAXDIST'].unique(), columns = ['TAXDIST'])
index = 0
for district in taxByDistrict['TAXDIST']:
    temp = completeParcelData[completeParcelData['TAXDIST'] == district]
    taxByDistrict.loc[index, 'TotalTax'] = temp['PROPERTYTAX'].sum()
    taxByDistrict.loc[index, 'AverageTax'] = temp['PROPERTYTAX'].mean()
    temp2 = temp[temp['PROPERTYTAX'] > 0]
    taxByDistrict.loc[index, 'AverageTaxExcludingZeroes'] = temp2['PROPERTYTAX'].mean()
    #Note: TAXPERACRE has issues with overflow. 
    #These issues were overcome by finding the means of the whole numbers and decimals separately.
    taxByDistrict.loc[index, 'TaxByAcre'] = np.mean(temp['TAXPERACRE']//1)+np.mean(temp['TAXPERACRE']%1)
    temp2 = temp2[temp2['TAXPERACRE'] > 0]
    taxByDistrict.loc[index, 'TaxByAcreExcludingZeroes'] = np.mean(temp2['TAXPERACRE']//1)+np.mean(temp2['TAXPERACRE']%1)
    taxByDistrict.loc[index, 'NumProperties'] = len(temp)
    taxByDistrict.loc[index, 'NumZeroProperties'] = len(temp[temp['PROPERTYTAX'] == 0])
    index = index + 1

#Finding average taxes by tax map
taxByMap = pd.DataFrame(completeParcelData['taxMap'].unique(), columns = ['taxMap'])
index = 0
for district in taxByMap['taxMap']:
    temp = completeParcelData[completeParcelData['taxMap'] == district]
    taxByMap.loc[index, 'TotalTax'] = temp['PROPERTYTAX'].sum()
    taxByMap.loc[index, 'AverageTax'] = temp['PROPERTYTAX'].mean()
    temp2 = temp[temp['PROPERTYTAX'] > 0]
    taxByMap.loc[index, 'AverageTaxExcludingZeroes'] = temp2['PROPERTYTAX'].mean()
    #Note: TAXPERACRE has issues with overflow. 
    #These issues were overcome by finding the means of the whole numbers and decimals separately.
    taxByMap.loc[index, 'TaxByAcre'] = np.mean(temp['TAXPERACRE']//1)+np.mean(temp['TAXPERACRE']%1)
    temp2 = temp2[temp2['TAXPERACRE'] > 0]
    taxByMap.loc[index, 'TaxByAcreExcludingZeroes'] = np.mean(temp2['TAXPERACRE']//1)+np.mean(temp2['TAXPERACRE']%1)
    taxByMap.loc[index, 'NumProperties'] = len(temp)
    taxByMap.loc[index, 'NumZeroProperties'] = len(temp[temp['PROPERTYTAX'] == 0])
    index = index + 1
    
#Finding average taxes by census-designated place
taxByPlace = pd.DataFrame(completeParcelData['CITYNAME'].unique(), columns = ['CITYNAME'])
index = 0
for city in taxByPlace['CITYNAME']:
    temp = completeParcelData[completeParcelData['CITYNAME'] == city]
    taxByPlace.loc[index, 'TotalTax'] = temp['PROPERTYTAX'].sum()
    taxByPlace.loc[index, 'AverageTax'] = temp['PROPERTYTAX'].mean()
    temp2 = temp[temp['PROPERTYTAX'] > 0]
    taxByPlace.loc[index, 'AverageTaxExcludingZeroes'] = temp2['PROPERTYTAX'].mean()
    #Note: TAXPERACRE has issues with overflow. 
    #These issues were overcome by finding the means of the whole numbers and decimals separately.
    taxByPlace.loc[index, 'TaxByAcre'] = np.mean(temp['TAXPERACRE']//1)+np.mean(temp['TAXPERACRE']%1)
    temp2 = temp2[temp2['TAXPERACRE'] > 0]
    taxByPlace.loc[index, 'TaxByAcreExcludingZeroes'] = np.mean(temp2['TAXPERACRE']//1)+np.mean(temp2['TAXPERACRE']%1)
    taxByPlace.loc[index, 'NumProperties'] = len(temp)
    taxByPlace.loc[index, 'NumZeroProperties'] = len(temp[temp['PROPERTYTAX'] == 0])
    index = index + 1

#Finding average taxes by census-designated place
taxByZIP = pd.DataFrame(completeParcelData['ZIP1'].unique(), columns = ['ZIP1'])
index = 0
for zipcode in taxByZIP['ZIP1']:
    temp = completeParcelData[completeParcelData['ZIP1'] == zipcode]
    taxByZIP.loc[index, 'TotalTax'] = temp['PROPERTYTAX'].sum()
    taxByZIP.loc[index, 'AverageTax'] = temp['PROPERTYTAX'].mean()
    temp2 = temp[temp['PROPERTYTAX'] > 0]
    taxByZIP.loc[index, 'AverageTaxExcludingZeroes'] = temp2['PROPERTYTAX'].mean()
    #Note: TAXPERACRE has issues with overflow. 
    #These issues were overcome by finding the means of the whole numbers and decimals separately.
    taxByZIP.loc[index, 'TaxByAcre'] = np.mean(temp['TAXPERACRE']//1)+np.mean(temp['TAXPERACRE']%1)
    temp2 = temp2[temp2['TAXPERACRE'] > 0]
    taxByZIP.loc[index, 'TaxByAcreExcludingZeroes'] = np.mean(temp2['TAXPERACRE']//1)+np.mean(temp2['TAXPERACRE']%1)
    taxByZIP.loc[index, 'NumProperties'] = len(temp)
    taxByZIP.loc[index, 'NumZeroProperties'] = len(temp[temp['PROPERTYTAX'] == 0])
    index = index + 1

#Graphing total taxes by place
#FIXME: These tax rankings will need to be cleaned and ranked accordingly
taxByPlace2 = taxByPlace[taxByPlace['TotalTax'] != 9]
plt.figure(1)
sns.barplot(data = taxByPlace2, y = 'CITYNAME', x = 'TotalTax')
plt.ylabel("City")
plt.xlabel("Total Property Tax Paid")
plt.title("Total Property Tax Paid by each City in Fairfax County")
plt.savefig("totalTaxPaidByCity.png", bbox_inches = "tight")
plt.show()
#Graphing average tax per property by place
plt.figure(2)
sns.barplot(data = taxByPlace2, y = 'CITYNAME', x = 'AverageTax')
plt.ylabel("City")
plt.xlabel("Average Property Tax Paid")
plt.title("Average Property Tax Paid by each City per Property in Fairfax County")
plt.savefig("totalTaxPaidByCityPerProperty.png", bbox_inches = "tight")
plt.show()
#Graphing average tax per property by place, excluding zeroes
#FIXME: Labels and the like are off here. Add a subtitle, perhaps?
plt.figure(3)
sns.barplot(data = taxByPlace2, y = 'CITYNAME', x = 'AverageTaxExcludingZeroes')
plt.ylabel("City")
plt.xlabel("Average Property Tax Paid")
plt.suptitle("Average Property Tax Paid by each City per Property in Fairfax County")
plt.title("Excludes properties with no taxes")
plt.savefig("totalTaxPaidByCityPerPropertyExcludingZeroes.png", bbox_inches = "tight")
plt.show()
#Graphing average tax per acre by place
plt.figure(4)
sns.barplot(data = taxByPlace2, y = 'CITYNAME', x = 'TaxByAcre')
plt.ylabel("City")
plt.xlabel("Average Property Tax Paid Per Acre")
plt.title("Average Property Tax Paid by each City per Acre in Fairfax County")
plt.savefig("totalTaxPaidByCityPerAcre.png", bbox_inches = "tight")
plt.show()




#Extra exploration
richmondHWWalmart = completeParcelData[(completeParcelData['TAXDIST'] == '6T100') & (completeParcelData['ADRNO'] == 6303)]

#Saving special files to CSV format
completeParcelData.to_csv('completeParcelData.csv', index = False)
taxByDistrict.to_csv('taxByDistrict.csv', index = False)
taxByMap.to_csv('taxByMap.csv', index = False)
taxByPlace.to_csv("taxByPlace.csv", index = False)
taxByZIP.to_csv("taxByZIP.csv", index = False)