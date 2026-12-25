-- FreshBasket Part 4: answer key
-- Run freshbasket_setup.sql, then freshbasket_part3_setup.sql (for employees), then freshbasket_part4_setup.sql.
USE freshbasket;

-- Q1
SELECT product_name, price, AVG(price) OVER () AS overall_avg FROM products;

-- Q2
SELECT full_name, city, COUNT(*) OVER (PARTITION BY city) AS city_customers FROM customers;

-- Q3
SELECT product_name, category_id, price, price - AVG(price) OVER (PARTITION BY category_id) AS vs_category FROM products;

-- Q4
SELECT order_id, amount, ROUND(100 * amount / SUM(amount) OVER (), 2) AS pct FROM payments WHERE payment_status = 'Success';

-- Q5
SELECT order_id, order_time, ROW_NUMBER() OVER (ORDER BY order_time) AS seq FROM orders;

-- Q6
SELECT order_id, customer_id, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_time) AS visit_no FROM orders;

-- Q7
SELECT product_name, price, RANK() OVER (ORDER BY price DESC) AS rnk FROM products;

-- Q8
SELECT emp_name, salary, ROW_NUMBER() OVER w AS rn, RANK() OVER w AS rnk, DENSE_RANK() OVER w AS dense FROM employees WINDOW w AS (ORDER BY salary DESC);

-- Q9
SELECT * FROM (SELECT emp_name, salary, DENSE_RANK() OVER (ORDER BY salary DESC) AS d FROM employees) t WHERE d = 3;

-- Q10
SELECT * FROM (SELECT category_id, product_name, price, ROW_NUMBER() OVER (PARTITION BY category_id ORDER BY price DESC, product_id) AS rn FROM products) t WHERE rn <= 2;

-- Q11
SELECT * FROM (SELECT city, emp_name, salary, RANK() OVER (PARTITION BY city ORDER BY salary DESC) AS r FROM employees) t WHERE r = 1;

-- Q12
SELECT * FROM (SELECT o.*, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_time DESC) AS rn FROM orders o) t WHERE rn = 1;

-- Q13
SELECT product_name, price, NTILE(4) OVER (ORDER BY price) AS quartile FROM products;

-- Q14
SELECT rider_name, monthly_salary, PERCENT_RANK() OVER (ORDER BY monthly_salary) AS pr, CUME_DIST() OVER (ORDER BY monthly_salary) AS cd FROM riders;

-- Q15
SELECT * FROM (SELECT product_name, price, CUME_DIST() OVER (ORDER BY price DESC) AS cd FROM products) t WHERE cd <= 0.2;

-- Q16
SELECT * FROM (SELECT row_id, email, ROW_NUMBER() OVER (PARTITION BY email ORDER BY imported_at) AS rn FROM signup_imports) t WHERE rn > 1;

-- Q17
DELETE FROM signup_imports WHERE row_id IN (SELECT row_id FROM (SELECT row_id, ROW_NUMBER() OVER (PARTITION BY email ORDER BY imported_at DESC) AS rn FROM signup_imports) t WHERE rn > 1);

-- Q18
SELECT order_id, amount, LAG(amount) OVER (ORDER BY order_id) AS previous FROM payments;

-- Q19
SELECT order_id, LEAD(order_time) OVER (ORDER BY order_time) AS next_order FROM orders;

-- Q20
SELECT customer_id, order_id, DATEDIFF(order_time, LAG(order_time) OVER (PARTITION BY customer_id ORDER BY order_time)) AS gap_days FROM orders;

-- Q21
SELECT order_id, amount, amount - LAG(amount, 1, 0) OVER (ORDER BY order_id) AS diff FROM payments;

-- Q22
SELECT order_id, amount, LAG(amount, 2) OVER (ORDER BY order_id) AS two_back, LEAD(amount, 2) OVER (ORDER BY order_id) AS two_ahead FROM payments;

-- Q23
WITH m AS (SELECT DATE_FORMAT(order_time, '%Y-%m') AS mth, SUM(amount) AS rev FROM orders JOIN payments USING (order_id) WHERE payment_status = 'Success' GROUP BY mth) SELECT mth, rev, ROUND(100 * (rev - LAG(rev) OVER (ORDER BY mth)) / LAG(rev) OVER (ORDER BY mth), 1) AS growth_pct FROM m;

-- Q24
SELECT category_id, product_name, FIRST_VALUE(product_name) OVER (PARTITION BY category_id ORDER BY price, product_id) AS cheapest FROM products;

-- Q25
SELECT category_id, product_name, LAST_VALUE(product_name) OVER (PARTITION BY category_id ORDER BY price, product_id ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS costliest FROM products;

-- Q26
SELECT emp_name, salary, NTH_VALUE(salary, 2) OVER (ORDER BY salary DESC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS second_best FROM employees;

-- Q27
SELECT order_id, amount, SUM(amount) OVER (ORDER BY order_id) AS running_total FROM payments WHERE payment_status = 'Success';

-- Q28
SELECT o.customer_id, o.order_id, p.amount, SUM(p.amount) OVER (PARTITION BY o.customer_id ORDER BY o.order_time) AS lifetime_value FROM orders o JOIN payments p USING (order_id) WHERE p.payment_status = 'Success';

-- Q29
SELECT order_id, COUNT(*) OVER (ORDER BY order_time) AS orders_so_far, MAX(order_time) OVER (ORDER BY order_time) AS latest FROM orders;

-- Q30
SELECT order_id, amount, MAX(amount) OVER (ORDER BY order_id) AS record_so_far, MIN(amount) OVER (ORDER BY order_id) AS lowest_so_far FROM payments;

-- Q31
SELECT order_id, amount, ROUND(AVG(amount) OVER (ORDER BY order_id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg FROM payments;

-- Q32
SELECT order_id, amount, SUM(amount) OVER (ORDER BY order_id ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING) AS around FROM payments;

-- Q33
SELECT order_id, amount, SUM(amount) OVER (ORDER BY order_id ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING) AS remaining FROM payments;

-- Q34
SELECT price, product_name, SUM(price) OVER (ORDER BY price ROWS UNBOUNDED PRECEDING) AS by_rows, SUM(price) OVER (ORDER BY price RANGE UNBOUNDED PRECEDING) AS by_range FROM products;

-- Q35
SELECT order_id, order_time, COUNT(*) OVER (ORDER BY order_time RANGE BETWEEN INTERVAL 7 DAY PRECEDING AND CURRENT ROW) AS orders_last_7_days FROM orders;

-- Q36
SELECT price, COUNT(*) OVER (ORDER BY price RANGE BETWEEN 10 PRECEDING AND 10 FOLLOWING) AS similar_priced FROM products;

-- Q37
WITH r AS (SELECT price, ROW_NUMBER() OVER (ORDER BY price) AS rn, COUNT(*) OVER () AS n FROM products) SELECT AVG(price) AS median FROM r WHERE rn IN (FLOOR((n + 1) / 2), CEIL((n + 1) / 2));

-- Q38
WITH s AS (SELECT category_id, SUM(price * stock_qty) AS v FROM products GROUP BY category_id) SELECT category_id, v, RANK() OVER (ORDER BY v DESC) AS rnk, ROUND(100 * v / SUM(v) OVER (), 2) AS share FROM s;

-- Q39
WITH s AS (SELECT product_id, SUM(quantity * unit_price) AS rev FROM order_items GROUP BY product_id), t AS (SELECT product_id, rev, SUM(rev) OVER (ORDER BY rev DESC, product_id) AS run, SUM(rev) OVER () AS total FROM s) SELECT product_id, rev, ROUND(100 * run / total, 1) AS cum_pct FROM t WHERE run - rev < 0.8 * total;

-- Q40
WITH d AS (SELECT DISTINCT customer_id, DATE(login_time) AS day FROM app_logins), g AS (SELECT customer_id, day, DATE_SUB(day, INTERVAL ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY day) DAY) AS grp FROM d) SELECT customer_id, MIN(day) AS start_day, MAX(day) AS end_day, COUNT(*) AS days FROM g GROUP BY customer_id, grp ORDER BY customer_id, start_day;

-- Q41
WITH d AS (SELECT DISTINCT customer_id, DATE(login_time) AS day FROM app_logins), g AS (SELECT customer_id, DATE_SUB(day, INTERVAL ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY day) DAY) AS grp FROM d), s AS (SELECT customer_id, COUNT(*) AS days FROM g GROUP BY customer_id, grp) SELECT customer_id, MAX(days) AS longest FROM s GROUP BY customer_id HAVING longest >= 3;

-- Q42
WITH d AS (SELECT DISTINCT customer_id, DATE(login_time) AS day FROM app_logins), g AS (SELECT customer_id, day, LEAD(day) OVER (PARTITION BY customer_id ORDER BY day) AS next_day FROM d) SELECT customer_id, day + INTERVAL 1 DAY AS gap_start, next_day - INTERVAL 1 DAY AS gap_end FROM g WHERE DATEDIFF(next_day, day) > 1;

-- Q43
WITH f AS (SELECT customer_id, login_time, CASE WHEN TIMESTAMPDIFF(MINUTE, LAG(login_time) OVER (PARTITION BY customer_id ORDER BY login_time), login_time) <= 30 THEN 0 ELSE 1 END AS is_new FROM app_logins) SELECT customer_id, login_time, SUM(is_new) OVER (PARTITION BY customer_id ORDER BY login_time) AS session_no FROM f;

-- Q44
SELECT DISTINCT customer_id, FIRST_VALUE(payment_mode) OVER (PARTITION BY customer_id ORDER BY order_time) AS first_mode, FIRST_VALUE(payment_mode) OVER (PARTITION BY customer_id ORDER BY order_time DESC) AS latest_mode FROM orders JOIN payments USING (order_id);

-- Q45
WITH c AS (SELECT customer_id, DATE_FORMAT(order_time, '%Y-%m') AS mth, DATE_FORMAT(MIN(order_time) OVER (PARTITION BY customer_id), '%Y-%m') AS first_mth FROM orders) SELECT mth, COUNT(DISTINCT CASE WHEN mth = first_mth THEN customer_id END) AS new_customers, COUNT(DISTINCT CASE WHEN mth > first_mth THEN customer_id END) AS returning_customers FROM c GROUP BY mth ORDER BY mth;

