-- Chapter 1: Querying & Filtering
-- Q1
SELECT c.first_name, c.last_name, c.city
FROM sales.customers c
WHERE c.city IN ('NY', 'CA') AND 
c.email LIKE '%.com' AND c.last_name LIKE 'M%'
ORDER BY c.city, c.last_name;

-- Q2
SELECT p.product_name, p.list_price,
p.list_price - (p.list_price*0.1) discount_price
FROM production.products p
WHERE p.list_price > 500
ORDER BY p.list_price DESC
OFFSET 10 ROWS FETCH NEXT 10 ROWS ONLY; 

-- Q3
SELECT o.order_id, o.order_date, 
o.required_date, o.order_status
FROM sales.orders o
WHERE (o.order_status = 1 OR o.order_status = 2) OR o.shipped_date IS NULL
AND o.order_date BETWEEN '2018-01-01' AND '2018-06-30';


-- Chapter 2: Joins
SELECT c.first_name || ' ' || c.last_name full_name, o.order_id, o.order_date, s.store_name,
p.product_name

FROM sales.orders o

INNER JOIN sales.customers c
ON c.customer_id = o.customer_id

INNER JOIN sales.stores s
ON s.store_id = o.store_id

INNER JOIN  sales.order_items oi
ON oi.order_id = o.order_id

INNER JOIN production.products p
ON p.product_id = oi.product_id

WHERE o.order_date LIKE '2018%'
ORDER BY o.order_date DESC;

-- Q5
SELECT p.product_name, c.category_name,
b.brand_name
FROM
production.products p
LEFT JOIN sales.order_items oi
ON oi.product_id = p.product_id
INNER JOIN production.categories c
ON p.category_id = c.category_id
INNER JOIN production.brands b
ON p.brand_id = b.brand_id
WHERE oi.order_id IS NULL;

-- Q6
SELECT s.first_name || ' ' || s.last_name staff_employee,
m.first_name || ' ' || m.last_name employees_manager,
st.store_name
FROM sales.staffs s
LEFT JOIN sales.staffs m
ON s.manager_id = m.staff_id
INNER JOIN sales.stores st
ON st.store_id = s.store_id;

-- Chapter 3: Views

-- Q7a)
CREATE VIEW sales.vw_order_details AS ( 
SELECT o.order_id, o.order_date, o.order_status,
c.customer_id, c.first_name, c.last_name, p.product_name,
oi.quantity, (oi.quantity * oi.list_price * (1 - oi.discount)) line_total 

FROM sales.orders o
INNER JOIN sales.order_items oi
ON oi.order_id = o.order_id
INNER JOIN sales.customers c
ON o.customer_id = c.customer_id
INNER JOIN production.products p
ON oi.product_id = p.product_id);
-- Q7b)
SELECT vod.first_name || ' ' || vod.last_name full_name, vod.line_total total_spend
FROM sales.vw_order_details vod
WHERE vod.line_total > 10000
AND vod.order_status = 4
ORDER BY vod.line_total DESC;




-- Chapter 4: Aggregation
-- Q8
SELECT COUNT(DISTINCT(o.order_id)) no_dis_orders,
SUM((oi.quantity * oi.list_price * (1 - oi.discount))) total_revenue
FROM sales.orders o
INNER JOIN sales.order_items oi
ON o.order_id = oi.order_id
INNER JOIN production.products p
ON oi.product_id = p.product_id
INNER JOIN production.categories c
ON p.category_id = c.category_id
INNER JOIN production.brands b
ON p.brand_id = b.brand_id
GROUP BY c.category_name, b.brand_name
HAVING COUNT(o.order_id) > 20
ORDER BY total_revenue DESC
OFFSET 0 ROWS FETCH NEXT 5 ROWS ONLY;


-- Q9
SELECT s.store_name, YEAR(o.order_date) order_year, COUNT(DISTINCT(o.order_id)) distinct_orders,
SUM((oi.quantity * oi.list_price * (1 - oi.discount))) total_revenue
FROM  sales.orders o
INNER JOIN sales.stores s
ON o.store_id = s.store_id
INNER JOIN sales.order_items oi
ON o.order_id = oi.order_id
GROUP BY s.store_name, YEAR(o.order_date)
ORDER BY total_revenue DESC;

-- Chapter 5: Subqueries
SELECT c.first_name, c.last_name
FROM sales.customers c
WHERE c.customer_id IN ( 
	SELECT o.customer_id
	FROM sales.orders o
	WHERE o.order_id IN (
			SELECT o.order_id
			FROM sales.order_items oi
			WHERE oi.product_id IN (
				SELECT p.product_id
				FROM production.products p
				WHERE p.brand_id IN (
					SELECT b.brand_id
					FROM production.brands b
					WHERE b.brand_name = 'Electra'
				)
			)
		)
);

-- Q11
SELECT c.*
FROM sales.customers c
WHERE c.customer_id NOT IN (
	SELECT o.customer_id
	FROM sales.orders o
)

-- Q12
SELECT
FROM (
	SELECT c.category_name, SUM((oi.quantity * oi.list_price * (1 - oi.discount))) total_revenue
	FROM sales.order_items oi
	INNER JOIN production.products p
	ON oi.product_id = p.product_id
	INNER JOIN production.categories c
	ON p.category_id = c.category_id
	WHERE 
	
) AS 

