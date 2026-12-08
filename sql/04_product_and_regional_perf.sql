-- ============================================================================
-- Retail360 - Product & Regional Performance (Window Functions & Pareto)
-- ============================================================================
USE retail360;

-- 1. Regional Performance & Revenue Share
WITH regional_summary AS (
    SELECT
        c.region,
        COUNT(DISTINCT f.order_id)    AS total_orders,
        ROUND(SUM(f.sales_amount), 2) AS revenue,
        ROUND(SUM(f.profit), 2)       AS profit,
        ROUND(AVG(DATEDIFF(f.ship_date, f.order_date)), 2) AS avg_ship_days
    FROM fact_sales f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    GROUP BY c.region
)
SELECT
    region,
    total_orders,
    revenue,
    profit,
    ROUND((profit / NULLIF(revenue, 0)) * 100, 2) AS margin_pct,
    ROUND((revenue / SUM(revenue) OVER ()) * 100, 2) AS revenue_share_pct,
    avg_ship_days,
    RANK() OVER (ORDER BY revenue DESC) AS revenue_rank
FROM regional_summary
ORDER BY revenue_rank;

-- 2. Product Pareto Analysis (80/20 Cumulative Revenue Contribution)
WITH product_revenue AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.sub_category,
        SUM(f.quantity)               AS units_sold,
        ROUND(SUM(f.sales_amount), 2) AS revenue,
        ROUND(SUM(f.profit), 2)       AS profit
    FROM fact_sales f
    JOIN dim_products p ON f.product_id = p.product_id
    GROUP BY p.product_id, p.product_name, p.category, p.sub_category
),
pareto_calc AS (
    SELECT
        *,
        ROUND(
            SUM(revenue) OVER (ORDER BY revenue DESC ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) /
            SUM(revenue) OVER () * 100,
            2
        ) AS cumulative_revenue_pct
    FROM product_revenue
)
SELECT
    product_id,
    product_name,
    category,
    units_sold,
    revenue,
    profit,
    cumulative_revenue_pct,
    CASE
        WHEN cumulative_revenue_pct <= 80.0 THEN 'Core 80% Drivers'
        ELSE 'Long Tail (20%)'
    END AS pareto_group
FROM pareto_calc
ORDER BY revenue DESC;

-- 3. Top Sub-Categories within Each Region
WITH region_subcat AS (
    SELECT
        c.region,
        p.category,
        p.sub_category,
        ROUND(SUM(f.sales_amount), 2) AS revenue,
        ROUND(SUM(f.profit), 2)       AS profit
    FROM fact_sales f
    JOIN dim_customers c ON f.customer_id = c.customer_id
    JOIN dim_products  p ON f.product_id  = p.product_id
    GROUP BY c.region, p.category, p.sub_category
)
SELECT
    region,
    category,
    sub_category,
    revenue,
    profit,
    RANK() OVER (PARTITION BY region ORDER BY revenue DESC) AS subcat_rank_in_region
FROM region_subcat
ORDER BY region, subcat_rank_in_region;
