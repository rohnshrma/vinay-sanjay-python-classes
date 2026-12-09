-- Drop old tables if they already exist, so the script can be re-run any time
DROP TABLE IF EXISTS sales, employees CASCADE;

-- Create employees table
CREATE TABLE employees (
    emp_id      INT PRIMARY KEY,          -- unique id of each employee
    emp_name    VARCHAR(50) NOT NULL,     -- employee name
    department  VARCHAR(30),              -- Management / Sales / Tech / HR
    city        VARCHAR(30),              -- office city
    salary      NUMERIC(10,2),            -- monthly salary in INR
    manager_id  INT REFERENCES employees(emp_id), -- emp_id of the boss (NULL for CEO)
    join_date   DATE                      -- date of joining
);

-- Insert 12 employees (manager_id builds the reporting tree)
INSERT INTO employees VALUES
(1,  'Rajesh Khanna', 'Management', 'Gurugram',  250000, NULL, '2018-04-01'), -- CEO
(2,  'Neha Sharma',   'Sales',      'Delhi',     120000, 1,    '2019-06-15'), -- Sales Head
(3,  'Amit Verma',    'Tech',       'Bengaluru', 150000, 1,    '2019-01-10'), -- Tech Head
(4,  'Pooja Iyer',    'Sales',      'Mumbai',     65000, 2,    '2021-03-12'),
(5,  'Rahul Gupta',   'Sales',      'Delhi',      58000, 2,    '2022-07-01'),
(6,  'Sneha Reddy',   'Tech',       'Hyderabad',  95000, 3,    '2018-11-20'), -- joined before their manager (used in Q5)
(7,  'Karan Mehta',   'Tech',       'Bengaluru',  88000, 3,    '2021-11-05'),
(8,  'Divya Nair',    'Tech',       'Pune',       60000, 6,    '2023-02-14'),
(9,  'Arjun Singh',   'HR',         'Gurugram',   70000, 1,    '2020-05-18'), -- HR Head
(10, 'Meera Joshi',   'HR',         'Noida',      45000, 9,    '2023-08-01'),
(11, 'Vikas Yadav',   'Sales',      'Mumbai',     52000, 4,    '2024-01-10'),
(12, 'Ananya Das',    'Tech',       'Pune',       55000, 6,    '2024-04-22');

-- Create sales table
CREATE TABLE sales (
    sale_id    INT PRIMARY KEY,                    -- unique id of each sale
    emp_id     INT REFERENCES employees(emp_id),   -- who made the sale
    sale_date  DATE,                               -- date of sale
    region     VARCHAR(20),                        -- North / West
    amount     NUMERIC(10,2)                       -- sale value in INR
);

-- Insert 16 sales (Jan to Apr 2025, 4 sales people)
INSERT INTO sales VALUES
(1,  2,  '2025-01-05', 'North', 45000),
(2,  4,  '2025-01-12', 'West',  32000),
(3,  5,  '2025-01-20', 'North', 28000),
(4,  11, '2025-01-25', 'West',  15000),
(5,  2,  '2025-02-03', 'North', 52000),
(6,  4,  '2025-02-10', 'West',  41000),
(7,  5,  '2025-02-18', 'North', 19000),
(8,  11, '2025-02-22', 'West',  22000),
(9,  2,  '2025-03-04', 'North', 38000),
(10, 4,  '2025-03-11', 'West',  47000),
(11, 5,  '2025-03-19', 'North', 33000),
(12, 11, '2025-03-27', 'West',  26000),
(13, 2,  '2025-04-02', 'North', 61000),
(14, 4,  '2025-04-09', 'West',  29000),
(15, 5,  '2025-04-15', 'North', 24000),
(16, 11, '2025-04-28', 'West',  31000);

-- Quick check
SELECT * FROM employees;
SELECT * FROM sales;



-- =====================================================================
-- CONCEPT: What is a CTE?
-- CTE = Common Table Expression = a TEMPORARY, NAMED result set.
-- It lives only for ONE query, then it is gone (not saved like a table/view).
-- Think of it as a rough notebook page: do a small calculation, give it a name,
-- then use that name in the main query like a normal table.
-- Why use it? 1) easy to read (step by step)  2) reuse in same query  3) recursion
-- =====================================================================

-- SYNTAX
-- with cte_name as ( -- give a name to the temporary result
-- select ...         -- any normal select query
-- )
-- select *           -- main query starts here
-- from cte_name;     -- use the CTE like a normal table

-- RULE: the main SELECT must come right after the CTE. A CTE alone cannot run.



-- =====================================================================
-- Q1: find average salary of each department
-- =====================================================================
with dept_avg as (                      -- start CTE, name it dept_avg
select department,                      -- pick department column
	round(avg(salary) , 0) as avg_sal   -- average salary, rounded to 0 decimals, named avg_sal
	from employees                      -- take data from employees table
	group by department                 -- one row per department (avg is calculated per group)
)                                       -- CTE ends here
select *                                -- main query: show all columns of the CTE
from dept_avg                           -- read from CTE as if it is a table
order by avg_sal desc;                  -- highest average salary on top


-- =====================================================================
-- Q2: show employees who earn more than their department's average
-- (classic interview question)
-- Idea: step 1 -> find avg per department (CTE)
--       step 2 -> join each employee with their department's avg and compare
-- =====================================================================

with dept_avg as (                      -- step 1: same CTE as above
select department,                      -- department name
	round(avg(salary) , 0) as avg_sal   -- department average (rounded)
	from employees                      -- from employees table
	group by department                 -- one row per department
)
select                                  -- step 2: main query
	e.emp_name,                         -- employee name (e = alias of employees)
	e.department,                       -- employee's department
	e.salary,                           -- employee's salary
	round(d.avg_sal) as dept_avg        -- department average for comparison (d = alias of CTE)
from employees e                        -- real table, short name e
join dept_avg d                         -- join with CTE, short name d
	on e.department = d.department      -- match each employee to their own department's avg
where e.salary > d.avg_sal              -- keep only those earning more than the average
order by e.department;                  -- sort output by department

-- NOTE: the CTE rounds the average first, so we compare with the rounded value.
--       Remove round() inside the CTE if you want the exact average comparison.


-- =====================================================================
-- Same Q2 using a SUBQUERY (to compare with CTE)
-- Subquery = query inside a query. Works the same, but read "inside-out",
-- so it becomes messy when nested. CTE reads "top-down", like steps.
-- =====================================================================
select e.emp_name, e.department, e.salary,d.avg_sal  -- columns to show
from employees e                                     -- main table
join (                                               -- subquery starts (acts like a temp table)
	select department, avg(salary) as avg_sal        -- avg salary per department
	from employees                                   -- from same employees table
	group by department                              -- one row per department
) d on e.department = d.department                   -- name the subquery d, then join on department
where e.salary > d.avg_sal                           -- keep above-average earners
order by e.department;                               -- sort by department

-- CTE vs Subquery:
--   Readability : CTE better (step by step)
--   Reuse       : CTE can be used many times; subquery must be copy-pasted
--   Recursion   : only CTE (WITH RECURSIVE)
--   Performance : mostly the same in PostgreSQL 12+



-- =====================================================================
-- CONCEPT: MULTIPLE CTEs
-- Write WITH only ONCE, separate CTEs with a COMMA.
--   with cte1 as (...), cte2 as (...) select ...
-- No comma after the last CTE.
-- =====================================================================

-- Q3: show each sales person's total sales along with the company's total sales and their % share
with emp_sales as (                         -- CTE 1: total sales per employee
	select
		emp_id,                             -- employee id
		sum(amount) as total_sales          -- add all sale amounts of that employee
	from sales                              -- from sales table
	group by emp_id                         -- one row per employee
),                                          -- comma = another CTE is coming (no WITH again)
company_total as (                          -- CTE 2: total sales of the whole company
	select
		sum(amount) as grand_total          -- sum of all sales (gives just 1 row)
	from sales                              -- from sales table
)                                           -- last CTE: no comma here
select                                      -- main query
	e.emp_name,                             -- name comes from employees table
	es.total_sales,                         -- from CTE 1
	ct.grand_total,                         -- from CTE 2
	round(es.total_sales * 100.0 / ct.grand_total, 2) as pct_share  -- % share = part / total * 100
	                                        -- 100.0 (decimal) avoids integer division
from emp_sales es                           -- start from CTE 1 (alias es)
join employees e on e.emp_id = es.emp_id    -- join to get employee names
cross join company_total ct                 -- CTE 2 has only 1 row, so attach it to every row
order by pct_share desc;                    -- biggest contributor on top


-- =====================================================================
-- CONCEPT: CHAINING CTEs
-- A later CTE can use an earlier CTE (build in layers).
-- Here max_month reads from monthly, and the main query uses monthly AGAIN (reuse).
-- =====================================================================

-- Q4: find the month with the highest total sales

with monthly as (                                       -- layer 1: total sales per month
	select DATE_TRUNC('month',sale_date)::DATE as month, -- cut every date to 1st of its month (e.g. 2025-01-20 -> 2025-01-01)
	                                                     -- ::DATE converts the result from timestamp to date
	sum(amount) as month_sales                          -- total sales in that month
	from sales                                          -- from sales table
	group by 1                                          -- group by 1st column in select (month)
),
max_month as (                                          -- layer 2: uses layer 1
	select
		max(month_sales) as best                        -- highest monthly total
		from monthly                                    -- reading from CTE monthly (chaining)
)
select m.month, m.month_sales                           -- final answer: month and its sales
from monthly m                                          -- CTE monthly used again (reuse)
join max_month mx on m.month_sales = mx.best;           -- keep only the month whose sales = best
                                                        -- (if two months tie, both will show)





-- Top 2 highest paid employees in each department

WITH ranked as (
	select 
		emp_name,
		department,
		salary,
		dense_rank() over (
			partition by department
			order by salary desc
		) as rnk
	from employees
) 
select * 
from ranked 
where rnk <= 2
order by department, rnk;




-- Month-on-month (MoM) sales growth


with monthly as (
	select 
		date_trunc('month', sale_date)::DATE as month,
		sum(amount) as month_sales
	from sales
	group by 1
	),
with_prev as (
	select 
		month,
		month_sales,
		lag(month_sales) over (order by month) as prev_sales
	from monthly
)
select 
	month,
	month_sales,
	prev_sales,
	round((month_sales - prev_sales) * 100.0 / prev_sales , 2) as growth_pct
from with_prev
order by month;




-- Remove duplicates using CTE (bonus)

with dup_check as (
	select 
		* , 
		row_number() over (
			partition by department, city
			order by emp_id
		) as rn
	from employees
) 
select emp_id , emp_name, department, city
from dup_check
where rn > 1;


-- recusrive cte
WITH RECURSIVE cte_name AS (
    SELECT ...                -- 1. ANCHOR: the starting row(s), runs only once
    UNION ALL                 -- 2. joins anchor + recursive results
    SELECT ... FROM cte_name  -- 3. RECURSIVE part: uses previous result
    WHERE <stop condition>    --    stops when no new rows come
)
SELECT * FROM cte_name;



-- print numbers 1-10;

with recursive numbers as (
	select 1 as n
	union all
	select n + 1
	from numbers 
	where n < 10
)
select * from numbers;




with recursive dates as (
select DATE '2026-12-1' as dt
union all
select (dt + interval '1 day')::DATE
from dates
where dt < DATE '2026-12-10'
)
select dt,
to_char(dt , 'Day') as day_name
from dates;


-- find all people under one manager (emp_id=2)

with recursive team as (
	select emp_id , emp_name,manager_id
	from employees
	where manager_id = 2
	union all
	select e.emp_id,e.emp_name , e.manager_id
	from employees e 
	join team t on e.manager_id = t.emp_id
)
select * from team;