-- WINDOW FUNCTIONS
/*
function_name() OVER (
    [PARTITION BY partition_expression]
    [ORDER BY sort_expression]
    [frame_specification]
)

*/

-- OVER
SELECT
category_id,
product_name,
MAX(list_price) OVER() MAX_PRICE
FROM production.products

-- PARTITION BY && ORDER BY 
SELECT
category_id,
product_name,
MAX(list_price) OVER(PARTITION BY category_id ORDER BY category_id DESC) MAX_PRICE
FROM production.products

-- ROW NUMBER
WITH cte_pagination AS (
    SELECT 
        ROW_NUMBER() OVER(ORDER BY first_name) AS row_num,
        first_name,
        last_name,
        city
    FROM sales.customers
)

SELECT * FROM cte_pagination cp
WHERE cp.row_num >= 10 AND cp.row_num <= 100;

SELECT
    first_name,
    last_name,
    city,
    ROW_NUMBER() OVER (
        PARTITION BY city
        ORDER BY first_name
    ) AS row_num
FROM sales.customers
ORDER BY city;

-- RANK && DENSE RANK
-- RANK() leaves gaps after ties. DENSE_RANK() does not.
SELECT 
    RANK() OVER(ORDER BY first_name) AS rank_col,
    DENSE_RANK() OVER(ORDER BY first_name) AS denser_rank_col,
    first_name,
    last_name,
    city
FROM sales.customers

SELECT
    product_name,
    list_price,
    RANK()       OVER (ORDER BY list_price DESC) AS rank_num,
    DENSE_RANK() OVER (ORDER BY list_price DESC) AS dense_rank_num
FROM production.products;

-- NTILE
SELECT product_name,
       list_price,
       NTILE(4) OVER (ORDER BY list_price) AS price_quartile
FROM production.products
ORDER BY list_price

-- LAG & LEAD
-- LAG() accesses the value of a previous row. LEAD() accesses the value of a following row. Both are useful for period-over-period comparisons without a self-join.
/*
LAG  (expression [, offset [, default]]) OVER (partition_clause order_clause)
LEAD (expression [, offset [, default]]) OVER (partition_clause order_clause)
*/
SELECT 
    customer_id,
    order_id,
    order_date,
    LAG(order_date, 1) OVER (PARTITION BY customer_id ORDER BY order_date) AS prev_order_date,
    LEAD(order_date, 1) OVER (PARTITION BY customer_id ORDER BY order_date) AS next_order_date
FROM sales.orders;

-- FIRST_VALUE() and LAST_VALUE()
-- FIRST_VALUE() returns the first value in the window. LAST_VALUE() returns the last.
SELECT
    product_name,
    category_id,
    list_price,
    FIRST_VALUE(product_name) OVER (PARTITION BY category_id ORDER BY list_price) AS cheapest_in_category,
    LAST_VALUE(product_name) OVER (PARTITION BY category_id ORDER BY list_price
    RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS most_expensive_in_category
FROM production.products





