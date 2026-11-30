-- Indexes
-- index is a data structure that helps retrive the data quickly
SELECT * FROM sys.indexes;
SELECT * FROM sys.tables;
SELECT OBJECT_SCHEMA_NAME(i.object_id) + '.' + OBJECT_NAME(i.object_id) AS table_name,
	i.name  index_name,
	i.type_desc  index_type
FROM sys.indexes i
INNER JOIN sys.tables t
ON t.object_id = i.object_id
WHERE i.index_id > 0
ORDER BY table_name, i.index_id;

--
SELECT * FROM sys.partitions;
SELECT * FROM sys.allocation_units;
SELECT
    OBJECT_SCHEMA_NAME(p.object_id) + '.' + OBJECT_NAME(p.object_id) AS table_name,
    SUM(p.rows)        AS row_count,
    SUM(a.data_pages)  AS data_pages
FROM sys.partitions AS p
INNER JOIN sys.allocation_units AS a
    ON a.container_id = p.partition_id
WHERE p.index_id IN (0, 1)
  AND OBJECT_SCHEMA_NAME(p.object_id) IN ('sales', 'production')
GROUP BY p.object_id
ORDER BY row_count DESC;

-- 11.2 Heaps and the full table scan
SELECT *
INTO sales.customers_heap
FROM sales.customers;

SET STATISTICS IO ON;
SELECT customer_id, first_name, last_name, city, state
FROM sales.customers_heap
WHERE customer_id = 14;

-- B-TREE
SELECT
    s.index_level,
    s.page_count,
    s.record_count
FROM sys.dm_db_index_physical_stats(
         DB_ID(), OBJECT_ID('sales.customers'), 1, NULL, 'DETAILED') AS s
ORDER BY s.index_level DESC;

/*
11.4 Clustered Indexes: Tracing a Lookup
A clustered index does two things to a table:

It physically sorts the rows by the index key, from lowest to highest, across the data pages.
It builds a B-tree over those sorted pages.
*/

CREATE CLUSTERED INDEX idx_customers_email
ON sales.customers(email) -- by default index is nonclustered
/*
cannot make more than one clusted index on one table 
which is usally used by primary key
*/

-- NON-CLUSTERED INDEX
-- 11.5 Non-Clustered Indexes: A Separate Map
-- A non-clustered index leaves the table exactly as it is, heap or clustered, and builds a second B-tree beside it, sorted by its own key.
SET STATISTICS IO ON;

SELECT customer_id, first_name, last_name, email
FROM sales.customers
WHERE last_name = 'Garcia';

CREATE INDEX idx_customers_last_name
ON sales.customers (last_name);

-- 11.6 Clustered vs Non-Clustered






-- Droping Index

DROP INDEX IF EXISTS PK__customer__CD65CB859D0F79B7 ON sales.customers;

CREATE INDEX idx_customers_email ON sales.customers(email);
CREATE INDEX idx_customers_email_id ON sales.customers(email, customer_id);

-- Unique index
CREATE UNIQUE INDEX ix_customers_email
ON sales.customers (email);

-- 11.8 Composite Indexes and the Leftmost Prefix Rule
CREATE INDEX ix_customers_name
ON sales.customers (last_name, first_name);
-- order or composite index matters
