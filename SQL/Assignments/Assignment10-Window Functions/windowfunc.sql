-- 7.1 - Assign a sequential row number to each product ordered by list_price descending. Then assign a second row number partitioned by category_id, resetting within each category.
SELECT
	product_name,
	ROW_NUMBER() OVER(ORDER BY list_price DESC),
	ROW_NUMBER() OVER(PARTITION BY category_id ORDER BY list_price DESC) category_row_num
FROM production.products

-- 7.2 - Write a query that returns each product with its RANK() and DENSE_RANK() by list_price descending within its category. Show a product where the two rankings differ.
SELECT
	product_name,
	list_price,
	RANK() OVER(ORDER BY list_price DESC),
	DENSE_RANK() OVER(ORDER BY list_price DESC)
FROM production.products

-- 7.3 - Use LAG() to calculate the month-over-month revenue change for each store. Show the current month revenue, the previous month revenue, and the difference.
WITH cte_month_rev AS (
	SELECT
		s.store_name,
		YEAR(o.order_date) AS order_year,
		MONTH(o.order_date) AS order_month,
		SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS current_month_rev
	FROM sales.orders o
	INNER JOIN sales.order_items oi ON oi.order_id = o.order_id
	INNER JOIN sales.stores s ON s.store_id = o.store_id
	GROUP BY
		s.store_name,
		YEAR(o.order_date),
		MONTH(o.order_date)
)
SELECT
	store_name,
	order_year,
	order_month,
	current_month_rev,
	LAG(current_month_rev) OVER (PARTITION BY store_name ORDER BY order_year, order_month) AS prev_month_rev,
	current_month_rev - LAG(current_month_rev) OVER (PARTITION BY store_name ORDER BY order_year, order_month) AS change
FROM cte_month_rev;

-- 7.4 - Use NTILE(5) to divide all products into five price bands. Return the product name, price, and band number.
SELECT
	product_name,
	list_price,
	NTILE(5) OVER(ORDER BY list_price) AS band_no
FROM production.products

-- 7.5- Write a query that shows each order with a running total of revenue ordered by order_date. Use ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW.
with order_totals AS (SELECT
	o.order_id,
    o.order_date,
	SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS order_revenue
FROM sales.orders o
INNER JOIN sales.order_items oi ON oi.order_id = o.order_id
GROUP BY o.order_id, o.order_date
)
SELECT
	order_id,
	order_date,
	order_revenue,
	SUM(order_revenue) OVER (
		ORDER BY order_date, order_id
		ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
	) AS running_total_revenue
FROM order_totals
ORDER BY
	order_date,
	order_id

--  - Think About It: Why does LAST_VALUE() require RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING to return the actual last value in the partition, while FIRST_VALUE() works correctly with the default frame? What is the default window frame when ORDER BY is specified, and how does that explain the behavior?
/*
When you put ORDER BY in a window function without writing a frame clause,
SQL defaults to RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
Adding UNBOUNDED FOLLOWING (like ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED
FOLLOWING or RANGE BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) stretches
the frame all the way to the last row of the partition so LAST_VALUE() can actually see it.
(Tip: ROWS is usually safer than RANGE if there are ties in your ORDER BY column.)
*/