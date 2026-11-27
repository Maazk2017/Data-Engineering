-- Exercises

-- 8.1 - Write a PIVOT query that shows the number of orders per store per year (2016, 2017, 2018). Store names should be the row labels, years the columns.
SELECT * FROM (
	SELECT o.order_id, s.store_name, YEAR(o.order_date) as order_year
	FROM sales.orders o
	INNER JOIN sales.stores s ON s.store_id = o.store_id
) AS t
PIVOT (
	COUNT(order_id)
	FOR order_year IN ([2016], [2017], [2018])
) AS pivot_table

-- 8.3 - Write a query that generates the column list for all distinct model_year values in production.products using QUOTENAME(). Print the result.
DECLARE @columns NVARCHAR(MAX) = '';

SELECT @columns += QUOTENAME(model_year) + ','
FROM (
    SELECT DISTINCT model_year
    FROM production.products
) AS distinct_years
ORDER BY model_year;

SET @columns = LEFT(@columns, LEN(@columns) - 1);
PRINT @columns;
-- 8.4 - The following PIVOT query returns too many rows. Identify the problem and fix it:
SELECT * FROM (
    SELECT product_name, category_name, product_id, list_price
    FROM production.products p
    INNER JOIN production.categories c ON c.category_id = p.category_id
) AS t
PIVOT (
    COUNT(product_id)
    FOR category_name IN ([Mountain Bikes], [Road Bikes])
) AS pivot_table;

SELECT * FROM (
    SELECT product_id, category_name, product_name
    FROM production.products p
    INNER JOIN production.categories c ON c.category_id = p.category_id
) AS t
PIVOT (
    COUNT(product_id)
    FOR category_name IN ([Mountain Bikes], [Road Bikes])
) AS pivot_table;

-- 8.5 - Write a dynamic PIVOT that automatically includes all distinct model_year values from production.products without hardcoding any years.
DECLARE @columns NVARCHAR(MAX) = '';
DECLARE @sql NVARCHAR(MAX) = '';

SELECT @columns += QUOTENAME(model_year) + ','
FROM (
    SELECT DISTINCT model_year
    FROM production.products
) AS distinct_years
ORDER BY model_year;

SET @columns = LEFT(@columns, LEN(@columns) - 1);
PRINT @columns;

SET @sql = '
SELECT *
FROM (
    SELECT
        product_id,
        product_name,
        model_year
    FROM production.products
) AS src
PIVOT (
    COUNT(product_id)
    FOR model_year IN (' + @columns + ')
) AS pivot_table
ORDER BY product_name;';

EXEC sp_executesql @sql;

-- 8.6 - Think About It: PIVOT requires an explicit IN list of values in standard SQL. If a new category is added to production.categories, a static PIVOT query misses it silently without error. What are the trade-offs of using dynamic SQL to solve this, and in what situations would you still prefer a static list?
/*
the trade of is firstly it is harder to read the dynamic sql
secondly it is vulnerable to sql injections

when the list have fixed year of fixed value/ slowly changing requirements
security is more important

*/

