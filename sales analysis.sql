CREATE DATABASE sales_pipeline_db;

USE sales_pipeline_db;

CREATE TABLE sales_pipeline (
    opportunity_id INT,
    sales_agent VARCHAR(100),
    product VARCHAR(100),
    account VARCHAR(100),
    deal_stage VARCHAR(50),
    engage_date DATE,
    close_date DATE,
    close_value DECIMAL(12,2)
);

SELECT COUNT(*) AS total_records
FROM sales_pipeline;

SELECT * 
FROM sales_pipeline
LIMIT 10;

SELECT COUNT(*) AS total_records
FROM sales_pipeline_cleaned;

SELECT 'sales_pipeline' AS table_name, COUNT(*) AS total_records
FROM sales_pipeline
UNION ALL
SELECT 'sales_pipeline_cleaned', COUNT(*)
FROM sales_pipeline_cleaned;

SELECT *
FROM sales_pipeline_cleaned
LIMIT 5;

SHOW COLUMNS FROM sales_pipeline_cleaned;

ALTER TABLE sales_pipeline_cleaned
CHANGE COLUMN `ï»¿opportunity_id`
opportunity_id VARCHAR(20);

ALTER TABLE sales_pipeline_cleaned
MODIFY COLUMN engage_date DATE;

ALTER TABLE sales_pipeline_cleaned
MODIFY COLUMN close_date DATE;

DESCRIBE sales_pipeline_cleaned;

SELECT COUNT(*) AS total_opportunities
FROM sales_pipeline_cleaned;

SELECT
    deal_stage,
    COUNT(*) AS total_opportunities
FROM sales_pipeline_cleaned
GROUP BY deal_stage
ORDER BY total_opportunities DESC;

SELECT DISTINCT deal_stage
FROM sales_pipeline_cleaned;

USE sales_pipeline_db;

CREATE TABLE sales_pipeline_full (
    opportunity_id VARCHAR(20),
    sales_agent VARCHAR(100),
    product VARCHAR(100),
    account VARCHAR(100),
    deal_stage VARCHAR(50),
    engage_date DATE,
    close_date DATE,
    close_value DECIMAL(12,2)
);

SELECT COUNT(*) AS total_records
FROM sales_pipeline_full;

CREATE TABLE sales_pipeline_staging (
    opportunity_id VARCHAR(50),
    sales_agent VARCHAR(100),
    product VARCHAR(100),
    account VARCHAR(100),
    deal_stage VARCHAR(50),
    engage_date VARCHAR(30),
    close_date VARCHAR(30),
    close_value VARCHAR(30)
);

SELECT COUNT(*) AS total_records
FROM sales_pipeline_staging;

SELECT
    deal_stage,
    COUNT(*) AS total_opportunities
FROM sales_pipeline_staging
GROUP BY deal_stage
ORDER BY total_opportunities DESC;

SELECT
    COUNT(*) AS Total_Opportunities,
    SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END) AS Won_Deals,
    SUM(CASE WHEN deal_stage = 'Lost' THEN 1 ELSE 0 END) AS Lost_Deals,
    ROUND(
        SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Win_Rate_Percentage,
    SUM(CASE WHEN deal_stage = 'Won' THEN close_value ELSE 0 END) AS Total_Won_Revenue
FROM sales_pipeline_full;

SELECT
    product,
    COUNT(*) AS total_opportunities,
    SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END) AS won_deals,
    SUM(CASE WHEN deal_stage = 'Won' THEN close_value ELSE 0 END) AS total_won_revenue
FROM sales_pipeline_full
GROUP BY product
ORDER BY total_won_revenue DESC;

SELECT
    sales_agent,
    COUNT(*) AS total_opportunities,
    SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END) AS won_deals,
    SUM(CASE WHEN deal_stage = 'Won' THEN close_value ELSE 0 END) AS total_revenue
FROM sales_pipeline_full
GROUP BY sales_agent
ORDER BY total_revenue DESC;

SELECT
    deal_stage,
    COUNT(*) AS total_opportunities,
    ROUND(
        COUNT(*) * 100.0 /
        (SELECT COUNT(*) FROM sales_pipeline_full), 2
    ) AS percentage
FROM sales_pipeline_full
GROUP BY deal_stage
ORDER BY total_opportunities DESC;

SELECT 'staging' AS table_name, COUNT(*) AS records
FROM sales_pipeline_staging
UNION ALL
SELECT 'full', COUNT(*)
FROM sales_pipeline_full;

TRUNCATE TABLE sales_pipeline_full;

INSERT INTO sales_pipeline_full (
    opportunity_id,
    sales_agent,
    product,
    account,
    deal_stage,
    engage_date,
    close_date,
    close_value
)
SELECT
    opportunity_id,
    sales_agent,
    product,
    account,
    deal_stage,
    STR_TO_DATE(NULLIF(engage_date, ''), '%Y-%m-%d'),
    STR_TO_DATE(NULLIF(close_date, ''), '%Y-%m-%d'),
    CAST(NULLIF(close_value, '') AS DECIMAL(12,2))
FROM sales_pipeline_staging;

SELECT COUNT(*) AS total_records
FROM sales_pipeline_full;

SELECT
    deal_stage,
    COUNT(*) AS total_opportunities,
    ROUND(
        COUNT(*) * 100.0 / 8800, 2
    ) AS percentage
FROM sales_pipeline_full
GROUP BY deal_stage
ORDER BY total_opportunities DESC;

SELECT
    product,
    COUNT(*) AS total_opportunities,
    SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END) AS won_deals,
    SUM(CASE WHEN deal_stage = 'Won' THEN close_value ELSE 0 END) AS total_won_revenue
FROM sales_pipeline_full
GROUP BY product
ORDER BY total_won_revenue DESC;
SELECT
    sales_agent,
    COUNT(*) AS total_opportunities,
    SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END) AS won_deals,
    SUM(CASE WHEN deal_stage = 'Won' THEN close_value ELSE 0 END) AS total_revenue
FROM sales_pipeline_full
GROUP BY sales_agent
ORDER BY total_revenue DESC;

SELECT
    YEAR(close_date) AS sales_year,
    MONTH(close_date) AS sales_month,
    MONTHNAME(close_date) AS month_name,
    SUM(close_value) AS monthly_revenue
FROM sales_pipeline_full
WHERE deal_stage = 'Won'
GROUP BY
    YEAR(close_date),
    MONTH(close_date),
    MONTHNAME(close_date)
ORDER BY
    sales_year,
    sales_month;
    
    SELECT
    product,
    COUNT(*) AS won_deals,
    ROUND(AVG(close_value), 2) AS average_deal_value
FROM sales_pipeline_full
WHERE deal_stage = 'Won'
GROUP BY product
ORDER BY average_deal_value DESC;

SELECT
    product,
    COUNT(*) AS lost_deals,
    SUM(close_value) AS lost_deal_value
FROM sales_pipeline_full
WHERE deal_stage = 'Lost'
GROUP BY product
ORDER BY lost_deals DESC;

SELECT
    product,
    COUNT(*) AS total_opportunities,
    SUM(CASE WHEN deal_stage = 'Lost' THEN 1 ELSE 0 END) AS lost_deals,
    ROUND(
        SUM(CASE WHEN deal_stage = 'Lost' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS lost_rate_percentage
FROM sales_pipeline_full
GROUP BY product
ORDER BY lost_rate_percentage DESC;

SELECT
    sales_agent,
    COUNT(*) AS total_opportunities,
    SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END) AS won_deals,
    ROUND(
        SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS win_rate_percentage
FROM sales_pipeline_full
GROUP BY sales_agent
ORDER BY win_rate_percentage DESC;

SELECT
    account,
    COUNT(*) AS total_opportunities,
    SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END) AS won_deals,
    SUM(CASE
        WHEN deal_stage = 'Won' THEN close_value
        ELSE 0
    END) AS total_won_revenue
FROM sales_pipeline_full
GROUP BY account
ORDER BY total_won_revenue DESC
LIMIT 10;

SELECT
    COUNT(*) AS total_opportunities,
    SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END) AS won_deals,
    SUM(CASE WHEN deal_stage = 'Lost' THEN 1 ELSE 0 END) AS lost_deals,
    ROUND(
        SUM(CASE WHEN deal_stage = 'Won' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS overall_win_rate,
    SUM(CASE WHEN deal_stage = 'Won' THEN close_value ELSE 0 END)
        AS total_won_revenue,
    ROUND(AVG(CASE WHEN deal_stage = 'Won' THEN close_value END), 2)
        AS average_won_deal_value
FROM sales_pipeline_full;