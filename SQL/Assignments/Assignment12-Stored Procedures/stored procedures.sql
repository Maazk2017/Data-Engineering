-- Exercises

-- 10.1 - Create a stored procedure production.uspProductsByCategory that accepts a @category_id INT parameter and returns all products in that category ordered by list_price descending.
CREATE PROCEDURE production.uspProductsByCategory 
	@category_id INT 
AS
BEGIN
	SELECT *
	FROM production.products
	WHERE category_id = @category_id
	ORDER BY list_price DESC;
END;

EXEC production.uspProductsByCategory 2;

-- 10.2 - Modify the procedure from 13.1 to add a second optional parameter @max_price DECIMAL(10,2) = NULL that, when supplied, further filters to products at or below that price.

-- 10.3 - Create a stored procedure that inserts a new customer into sales.customers and returns the new customer_id via an output parameter.
CREATE PROCEDURE sales.usp_AddCustomer
    @first_name  VARCHAR(255),
    @last_name   VARCHAR(255),
    @phone       VARCHAR(25)  = NULL,
    @email       VARCHAR(255),
    @street      VARCHAR(255) = NULL,
    @city        VARCHAR(50)  = NULL,
    @state       VARCHAR(25)  = NULL,
    @zip_code    VARCHAR(5)   = NULL,
    @customer_id INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET @customer_id = NULL;

    BEGIN TRY
        INSERT INTO sales.customers (
            first_name,
            last_name,
            phone,
            email,
            street,
            city,
            state,
            zip_code
        )
        VALUES (
            @first_name,
            @last_name,
            @phone,
            @email,
            @street,
            @city,
            @state,
            @zip_code
        );

        SET @customer_id = CAST(SCOPE_IDENTITY() AS INT);
    END TRY
    BEGIN CATCH
        SET @customer_id = -1;
        THROW;
    END CATCH;
END;

DECLARE @NEWCustomerID INT;
EXEC sales.usp_AddCustomer
    @first_name  = 'Ayesha',
    @last_name   = 'Khan',
    @phone       = '(555) 234-5678',
    @email       = 'ayesha.khan@example.com',
    @street      = '123 Main St',
    @city        = 'New York',
    @state       = 'NY',
    @zip_code    = '10001',
    @customer_id = @NewCustomerID OUTPUT;

SELECT @NewCustomerID AS NewCustomerID;

-- 10.4 - The following procedure compiles but produces unexpected results. Identify the issue:
-- use c.city
CREATE PROCEDURE sales.uspCustomerOrders 
    @city VARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT o.order_id, o.order_date
    FROM sales.orders o
    INNER JOIN sales.customers c ON o.customer_id = c.customer_id
    WHERE c.city = @city;
END;

EXEC sales.uspCustomerOrders 'New York';

-- 10.5 - Create a stored procedure sales.uspMonthlyRevenue that accepts @year INT and @month INT and returns total revenue for that month across all stores. Include a TRY/CATCH block that returns 0 as revenue if any error occurs.
CREATE OR ALTER PROCEDURE sales.uspMonthlyRevenue
    @year  INT,
    @month INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @revenue DECIMAL(18, 2) = 0;

    BEGIN TRY
        SELECT @revenue = COALESCE(
            SUM(oi.quantity * oi.list_price * (1 - oi.discount)),
            0
        )
        FROM sales.orders AS o
        INNER JOIN sales.order_items AS oi
            ON o.order_id = oi.order_id
        WHERE YEAR(o.order_date) = @year
          AND MONTH(o.order_date) = @month;

        SELECT @revenue AS TotalRevenue;
    END TRY
    BEGIN CATCH
        SELECT CAST(0 AS DECIMAL(18, 2)) AS TotalRevenue;
    END CATCH;
END;

EXEC sales.uspMonthlyRevenue @year = 2017, @month = 5;

-- 10.6 - Think About It: A developer argues that storing business logic in stored procedures makes the application harder to maintain because the logic is split between the database and the application code. Another developer argues the opposite: stored procedures centralize logic, making it easier. Under what circumstances is each person correct, and how would you decide where to put the logic for a new feature?
/*
The first developer is right when logic is complex, rapidly evolving, or shared across microservices/app code where splitting it hurts testing and version control; the second is right when multiple clients hit the same database, data integrity or bulk set-based performance is critical, or rules rarely change.
For a new feature, keep domain/workflow logic in the app layer by default, and put it in a stored procedure when it relies heavily on set-based data manipulation, enforces strict database-level invariants/security, or serves multiple consumers directly.
*/
