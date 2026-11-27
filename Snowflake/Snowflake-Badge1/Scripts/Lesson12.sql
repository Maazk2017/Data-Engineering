// Create a Table & File Format for Nested JSON Data
CREATE OR REPLACE TABLE library_card_catalog.public.nested_ingest_json (
    raw_nested_book VARIANT
);

SELECT $1
FROM @util_db.public.MY_INTERNAL_STAGE/json_book_author_nested.txt
(file_format => library_card_catalog.public.json_file_format);

COPY INTO library_card_catalog.public.nested_ingest_json
FROM @util_db.public.MY_INTERNAL_STAGE
FILES = ('json_book_author_nested.txt')
FILE_FORMAT = (FORMAT_NAME = library_card_catalog.public.json_file_format);

SELECT raw_nested_book
FROM nested_ingest_json;

select raw_nested_book:year_published
from nested_ingest_json;

select raw_nested_book:authors
from nested_ingest_json;

//  Use the FLATTEN COMMAND on Nested Data
SELECT value:first_name
FROM nested_ingest_json,
lateral flatten(input => raw_nested_book:authors);

select value:first_name
from nested_ingest_json
,table(flatten(raw_nested_book:authors));

SELECT value:first_name::varchar, value:last_name::varchar
from nested_ingest_json
,lateral flatten(input => raw_nested_book:authors);

//  Create the Tweets Database Infrastructure
CREATE DATABASE SOCIAL_MEDIA_FLOODGATES;

CREATE OR REPLACE TABLE SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INJEST (
    raw_status VARIANT
);


CREATE OR REPLACE FILE FORMAT SOCIAL_MEDIA_FLOODGATES.public.json_file_format
    TYPE = 'JSON'
    COMPRESSION = 'AUTO'
    ENABLE_OCTAL = FALSE
    ALLOW_DUPLICATE = FALSE
    STRIP_OUTER_ARRAY = TRUE
    STRIP_NULL_VALUES = FALSE
    IGNORE_UTF8_ERRORS = FALSE; 

SELECT $1
FROM @util_db.public.MY_INTERNAL_STAGE/nutrition_tweets.json
(file_format => SOCIAL_MEDIA_FLOODGATES.public.json_file_format);

COPY INTO SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INJEST
FROM @util_db.public.MY_INTERNAL_STAGE
files = ('nutrition_tweets.json')
file_format = (format_name = SOCIAL_MEDIA_FLOODGATES.public.json_file_format);

// Run Some Simple Queries on the Nested JSON Tweet Data!
SELECT raw_status
FROM SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INJEST;

SELECT raw_status:entities
FROM SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INJEST

//Explore looking at specific hashtags by adding bracketed numbers
//This query returns just the first hashtag in each tweet
select raw_status:entities:hashtags[0].text
from SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INJEST;


//This version adds a WHERE clause to get rid of any tweet that 
//doesn't include any hashtags
select raw_status:entities:hashtags[0].text
from tweet_ingest
where raw_status:entities:hashtags[0].text is not null;

//Perform a simple CAST on the created_at key
//Add an ORDER BY clause to sort by the tweet's creation date
select raw_status:created_at::date
from tweet_ingest
order by raw_status:created_at::date;

SELECT raw_status:created_at::date
FROM SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INJEST
GROUP BY raw_status:created_at::date;

// Change the INPUT on the FLATTEN to Isolate an Entity

//Flatten statements can return nested entities only (and ignore the higher level objects)
select value
from SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INJEST
,lateral flatten
(input => raw_status:entities:urls);

select value
from SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INJEST
,table(flatten(raw_status:entities:urls));

// Query the Nested JSON Tweet Data!
//Flatten and return just the hashtag text, CAST the text as VARCHAR
select value:text::varchar as hashtag_used
from tweet_ingest
,lateral flatten
(input => raw_status:entities:hashtags);

//Add the Tweet ID and User ID to the returned table so we could join the hashtag back to it's source tweet
select raw_status:user:name::text as user_name
,raw_status:id as tweet_id
,value:text::varchar as hashtag_used
from tweet_ingest
,lateral flatten
(input => raw_status:entities:hashtags);

ALTER TABLE SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INJEST 
RENAME TO SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INGEST;


CREATE OR REPLACE VIEW SOCIAL_MEDIA_FLOODGATES.PUBLIC.HASHTAGS_NORMALIZED AS (
    SELECT raw_status:user:name::text as user_name,
    raw_status:id tweet_id,
    value:text::VARCHAR AS hashtag_used
    FROM tweet_ingest
    , lateral flatten(input => raw_status:entities:hashtags)
);

-- Set your worksheet drop lists. DO NOT EDIT THE DORA CODE.

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
  SELECT 'DWW19' as step
  ,( select count(*) 
    from SOCIAL_MEDIA_FLOODGATES.INFORMATION_SCHEMA.VIEWS 
    where table_name = 'HASHTAGS_NORMALIZED') as actual
  , 1 as expected
  ,'Check number of rows' as description
 ); 