-- 1.total number of distinct products sold.
SELECT 
    COUNT(DISTINCT product_id) AS total_products_sold
FROM
    order_items;
    
-- 2.top 5 most sold products (by quantity).

SELECT 
    product_id, COUNT(*) AS sold
FROM
    order_items
GROUP BY product_id
ORDER BY sold DESC
LIMIT 5;

-- 3.top 5 products by total revenue generated.
SELECT 
    product_id, SUM(price + freight_value) AS revenue
FROM
    order_items
GROUP BY product_id
ORDER BY revenue DESC
LIMIT 5;



-- 4.Avg revenue per product
SELECT 
    ROUND(
        SUM(price + freight_value)
        / COUNT(DISTINCT product_id),
        2
    ) AS avg_revenue_per_product
FROM order_items;

-- 5.revenue greater than average revenue per product

SELECT 
    product_id, ROUND(SUM(price + freight_value), 2) AS revenue
FROM
    order_items
GROUP BY product_id
HAVING revenue > (SELECT 
        ROUND(SUM(price + freight_value) / COUNT(DISTINCT product_id),
                    2)
    FROM
        order_items);
        

-- 6.product category generates the highest total revenue
WITH category_revenue AS (
    SELECT 
        p.product_category_name,
        SUM(oi.price + oi.freight_value) AS total_revenue
    FROM products p
    JOIN order_items oi 
        ON p.product_id = oi.product_id
    GROUP BY p.product_category_name
)
SELECT 
    product_category_name,
    ROUND(total_revenue, 2) AS total_revenue
FROM category_revenue
WHERE total_revenue = (
        SELECT MAX(total_revenue)
        FROM category_revenue
);
