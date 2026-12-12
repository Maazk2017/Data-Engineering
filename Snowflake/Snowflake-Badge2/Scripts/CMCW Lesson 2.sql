ALTER DATABASE "SNOWFLAKE_SAMPLE_DATA"
RENAME TO SNOWFLAKE_SAMPLE_DATA;

-- GRANT PRIVILEDGES
GRANT IMPORTED PRIVILEGES
ON DATABASE SNOWFLAKE_SAMPLE_DATA
TO ROLE SYSADMIN;

--Check the range of values in the Market Segment Column
SELECT DISTINCT (c_mktsegment)
FROM snowflake_sample_data.tpch_sf1.customer;

--Find out which Market Segments have the most customers
SELECT c_mktsegment, COUNT(*)
FROM snowflake_sample_data.tpch_sf1.customer
GROUP BY c_mktsegment
ORDER BY COUNT(*);

-- 🥋 Join and Aggregate Shared Data
-- Nations Table
SELECT n_nationkey, n_name, n_regionkey
FROM snowflake_sample_data.tpch_sf1.nation;

-- Region Tables
SELECT r_regionkey, r_name
FROM snowflake_sample_data.tpch_sf1.region

-- Join the tables and sort
SELECT r_name as region, n_name as nation
FROM snowflake_sample_data.tpch_sf1.nation n
JOIN snowflake_sample_data.tpch_sf1.region r
ON n.n_regionkey = r.r_regionkey
ORDER BY r_name, n_name ASC;

-- Group and count rows per region
SELECT r_name as region, COUNT(n_name)
FROM snowflake_sample_data.tpch_sf1.nation n
JOIN snowflake_sample_data.tpch_sf1.region r
ON n.n_regionkey = r.r_regionkey
GROUP BY r_name;

SELECT * FROM snowflake_sample_data.tpch_sf1.nation;

SELECT * FROM
snowflake_sample_data.tpch_sf1.region;

-- Grant USAGE to SYSADMIN
GRANT USAGE
ON FUNCTION UTIL_DB.PUBLIC.GRADER(VARCHAR, BOOLEAN, NUMBER, NUMBER, VARCHAR)
TO ROLE SYSADMIN;