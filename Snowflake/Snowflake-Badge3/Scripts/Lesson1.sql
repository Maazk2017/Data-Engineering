CREATE DATABASE SMOOTHIES;

GRANT USAGE ON DATABASE SMOOTHIES TO ROLE SYSADMIN;

CREATE TABLE IF NOT EXISTS SMOOTHIES.PUBLIC.FRUIT_OPTIONS (
    FRUIT_ID NUMBER,
    FRUIT_NAME VARCHAR(25)
);

CREATE FILE FORMAT smoothies.public.two_headerrow_pct_delim
type = CSV,
skip_header = 2,
field_delimiter = '%',
trim_space = TRUE
;

SELECT $1, $2, $3, $4, $5
FROM @my_uploaded_files/fruits_available_for_smoothies.txt
(file_format => smoothies.public.two_headerrow_pct_delim)

COPY INTO smoothies.PUBLIC.FRUIT_OPTIONS
FROM @smoothies.public.my_uploaded_files
FILES = ('fruits_available_for_smoothies.txt')
FILE_FORMAT = (FORMAT_NAME = smoothies.public.two_headerrow_pct_delim)
ON_ERROR = ABORT_STATEMENT
VALIDATION_MODE = RETURN_ERRORS
PURGE = TRUE;

-- Reorder Columns During the COPY INTO LOAD
COPY INTO smoothies.PUBLIC.FRUIT_OPTIONS
FROM (SELECT $2 AS FRUIT_ID, $1 AS FRUIT_NAME FROM @my_uploaded_files/fruits_available_for_smoothies.txt)
FILE_FORMAT = (FORMAT_NAME = smoothies.public.two_headerrow_pct_delim)
ON_ERROR = ABORT_STATEMENT
PURGE = TRUE; -- removes the file content from the stage table









