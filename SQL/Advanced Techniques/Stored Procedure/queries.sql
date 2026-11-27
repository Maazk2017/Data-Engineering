-- STORED PROCEDURES

-- 10.1 Creating a Stored Procedure
/*
CREATE PROCEDURE schema_name.procedure_name
    @parameter1 data_type,
    @parameter2 data_type
AS
BEGIN
    -- SQL statements
END;
*/

CREATE PROCEDURE production.uspProductList
AS
BEGIN
    SELECT
        product_name,
        list_price
    FROM production.products
    ORDER BY product_name;
END;

-- 10.2 Executing a Stored Procedure
EXEC production.uspProductList;

-- 10.3 Input Parameters
CREATE PROCEDURE production.uspFindProducts
    @min_price DECIMAL(10, 2)
    @max_price DECIMAL(10, 2)
AS 
BEGIN
    SELECT product_name, list_price
    FROM production.products
    WHERE list_price BETWEEN @min_price AND @max_price
    ORDER BY list_price;
END;

EXEC production.uspFindProducts 100, 500;

-- 10.4 Default Parameter Values
CREATE PROCEDURE production.uspFindProducts
    @min_price DECIMAL(10, 2) = 0,
    @max_price DECIMAL(10, 2) = 999999
AS
BEGIN
    SELECT product_name, list_price
    FROM production.products
    WHERE list_price BETWEEN @min_price AND @max_price
    ORDER BY list_price;
END;

-- 10.5 Variables
CREATE PROCEDURE production.uspGetProductList
    @model_year SMALLINT
AS
BEGIN
    DECLARE @product_list VARCHAR(MAX);
    SET @product_list = '';

    SELECT @product_list = @product_list + product_name + CHAR(10)
    FROM production.products
    WHERE model_year = @model_year
    ORDER BY product_name;

    PRINT @product_list;
    
END;

EXEC production.uspGetProductList 2018;

-- CHAR(10) inserts a line break between names. PRINT outputs to the messages tab in SSMS.

-- 10.6 OUTPUT Parameters
CREATE PROCEDURE production.uspFindProductsCount
    @min_price    DECIMAL(10, 2) = 0,
    @max_price    DECIMAL(10, 2) = 999999,
    @product_count INT OUTPUT
AS
BEGIN
    SELECT
        product_name,
        list_price
    FROM production.products
    WHERE list_price BETWEEN @min_price AND @max_price
    ORDER BY list_price;

    SELECT @product_count = @@ROWCOUNT;
END;

DECLARE @count INT;
EXEC production.uspFindProductsCount
    @min_price    = 100,
    @max_price    = 500,
    @product_count = @count OUTPUT;

SELECT @count AS products_found;

-- 10.7 Error Handling in Procedures
CREATE PROCEDURE sales.uspInsertOrder
    @customer_id INT,
    @store_id INT,
    @staff_id INT,
    @order_id INT OUTPUT
AS
BEGIN
    BEGIN TRY
        INSERT INTO sales.orders (customer_id, order_status, order_date, store_id, staff_id)
        VALUES (@customer_id, 1, GETDATE(), @store_id, @staff_id);

        SET @order_id = SCOPE_IDENTITY();
    END TRY
    BEGIN CATCH
        SET @order_id = -1;
        THROW;
    END CATCH;
END;

-- SCOPE_IDENTITY() returns the last identity value inserted in the current scope. If the INSERT fails, @order_id is set to -1 and the error is re-thrown to the caller with THROW.

-- 10.8 Modifying a Stored Procedure
ALTER PROCEDURE production.uspFindProducts
    @min_price DECIMAL(10, 2) = 0,
    @max_price DECIMAL(10, 2) = 999999,
    @category_id INT = NULL
AS
BEGIN
    SELECT product_name, list_price
    FROM production.products
    WHERE list_price BETWEEN @min_price AND @max_price
      AND (@category_id IS NULL OR category_id = @category_id)
    ORDER BY list_price;
END;

-- The (@category_id IS NULL OR category_id = @category_id) pattern is a standard way to make a filter optional. If @category_id is not passed, the condition is always true and all categories are returned.

-- 10.9 Dropping a Stored Procedure
DROP PROCEDURE IF EXISTS production.uspFindProducts




