-- Kirana Junction dataset (PostgreSQL)
DROP TABLE IF EXISTS orders, staff CASCADE;  -- delete old tables if present, so the script can be re-run; CASCADE also removes linked constraints

CREATE TABLE staff (                         -- create the staff table
    staff_id    INT PRIMARY KEY,             -- unique id of each person (no duplicates, no NULL)
    staff_name  VARCHAR(50) NOT NULL,        -- name, cannot be empty
    role        VARCHAR(30),                 -- Director / Store Manager / Sales Associate / Trainee
    city        VARCHAR(30),                 -- store city
    salary      NUMERIC(10,2),                      -- monthly salary in INR
    manager_id  INT REFERENCES staff(staff_id),     -- NULL for the Director
    join_date   DATE                         -- date of joining
);                                           -- end of table definition

INSERT INTO staff VALUES                     -- add 12 staff rows (values follow the column order above)
(1, 'Suresh Malhotra', 'Director', 'Delhi', 180000, NULL, '2017-04-01'),
(2, 'Priya Kapoor', 'Store Manager', 'Delhi', 95000, 1, '2018-07-10'),
(3, 'Manoj Tiwari', 'Store Manager', 'Mumbai', 92000, 1, '2019-02-15'),
(4, 'Kavya Menon', 'Store Manager', 'Bengaluru', 90000, 1, '2019-09-01'),
(5, 'Rohit Bansal', 'Sales Associate', 'Delhi', 42000, 2, '2021-01-11'),
(6, 'Simran Kaur', 'Sales Associate', 'Delhi', 38000, 2, '2022-05-20'),
(7, 'Aditya Patil', 'Sales Associate', 'Mumbai', 42000, 3, '2020-11-03'),
(8, 'Farhan Qureshi', 'Sales Associate', 'Mumbai', 35000, 3, '2023-03-14'),
(9, 'Lakshmi Rao', 'Sales Associate', 'Bengaluru', 45000, 4, '2020-06-22'),
(10, 'Nikhil Jain', 'Sales Associate', 'Bengaluru', 38000, 4, '2023-08-08'),
(11, 'Tanvi Deshmukh', 'Trainee', 'Mumbai', 22000, 7, '2024-07-01'),
(12, 'Arun Pillai', 'Trainee', 'Bengaluru', 22000, 9, '2024-09-16');

CREATE TABLE orders (                        -- create the orders table
    order_id      INT PRIMARY KEY,           -- unique id of each order
    staff_id      INT REFERENCES staff(staff_id), -- who made the sale (must exist in staff)
    customer_name VARCHAR(50),               -- customer who bought
    order_date    DATE,                      -- date of the order
    category      VARCHAR(20),               -- Grocery / Electronics / Home / Clothing
    amount        NUMERIC(10,2)                     -- order value in INR
);                                           -- end of table definition

INSERT INTO orders VALUES                    -- add 30 orders (January to June 2025)
(1, 5, 'Anjali Mishra', '2025-01-04', 'Grocery', 3200),
(2, 7, 'Harish Chandra', '2025-01-09', 'Electronics', 24500),
(3, 9, 'Deepak Saini', '2025-01-15', 'Home', 8700),
(4, 6, 'Ritu Agarwal', '2025-01-22', 'Clothing', 5400),
(5, 8, 'Sameer Khan', '2025-01-28', 'Grocery', 2100),
(6, 10, 'Pallavi Joshi', '2025-02-03', 'Electronics', 31000),
(7, 5, 'Gaurav Sethi', '2025-02-08', 'Home', 12600),
(8, 7, 'Anjali Mishra', '2025-02-14', 'Clothing', 6800),
(9, 9, 'Harish Chandra', '2025-02-19', 'Grocery', 2900),
(10, 11, 'Deepak Saini', '2025-02-25', 'Electronics', 18900),
(11, 6, 'Ritu Agarwal', '2025-03-02', 'Grocery', 4100),
(12, 12, 'Sameer Khan', '2025-03-02', 'Home', 7300),
(13, 5, 'Pallavi Joshi', '2025-03-04', 'Clothing', 9200),
(14, 8, 'Gaurav Sethi', '2025-03-06', 'Electronics', 27800),
(15, 9, 'Anjali Mishra', '2025-03-18', 'Home', 5600),
(16, 10, 'Harish Chandra', '2025-03-27', 'Clothing', 4800),
(17, 7, 'Deepak Saini', '2025-04-05', 'Grocery', 3600),
(18, 5, 'Ritu Agarwal', '2025-04-11', 'Electronics', 22400),
(19, 11, 'Sameer Khan', '2025-04-17', 'Clothing', 7900),
(20, 9, 'Pallavi Joshi', '2025-04-23', 'Grocery', 3300),
(21, 6, 'Gaurav Sethi', '2025-04-29', 'Home', 10200),
(22, 12, 'Anjali Mishra', '2025-05-06', 'Electronics', 26700),
(23, 7, 'Harish Chandra', '2025-05-12', 'Home', 9400),
(24, 10, 'Deepak Saini', '2025-05-19', 'Clothing', 6100),
(25, 8, 'Ritu Agarwal', '2025-05-26', 'Grocery', 2700),
(26, 5, 'Sameer Khan', '2025-06-02', 'Electronics', 29500),
(27, 9, 'Pallavi Joshi', '2025-06-09', 'Home', 11800),
(28, 6, 'Gaurav Sethi', '2025-06-15', 'Clothing', 8300),
(29, 7, 'Anjali Mishra', '2025-06-21', 'Grocery', 4500),
(30, 10, 'Harish Chandra', '2025-06-28', 'Electronics', 19800);

SELECT * FROM staff;                         -- quick check: 12 rows
SELECT * FROM orders;                        -- quick check: 30 rows


-- =====================================================================
-- TASK 1: Sales Associates list
-- Question: show name, city and salary of only the Sales Associates, highest salary first.
--
-- CONCEPT: Simple CTE (Common Table Expression)
-- A CTE is a temporary, named result. It lives only while this one query runs.
-- Syntax: WITH name AS ( query ) SELECT ... FROM name;
-- Expected: 6 rows, Lakshmi Rao (45,000) first and Farhan Qureshi (35,000) last.
-- =====================================================================

WITH associates as (                         -- start a CTE named associates
	select * from staff                         -- take all columns from staff
	where role = 'Sales Associate'              -- keep only the Sales Associates (text match is case-sensitive)
)                                            -- CTE ends here; no semicolon, because the main query must follow
select staff_name, city, salary              -- main query: show only these 3 columns
from associates                              -- read from the CTE like a normal table
order by salary desc;                        -- highest salary first





-- =====================================================================
-- TASK 2: Staff who sold more than 50,000
-- Question: show the name, total sales and number of orders of staff with sales above 50,000.
--
-- CONCEPT: CTE + GROUP BY + JOIN
-- Step 1 (CTE): calculate the totals. Step 2 (main query): get the names and filter.
-- Why WHERE and not HAVING? Inside the CTE the totals are already calculated, so outside
-- it total_sales is a normal column. Without a CTE you would need HAVING SUM(amount) > 50000.
-- Expected: 2 rows, Rohit Bansal (76,900 / 5 orders) and Nikhil Jain (61,700 / 4 orders).
-- =====================================================================
with staff_sales as (                        -- CTE: one row per staff member with their totals
	select                                      -- choose the columns of the CTE
		staff_id,                                  -- whose sales (also used later for the JOIN)
		sum(amount) as total_sales,                -- add up all order amounts of that person
		count(*) as total_orders                   -- count that person's orders
	from orders                                 -- the sales data is in orders
	group by staff_id                           -- make one group (one row) per staff_id
)                                            -- CTE ends
select                                       -- main query
	s.staff_name,                               -- name comes from the staff table
	ss.total_sales,                             -- total comes from the CTE
	ss.total_orders                             -- order count comes from the CTE
from staff_sales as ss                       -- read the CTE, short name ss
join staff as s                              -- join staff to get the name, short name s
	on ss.staff_id = s.staff_id                 -- match rows having the same staff_id
where ss.total_sales > 50000                 -- keep only totals above 50,000
order by ss.total_sales desc;                -- biggest seller first

-- =====================================================================
-- TASK 3: Earning more than the company average
-- Question: show staff whose salary is above the average, with the average next to each row.
--
-- CONCEPT: One-row CTE + CROSS JOIN
-- WHERE salary > AVG(salary) gives an error, as aggregates are not allowed in WHERE.
-- So we calculate the average first in a CTE, then compare with it.
-- CROSS JOIN joins every row with every row. 12 staff x 1 average = still 12 rows.
-- Expected: 4 rows (the Director and 3 Store Managers), average = 61,750.
-- Tip: ROUND(a.company_avg, 2) will remove the extra zeros in the output.
-- =====================================================================


with avg_sal as (                            -- CTE that holds the company average
     select avg(salary) as company_avg from staff -- AVG over all 12 staff = 1 row, 1 column
)                                            -- CTE ends
select s.staff_name, s.role, s.salary, a.company_avg -- staff details + the average next to each row
from staff s                                 -- main table, short name s
cross join avg_sal a                         -- attach the 1-row average to every staff row (no ON needed)
where s.salary > a.company_avg               -- keep only those above the average (61,750)
order by s.salary desc;                      -- highest salary first


-- =====================================================================
-- TASK 4: Category share of total sales
-- Question: show each category's total and its % share of all sales.
--
-- CONCEPT: Multiple CTEs
-- Write WITH only once and separate the CTEs with a comma.
-- Multiply by 100 BEFORE dividing. Here amount is NUMERIC, so decimals are kept.
-- With INT columns use 100.0, otherwise PostgreSQL cuts off the decimals.
-- Expected: Electronics 58.81, Home 19.23, Clothing 14.22, Grocery 7.74.
-- =====================================================================
WITH cat as (                                -- CTE 1: total sales of each category
	select                                      -- choose the columns of CTE 1
		category,                                  -- category name
		sum(amount) as cat_total                   -- total of that category
	from orders                                 -- from orders
	group by category                           -- one row per category (4 rows)
),                                           -- CTE 1 ends; the comma means one more CTE is coming
grand as (                                   -- CTE 2: grand total (WITH is not written again)
	select                                      -- choose the column of CTE 2
		sum(amount) as grand_total                 -- total of all 30 orders = 3,41,100
	from orders                                 -- from orders; no GROUP BY, so only 1 row
)                                            -- last CTE ends; no comma here
select                                       -- main query
	cat.category,                               -- category name from CTE 1
	cat.cat_total,                              -- category total from CTE 1
	round(                                      -- ROUND(value, 2) keeps 2 decimals
		cat.cat_total * 100 / grand.grand_total    -- % share = part * 100 / whole
	,2) as pct_share                            -- 2 = decimal places; pct_share = name of the new column
from cat                                     -- 4 category rows
cross join grand                             -- attach the 1-row grand total to each category
order by pct_share desc;                     -- biggest share first (an alias is allowed in ORDER BY)


-- =====================================================================
-- TASK 5: Best month of the year
-- Question: show the month with the highest total sales.
--
-- CONCEPT: Chained CTEs (the second CTE reads from the first one)
-- orders -> monthly (6 totals) -> best_month (1 value) -> final answer
-- Why not ORDER BY ... LIMIT 1? If two months tie for the best, LIMIT 1 shows only one.
-- This JOIN shows both.
-- Expected: 1 row, June 2025 with 73,900.
-- Tip: 'Month' pads the name with spaces up to 9 letters. 'FMMonth YYYY' removes the gap.
-- =====================================================================

with monthly as (                            -- CTE 1: total sales of each month
	select                                      -- choose the columns of CTE 1
		date_trunc('month',order_date)::DATE as month, -- any date becomes the 1st of its month; ::DATE removes the time part
		sum(amount) as month_total                 -- total sales of that month
	from orders                                 -- from orders
	group by date_trunc('month',order_date)::DATE -- one row per month (6 rows)
),                                           -- CTE 1 ends; comma = next CTE
best_month as(                               -- CTE 2: the highest monthly total
	select                                      -- choose the column of CTE 2
		max(month_total) as best                   -- the biggest of the 6 totals = 73,900
	from monthly                                -- reads from CTE 1, this is CHAINING
)                                            -- CTE 2 ends
select                                       -- main query
	to_char(m.month, 'Month YYYY') as month,    -- show the date as text, like June 2025
	m.month_total                               -- that month's total
from monthly m                               -- CTE 1 used again, short name m
join best_month b                            -- join the 1-row best value, short name b
	on m.month_total = b.best;                  -- only the month whose total equals the best one matches


-- =====================================================================
-- TASK 6: Number each customer's orders
-- Question: mark each order as the customer's 1st, 2nd, 3rd... order by date.
--
-- CONCEPT: Window function, ROW_NUMBER()
-- GROUP BY collapses rows. A window function keeps every row and adds a new column.
-- PARTITION BY = make groups and restart the numbering in each group.
-- There are 2 ORDER BYs here: the one inside OVER() decides the numbering,
-- and the one at the end decides only how the result is displayed.
-- Expected: 30 rows, Anjali Mishra's orders are numbered 1 to 5.
-- =====================================================================
select                                       -- no CTE needed here, as we are not filtering on the number
	order_id,                                   -- order id
	customer_name,                              -- customer name
	order_date,                                 -- order date
	amount,                                     -- order amount
	row_number() over (                         -- give numbers 1, 2, 3...; OVER makes it a window function
		partition by  customer_name                -- restart from 1 for each customer
		order by order_date, order_id              -- oldest order gets 1; order_id breaks a tie on the same date
	) as order_no                               -- name of the new column
from orders                                  -- all 30 orders stay, no rows are collapsed
order by customer_name, order_date;          -- how the final result is displayed