-- ============================================================
-- STEP 1: CREATE THE DATABASE STRUCTURE (SCHEMA)
-- ============================================================
-- Concept: A "schema" is the blueprint of the database - which tables exist,
-- what columns each table has, and what rules (constraints) the data must follow.
-- This script is written for PostgreSQL (SERIAL, DATE_TRUNC, TO_CHAR are Postgres features).

-- Drop old tables if they exist, so the script can be re-run safely.
-- CASCADE also removes anything that depends on them (views, foreign keys).
-- Order in the list does not matter here because CASCADE handles the dependencies.
DROP TABLE IF EXISTS order_items, orders, products, customers CASCADE;

-- ---------- Table 1: customers (who buys) ----------
CREATE TABLE customers (                      -- start defining the "customers" table
    customer_id   SERIAL PRIMARY KEY,         -- SERIAL = auto-increment integer; PRIMARY KEY = unique + not null
    customer_name VARCHAR(100) NOT NULL,      -- VARCHAR(100) = text up to 100 chars; NOT NULL = must have a value
    city          VARCHAR(50)  NOT NULL,      -- city of the customer, used for regional analysis
    signup_date   DATE         NOT NULL       -- DATE stores only year-month-day (no time)
);                                            -- end of table definition

-- ---------- Table 2: products (what we sell) ----------
CREATE TABLE products (                       -- start defining the "products" table
    product_id    SERIAL PRIMARY KEY,         -- unique id for each product
    product_name  VARCHAR(100) NOT NULL,      -- name of the product
    category      VARCHAR(50)  NOT NULL,      -- product group, e.g. Electronics / Furniture
    unit_price    NUMERIC(10,2) NOT NULL      -- NUMERIC(10,2) = exact decimal, 10 digits total, 2 after the point (best for money)
        CHECK (unit_price > 0)                -- CHECK constraint: price must be positive
);                                            -- end of table definition

-- ---------- Table 3: orders (one row per order / bill) ----------
CREATE TABLE orders (                         -- start defining the "orders" table
    order_id      SERIAL PRIMARY KEY,         -- unique id for each order
    customer_id   INT NOT NULL                -- which customer placed the order
        REFERENCES customers(customer_id),    -- FOREIGN KEY: value must exist in customers table
    order_date    DATE NOT NULL,              -- date the order was placed
    status        VARCHAR(20) NOT NULL        -- order status
        CHECK (status IN ('Delivered','Cancelled','Returned'))  -- only these 3 values are allowed
);                                            -- end of table definition

-- ---------- Table 4: order_items (products inside each order) ----------
-- Concept: One order can have many products, so we keep the products in a separate
-- table. This is a "one-to-many" relationship (1 order -> many order_items).
CREATE TABLE order_items (                    -- start defining the "order_items" table
    item_id       SERIAL PRIMARY KEY,         -- unique id for each line item
    order_id      INT NOT NULL                -- which order this line belongs to
        REFERENCES orders(order_id),          -- FOREIGN KEY to orders
    product_id    INT NOT NULL                -- which product was bought
        REFERENCES products(product_id),      -- FOREIGN KEY to products
    quantity      INT NOT NULL                -- how many units were bought
        CHECK (quantity > 0),                 -- quantity must be at least 1
    discount_pct  NUMERIC(5,2) DEFAULT 0      -- discount in percent; DEFAULT 0 used when no value is given
);                                            -- end of table definition

-- Indexes make JOINs and WHERE filters on these columns faster on big data.
-- Concept: An index is like the index page of a book - the database can jump
-- straight to the matching rows instead of reading the whole table.
CREATE INDEX idx_orders_customer ON orders(customer_id);        -- speeds up orders <-> customers joins
CREATE INDEX idx_orders_date     ON orders(order_date);         -- speeds up date-range filters
CREATE INDEX idx_items_order     ON order_items(order_id);      -- speeds up orders <-> order_items joins
CREATE INDEX idx_items_product   ON order_items(product_id);    -- speeds up products <-> order_items joins








-- ============================================================
-- STEP 2: INSERT SAMPLE DATA
-- ============================================================
-- Order of inserts matters: parent tables (customers, products) must be filled
-- first, because child tables (orders, order_items) refer to them via foreign keys.

-- Insert 12 customers. We skip customer_id because SERIAL fills it automatically (1, 2, 3 ...).
INSERT INTO customers (customer_name, city, signup_date) VALUES   -- column list, then the rows
('Aarav Mehta',    'Gurugram',  '2025-11-05'),   -- customer_id = 1
('Priya Sharma',   'Delhi',     '2025-11-18'),   -- customer_id = 2
('Rahul Verma',    'Noida',     '2025-12-02'),   -- customer_id = 3
('Sneha Kapoor',   'Gurugram',  '2025-12-10'),   -- customer_id = 4
('Vikram Singh',   'Delhi',     '2025-12-21'),   -- customer_id = 5
('Ananya Gupta',   'Noida',     '2026-01-04'),   -- customer_id = 6
('Karan Malhotra', 'Gurugram',  '2026-01-15'),   -- customer_id = 7
('Neha Joshi',     'Faridabad', '2026-02-01'),   -- customer_id = 8
('Rohit Yadav',    'Delhi',     '2026-02-14'),   -- customer_id = 9
('Isha Bansal',    'Faridabad', '2026-03-03'),   -- customer_id = 10
('Arjun Nair',     'Gurugram',  '2026-03-20'),   -- customer_id = 11
('Meera Iyer',     'Noida',     '2026-04-08');   -- customer_id = 12 (semicolon ends the statement)

-- Insert 10 products across 3 categories.
INSERT INTO products (product_name, category, unit_price) VALUES
('Laptop Pro 14',        'Electronics', 65000.00),   -- product_id = 1
('Wireless Mouse',       'Electronics',   899.00),   -- product_id = 2
('Mechanical Keyboard',  'Electronics',  3499.00),   -- product_id = 3
('27" Monitor',          'Electronics', 14999.00),   -- product_id = 4
('Office Chair',         'Furniture',    8999.00),   -- product_id = 5
('Standing Desk',        'Furniture',   18999.00),   -- product_id = 6
('Desk Lamp',            'Furniture',    1299.00),   -- product_id = 7
('SQL Masterclass Book', 'Books',         599.00),   -- product_id = 8
('Python for Analysts',  'Books',         749.00),   -- product_id = 9
('Power BI Handbook',    'Books',         899.00);   -- product_id = 10 (never ordered -> used in Query 10)

-- Insert 25 orders from Jan to Jun 2026 with different statuses.
-- Here customer_id is the foreign key, so it must match an id from the customers table above.
INSERT INTO orders (customer_id, order_date, status) VALUES
(1,  '2026-01-05', 'Delivered'),   -- order_id = 1
(2,  '2026-01-09', 'Delivered'),   -- order_id = 2
(3,  '2026-01-14', 'Delivered'),   -- order_id = 3
(1,  '2026-01-22', 'Cancelled'),   -- order_id = 4
(4,  '2026-01-28', 'Delivered'),   -- order_id = 5
(5,  '2026-02-03', 'Delivered'),   -- order_id = 6
(6,  '2026-02-11', 'Delivered'),   -- order_id = 7
(2,  '2026-02-17', 'Delivered'),   -- order_id = 8
(7,  '2026-02-25', 'Returned'),    -- order_id = 9
(8,  '2026-03-02', 'Delivered'),   -- order_id = 10
(1,  '2026-03-09', 'Delivered'),   -- order_id = 11
(9,  '2026-03-15', 'Delivered'),   -- order_id = 12
(3,  '2026-03-23', 'Delivered'),   -- order_id = 13
(10, '2026-04-01', 'Delivered'),   -- order_id = 14
(4,  '2026-04-08', 'Delivered'),   -- order_id = 15
(11, '2026-04-16', 'Cancelled'),   -- order_id = 16
(5,  '2026-04-24', 'Delivered'),   -- order_id = 17
(2,  '2026-05-02', 'Delivered'),   -- order_id = 18
(12, '2026-05-10', 'Delivered'),   -- order_id = 19
(6,  '2026-05-18', 'Delivered'),   -- order_id = 20
(1,  '2026-05-27', 'Delivered'),   -- order_id = 21
(7,  '2026-06-04', 'Delivered'),   -- order_id = 22
(9,  '2026-06-12', 'Delivered'),   -- order_id = 23
(11, '2026-06-19', 'Delivered'),   -- order_id = 24
(4,  '2026-06-27', 'Delivered');   -- order_id = 25

-- Insert the line items (which products, how many, what discount) for every order.
-- Columns: (order_id, product_id, quantity, discount_pct)
INSERT INTO order_items (order_id, product_id, quantity, discount_pct) VALUES
(1, 1, 1, 5),   (1, 2, 1, 0),                    -- order 1: laptop + mouse
(2, 8, 2, 0),   (2, 9, 1, 0),                    -- order 2: two books
(3, 5, 1, 10),                                   -- order 3: office chair
(4, 4, 1, 0),                                    -- order 4: monitor (cancelled)
(5, 3, 1, 0),   (5, 2, 2, 0),                    -- order 5: keyboard + 2 mice
(6, 6, 1, 8),   (6, 7, 1, 0),                    -- order 6: desk + lamp
(7, 9, 3, 0),                                    -- order 7: three python books
(8, 4, 2, 5),                                    -- order 8: two monitors
(9, 1, 1, 0),                                    -- order 9: laptop (returned)
(10, 7, 2, 0),  (10, 8, 1, 0),                   -- order 10: lamps + book
(11, 3, 1, 0),  (11, 4, 1, 0),                   -- order 11: keyboard + monitor
(12, 1, 1, 7),                                   -- order 12: laptop
(13, 2, 3, 0),  (13, 9, 1, 0),                   -- order 13: mice + book
(14, 5, 2, 10),                                  -- order 14: two chairs
(15, 6, 1, 5),                                   -- order 15: standing desk
(16, 3, 2, 0),                                   -- order 16: keyboards (cancelled)
(17, 8, 4, 0),  (17, 7, 1, 0),                   -- order 17: books + lamp
(18, 1, 1, 10), (18, 3, 1, 0),                   -- order 18: laptop + keyboard
(19, 4, 1, 0),  (19, 2, 1, 0),                   -- order 19: monitor + mouse
(20, 5, 1, 0),                                   -- order 20: office chair
(21, 9, 2, 0),  (21, 8, 2, 0),                   -- order 21: books
(22, 6, 1, 0),  (22, 5, 1, 5),                   -- order 22: desk + chair
(23, 3, 1, 0),  (23, 2, 2, 0),                   -- order 23: keyboard + mice
(24, 1, 1, 5),                                   -- order 24: laptop
(25, 4, 1, 0),  (25, 7, 1, 0);                   -- order 25: monitor + lamp

-- Quick sanity check: count the rows in each table.
-- Expected result: customers 12, products 10, orders 25, order_items 39.
SELECT 'customers' AS table_name, COUNT(*) FROM customers     -- COUNT(*) counts all rows; 'customers' is a fixed label text
UNION ALL SELECT 'products',    COUNT(*) FROM products         -- UNION ALL stacks results one below another (keeps duplicates, faster than UNION)
UNION ALL SELECT 'orders',      COUNT(*) FROM orders           -- every SELECT must have the same number of columns
UNION ALL SELECT 'order_items', COUNT(*) FROM order_items;     -- the semicolon ends the whole combined query
-- NOTE: the original file had a typo here ("NION ALL SUELECT"); it is fixed above.








-- ============================================================
-- STEP 3: CREATE A VIEW (reusable "saved query")
-- ============================================================
-- Concept: A VIEW does not store data. It stores a query, and when you do
-- "select * from vw_sales", the database runs that query again.
-- Benefit: we write the 4-table JOIN only once and reuse it in all analysis below.
-- CREATE OR REPLACE means: create the view, or overwrite it if it already exists.
CREATE  or replace view vw_sales as
select
	o.order_id,                                   -- which order
	o.order_date,                                 -- when it was placed
	c.customer_id,                                -- who bought (id)
	c.customer_name,                              -- who bought (name)
	c.city,                                       -- customer's city
	p.product_name,                               -- what was bought
	p.category,                                   -- product category
	oi.quantity,                                  -- number of units
	p.unit_price,                                 -- price of one unit
	oi.discount_pct,                              -- discount % given on this line
	-- Revenue formula: price x quantity x (1 - discount/100). Example: 5% discount -> multiply by 0.95.
	-- ROUND(..., 2) keeps only 2 decimal places.
	round(p.unit_price * oi.quantity * ( 1 - oi.discount_pct / 100 ) , 2) as revenue
from orders o                                                  -- start from orders (alias "o" is a short name)
join customers c on c.customer_id = o.customer_id              -- INNER JOIN: attach customer details to each order
join order_items oi on oi.order_id = o.order_id                -- attach the line items of each order
join products p  on p.product_id = oi.product_id               -- attach product details to each line item
where o.status = 'Delivered';                                  -- count only delivered orders (cancelled/returned are not real revenue)






-- Preview the view: first 5 rows by date, to check that the view works.
select * from vw_sales            -- * means all columns
order by order_date               -- sort oldest date first
limit 5;                          -- show only 5 rows



-- ============================================================
-- QUERY 1: BUSINESS KPI SUMMARY
-- ============================================================
-- business kpi summary
--  total revenue, orders, buying customers and Average Order Value (AOV).
-- Concept: KPI = Key Performance Indicator. These are the headline numbers a manager looks at first.
-- Concept: Aggregate functions (SUM, COUNT, ROUND) squeeze many rows into one result row.


select
	sum(revenue)											as total_revenue,     -- add up revenue of all lines
	count(distinct order_id) 								as total_orders,      -- DISTINCT so an order with 2 items is counted once
	count(distinct customer_id)								as active_customers,  -- unique customers who bought something
	round(sum(revenue) / count(distinct order_id) , 2) 		as avg_order_value ,  -- AOV = total revenue / number of orders
	sum(quantity)											as units_sold         -- total number of units sold
from vw_sales;                                                                    -- read from our reusable view



-- ============================================================
-- QUERY 2: MONTHLY REVENUE WITH MONTH-OVER-MONTH GROWTH
-- ============================================================
--  Monthly revenue with month-over-month growth
-- Revenue per month and % change vs last month using DATE_TRUNC and LAG().
-- Concept: CTE (WITH clause) = a temporary named result, like a mini-table that exists only for this query.
-- Concept: Window function LAG() = look at the value from the previous row without collapsing rows.



with monthly as (                                       -- define a CTE named "monthly"
	select
		date_trunc('month' , order_date)::Date 	as month,   -- DATE_TRUNC cuts a date to 1st of month (15-Jan -> 01-Jan); ::Date converts timestamp to date
		sum(revenue)							as revenue  -- total revenue of that month
	from vw_sales
	group by 1                                          -- GROUP BY 1 = group by the first selected column (month)
)
select
	to_char(month , 'Mon YYYY')					as month_name,       -- TO_CHAR formats date as text, e.g. "Jan 2026"
	revenue,                                                         -- this month's revenue
	lag(revenue) over (order by month)			as prev_month_rev,   -- LAG = revenue of the previous row (previous month); first month gets NULL
	round(
		-- growth % = (this month - last month) / last month x 100
		(revenue - lag(revenue) over (order by month)) * 100.0
		-- NULLIF(x, 0) returns NULL when x is 0, which avoids "division by zero" error
		/ nullif(lag (revenue) over (order by month) , 0) , 1) as mom_growth_pct   -- 1 = round to 1 decimal place
from monthly
order by month;                                                      -- show months in time order


-- ============================================================
-- QUERY 3: RUNNING (CUMULATIVE) REVENUE + MOVING AVERAGE
-- ============================================================
--  Running (cumulative) revenue
-- Year-to-date running total and 3-month moving average using window frames.
-- Concept: A "window frame" (ROWS BETWEEN ...) decides which rows each calculation can see.
with monthly as (                                       -- same monthly CTE as in Query 2
    select
        date_trunc('month', order_date)::date as month, -- first day of the month
        sum(revenue) as revenue                         -- monthly revenue
    from vw_sales
    group by 1
)
select
    to_char(month, 'Mon YYYY') as month_name,           -- readable month label
    revenue,                                            -- that month's revenue
    -- Running total: from the very first row (UNBOUNDED PRECEDING) up to the current row.
    sum(revenue) over (order by month rows between unbounded preceding and current row)
		as cummulative_revenue,
	-- Moving average: average of the current month and the 2 months before it (3 months in total).
	-- It smooths out ups and downs so the trend is easy to see. First 2 rows average fewer months.
	round(avg(revenue) over (order by month rows between 2 preceding and current row) , 2) as moving_avg_3m
	from monthly
	order by month;                                     -- keep the output in time order


-- ============================================================
-- QUERY 4: TOP 5 PRODUCTS BY REVENUE
-- ============================================================
-- Top 5 products by revenue (with ranking)
-- Best sellers ranked with RANK() and DENSE_RANK().
-- Concept: RANK() leaves gaps after ties (1,2,2,4). DENSE_RANK() does not leave gaps (1,2,2,3).

select
	product_name,                                       -- product we are analysing
	category,                                           -- its category
	sum(quantity)								as units_sold,   -- total units sold of this product
	sum(revenue) 								as revenue,      -- total revenue of this product
	rank() over (order by sum(revenue) desc) as rnk,             -- rank by revenue, highest = 1 (window runs AFTER group by, so sum() can be used inside)
	dense_rank() over (order by sum(quantity) desc) as units_rank -- rank by units sold, no gaps in numbering when there is a tie
from vw_sales
group by product_name, category                         -- one row per product (every non-aggregated column must be in GROUP BY)
order by revenue desc                                   -- highest revenue first
limit 5;                                                -- keep only the top 5



-- ============================================================
-- PRACTICE QUERIES (to be written in class)
-- ============================================================

-- Category share of total revenue
-- Each category's % of total revenue using SUM() OVER ().
-- Hint: group by category, then divide sum(revenue) by sum(sum(revenue)) over ().


-- Top customer in every city
-- Classic top-N-per-group: ROW_NUMBER() with PARTITION BY, filtered through a CTE.
-- Hint: PARTITION BY city restarts the numbering for each city; keep rows where row number = 1.

-- Customer segmentation (RFM-lite)
-- Segment customers on Recency, Frequency and Monetary value using CASE WHEN.
-- Hint: Recency = days since last order, Frequency = number of orders, Monetary = total spend.


 -- Repeat vs one-time customers
-- Repeat-purchase rate — a key retention metric.
-- Hint: count customers with more than 1 order, divide by total customers.


