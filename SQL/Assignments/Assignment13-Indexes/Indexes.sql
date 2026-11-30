-- Exercises
-- CTRL + L for execution plan
-- 11.1 - Create sales.orders_heap as a heap copy of sales.orders using SELECT ... INTO. Run SELECT * FROM sales.orders_heap WHERE order_id = 1200; with SET STATISTICS IO ON and record the logical reads. Run the same query against sales.orders and explain the difference using the plan operators.
SET STATISTICS IO ON;
SELECT * 
INTO sales.orders_heap
FROM sales.orders

-- Table 'orders'. Scan count 1, logical reads 9, physical reads 1, page server reads 0, read-ahead reads 7, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
--(1615 rows affected)

SET STATISTICS IO ON;

SELECT * FROM sales.orders_heap
WHERE order_id = 1200;
-- Table 'orders_heap'. Scan count 1, logical reads 7, physical reads 0, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
SELECT *
FROM sales.orders
WHERE order_id = 1200;
-- Table 'orders'. Scan count 0, logical reads 2, physical reads 2, page server reads 0, read-ahead reads 0, page server read-ahead reads 0, lob logical reads 0, lob physical reads 0, lob page server reads 0, lob read-ahead reads 0, lob page server read-ahead reads 0.
/*
Heap have to scab every row of every page
but clusetered index uses b-tree
*/


-- 11.2 - sales.order_items has no index on product_id. Write a query that returns every order line for product_id = 7, record its logical reads and plan, then create an index that turns it into a seek. Is there a Key Lookup? Change the index so there is not.
SET STATISTICS IO ON;
SELECT *
FROM sales.order_items
WHERE product_id = 7;

CREATE INDEX idx_order_items_product_id
ON sales.order_items (product_id);

-- 11.3 - Write a query against sys.indexes and sys.index_columns that lists every index in the production schema with its key and included columns.


-- 11.4 - An index exists on production.products (brand_id, model_year). For each query, say whether it can seek on the index and why:
-- a
SELECT product_name FROM production.products WHERE brand_id = 9;
-- yes as brand_id comes first
-- b
SELECT product_name FROM production.products WHERE model_year = 2018;
-- no as brand_id comes first
-- c
SELECT product_name FROM production.products WHERE brand_id = 9 AND model_year = 2018;
-- yes as brand_id comes first and model_year after

-- 11.5 - The following statement fails. Explain why, and write the two different ways you could make email the clustered key of sales.customers (and what each would cost):
CREATE CLUSTERED INDEX ix_customers_email
ON sales.customers (email);
-- Msg 1902: Cannot create more than one clustered index on table 'sales.customers'.
-- because clustered index is by default create on the primary key of the table and can only be used once

-- 11.6 - Design the indexes for production.products to support both of these frequent queries. Justify the column order and any INCLUDE list:
SELECT product_name, list_price FROM production.products WHERE brand_id = @b ORDER BY list_price;
CREATE NONCLUSTERED INDEX IX_products_brand_id_list_price
ON production.products (brand_id, list_price)
INCLUDE (product_name);

SELECT product_name FROM production.products WHERE category_id = @c AND model_year = @y;
CREATE NONCLUSTERED INDEX IX_products_category_id_model_year
ON production.products (category_id, model_year)
INCLUDE (product_name);

-- 11.7 - Think About It: BikeStores grows to 30 million order lines, loaded nightly into sales.order_items, which now has six non-clustered indexes, and the load takes four hours. A teammate proposes dropping all six indexes permanently. Another proposes leaving them. What would you do instead, and what would you measure before and after to prove it worked?
