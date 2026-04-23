/* 1. This view combines property details with energy metrics 
 to analyze carbon intensity and energy efficiency.*/
-- 1. Delete the old view completely
DROP VIEW IF EXISTS v_carbon_intensity_analysis;
CREATE OR REPLACE VIEW v_carbon_intensity_analysis AS
SELECT p.property_id,
    p.property_name,
    p.borough,
    p.property_floor_area_buildings_ft,
    -- Added for visibility
    e.year_ending,
    e.total_ghg_emissions_metric_tons_co2e,
    -- 1. Carbon Intensity (Emissions / Square Footage)
    -- This is the "Gold Standard" for building efficiency analysis
    ROUND(
        (
            e.total_ghg_emissions_metric_tons_co2e / NULLIF(p.property_floor_area_buildings_ft, 0)
        )::numeric,
        4
    ) AS mtco2e_per_sqft,
    -- 2. Energy Efficiency Ratio
    ROUND(
        (
            e.source_energy_use_kbtu / NULLIF(e.site_energy_use_kbtu, 0)
        )::numeric,
        2
    ) AS energy_efficiency_ratio,
    -- 3. Carbon per Occupancy
    ROUND(
        (
            e.total_ghg_emissions_metric_tons_co2e / NULLIF(p.occupancy, 0)
        )::numeric,
        4
    ) AS mtco2e_per_occupancy_unit
FROM properties p
    JOIN energy_metrics e ON p.property_id = e.property_id -- We filter to ensure we have valid floor area and emissions for a meaningful intensity metric
WHERE p.property_floor_area_buildings_ft > 0
    AND e.total_ghg_emissions_metric_tons_co2e IS NOT NULL;
/* 2. This view calculates the percentage contribution of Direct (Scope 1) 
 and Indirect (Scope 2) emissions to the total GHG emissions for each property and year.*/
CREATE OR REPLACE VIEW v_emissions_source_mix AS
SELECT p.property_id,
    p.property_name,
    p.borough,
    e.year_ending,
    e.total_ghg_emissions_metric_tons_co2e,
    -- Percent of total emissions from Direct sources (Scope 1)
    ROUND(
        (
            (
                e.direct_ghg_emissions_metric_tons_co2e / NULLIF(e.total_ghg_emissions_metric_tons_co2e, 0)
            ) * 100
        )::numeric,
        2
    ) AS pct_scope1_direct,
    -- Percent of total emissions from Indirect sources (Scope 2)
    ROUND(
        (
            (
                e.indirect_ghg_emissions_metric_tons_co2e / NULLIF(e.total_ghg_emissions_metric_tons_co2e, 0)
            ) * 100
        )::numeric,
        2
    ) AS pct_scope2_indirect
FROM properties p
    JOIN energy_metrics e ON p.property_id = e.property_id;
/* 3. This view identifies records where there is energy usage data 
 but missing water usage data, which may indicate data quality issues.*/
CREATE OR REPLACE VIEW v_resource_correlation_audit AS
SELECT p.property_id,
    p.property_name,
    e.year_ending,
    e.site_energy_use_kbtu,
    w.water_use_all_water_sources_kgal,
    -- Identifying records that have energy usage but missing water data
    CASE
        WHEN e.site_energy_use_kbtu > 0
        AND (
            w.water_use_all_water_sources_kgal IS NULL
            OR w.water_use_all_water_sources_kgal = 0
        ) THEN 'Suspect: Missing Water Data'
        WHEN e.site_energy_use_kbtu <= 0 THEN 'Zero Energy Usage'
        ELSE 'Data Complete'
    END AS data_quality_status
FROM energy_metrics e
    JOIN properties p ON e.property_id = p.property_id
    LEFT JOIN water_metrics w ON e.property_id = w.property_id
    AND e.year_ending = w.year_ending;
/* 4. This view calculates the year-over-year percentage change in total GHG emissions 
 for each property, allowing for trend analysis over time. */
CREATE OR REPLACE VIEW v_yoy_emissions_trend AS WITH YearlyData AS (
        SELECT property_id,
            year_ending,
            total_ghg_emissions_metric_tons_co2e AS current_emissions
        FROM energy_metrics
    )
SELECT property_id,
    year_ending,
    current_emissions,
    LAG(current_emissions) OVER (
        PARTITION BY property_id
        ORDER BY year_ending
    ) AS previous_year_emissions,
    -- Calculate percentage change with the required cast
    ROUND(
        (
            (
                (
                    current_emissions - LAG(current_emissions) OVER (
                        PARTITION BY property_id
                        ORDER BY year_ending
                    )
                ) / NULLIF(
                    LAG(current_emissions) OVER (
                        PARTITION BY property_id
                        ORDER BY year_ending
                    ),
                    0
                )
            ) * 100
        )::numeric,
        2
    ) AS yoy_pct_change
FROM YearlyData;