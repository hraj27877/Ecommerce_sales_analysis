-- =========================================================
-- File: 01_schema_creation.sql
-- Description: DDL Script to create PostgreSQL database and staging tables
-- =========================================================

-- Create Staging Table for Raw Data Import
DROP TABLE IF EXISTS raw_superstore_sales;
CREATE TABLE raw_superstore_sales (
    row_id INT PRIMARY KEY,
    order_id VARCHAR(25),
    order_date TEXT,
    ship_date TEXT,
    ship_mode VARCHAR(25),
    customer_id VARCHAR(20),
    customer_name VARCHAR(100),
    segment VARCHAR(50),
    country VARCHAR(50),
    city VARCHAR(50),
    state VARCHAR(50),
    postal_code VARCHAR(20),
    region VARCHAR(25),
    product_id VARCHAR(30),
    category VARCHAR(50),
    sub_category VARCHAR(50),
    product_name VARCHAR(255),
    sales NUMERIC(12, 4),
    quantity INT,
    discount NUMERIC(5, 4),
    profit NUMERIC(12, 4)
);

-- Copy Command for importing local CSV
-- COPY raw_superstore_sales FROM '/path/to/raw_superstore_sales.csv' WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
