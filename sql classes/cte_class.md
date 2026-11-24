# SQL Class: CTE (Common Table Expressions), 1 Hour

> **Tool:** PostgreSQL (pgAdmin 4 > Query Tool)
> **Level:** Beginner to Intermediate (students should already know SELECT, JOIN, GROUP BY and basic window functions)

---

## Class Plan (60 min)

| Time      | Topic                                        |
|-----------|----------------------------------------------|
| 0 – 5     | Dataset setup                                |
| 5 – 12    | What is a CTE + syntax                       |
| 12 – 20   | First CTE + CTE vs Subquery                  |
| 20 – 28   | Multiple CTEs + chaining CTEs                |
| 28 – 38   | CTE + Window Functions (real interview Qs)   |
| 38 – 50   | Recursive CTE (numbers, dates, org chart)    |
| 50 – 55   | Common mistakes + rules                      |
| 55 – 60   | Practice questions                           |

---

## 1. Dataset Setup (copy-paste and press F5)

We will use a small Indian company: **employees** (with manager info) and **sales** (monthly sales by sales staff).

```sql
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
```

---

## 2. What is a CTE?

**CTE = Common Table Expression** = a **temporary, named result set** that lives only for **one query**.

- Think of it as a **rough notebook page**: you do a small calculation, give it a name, then use that name in the main query.
- It is **not saved** in the database (unlike a table or a view). Once the query finishes, it is gone.
- Made with the keyword **`WITH`**.

### Why use it?
1. **Readability:** big nested subqueries become step-by-step blocks (top to bottom, like a story).
2. **Reuse:** define once, use many times in the same query.
3. **Recursion:** only a CTE can call itself (hierarchies, series).

### Syntax

```sql
WITH cte_name AS (          -- give a name to the temporary result
    SELECT ...              -- any normal SELECT query
)
SELECT *                    -- main query starts here
FROM cte_name;              -- use the CTE like a normal table
```

> **Rule:** The main query must come **right after** the CTE. A CTE alone cannot run.

---

## 3. Your First CTE

**Q: Find the average salary of each department.**

```sql
WITH dept_avg AS (                          -- CTE named dept_avg
    SELECT department,                      -- pick department
           ROUND(AVG(salary), 0) AS avg_sal -- average salary, rounded to whole number
    FROM employees                          -- from employees table
    GROUP BY department                     -- one row per department
)
SELECT *                                    -- main query: show everything
FROM dept_avg                               -- read from the CTE, not the real table
ORDER BY avg_sal DESC;                      -- highest average first
```

**Q: Show employees who earn MORE than their department's average.** (Classic interview question)

```sql
WITH dept_avg AS (                           -- step 1: avg salary per department
    SELECT department,
           AVG(salary) AS avg_sal
    FROM employees
    GROUP BY department
)
SELECT e.emp_name,                           -- employee name
       e.department,                         -- department
       e.salary,                             -- their salary
       ROUND(d.avg_sal, 0) AS dept_avg       -- department average for comparison
FROM employees e                             -- real table, alias e
JOIN dept_avg d                              -- join with CTE, alias d
     ON e.department = d.department         -- match on department
WHERE e.salary > d.avg_sal                   -- keep only above-average earners
ORDER BY e.department;                       -- sort by department
```

---

## 4. CTE vs Subquery (same result, different style)

**Subquery version:** logic is "inside-out", harder to read.

```sql
SELECT e.emp_name, e.department, e.salary    -- columns we want
FROM employees e                             -- main table
JOIN (                                       -- subquery starts (no name until the end)
    SELECT department, AVG(salary) AS avg_sal
    FROM employees
    GROUP BY department
) d ON e.department = d.department          -- alias given at the end
WHERE e.salary > d.avg_sal;                  -- filter
```

**CTE version:** logic is "top-down", reads like steps (see Section 3).

| Point                 | Subquery                 | CTE                              |
|-----------------------|--------------------------|----------------------------------|
| Readability           | Gets messy when nested   | Clean, step by step              |
| Reuse in same query   | Must copy-paste again    | Define once, use many times      |
| Recursion             | Not possible             | Possible (`WITH RECURSIVE`)      |
| Performance           | Mostly same              | Mostly same (Postgres 12+ inlines CTEs) |

---

## 5. Multiple CTEs

Separate CTEs with a **comma**. Write `WITH` **only once**.

**Q: Show each sales person's total sales along with the company's total sales and their % share.**

```sql
WITH emp_sales AS (                              -- CTE 1: total per employee
    SELECT emp_id,
           SUM(amount) AS total_sales
    FROM sales
    GROUP BY emp_id
),                                               -- comma = next CTE coming
company_total AS (                               -- CTE 2: total of whole company (no WITH again)
    SELECT SUM(amount) AS grand_total
    FROM sales
)
SELECT e.emp_name,                               -- name from employees table
       es.total_sales,                           -- from CTE 1
       ct.grand_total,                           -- from CTE 2
       ROUND(es.total_sales * 100.0
             / ct.grand_total, 2) AS pct_share   -- percentage share
FROM emp_sales es                                -- CTE 1
JOIN employees e ON e.emp_id = es.emp_id         -- get names
CROSS JOIN company_total ct                      -- CTE 2 has 1 row, so attach it to every row
ORDER BY pct_share DESC;                         -- top contributor first
```

---

## 6. Chaining CTEs (one CTE uses another)

A later CTE can read from an earlier CTE. This is like building in **layers**.

**Q: Find the month with the highest total sales.**

```sql
WITH monthly AS (                                       -- layer 1: total per month
    SELECT DATE_TRUNC('month', sale_date)::DATE AS month, -- cut date to 1st of month
           SUM(amount) AS month_sales                  -- total sales in that month
    FROM sales
    GROUP BY 1                                         -- group by 1st column (month)
),
max_month AS (                                          -- layer 2: reads from layer 1
    SELECT MAX(month_sales) AS best                     -- highest monthly total
    FROM monthly                                        -- using CTE monthly
)
SELECT m.month, m.month_sales                           -- final answer
FROM monthly m                                          -- CTE 1 used again (reuse!)
JOIN max_month mx ON m.month_sales = mx.best;           -- keep only the best month
```

> Notice `monthly` is used **twice**. With a subquery you would write it twice.

---

## 7. CTE + Window Functions (most asked in interviews)

Window functions **cannot be used in WHERE**. So we calculate them inside a CTE, then filter outside.

### 7a. Top 2 highest paid employees in each department

```sql
WITH ranked AS (                                   -- CTE to calculate rank
    SELECT emp_name,
           department,
           salary,
           DENSE_RANK() OVER (                     -- rank without gaps
               PARTITION BY department             -- restart ranking for each department
               ORDER BY salary DESC                -- highest salary = rank 1
           ) AS rnk
    FROM employees
)
SELECT *                                           -- show all columns of CTE
FROM ranked
WHERE rnk <= 2                                     -- now we CAN filter on rank
ORDER BY department, rnk;                          -- neat output
```

### 7b. Month-on-month (MoM) sales growth

```sql
WITH monthly AS (                                         -- step 1: monthly total
    SELECT DATE_TRUNC('month', sale_date)::DATE AS month,
           SUM(amount) AS month_sales
    FROM sales
    GROUP BY 1
),
with_prev AS (                                            -- step 2: bring previous month's value
    SELECT month,
           month_sales,
           LAG(month_sales) OVER (ORDER BY month) AS prev_sales -- value from previous row
    FROM monthly
)
SELECT month,                                             -- step 3: growth %
       month_sales,
       prev_sales,
       ROUND((month_sales - prev_sales) * 100.0
             / prev_sales, 2) AS growth_pct               -- (current - previous) / previous * 100
FROM with_prev
ORDER BY month;                                           -- Jan will show NULL (no previous month)
```

### 7c. Remove duplicates using CTE (bonus)

```sql
WITH dup_check AS (
    SELECT *,
           ROW_NUMBER() OVER (                -- number each row
               PARTITION BY department, city  -- same dept + same city = "duplicate group"
               ORDER BY emp_id                -- first joined gets row number 1
           ) AS rn
    FROM employees
)
SELECT emp_id, emp_name, department, city
FROM dup_check
WHERE rn > 1;                                 -- rows other than 1st in each group = duplicates
```

---

## 8. Recursive CTE

A **recursive CTE calls itself** again and again until a stop condition is met.

### Structure (3 parts)

```sql
WITH RECURSIVE cte_name AS (
    SELECT ...                -- 1. ANCHOR: the starting row(s), runs only once
    UNION ALL                 -- 2. joins anchor + recursive results
    SELECT ... FROM cte_name  -- 3. RECURSIVE part: uses previous result
    WHERE <stop condition>    --    stops when no new rows come
)
SELECT * FROM cte_name;
```

> **Analogy:** Like a staircase. Anchor = first step. Recursive part = "go one step up". Stop condition = "top floor reached".
> **Warning:** No stop condition = infinite loop.

### 8a. Print numbers 1 to 10

```sql
WITH RECURSIVE numbers AS (
    SELECT 1 AS n              -- anchor: start with 1
    UNION ALL                  -- add next rows below
    SELECT n + 1               -- recursive: previous n + 1
    FROM numbers               -- reads its own previous output
    WHERE n < 10               -- stop condition: stop after 10
)
SELECT * FROM numbers;         -- output: 1, 2, 3 ... 10
```

**How it runs:** 1 → 2 → 3 → ... → 10 → (10 < 10 is false) → stop.

### 8b. Generate all dates of a week (useful to fill missing dates in reports)

```sql
WITH RECURSIVE dates AS (
    SELECT DATE '2025-01-01' AS dt          -- anchor: start date
    UNION ALL
    SELECT (dt + INTERVAL '1 day')::DATE    -- recursive: add 1 day each time
    FROM dates
    WHERE dt < DATE '2025-01-07'            -- stop at 7th Jan
)
SELECT dt,
       TO_CHAR(dt, 'Day') AS day_name       -- show weekday name
FROM dates;
```

### 8c. Org chart: who reports to whom (real-world use)

**Q: Show every employee with their level in the company and full reporting path from CEO.**

```sql
WITH RECURSIVE org AS (
    -- ANCHOR: start from the CEO (the one with no manager)
    SELECT emp_id,
           emp_name,
           manager_id,
           1 AS level,                                  -- CEO is level 1
           emp_name::TEXT AS path                       -- path starts with CEO name
    FROM employees
    WHERE manager_id IS NULL                            -- only the CEO

    UNION ALL

    -- RECURSIVE: find people whose manager is already in org
    SELECT e.emp_id,
           e.emp_name,
           e.manager_id,
           o.level + 1,                                 -- one level below their manager
           o.path || ' > ' || e.emp_name                -- add own name to boss's path
    FROM employees e                                    -- real table
    JOIN org o ON e.manager_id = o.emp_id               -- employee's manager is in previous result
)                                                       -- stops automatically when no one is left
SELECT level,
       REPEAT('    ', level - 1) || emp_name AS org_tree, -- indent by level for tree look
       path
FROM org
ORDER BY path;                                          -- keeps team members under their boss
```

**Sample output:**

```
level | org_tree               | path
------+------------------------+-----------------------------------------------
1     | Rajesh Khanna          | Rajesh Khanna
2     |     Amit Verma         | Rajesh Khanna > Amit Verma
3     |         Karan Mehta    | Rajesh Khanna > Amit Verma > Karan Mehta
3     |         Sneha Reddy    | Rajesh Khanna > Amit Verma > Sneha Reddy
4     |             Ananya Das | Rajesh Khanna > Amit Verma > Sneha Reddy > Ananya Das
...
```

### 8d. Find all people under one manager (direct + indirect)

**Q: Who all work under Neha Sharma (emp_id = 2)?**

```sql
WITH RECURSIVE team AS (
    SELECT emp_id, emp_name, manager_id     -- anchor: Neha's direct reports
    FROM employees
    WHERE manager_id = 2

    UNION ALL

    SELECT e.emp_id, e.emp_name, e.manager_id -- recursive: reports of those reports
    FROM employees e
    JOIN team t ON e.manager_id = t.emp_id
)
SELECT * FROM team;                          -- Pooja, Rahul, and Vikas (reports to Pooja)
```

---

## 9. Common Mistakes & Rules

| Mistake / Rule | Explanation |
|----------------|-------------|
| Writing `WITH` twice | Use `WITH` once, separate CTEs with commas. |
| Comma after last CTE | `..., last_cte AS (...) , SELECT` gives a syntax error. Remove the last comma. |
| Using a CTE in a separate query | A CTE works only for the **one statement** just after it. |
| Forgetting `RECURSIVE` | In PostgreSQL, a self-referencing CTE needs `WITH RECURSIVE`. |
| No stop condition | Recursive CTE runs forever (or until error). Always add `WHERE` or a join that ends. |
| `UNION` vs `UNION ALL` | Use `UNION ALL` in recursion (faster); `UNION` removes duplicates. |
| Column count mismatch | Anchor and recursive parts must return the **same number and type** of columns. (That's why we cast `emp_name::TEXT`.) |
| Using CTE name before defining | A CTE can only use CTEs written **above** it. |

### CTE vs View vs Temp Table (quick)

| Feature       | CTE              | View                  | Temp Table            |
|---------------|------------------|-----------------------|-----------------------|
| Lifetime      | One query        | Permanent (saved)     | Till session ends     |
| Stores data?  | No               | No (only the query)   | Yes                   |
| Best for      | Readable logic   | Reusable logic        | Big intermediate data |

---

## 10. Practice Questions (try first, then check answers)

1. Using a CTE, show the **total sales of each region** and keep only regions with total > 2,50,000.
2. Find the **highest paid employee in each city** using CTE + `RANK()`.
3. Using a recursive CTE, print the **table of 7** (7 × 1 to 7 × 10).
4. Find the **sales person with the highest total sales** in each month.
5. Show **employees who joined before their manager** (hint: self-join inside a CTE).

<details>
<summary><b>Answers (click to open)</b></summary>

```sql
-- Q1: region total > 2.5 lakh (answer: North = 3,00,000)
WITH region_sales AS (
    SELECT region, SUM(amount) AS total     -- total per region
    FROM sales
    GROUP BY region
)
SELECT * FROM region_sales
WHERE total > 250000;                       -- filter on aggregated value
```

```sql
-- Q2: highest paid in each city
WITH city_rank AS (
    SELECT emp_name, city, salary,
           RANK() OVER (PARTITION BY city ORDER BY salary DESC) AS rnk -- rank inside each city
    FROM employees
)
SELECT emp_name, city, salary
FROM city_rank
WHERE rnk = 1;                              -- top earner of each city
```

```sql
-- Q3: table of 7
WITH RECURSIVE tbl AS (
    SELECT 1 AS i                           -- start from 1
    UNION ALL
    SELECT i + 1 FROM tbl WHERE i < 10      -- go till 10
)
SELECT '7 x ' || i || ' = ' || 7 * i AS result -- build text like "7 x 3 = 21"
FROM tbl;
```

```sql
-- Q4: top sales person each month
WITH monthly_emp AS (
    SELECT DATE_TRUNC('month', s.sale_date)::DATE AS month, -- month
           e.emp_name,
           SUM(s.amount) AS total                            -- total per person per month
    FROM sales s
    JOIN employees e ON e.emp_id = s.emp_id
    GROUP BY 1, 2
),
ranked AS (
    SELECT *,
           RANK() OVER (PARTITION BY month ORDER BY total DESC) AS rnk -- rank within month
    FROM monthly_emp
)
SELECT month, emp_name, total
FROM ranked
WHERE rnk = 1
ORDER BY month;
```

```sql
-- Q5: joined before their manager
WITH emp_mgr AS (
    SELECT e.emp_name   AS employee,
           e.join_date  AS emp_join,
           m.emp_name   AS manager,
           m.join_date  AS mgr_join
    FROM employees e
    JOIN employees m ON e.manager_id = m.emp_id   -- self-join: employee to their manager
)
SELECT * FROM emp_mgr
WHERE emp_join < mgr_join;                         -- employee is "senior" to manager
```

</details>

---

## 11. One-Minute Revision

- **CTE** = temporary named result, made with `WITH`, lives for **one query**.
- **Multiple CTEs:** one `WITH`, separated by commas.
- **Chaining:** later CTE can use an earlier CTE.
- **Window function filter:** calculate rank in CTE → filter in outer `WHERE`.
- **Recursive CTE:** `WITH RECURSIVE` + anchor + `UNION ALL` + recursive part + stop condition.
- **Use cases:** step-by-step reports, top-N per group, dedup, MoM growth, hierarchies, date/number series.
