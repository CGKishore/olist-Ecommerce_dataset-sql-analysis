
-- 1. Total Revenue
SELECT 
    ROUND(SUM(price + freight_value), 2) AS total_revenue
FROM
    order_items;


-- 2. Revenue Per Order
SELECT 
    order_id, ROUND(SUM(price + freight_value), 2) AS revenue
FROM
    order_items
GROUP BY order_id;

select * from orders;


-- 3. Monthly Revenue
SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%y-%m') AS month,
    ROUND(SUM(oi.price + oi.freight_value), 2)
FROM
    orders o
        JOIN
    order_items oi ON o.order_id = oi.order_id
GROUP BY month
ORDER BY month;


SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%y-%m') AS month,
    ROUND((SELECT 
                    SUM(price + freight_value)
                FROM
                    order_items oi
                WHERE
                    oi.order_id = o.order_id),
            2) AS orders_revenue
FROM
    orders o;


-- 4.Top 10 Revenue Generating Months
SELECT 
    DATE_FORMAT(o.order_purchase_timestamp, '%y-%m') AS month,
    ROUND((SELECT 
                    SUM(price + freight_value)
                FROM
                    order_items oi
                WHERE
                    oi.order_id = o.order_id),
            2) AS orders_revenue
FROM
    orders o
ORDER BY orders_revenue DESC
LIMIT 10;


-- 5.Total Orders

SELECT 
    COUNT(*) AS total_orders
FROM
    orders;


-- 6.Average  Order Value
SELECT 
    ROUND(SUM(price + freight_value) / COUNT(DISTINCT order_id),
            2) AS avg_order_value
FROM
    order_items;
    
    

