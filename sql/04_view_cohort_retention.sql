USE retail_dw;

-- VIEW 3A: Right-Censored Monthly Cohort Retention (24 Full Months: 2009-12 to 2011-11)
CREATE OR REPLACE VIEW vw_cohort_retention AS
WITH valid_full_month_orders AS (
    -- Exclude GUEST and partial Dec 2011 so every month index is a full calendar month
    SELECT DISTINCT
        s.customer_id,
        d.`year_month` AS order_ym,
        EXTRACT(YEAR_MONTH FROM d.date_key) AS order_ym_num
    FROM fact_sales s
    JOIN dim_date d ON s.date_key = d.date_key
    WHERE s.customer_id <> 'GUEST'
      AND d.is_partial_month = 0
),
customer_cohorts AS (
    -- Each identified buyer's first valid full-month purchase = Cohort Month 0
    SELECT
        customer_id,
        MIN(order_ym) AS cohort_ym,
        MIN(order_ym_num) AS cohort_ym_num
    FROM valid_full_month_orders
    GROUP BY customer_id
),
cohort_sizes AS (
    SELECT
        cohort_ym,
        cohort_ym_num,
        COUNT(DISTINCT customer_id) AS cohort_size
    FROM customer_cohorts
    GROUP BY cohort_ym, cohort_ym_num
),
month_offsets AS (
    -- Month offsets 0 through 23 (24 complete months)
    SELECT 0 AS month_index UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3
    UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7
    UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11
    UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL SELECT 15
    UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL SELECT 18 UNION ALL SELECT 19
    UNION ALL SELECT 20 UNION ALL SELECT 21 UNION ALL SELECT 22 UNION ALL SELECT 23
),
cohort_grid AS (
    -- Right-censoring gate: only generate month_index rows observable through 2011-11 (201111)
    SELECT
        cs.cohort_ym,
        cs.cohort_ym_num,
        cs.cohort_size,
        mo.month_index
    FROM cohort_sizes cs
    JOIN month_offsets mo
        ON PERIOD_DIFF(201111, cs.cohort_ym_num) >= mo.month_index
),
cohort_activity AS (
    SELECT
        c.cohort_ym,
        PERIOD_DIFF(o.order_ym_num, c.cohort_ym_num) AS month_index,
        COUNT(DISTINCT o.customer_id) AS active_customers
    FROM customer_cohorts c
    JOIN valid_full_month_orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.cohort_ym, PERIOD_DIFF(o.order_ym_num, c.cohort_ym_num)
)
SELECT
    g.cohort_ym,
    g.cohort_size,
    g.month_index,
    COALESCE(a.active_customers, 0) AS active_customers,
    ROUND(COALESCE(a.active_customers, 0) * 100.0 / g.cohort_size, 2) AS retention_rate_pct
FROM cohort_grid g
LEFT JOIN cohort_activity a
    ON g.cohort_ym = a.cohort_ym
   AND g.month_index = a.month_index
ORDER BY g.cohort_ym, g.month_index;


-- VIEW 3B: Repeat Purchase Rate & Buyer Stickiness Summary (Identified Buyers Only)
CREATE OR REPLACE VIEW vw_repeat_purchase_summary AS
WITH buyer_orders AS (
    SELECT
        s.customer_id,
        COUNT(DISTINCT s.invoice_no) AS valid_orders,
        SUM(s.gross_revenue) AS gross_sales,
        MIN(s.date_key) AS first_order_date,
        MAX(s.date_key) AS last_order_date
    FROM fact_sales s
    WHERE s.customer_id <> 'GUEST'
    GROUP BY s.customer_id
)
SELECT
    CASE WHEN valid_orders >= 2 THEN 'Repeat Buyer (2+ Orders)' ELSE 'One-Time Buyer (1 Order)' END AS buyer_type,
    COUNT(*) AS customer_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (), 2) AS pct_of_identified_buyers,
    SUM(valid_orders) AS total_orders,
    ROUND(SUM(gross_sales), 2) AS total_gross_sales,
    ROUND(SUM(gross_sales) * 100.0 / SUM(SUM(gross_sales)) OVER (), 2) AS pct_of_identified_sales,
    ROUND(SUM(gross_sales) / NULLIF(SUM(valid_orders), 0), 2) AS gross_aov,
    ROUND(AVG(CASE WHEN valid_orders >= 2
        THEN DATEDIFF(last_order_date, first_order_date) / (valid_orders - 1)
    END), 1) AS avg_days_between_orders
FROM buyer_orders
GROUP BY CASE WHEN valid_orders >= 2 THEN 'Repeat Buyer (2+ Orders)' ELSE 'One-Time Buyer (1 Order)' END;