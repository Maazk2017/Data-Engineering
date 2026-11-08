-- Ch9
-- 9.1 INSERT

-- single row
INSERT INTO production.categories (category_name) VALUES ('Electric Scooters');


-- multiple rows
INSERT INTO production.brands (brand_name)
VALUES
    ('Cannondale'),
    ('Giant'),
    ('Scott');

-- 9.2
CREATE TABLE production.products_archive (
    product_id INT PRIMARY KEY,
    product_name VARCHAR (255) NOT NULL,
    brand_Id INT NOT NULL,
    category_Id INT NOT NULL,
    model_year SMALLINT NOT NULL,
    list_price DECIMAL (10, 2) NOT NULL
);

INSERT INTO production.products_archive (
    product_id, product_name, brand_id, category_id, model_year, list_price
)
SELECT product_id, product_name, brand_id, category_id, model_year, list_price
FROM production.products
WHERE model_year < 2017;

-- 9.2 UPDATE
-- multiple row update
UPDATE production.products
SET list_price = list_price * 1.05
WHERE category_id = 6 AND model_year = 2018

-- mutiple column update
UPDATE sales.customers
SET phone = '(916) 555-0199', city = 'Sacramento'
WHERE customer_id = 142;

-- update with join
UPDATE p
SET p.list_price = p.list_price * 1.10
FROM production.products p
INNER JOIN production.categories c
ON p.category_id = c.category_id
WHERE c.category_name = 'Electric Bikes';

-- DELETE
DELETE FROM production.products
WHERE model_year < 2016;

-- delete with join
DELETE p
FROM production.products p
INNER JOIN production.categories c
ON p.category_id = c.category_id
WHERE c.category_name =  'Electric Scooters';



-- TRUNCATE TABLE (remove data from table)
TRUNCATE TABLE production.product_archive;

-- MERGE
CREATE TABLE production.products_staging (
	product_id INT NULL,
	product_name VARCHAR (255) NOT NULL,
	brand_Id INT NOT NULL,
	category_id INT NOT NULL,
	model_year SMALLINT NOT NULL,
	list_price DECIMAL (10, 2) NOT NULL
);

MERGE production.products AS target
USING production.products_staging AS source
	ON target.product_id = source.product_id
WHEN MATCHED AND (
	target.list_price <> source.list_price
	OR target.model_year <> source.model_year
)
	THEN UPDATE SET
		target.list_price = source.list_price,
		target.model_year = source.model_year
WHEN NOT MATCHED BY TARGET 
	THEN INSERT (product_name, brand_id, category_id, model_year, list_price)
    VALUES (source.product_name, source.brand_id, source.category_id,
            source.model_year, source.list_price)
WHEN NOT MATCHED BY SOURCE
	THEN DELETE;


-- TRANSACTIONS
-- A transaction groups multiple statements so they all succeed or all fail together. This prevents partial updates from corrupting data.

BEGIN TRANSACTION;

UPDATE sales.orders
SET order_status = 4
WHERE order_id = 1;

UPDATE production.stocks
SET quantity = quantity - 1
WHERE product_id = 6 AND store_id = 1;

COMMIT;

-- If either statement fails, roll back to undo both:
BEGIN TRANSACTION;

BEGIN TRY
    UPDATE sales.orders SET order_status = 4 WHERE order_id = 1;
    UPDATE production.stocks SET quantity = quantity - 1 WHERE product_id = 6 AND store_id = 1;
    COMMIT;
END TRY
BEGIN CATCH
    ROLLBACK;
    THROW;
END CATCH;

-- CREATE TABLE & SCHEMA
CREATE SCHEMA Reporting;
GO

CREATE TABLE Reporting.Employees (
    emp_id INT IDENTITY PRIMARY KEY,
    emp_name VARCHAR(255) NOT NULL,
    designation VARCHAR(255) NOT NULL,
    salary DECIMAL(10, 2) NOT NULL CHECK (salary > 0),
    hire_date DATE NOT NULL DEFAULT GETDATE(),
    email VARCHAR(255) UNIQUE,
    phone_number VARCHAR(50),
    created_at DATETIME2 DEFAULT GETDATE(),
    dept_id INT FOREIGN KEY REFERENCES Reporting.Departments(dept_id),
    is_active BIT NOT NULL DEFAULT 1
);

-- ALTER
-- Add a column
ALTER TABLE sales.customers
ADD loyalty_points INT DEFAULT 0;

-- Modify a column
ALTER TABLE sales.customers
ALTER COLUMN phone VARCHAR(50);

-- Drop a column
ALTER TABLE sales.customers
DROP COLUMN loyalty_points;

-- Add a constraint
ALTER TABLE production.products
ADD CONSTRAINT chk_price CHECK (list_price > 0);




