-- 1.Calculate Top 20% Contribution
select * from order_items;

WITH seller_revenue AS (
    SELECT 
        seller_id,
        SUM(price + freight_value) AS total_revenue
    FROM order_items
    GROUP BY seller_id
),
ranked_sellers AS (
    SELECT 
        seller_id,
        total_revenue,
        SUM(total_revenue) OVER () AS grand_total,
        ROW_NUMBER() OVER (ORDER BY total_revenue DESC) AS rn,
        COUNT(*) OVER () AS total_sellers
    FROM seller_revenue
)
SELECT 
    ROUND(
        SUM(total_revenue) * 100.0 / MAX(grand_total),
        2
    ) AS top_20_percent_revenue_contribution
FROM ranked_sellers
WHERE rn <= total_sellers * 0.2;


-- 2.Monthly Revenue Growth % (MoM Growth)
WITH monthly_revenue AS (
    SELECT 
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        SUM(oi.price + oi.freight_value) AS revenue
    FROM orders o
    JOIN order_items oi 
        ON o.order_id = oi.order_id
    GROUP BY month
)
SELECT 
    month,
    ROUND(revenue, 2) AS revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY month))
        * 100.0
        / LAG(revenue) OVER (ORDER BY month),
        2
    ) AS mom_growth_percent
FROM monthly_revenue
ORDER BY month;

-- 3.
WITH customer_orders AS (
    SELECT 
        customer_id,
        COUNT(*) AS total_orders
    FROM orders
    GROUP BY customer_id
)
SELECT 
    ROUND(
        SUM(CASE WHEN total_orders = 1 THEN 1 ELSE 0 END) 
        * 100.0 
        / COUNT(*),
        2
    ) AS churn_rate_percent
FROM customer_orders;



-- 4.Monthly Churn Rate %
WITH customer_months AS (
    SELECT DISTINCT
        customer_id,
        DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month
    FROM orders
),
next_month_check AS (
    SELECT 
        cm.customer_id,
        cm.month,
        DATE_FORMAT(
            DATE_ADD(STR_TO_DATE(CONCAT(cm.month,'-01'), '%Y-%m-%d'), 
            INTERVAL 1 MONTH),
            '%Y-%m'
        ) AS next_month
    FROM customer_months cm
)
SELECT 
    n.month,
    COUNT(*) AS churned_customers
FROM next_month_check n
LEFT JOIN customer_months c2
    ON n.customer_id = c2.customer_id
   AND n.next_month = c2.month
WHERE c2.customer_id IS NULL
GROUP BY n.month
ORDER BY n.month;


-- 5.states generate high revenue but have poor delivery performance
WITH state_metrics AS (
    SELECT 
        c.customer_state,
        SUM(oi.price + oi.freight_value) AS total_revenue,
        AVG(
            DATEDIFF(
                o.order_delivered_customer_date,
                o.order_purchase_timestamp
            )
        ) AS avg_delivery_days
    FROM customers c
    JOIN orders o 
        ON c.customer_id = o.customer_id
    JOIN order_items oi 
        ON o.order_id = oi.order_id
    WHERE o.order_delivered_customer_date IS NOT NULL
    GROUP BY c.customer_state
)
SELECT 
    customer_state,
    ROUND(total_revenue, 2) AS total_revenue,
    ROUND(avg_delivery_days, 2) AS avg_delivery_days
FROM state_metrics
ORDER BY total_revenue DESC;





-- 6.category has highest cancellation rate
WITH category_orders AS (
    SELECT 
        p.product_category_name,
        COUNT(DISTINCT o.order_id) AS total_orders,
        COUNT(DISTINCT CASE 
            WHEN o.order_status = 'canceled' 
            THEN o.order_id 
        END) AS canceled_orders
    FROM products p
    JOIN order_items oi 
        ON p.product_id = oi.product_id
    JOIN orders o 
        ON oi.order_id = o.order_id
    GROUP BY p.product_category_name
),
category_cancellation_rate AS (
    SELECT 
        product_category_name,
        canceled_orders * 100.0 / total_orders AS cancellation_rate
    FROM category_orders
)
SELECT 
    product_category_name,
    ROUND(cancellation_rate, 2) AS cancellation_rate_percent
FROM category_cancellation_rate
WHERE cancellation_rate = (
        SELECT MAX(cancellation_rate)
        FROM category_cancellation_rate
);



-- 7.payment type generates highest total revenue
WITH payment_revenue AS (
    SELECT 
        op.payment_type,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM order_payments op
    JOIN order_items oi 
        ON op.order_id = oi.order_id
    GROUP BY op.payment_type
)
SELECT 
    payment_type,
    ROUND(total_revenue, 2) AS total_revenue
FROM payment_revenue
WHERE total_revenue = (
        SELECT MAX(total_revenue)
        FROM payment_revenue
);
