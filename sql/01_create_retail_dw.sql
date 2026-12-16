CREATE DATABASE IF NOT EXISTS retail_dw;
USE retail_dw;

-- Drop child fact tables first if re-running from scratch
DROP TABLE IF EXISTS fact_operational_fees;
DROP TABLE IF EXISTS fact_returns;
DROP TABLE IF EXISTS fact_sales;
DROP TABLE IF EXISTS dim_customers;
DROP TABLE IF EXISTS dim_products;
DROP TABLE IF EXISTS dim_date;

-- 1. Conformed Date Dimension
CREATE TABLE dim_date (
    date_key         DATE PRIMARY KEY,
    `year`           SMALLINT NOT NULL,
    `quarter`        TINYINT NOT NULL,
    `month`          TINYINT NOT NULL,
    month_name       VARCHAR(10) NOT NULL,
    `year_month`     VARCHAR(7) NOT NULL,
    day_of_week      VARCHAR(10) NOT NULL,
    is_partial_month TINYINT(1) NOT NULL,
    INDEX idx_dim_date_ym (`year_month`)
);

-- 2. Product Dimension (Strictly 1 row per standardized SKU)
CREATE TABLE dim_products (
    stock_code          VARCHAR(30) PRIMARY KEY,
    product_description VARCHAR(255) NOT NULL
);

-- 3. Customer Dimension (Strictly 1 row per buyer + 1 'GUEST' row)
CREATE TABLE dim_customers (
    customer_id     VARCHAR(20) PRIMARY KEY,
    primary_country VARCHAR(60) NOT NULL,
    first_seen_date DATE NOT NULL,
    is_guest        TINYINT(1) NOT NULL,
    INDEX idx_dim_cust_guest (is_guest)
);

-- 4. Fact: Valid Physical Product Sales (1,003,357 rows)
CREATE TABLE fact_sales (
    sales_id        INT PRIMARY KEY,
    invoice_no      VARCHAR(20) NOT NULL,
    stock_code      VARCHAR(30) NOT NULL,
    customer_id     VARCHAR(20) NOT NULL,
    date_key        DATE NOT NULL,
    invoice_ts      DATETIME NOT NULL,
    country         VARCHAR(60) NOT NULL,
    quantity        INT NOT NULL,
    unit_price      DECIMAL(12,4) NOT NULL,
    gross_revenue   DECIMAL(14,4) NOT NULL,
    is_bulk_outlier TINYINT(1) NOT NULL,
    INDEX idx_sales_date (date_key),
    INDEX idx_sales_cust (customer_id),
    INDEX idx_sales_sku (stock_code),
    INDEX idx_sales_inv (invoice_no),
    CONSTRAINT fk_sales_date FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    CONSTRAINT fk_sales_prod FOREIGN KEY (stock_code) REFERENCES dim_products(stock_code),
    CONSTRAINT fk_sales_cust FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id)
);

-- 5. Fact: Valid Physical Product Cancellations / Returns (17,915 rows)
CREATE TABLE fact_returns (
    return_id       INT PRIMARY KEY,
    invoice_no      VARCHAR(20) NOT NULL,
    stock_code      VARCHAR(30) NOT NULL,
    customer_id     VARCHAR(20) NOT NULL,
    date_key        DATE NOT NULL,
    invoice_ts      DATETIME NOT NULL,
    country         VARCHAR(60) NOT NULL,
    returned_qty    INT NOT NULL,
    unit_price      DECIMAL(12,4) NOT NULL,
    return_value    DECIMAL(14,4) NOT NULL,
    is_bulk_outlier TINYINT(1) NOT NULL,
    INDEX idx_returns_date (date_key),
    INDEX idx_returns_cust (customer_id),
    INDEX idx_returns_sku (stock_code),
    CONSTRAINT fk_returns_date FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    CONSTRAINT fk_returns_prod FOREIGN KEY (stock_code) REFERENCES dim_products(stock_code),
    CONSTRAINT fk_returns_cust FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id)
);

-- 6. Fact: Non-Product Operational Fees & Adjustments (5,784 rows — Audit / Reconciliation)
CREATE TABLE fact_operational_fees (
    fee_id          INT PRIMARY KEY,
    invoice_no      VARCHAR(20) NOT NULL,
    stock_code      VARCHAR(30) NOT NULL,
    fee_description VARCHAR(255),
    customer_id     VARCHAR(20) NOT NULL,
    date_key        DATE NOT NULL,
    invoice_ts      DATETIME NOT NULL,
    country         VARCHAR(60) NOT NULL,
    quantity        INT NOT NULL,
    unit_price      DECIMAL(12,4) NOT NULL,
    net_fee_amount  DECIMAL(14,4) NOT NULL,
    INDEX idx_fees_date (date_key),
    INDEX idx_fees_code (stock_code),
    CONSTRAINT fk_fees_date FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    CONSTRAINT fk_fees_cust FOREIGN KEY (customer_id) REFERENCES dim_customers(customer_id)
);