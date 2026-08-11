SELECT COUNT(*) AS total_records
FROM marketing_funnel;

SELECT *
FROM marketing_funnel
LIMIT 10;

SELECT session_id, COUNT(*) AS duplicate_count
FROM marketing_funnel
GROUP BY session_id
HAVING COUNT(*) > 1;

SELECT COUNT(*) AS missing_revenue
FROM marketing_funnel
WHERE revenue IS NULL;

SELECT
    COUNT(*) AS total_sessions,
    COUNT(*) FILTER (WHERE visited_website = 'Yes') AS website_visits,
    COUNT(*) FILTER (WHERE viewed_product = 'Yes') AS product_views,
    COUNT(*) FILTER (WHERE added_to_cart = 'Yes') AS add_to_cart,
    COUNT(*) FILTER (WHERE checkout_started = 'Yes') AS checkout_started,
    COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS purchases
FROM marketing_funnel;

WITH funnel AS (
    SELECT
        COUNT(*) FILTER (WHERE visited_website = 'Yes') AS website_visits,
        COUNT(*) FILTER (WHERE viewed_product = 'Yes') AS product_views,
        COUNT(*) FILTER (WHERE added_to_cart = 'Yes') AS add_to_cart,
        COUNT(*) FILTER (WHERE checkout_started = 'Yes') AS checkout_started,
        COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS purchases
    FROM marketing_funnel
)
SELECT
    website_visits,
    product_views,
    add_to_cart,
    checkout_started,
    purchases,

    ROUND(product_views * 100.0 / NULLIF(website_visits, 0), 2)
        AS website_to_product_pct,

    ROUND(add_to_cart * 100.0 / NULLIF(product_views, 0), 2)
        AS product_to_cart_pct,

    ROUND(checkout_started * 100.0 / NULLIF(add_to_cart, 0), 2)
        AS cart_to_checkout_pct,

    ROUND(purchases * 100.0 / NULLIF(checkout_started, 0), 2)
        AS checkout_to_purchase_pct,

    ROUND(purchases * 100.0 / NULLIF(website_visits, 0), 2)
        AS overall_conversion_pct
FROM funnel;


WITH funnel AS (
    SELECT
        COUNT(*) FILTER (WHERE visited_website = 'Yes') AS website_visits,
        COUNT(*) FILTER (WHERE viewed_product = 'Yes') AS product_views,
        COUNT(*) FILTER (WHERE added_to_cart = 'Yes') AS add_to_cart,
        COUNT(*) FILTER (WHERE checkout_started = 'Yes') AS checkout_started,
        COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS purchases
    FROM marketing_funnel
)
SELECT
    website_visits - product_views AS website_to_product_dropoff,
    product_views - add_to_cart AS product_to_cart_dropoff,
    add_to_cart - checkout_started AS cart_to_checkout_dropoff,
    checkout_started - purchases AS checkout_to_purchase_dropoff
FROM funnel;


SELECT
    channel,
    COUNT(*) AS sessions,
    COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS purchases,
    ROUND(
        COUNT(*) FILTER (WHERE purchase_completed = 'Yes') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM marketing_funnel
GROUP BY channel
ORDER BY conversion_rate_pct DESC;

SELECT
    campaign_type,
    COUNT(*) AS sessions,
    COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS purchases,
    ROUND(
        COUNT(*) FILTER (WHERE purchase_completed = 'Yes') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM marketing_funnel
GROUP BY campaign_type
ORDER BY conversion_rate_pct DESC;

SELECT
    device,
    COUNT(*) AS sessions,
    COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS purchases,
    ROUND(
        COUNT(*) FILTER (WHERE purchase_completed = 'Yes') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM marketing_funnel
GROUP BY device
ORDER BY conversion_rate_pct DESC;

SELECT
    region,
    COUNT(*) AS sessions,
    COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS purchases,
    ROUND(
        COUNT(*) FILTER (WHERE purchase_completed = 'Yes') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM marketing_funnel
GROUP BY region
ORDER BY conversion_rate_pct DESC;

SELECT
    month,
    COUNT(*) AS sessions,
    COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS purchases,
    ROUND(
        COUNT(*) FILTER (WHERE purchase_completed = 'Yes') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM marketing_funnel
GROUP BY month
ORDER BY MIN(date);


SELECT
    discount_applied,
    COUNT(*) AS sessions,
    COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS purchases,
    ROUND(
        COUNT(*) FILTER (WHERE purchase_completed = 'Yes') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS conversion_rate_pct,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(order_value), 2) AS average_order_value
FROM marketing_funnel
GROUP BY discount_applied
ORDER BY conversion_rate_pct DESC;


SELECT
    COUNT(*) AS total_sessions,
    COUNT(*) FILTER (WHERE purchase_completed = 'Yes') AS total_purchases,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(order_value), 2) AS average_order_value,
    ROUND(
        COUNT(*) FILTER (WHERE purchase_completed = 'Yes') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS overall_conversion_rate_pct
FROM marketing_funnel;