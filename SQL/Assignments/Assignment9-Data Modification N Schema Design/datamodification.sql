-- Exercises

-- 9.1 - Write an INSERT statement that adds a new brand "Specialized" to production.brands. Then write a second INSERT that adds three products for that brand in one statement.
INSERT INTO production.brands (brand_name) VALUES ('Specialized');

INSERT INTO production.products (product_name, brand_id, category_id, model_year, list_price)
VALUES
('Specialized Allez', (SELECT brand_id FROM production.brands WHERE brand_name = 'Specialized'), 1, 2024, 1200.00),
('Specialized Rockhopper', (SELECT brand_id FROM production.brands WHERE brand_name = 'Specialized'), 1, 2024, 850.00),
('Specialized Sirrus', (SELECT brand_id FROM production.brands WHERE brand_name = 'Specialized'), 1, 2024, 650.00);

-- 9.2 - Write an UPDATE that increases the list_price by 15% for all Mountain Bikes (category_id = 6) with a model_year of 2018.
UPDATE p
SET p.list_price = p.list_price*1.5 
FROM production.products p
INNER JOIN production.categories c
ON p.category_id = c.category_id
WHERE c.category_id = 6 AND p.model_year = 2018

-- 9.3 - The following DELETE is missing a WHERE clause. What does it do and how would you fix it to remove only discontinued products (model year before 2016)?
DELETE FROM production.products;
-- it will delete all the records in products table
DELETE FROM production.products WHERE model_year < 2016

-- 9.4 - Create a production.brands_staging table holding the same columns as production.brands, with brand_id nullable and no IDENTITY. Then write a MERGE statement that synchronizes production.brands from it: update the brand_name when the brand_id matches, insert new brands from staging that do not exist in the main table.
CREATE TABLE production.brands_staging (
	brand_id INT NULL,
	brand_name VARCHAR (255) NOT NULL
);

MERGE production.brands AS target
USING production.brands_staging AS source
	ON target.brand_id = source.brand_id
WHEN MATCHED AND (
	target.brand_name <> source.brand_name 
)
	THEN UPDATE SET
	target.brand_name = source.brand_name

WHEN NOT MATCHED BY TARGET THEN
	INSERT (brand_name)
	VALUES (source.brand_name);

-- 9.5 Create a table sales.order_notes with columns: note_id (identity primary key), order_id (foreign key to sales.orders), note_text (VARCHAR 500), created_at (DATETIME2 with default GETDATE()), and a CHECK constraint ensuring note_text is not an empty string.
CREATE TABLE sales.order_notes (
	note_id INT IDENTITY PRIMARY KEY,
	order_id INT FOREIGN KEY REFERENCES sales.orders(order_id),
	note_text VARCHAR(500) CHECK(note_text <> ''),
	created_at DATETIME2 DEFAULT GETDATE()

);

-- 9.6 - Write a transaction that transfers a product from production.stocks at store_id = 1 to store_id = 2 by decrementing quantity in store 1 and incrementing in store 2. Wrap it in TRY/CATCH so either both changes commit or neither does.
BEGIN TRANSACTION;

BEGIN TRY
	UPDATE production.stocks
	SET quantity = quantity - 1
	WHERE store_id = 1;

	UPDATE production.stocks
	SET quantity = quantity - 1
	WHERE store_id = 2;

	COMMIT;
END TRY




BEGIN CATCH
	ROLLBACK;
	THROW;
END CATCH;

-- 9.7 - Think About It: DELETE FROM table and TRUNCATE TABLE table both remove all rows. A developer says they are interchangeable. Identify at least three situations where this claim is wrong and the difference matters.
/* delete is a dml and trunc is ddl
	delete can filter using where clause trunc removes everything without filtering
	trunc can bypass constraints delete can get constraints
/*