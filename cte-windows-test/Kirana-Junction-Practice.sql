-- Kirana Junction dataset (PostgreSQL)
DROP TABLE IF EXISTS orders, staff CASCADE;  -- Reset the practice tables and drop objects that depend on them.

CREATE TABLE staff (                         -- create the staff table
    staff_id    INT PRIMARY KEY,             -- unique id of each person (no duplicates, no NULL)
    staff_name  VARCHAR(50) NOT NULL,        -- name is required (NULL is not allowed)
    role        VARCHAR(30),                 -- Director / Store Manager / Sales Associate / Trainee
    city        VARCHAR(30),                 -- store city
    salary      NUMERIC(10,2),                      -- monthly salary in INR
    manager_id  INT REFERENCES staff(staff_id),     -- NULL for the Director
    join_date   DATE                         -- date of joining
);                                           -- end of table definition

INSERT INTO staff VALUES                     -- add 12 staff rows (values follow the column order above)
(1, 'Suresh Malhotra', 'Director', 'Delhi', 180000, NULL, '2017-04-01'),  -- The Director has no manager.
(2, 'Priya Kapoor', 'Store Manager', 'Delhi', 95000, 1, '2018-07-10'),  -- Priya reports to Suresh.
(3, 'Manoj Tiwari', 'Store Manager', 'Mumbai', 92000, 1, '2019-02-15'),  -- Manoj reports to Suresh.
(4, 'Kavya Menon', 'Store Manager', 'Bengaluru', 90000, 1, '2019-09-01'),  -- Kavya reports to Suresh.
(5, 'Rohit Bansal', 'Sales Associate', 'Delhi', 42000, 2, '2021-01-11'),  -- Rohit reports to Priya.
(6, 'Simran Kaur', 'Sales Associate', 'Delhi', 38000, 2, '2022-05-20'),  -- Simran reports to Priya.
(7, 'Aditya Patil', 'Sales Associate', 'Mumbai', 42000, 3, '2020-11-03'),  -- Aditya reports to Manoj.
(8, 'Farhan Qureshi', 'Sales Associate', 'Mumbai', 35000, 3, '2023-03-14'),  -- Farhan reports to Manoj.
(9, 'Lakshmi Rao', 'Sales Associate', 'Bengaluru', 45000, 4, '2020-06-22'),  -- Lakshmi reports to Kavya.
(10, 'Nikhil Jain', 'Sales Associate', 'Bengaluru', 38000, 4, '2023-08-08'),  -- Nikhil reports to Kavya.
(11, 'Tanvi Deshmukh', 'Trainee', 'Mumbai', 22000, 7, '2024-07-01'),  -- Tanvi reports to Aditya.
(12, 'Arun Pillai', 'Trainee', 'Bengaluru', 22000, 9, '2024-09-16');  -- Arun reports to Lakshmi.

CREATE TABLE orders (                        -- create the orders table
    order_id      INT PRIMARY KEY,           -- unique id of each order
    staff_id      INT REFERENCES staff(staff_id), -- seller ID, linked to the staff table
    customer_name VARCHAR(50),               -- customer who bought
    order_date    DATE,                      -- date of the order
    category      VARCHAR(20),               -- Grocery / Electronics / Home / Clothing
    amount        NUMERIC(10,2)                     -- order value in INR
);                                           -- end of table definition

INSERT INTO orders VALUES                    -- add 30 orders (January to June 2025)
(1, 5, 'Anjali Mishra', '2025-01-04', 'Grocery', 3200),  -- Rohit sold grocery worth ₹3,200.
(2, 7, 'Harish Chandra', '2025-01-09', 'Electronics', 24500),  -- Aditya sold electronics worth ₹24,500.
(3, 9, 'Deepak Saini', '2025-01-15', 'Home', 8700),  -- Lakshmi sold home worth ₹8,700.
(4, 6, 'Ritu Agarwal', '2025-01-22', 'Clothing', 5400),  -- Simran sold clothing worth ₹5,400.
(5, 8, 'Sameer Khan', '2025-01-28', 'Grocery', 2100),  -- Farhan sold grocery worth ₹2,100.
(6, 10, 'Pallavi Joshi', '2025-02-03', 'Electronics', 31000),  -- Nikhil sold electronics worth ₹31,000.
(7, 5, 'Gaurav Sethi', '2025-02-08', 'Home', 12600),  -- Rohit sold home worth ₹12,600.
(8, 7, 'Anjali Mishra', '2025-02-14', 'Clothing', 6800),  -- Aditya sold clothing worth ₹6,800.
(9, 9, 'Harish Chandra', '2025-02-19', 'Grocery', 2900),  -- Lakshmi sold grocery worth ₹2,900.
(10, 11, 'Deepak Saini', '2025-02-25', 'Electronics', 18900),  -- Tanvi sold electronics worth ₹18,900.
(11, 6, 'Ritu Agarwal', '2025-03-02', 'Grocery', 4100),  -- Simran sold grocery worth ₹4,100.
(12, 12, 'Sameer Khan', '2025-03-02', 'Home', 7300),  -- Arun sold home worth ₹7,300.
(13, 5, 'Pallavi Joshi', '2025-03-04', 'Clothing', 9200),  -- Rohit sold clothing worth ₹9,200.
(14, 8, 'Gaurav Sethi', '2025-03-06', 'Electronics', 27800),  -- Farhan sold electronics worth ₹27,800.
(15, 9, 'Anjali Mishra', '2025-03-18', 'Home', 5600),  -- Lakshmi sold home worth ₹5,600.
(16, 10, 'Harish Chandra', '2025-03-27', 'Clothing', 4800),  -- Nikhil sold clothing worth ₹4,800.
(17, 7, 'Deepak Saini', '2025-04-05', 'Grocery', 3600),  -- Aditya sold grocery worth ₹3,600.
(18, 5, 'Ritu Agarwal', '2025-04-11', 'Electronics', 22400),  -- Rohit sold electronics worth ₹22,400.
(19, 11, 'Sameer Khan', '2025-04-17', 'Clothing', 7900),  -- Tanvi sold clothing worth ₹7,900.
(20, 9, 'Pallavi Joshi', '2025-04-23', 'Grocery', 3300),  -- Lakshmi sold grocery worth ₹3,300.
(21, 6, 'Gaurav Sethi', '2025-04-29', 'Home', 10200),  -- Simran sold home worth ₹10,200.
(22, 12, 'Anjali Mishra', '2025-05-06', 'Electronics', 26700),  -- Arun sold electronics worth ₹26,700.
(23, 7, 'Harish Chandra', '2025-05-12', 'Home', 9400),  -- Aditya sold home worth ₹9,400.
(24, 10, 'Deepak Saini', '2025-05-19', 'Clothing', 6100),  -- Nikhil sold clothing worth ₹6,100.
(25, 8, 'Ritu Agarwal', '2025-05-26', 'Grocery', 2700),  -- Farhan sold grocery worth ₹2,700.
(26, 5, 'Sameer Khan', '2025-06-02', 'Electronics', 29500),  -- Rohit sold electronics worth ₹29,500.
(27, 9, 'Pallavi Joshi', '2025-06-09', 'Home', 11800),  -- Lakshmi sold home worth ₹11,800.
(28, 6, 'Gaurav Sethi', '2025-06-15', 'Clothing', 8300),  -- Simran sold clothing worth ₹8,300.
(29, 7, 'Anjali Mishra', '2025-06-21', 'Grocery', 4500),  -- Aditya sold grocery worth ₹4,500.
(30, 10, 'Harish Chandra', '2025-06-28', 'Electronics', 19800);  -- Nikhil sold electronics worth ₹19,800.

SELECT * FROM staff;                         -- quick check: 12 rows
SELECT * FROM orders;                        -- quick check: 30 rows

-- 1. Sales Associates by salary
WITH associates AS (                          -- A CTE names a result for this query only.
    SELECT staff_name, city, salary FROM staff -- Take these three details from staff.
    WHERE role = 'Sales Associate'            -- Keep only Sales Associates.
) SELECT staff_name, city, salary             -- Show the details from the CTE.
FROM associates                               -- Read the filtered list.
ORDER BY salary DESC;                         -- Highest salary first.

-- 2. Sellers above ₹50,000
WITH staff_sales AS (                         -- First calculate each seller's totals.
    SELECT staff_id, SUM(amount) AS total_sales, -- Add the amounts for each seller.
           COUNT(*) AS total_orders           -- Count one row per order.
    FROM orders GROUP BY staff_id             -- Make one result row per seller.
) SELECT s.staff_name, ss.total_sales, ss.total_orders -- Show name, sales and order count.
FROM staff_sales AS ss                        -- Use ss as the short name for the totals.
JOIN staff AS s ON s.staff_id = ss.staff_id   -- Match seller IDs to find names.
WHERE ss.total_sales > 50000                  -- Filter after calculating totals.
ORDER BY ss.total_sales DESC;                 -- Highest total first.

-- 3. Staff earning above the company average
WITH avg_sal AS (                             -- Find one average for the whole company.
    SELECT AVG(salary) AS company_avg FROM staff -- Average all staff salaries.
) SELECT s.staff_name, s.role, s.salary, a.company_avg -- Show salary beside the company average.
FROM staff AS s                               -- Start with each staff member.
CROSS JOIN avg_sal AS a                       -- Attach the single average to every person.
WHERE s.salary > a.company_avg                -- Keep salaries above ₹61,750.
ORDER BY s.salary DESC;                       -- Highest salary first.

-- 4. Each category's share of company sales
WITH category_sales AS (                      -- First find the category totals.
    SELECT category, SUM(amount) AS total     -- Add sales within each category.
    FROM orders GROUP BY category             -- Produce one row per category.
), grand_total AS (                           -- A comma starts the next CTE.
    SELECT SUM(total) AS overall_sales FROM category_sales -- Add category totals to get company sales.
) SELECT c.category, g.overall_sales, c.total AS category_total, -- Show the category and both totals.
         ROUND(100.0 * c.total / NULLIF(g.overall_sales, 0), 2) AS share_pct -- Part ÷ whole × 100, rounded to 2 places.
FROM category_sales AS c                      -- Read the category totals.
CROSS JOIN grand_total AS g                   -- Give each category the same company total.
ORDER BY c.total DESC;                        -- Largest share first.
-- NULLIF(total, 0) gives NULL when the total is zero, so division by zero is avoided.

-- 5. Month with the highest sales
WITH monthly_sales AS (                       -- First calculate monthly totals.
    SELECT DATE_TRUNC('month', order_date)::date AS month_start, -- Use the month's first date as its label.
           SUM(amount) AS total_sales         -- Add all sales in that month.
    FROM orders GROUP BY month_start          -- Keep a separate row for each month and year.
), best_month AS (                            -- This CTE uses the first CTE's result.
    SELECT MAX(total_sales) AS highest_sales FROM monthly_sales -- Pick the largest monthly total.
) SELECT TO_CHAR(m.month_start, 'FMMonth YYYY') AS month, -- Display June 2025 without extra spaces.
         m.total_sales                        -- Show that month's sales.
FROM monthly_sales AS m                       -- Check each month.
JOIN best_month AS b ON m.total_sales = b.highest_sales -- Keep all months tied for first.
ORDER BY m.month_start;                       -- If months tie, show the earlier one first.

-- 6. Number each customer's orders
SELECT order_id, customer_name, order_date, amount, -- Keep one row per order.
       ROW_NUMBER() OVER (                    -- Give each order a running number.
           PARTITION BY customer_name         -- Start again at 1 for each customer.
           ORDER BY order_date, order_id      -- Oldest first. For the same date, smaller ID first.
       ) AS order_no                          -- Call the new number order_no.
FROM orders                                   -- Number all orders.
ORDER BY customer_name, order_date, order_id; -- Display each customer's orders together.

-- 7. Compare salary ranks
SELECT staff_name, salary,                    -- Show each person and salary.
       RANK() OVER (ORDER BY salary DESC) AS salary_rank, -- Two people at rank 6 means the next rank is 8.
       DENSE_RANK() OVER (ORDER BY salary DESC) AS dense_rank_no -- Two people at rank 6 means the next rank is 7.
FROM staff                                    -- Rank everyone together.
ORDER BY salary DESC, staff_id;               -- Among equal salaries, display smaller ID first.

-- 8. Top two salary levels in each city
WITH ranked_staff AS (                        -- Calculate the ranks before filtering.
    SELECT city, staff_name, salary,          -- Keep city, name and salary.
           DENSE_RANK() OVER (                -- Equal salaries get the same rank.
               PARTITION BY city              -- Start the ranking again in each city.
               ORDER BY salary DESC           -- Highest salary gets rank 1.
           ) AS city_rank                     -- Name the rank within the city.
    FROM staff                                -- Include everyone when ranking.
) SELECT city, staff_name, salary, city_rank  -- Show each selected person and rank.
FROM ranked_staff                             -- Read the calculated ranks.
WHERE city_rank <= 2                          -- Keep ranks 1 and 2, including ties.
ORDER BY city, city_rank, staff_name;         -- Show each city's top earners together.

-- 10. Running sales total for the company
SELECT o.*,                                   -- o.* means all columns of this order.
       SUM(amount) OVER (                     -- Add amounts while keeping each order visible.
           ORDER BY order_date, order_id      -- Take orders by date, then ID.
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW -- Start at the first order. Stop at this order.
       ) AS running_total                     -- Show the total reached at this row.
FROM orders AS o                              -- Read every order.
ORDER BY order_date, order_id;                -- Display orders in the same sequence.
-- First order ₹3,200. Next order ₹24,500. Second running total ₹27,700.

-- 11. Running sales total for each seller
SELECT o.*, s.staff_name,                     -- Show each order and the seller's name.
       SUM(o.amount) OVER (                   -- Add amounts row by row.
           PARTITION BY o.staff_id            -- Each seller gets a separate running total.
           ORDER BY o.order_date, o.order_id  -- Process that seller's oldest order first.
           ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW -- From this seller's first order up to this one.
       ) AS staff_running_total               -- Show how much this seller has sold so far.
FROM orders AS o                              -- Start with individual orders.
JOIN staff AS s ON s.staff_id = o.staff_id    -- Match each order to its seller.
ORDER BY s.staff_name, o.order_date, o.order_id; -- Display each seller's orders together.

-- 12. Each order's share of its category
WITH order_totals AS (                        -- Attach a category total to each order.
    SELECT o.*,                               -- Keep all the order details.
           SUM(amount) OVER (PARTITION BY category) AS category_total -- Add the full category's sales on every row.
    FROM orders AS o                          -- Use all orders to calculate totals.
) SELECT order_id, category, amount, category_total, -- Show order value beside category sales.
         ROUND(100.0 * amount / NULLIF(category_total, 0), 2) AS pct_share -- Order ÷ category total × 100.
FROM order_totals                             -- Use the total calculated above.
ORDER BY category, pct_share DESC, order_id;  -- Within each category, biggest share first.
