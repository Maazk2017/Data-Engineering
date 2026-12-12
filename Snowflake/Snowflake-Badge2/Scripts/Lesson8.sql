CREATE WAREHOUSE ADU_WH
WITH
WAREHOUSE_SIZE = 'XSMALL'
AUTO_SUSPEND = 60
AUTO_RESUME = TRUE
INITIALLY_SUSPENDED = TRUE;

GRANT USAGE ON WAREHOUSE ADU_WH TO ROLE SYSADMIN;

CREATE DATABASE VIN;
USE DATABASE WIN;
CREATE SCHEMA DECODE;

-- 🥋 Max's Decode Tables
--We need a table that will allow WMIs to be decoded into Manufacturer Name, Country and Vehicle Type
CREATE TABLE vin.decode.wmi_to_manuf 
(
     wmi	    varchar(6)
    ,manuf_id	    number(6)
    ,manuf_name	    varchar(50)
    ,country	    varchar(50)
    ,vehicle_type    varchar(50)
 );

 --We need a table that will allow you to go from Manufacturer to Make
--For example, Mercedes AG of Germany and Mercedes USA both roll up into Mercedes
--But they use different WMI Codes
CREATE TABLE vin.decode.manuf_to_make
(
     manuf_id	number(6)
    ,make_name	varchar(50)
    ,make_id	number(5)
);

--We need a table that can decode the model year
-- The year 2001 is represented by the digit 1
-- The year 2020 is represented by the letter L
CREATE TABLE vin.decode.model_year
(
     model_year_code	varchar(1)
    ,model_year_name	varchar(4)
);

--We need a table that can decode which plant at which 
--the vehicle was assembled
--You might have code "A" for Honda and code "A" for Ford
--so you need both the Make and the Plant Code to properly decode 
--the plant code
CREATE TABLE vin.decode.manuf_plants
(
     make_id	number(5)
    ,plant_code	varchar(1)
    ,plant_name	varchar(75)
 );
 
--We need to use a combination of both the Make and VDS 
--to decode many attributes including the engine, transmission, etc
CREATE TABLE vin.decode.make_model_vds
(
     make_id	  number(3)
    ,model_id	  number(6)
    ,model_name	  varchar(50)
    ,vds	  varchar(5)
    ,desc1	  varchar(25)
    ,desc2	  varchar(25)
    ,desc3	  varchar(50)
    ,desc4	  varchar(25)
    ,desc5	  varchar(25)
    ,body_style	  varchar(25)
    ,engine	  varchar(100)
    ,drive_type	  varchar(50)
    ,transmission varchar(50)
    ,mpg  	varchar(25)
);

-- 🥋 A File Format to Help Max Load the Data

--Create a file format and then load each of the 5 Lookup Tables
--You need a file format if you want to load the table
CREATE FILE FORMAT vin.decode.comma_sep_oneheadrow 
type = 'CSV' 
field_delimiter = ',' 
record_delimiter = '\n' 
skip_header = 1 
field_optionally_enclosed_by = '"'  
trim_space = TRUE;

CREATE STAGE aws_s3_bucket
URL = 's3://uni-cmcw/';

LIST @aws_s3_bucket;

-- 🥋 Load the Tables and Check Out the Data
COPY INTO vin.decode.wmi_to_manuf
from @vin.decode.aws_s3_bucket
files = ('Maxs_WMIToManuf_data.csv')
file_format =(format_name = vin.decode.comma_sep_oneheadrow);

COPY INTO vin.decode.manuf_to_make
from @vin.decode.aws_s3_bucket
files = ('Maxs_ManufToMake_Data.csv')
file_format =(format_name = vin.decode.comma_sep_oneheadrow);


COPY INTO vin.decode.model_year
from @vin.decode.aws_s3_bucket
files = ('Maxs_ModelYear_Data.csv')
file_format =(format_name = vin.decode.comma_sep_oneheadrow);

--there's a typo in the file name here. Remember that AWS is case-sensitive and fix the file name
COPY INTO vin.decode.manuf_plants
from @vin.decode.aws_s3_bucket
files = ('Maxs_ManufPlants_Data.csv')
file_format =(format_name = vin.decode.comma_sep_oneheadrow);

--there's one table left to load, and one file left to be loaded. 
--figure out what goes in each of the <bracketed> areas to make the final load
--remember you can use a list command to see the names of the files in the stage
COPY INTO vin.decode.make_model_vds
from  @vin.decode.aws_s3_bucket
files = ('Maxs_MMVDS_Data.csv')
file_format =(format_name = vin.decode.comma_sep_oneheadrow);

-- 🥋 Parsing a VIN Into Its Important Parts

--create a variable and set the value
set sample_vin = 'SAJAJ4FX8LCP55916';
--check to make sure you set the variable above
select $sample_vin;
--parse the vin into it's important pieces
SELECT $sample_vin as VIN
  , LEFT($sample_vin,3) as WMI
  , SUBSTR($sample_vin,4,5) as VDS
  , SUBSTR($sample_vin,10,1) as model_year_code
  , SUBSTR($sample_vin,11,1) as plant_code
;

-- 🥋 A Parsed VIN that Returns Lots of Information

select VIN
, manuf_name
, vehicle_type
, make_name
, plant_name
, model_year_name as model_year
, model_name
, desc1
, desc2
, desc3
, desc4
, desc5
, engine
, drive_type
, transmission
, mpg
from
  ( SELECT $sample_vin as VIN
  , LEFT($sample_vin,3) as WMI
  , SUBSTR($sample_vin,4,5) as VDS
  , SUBSTR($sample_vin,10,1) as model_year_code
  , SUBSTR($sample_vin,11,1) as plant_code
  ) vin
JOIN vin.decode.wmi_to_manuf w 
    ON vin.wmi = w.wmi
JOIN vin.decode.manuf_to_make m
    ON w.manuf_id=m.manuf_id
JOIN vin.decode.manuf_plants p
    ON vin.plant_code=p.plant_code
    AND m.make_id=p.make_id
JOIN vin.decode.model_year y
    ON vin.model_year_code=y.model_year_code
JOIN vin.decode.make_model_vds vds
    ON vds.vds=vin.vds 
    AND vds.make_id = m.make_id;

-- 📓 A User-Defined (Table) Function
-- Replace `m.<actual_vehicle_type_col>` with the column name shown by DESC TABLE vin.decode.manuf_to_make
CREATE OR REPLACE SECURE FUNCTION parse_and_enhance_vin(this_vn VARCHAR(25))
RETURNS TABLE (
    VIN VARCHAR(25),
    manuf_name VARCHAR(25),
    vehicle_type VARCHAR(25),
    make_name VARCHAR(25),
    plant_name VARCHAR(25),
    model_year VARCHAR(25),
    model_name VARCHAR(25),
    desc1 VARCHAR(25),
    desc2 VARCHAR(25),
    desc3 VARCHAR(25),
    desc4 VARCHAR(25),
    desc5 VARCHAR(25),
    engine VARCHAR(25),
    drive_type VARCHAR(25),
    transmission VARCHAR(25),
    mpg VARCHAR(25)
)
AS $$
    SELECT
        vin.VIN,
        w.manuf_name,
        vehicle_type,
        m.make_name,
        p.plant_name,
        y.model_year_name AS model_year,
        vds.model_name,
        vds.desc1,
        vds.desc2,
        vds.desc3,
        vds.desc4,
        vds.desc5,
        vds.engine,
        vds.drive_type,
        vds.transmission,
        vds.mpg
    FROM (
        SELECT
            this_vn AS VIN,
            LEFT(this_vn, 3) AS WMI,
            SUBSTR(this_vn, 4, 5) AS VDS,
            SUBSTR(this_vn, 10, 1) AS model_year_code,
            SUBSTR(this_vn, 11, 1) AS plant_code
    ) vin
    JOIN vin.decode.wmi_to_manuf w
        ON vin.wmi = w.wmi
    JOIN vin.decode.manuf_to_make m
        ON w.manuf_id = m.manuf_id
    JOIN vin.decode.manuf_plants p
        ON vin.plant_code = p.plant_code
        AND m.make_id = p.make_id
    JOIN vin.decode.model_year y
        ON vin.model_year_code = y.model_year_code
    JOIN vin.decode.make_model_vds vds
        ON vds.vds = vin.vds
        AND vds.make_id = m.make_id
$$;

--
select *
from table(vin.decode.PARSE_AND_ENHANCE_VIN('SAJAJ4FX8LCP55916'));

select *
from table(vin.decode.PARSE_AND_ENHANCE_VIN('19UUB2F34LA001631'));
 
select *
from table(vin.decode.PARSE_AND_ENHANCE_VIN('5UXCR6C0XL9C77256'));

--
SELECT CURRENT_ACCOUNT_NAME();
USE ROLE ORGADMIN;
SELECT SYSTEM$ENABLE_GLOBAL_DATA_SHARING_FOR_ACCOUNT('AUTO_DATA_UNLIMITED');

SELECT CURRENT_USER();
SHOW GRANTS TO USER ADU_ADMIN;

USE ROLE orgadmin;
SELECT SYSTEM$ENABLE_GLOBAL_DATA_SHARING_FOR_ACCOUNT('AUTO_DATA_UNLIMITED');

SELECT CURRENT_ORGANIZATION_NAME() || '.' || CURRENT_ACCOUNT_NAME();

SHOW USER FUNCTIONS IN ACCOUNT;







-- set the worksheet drop lists to match the location of your GRADER function
--DO NOT MAKE ANY CHANGES BELOW THIS LINE

--RUN THIS DORA CHECK IN YOUR ORIGINAL TRIAL ACCOUNT (WDE)

select grader(step, (actual = expected), actual, expected, description) as graded_results from (
SELECT 
  'CMCW13' as step
 ,( select count(*) 
   from SNOWFLAKE.ORGANIZATION_USAGE.ACCOUNTS 
   where account_name = 'AUTO_DATA_UNLIMITED' 
   and region like 'AZURE_%'
   and deleted_on is null) as actual
 , 1 as expected
 ,'ADU Account Added on AZURE' as description
); 