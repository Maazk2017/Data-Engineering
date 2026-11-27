-- Pivots
/*
A pivot transforms rows into columns. Data stored as one row per category becomes one
column per category. This is the difference between a normalized database format 
and a spreadsheet-style cross-tab report that analysts and dashboards typically need.
*/

-- How pivot works
/*
SELECT * FROM source_table
PIVOT (
    aggregate_function(column_to_aggregate)
    FOR column_with_pivot_values
    IN ([value1], [value2], [value3], ...)
) AS pivot_alias;
*/

--
SELECT
    category_name,
    COUNT(product_id) AS product_count
FROM production.products p
INNER JOIN production.categories c ON c.category_id = p.category_id
GROUP BY category_name;

SELECT * FROM (
    SELECT category_name, product_id
    FROM production.products p
    INNER JOIN production.categories c ON c.category_id = p.category_id
) AS t
PIVOT (
    COUNT(product_id)
    FOR category_name IN (
        [Children Bicycles],
        [Comfort Bicycles],
        [Cruisers Bicycles],
        [Cyclocross Bicycles],
        [Electric Bikes],
        [Mountain Bikes],
        [Road Bikes]
    )
) AS pivot_table;

-- Adding row groups
SELECT * FROM (
    SELECT category_name, product_id, model_year
    FROM production.products p
    INNER JOIN production.categories c ON c.category_id = p.category_id 
) AS t
PIVOT (
    COUNT(product_id)
        FOR category_name IN (
        [Children Bicycles],
        [Comfort Bicycles],
        [Cruisers Bicycles],
        [Cyclocross Bicycles],
        [Electric Bikes],
        [Mountain Bikes],
        [Road Bikes]
    )
) AS pivot_table;

-- Generating the column list
-- Typing every category name manually is error-prone and breaks when new categories are added. Use QUOTENAME() to generate the list automatically:
DECLARE @columns NVARCHAR(MAX) = '';
SELECT @columns += QUOTENAME(category_name) + ','
FROM production.categories
ORDER BY category_name

SET @columns = LEFT(@columns, LEN(@columns) - 1);
PRINT @columns;

-- Copy this output and paste it into the IN list of your PIVOT query. QUOTENAME() wraps each name in square brackets, which handles spaces and special characters in category names.

-- 8.5 Dynamic Pivot
-- A static IN list breaks when new category values are added to the table. Dynamic SQL builds the IN list at runtime and executes it:
DECLARE @columns NVARCHAR(MAX) = '';
DECLARE @sql NVARCHAR(MAX) = '';

SELECT @columns += QUOTENAME(category_name) + ','
FROM production.categories
ORDER BY category_name;

SET @columns = LEFT(@columns, LEN(@columns) - 1);

SET @sql = '
SELECT * FROM (
    SELECT category_name, product_id, model_year
    FROM production.products p
    INNER JOIN production.categories c ON c.category_id = p.category_id
) AS t
PIVOT (
    COUNT(product_id)
    FOR category_name IN (' + @columns + ')
) AS pivot_table;';

EXECUTE sp_executesql @sql;

-- 8.6 PIVOT with SUM
SELECT * FROM (
    SELECT c.category_name, oi.order_id, 
    oi.quantity * oi.list_price * (1 - oi.discount) AS revenue
    FROM sales.order_items oi
    INNER JOIN production.products p ON p.product_id = oi.product_id
    INNER JOIN production.categories c ON c.category_id = p.category_id
) AS t
PIVOT (
    SUM(revenue)
    FOR category_name IN (
        [Mountain Bikes],
        [Road Bikes],
        [Electric Bikes]
    )
) AS pivot_table;

-- 8.7 UNPIVOT
SELECT store_name, category, revenue
FROM (
    SELECT
        store_name,
        [Mountain Bikes],
        [Road Bikes],
        [Electric Bikes]
    FROM pivot_table
) AS t
UNPIVOT (
    revenue
    FOR category IN (
        [Mountain Bikes],
        [Road Bikes],
        [Electric Bikes]
    )
) AS unpivot_table;

