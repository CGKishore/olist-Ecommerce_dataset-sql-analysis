select * from order_items;

-- 1.Total number of orders by status.
SELECT 
    order_status, COUNT(*) AS total_orders
FROM
    orders
GROUP BY order_status;


-- 2.percentage distribution of each order status.

-- using subquery
SELECT 
    order_status,
    COUNT(*) AS total_orders,
    (COUNT(*) / (SELECT 
            COUNT(*)
        FROM
            orders) * 100) AS percentage
FROM
    orders
GROUP BY order_status;

-- using over()
select order_status, count(*) As total_orders, (count(*)/sum(count(*)) over())*100 as percentage from orders group by order_status;


-- 3. Average number of items per order

SELECT 
    COUNT(*) * 1.0 / COUNT(DISTINCT order_id) 
    AS avg_items_per_order
FROM order_items;


-- 4.Maximum number of items in a single order

select * from order_items;

SELECT 
    MAX(total_items) AS max_items_in_order
FROM
    (SELECT 
        order_id, COUNT(*) AS total_items
    FROM
        order_items
    GROUP BY order_id) t;


SELECT 
    order_id, COUNT(*) AS total_items
FROM
    order_items
GROUP BY order_id
ORDER BY total_items DESC
LIMIT 1;

-- 5.ALL order_ids having maximum number of items
SELECT 
    order_id, COUNT(*) AS total_items
FROM
    order_items
GROUP BY order_id
HAVING COUNT(*) = (SELECT 
        MAX(item_count)
    FROM
        (SELECT 
            COUNT(*) AS item_count
        FROM
            order_items
        GROUP BY order_id) t);
        
        
-- 6.top 5 customers by number of orders placed.

SELECT 
    customer_id, COUNT(*)
FROM
    orders
GROUP BY customer_id
ORDER BY COUNT(*) DESC
LIMIT 5;



-- 7. umber of customers who placed more than 1 order.
SELECT 
    COUNT(*) AS repeat_customers
FROM (
        SELECT customer_id
        FROM orders
        GROUP BY customer_id
        HAVING COUNT(*) > 1
     ) t;
