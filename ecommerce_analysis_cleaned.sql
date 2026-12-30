-- =========================================================
-- PROJECT: E-Commerce Sales & Profit Analysis
-- DATABASE: ecommerce_analysis
-- TOOLS: MySQL
-- Import the three CSV files after creating the database/tables.
-- =========================================================

-- 1. DATABASE SETUP
CREATE DATABASE IF NOT EXISTS ecommerce_analysis;
USE ecommerce_analysis;

-- 2. TABLE STRUCTURE
CREATE TABLE IF NOT EXISTS orders (
    order_id VARCHAR(20),
    order_date DATE,
    customer_name VARCHAR(100),
    state VARCHAR(100),
    city VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS order_details (
    order_id VARCHAR(20),
    amount DECIMAL(10,2),
    profit DECIMAL(10,2),
    quantity INT,
    category VARCHAR(50),
    sub_category VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS sales_target (
    month VARCHAR(20),
    category VARCHAR(50),
    target DECIMAL(10,2)
);

-- 3. DATA VALIDATION
SHOW TABLES;

SELECT COUNT(*) AS total_orders FROM orders;
SELECT COUNT(*) AS total_order_details FROM order_details;
SELECT COUNT(*) AS total_sales_targets FROM sales_target;

SELECT * FROM orders LIMIT 10;
SELECT * FROM order_details LIMIT 10;
SELECT * FROM sales_target LIMIT 10;

SELECT
    SUM(order_id IS NULL) AS missing_order_ids,
    SUM(order_date IS NULL) AS missing_order_dates,
    SUM(customer_name IS NULL) AS missing_customer_names
FROM orders;

SELECT
    SUM(order_id IS NULL) AS missing_order_ids,
    SUM(amount IS NULL) AS missing_amounts,
    SUM(profit IS NULL) AS missing_profits,
    SUM(quantity IS NULL) AS missing_quantities
FROM order_details;

SELECT
    SUM(month IS NULL) AS missing_months,
    SUM(category IS NULL) AS missing_categories,
    SUM(target IS NULL) AS missing_targets
FROM sales_target;

-- 4. KEY BUSINESS METRICS
SELECT SUM(amount) AS total_sales
FROM order_details;

SELECT SUM(profit) AS total_profit
FROM order_details;

SELECT COUNT(DISTINCT order_id) AS total_orders
FROM orders;

SELECT SUM(quantity) AS total_quantity_sold
FROM order_details;

SELECT
    ROUND(SUM(od.amount) / COUNT(DISTINCT o.order_id), 2) AS average_order_value
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id;

-- 5. SALES ANALYSIS
SELECT
    category,
    SUM(amount) AS total_sales
FROM order_details
GROUP BY category
ORDER BY total_sales DESC;

SELECT
    sub_category,
    SUM(amount) AS total_sales
FROM order_details
GROUP BY sub_category
ORDER BY total_sales DESC;

SELECT
    MONTH(o.order_date) AS month_number,
    MONTHNAME(o.order_date) AS month_name,
    SUM(od.amount) AS total_sales
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY MONTH(o.order_date), MONTHNAME(o.order_date)
ORDER BY month_number;

SELECT
    o.state,
    SUM(od.amount) AS total_sales
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY o.state
ORDER BY total_sales DESC;

SELECT
    o.city,
    SUM(od.amount) AS total_sales
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY o.city
ORDER BY total_sales DESC
LIMIT 10;

SELECT
    o.customer_name,
    SUM(od.amount) AS total_purchase
FROM orders o
JOIN order_details od
    ON o.order_id = od.order_id
GROUP BY o.customer_name
ORDER BY total_purchase DESC
LIMIT 10;

-- 6. PROFITABILITY ANALYSIS
SELECT
    category,
    SUM(profit) AS total_profit
FROM order_details
GROUP BY category
ORDER BY total_profit DESC;

SELECT
    category,
    SUM(amount) AS total_sales,
    SUM(profit) AS total_profit,
    ROUND(SUM(profit) / NULLIF(SUM(amount), 0) * 100, 2) AS profit_margin_percentage
FROM order_details
GROUP BY category
ORDER BY profit_margin_percentage DESC;

SELECT
    sub_category,
    SUM(profit) AS total_profit
FROM order_details
GROUP BY sub_category
ORDER BY total_profit DESC
LIMIT 5;

-- 7. SALES TARGET ANALYSIS
-- sales_target.month format is like 'Apr-18'.
-- Aggregate actual sales by month/category before joining to avoid
-- multiplying target values across individual order-detail rows.

SELECT
    category,
    SUM(target) AS total_target
FROM sales_target
GROUP BY category
ORDER BY total_target DESC;

WITH monthly_actual AS (
    SELECT
        DATE_FORMAT(o.order_date, '%b-%y') AS month,
        od.category,
        SUM(od.amount) AS actual_sales
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%b-%y'), od.category
)
SELECT
    ma.month,
    ma.category,
    ma.actual_sales,
    st.target,
    ma.actual_sales - st.target AS difference
FROM monthly_actual ma
JOIN sales_target st
    ON ma.month = st.month
    AND ma.category = st.category
ORDER BY STR_TO_DATE(ma.month, '%b-%y'), ma.category;

WITH monthly_actual AS (
    SELECT
        DATE_FORMAT(o.order_date, '%b-%y') AS month,
        od.category,
        SUM(od.amount) AS actual_sales
    FROM orders o
    JOIN order_details od
        ON o.order_id = od.order_id
    GROUP BY DATE_FORMAT(o.order_date, '%b-%y'), od.category
)
SELECT
    ma.category,
    SUM(ma.actual_sales) AS actual_sales,
    SUM(st.target) AS total_target,
    SUM(ma.actual_sales) - SUM(st.target) AS difference
FROM monthly_actual ma
JOIN sales_target st
    ON ma.month = st.month
    AND ma.category = st.category
GROUP BY ma.category
ORDER BY ma.category;

-- END OF PROJECT QUERIES
