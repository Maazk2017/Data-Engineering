CREATE OR REPLACE TABLE
VEGETABLE_DETAILS_SOIL_TYPE
(
    PLANT_NAME VARCHAR(25),
    SOIL_TYPE NUMBER(1, 0)
)

-- CREATE A FILE FORMAT
CREATE FILE FORMAT garden_plants.veggies.PIPECOLSEP_ONEHEADROW
type = 'CSV'
field_delimiter = '|'
skip_header = 1;

--  A Copy Into Statement You Can Run
COPY INTO vegetable_details_soil_type
FROM @util_db.public.my_internal_stage 
files = ('VEG_NAME_TO_SOIL_TYPE_PIPE.txt')
file_format = ( format_name=GARDEN_PLANTS.VEGGIES.PIPECOLSEP_ONEHEADROW );

--  Create Another File Format
CREATE FILE FORMAT garden_plants.veggies.COMMASEP_DBLQUOT_ONEHEADROW    
TYPE = 'CSV'
FIELD_DELIMITER = ','
SKIP_HEADER = 1
FIELD_OPTIONALLY_ENCLOSED_BY ='"'; --this means that some values will be wrapped in double-quotes bc they have commas in them

-- 🥋 Explore the Effect of File Formats On Data Interpretation
--The data in the file, with no FILE FORMAT specified

SELECT $1 FROM @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv;
--Same file but with one of the file formats we created earlier  
select $1, $2, $3
from @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv
(file_format => garden_plants.veggies.COMMASEP_DBLQUOT_ONEHEADROW);

--Same file but with the other file format we created earlier
select $1, $2, $3
from @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv
(file_format => garden_plants.veggies.PIPECOLSEP_ONEHEADROW );

--
CREATE FILE FORMAT
garden_plants.veggies.TABSEP_ONEHEADROW
TYPE = 'CSV'
FIELD_DELIMITER = '\t'
SKIP_HEADER = 1;

ALTER FILE FORMAT TABSEP_ONEHEADROW RENAME TO L9_CHALLENGE_FF;

SELECT $1, $2, $3
FROM @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv
(file_format => garden_plants.veggies.L9_CHALLENGE_FF);

-- Create a Soil Type Look Up Table
CREATE OR REPLACE TABLE LU_SOIL_TYPE (
    SOIL_TYPE_ID NUMBER,
    SOIL_TYPE VARCHAR(15),
    SOIL_DESCRIPTION VARCHAR(75)
);

COPY INTO LU_SOIL_TYPE
FROM @util_db.public.my_internal_stage
FILES = ('LU_SOIL_TYPE.tsv')
FILE_FORMAT = (FORMAT_NAME = garden_plants.veggies.L9_CHALLENGE_FF);

SELECT * FROM LU_SOIL_TYPE;

-- 3rd 
CREATE OR REPLACE TABLE VEGETABLE_DETAILS_PLANT_HEIGHT (
    PLANT_NAME VARCHAR(50),
    UOM VARCHAR(10),
    LOW_END_OF_RANGE NUMBER(3, 0),
    HIGH_END_OF_RANGE NUMBER(3, 0)
);

COPY INTO VEGETABLE_DETAILS_PLANT_HEIGHT
FROM @util_db.public.my_internal_stage
FILES = ('veg_plant_height.csv')
FILE_FORMAT = (FORMAT_NAME = garden_plants.veggies.COMMASEP_DBLQUOT_ONEHEADROW);

SELECT * FROM VEGETABLE_DETAILS_PLANT_HEIGHT

