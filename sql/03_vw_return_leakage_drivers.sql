USE retail_dw;

CREATE OR REPLACE VIEW vw_return_leakage_drivers AS
WITH sku_country_spine AS (
    -- MySQL-safe FULL OUTER JOIN spine: captures every (stock_code, country) pair in sales OR returns
    SELECT DISTINCT stock_code, country FROM fact_sales
    UNION
    SELECT DISTINCT stock_code, country FROM fact_returns
),
sales_agg AS (
    -- Pre-aggregate sales to (stock_code, country) grain to prevent Chasm Trap fan-out
    SELECT
        stock_code,
        country,
        COUNT(DISTINCT invoice_no) AS sales_invoices,
        SUM(quantity) AS units_sold,
        SUM(gross_revenue) AS gross_sales_headline,
        SUM(CASE WHEN is_bulk_outlier = 0 THEN gross_revenue ELSE 0 END) AS gross_sales_adj,
        MAX(is_bulk_outlier) AS has_sales_outlier
    FROM fact_sales
    GROUP BY stock_code, country
),
returns_agg AS (
    -- Pre-aggregate returns to (stock_code, country) grain
    SELECT
        stock_code,
        country,
        COUNT(DISTINCT invoice_no) AS return_invoices,
        COUNT(DISTINCT customer_id) AS returning_customers,
        SUM(returned_qty) AS units_returned,
        SUM(return_value) AS return_leakage_headline,
        SUM(CASE WHEN is_bulk_outlier = 0 THEN return_value ELSE 0 END) AS return_leakage_adj,
        MAX(is_bulk_outlier) AS has_return_outlier
    FROM fact_returns
    GROUP BY stock_code, country
)
SELECT
    sp.stock_code,
    p.product_description,
    sp.country,
    COALESCE(s.sales_invoices, 0) AS sales_invoices,
    COALESCE(r.return_invoices, 0) AS return_invoices,
    COALESCE(r.returning_customers, 0) AS returning_customers,
    COALESCE(s.units_sold, 0) AS units_sold,
    COALESCE(r.units_returned, 0) AS units_returned,
    COALESCE(s.gross_sales_headline, 0) AS gross_sales_headline,
    COALESCE(r.return_leakage_headline, 0) AS return_leakage_headline,
    COALESCE(s.gross_sales_headline, 0) - COALESCE(r.return_leakage_headline, 0) AS net_product_revenue,
    COALESCE(s.gross_sales_adj, 0) AS gross_sales_adj,
    COALESCE(r.return_leakage_adj, 0) AS return_leakage_adj,
    GREATEST(COALESCE(s.has_sales_outlier, 0), COALESCE(r.has_return_outlier, 0)) AS has_bulk_outlier
FROM sku_country_spine sp
JOIN dim_products p ON sp.stock_code = p.stock_code
LEFT JOIN sales_agg s
    ON sp.stock_code = s.stock_code AND sp.country = s.country
LEFT JOIN returns_agg r
    ON sp.stock_code = r.stock_code AND sp.country = r.country;


-- 1. Exact Penny Reconciliation Gate (MUST equal 19643861.64 | 716462.57 | 18927399.07)
SELECT
    ROUND(SUM(gross_sales_headline), 2) AS total_gross,
    ROUND(SUM(return_leakage_headline), 2) AS total_returns,
    ROUND(SUM(net_product_revenue), 2) AS total_net
FROM vw_return_leakage_drivers;

-- 2. Top 10 SKUs by Recurring Return Leakage (Ex-Bulk Outliers)
SELECT
    stock_code,
    product_description,
    SUM(returning_customers) AS returning_cust_events,
    ROUND(SUM(gross_sales_adj), 2) AS gross_adj,
    ROUND(SUM(return_leakage_adj), 2) AS return_leakage_adj,
    ROUND(SUM(return_leakage_adj) * 100.0 / NULLIF(SUM(gross_sales_adj), 0), 2) AS adj_return_rate_pct
FROM vw_return_leakage_drivers
GROUP BY stock_code, product_description
ORDER BY return_leakage_adj DESC
LIMIT 10;

-- 3. Top 8 Countries by Gross Sales & Return Rate (Headline vs. Adjusted)
SELECT
    country,
    ROUND(SUM(gross_sales_headline), 2) AS gross_sales,
    ROUND(SUM(return_leakage_headline), 2) AS headline_returns,
    ROUND(SUM(return_leakage_headline) * 100.0 / NULLIF(SUM(gross_sales_headline), 0), 2) AS headline_ret_pct,
    ROUND(SUM(return_leakage_adj) * 100.0 / NULLIF(SUM(gross_sales_adj), 0), 2) AS adj_ret_pct
FROM vw_return_leakage_drivers
GROUP BY country
ORDER BY gross_sales DESC
LIMIT 8;