-- Q1. Common reasons for missing data in ETL pipelines:
-- 1. Source system allows NULL values
-- 2. Data entry skipped by users
-- 3. Integration failure between systems
-- 4. Data corruption during transfer
-- 5. Late-arriving data

-- Q2. Why blindly deleting rows is bad practice:
-- Deleting rows with missing data:
-- - Reduces dataset size
-- - Creates bias in analytics
-- - Removes potentially valuable records
-- - Affects reporting accuracy

-- Q3. Difference between Listwise and Column deletion:
-- Listwise deletion: Removes entire rows with missing values
-- Column deletion: Removes entire columns with high missing ratio
-- Use listwise when missing rows are very few
-- Use column deletion when column has >70% missing data

-- Q4. Median vs Mean Imputation:
-- Median is preferred for skewed data like income
-- Mean is affected by outliers, median is not

-- Q5. Forward Fill:
-- Forward fill uses previous non-null value
-- Best suited for time-series or sequential data

-- Q6. Why flag missing values before imputation:
-- Flag preserves original missing information
-- Helps in auditing and advanced analytics

-- Q7. Business insight from missing income:
-- Missing income may indicate:
-- - Freelancers
-- - Unreported earnings
-- - New customers
-- - Data collection gaps

-- Q8. Dataset creation
CREATE TABLE customers (
    Customer_ID INT,
    Name VARCHAR(50),
    City VARCHAR(50),
    Monthly_Sales INT,
    Income INT,
    Region VARCHAR(20)
);

INSERT INTO customers VALUES
(101,'Rahul Mehta','Mumbai',12000,65000,'West'),
(104,'Neha Singh','Delhi',NULL,NULL,'North'),
(102,'Anjali Rao','Bengaluru',NULL,NULL,'South'),
(105,'Amit Verma','Pune',18000,58000,NULL),
(107,'Pooja Das','Kolkata',14000,NULL,'East'),
(103,'Suresh Iyer','Chennai',15000,72000,'South'),
(106,'Karan Shah','Ahmedabad',NULL,61000,'West'),
(108,'Riya Kapoor','Jaipur',16000,69000,'North');

-- Identify rows where Region is missing
SELECT * FROM customers
WHERE Region IS NULL;

-- Count records before deletion
SELECT COUNT(*) AS total_records_before FROM customers;

-- Listwise deletion (remove rows with missing Region)
DELETE FROM customers
WHERE Region IS NULL;

-- Count records after deletion
SELECT COUNT(*) AS total_records_after FROM customers;

-- Records lost
SELECT 
    (SELECT COUNT(*) FROM customers) AS remaining_records;


/* Q9. Forward Fill for Monthly_Sales */

-- View before forward fill
SELECT Customer_ID, Monthly_Sales FROM customers;

-- Forward fill using window function
UPDATE customers c
JOIN (
    SELECT Customer_ID,
           LAG(Monthly_Sales) OVER (ORDER BY Customer_ID) AS filled_sales
    FROM customers
) t
ON c.Customer_ID = t.Customer_ID
SET c.Monthly_Sales = t.filled_sales
WHERE c.Monthly_Sales IS NULL;

-- View after forward fill
SELECT Customer_ID, Monthly_Sales FROM customers;


/* Q10. Flagging Missing Income */

-- Add flag column
ALTER TABLE customers ADD Income_Missing_Flag INT;

-- Populate flag (1 = missing, 0 = present)
UPDATE customers
SET Income_Missing_Flag = 
    CASE 
        WHEN Income IS NULL THEN 1 
        ELSE 0 
    END;

-- View updated dataset
SELECT * FROM customers;

-- Count customers with missing income
SELECT COUNT(*) AS missing_income_count
FROM customers
WHERE Income IS NULL;