-- ============================================================================
-- Project No. 1: Sales Performance Dashboard (Retail & E-Commerce)
-- Target Database: Oracle SQL (19c / 21c / 23ai / Oracle FreeSQL)
-- File: sql/03_queries_and_views.sql
-- Purpose: Analytical queries, reconciliation checks, and reporting view
-- ============================================================================

-- ----------------------------------------------------------------------------
-- 1. Reconciliation Check (Compare against Python CSV & Power BI totals)
-- Expected: row_count = 9994, total_sales = 2297200.86,
--           total_profit = 286397.02, total_quantity = 37873
-- ----------------------------------------------------------------------------
SELECT
    COUNT(*)                                                AS row_count,
    COUNT(DISTINCT order_id)                                AS distinct_orders,
    ROUND(SUM(sales), 2)                                    AS total_sales,
    ROUND(SUM(profit), 2)                                   AS total_profit,
    SUM(quantity)                                           AS total_quantity,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2)     AS profit_margin_pct
FROM fact_orders;

-- ----------------------------------------------------------------------------
-- 2. Regional Sales & Profit Breakdown
-- ----------------------------------------------------------------------------
SELECT
    region,
    COUNT(DISTINCT order_id)                                AS total_orders,
    COUNT(*)                                                AS line_items,
    ROUND(SUM(sales), 2)                                    AS total_sales,
    ROUND(SUM(profit), 2)                                   AS total_profit,
    SUM(quantity)                                           AS total_quantity,
    ROUND(SUM(profit) / NULLIF(SUM(sales), 0) * 100, 2)     AS profit_margin_pct
FROM fact_orders
GROUP BY region
ORDER BY total_sales DESC;

-- ----------------------------------------------------------------------------
-- 3. Sales & Profit by Customer Segment and Product Category
-- ----------------------------------------------------------------------------
SELECT
    c.segment,
    p.category,
    COUNT(DISTINCT o.order_id)                              AS total_orders,
    ROUND(SUM(o.sales), 2)                                  AS total_sales,
    ROUND(SUM(o.profit), 2)                                 AS total_profit,
    ROUND(SUM(o.profit) / NULLIF(SUM(o.sales), 0) * 100, 2) AS profit_margin_pct
FROM fact_orders o
JOIN dim_customers c ON o.customer_id = c.customer_id
JOIN dim_products p  ON o.product_id  = p.product_id
GROUP BY c.segment, p.category
ORDER BY c.segment, total_sales DESC;

-- ----------------------------------------------------------------------------
-- 4. Top 10 Products by Sales (Window RANK)
-- ----------------------------------------------------------------------------
SELECT *
FROM (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        p.sub_category,
        ROUND(SUM(o.sales), 2)                              AS total_sales,
        ROUND(SUM(o.profit), 2)                             AS total_profit,
        SUM(o.quantity)                                     AS total_quantity,
        RANK() OVER (ORDER BY SUM(o.sales) DESC)            AS sales_rank
    FROM fact_orders o
    JOIN dim_products p ON o.product_id = p.product_id
    GROUP BY p.product_id, p.product_name, p.category, p.sub_category
)
WHERE sales_rank <= 10
ORDER BY sales_rank;

-- ----------------------------------------------------------------------------
-- 5. Monthly Sales Trend & Cumulative Running Total
-- ----------------------------------------------------------------------------
SELECT
    TO_CHAR(order_date, 'YYYY-MM')                          AS year_month,
    COUNT(DISTINCT order_id)                                AS total_orders,
    ROUND(SUM(sales), 2)                                    AS monthly_sales,
    ROUND(SUM(profit), 2)                                   AS monthly_profit,
    ROUND(
        SUM(SUM(sales)) OVER (
            ORDER BY TO_CHAR(order_date, 'YYYY-MM')
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    )                                                       AS cumulative_sales
FROM fact_orders
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY year_month;

-- ----------------------------------------------------------------------------
-- 6. Reporting View: Regional & Category/Sub-Category Summary
-- ----------------------------------------------------------------------------
CREATE OR REPLACE VIEW vw_regional_category_summary AS
SELECT
    o.region,
    p.category,
    p.sub_category,
    COUNT(*)                                                AS line_items,
    COUNT(DISTINCT o.order_id)                              AS total_orders,
    SUM(o.quantity)                                         AS total_quantity,
    ROUND(SUM(o.sales), 2)                                  AS total_sales,
    ROUND(SUM(o.profit), 2)                                 AS total_profit,
    ROUND(SUM(o.profit) / NULLIF(SUM(o.sales), 0) * 100, 2) AS profit_margin_pct
FROM fact_orders o
JOIN dim_products p ON o.product_id = p.product_id
GROUP BY o.region, p.category, p.sub_category;

-- Preview the view
SELECT *
FROM vw_regional_category_summary
ORDER BY region, total_sales DESC;
