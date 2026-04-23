ALTER TABLE properties
ADD PRIMARY KEY (property_id);
ALTER TABLE energy_metrics
ADD PRIMARY KEY (property_id, year_ending);
ALTER TABLE energy_metrics
ADD CONSTRAINT fk_energy_property FOREIGN KEY (property_id) REFERENCES properties(property_id);
ALTER TABLE water_metrics
ADD PRIMARY KEY (property_id, year_ending);
ALTER TABLE water_metrics
ADD CONSTRAINT fk_water_property FOREIGN KEY (property_id) REFERENCES properties(property_id);
ALTER TABLE costs
ADD PRIMARY KEY (property_id, year_ending);
ALTER TABLE costs
ADD CONSTRAINT fk_cost_property FOREIGN KEY (property_id) REFERENCES properties(property_id);
ALTER TABLE data_quality_flags
ADD PRIMARY KEY (property_id, year_ending);
ALTER TABLE data_quality_flags
ADD CONSTRAINT fk_flags_property FOREIGN KEY (property_id) REFERENCES properties(property_id);