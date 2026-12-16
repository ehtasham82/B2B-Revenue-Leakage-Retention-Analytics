USE retail_dw;

CREATE OR REPLACE VIEW vw_customer_pareto_rfm AS
WITH cust_sales AS (
    -- Pre-aggregate valid product sales per identified buyer
    SELECT
        s.customer_id,
        COUNT(DISTINCT s.invoice_no) AS frequency_orders,
        SUM(s.quantity) AS total_units_bought,
        SUM(s.gross_revenue) AS gross_sales,
        MIN(s.date_key) AS first_purchase_date,
        MAX(s.date_key) AS last_purchase_date,
        DATEDIFF('2011-12-09', MAX(s.date_key)) AS recency_days,
        MAX(s.is_bulk_outlier) AS has_bulk_outlier
    FROM fact_sales s
    WHERE s.customer_id <> 'GUEST'
    GROUP BY s.customer_id
),
cust_returns AS (
    -- Pre-aggregate product returns per identified buyer
    SELECT
        r.customer_id,
        COUNT(DISTINCT r.invoice_no) AS return_invoices,
        SUM(r.return_value) AS return_leakage
    FROM fact_returns r
    WHERE r.customer_id <> 'GUEST'
    GROUP BY r.customer_id
),
cust_base AS (
    SELECT
        cs.customer_id,
        dc.primary_country,
        cs.first_purchase_date,
        cs.last_purchase_date,
        cs.recency_days,
        cs.frequency_orders,
        COALESCE(cr.return_invoices, 0) AS return_invoices,
        cs.total_units_bought,
        cs.gross_sales,
        COALESCE(cr.return_leakage, 0) AS return_leakage,
        cs.gross_sales - COALESCE(cr.return_leakage, 0) AS net_product_revenue,
        cs.has_bulk_outlier
    FROM cust_sales cs
    JOIN dim_customers dc ON cs.customer_id = dc.customer_id
    LEFT JOIN cust_returns cr ON cs.customer_id = cr.customer_id
),
rfm_and_pareto AS (
    SELECT
        *,
        -- RFM Quintiles (5 = best, 1 = worst)
        NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
        NTILE(5) OVER (ORDER BY frequency_orders ASC, net_product_revenue ASC) AS f_score,
        NTILE(5) OVER (ORDER BY net_product_revenue ASC) AS m_score,
        -- Pareto 80/20 Window Metrics
        ROW_NUMBER() OVER (ORDER BY net_product_revenue DESC, customer_id ASC) AS revenue_rank,
        COUNT(*) OVER () AS total_identified_customers,
        SUM(net_product_revenue) OVER (
            ORDER BY net_product_revenue DESC, customer_id ASC
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ) AS cum_net_revenue,
        SUM(net_product_revenue) OVER () AS total_identified_net_revenue
    FROM cust_base
),
segmented AS (
    SELECT
        customer_id,
        primary_country,
        first_purchase_date,
        last_purchase_date,
        recency_days,
        frequency_orders,
        return_invoices,
        total_units_bought,
        gross_sales,
        return_leakage,
        net_product_revenue,
        has_bulk_outlier,
        r_score,
        f_score,
        m_score,
        CONCAT(r_score, f_score, m_score) AS rfm_code,
        revenue_rank,
        ROUND(revenue_rank * 100.0 / total_identified_customers, 2) AS customer_pct_rank,
        ROUND(cum_net_revenue * 100.0 / NULLIF(total_identified_net_revenue, 0), 2) AS cum_revenue_share_pct,
        CASE
            WHEN revenue_rank <= FLOOR(total_identified_customers * 0.20) THEN 1
            ELSE 0
        END AS is_top_20_pct_customer,
        CASE
            WHEN r_score >= 4 AND f_score >= 4 AND m_score >= 4 THEN 'Champions'
            WHEN r_score >= 3 AND f_score >= 3 AND m_score >= 3 THEN 'Loyal Accounts'
            WHEN r_score <= 2 AND f_score >= 4 AND m_score >= 4 THEN 'At-Risk Champions'
            WHEN r_score <= 2 AND m_score >= 4 AND f_score < 4 THEN 'Hibernating High-Value'
            WHEN r_score >= 4 AND (f_score >= 2 OR m_score >= 3) THEN 'Potential Loyalists'
            WHEN r_score >= 4 AND f_score = 1 THEN 'New / Recent One-Time'
            ELSE 'Dormant / Low-Value'
        END AS rfm_segment
    FROM rfm_and_pareto
)
SELECT
    *,
    CASE
        WHEN rfm_segment IN ('At-Risk Champions', 'Hibernating High-Value') THEN 1
        ELSE 0
    END AS is_revenue_at_risk
FROM segmented;



-- 1. KPI #5: Pareto 80/20 Concentration (Top 20% Customer Revenue Share)
SELECT
    CASE WHEN is_top_20_pct_customer = 1 THEN 'Top 20% Accounts' ELSE 'Bottom 80% Accounts' END AS pareto_group,
    COUNT(*) AS account_count,
    ROUND(SUM(net_product_revenue), 2) AS net_revenue,
    ROUND(SUM(net_product_revenue) * 100.0 / SUM(SUM(net_product_revenue)) OVER (), 2) AS net_rev_share_pct
FROM vw_customer_pareto_rfm
GROUP BY is_top_20_pct_customer;

-- 2. KPI #6: RFM Segment Breakdown & Revenue at Risk (£)
SELECT
    rfm_segment,
    is_revenue_at_risk,
    COUNT(*) AS account_count,
    ROUND(AVG(recency_days), 1) AS avg_recency_days,
    ROUND(AVG(frequency_orders), 1) AS avg_orders,
    ROUND(SUM(net_product_revenue), 2) AS segment_net_revenue,
    ROUND(SUM(net_product_revenue) * 100.0 / SUM(SUM(net_product_revenue)) OVER (), 2) AS net_rev_share_pct
FROM vw_customer_pareto_rfm
GROUP BY rfm_segment, is_revenue_at_risk
ORDER BY segment_net_revenue DESC;

-- 3. Top 10 At-Risk Champions (Actionable Account-Manager Outreach List)
SELECT
    customer_id,
    primary_country,
    last_purchase_date,
    recency_days,
    frequency_orders,
    ROUND(net_product_revenue, 2) AS net_product_revenue,
    rfm_code
FROM vw_customer_pareto_rfm
WHERE rfm_segment = 'At-Risk Champions'
ORDER BY net_product_revenue DESC
LIMIT 10;
