/*This SQL script is designed to clean the energy_metrics, water_metrics, costs, and data_quality_flags tables 
 1. Replaced 'Not Available' values with NULL.
 2. Changed the data type of the year_ending columns from TEXT to DATE.
 3. Changed the data type of the relevant columns from TEXT to DOUBLE PRECISION to allow for numerical calculations and analyses.*/
--The below UPDATE statement replaces 'Not Available' values with NULL in the energy_metrics table for the relevant columns. 
--This allows for more accurate calculations and analyses, as NULL values will be ignored in aggregate functions.
UPDATE energy_metrics
SET site_energy_use_kbtu = NULLIF(site_energy_use_kbtu, 'Not Available'),
    source_energy_use_kbtu = NULLIF(source_energy_use_kbtu, 'Not Available'),
    natural_gas_use_kbtu = NULLIF(natural_gas_use_kbtu, 'Not Available'),
    total_ghg_emissions_metric_tons_co2e = NULLIF(
        total_ghg_emissions_metric_tons_co2e,
        'Not Available'
    ),
    direct_ghg_emissions_metric_tons_co2e = NULLIF(
        direct_ghg_emissions_metric_tons_co2e,
        'Not Available'
    ),
    indirect_ghg_emissions_metric_tons_co2e = NULLIF(
        indirect_ghg_emissions_metric_tons_co2e,
        'Not Available'
    )
WHERE site_energy_use_kbtu = 'Not Available'
    OR source_energy_use_kbtu = 'Not Available'
    OR natural_gas_use_kbtu = 'Not Available'
    OR total_ghg_emissions_metric_tons_co2e = 'Not Available'
    OR direct_ghg_emissions_metric_tons_co2e = 'Not Available'
    OR indirect_ghg_emissions_metric_tons_co2e = 'Not Available';
-- The below UPDATE statement replaces 'Not Available' values with NULL in the water_metrics table for the relevant columns.    
UPDATE water_metrics
SET water_use_all_water_sources_kgal = NULLIF(
        water_use_all_water_sources_kgal,
        'Not Available'
    ),
    indoor_water_use_all_water_sources_kgal = NULLIF(
        indoor_water_use_all_water_sources_kgal,
        'Not Available'
    )
WHERE water_use_all_water_sources_kgal = 'Not Available'
    OR indoor_water_use_all_water_sources_kgal = 'Not Available';
-- The below ALTER TABLE statements change the data type of the year_ending column from TEXT to DATE in the tables.
ALTER TABLE energy_metrics
ALTER COLUMN year_ending TYPE DATE USING TO_DATE(year_ending, 'MM/DD/YYYY');
ALTER TABLE water_metrics
ALTER COLUMN year_ending TYPE DATE USING TO_DATE(year_ending, 'MM/DD/YYYY');
ALTER TABLE costs
ALTER COLUMN year_ending TYPE DATE USING TO_DATE(year_ending, 'MM/DD/YYYY');
ALTER TABLE data_quality_flags
ALTER COLUMN year_ending TYPE DATE USING TO_DATE(year_ending, 'MM/DD/YYYY');
-- The below ALTER TABLE statement changes the data type of the relevant columns from TEXT to DOUBLE PRECISION to allow for numerical calculations and analyses.
ALTER TABLE energy_metrics
ALTER COLUMN site_energy_use_kbtu TYPE DOUBLE PRECISION USING site_energy_use_kbtu::DOUBLE PRECISION,
    ALTER COLUMN source_energy_use_kbtu TYPE DOUBLE PRECISION USING source_energy_use_kbtu::DOUBLE PRECISION,
    ALTER COLUMN natural_gas_use_kbtu TYPE DOUBLE PRECISION USING natural_gas_use_kbtu::DOUBLE PRECISION,
    ALTER COLUMN total_ghg_emissions_metric_tons_co2e TYPE DOUBLE PRECISION USING total_ghg_emissions_metric_tons_co2e::DOUBLE PRECISION,
    ALTER COLUMN direct_ghg_emissions_metric_tons_co2e TYPE DOUBLE PRECISION USING direct_ghg_emissions_metric_tons_co2e::DOUBLE PRECISION,
    ALTER COLUMN indirect_ghg_emissions_metric_tons_co2e TYPE DOUBLE PRECISION USING indirect_ghg_emissions_metric_tons_co2e::DOUBLE PRECISION;
ALTER TABLE water_metrics
ALTER COLUMN water_use_all_water_sources_kgal TYPE DOUBLE PRECISION USING water_use_all_water_sources_kgal::DOUBLE PRECISION,
    ALTER COLUMN indoor_water_use_all_water_sources_kgal TYPE DOUBLE PRECISION USING indoor_water_use_all_water_sources_kgal::DOUBLE PRECISION;