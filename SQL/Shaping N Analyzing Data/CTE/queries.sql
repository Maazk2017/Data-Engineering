-- CTE'S

-- Simple CTE
WITH cte_sales_amounts (staff, sales, year) AS (
	SELECT
	    first_name + ' ' + last_name,
        SUM(quantity * list_price * (1 - discount)),
        YEAR(order_date)

	FROM sales.orders o
	INNER JOIN sales.order_items i ON i.order_id = o.order_id
	INNER JOIN sales.staffs s ON s.staff_id = o.staff_id
	GROUP BY first_name + ' ' + last_name,
        YEAR(order_date)
)
SELECT staff, sales
FROM cte_sales_amounts
WHERE year = 2018;

-- Multiple CTES

WITH cte_customer_order (oid, customer_full_name, sid) AS (
	SELECT
		o.order_id, 
		c.first_name || ' ' || c.last_name,
		o.staff_id
	FROM sales.customers c
	INNER JOIN sales.orders o
		ON o.customer_id = c.customer_id
),

cte_staff_cust AS (
	SELECT 
		oid, 
		customer_full_name, 
		s.first_name || ' ' || s.last_name AS staff_full_name,
		s.manager_id
	FROM cte_customer_order
	INNER JOIN sales.staffs s 
		ON s.staff_id = sid
),

cte_order_items AS (
	SELECT csc.oid, csc.customer_full_name, csc.staff_full_name, oi.product_id 
	FROM cte_staff_cust csc
	INNER JOIN sales.order_items oi
	ON oi.order_id = csc.oid
),

cte_products AS (
	SELECT coi.oid, coi.customer_full_name, coi.staff_full_name, p.product_name, p.list_price
	FROM cte_order_items coi
	INNER JOIN production.products p
	ON p.product_id = coi.product_id
)

SELECT * FROM cte_products

/*
cte_manager AS (
	SELECT csc.oid, csc.customer_full_name, csc.staff_full_name, s.first_name || ' ' || s.last_name as staff_manager_full_name
	FROM cte_staff_cust csc
	LEFT JOIN sales.staffs s
	ON s.staff_id = csc.manager_id
), */ 



SELECT * FROM cte_manager

-- 
SELECT AVG(count_prod_per_cat) avg_count
FROM (
	SELECT
		p.category_id, COUNT(p.product_id) count_prod_per_cat
	FROM production.products p
	INNER JOIN production.categories c
	ON p.category_id = c.category_id
	GROUP BY p.category_id
) AS sub

WITH cte_avg AS (
	SELECT
		p.category_id, COUNT(p.product_id) count_prod_per_cat
	FROM production.products p
	INNER JOIN production.categories c
	ON p.category_id = c.category_id
	GROUP BY p.category_id
)

SELECT AVG(count_prod_per_cat) FROM cte_avg; 

-- RECURSIVE CTES

WITH cte_numbers (n, weekday) AS (
	SELECT 0, DATENAME(DW, 0)
	UNION ALL
	SELECT n + 1, DATENAME(DW, n + 1)
	FROM cte_numbers
	WHERE n < 6
)
SELECT n, weekday FROM cte_numbers;

WITH cte_org AS (
	-- Anchor: get the top manager (no manager_id)
	SELECT staff_id, first_name, manager_id
	FROM sales.staffs WHERE manager_id IS NULL

	UNION ALL

	-- Recursive: get each manager's direct reports
	SELECT e.staff_id, e.first_name, e.manager_id
	FROM sales.staffs e 
	INNER JOIN cte_org o ON o.staff_id = e.manager_id

)

SELECT * FROM cte_org;

-- CTE WITH WINDOW FUNCTIONS
-- Top 2 products by revenue in each category
WITH ranked_products AS (
    SELECT
        p.product_name,
        c.category_name,
        SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS revenue,
        ROW_NUMBER() OVER (
            PARTITION BY p.category_id
            ORDER BY SUM(oi.quantity * oi.list_price * (1 - oi.discount)) DESC
        ) AS rank_in_category
    FROM production.products p
    INNER JOIN production.categories c ON p.category_id = c.category_id
    INNER JOIN sales.order_items oi ON p.product_id = oi.product_id
    GROUP BY p.product_name, p.category_id, c.category_name
)
SELECT product_name, category_name, revenue
FROM ranked_products
WHERE rank_in_category <= 2
ORDER BY category_name, revenue DESC;