-- ROLLUP, CUBE and GROUPING SETS
SELECT
    s.store_name,
    YEAR(o.order_date) AS order_year,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi
    ON oi.order_id = o.order_id
INNER JOIN sales.stores AS s
    ON s.store_id = o.store_id
GROUP BY s.store_name, YEAR(o.order_date)
ORDER BY s.store_name, order_year;

-- 12.1 The Obvious Fix: UNION ALL
SELECT s.store_name, YEAR(o.order_date) AS order_year,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi ON oi.order_id = o.order_id
INNER JOIN sales.stores AS s ON s.store_id = o.store_id
GROUP BY s.store_name, YEAR(o.order_date)

UNION ALL

SELECT s.store_name, NULL,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount))
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi ON oi.order_id = o.order_id
INNER JOIN sales.stores AS s ON s.store_id = o.store_id
GROUP BY s.store_name

UNION ALL

SELECT NULL, NULL,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount))
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi ON oi.order_id = o.order_id
INNER JOIN sales.stores AS s ON s.store_id = o.store_id;

-- 12.2 GROUPING SETS: Name Every Grouping You Want
SELECT
    s.store_name,
    YEAR(o.order_date) AS order_year,
    SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue
FROM sales.orders o
INNER JOIN sales.order_items oi ON o.order_id = oi.order_id
INNER JOIN sales.stores s ON s.store_id = o.store_id
GROUP BY GROUPING SETS (
    (s.store_name, YEAR(o.order_date)),
    (s.store_name), -- subtotal per store
    () -- grand total
);

-- 12.3 ROLLUP: Subtotals Down a Hierarchy
/*
Store, then year inside the store, is a hierarchy, and subtotals for a hierarchy follow 
a fixed pattern: drop the last column, then the next, until nothing is left. ROLLUP writes
that pattern for you:

*/

/*
GROUP BY ROLLUP (s.store_name, YEAR(o.order_date))

-- is exactly the same as
GROUP BY GROUPING SETS (
    (s.store_name, YEAR(o.order_date)),
    (s.store_name),
    ()
)
*/

-- 12.4 CUBE: Every Combination
/*
CUBE produces a subtotal for every combination of the listed columns: all of them, 
each one on its own, and none.
*/

/*
GROUP BY CUBE (s.store_name, YEAR(o.order_date))

-- is exactly the same as
GROUP BY GROUPING SETS (
    (s.store_name, YEAR(o.order_date)),
    (s.store_name),
    (YEAR(o.order_date)),
    ()
)
*/

--12.5 Labelling the Totals: GROUPING() and GROUPING_ID()
SELECT
    YEAR(o.shipped_date) AS shipped_year,
    COUNT(*) AS orders,
    GROUPING(YEAR(o.shipped_date)) AS is_total
FROM sales.orders AS o
GROUP BY ROLLUP (YEAR(o.shipped_date));

SELECT
    CASE WHEN GROUPING(s.store_name) = 1 THEN 'All stores'
         ELSE s.store_name END AS store,
    CASE WHEN GROUPING(YEAR(o.order_date)) = 1 THEN 'All years'
         ELSE CAST(YEAR(o.order_date) AS VARCHAR(4)) END AS order_year,
    CAST(SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS DECIMAL(12, 2)) AS revenue
FROM sales.orders AS o
INNER JOIN sales.order_items AS oi ON oi.order_id = o.order_id
INNER JOIN sales.stores AS s ON s.store_id = o.store_id
GROUP BY ROLLUP (s.store_name, YEAR(o.order_date))
ORDER BY GROUPING(s.store_name), s.store_name,
         GROUPING(YEAR(o.order_date)), YEAR(o.order_date);

