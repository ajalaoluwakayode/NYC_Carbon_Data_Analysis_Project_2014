import pandas as pd
from sqlalchemy import create_engine


def load_data_to_db(file_path, db_url):

    # 1. LOAD DATA
    df = pd.read_csv(file_path, low_memory=False)

    print("Original shape:", df.shape)

    # 2. CLEAN COLUMN NAMES
    df.columns = (
        df.columns
        .str.strip()
        .str.lower()
        .str.replace(" ", "_")
        .str.replace(r"[^a-z0-9_]", "", regex=True)
    )

    # Remove duplicate column names
    df = df.loc[:, ~df.columns.duplicated()]

    print("After cleaning:", df.shape)

    # --- CLEANING BLOCK ---

    # 1. Global Replacement: Turn any variation of "Not Available" or "Not Applicable" into actual NULLs
    # This uses a case-insensitive regex to catch "Not Available", "not available", "Not Applicable:...", etc.
    df = df.replace(
        r'^[Nn]ot [Aa]vailable.*|^[Nn]ot [Aa]pplicable.*', pd.NA, regex=True)

    # 2. List of columns that MUST be numeric for Postgres
    # (If these have text, Postgres will throw the 'invalid input syntax' error)
    numeric_columns = [
        "property_id",
        "parent_property_id",
        "year_built",
        "number_of_buildings",
        "occupancy",
        "property_floor_area_buildings_ft",
        "site_energy_use_kbtu",
        "source_energy_use_kbtu",
        "natural_gas_use_kbtu",
        "electricity_use_grid_purchase_kbtu",
        "total_ghg_emissions_metric_tons_co2e",
        "direct_ghg_emissions_metric_tons_co2e",
        "indirect_ghg_emissions_metric_tons_co2e",
        "electricity_grid_purchase_cost",
        "natural_gas_cost",
        "water_use_all_water_sources_kgal",
        "indoor_water_use_all_water_sources_kgal"
    ]

    # 3. Force these columns to be numeric.
    # errors='coerce' turns any remaining text into NaN (Null)
    for col in numeric_columns:
        if col in df.columns:
            df[col] = pd.to_numeric(df[col], errors='coerce')

    print("✅ Numeric casting complete.")

    # 1. Identify your date columns (adjust names if they differ in your CSV)
    date_columns = ['year_ending']

    # 2. Convert to proper datetime objects
    for col in date_columns:
        if col in df.columns:
            # This converts "12/31/2014" into a format Postgres understands
            df[col] = pd.to_datetime(df[col], errors='coerce')

    print("✅ Date formatting complete.")

    print("✅ Data cleaning complete")

    # --- END OF CLEANING BLOCK ---

    # 3. CREATE ENGINE
    engine = create_engine(db_url)

    # 4. PROPERTIES TABLE
    properties_cols = [
        "property_id",
        "property_name",
        "parent_property_id",
        "parent_property_name",
        "address_1",
        "city",
        "postcode",
        "borough",
        "latitude",
        "longitude",
        "year_built",
        "number_of_buildings",
        "occupancy",
        "property_floor_area_buildings_ft",
        "primary_property_type_self_selected"
    ]

    properties_df = df[[col for col in properties_cols if col in df.columns]].drop_duplicates(subset=[
        'property_id'])

    properties_df.to_sql("properties", engine,
                         if_exists="append", index=False)
    print("✅ properties loaded")

    # 5. ENERGY METRICS
    energy_cols = [
        "property_id",
        "year_ending",
        "site_energy_use_kbtu",
        "source_energy_use_kbtu",
        "electricity_use_grid_purchase_kbtu",
        "natural_gas_use_kbtu",
        "site_eui_kbtufth",
        "source_eui_kbtufth",
        "total_ghg_emissions_metric_tons_co2e",
        "direct_ghg_emissions_metric_tons_co2e",
        "indirect_ghg_emissions_metric_tons_co2e"
    ]

    energy_df = df[[col for col in energy_cols if col in df.columns]
                   ].drop_duplicates(subset=['property_id', 'year_ending'])

    energy_df.to_sql("energy_metrics", engine,
                     if_exists="append", index=False)
    print("✅ energy_metrics loaded")

    # 6. WATER METRICS
    water_cols = [
        "property_id",
        "year_ending",
        "water_use_all_water_sources_kgal",
        "indoor_water_use_all_water_sources_kgal"
    ]

    water_df = df[[col for col in water_cols if col in df.columns]
                  ].drop_duplicates(subset=['property_id', 'year_ending'])

    water_df.to_sql("water_metrics", engine, if_exists="append", index=False)
    print("✅ water_metrics loaded")

    # 7. COSTS
    cost_cols = [
        "property_id",
        "year_ending",
        "energy_cost",
        "electricity_grid_purchase_cost",
        "natural_gas_cost"
    ]

    cost_df = df[[col for col in cost_cols if col in df.columns]
                 ].drop_duplicates(subset=['property_id', 'year_ending'])

    cost_df.to_sql("costs", engine, if_exists="append", index=False)
    print("✅ costs loaded")

    # 8. DATA QUALITY FLAGS
    # These flags indicate potential issues with the data, such as estimates or gaps in meter readings.
    flag_cols = [
        "property_id",
        "year_ending",
        "estimated_data_flag_electricity_grid_purchase",
        "estimated_data_flag_natural_gas",
        "alert_meter_has_gaps",
        "alert_meter_has_overlaps"
    ]

    flags_df = df[[col for col in flag_cols if col in df.columns]
                  ].drop_duplicates(subset=['property_id', 'year_ending'])

    flags_df.to_sql("data_quality_flags", engine,
                    if_exists="append", index=False)
    print("✅ data_quality_flags loaded")

    print("\n🎉 ALL TABLES LOADED SUCCESSFULLY!")

    # RUN SCRIPT
load_data_to_db(
    file_path=r"C:\Users\user\OneDrive\Desktop\NYC_Carbon_Project\NYC_Carbon_Data_Cleaning_SQL\cleanednyc2014_data.csv",
    db_url="postgresql://postgres:password@localhost:5432/nyc_carbon_data"
)
