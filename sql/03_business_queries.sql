-- =========================================================
-- File: 03_business_queries.sql
-- Description: Advanced SQL analysis queries for business insights
-- =========================================================

-- Query 1: High-Level Core Metrics
SELECT 
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND(SUM(profit), 2) AS total_profit,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_id) AS total_customers,
    SUM(quantity) AS total_quantity_sold
FROM clean_superstore_sales;

-- Query 2: Profit Margin & Average Order Value (AOV)
SELECT 
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_percentage,
    ROUND(SUM(sales) / COUNT(DISTINCT order_id), 2) AS average_order_value
FROM clean_superstore_sales;

-- Query 3: Monthly Revenue, Prior Year Revenue & YoY Growth (Window Functions)
WITH yearly_monthly_sales AS (
    SELECT 
        EXTRACT(YEAR FROM order_date) AS sales_year,
        EXTRACT(MONTH FROM order_date) AS sales_month,
        SUM(sales) AS current_monthly_sales
    FROM clean_superstore_sales
    GROUP BY 1, 2
),
yoy_comparison AS (
    SELECT 
        sales_year,
        sales_month,
        current_monthly_sales,
        LAG(current_monthly_sales, 12) OVER (ORDER BY sales_year, sales_month) AS prior_year_sales
    FROM yearly_monthly_sales
)
SELECT 
    sales_year,
    sales_month,
    ROUND(current_monthly_sales, 2) AS revenue,
    ROUND(prior_year_sales, 2) AS prior_year_revenue,
    ROUND(((current_monthly_sales - prior_year_sales) / NULLIF(prior_year_sales, 0)) * 100, 2) AS yoy_growth_pct
FROM yoy_comparison
ORDER BY sales_year, sales_month;

-- Query 4: Top 5 and Bottom 5 Products by Profitability
WITH ranked_products AS (
    SELECT 
        product_id,
        product_name,
        category,
        ROUND(SUM(sales), 2) AS total_sales,
        ROUND(SUM(profit), 2) AS total_profit,
        DENSE_RANK() OVER (ORDER BY SUM(profit) DESC) AS top_rank,
        DENSE_RANK() OVER (ORDER BY SUM(profit) ASC) AS bottom_rank
    FROM clean_superstore_sales
    GROUP BY product_id, product_name, category
)
SELECT 'Top Performer' AS performance_group, product_name, category, total_sales, total_profit
FROM ranked_products WHERE top_rank <= 5
UNION ALL
SELECT 'Bottom Performer' AS performance_group, product_name, category, total_sales, total_profit
FROM ranked_products WHERE bottom_rank <= 5
ORDER BY total_profit DESC;

-- Query 5: Category & Sub-Category Performance Analysis
SELECT 
    category,
    sub_category,
    ROUND(SUM(sales), 2) AS category_revenue,
    ROUND(SUM(profit), 2) AS category_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct,
    ROUND(AVG(discount) * 100, 2) AS avg_discount_pct
FROM clean_superstore_sales
GROUP BY category, sub_category
ORDER BY category, category_profit DESC;

-- Query 6: Customer Segmentation & Top Drivers
SELECT 
    customer_id,
    customer_name,
    segment,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_spend,
    ROUND(SUM(profit), 2) AS total_profit_generated,
    NTILE(4) OVER (ORDER BY SUM(sales) DESC) AS customer_value_quartile
FROM clean_superstore_sales
GROUP BY customer_id, customer_name, segment
ORDER BY total_spend DESC
LIMIT 10;

-- Query 7: Regional & State Performance Analysis
SELECT 
    region,
    state,
    COUNT(DISTINCT order_id) AS order_volume,
    ROUND(SUM(sales), 2) AS state_revenue,
    ROUND(SUM(profit), 2) AS state_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS margin_pct
FROM clean_superstore_sales
GROUP BY region, state
HAVING SUM(sales) > 5000
ORDER BY state_profit ASC;

-- Query 8: Discount Tier Analysis
SELECT 
    CASE 
        WHEN discount = 0 THEN '0% No Discount'
        WHEN discount > 0 AND discount <= 0.15 THEN '01% - 15% Low'
        WHEN discount > 0.15 AND discount <= 0.30 THEN '16% - 30% Moderate'
        ELSE '30%+ High Discount'
    END AS discount_tier,
    COUNT(DISTINCT order_id) AS total_orders,
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_pct
FROM clean_superstore_sales
GROUP BY 1
ORDER BY 1;
