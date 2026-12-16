USE retail_dw;

CREATE OR REPLACE VIEW vw_monthly_net_revenue AS
WITH month_spine AS (
    -- Strictly 1 row per calendar month (25 months: 2009-12 to 2011-12)
    SELECT DISTINCT
        `year_month`,
        `year`,
        `month`,
        is_partial_month
    FROM dim_date
),
monthly_sales AS (
    -- Pre-aggregate sales to year_month grain (prevents multi-fact fan-out)
    SELECT
        d.`year_month`,
        COUNT(DISTINCT s.invoice_no) AS valid_sales_invoices,
        SUM(s.gross_revenue) AS gross_sales_headline,
        SUM(CASE WHEN s.is_bulk_outlier = 0 THEN s.gross_revenue ELSE 0 END) AS gross_sales_adj,
        SUM(CASE WHEN s.customer_id = 'GUEST' THEN s.gross_revenue ELSE 0 END) AS guest_gross_sales
    FROM fact_sales s
    JOIN dim_date d ON s.date_key = d.date_key
    GROUP BY d.`year_month`
),
monthly_returns AS (
    -- Pre-aggregate returns to year_month grain
    SELECT
        d.`year_month`,
        COUNT(DISTINCT r.invoice_no) AS return_invoices,
        SUM(r.return_value) AS return_leakage_headline,
        SUM(CASE WHEN r.is_bulk_outlier = 0 THEN r.return_value ELSE 0 END) AS return_leakage_adj,
        SUM(CASE WHEN r.customer_id = 'GUEST' THEN r.return_value ELSE 0 END) AS guest_returns
    FROM fact_returns r
    JOIN dim_date d ON r.date_key = d.date_key
    GROUP BY d.`year_month`
),
monthly_combined AS (
    SELECT
        m.`year_month`,
        m.`year`,
        m.`month`,
        m.is_partial_month,
        COALESCE(s.valid_sales_invoices, 0) AS valid_sales_invoices,
        COALESCE(r.return_invoices, 0) AS return_invoices,
        ROUND(COALESCE(s.gross_sales_headline, 0), 2) AS gross_sales_headline,
        ROUND(COALESCE(r.return_leakage_headline, 0), 2) AS return_leakage_headline,
        ROUND(COALESCE(s.gross_sales_headline, 0) - COALESCE(r.return_leakage_headline, 0), 2) AS net_product_revenue,
        ROUND(COALESCE(s.gross_sales_adj, 0), 2) AS gross_sales_adj,
        ROUND(COALESCE(r.return_leakage_adj, 0), 2) AS return_leakage_adj,
        ROUND(COALESCE(s.guest_gross_sales, 0) - COALESCE(r.guest_returns, 0), 2) AS guest_net_revenue
    FROM month_spine m
    LEFT JOIN monthly_sales s ON m.`year_month` = s.`year_month`
    LEFT JOIN monthly_returns r ON m.`year_month` = r.`year_month`
)
SELECT
    `year_month`,
    `year`,
    `month`,
    is_partial_month,
    valid_sales_invoices,
    return_invoices,
    gross_sales_headline,
    return_leakage_headline,
    net_product_revenue,
    -- Headline vs. Adjusted Return Rate (%)
    ROUND(return_leakage_headline * 100.0 / NULLIF(gross_sales_headline, 0), 2) AS headline_return_rate_pct,
    ROUND(return_leakage_adj * 100.0 / NULLIF(gross_sales_adj, 0), 2) AS adjusted_return_rate_pct,
    -- Gross AOV (Valid Sales Invoices only — fixes the Net-AOV formula trap)
    ROUND(gross_sales_headline / NULLIF(valid_sales_invoices, 0), 2) AS gross_aov,
    -- Unattributed Guest Share (%)
    ROUND(guest_net_revenue * 100.0 / NULLIF(net_product_revenue, 0), 2) AS guest_revenue_share_pct,
    -- MoM Net Revenue Growth % (NULL for partial Dec 2011 to avoid a fake -70% cliff)
    CASE
        WHEN is_partial_month = 1 THEN NULL
        ELSE ROUND(
            (net_product_revenue - LAG(net_product_revenue) OVER (ORDER BY `year_month`))
            * 100.0 / NULLIF(LAG(net_product_revenue) OVER (ORDER BY `year_month`), 0),
            2
        )
    END AS mom_net_rev_growth_pct
FROM monthly_combined
ORDER BY `year_month`;



-- 1. Reconciliation Gate (MUST match £19,643,861.64 | £716,462.57 | £18,927,399.07)
SELECT
    COUNT(*) AS months_count,
    SUM(gross_sales_headline) AS total_gross,
    SUM(return_leakage_headline) AS total_returns,
    SUM(net_product_revenue) AS total_net
FROM vw_monthly_net_revenue;

-- 2. Inspect all 25 months (spot seasonality & the two bulk-outlier months)
SELECT
    `year_month`, is_partial_month, net_product_revenue,
    headline_return_rate_pct, adjusted_return_rate_pct,
    guest_revenue_share_pct, mom_net_rev_growth_pct
FROM vw_monthly_net_revenue;
