/* 
 This SQL script removes duplicate records from the properties, 
 energy_metrics, water_metrics, costs, and data_quality_flags tables 
 based on the property_id and year_ending fields. 
 The ctid is used to identify duplicate rows, keeping only the first occurrence.
 */
DELETE FROM properties a USING properties b
WHERE a.ctid < b.ctid
    AND a.property_id = b.property_id;
DELETE FROM energy_metrics a USING energy_metrics b
WHERE a.ctid < b.ctid
    AND a.property_id = b.property_id
    AND a.year_ending = b.year_ending;
DELETE FROM water_metrics a USING water_metrics b
WHERE a.ctid < b.ctid
    AND a.property_id = b.property_id
    AND a.year_ending = b.year_ending;
DELETE FROM costs a USING costs b
WHERE a.ctid < b.ctid
    AND a.property_id = b.property_id
    AND a.year_ending = b.year_ending;
DELETE FROM data_quality_flags a USING data_quality_flags b
WHERE a.ctid < b.ctid
    AND a.property_id = b.property_id
    AND a.year_ending = b.year_ending;