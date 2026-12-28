# -*- coding: utf-8 -*-
"""
Created on Sun Jun  7 16:28:36 2026

@author: mathi
"""


import pandas as pd  # for data frame creation
import numpy as np
import geopandas as gpd
import matplotlib.pyplot as plt

#Importing data
completeParcelData = pd.read_csv('completeParcelData.csv', low_memory=False)
taxByDistrict = pd.read_csv('taxByDistrict.csv')
taxByMap = pd.read_csv('taxByMap.csv')
taxByPlace = pd.read_csv('taxByPlace.csv')
taxByZIP = pd.read_csv('taxByZIP.csv')

#Getting map information
gdfCDP = gpd.read_file("Census_2020_Designated_Places_-1093746270575797935.geojson")
gdfCDP2 = gdfCDP
gdfCDP2["NAME"] = gdfCDP["NAME"].str.upper()
gdfZIP = gpd.read_file("ZIP_Codes_3219295887851021017.geojson")
gdfZIP2 = gdfZIP
gdfZIP2["ZIPCITY"] = gdfZIP["ZIPCITY"].str.upper()
fairfaxFalse = pd.merge(gdfZIP2, taxByPlace, left_on= "ZIPCITY", right_on= "CITYNAME")
fig, ax = plt.subplots(figsize=(10, 11))
fairfaxFalse.plot(column = "TaxByAcre", 
                  ax = ax, 
                  cmap='OrRd', 
                  edgecolor = "#f5f5f5",
                  legend = True,
                  legend_kwds={"label": "Average Property Tax Paid per Acre by City", "orientation": "vertical"})
ax.set_title("Average Property Tax Revenue Per Acre in Fairfax County by City")
ax.set_axis_off()
plt.savefig("PropertyTaxByAcreCity.png", dpi=300, bbox_inches="tight")
plt.show()
fig, ax = plt.subplots(figsize=(10, 11))
fairfaxFalse.plot(column = "TotalTax", 
                  ax = ax, 
                  cmap='OrRd', 
                  edgecolor = "#f5f5f5",
                  legend = True,
                  legend_kwds={"label": "Total Property Tax Paid by City", "orientation": "vertical"})
ax.set_title("Total Property Tax Revenue in Fairfax County by City")
ax.set_axis_off()
plt.savefig("PropertyTaxTotalCity.png", dpi=300, bbox_inches="tight")
plt.show()
fig, ax = plt.subplots(figsize=(10, 11))
fairfaxZIP = pd.merge(gdfZIP, taxByZIP, left_on= "ZIPCODE", right_on= "ZIP1")
fairfaxZIP.plot(column = "TaxByAcre", 
                ax = ax, 
                cmap='OrRd', 
                edgecolor = "#f5f5f5",
                legend = True,
                legend_kwds={"label": "Average Property Tax Paid per Acre by Zip Code", "orientation": "vertical"})
ax.set_title("Average Property Tax Revenue Per Acre in Fairfax County by Zip Code")
ax.set_axis_off()
plt.savefig("PropertyTaxByAcreZip.png", dpi=300, bbox_inches="tight")
plt.show()
fig, ax = plt.subplots(figsize=(10, 11))
fairfaxZIP.plot(column = "TotalTax", 
                ax = ax,
                cmap='OrRd', 
                edgecolor = "#f5f5f5",
                legend = True,
                legend_kwds={"label": "Total Property Tax Paid by Zip Code", "orientation": "vertical"})
ax.set_title("Total Property Tax Revenue in Fairfax County by Zip Code")
ax.set_axis_off()
plt.savefig("PropertyTaxTotalZip.png", dpi=300, bbox_inches="tight")
plt.show()
