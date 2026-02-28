select * from customers ;
select * from order_items;
select * from orders;


-- 1. Total revenue per city
SELECT 
    c.customer_city,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue
FROM
    customers c
        JOIN
    orders o ON c.customer_id = o.customer_id
        JOIN
    order_items oi ON o.order_id = oi.order_id
GROUP BY c.customer_city
ORDER BY total_revenue DESC;


-- 2.total number of unique customers.

SELECT 
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM
    customers;


-- 3.number of customers who placed at least one order.
SELECT 
    COUNT(DISTINCT customer_unique_id) AS customers_with_orders
FROM
    orders o
        JOIN
    customers c ON o.customer_id = c.customer_id;
    
-- 4. top 3 states with highest number of unique customers.
SELECT 
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM
    customers
GROUP BY customer_state
ORDER BY total_customers DESC
LIMIT 5;

-- 5.state with highest average order value (AOV).
SELECT 
    c.customer_state,
    ROUND(
        SUM(oi.price + oi.freight_value) 
        / COUNT(DISTINCT o.order_id),
        2
    ) AS avg_order_value
FROM customers c
JOIN orders o 
    ON c.customer_id = o.customer_id
JOIN order_items oi 
    ON o.order_id = oi.order_id
GROUP BY c.customer_state
ORDER BY avg_order_value DESC
LIMIT 1;


-- 6.median order value across all orders.
SELECT 
    AVG(order_value) AS median_order_value
FROM (
        SELECT 
            SUM(price + freight_value) AS order_value,
            ROW_NUMBER() OVER (ORDER BY SUM(price + freight_value)) AS rn,
            COUNT(*) OVER () AS total_rows
        FROM order_items
        GROUP BY order_id
     ) t
WHERE rn IN (
        FLOOR((total_rows + 1) / 2),
        FLOOR((total_rows + 2) / 2)
);


