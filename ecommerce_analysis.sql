-- E-COMMERCE SALES ANALYSIS USING SQL
-- Internship Task 3 | Beginner project | SQLite
-- Run this file in DB Browser for SQLite or SQLite command line.
-- The CSV files in /data contain the same sample data used in this database.

-- 1. View all customers
SELECT * FROM customers;

-- 2. SELECT + WHERE: products costing more than 500
SELECT product_name, category, price
FROM products
WHERE price > 500
ORDER BY price DESC;

-- 3. GROUP BY + COUNT: number of customers in each city
SELECT city, COUNT(*) AS customer_count
FROM customers
GROUP BY city
ORDER BY customer_count DESC, city;

-- 4. Aggregate functions: total, average and highest product price
SELECT SUM(price) AS sum_of_product_prices,
       ROUND(AVG(price), 2) AS average_product_price,
       MAX(price) AS highest_product_price
FROM products;

-- 5. INNER JOIN: show orders with customer names
SELECT o.order_id, c.customer_name, o.order_date, o.status
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
ORDER BY o.order_date;

-- 6. LEFT JOIN: include customers even if they have no orders
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) AS number_of_orders
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY number_of_orders DESC, c.customer_name;

-- 7. RIGHT JOIN: include all products, even products never ordered.
-- SQLite supports RIGHT JOIN from version 3.39.0. If your SQLite is older,
-- use the equivalent LEFT JOIN by swapping the table order.
SELECT p.product_id, p.product_name, oi.order_id
FROM order_items oi
RIGHT JOIN products p ON oi.product_id = p.product_id
ORDER BY p.product_id;

-- 8. Revenue by product category (exclude cancelled orders)
SELECT p.category,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS category_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
JOIN orders o ON oi.order_id = o.order_id
WHERE o.status <> 'Cancelled'
GROUP BY p.category
ORDER BY category_revenue DESC;

-- 9. Revenue by customer
SELECT c.customer_name,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status <> 'Cancelled'
GROUP BY c.customer_id, c.customer_name
ORDER BY total_spent DESC;

-- 10. HAVING: customers whose valid order spend is greater than 1500
SELECT c.customer_name,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_spent
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status <> 'Cancelled'
GROUP BY c.customer_id, c.customer_name
HAVING SUM(oi.quantity * oi.unit_price) > 1500
ORDER BY total_spent DESC;

-- 11. Subquery: products priced above the average product price
SELECT product_name, price
FROM products
WHERE price > (SELECT AVG(price) FROM products)
ORDER BY price DESC;

-- 12. Average revenue per purchasing customer (ARPU)
-- Revenue is calculated from order items and cancelled orders are excluded.
WITH customer_revenue AS (
    SELECT o.customer_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.status <> 'Cancelled'
    GROUP BY o.customer_id
)
SELECT ROUND(AVG(revenue), 2) AS average_revenue_per_purchasing_customer
FROM customer_revenue;

-- 13. Create a view for reusable sales analysis
DROP VIEW IF EXISTS sales_summary;
CREATE VIEW sales_summary AS
SELECT o.order_id, o.order_date, o.status, c.customer_name, c.city,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS order_value
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id, o.order_date, o.status, c.customer_name, c.city;

-- 14. Query the view (exclude cancelled orders)
SELECT * FROM sales_summary
WHERE status <> 'Cancelled'
ORDER BY order_value DESC;

-- 15. Create indexes to help searches and joins on commonly used columns
CREATE INDEX IF NOT EXISTS idx_orders_customer_id ON orders(customer_id);
CREATE INDEX IF NOT EXISTS idx_order_items_order_id ON order_items(order_id);
CREATE INDEX IF NOT EXISTS idx_order_items_product_id ON order_items(product_id);

-- 16. Check query plan (look for index use where appropriate)
EXPLAIN QUERY PLAN
SELECT * FROM orders WHERE customer_id = 1;

-- 17. Payment status summary
SELECT payment_status, COUNT(*) AS payment_count,
       ROUND(SUM(amount), 2) AS total_payment_amount
FROM payments
GROUP BY payment_status;
