## Overview
This project demonstrates how to clean and standardize raw country/city data using MySQL.  
The main goals are:
- Remove duplicates
- Fix inconsistent casing
- Remove unwanted characters
- Standardize region and sub-region names

---

## Repository Structure
- `clean_countries.sql` → main SQL script with all cleaning steps  
- `countries_raw.csv` → example raw dataset  
- `README.md` → project documentation  

---

## Cleaning Steps
1. Remove special characters with `REGEXP_REPLACE`.
2. Trim and collapse extra spaces.
3. Capitalize names using a custom `PROPER_CASE()` function.
4. Remove duplicate rows using `ROW_NUMBER()`.
5. Standardize region and sub-region names.

---

## How to Run
1. Import the dataset into MySQL Workbench.
2. Run the script `clean_countries.sql` step by step.
3. Check the comments in the script for detailed explanations.

---

## 🙏 Acknowledgements
Thanks for reviewing my first data cleaning project. Feedback is always welcome!