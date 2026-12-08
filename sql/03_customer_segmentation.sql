-- ============================================================================
-- Retail360 - Customer Segmentation & RFM Analysis (CTEs & Window Functions)
-- ============================================================================
USE retail360;

-- 1. Segment Performance Breakdown
SELECT
    c.segment,
    COUNT(DISTINCT c.customer_id)                                AS customer_count,
    COUNT(DISTINCT f.order_id)                                   AS total_orders,
    ROUND(SUM(f.sales_amount), 2)                                AS total_revenue,
    ROUND(SUM(f.profit), 2)                                      AS total_profit,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.sales_amount), 0)) * 100, 2) AS profit_margin_pct,
    ROUND(SUM(f.sales_amount) / COUNT(DISTINCT c.customer_id), 2) AS revenue_per_customer
FROM fact_sales f
JOIN dim_customers c ON f.customer_id = c.customer_id
GROUP BY c.segment
ORDER BY total_revenue DESC;

-- 2. Customer RFM (Recency, Frequency, Monetary) Scoring using NTILE()
WITH customer_rfm_raw AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.segment,
        c.region,
        DATEDIFF((SELECT MAX(order_date) FROM fact_sales), MAX(f.order_date)) AS recency_days,
        COUNT(DISTINCT f.order_id)                                           AS frequency,
        ROUND(SUM(f.sales_amount), 2)                                        AS monetary
    FROM dim_customers c
    JOIN fact_sales f ON c.customer_id = f.customer_id
    GROUP BY c.customer_id, c.customer_name, c.segment, c.region
),
rfm_scores AS (
    SELECT
        *,
        NTILE(4) OVER (ORDER BY recency_days DESC) AS r_score, -- 4 = most recent
        NTILE(4) OVER (ORDER BY frequency ASC)     AS f_score, -- 4 = highest frequency
        NTILE(4) OVER (ORDER BY monetary ASC)      AS m_score  -- 4 = highest spend
    FROM customer_rfm_raw
)
SELECT
    customer_id,
    customer_name,
    segment,
    region,
    recency_days,
    frequency,
    monetary,
    r_score,
    f_score,
    m_score,
    (r_score + f_score + m_score) AS total_rfm_score,
    CASE
        WHEN (r_score + f_score + m_score) >= 10 THEN 'Champions'
        WHEN (r_score + f_score + m_score) >= 7  THEN 'Loyal Customers'
        WHEN (r_score + f_score + m_score) >= 5  THEN 'Potential Loyalists'
        ELSE 'At Risk / Needs Attention'
    END AS customer_tier
FROM rfm_scores
ORDER BY total_rfm_score DESC, monetary DESC;

-- 3. Top 3 Customers per Region by Revenue (DENSE_RANK)
WITH regional_customer_sales AS (
    SELECT
        c.region,
        c.customer_id,
        c.customer_name,
        c.segment,
        ROUND(SUM(f.sales_amount), 2) AS total_revenue,
        ROUND(SUM(f.profit), 2)       AS total_profit
    FROM fact_sales f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    GROUP BY c.region, c.customer_id, c.customer_name, c.segment
),
ranked_customers AS (
    SELECT
        *,
        DENSE_RANK() OVER (PARTITION BY region ORDER BY total_revenue DESC) AS region_rank
    FROM regional_customer_sales
)
SELECT
    region,
    region_rank,
    customer_id,
    customer_name,
    segment,
    total_revenue,
    total_profit
FROM ranked_customers
WHERE region_rank <= 3
ORDER BY region, region_rank;
