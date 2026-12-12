-- 🥋 Set Up a New Database Called INTL_DB
USE ROLE SYSADMIN;
CREATE DATABASE INTL_DB;
USE SCHEMA INTL_DB.PUBLIC;

-- 🥋 Create a Warehouse for Loading INTL_DB
USE ROLE SYSADMIN;
CREATE WAREHOUSE INTL_WH
WITH
WAREHOUSE_SIZE = 'XSMALL'
WAREHOUSE_TYPE = 'STANDARD'
AUTO_SUSPEND = 600
AUTO_RESUME = TRUE;

USE WAREHOUSE INTL_WH;

-- 🥋 Create Table `INT_STDS_ORG_3166`
create or replace table intl_db.public.INT_STDS_ORG_3166 
(iso_country_name varchar(100), 
 country_name_official varchar(200), 
 sovreignty varchar(40), 
 alpha_code_2digit varchar(2), 
 alpha_code_3digit varchar(3), 
 numeric_country_code integer,
 iso_subdivision varchar(15), 
 internet_domain_code varchar(10)
);

-- 🥋 Create a File Format to Load the Table
CREATE OR REPLACE FILE FORMAT UTIL_DB.PUBLIC.PIPE_DBLQUOTE_HEADER_CR
    TYPE = 'CSV',
    COMPRESSION = 'AUTO',
    FIELD_DELIMITER = '|',
    RECORD_DELIMITER = '\r'
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '\042' -- double quotes
    TRIM_SPACE = FALSE;

--
SHOW STAGES IN ACCOUNT;

-- CREATE STAGING 
/*
1. A Stage Is NOT a Table—It's a Bookmark / Window
A Table holds structured rows and columns inside Snowflake (SELECT * FROM my_table).

An Internal Stage is a Snowflake-managed file storage location (like a temporary drop-folder inside Snowflake) where you upload raw files before loading them into a table.

An External Stage (URL = 's3://uni-cmcw') holds no data itself. It is just a pointer/bookmark in Snowflake that says: "Hey, there is an AWS S3 bucket called uni-cmcw out on the internet—let me look inside it and read files from it."

2. How AWS and URL = 's3://uni-cmcw' Fit In
The course author already uploaded the file (iso_countries_utf8_pipe.csv) to their own AWS S3 bucket named uni-cmcw.

Because that file sits on AWS—not on your PC and not inside your Snowflake account—Snowflake needs the URL = 's3://uni-cmcw' so it knows which S3 bucket to reach out to.

LIST @... is like opening that window into the S3 bucket to see the exact file names/paths inside it.

COPY INTO <your_table> FROM @... tells Snowflake: "Read that pipe-delimited CSV file through the stage, parse it using my FILE_FORMAT, and insert the rows into my real Snowflake table."
*/
USE ROLE ACCOUNTADMIN;
CREATE OR REPLACE STAGE UTIL_DB.PUBLIC.aws_s3_bucket
  URL = 's3://uni-cmcw';
GRANT USAGE ON STAGE UTIL_DB.PUBLIC.aws_s3_bucket TO ROLE SYSADMIN;

LIST @util_db.public.aws_s3_bucket;

SELECT
  $1, $2, $3
FROM @util_db.public.aws_s3_bucket/ISO_Countries_UTF8_pipe.csv
(FILE_FORMAT => util_db.public.PIPE_DBLQUOTE_HEADER_CR)
LIMIT 20;


COPY INTO intl_db.public.INT_STDS_ORG_3166 
FROM @util_db.public.aws_s3_bucket
FILES = ('ISO_Countries_UTF8_pipe.csv')
FILE_FORMAT = (format_name = 'util_db.public.PIPE_DBLQUOTE_HEADER_CR');

SELECT COUNT(*) as found, '249' as expected FROM intl_db.public.INT_STDS_ORG_3166;

SELECT COUNT(*) AS objects_found
FROM intl_db.INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'PUBLIC'
  AND TABLE_NAME = 'INT_STDS_ORG_3166';

SELECT ROW_COUNT
FROM intl_db.INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'PUBLIC'
AND TABLE_NAME = 'INT_STDS_ORG_3166';

select  
     iso_country_name
    ,country_name_official,
    alpha_code_2digit
    ,r_name as region
from INTL_DB.PUBLIC.INT_STDS_ORG_3166 i
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.NATION n
on upper(i.iso_country_name)= n.n_name
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.REGION r
on n_regionkey = r_regionkey;

-- Create view

CREATE VIEW intl_db.public.NATIONS_SAMPLE_PLUS_ISO 
(iso_country_name
  ,country_name_official
  ,alpha_code_2digit
  ,region) AS 
select  
     iso_country_name
    ,country_name_official,alpha_code_2digit
    ,r_name as region
from INTL_DB.PUBLIC.INT_STDS_ORG_3166 i
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.NATION n
on upper(i.iso_country_name)= n.n_name
left join SNOWFLAKE_SAMPLE_DATA.TPCH_SF1.REGION r
on n_regionkey = r_regionkey;

-- query the view
select *
from intl_db.public.NATIONS_SAMPLE_PLUS_ISO;


-- Create table currencies
create table intl_db.public.CURRENCIES 
(
  currency_ID integer, 
  currency_char_code varchar(3), 
  currency_symbol varchar(4), 
  currency_digital_code varchar(3), 
  currency_digital_name varchar(30)
)
  comment = 'Information about currencies including character codes, symbols, digital codes, etc.';
--  Create Table Country to Currency
create table intl_db.public.COUNTRY_CODE_TO_CURRENCY_CODE 
  (
    country_char_code varchar(3), 
    country_numeric_code integer, 
    country_name varchar(100), 
    currency_name varchar(100), 
    currency_char_code varchar(3), 
    currency_numeric_code integer
  ) 
  comment = 'Mapping table currencies to countries';

CREATE OR REPLACE FILE FORMAT util_db.public.csv_comma_lf_header
TYPE = 'CSV'
FIELD_DELIMITER = ','
RECORD_DELIMITER = '\n'
SKIP_HEADER = 1;

LIST @util_db.public.aws_s3_bucket;
-- country_code_to_currency_code.csv currencies.csv
SELECT $1, $2, $3
FROM @util_db.public.aws_s3_bucket/country_code_to_currency_code.csv 
(file_format => util_db.public.csv_comma_lf_header)
LIMIT 5;

COPY INTO intl_db.public.CURRENCIES
FROM @util_db.public.aws_s3_bucket
files = ('currencies.csv')
FILE_FORMAT = (format_name = 'util_db.public.csv_comma_lf_header');

COPY INTO intl_db.public.COUNTRY_CODE_TO_CURRENCY_CODE
FROM @util_db.public.aws_s3_bucket
files = ('country_code_to_currency_code.csv')
FILE_FORMAT = (format_name = 'util_db.public.csv_comma_lf_header');

--
CREATE OR REPLACE VIEW intl_db.public.simple_currency (CTY_CODE, CUR_CODE) AS
SELECT
    c.country_char_code,
    c.currency_char_code
FROM intl_db.public.country_code_to_currency_code AS c;


