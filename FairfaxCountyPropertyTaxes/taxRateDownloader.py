# -*- coding: utf-8 -*-
"""
Created on Tue May 26 17:13:33 2026

@author: mathi
"""

import camelot
import pandas as pd
import requests

PDF_URL = "https://www.fairfaxcounty.gov/taxes/sites/taxes/files/Assets/Documents/PDF/real-estate/2026-tax-fee-table-compliant.pdf"
PDF_FILE = "2026-tax-fee-table-compliant.pdf"
OUTPUT_CSV = "fairfax_2026_tax_fee_table.csv"

# ------------------------------------------------------------
# Download PDF
# ------------------------------------------------------------
response = requests.get(PDF_URL)
response.raise_for_status()

with open(PDF_FILE, "wb") as f:
    f.write(response.content)

# ------------------------------------------------------------
# Extract tables from all pages
# ------------------------------------------------------------
tables = camelot.read_pdf(
    PDF_FILE,
    pages="all",
    flavor="lattice",
    split_text = True
)

# ------------------------------------------------------------
# Combine all extracted tables
# ------------------------------------------------------------
dfs = []
headerAdded = False

for table in tables:
    df = table.df
    if (headerAdded == False):
        df_no_header = df
        df_no_header.iloc[0,0] = 'Tax District'
        df_no_header.iloc[0,4] = 'Water Fee'
        df_no_header.iloc[0,5] = 'Refuse Fee'
        headerAdded = True
    else:
        df_no_header = df.iloc[1:].reset_index(drop=True)
    dfs.append(df_no_header)

combined = pd.concat(dfs, ignore_index=True)

# ------------------------------------------------------------
# Remove unwanted rows
# ------------------------------------------------------------
remove_patterns = [
    "FAIRFAX COUNTY / DEPARTMENT OF TAX ADMINISTRATION",
    "REAL ESTATE TAX RATE / FEE TABLE FOR TAX YEAR 2026",
    "Tax,,,,Water,Refuse",
    "District,District Name,Fund Name,Tax Rate,Fee *,Fee"
]

def row_to_string(row):
    return ",".join([str(x).strip() for x in row])

mask = combined.apply(
    lambda row: not any(
        pattern in row_to_string(row)
        for pattern in remove_patterns
    ),
    axis=1
)

cleaned = combined[mask]

# ------------------------------------------------------------
# Optional: remove completely empty rows
# ------------------------------------------------------------
cleaned = cleaned[
    cleaned.apply(
        lambda row: any(str(cell).strip() for cell in row),
        axis=1
    )
]

# ------------------------------------------------------------
# Write cleaned CSV
# ------------------------------------------------------------
cleaned.to_csv(OUTPUT_CSV, index=False, header=False)

print(f"Saved cleaned CSV to: {OUTPUT_CSV}")