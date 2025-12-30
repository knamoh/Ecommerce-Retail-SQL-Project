-- ===========================================
-- E-Commerce Retail Stores Database Setup
-- ===========================================

CREATE DATABASE retail_stores;
USE retail_stores;

-- Drop existing tables if they exist
DROP TABLE IF EXISTS retail.sales;
DROP TABLE IF EXISTS retail.customers;
DROP TABLE IF EXISTS retail.products;
DROP TABLE IF EXISTS retail.stores;

-- ===========================================
-- CREATE TABLES
-- ===========================================

-- Stores table
CREATE TABLE retail.stores (
    store_id INT PRIMARY KEY,
    store_name VARCHAR(50),
    location VARCHAR(50)
);

-- Customers table
CREATE TABLE retail.customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(50),
    city VARCHAR(50)
);

-- Products table
CREATE TABLE retail.products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(50),
    category VARCHAR(30),
    price DECIMAL(10,2)
);

-- Sales table with foreign keys
CREATE TABLE retail.sales (
    sale_id INT PRIMARY KEY,
    store_id INT,
    customer_id INT,
    product_id INT,
    sale_date DATE,
    quantity INT,
    FOREIGN KEY (store_id) REFERENCES retail.stores(store_id),
    FOREIGN KEY (customer_id) REFERENCES retail.customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES retail.products(product_id)
);

-- ===========================================
-- INSERT SAMPLE DATA
-- ===========================================

-- Insert stores data
INSERT INTO retail.stores (store_id, store_name, location) VALUES
(1, 'MegaMart', 'Delhi'),
(2, 'ShopEase', 'Mumbai'),
(3, 'QuickBuy', 'Bangalore'),
(4, 'ValueStore', 'Chennai');

-- Insert customers data
INSERT INTO retail.customers (customer_id, customer_name, city) VALUES
(101, 'Amit Sharma', 'Delhi'),
(102, 'Rohit Kumar', 'Mumbai'),
(103, 'Priya Singh', 'Bangalore'),
(104, 'Anjali Verma', 'Chennai'),
(105, 'Vikram Malhotra', 'Delhi');

-- Insert products data
INSERT INTO retail.products (product_id, product_name, category, price) VALUES
(201, 'Laptop', 'Electronics', 55000),
(202, 'Smartphone', 'Electronics', 25000),
(203, 'Headphones', 'Accessories', 2000),
(204, 'Shoes', 'Fashion', 3000),
(205, 'Refrigerator', 'Appliances', 35000),
(206, 'T-Shirt', 'Fashion', 800),
(207, 'Washing Machine', 'Appliances', 28000);

-- Insert sales data
INSERT INTO retail.sales (sale_id, store_id, customer_id, product_id, sale_date, quantity) VALUES
(1001, 1, 101, 201, '2025-09-01', 1),
(1002, 1, 105, 202, '2025-09-02', 2),
(1003, 2, 102, 203, '2025-09-03', 3),
(1004, 2, 103, 205, '2025-09-04', 1),
(1005, 3, 103, 204, '2025-09-05', 2),
(1006, 3, 104, 206, '2025-09-06', 4),
(1007, 4, 104, 207, '2025-09-07', 1),
(1008, 4, 105, 202, '2025-09-08', 1),
(1009, 1, 101, 203, '2025-09-09', 2),
(1010, 2, 102, 204, '2025-09-10', 1),
(1011, 3, 103, 201, '2025-09-11', 1),
(1012, 4, 105, 205, '2025-09-12', 1);

-- Verify data
SELECT * FROM retail.stores;
SELECT * FROM retail.customers;
SELECT * FROM retail.products;
SELECT * FROM retail.sales;

-- ===========================================
-- BUSINESS ANALYSIS QUERIES
-- ===========================================

-- Q1: List all sales with product name and store name
SELECT 
    sales.sale_id, 
    sales.store_id, 
    products.product_name, 
    stores.store_name
FROM retail.sales AS sales
JOIN retail.products AS products ON sales.product_id = products.product_id
JOIN retail.stores AS stores ON stores.store_id = sales.store_id;

-- Q2: Total revenue for entire dataset
SELECT 
    CAST(SUM(products.price * sales.quantity) AS INT) AS total_revenue 
FROM retail.products AS products
JOIN retail.sales AS sales ON products.product_id = sales.product_id;

-- Q3: Total revenue per store (store_name version)
SELECT 
    stores.store_name, 
    CAST(SUM(products.price * sales.quantity) AS INT) AS total_revenue_per_store
FROM retail.products AS products
JOIN retail.sales AS sales ON products.product_id = sales.product_id
JOIN retail.stores AS stores ON stores.store_id = sales.store_id
GROUP BY stores.store_name;

-- Q4: Stores with revenue above average (Medium level)
WITH store_revenue AS (
    SELECT 
        stores.store_name, 
        CAST(SUM(products.price * sales.quantity) AS INT) AS total_revenue_per_store
    FROM retail.products AS products
    JOIN retail.sales AS sales ON products.product_id = sales.product_id
    JOIN retail.stores AS stores ON stores.store_id = sales.store_id
    GROUP BY stores.store_name    
),
avg_revenue AS (
    SELECT AVG(total_revenue_per_store) AS avg_revenue_of_stores
    FROM store_revenue
)
SELECT 
    sr.store_name,
    sr.total_revenue_per_store,
    ar.avg_revenue_of_stores
FROM store_revenue sr
JOIN avg_revenue ar ON sr.total_revenue_per_store > ar.avg_revenue_of_stores;

-- Q5: City-wise total quantity sold
SELECT 
    customers.city, 
    SUM(sales.quantity) AS total_quantity_sold
FROM retail.sales AS sales
JOIN retail.customers AS customers ON sales.customer_id = customers.customer_id
GROUP BY customers.city
ORDER BY total_quantity_sold DESC;

-- Q6: Stores with more than 5 items sold (HAVING clause)
SELECT 
    sales.store_id,
    stores.store_name, 
    SUM(sales.quantity) AS total_quantity
FROM retail.stores AS stores
JOIN retail.sales AS sales ON stores.store_id = sales.store_id
GROUP BY stores.store_name, sales.store_id
HAVING SUM(sales.quantity) > 5;

-- Q7: Top product by total revenue (Hard level)
SELECT TOP 1 *
FROM (
    SELECT 
        products.product_id, 
        products.product_name,
        SUM(products.price * sales.quantity) AS total_revenue
    FROM retail.products AS products
    JOIN retail.sales AS sales ON products.product_id = sales.product_id
    GROUP BY products.product_id, products.product_name
) AS top_product
ORDER BY total_revenue DESC;

-- Q8: Classify stores as High/Medium/Low revenue
SELECT 
    stores.store_id,
    stores.store_name, 
    SUM(products.price * sales.quantity) AS total_revenue,
    CASE 
        WHEN SUM(products.price * sales.quantity) > 80000 THEN 'High Revenue'
        WHEN SUM(products.price * sales.quantity) > 50000 THEN 'Medium Revenue'
        ELSE 'Low Revenue'
    END AS revenue_classification
FROM retail.stores AS stores
JOIN retail.sales AS sales ON stores.store_id = sales.store_id
JOIN retail.products AS products ON products.product_id = sales.product_id
GROUP BY stores.store_id, stores.store_name;

-- Q9: Customers who spent above average (WITH clause version)
WITH customer_spend AS (
    SELECT 
        customers.customer_name, 
        CAST(SUM(products.price * sales.quantity) AS INT) AS total_spent
    FROM retail.customers AS customers
    JOIN retail.sales AS sales ON customers.customer_id = sales.customer_id
    JOIN retail.products AS products ON products.product_id = sales.product_id
    GROUP BY customers.customer_name
),
avg_spend AS (
    SELECT CAST(AVG(total_spent) AS INT) AS avg_customer_spend
    FROM customer_spend
)
SELECT *
FROM customer_spend cs
JOIN avg_spend a ON cs.total_spent > a.avg_customer_spend;

-- ===========================================
-- MIXED ANALYSIS QUERIES
-- ===========================================

-- Count transactions per store
SELECT 
    stores.store_id,
    stores.store_name,
    COUNT(sales.sale_id) AS total_transactions
FROM retail.stores AS stores
JOIN retail.sales AS sales ON stores.store_id = sales.store_id
GROUP BY stores.store_id, stores.store_name;

-- Product-wise total quantity sold
SELECT 
    products.product_id,
    products.product_name, 
    SUM(sales.quantity) AS total_quantity_sold
FROM retail.products AS products
JOIN retail.sales AS sales ON products.product_id = sales.product_id
GROUP BY products.product_id, products.product_name
ORDER BY total_quantity_sold DESC;

-- Products top by units vs revenue (WITH clause)
WITH product_summary AS (
    SELECT 
        p.product_id,
        p.product_name,
        SUM(s.quantity) AS total_units,
        SUM(s.quantity * p.price) AS total_revenue
    FROM retail.sales s
    JOIN retail.products p ON s.product_id = p.product_id
    GROUP BY p.product_id, p.product_name
),
max_values AS (
    SELECT 
        MAX(total_units) AS max_units,
        MAX(total_revenue) AS max_revenue
    FROM product_summary
)
SELECT 
    ps.product_id,
    ps.product_name,
    ps.total_units,
    ps.total_revenue,
    CASE WHEN ps.total_units = mv.max_units THEN 'Top in Units' ELSE '' END AS units_flag,
    CASE WHEN ps.total_revenue = mv.max_revenue THEN 'Top in Revenue' ELSE '' END AS revenue_flag
FROM product_summary ps
CROSS JOIN max_values mv;

-- ===========================================
-- ADVANCED QUERIES
-- ===========================================

-- Stores with Appliance sales (multiple approaches tested)
-- Final clean version using subquery
SELECT 
    stores.store_id, 
    stores.store_name, 
    sales.sale_id,
    products.category
FROM retail.stores AS stores
JOIN retail.sales AS sales ON stores.store_id = sales.store_id
JOIN retail.products AS products ON sales.product_id = products.product_id
WHERE products.category = 'Appliances'
AND stores.store_id IN (
    SELECT sales.store_id
    FROM retail.sales AS sales
    JOIN retail.products AS products ON sales.product_id = products.product_id
    WHERE products.category = 'Appliances'
    GROUP BY sales.store_id
    HAVING COUNT(sales.store_id) > 1
);

-- Top 3 customers by total spend
SELECT TOP 3 *
FROM (
    SELECT 
        customers.customer_name, 
        SUM(products.price * sales.quantity) AS total_spent
    FROM retail.sales AS sales
    JOIN retail.customers AS customers ON sales.customer_id = customers.customer_id
    JOIN retail.products AS products ON sales.product_id = products.product_id
    GROUP BY customers.customer_name
) AS customer_totals
ORDER BY total_spent DESC;

-- ===========================================
-- MINI ASSIGNMENT QUERIES
-- ===========================================

-- 1. All sales with product/store names
SELECT 
    stores.store_name, 
    products.product_name, 
    SUM(products.price * sales.quantity) AS total_sales
FROM retail.sales AS sales
JOIN retail.stores AS stores ON sales.store_id = stores.store_id
JOIN retail.products AS products ON sales.product_id = products.product_id
GROUP BY stores.store_name, products.product_name
ORDER BY stores.store_name;

-- 2. Total revenue (whole database)
SELECT 
    SUM(products.price * sales.quantity) AS total_revenue
FROM retail.sales AS sales
JOIN retail.products AS products ON sales.product_id = products.product_id;

-- 3. Revenue per product (descending)
SELECT 
    products.product_name, 
    SUM(products.price * sales.quantity) AS total_revenue
FROM retail.sales AS sales
JOIN retail.products AS products ON sales.product_id = products.product_id
GROUP BY products.product_name
ORDER BY total_revenue DESC;

-- 4. Store revenue (descending)
SELECT 
    stores.store_name, 
    SUM(products.price * sales.quantity) AS total_revenue
FROM retail.sales AS sales
JOIN retail.products AS products ON sales.product_id = products.product_id
JOIN retail.stores AS stores ON sales.store_id = stores.store_id
GROUP BY stores.store_name
ORDER BY total_revenue DESC;

-- 5. Stores above average revenue
WITH store_totals AS (
    SELECT 
        stores.store_name, 
        SUM(products.price * sales.quantity) AS total_revenue
    FROM retail.sales AS sales
    JOIN retail.products AS products ON sales.product_id = products.product_id
    JOIN retail.stores AS stores ON sales.store_id = stores.store_id
    GROUP BY stores.store_name
)
SELECT *
FROM store_totals st
WHERE st.total_revenue > (SELECT AVG(total_revenue) FROM store_totals);

-- 6. City-wise quantity sold
SELECT 
    customers.city, 
    SUM(sales.quantity) AS total_units_sold
FROM retail.sales AS sales
JOIN retail.customers AS customers ON sales.customer_id = customers.customer_id
GROUP BY customers.city
ORDER BY total_units_sold DESC;

-- 7. Classify stores by
