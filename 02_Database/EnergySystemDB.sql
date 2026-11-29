--Create Database
Create Database EnergySystemDB;

--USE Database
use EnergySystemDB

-- Create Schemas: raw--> raw data, stg-->Cleaning, dw-->Final Cleaned Data (ready for analysis)
Create Schema raw;
Create Schema stg;
Create Schema dw;

 ---------------------------------------------------------------------------------------

--Checking the Imported Data
select * from raw.Production
select * from raw.Consumption
select * from raw.Mineral_Prices
select * from raw.Mineral_Production
Select * from raw.BESS 
select * from raw.Fossil_Reserves
select * from raw.CO2_Emissions
select * from raw.Dim_Country
-------------------------------------------------------------------------------------------
-- Transfer Data from raw to stg (for cleaning)
select * into stg.Production from raw.Production
select * into stg.Consumption from raw.Consumption
select * into stg.Mineral_Prices from raw.Mineral_Prices
select * into stg.Mineral_Production from raw.Mineral_Production
Select * into stg.BESS from raw.BESS 
select * into stg.Fossil_Reserves from raw.Fossil_Reserves
select * into stg.CO2_Emissions from raw.CO2_Emissions
select * into stg.Dim_Country from raw.Dim_Country

--------------------------------------------------------------------------------
-- Start Data Cleaning by Handling Missing Values
-- Consumption Table

Select * from stg.Consumption

-- Standardizing Column Names
EXEC sp_rename 'stg.Consumption.Hydro_Generation_TWh', 'Hydro_Generation', 'COLUMN';

EXEC sp_rename 'stg.Consumption.Coal_Cinsumption_EJ', 'Coal_Consumption', 'COLUMN';

EXEC sp_rename 'stg.Consumption.Gas_Consumption_Bcm_1', 'Gas_Consumption', 'COLUMN';

EXEC sp_rename 'stg.Consumption.Other_Ren_Consumption_EJ', 'Other_Ren_Consumption', 'COLUMN';

EXEC sp_rename 'stg.Consumption.Nuclear_Consumption_EJ', 'Nuclear_Consumption', 'COLUMN';

EXEC sp_rename 'stg.Consumption.Oil_Consumption_bbl', 'Oil_Consumption', 'COLUMN';

EXEC sp_rename 'stg.Consumption.Solar_Consumption_EJ', 'Solar_Consumption', 'COLUMN';

EXEC sp_rename 'stg.Consumption.Wind_Consumption_EJ', 'Wind_Consumption', 'COLUMN';

-- Create Country and Year Columns
Alter Table stg.Consumption
add Country varchar(50), Year int;

-- Combine Multiple Country and Year Columns into Single Columns
Update stg.Consumption
Set Country = COALESCE( NULLIF(Country_1, ''), NULLIF(Country_2, ''), NULLIF(Country_3, ''), NULLIF(Country_4, ''),
              NULLIF(Country_5, ''), NULLIF(Country_6, ''), NULLIF(Country_7, ''), NULLIF(Country_8, '')),

    Year = COALESCE(
    Year_1, Year_2, Year_3, Year_4,
    Year_5, Year_6, Year_7, Year_8);

-- Remove Original Country and Year Columns After Consolidation
ALTER TABLE stg.Consumption
DROP COLUMN
    Country_1, Country_2, Country_3, Country_4,
    Country_5, Country_6, Country_7, Country_8,
    Year_1, Year_2, Year_3, Year_4,
    Year_5, Year_6, Year_7, Year_8;

-- Replace NULL Values in Numeric Columns with Zero
UPDATE stg.Consumption
SET Hydro_Generation = ISNULL(Hydro_Generation, 0),
    Coal_Consumption = ISNULL(Coal_Consumption, 0),
    Gas_Consumption = ISNULL(Gas_Consumption, 0),
    Other_Ren_Consumption = ISNULL(Other_Ren_Consumption, 0),
    Nuclear_Consumption = ISNULL(Nuclear_Consumption, 0),
    Oil_Consumption = ISNULL(Oil_Consumption, 0),
    Solar_Consumption = ISNULL(Solar_Consumption, 0),
    Wind_Consumption = ISNULL(Wind_Consumption, 0);

	
-- Unpivot Energy Sources
SELECT
    Country,
    Year,
    Consumption_Source,
    Consumption
INTO stg.Consumption_Unpivoted
FROM (
    SELECT
        Country,
        Year,
        CAST(Hydro_Generation AS FLOAT) AS Hydro,
        CAST(Coal_Consumption AS FLOAT) AS Coal,
        CAST(Gas_Consumption AS FLOAT) AS Gas,
        CAST(Other_Ren_Consumption AS FLOAT) AS Other_Renewable,
        CAST(Nuclear_Consumption AS FLOAT) AS Nuclear,
        CAST(Oil_Consumption AS FLOAT) AS Oil,
        CAST(Solar_Consumption AS FLOAT) AS Solar,
        CAST(Wind_Consumption AS FLOAT) AS Wind
    FROM stg.Consumption
) AS src

UNPIVOT (
    Consumption FOR Consumption_Source IN (
        Hydro,
        Coal,
        Gas,
        Other_Renewable,
        Nuclear,
        Oil,
        Solar,
        Wind
    )
) AS UnpivotTable;

-- Checking the Unpivoted Data
SELECT * FROM stg.Consumption_Unpivoted;

------------------------------------------------------------------------------------------
-- Production Table
Select * from stg.Production

-- Check Table Structure and Column Names
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'stg'
AND TABLE_NAME = 'Production';

-- Standardize Column Names
EXEC sp_rename 'stg.Production.Hydro_Generation_TWh', 'Hydro_Generation', 'COLUMN';
EXEC sp_rename 'stg.Production.Coal_Production_EJ', 'Coal_Production', 'COLUMN';
EXEC sp_rename 'stg.Production.Electricity_Generation_TWh', 'Electricity_Generation', 'COLUMN';
EXEC sp_rename 'stg.Production.Gas_Production_Bcm', 'Gas_Production', 'COLUMN';
EXEC sp_rename 'stg.Production.Other_Ren_Generation_TWh', 'Other_Ren_Generation', 'COLUMN';
EXEC sp_rename 'stg.Production.Nuclear_Production_TWh', 'Nuclear_Production', 'COLUMN';
EXEC sp_rename 'stg.Production.Oil_Production_Kbbl_day', 'Oil_Production', 'COLUMN';
EXEC sp_rename 'stg.Production.Solar_Generation_TWh', 'Solar_Generation', 'COLUMN';
EXEC sp_rename 'stg.Production.Wind_Generation_TWh', 'Wind_Generation', 'COLUMN';

-- Create Country and Year Columns
Alter Table stg.Production 
add Country varchar(50), Year int;

-- Combine Multiple Country and Year Columns into Single Columns
Update stg.Production
Set Country = COALESCE( NULLIF(Country_1, ''), NULLIF(Country_2, ''), NULLIF(Country_3, ''), NULLIF(Country_4, ''),
              NULLIF(Country_5, ''), NULLIF(Country_6, ''), NULLIF(Country_7, ''), NULLIF(Country_8, ''),NULLIF(Country_9, '')),

    Year = COALESCE(
    Year_1, Year_2, Year_3, Year_4,
    Year_5, Year_6, Year_7, Year_8, Year_9);

-- Remove Original Country and Year Columns After Consolidation
ALTER TABLE stg.Production
DROP COLUMN
    Country_1, Country_2, Country_3, Country_4,
    Country_5, Country_6, Country_7, Country_8,Country_9,
    Year_1, Year_2, Year_3, Year_4,
    Year_5, Year_6, Year_7, Year_8, Year_9;

-- Replace NULL Values in Numeric Columns with Zero
UPDATE stg.Production
SET
    Hydro_Generation = ISNULL( Hydro_Generation, 0),
    Coal_Production = ISNULL(Coal_Production, 0),
    Electricity_Generation = ISNULL(Electricity_Generation, 0),
    Gas_Production = ISNULL(Gas_Production, 0),
	Other_Ren_Generation = ISNULL(Other_Ren_Generation, 0),
    Oil_Production = ISNULL(Oil_Production, 0),
	Nuclear_Production = ISNULL(Nuclear_Production, 0),
    Solar_Generation = ISNULL(Solar_Generation, 0),
    Wind_Generation = ISNULL(Wind_Generation, 0);


-- Unpivot Energy Production Sources
SELECT
    Country,
    Year,
    Production_Source,
    Production
INTO stg.Production_Unpivoted
FROM (
    SELECT
        Country,
        Year,
        CAST(Hydro_Generation AS FLOAT) AS Hydro,
        CAST(Coal_Production AS FLOAT) AS Coal,
		CAST(Electricity_Generation AS FLOAT) AS Electricity,
        CAST(Gas_Production AS FLOAT) AS Gas,
        CAST(Other_Ren_Generation AS FLOAT) AS Other_Renewable,
        CAST(Nuclear_Production AS FLOAT) AS Nuclear,
        CAST(Oil_Production AS FLOAT) AS Oil,
        CAST(Solar_Generation AS FLOAT) AS Solar,
        CAST(Wind_Generation AS FLOAT) AS Wind
    FROM stg.Production
) AS src

UNPIVOT (
    Production FOR Production_Source IN (
        Hydro,
        Coal,
		Electricity,
        Gas,
        Other_Renewable,
        Nuclear,
        Oil,
        Solar,
        Wind
    )
) AS UnpivotTable;

-- Checking the Unpivoted Data
SELECT * FROM stg.Production_Unpivoted;

-----------------------------------------------------------------------------------
-- Fossil_Reserves Table

Select * from stg.Fossil_Reserves

-- Standardize Column Names
EXEC sp_rename 'stg.Fossil_Reserves.Gas_Resevre', 'Gas_Reserve', 'COLUMN';

-- Create Country and Year Columns
Alter Table stg.Fossil_Reserves
add Country varchar(50), Year int;

-- Combine Multiple Country and Year Columns into Single Columns
Update stg.Fossil_Reserves
Set Country = COALESCE( NULLIF(Country_1, ''), NULLIF(Country_2, '')),

    Year = COALESCE(
    Year_1, Year_2);

-- Remove Original Country and Year Columns After Consolidation
Alter Table stg.Fossil_Reserves
Drop Column Country_1, Country_2, Year_1, Year_2;

-- Replace NULL Values in Numeric Columns with Zero
UPDATE stg.Fossil_Reserves
SET Oil_Reserve = ISNULL(Oil_Reserve, 0),
    Gas_Reserve = ISNULL(Gas_Reserve, 0);

	
-- Unpivot Fossil Reserves
SELECT
    Country,
    Year,
    Reserve_Type,
    Reserve
INTO stg.Fossil_Reserves_Unpivoted
FROM (
    SELECT
        Country,
        Year,
        CAST(Gas_Reserve AS FLOAT) AS Gas,
        CAST(Oil_Reserve AS FLOAT) AS Oil
    FROM stg.Fossil_Reserves
) AS src

UNPIVOT (
    Reserve FOR Reserve_Type IN (
        Gas,
        Oil
    )
) AS UnpivotTable;

-- Checking the Unpivoted Data
SELECT * FROM stg.Fossil_Reserves_Unpivoted;

--------------------------------------------------------------------------------------
-- Mineral Production 

Select * from stg.Mineral_Production

-- Check Table Structure and Column Names
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'stg'
AND TABLE_NAME = 'Mineral_Production';

-- Standardize Column Names
EXEC sp_rename 'stg.Mineral_Production.Copper_P_R_Copper_Production', 'Copper_Production', 'COLUMN';
EXEC sp_rename 'stg.Mineral_Production.Lithium_P_R_Lithium_Production', 'Lithium_Production', 'COLUMN';
EXEC sp_rename 'stg.Mineral_Production.Natural_Graphite_P_R_Natural_Graphite_Production', 'Natural_Graphite_Production', 'COLUMN';

-- Create Country and Year Columns
Alter Table stg.Mineral_Production
add Country varchar(50), Year int;

-- Combine Multiple Country and Year Columns into Single Columns
Update stg.Mineral_Production
Set Country = COALESCE( NULLIF(Country_1, ''), NULLIF(Country_2, ''), NULLIF(Country_3, ''), NULLIF(Country_4, ''),
              NULLIF(Country_5, ''), NULLIF(Country_7, '')),

    Year = COALESCE(
    Year_1, Year_2, Year_3, Year_4,
    Year_6, Year_7);

-- Remove Original Country and Year Columns After Consolidation
ALTER TABLE stg.Mineral_Production
DROP COLUMN
    Country_1, Country_2, Country_3, Country_4,
    Country_5, Country_7,
    Year_1, Year_2, Year_3, Year_4,
    Year_6, Year_7;

-- Replace NULL Values in Numeric Columns with Zero
UPDATE stg.Mineral_Production
SET Cobalt_Production = ISNULL(Cobalt_Production, 0),
    Copper_Production = ISNULL(Copper_Production, 0),
    Lithium_Production = ISNULL(Lithium_Production, 0),
    Natural_Graphite_Production = ISNULL(Natural_Graphite_Production, 0),
    Nickel_Production = ISNULL(Nickel_Production, 0),
    Rare_Metals_Production = ISNULL(Rare_Metals_Production, 0);


-- Unpivot Mineral Production
SELECT
    Country,
    Year,
    Mineral,
    Mineral_Production
INTO stg.Mineral_Production_Unpivoted
FROM (
    SELECT
        Country,
        Year,
        CAST(Cobalt_Production AS FLOAT) AS Cobalt,
        CAST(Copper_Production AS FLOAT) AS Copper,
        CAST(Lithium_Production AS FLOAT) AS Lithium,
        CAST(Natural_Graphite_Production AS FLOAT) AS Natural_Graphite,
        CAST(Nickel_Production AS FLOAT) AS Nickel,
        CAST(Rare_Metals_Production AS FLOAT) AS Rare_Metals
    FROM stg.Mineral_Production
) AS src

UNPIVOT (
    Mineral_Production FOR Mineral IN (
        Cobalt,
        Copper,
        Lithium,
        Natural_Graphite,
        Nickel,
        Rare_Metals
    )
) AS UnpivotTable;

-- Checking the Unpivoted Data
SELECT * FROM stg.Mineral_Production_Unpivoted;


------------------------------------------------------------------------------------------------
--Mineral_Prices Table
Select * from stg.Mineral_Prices

-- Check Table Structure and Column Names
SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'stg'
AND TABLE_NAME = 'Mineral_Prices';

-- Standardize Column Names
EXEC sp_rename 'stg.Mineral_Prices.Cobalt1', 'Cobalt', 'COLUMN';
EXEC sp_rename 'stg.Mineral_Prices.Lithium_carbonate2', 'Lithium_carbonate', 'COLUMN';
EXEC sp_rename 'stg.Mineral_Prices.Nickel_Sulphate3', 'Nickel_Sulphate', 'COLUMN';
EXEC sp_rename 'stg.Mineral_Prices.Natural_Graphite5', 'Natural_Graphite', 'COLUMN';
EXEC sp_rename 'stg.Mineral_Prices.Copper6', 'Copper', 'COLUMN';

-- Check Missing Values in Mineral Prices Table
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Year IS NULL THEN 1 ELSE 0 END) AS Year_Nulls,
    SUM(CASE WHEN Cobalt IS NULL THEN 1 ELSE 0 END) AS Cobalt_Nulls,
    SUM(CASE WHEN Lithium_carbonate IS NULL THEN 1 ELSE 0 END) AS Lithium_Carbonate_Nulls,
    SUM(CASE WHEN Nickel_Sulphate IS NULL THEN 1 ELSE 0 END) AS Nickel_Sulphate_Nulls,
    SUM(CASE WHEN Natural_Graphite IS NULL THEN 1 ELSE 0 END) AS Natural_Graphite_Nulls,
    SUM(CASE WHEN Copper IS NULL THEN 1 ELSE 0 END) AS Copper_Nulls
   
FROM stg.Mineral_Prices;


-- Unpivot Mineral Prices
SELECT
    [Year],
    Mineral,
    Price
INTO stg.Mineral_Prices_Unpivoted
FROM (
    SELECT
        [Year],
        CAST(Cobalt AS FLOAT) AS Cobalt,
        CAST(Lithium_carbonate AS FLOAT) AS Lithium_Carbonate,
        CAST(Nickel_Sulphate AS FLOAT) AS Nickel_Sulphate,
        CAST(Natural_Graphite AS FLOAT) AS Natural_Graphite,
        CAST(Copper AS FLOAT) AS Copper
    FROM stg.Mineral_Prices
) AS src

UNPIVOT (
    Price FOR Mineral IN (
        Cobalt,
        Lithium_Carbonate,
        Nickel_Sulphate,
        Natural_Graphite,
        Copper
    )
) AS UnpivotTable;

-- Checking the Unpivoted Data
SELECT * FROM stg.Mineral_Prices_Unpivoted;


--------------------------------------------------------------------------------------------------------------
--BESS Table

Select * from stg.BESS

-- Check Table Structure and Column Names
SELECT COLUMN_NAME 
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'BESS'
AND TABLE_SCHEMA ='stg';

-- UNPIVOT BESS
SELECT
    Country,
    CAST(REPLACE(Year_Column, 'Year_', '') AS INT) AS Year,
    BESS_Capacity
INTO stg.BESS_Unpivoted
FROM stg.BESS

UNPIVOT
(
    BESS_Capacity
    FOR Year_Column IN
    (
        Year_2015, Year_2016, Year_2017,
        Year_2018, Year_2019, Year_2020,
        Year_2021, Year_2022, Year_2023,
        Year_2024, Year_2025
    )
) AS UnpivotTable
WHERE LTRIM(RTRIM(Country)) NOT LIKE '%-the-meter%';

-- Preview the Transformed BESS Data
SELECT * FROM stg.BESS_Unpivoted

-- Check the Total Number of Rows, Countries, and Years
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT Country) AS Total_Countries,
    COUNT(DISTINCT Year) AS Total_Years
FROM stg.BESS_Unpivoted;

-- Identify Duplicate Country-Year Records
SELECT
    Country,
    Year,
    COUNT(*) AS Duplicate_Count
FROM stg.BESS_Unpivoted
GROUP BY Country, Year
HAVING COUNT(*) > 1;

------------------------------------------------------------------------------------------
--CO2_Emissions Table
Select * from stg.CO2_Emissions

-- Check Table Structure and Column Names
SELECT COLUMN_NAME 
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'stg'
AND TABLE_NAME = 'CO2_Emissions';

-- Check Missing Values Across Country and Year Columns
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Country_Null,
    SUM(CASE WHEN Year_1965 IS NULL THEN 1 ELSE 0 END) AS Year_1965_Null,
    SUM(CASE WHEN Year_1966 IS NULL THEN 1 ELSE 0 END) AS Year_1966_Null,
    SUM(CASE WHEN Year_1967 IS NULL THEN 1 ELSE 0 END) AS Year_1967_Null,
    SUM(CASE WHEN Year_1968 IS NULL THEN 1 ELSE 0 END) AS Year_1968_Null,
    SUM(CASE WHEN Year_1969 IS NULL THEN 1 ELSE 0 END) AS Year_1969_Null,
    SUM(CASE WHEN Year_1970 IS NULL THEN 1 ELSE 0 END) AS Year_1970_Null,
    SUM(CASE WHEN Year_1971 IS NULL THEN 1 ELSE 0 END) AS Year_1971_Null,
    SUM(CASE WHEN Year_1972 IS NULL THEN 1 ELSE 0 END) AS Year_1972_Null,
    SUM(CASE WHEN Year_1973 IS NULL THEN 1 ELSE 0 END) AS Year_1973_Null,
    SUM(CASE WHEN Year_1974 IS NULL THEN 1 ELSE 0 END) AS Year_1974_Null,
    SUM(CASE WHEN Year_1975 IS NULL THEN 1 ELSE 0 END) AS Year_1975_Null,
    SUM(CASE WHEN Year_1976 IS NULL THEN 1 ELSE 0 END) AS Year_1976_Null,
    SUM(CASE WHEN Year_1977 IS NULL THEN 1 ELSE 0 END) AS Year_1977_Null,
    SUM(CASE WHEN Year_1978 IS NULL THEN 1 ELSE 0 END) AS Year_1978_Null,
    SUM(CASE WHEN Year_1979 IS NULL THEN 1 ELSE 0 END) AS Year_1979_Null,
    SUM(CASE WHEN Year_1980 IS NULL THEN 1 ELSE 0 END) AS Year_1980_Null,
    SUM(CASE WHEN Year_1981 IS NULL THEN 1 ELSE 0 END) AS Year_1981_Null,
    SUM(CASE WHEN Year_1982 IS NULL THEN 1 ELSE 0 END) AS Year_1982_Null,
    SUM(CASE WHEN Year_1983 IS NULL THEN 1 ELSE 0 END) AS Year_1983_Null,
    SUM(CASE WHEN Year_1984 IS NULL THEN 1 ELSE 0 END) AS Year_1984_Null,
    SUM(CASE WHEN Year_1985 IS NULL THEN 1 ELSE 0 END) AS Year_1985_Null,
    SUM(CASE WHEN Year_1986 IS NULL THEN 1 ELSE 0 END) AS Year_1986_Null,
    SUM(CASE WHEN Year_1987 IS NULL THEN 1 ELSE 0 END) AS Year_1987_Null,
    SUM(CASE WHEN Year_1988 IS NULL THEN 1 ELSE 0 END) AS Year_1988_Null,
    SUM(CASE WHEN Year_1989 IS NULL THEN 1 ELSE 0 END) AS Year_1989_Null,
    SUM(CASE WHEN Year_1990 IS NULL THEN 1 ELSE 0 END) AS Year_1990_Null,
    SUM(CASE WHEN Year_1991 IS NULL THEN 1 ELSE 0 END) AS Year_1991_Null,
    SUM(CASE WHEN Year_1992 IS NULL THEN 1 ELSE 0 END) AS Year_1992_Null,
    SUM(CASE WHEN Year_1993 IS NULL THEN 1 ELSE 0 END) AS Year_1993_Null,
    SUM(CASE WHEN Year_1994 IS NULL THEN 1 ELSE 0 END) AS Year_1994_Null,
    SUM(CASE WHEN Year_1995 IS NULL THEN 1 ELSE 0 END) AS Year_1995_Null,
    SUM(CASE WHEN Year_1996 IS NULL THEN 1 ELSE 0 END) AS Year_1996_Null,
    SUM(CASE WHEN Year_1997 IS NULL THEN 1 ELSE 0 END) AS Year_1997_Null,
    SUM(CASE WHEN Year_1998 IS NULL THEN 1 ELSE 0 END) AS Year_1998_Null,
    SUM(CASE WHEN Year_1999 IS NULL THEN 1 ELSE 0 END) AS Year_1999_Null,
    SUM(CASE WHEN Year_2000 IS NULL THEN 1 ELSE 0 END) AS Year_2000_Null,
    SUM(CASE WHEN Year_2001 IS NULL THEN 1 ELSE 0 END) AS Year_2001_Null,
    SUM(CASE WHEN Year_2002 IS NULL THEN 1 ELSE 0 END) AS Year_2002_Null,
    SUM(CASE WHEN Year_2003 IS NULL THEN 1 ELSE 0 END) AS Year_2003_Null,
    SUM(CASE WHEN Year_2004 IS NULL THEN 1 ELSE 0 END) AS Year_2004_Null,
    SUM(CASE WHEN Year_2005 IS NULL THEN 1 ELSE 0 END) AS Year_2005_Null,
    SUM(CASE WHEN Year_2006 IS NULL THEN 1 ELSE 0 END) AS Year_2006_Null,
    SUM(CASE WHEN Year_2007 IS NULL THEN 1 ELSE 0 END) AS Year_2007_Null,
    SUM(CASE WHEN Year_2008 IS NULL THEN 1 ELSE 0 END) AS Year_2008_Null,
    SUM(CASE WHEN Year_2009 IS NULL THEN 1 ELSE 0 END) AS Year_2009_Null,
    SUM(CASE WHEN Year_2010 IS NULL THEN 1 ELSE 0 END) AS Year_2010_Null,
    SUM(CASE WHEN Year_2011 IS NULL THEN 1 ELSE 0 END) AS Year_2011_Null,
    SUM(CASE WHEN Year_2012 IS NULL THEN 1 ELSE 0 END) AS Year_2012_Null,
    SUM(CASE WHEN Year_2013 IS NULL THEN 1 ELSE 0 END) AS Year_2013_Null,
    SUM(CASE WHEN Year_2014 IS NULL THEN 1 ELSE 0 END) AS Year_2014_Null,
    SUM(CASE WHEN Year_2015 IS NULL THEN 1 ELSE 0 END) AS Year_2015_Null,
    SUM(CASE WHEN Year_2016 IS NULL THEN 1 ELSE 0 END) AS Year_2016_Null,
    SUM(CASE WHEN Year_2017 IS NULL THEN 1 ELSE 0 END) AS Year_2017_Null,
    SUM(CASE WHEN Year_2018 IS NULL THEN 1 ELSE 0 END) AS Year_2018_Null,
    SUM(CASE WHEN Year_2019 IS NULL THEN 1 ELSE 0 END) AS Year_2019_Null,
    SUM(CASE WHEN Year_2020 IS NULL THEN 1 ELSE 0 END) AS Year_2020_Null,
    SUM(CASE WHEN Year_2021 IS NULL THEN 1 ELSE 0 END) AS Year_2021_Null,
    SUM(CASE WHEN Year_2022 IS NULL THEN 1 ELSE 0 END) AS Year_2022_Null,
    SUM(CASE WHEN Year_2023 IS NULL THEN 1 ELSE 0 END) AS Year_2023_Null,
    SUM(CASE WHEN Year_2024 IS NULL THEN 1 ELSE 0 END) AS Year_2024_Null,
    SUM(CASE WHEN Year_2025 IS NULL THEN 1 ELSE 0 END) AS Year_2025_Null
FROM stg.CO2_Emissions;

-- Identify Records with Missing Country Values
SELECT *
FROM stg.CO2_Emissions
WHERE Country IS NULL;

-- Remove Records with Missing Country Values
DELETE FROM stg.CO2_Emissions
WHERE Country IS NULL;

-- Verify the Remaining Records After Removing NULL Countries
SELECT COUNT(*) AS Total_Rows
FROM stg.CO2_Emissions;


-----UnpivotTable CO2 Emissions
SELECT
    Country,
    CAST(REPLACE(Year_Column, 'Year_', '') AS INT) AS Year,
    Emissions
INTO stg.CO2_Emissions_Unpivoted
FROM stg.CO2_Emissions

UNPIVOT
(
    Emissions
    FOR Year_Column IN
    (
        Year_1965, Year_1966, Year_1967, Year_1968, Year_1969,
        Year_1970, Year_1971, Year_1972, Year_1973, Year_1974,
        Year_1975, Year_1976, Year_1977, Year_1978, Year_1979,
        Year_1980, Year_1981, Year_1982, Year_1983, Year_1984,
        Year_1985, Year_1986, Year_1987, Year_1988, Year_1989,
        Year_1990, Year_1991, Year_1992, Year_1993, Year_1994,
        Year_1995, Year_1996, Year_1997, Year_1998, Year_1999,
        Year_2000, Year_2001, Year_2002, Year_2003, Year_2004,
        Year_2005, Year_2006, Year_2007, Year_2008, Year_2009,
        Year_2010, Year_2011, Year_2012, Year_2013, Year_2014,
        Year_2015, Year_2016, Year_2017, Year_2018, Year_2019,
        Year_2020, Year_2021, Year_2022, Year_2023, Year_2024,
        Year_2025
    )
) AS UnpivotTable;

-- Preview the Transformed CO2 Emissions Data
SELECT * 
FROM stg.CO2_Emissions_Unpivoted;

-- Validate the Transformed Data by Counting Rows, Countries, and Years
SELECT
    COUNT(*) AS Total_Rows,
    COUNT(DISTINCT Country) AS Total_Countries,
    COUNT(DISTINCT Year) AS Total_Years
FROM stg.CO2_Emissions_Unpivoted;
-------------------------------------------------------------------------------------------
--Dim_Country Table 
Select * from stg.Dim_Country

-- Check Table Structure and Column Names
SELECT COLUMN_NAME 
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'stg'
AND TABLE_NAME = 'Dim_Country';

-- Standardize Column Names
EXEC sp_rename 'stg.Dim_Country.Land_area_km', 'Land_area', 'COLUMN';
EXEC sp_rename 'stg.Dim_Country.Population_density_people_km', 'Population_density', 'COLUMN';

-- Check Missing Values Across Country Dimension Columns
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Country IS NULL THEN 1 ELSE 0 END) AS Country_Null,
    SUM(CASE WHEN Region IS NULL THEN 1 ELSE 0 END) AS Region_Null,
    SUM(CASE WHEN Continent IS NULL THEN 1 ELSE 0 END) AS Continent_Null,
    SUM(CASE WHEN Income_group IS NULL THEN 1 ELSE 0 END) AS Income_group_Null,
    SUM(CASE WHEN Capital IS NULL THEN 1 ELSE 0 END) AS Capital_Null,
    SUM(CASE WHEN Latitude IS NULL THEN 1 ELSE 0 END) AS Latitude_Null,
    SUM(CASE WHEN Longitude IS NULL THEN 1 ELSE 0 END) AS Longitude_Null,
    SUM(CASE WHEN Population_people IS NULL THEN 1 ELSE 0 END) AS Population_people_Null,
    SUM(CASE WHEN Land_area IS NULL THEN 1 ELSE 0 END) AS Land_area_Null,
    SUM(CASE WHEN Population_density IS NULL THEN 1 ELSE 0 END) AS Population_density_Null
FROM stg.Dim_Country;

-- Identify Records with Missing Population and Area Information
SELECT *
FROM stg.Dim_Country
WHERE Population_people IS NULL
   OR Land_area IS NULL
   OR Population_density IS NULL;

-- Replace NULL Values in Population and Area Columns with Zero
UPDATE stg.Dim_Country
SET
    Population_people = ISNULL(Population_people, 0),
    Land_area = ISNULL(Land_area, 0),
    Population_density = ISNULL(Population_density, 0);

-- Verify Missing Values After Handling NULLs
SELECT
    COUNT(*) AS Total_Rows,
    SUM(CASE WHEN Population_people IS NULL THEN 1 ELSE 0 END) AS Population_people_Null,
    SUM(CASE WHEN Land_area IS NULL THEN 1 ELSE 0 END) AS Land_area_Null,
    SUM(CASE WHEN Population_density IS NULL THEN 1 ELSE 0 END) AS Population_density_Null
FROM stg.Dim_Country;
-----------------------------------------------------------------------------------------------
-- Merge Mineral Production and Mineral Prices into One Fact Table

SELECT
    p.Country,
    p.Year,
    p.Mineral,
    p.Mineral_Production,
    ISNULL(pr.Price, 0) AS Price
INTO dw.Fact_Minerals
FROM stg.Mineral_Production_Unpivoted AS p
LEFT JOIN stg.Mineral_Prices_Unpivoted AS pr
    ON pr.Year = p.Year
    AND pr.Mineral = CASE p.Mineral
        WHEN 'Lithium' THEN 'Lithium_Carbonate'
        WHEN 'Nickel' THEN 'Nickel_Sulphate'
        ELSE p.Mineral
    END;

---------------------------------------------------------------------------------------------------------------------
-- Load Cleaned Data from Staging Schema into Data Warehouse

Select * Into dw.Fact_BESS From stg.BESS_Unpivoted;
Select * Into dw.Fact_CO2_Emissions from stg.CO2_Emissions_Unpivoted;
Select * Into dw.Fact_Consumption from stg.Consumption_Unpivoted;
Select * Into dw.Fact_Fossil_Reserves from stg.Fossil_Reserves_Unpivoted;
Select * Into dw.Fact_Production from stg.Production_Unpivoted;
Select * Into dw.Dim_Country from stg.Dim_Country;

-----------------------------------------------------------------------------------
-- Create Year Dimension Table

CREATE TABLE dw.Dim_Year (
    Year INT PRIMARY KEY,
    Decade VARCHAR(10)
);

-- Populate Year Dimension with Distinct Years from All Fact Tables
INSERT INTO dw.Dim_Year (Year, Decade)
SELECT
    Year,
    CAST((Year / 10) * 10 AS VARCHAR(4)) + 's'
FROM (
    SELECT Year FROM dw.Fact_BESS WHERE Year IS NOT NULL
    UNION
    SELECT Year FROM dw.Fact_CO2_Emissions WHERE Year IS NOT NULL
    UNION
    SELECT Year FROM dw.Fact_Consumption WHERE Year IS NOT NULL
    UNION
    SELECT Year FROM dw.Fact_Fossil_Reserves WHERE Year IS NOT NULL
    UNION
    SELECT Year FROM dw.Fact_Minerals WHERE Year IS NOT NULL
	UNION
    SELECT Year FROM dw.Fact_Production WHERE Year IS NOT NULL
) AS AllYears;

-- Verify the Created Year Dimension Table
SELECT * FROM dw.Dim_Year ORDER BY Year;

------------------------------------------------------------------------------
-- Verify Data Loaded into Data Warehouse Tables
SELECT * FROM dw.Fact_BESS;
SELECT * FROM dw.Fact_CO2_Emissions;
SELECT * FROM dw.Fact_Consumption;
SELECT * FROM dw.Fact_Fossil_Reserves;
SELECT * FROM dw.Fact_Production;
SELECT * FROM dw.Fact_Minerals;
SELECT * FROM dw.Dim_Country;
SELECT * FROM dw.Dim_Year ORDER BY Year;

----------------------------------------------------------------------------------
-- Create Foreign Keys Linking Fact Tables to the Year Dimension
ALTER TABLE dw.Fact_BESS
ADD CONSTRAINT FK_Fact_BESS_Dim_Year
FOREIGN KEY (Year) REFERENCES dw.Dim_Year(Year);


ALTER TABLE dw.Fact_CO2_Emissions
ADD CONSTRAINT FK_Fact_CO2_Emissions_Dim_Year
FOREIGN KEY (Year) REFERENCES dw.Dim_Year(Year);


ALTER TABLE dw.Fact_Consumption
ADD CONSTRAINT FK_Fact_Consumption_Dim_Year
FOREIGN KEY (Year) REFERENCES dw.Dim_Year(Year);


ALTER TABLE dw.Fact_Fossil_Reserves
ADD CONSTRAINT FK_Fact_Fossil_Reserves_Dim_Year
FOREIGN KEY (Year) REFERENCES dw.Dim_Year(Year);


ALTER TABLE dw.Fact_Minerals
ADD CONSTRAINT FK_Fact_Minerals_Dim_Year
FOREIGN KEY (Year) REFERENCES dw.Dim_Year(Year);


ALTER TABLE dw.Fact_Production
ADD CONSTRAINT FK_Fact_Production_Dim_Year
FOREIGN KEY (Year) REFERENCES dw.Dim_Year(Year);

----------------------------------------------------------------------------
-- Create PK in Dim Country

ALTER TABLE dw.Dim_Country
ADD CONSTRAINT PK_Dim_Country
PRIMARY KEY (Country);
--------------------------------------------------------------------

-- Validate Country Relationships Before Creating Foreign Keys
-- Ensure all Country values in Fact Tables exist in Dim_Country

SELECT 'Fact_BESS' AS Table_Name, COUNT(*) AS Invalid_Rows
FROM dw.Fact_BESS f
LEFT JOIN dw.Dim_Country d
    ON f.Country = d.Country
WHERE d.Country IS NULL

UNION ALL

SELECT 'Fact_CO2_Emissions', COUNT(*)
FROM dw.Fact_CO2_Emissions f
LEFT JOIN dw.Dim_Country d
    ON f.Country = d.Country
WHERE d.Country IS NULL

UNION ALL

SELECT 'Fact_Consumption', COUNT(*)
FROM dw.Fact_Consumption f
LEFT JOIN dw.Dim_Country d
    ON f.Country = d.Country
WHERE d.Country IS NULL

UNION ALL

SELECT 'Fact_Fossil_Reserves', COUNT(*)
FROM dw.Fact_Fossil_Reserves f
LEFT JOIN dw.Dim_Country d
    ON f.Country = d.Country
WHERE d.Country IS NULL

UNION ALL

SELECT 'Fact_Minerals', COUNT(*)
FROM dw.Fact_Minerals f
LEFT JOIN dw.Dim_Country d
    ON f.Country = d.Country
WHERE d.Country IS NULL

UNION ALL

SELECT 'Fact_Production', COUNT(*)
FROM dw.Fact_Production f
LEFT JOIN dw.Dim_Country d
    ON f.Country = d.Country
WHERE d.Country IS NULL;

--------------------------------------------------------------------------------------


-- Create Foreign Keys Linking Fact Tables to the Country Dimension
ALTER TABLE dw.Fact_BESS
ADD CONSTRAINT FK_Fact_BESS_Dim_Country
FOREIGN KEY (Country) REFERENCES dw.Dim_Country(Country);


ALTER TABLE dw.Fact_CO2_Emissions
ADD CONSTRAINT FK_Fact_CO2_Emissions_Dim_Country
FOREIGN KEY (Country) REFERENCES dw.Dim_Country(Country);


ALTER TABLE dw.Fact_Consumption
ADD CONSTRAINT FK_Fact_Consumption_Dim_Country
FOREIGN KEY (Country) REFERENCES dw.Dim_Country(Country);


ALTER TABLE dw.Fact_Fossil_Reserves
ADD CONSTRAINT FK_Fact_Fossil_Reserves_Dim_Country
FOREIGN KEY (Country) REFERENCES dw.Dim_Country(Country);


ALTER TABLE dw.Fact_Minerals
ADD CONSTRAINT FK_Fact_Minerals_Dim_Country
FOREIGN KEY (Country) REFERENCES dw.Dim_Country(Country);


ALTER TABLE dw.Fact_Production
ADD CONSTRAINT FK_Fact_Production_Dim_Country
FOREIGN KEY (Country) REFERENCES dw.Dim_Country(Country);

