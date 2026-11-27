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



-- CTE syntax reminder (from last class) - commented out, as it is only a template
-- with cte_name as (     -- note: round brackets ( ), not curly { }
-- select ...
-- )
-- select * from cte_name;



-- =====================================================================
-- CONCEPT: What is a WINDOW FUNCTION?
-- A window function does a calculation across a set of rows (the "window")
-- BUT it does NOT collapse rows like GROUP BY. Every row stays, and a new
-- column is added with the result.
--
-- SYNTAX:
--   function_name() OVER (
--       PARTITION BY col   -- optional: split rows into groups (like GROUP BY, but rows stay)
--       ORDER BY col       -- optional: order of rows inside each group
--       ROWS BETWEEN ...   -- optional: frame (exactly which rows to look at)
--   )
--
-- OVER() is what makes a normal function a window function.
-- Empty OVER () = the whole table is one window.
-- =====================================================================



-- =====================================================================
-- RANK and DENSE_RANK
-- =====================================================================

-- add 3 more employees with SAME salaries as existing ones (to create ties for ranking)
INSERT INTO employees VALUES
(13,  'Aman Pathak',    'Sales',      'Mumbai',     65000, 2,    '2021-03-12'),  -- same salary as Pooja (65000)
(14,  'Saroj Gupta',   'Sales',      'Delhi',      58000, 2,    '2022-07-01'),   -- same salary as Rahul (58000)
(15, 'Vikas Khanna',   'Sales',      'Mumbai',     52000, 4,    '2024-01-10');   -- same salary as Vikas Yadav (52000)



-- RANK(): same salary = same rank, and the NEXT rank is SKIPPED (gaps)
-- e.g. 1, 2, 3, 3, 5  (4 is skipped because two people share rank 3)
SELECT
	emp_name,                        -- employee name
	salary,                          -- salary
	rank() over (                    -- rank function, OVER makes it a window function
		order by salary desc         -- highest salary gets rank 1
	) as employee_rank               -- name of the new column
from employees;                      -- all employees (no rows are removed)




-- DENSE_RANK(): same salary = same rank, but NO gaps
-- e.g. 1, 2, 3, 3, 4
SELECT
	emp_name,                        -- employee name
	salary,                          -- salary
	dense_rank() over (              -- dense rank = ranking without gaps
		order by salary desc         -- highest salary first
	) as employee_dense_rank         -- new column
from employees;






-- RANK vs DENSE_RANK side by side (see the difference at tied salaries)
SELECT
	emp_name,                        -- employee name
	salary,                          -- salary
	rank() over (                    -- with gaps
		order by salary desc
	) as employee_rank,              -- comma: one more window column coming

	dense_rank() over (              -- without gaps
		order by salary desc
	) as employee_dense_rank
from employees;

-- Use RANK       -> competitions (two people at 1st place, next is 3rd)
-- Use DENSE_RANK -> "Nth highest salary" questions (no number is skipped)




-- =====================================================================
-- GROUP BY vs PARTITION BY (most important concept)
-- GROUP BY     -> collapses rows: 1 row per group (you lose employee details)
-- PARTITION BY -> keeps every row, adds the group result next to each row
-- =====================================================================

-- GROUP BY: one row per department only
select
	department,                              -- department name
	Round(avg(salary) ,0) as average_salary  -- average salary of that department
from employees
group by department;                         -- 5 rows only (Management, Sales, Tech, HR...)



-- PARTITION BY: all 15 employees, each with their department's average
select
	emp_name,                                -- employee name (not possible with GROUP BY)
	department,                              -- department
	salary,                                  -- own salary
	avg(salary) over (                       -- average as a window function
		partition by department              -- calculate separately for each department
	) as department_avg_salary               -- same value repeated for everyone in that department
from employees;



-- =====================================================================
-- ROW_NUMBER()
-- Gives a UNIQUE number 1, 2, 3... to every row. Even ties get different numbers.
-- Use: removing duplicates, picking top 1 per group, pagination
-- =====================================================================
-- problem : assign a unique row number to every employee based on their salary, from highest to lowest

select
	emp_id,                          -- employee id
	emp_name,                        -- employee name
	department,                      -- department
	salary,                          -- salary
	row_number() over (              -- unique sequence number
		order by salary desc         -- highest salary = 1
	) as row_num                     -- ties (e.g. 65000 x 2) still get 2 different numbers
from employees;

-- RANK vs DENSE_RANK vs ROW_NUMBER for salaries 100, 90, 90, 80:
--   ROW_NUMBER : 1, 2, 3, 4
--   RANK       : 1, 2, 2, 4
--   DENSE_RANK : 1, 2, 2, 3


-- =====================================================================
-- NTILE(n)
-- Divides rows into n (almost) equal groups / buckets: 1, 2, ... n
-- If rows don't divide equally, the first groups get 1 extra row.
-- Use: customer segmentation (top 25%, bottom 25% etc.)
-- =====================================================================

-- problem : divide employees into 4 salary groups

select

	emp_name,                        -- employee name
	salary,                          -- salary
	ntile(4) over (                  -- 4 groups (15 employees -> 4, 4, 4, 3)
		order by salary desc         -- group 1 = highest paid quarter
	) as salary_group                -- group number 1 to 4
from employees;


-- =====================================================================
-- LAG() and LEAD()
-- LAG(col)  -> value from the PREVIOUS row
-- LEAD(col) -> value from the NEXT row
-- First row has no previous row, so LAG gives NULL (last row: LEAD gives NULL).
-- Use: month-on-month comparison, growth %, difference from last value
-- Extra: lag(col, 2) = 2 rows back; lag(col, 1, 0) = use 0 instead of NULL
-- =====================================================================

-- lag()
-- display each employee's current salary and the previous
-- employee's salary when employees are ordered by joining date



select

	emp_name,                        -- employee name
	join_date,                       -- joining date
	salary,                          -- current employee's salary
	lag(salary) over (               -- take salary from the previous row
		order by join_date           -- "previous" = person who joined just before
	) as previous_salary             -- first joiner (CEO) gets NULL
from employees;


-- lead()
-- display the next employee's salary based on joining date.

select

	emp_name,                        -- employee name
	join_date,                       -- joining date
	salary,                          -- current salary
	lead(salary) over (              -- take salary from the next row
		order by join_date           -- "next" = person who joined just after
	) as next_salary                 -- last joiner gets NULL
from employees;


-- =====================================================================
-- RUNNING TOTAL using SUM() OVER (ORDER BY ...)
-- With ORDER BY inside OVER, SUM adds from the first row up to the CURRENT row.
-- (default frame = RANGE BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
-- =====================================================================
-- calculate the cumulative sales amount for each employee

select
	emp_id,                          -- sales person
	sale_date,                       -- date of sale
	amount,                          -- amount of this sale
	sum(amount) over(                -- sum as window function
		partition by emp_id          -- restart the total for each employee
		order by sale_date           -- add sales in date order
	) as running_total               -- total till this date
from sales;



-- =====================================================================
-- FIRST_VALUE() and LAST_VALUE()
-- FIRST_VALUE -> first row's value in the window
-- LAST_VALUE  -> last row's value in the window
-- =====================================================================

-- first_value()

-- display every employee along with the highest salary in their department

select
	emp_name,                        -- employee name
	department,                      -- department
	salary,                          -- own salary
	first_value(salary) over (       -- value from the first row of the window
		partition by department      -- one window per department
		order by salary desc         -- highest salary comes first, so first value = highest
	) as highest_salary
from employees;


-- last_value()

-- display every employee along with the lowest salary in their department

select
	emp_name,                        -- employee name
	department,                      -- department
	salary,                          -- own salary
	last_value(salary) over (        -- value from the last row of the window
		partition by department      -- one window per department
		order by salary desc         -- lowest salary comes last

		rows between                 -- FRAME: which rows to look at
		unbounded preceding          -- from the first row of the department
		and unbounded following      -- till the last row of the department
	) as lowest_salary
from employees;

-- WHY the frame? Default frame stops at the CURRENT row, so without it
-- last_value() just returns the current row's own salary. (Common interview trap!)


-- =====================================================================
-- Aggregates as window functions: COUNT / MIN / MAX OVER
-- Any aggregate (SUM, AVG, COUNT, MIN, MAX) + OVER() = window function
-- =====================================================================

-- count() over()
-- display every employee along with the total number of employees in their department


select
	emp_name,                        -- employee name
	department,                      -- department
	count(*) over (                  -- count rows...
		partition by department      -- ...in each department
	) as total_employees             -- department headcount on every row
from employees;

-- display every employee's salary along with the minimum and maximum in their department

select
	emp_name,                        -- employee name
	department,                      -- department
	salary,                          -- own salary
	min(salary) over (               -- lowest salary...
		partition by department      -- ...in the department
	) as min_salary,

	max(salary) over (               -- highest salary...
		partition by department      -- ...in the department
	) as max_salary
from employees;


-- =====================================================================
-- RULE: window functions can't be used in WHERE (WHERE runs before them).
-- To filter on them, put the query in a CTE and filter outside:
-- =====================================================================

-- top 2 highest paid employees in each department
with ranked as (                             -- CTE to calculate rank first
	select
		emp_name,
		department,
		salary,
		dense_rank() over (
			partition by department          -- rank restarts in each department
			order by salary desc             -- highest = 1
		) as rnk
	from employees
)
select *
from ranked
where rnk <= 2;                              -- now filtering on rank works





-- SUMMARY
-- Function			What it does								Example use
-- ROW_NUMBER		Unique row numbering						Duplicate removal
-- RANK				Ranking with gaps							Competition ranking
-- DENSE_RANK		Ranking without gaps						Salary ranking
-- NTILE			Divides rows into groups					Customer segmentation
-- LAG				Previous row value							Previous month's sales
-- LEAD				Next row value								Future sales comparison
-- FIRST_VALUE		First value									Highest salary
-- LAST_VALUE		Last value									Lowest salary
-- NTH_VALUE		Nth value									Third-highest salary
-- SUM OVER			Window sum									Running revenue
-- AVG OVER			Window average								Department average
-- COUNT OVER		Window count								Department headcount
-- MIN OVER			Minimum value								Lowest department salary
-- MAX OVER			Maximum value								Highest department salary
