USE DATABASE LIBRARY_CARD_CATALOG;
USE ROLE SYSADMIN;

// Create an Ingestion Table for JSON Data
CREATE TABLE library_card_catalog.public.author_ingest_json
(
    raw_author VARIANT
);

// Create a File Format to Load the JSON Data
CREATE OR REPLACE FILE FORMAT library_card_catalog.public.json_file_format
    TYPE = 'JSON'
    COMPRESSION = 'AUTO'
    ENABLE_OCTAL = FALSE
    ALLOW_DUPLICATE = FALSE
    STRIP_OUTER_ARRAY = TRUE
    STRIP_NULL_VALUES = FALSE
    IGNORE_UTF8_ERRORS = FALSE;

SELECT $1
FROM @util_db.public.my_internal_stage/author_with_header.json
(file_format => library_card_catalog.public.json_file_format);

COPY INTO library_card_catalog.public.author_ingest_json
FROM @util_db.public.my_internal_stage
files = ('author_with_header.json')
file_format = (format_name = library_card_catalog.public.json_file_format);

SELECT * FROM library_card_catalog.public.author_ingest_json;

// Query the JSON Data
SELECT raw_author:AUTHOR_UID
FROM author_ingest_json;

//returns the data in a way that makes it look like a normalized table
SELECT 
 raw_author:AUTHOR_UID
,raw_author:FIRST_NAME::STRING as FIRST_NAME
,raw_author:MIDDLE_NAME::STRING as MIDDLE_NAME
,raw_author:LAST_NAME::STRING as LAST_NAME
FROM AUTHOR_INGEST_JSON;

-- Set your worksheet drop lists. DO NOT EDIT THE DORA CODE.
select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
  SELECT 'DWW16' as step
  ,( select row_count 
    from LIBRARY_CARD_CATALOG.INFORMATION_SCHEMA.TABLES 
    where table_name = 'AUTHOR_INGEST_JSON') as actual
  ,6 as expected
  ,'Check number of rows' as description
 ); 
