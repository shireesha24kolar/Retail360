-- ============================================================================
-- Retail360 - KPI & Revenue Performance Analysis (Joins, Aggregations, CTEs)
-- ============================================================================
USE retail360;

-- 1. Executive Summary KPIs
SELECT
    COUNT(DISTINCT order_id)                                        AS total_orders,
    COUNT(DISTINCT customer_id)                                     AS active_customers,
    SUM(quantity)                                                   AS total_units_sold,
    ROUND(SUM(sales_amount), 2)                                     AS total_revenue,
    ROUND(SUM(total_cost), 2)                                       AS total_cost,
    ROUND(SUM(profit), 2)                                           AS total_profit,
    ROUND((SUM(profit) / NULLIF(SUM(sales_amount), 0)) * 100, 2)    AS profit_margin_pct,
    ROUND(AVG(sales_amount), 2)                                     AS avg_order_value
FROM fact_sales;

-- 2. Year-over-Year (YoY) Revenue & Profit Growth using CTE + LAG()
WITH yearly_metrics AS (
    SELECT
        d.year,
        COUNT(DISTINCT f.order_id)  AS total_orders,
        ROUND(SUM(f.sales_amount), 2) AS revenue,
        ROUND(SUM(f.profit), 2)       AS profit,
        ROUND((SUM(f.profit) / NULLIF(SUM(f.sales_amount), 0)) * 100, 2) AS margin_pct
    FROM fact_sales f
    JOIN dim_date d ON f.order_date = d.date_key
    GROUP BY d.year
)
SELECT
    year,
    total_orders,
    revenue,
    profit,
    margin_pct,
    LAG(revenue) OVER (ORDER BY year) AS prev_year_revenue,
    ROUND(
        ((revenue - LAG(revenue) OVER (ORDER BY year)) /
         NULLIF(LAG(revenue) OVER (ORDER BY year), 0)) * 100,
        2
    ) AS yoy_revenue_growth_pct
FROM yearly_metrics
ORDER BY year;

-- 3. Monthly Revenue Trend & 3-Month Moving Average
WITH monthly_sales AS (
    SELECT
        d.year_month,
        ROUND(SUM(f.sales_amount), 2) AS monthly_revenue,
        ROUND(SUM(f.profit), 2)       AS monthly_profit
    FROM fact_sales f
    JOIN dim_date d ON f.order_date = d.date_key
    GROUP BY d.year_month
)
SELECT
    year_month,
    monthly_revenue,
    monthly_profit,
    ROUND(
        AVG(monthly_revenue) OVER (
            ORDER BY year_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        ),
        2
    ) AS rolling_3m_avg_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (
            PARTITION BY LEFT(year_month, 4)
            ORDER BY year_month
        ),
        2
    ) AS ytd_cumulative_revenue
FROM monthly_sales
ORDER BY year_month;

-- 4. Discount Impact on Profit Margins by Category
SELECT
    p.category,
    CASE
        WHEN f.discount_rate = 0 THEN 'No Discount (0%)'
        WHEN f.discount_rate <= 0.15 THEN 'Low Discount (5-15%)'
        ELSE 'Heavy Discount (20-30%)'
    END AS discount_tier,
    COUNT(*)                                                     AS order_count,
    ROUND(SUM(f.sales_amount), 2)                                AS revenue,
    ROUND(SUM(f.profit), 2)                                      AS profit,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.sales_amount), 0)) * 100, 2) AS profit_margin_pct
FROM fact_sales f
JOIN dim_products p ON f.product_id = p.product_id
GROUP BY p.category, discount_tier
ORDER BY p.category, profit_margin_pct DESC;
