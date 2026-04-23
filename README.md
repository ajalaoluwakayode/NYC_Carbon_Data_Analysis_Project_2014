# NYC BUILDING CARBON EMISSIONS & EFFICIENCY ANALYSIS #


## 📊 Project Overview ##

This project provides a comprehensive end-to-end analysis of New York City’s building energy efficiency and carbon footprint. Using a dataset of over 12,000 properties, I built a data pipeline to identify "carbon-intensive" outliers, analyze emission sources (Scope 1 vs. Scope 2), and audit data reporting quality across the five boroughs.

<img width="592" height="332" alt="NYC_Buildings_Emissions_Analysis_Dashboard_1" src="https://github.com/user-attachments/assets/142000ee-ca98-47ae-9dd3-3f359ac41150" />

## Key Insights: ##
**Manhattan’s Impact**: Manhattan accounts for 94% (176M MTCO2e) of the total GHG emissions in the dataset.

**Inefficiency Outliers**: Identified specific properties with a carbon intensity (per sq. ft.) over 4,000 times the city average.

**Data Reporting Gap**: Discovered a 62% reporting failure rate in water consumption metrics, highlighting significant data governance challenges.

## Technical Resources/Tools ##
- **Python (Pandas)**: Data cleaning, handling missing values, and unit standardization.[NYC_Carbon_Data_Cleaning_SQL](/01_load_data.py)

- **PostgreSQL**: Relational database management [NYC_Carbon_Data_Cleaning_SQL](/02_create_relations.sql) and complex analytical querying.[NYC_Carbon_Data_Cleaning_SQL](/04_inspect_clean_properties_table.sql)

- **SQL**: Created views to calculate custom metrics like MTCO2e per SqFt and Energy Efficiency Ratios.[NYC_Carbon_Data_cleaning_SQL](/06_nyc_emissions_analytics_script.sql)

- **Power BI**: Interactive dashboarding, DAX measure engineering, and trend analysis.

## 📈 Data Pipeline & Methodology ##
1. **Data Cleaning (Python)**
The raw NYC Benchmarking data was processed using Python to ensure consistency:
Normalization: Converted all numeric columns to appropriate floats/integers.
Handling Nulls: Identified and handled missing energy/water values to prevent skewed averages.
Formatting: Standardized borough names and property types for relational mapping.

2. **Database Engineering (PostgreSQL)**
Cleaned data was migrated to a PostgreSQL environment to perform high-performance analysis:
Feature Engineering: Created a SQL View to calculate Carbon Intensity (Total GHG / Square Footage) and Energy Ratios (Source vs. Site energy).
Aggregation: Grouped data by borough and property use to identify macro-trends across the city.

3. **Business Intelligence (Power BI)**
I developed a 2-page executive dashboard to visualize findings:
Efficiency Analysis: A scatter plot with trend lines to identify "Green Heroes" (efficient large buildings) vs. "Carbon Outliers."
Operational Deep-Dive: 100% stacked bar charts comparing Scope 1 (Direct) vs. Scope 2 (Indirect) emissions.
Data Quality Audit: Custom KPI cards and filters to track missing water and energy data.

<img width="592" height="332" alt="NYC_Buildings_Emissions_Analysis_Dashboard_1" src="https://github.com/user-attachments/assets/142000ee-ca98-47ae-9dd3-3f359ac41150" />
<img width="589" height="331" alt="NYC_Buildings_Emissions_Analysis_Dashboard_2" src="https://github.com/user-attachments/assets/61307c19-2ddb-4fbf-a2fc-40711e3b575c" />

## 📌 Data Insights & Findings ##
After conducting a multi-stage analysis of the building emissions data, the following key insights were uncovered:

- **Geographic Concentration of Emissions**: While the dataset covers all five boroughs, Manhattan is the primary driver of NYC’s carbon footprint, accounting for a massive 94% of total greenhouse gas emissions (176M MTCO2e). This suggests that city-wide decarbonization efforts should be disproportionately focused on Manhattan’s high-density commercial infrastructure.

- **Operational Inefficiency & Outliers**: Using a custom-engineered Carbon Intensity metric (MTCO2e per SqFt), I identified significant performance gaps. Buildings such as "The Door" and the "Haier America Building" emerged as extreme outliers, with emissions intensity reaching over 700 MTCO2e per SqFt—vastly exceeding the city average of 0.15. This highlights a critical need for targeted energy audits in older, high-intensity structures.

- **Decarbonization Source Analysis**: The data reveals a distinct split in emission sources. Older residential boroughs show a higher reliance on Scope 1 (Direct) emissions from on-site fuel combustion (boilers), while Manhattan shows a higher ratio of Scope 2 (Indirect) emissions. This indicates that Manhattan’s path to "Net Zero" is heavily dependent on the greening of the external electrical grid.

- **Data Governance & Reporting Gaps**: A significant finding was the lack of data integrity regarding water usage. Over 62% of properties (8,224 buildings) failed to report water metrics or reported "0" values. This identifies a major compliance gap that hinders a holistic "Water-Energy Nexus" analysis and suggests a need for stricter reporting enforcement.

## Conclusion ##
This project demonstrates the power of a modern data stack in tackling complex urban sustainability challenges. By moving from raw, messy CSV data to an interactive BI solution, I transformed thousands of rows of environmental records into a clear roadmap for emission reduction.

Beyond the technical execution of Python, SQL, and Power BI, this analysis provides actionable intelligence: it pinpoints exactly where New York City’s carbon problem is concentrated and exposes where data reporting must improve to meet future climate goals. This framework is not just a look back at 2014, but a scalable model that can be applied to any modern city aiming to use data-driven insights to reach Net Zero.

## 📊 Data Source ##
The dataset was sourced from **NYC Open Data** (https://data.cityofnewyork.us/Environment/Energy-and-Water-Data-Disclosure-for-Local-Law-84-/nbun-wekj/about_data), specifically the *LL84 Citywide Benchmarking Data*. It includes building characteristics, energy consumption, and emissions data.
