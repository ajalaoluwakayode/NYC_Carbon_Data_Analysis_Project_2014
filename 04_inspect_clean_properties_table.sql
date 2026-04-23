-- This SQL script is designed to inspect and clean the data in the 'properties' table. 
/*This query inspects for any parent_property_id values that are not marked as 
 'Not Applicable: Standalone Property', which indicates that they should be valid numeric IDs. 
 If any non-numeric values are found, it will help identify potential data issues with the parent_property_id field.
 */
SELECT parent_property_id
FROM properties
WHERE parent_property_id <> 'Not Applicable: Standalone Property'
SELECT CASE
        WHEN parent_property_id = 'Not Applicable: Standalone Property' THEN 'Yes'
        ELSE 'No'
    END AS is_standalone_id,
    CASE
        WHEN parent_property_id = 'Not Applicable: Standalone Property' THEN NULL
        ELSE CAST(parent_property_id AS BIGINT)
    END AS clean_parent_id
FROM properties;
/*This query first creates a new column called property_standalone to move the 
 'Not Applicable: Standalone' values from the parent_property_name column. 
 Then it updates the parent_property_name column to set those values to NULL, 
 effectively cleaning the data and categorizing standalone properties in a new column for easier analysis.
 */
ALTER TABLE properties
ADD COLUMN property_standalone TEXT;
UPDATE properties
SET -- 1. Categorize the property setup based on the parent_property_name
    property_standalone = CASE
        WHEN parent_property_name = 'Not Applicable: Standalone Property' THEN 'Standalone'
        ELSE NULL
    END,
    -- 2. Clean the NAME column (replace the text with NULL)
    parent_property_name = CASE
        WHEN parent_property_name = 'Not Applicable: Standalone Property' THEN NULL
        ELSE parent_property_name
    END;
/*This query changes non-numeric values 'Not Available' in to NULL 
 for the number_of_buildings column, allowing it to be cast to an integer type. 
 This is necessary for accurate data analysis and aggregation in future queries.
 */
ALTER TABLE properties
ALTER COLUMN number_of_buildings TYPE INT USING (
        NULLIF(number_of_buildings, 'Not Available')::INT
    );
/*This first query inspects the year_built column for any invalid year numbers that are outside a reasonable range (before 1600 or after 2026). 
 And updates them to NULL to prevent any issues with calculations or analyses that rely on the year_built data.
 The second query changes the data type of the year_built column from BIGINT to INT, which is more appropriate for storing year values 
 and can help optimize storage and performance for queries that involve this column.
 NOTE: changing that data type to date or timestamp would not be appropriate since we only have the year, not a full date.
 */
-- 1. This turn any impossible years into NULL so they don't break averages
UPDATE properties
SET year_built = NULL
WHERE year_built < 1600
    OR year_built > 2026;
-- 2. Change the type from BIGINT to INT
ALTER TABLE properties
ALTER COLUMN year_built TYPE INT;
/*This query updates the address_1, city, and postcode columns to set any values of 'Not Available' to NULL. 
 This is important for data cleanliness and allows for more accurate filtering and analysis in future queries, 
 as 'Not Available' is not a meaningful value for these fields and can interfere with data processing.
 */
UPDATE properties
SET address_1 = NULLIF(address_1, 'Not Available'),
    city = NULLIF(city, 'Not Available'),
    postcode = NULLIF(postcode, 'Not Available')
WHERE address_1 = 'Not Available'
    OR city = 'Not Available'
    OR postcode = 'Not Available';
ALTER TABLE properties
ADD COLUMN property_floor_area_buildings_ft DOUBLE PRECISION;
-- This empties the data but keeps the tables and relationships
TRUNCATE TABLE properties,
energy_metrics,
water_metrics,
costs,
data_quality_flags CASCADE;