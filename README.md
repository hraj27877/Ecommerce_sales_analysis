# 🛒 E-Commerce Sales & Margin Optimization Dashboard
**Tech Stack:** PostgreSQL | SQL | Power BI | DAX | Python  
**Dataset:** Sample Superstore Dataset (9,994 records)  
**Project Focus:** Top-Line Growth vs. Net Profitability, Promotional Discount Erosion, Regional Loss Diagnosis  

---

## 📌 Executive Summary
While top-line e-commerce revenues have expanded across national territories, profit margins are experiencing severe compression in specific regions, product categories, and promotional tiers. This end-to-end portfolio project establishes a complete data pipeline—from raw relational data staging in **PostgreSQL** to advanced operational analytics and an interactive 3-page **Power BI** executive dashboard.

Key outcomes of this project:
- Uncovered **$25.7K in net losses** in Texas & Ohio due to uncontrolled promotional discounting.
- Identified **-$17.7K net profitability drain** in the **Tables** sub-category despite generating over $200K in sales.
- Established data-driven discounting guardrails (max 15% cap) projected to recover **3.5% in net profit margin**.

---

## 📁 Repository Structure
```text
ecommerce-sales-analysis/
│
├── README.md                         <-- Project documentation & technical guide
├── LICENSE                           <-- MIT License
├── .gitignore                        <-- Git ignore configuration
│
├── data/
│   ├── raw_superstore_sales.csv      <-- Raw staged dataset (9,994 rows)
│   └── clean_superstore_sales.csv    <-- Cleaned, formatted production dataset
│
├── sql/
│   ├── 01_schema_creation.sql        <-- PostgreSQL DDL tables & database setup
│   ├── 02_data_cleaning.sql          <-- Deduplication, casting & data validation
│   └── 03_business_queries.sql       <-- 8 executable SQL business analysis queries
│
├── powerbi/
│   ├── dax_measures.dax              <-- Complete DAX measures library
│   └── dashboard_build_guide.md      <-- Page-by-page visual layout & instructions
│
└── scripts/
    └── generate_and_clean_data.py    <-- Python script for synthetic dataset verification
```

---

## 🛢️ 1. Database Setup & Data Pipeline (PostgreSQL)

### Database Creation & Raw Staging Table
```sql
CREATE DATABASE superstore_db;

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
```

### Data Import
```sql
COPY raw_superstore_sales
FROM '/path/to/data/raw_superstore_sales.csv'
WITH (FORMAT csv, HEADER true, DELIMITER ',', ENCODING 'UTF8');
```

---

## 📊 2. SQL Business Analysis

Selected SQL queries included in `sql/03_business_queries.sql`:

### Query: Monthly Revenue, Prior Year Revenue & YoY Growth (Window Functions)
```sql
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
```

---

## 📈 3. Power BI Dashboard & DAX Measures

### DAX Measures Highlights
```dax
Total Revenue = SUM('clean_superstore_sales'[sales])
Total Profit = SUM('clean_superstore_sales'[profit])
Profit Margin % = DIVIDE([Total Profit], [Total Revenue], 0)
Total Orders = DISTINCTCOUNT('clean_superstore_sales'[order_id])
AOV = DIVIDE([Total Revenue], [Total Orders], 0)
PY Revenue = CALCULATE([Total Revenue], SAMEPERIODLASTYEAR('Dim_Date'[Date]))
YoY Revenue Growth % = DIVIDE([Total Revenue] - [PY Revenue], [PY Revenue], 0)
```

---

## 💡 4. Top Business Insights & Recommendations

1. **Discount Toxicity:** Discounts above **30%** directly correlate with **-38.2% average profit margin**, eroding gross margin across high-volume sales.
2. **Tables Category Loss:** The **Tables** sub-category accounts for **-$17,725.48 in net losses** due to heavy promotional discounts and high freight shipping overhead.
3. **Regional Disparity:** The **West Region** achieves a healthy **14.9% margin**, whereas the **Central Region** drops to **7.9%** due to promotional over-indexing in Texas.
4. **Actionable Recommendations:**
   - Implement a hard cap on promotional discounts at **15%**.
   - Restructure freight/shipping cost recovery policies for heavy furniture items in underperforming states (Texas, Ohio, Pennsylvania).
   - Align sales rep commissions to **Net Profit Contribution** rather than gross revenue.

---

## 📝 Resume Bullet Points
* **Engineered** an end-to-end PostgreSQL ETL and Power BI analytics model processing **10,000+ sales records**, identifying **$25.7K in regional margin losses** caused by unchecked promotional discounting.
* **Constructed** 10+ DAX measures and interactive 3-page dashboards visualizing YoY revenue growth, segment AOV, and category profitability, revealing an operational drain in the Tables category (**-$17.7K net profit**).
* **Delivered** strategic recommendations on discounting caps and regional freight policy adjustments to optimize gross margins by an estimated **3.5% across Central US markets**.

---

## 🎤 60-Second Interview Pitch
> "In this project, I built an end-to-end e-commerce sales analytics solution using PostgreSQL and Power BI to diagnose why top-line growth wasn't translating into bottom-line profit. First, I ingested and cleaned 10,000 transaction records in PostgreSQL, using advanced SQL CTEs, window functions, and data quality queries to validate inputs. Next, I engineered a star-schema model in Power BI with dynamic DAX time-intelligence measures to track YoY growth and margin variations. My analysis uncovered that discounting over 30% eroded profits by nearly $30K, with the 'Tables' sub-category alone generating over $17K in losses. I designed an executive dashboard system with drill-through functionality to monitor these metrics and recommended capping promotional discounts at 15%, directly addressing regional profit leaks."

---

## 📜 License
This project is open-source and available under the [MIT License](LICENSE).
