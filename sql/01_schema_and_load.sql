-- ============================================================================
-- Retail360 - MySQL Star Schema DDL & Data Ingestion
-- ============================================================================

CREATE DATABASE IF NOT EXISTS retail360;
USE retail360;

-- Drop existing tables in dependency order for idempotent re-runs
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_customers;
DROP TABLE IF EXISTS dim_products;
DROP TABLE IF EXISTS dim_date;

-- 1. Dimension: Customers
CREATE TABLE dim_customers (
    customer_id   VARCHAR(20)  PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    segment       VARCHAR(30)  NOT NULL,
    region        VARCHAR(30)  NOT NULL,
    city          VARCHAR(50)  NOT NULL,
    signup_date   DATE         NOT NULL
);

-- 2. Dimension: Products
CREATE TABLE dim_products (
    product_id    VARCHAR(20)   PRIMARY KEY,
    product_name  VARCHAR(120)  NOT NULL,
    category      VARCHAR(40)   NOT NULL,
    sub_category  VARCHAR(40)   NOT NULL,
    unit_cost     DECIMAL(10,2) NOT NULL,
    unit_price    DECIMAL(10,2) NOT NULL
);

-- 3. Dimension: Date
CREATE TABLE dim_date (
    date_key      DATE        PRIMARY KEY,
    year          SMALLINT    NOT NULL,
    quarter       VARCHAR(4)  NOT NULL,
    month_num     TINYINT     NOT NULL,
    month_name    VARCHAR(10) NOT NULL,
    year_month    CHAR(7)     NOT NULL,
    day_of_week   VARCHAR(10) NOT NULL,
    is_weekend    TINYINT(1)  NOT NULL
);

-- 4. Fact: Sales
CREATE TABLE fact_sales (
    order_id      VARCHAR(20)   PRIMARY KEY,
    order_date    DATE          NOT NULL,
    ship_date     DATE          NOT NULL,
    ship_mode     VARCHAR(30)   NOT NULL,
    customer_id   VARCHAR(20)   NOT NULL,
    product_id    VARCHAR(20)   NOT NULL,
    quantity      INT           NOT NULL,
    unit_price    DECIMAL(10,2) NOT NULL,
    discount_rate DECIMAL(5,2)  NOT NULL,
    sales_amount  DECIMAL(12,2) NOT NULL,
    total_cost    DECIMAL(12,2) NOT NULL,
    profit        DECIMAL(12,2) NOT NULL,
    CONSTRAINT fk_sales_customer FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id),
    CONSTRAINT fk_sales_product  FOREIGN KEY (product_id)  REFERENCES dim_products(product_id),
    CONSTRAINT fk_sales_date     FOREIGN KEY (order_date)  REFERENCES dim_date(date_key)
);

CREATE INDEX idx_sales_order_date ON fact_sales(order_date);
CREATE INDEX idx_sales_customer   ON fact_sales(customer_id);
CREATE INDEX idx_sales_product    ON fact_sales(product_id);

-- ============================================================================
-- Example LOAD DATA LOCAL INFILE statements (adjust path to your environment)
-- ============================================================================
/*
LOAD DATA LOCAL INFILE 'data/cleaned/dim_customers.csv'
INTO TABLE dim_customers
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/cleaned/dim_products.csv'
INTO TABLE dim_products
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/cleaned/dim_date.csv'
INTO TABLE dim_date
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'data/cleaned/fact_sales.csv'
INTO TABLE fact_sales
FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n'
IGNORE 1 ROWS;
*/

-- Row count sanity check
SELECT 'dim_customers' AS table_name, COUNT(*) AS row_count FROM dim_customers
UNION ALL
SELECT 'dim_products',  COUNT(*) FROM dim_products
UNION ALL
SELECT 'dim_date',      COUNT(*) FROM dim_date
UNION ALL
SELECT 'fact_sales',    COUNT(*) FROM fact_sales;
