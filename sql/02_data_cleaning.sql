-- =========================================================
-- File: 02_data_cleaning.sql
-- Description: Data cleaning, deduplication, type formatting, and validation
-- =========================================================

-- Clean and Populate Production Table
DROP TABLE IF EXISTS clean_superstore_sales;
CREATE TABLE clean_superstore_sales AS
WITH deduplicated AS (
    SELECT *,
           ROW_NUMBER() OVER(
               PARTITION BY order_id, product_id, customer_id, order_date, sales, quantity, discount 
               ORDER BY row_id
           ) AS row_num
    FROM raw_superstore_sales
)
SELECT 
    row_id,
    order_id,
    TO_DATE(order_date, 'YYYY-MM-DD') AS order_date,
    TO_DATE(ship_date, 'YYYY-MM-DD') AS ship_date,
    TRIM(ship_mode) AS ship_mode,
    TRIM(customer_id) AS customer_id,
    TRIM(customer_name) AS customer_name,
    TRIM(segment) AS segment,
    TRIM(country) AS country,
    TRIM(city) AS city,
    TRIM(state) AS state,
    COALESCE(LPAD(TRIM(postal_code), 5, '0'), '00000') AS postal_code,
    TRIM(region) AS region,
    TRIM(product_id) AS product_id,
    TRIM(category) AS category,
    TRIM(sub_category) AS sub_category,
    TRIM(product_name) AS product_name,
    ROUND(sales::numeric, 2) AS sales,
    ABS(quantity) AS quantity,
    ROUND(discount::numeric, 2) AS discount,
    ROUND(profit::numeric, 2) AS profit
FROM deduplicated
WHERE row_num = 1
  AND sales > 0 
  AND quantity > 0;

ALTER TABLE clean_superstore_sales ADD PRIMARY KEY (row_id);

-- Data Validation Checks
SELECT 'Null Order IDs' AS check_type, COUNT(*) FROM clean_superstore_sales WHERE order_id IS NULL
UNION ALL
SELECT 'Invalid Ship Dates', COUNT(*) FROM clean_superstore_sales WHERE ship_date < order_date
UNION ALL
SELECT 'Negative Sales', COUNT(*) FROM clean_superstore_sales WHERE sales <= 0;
