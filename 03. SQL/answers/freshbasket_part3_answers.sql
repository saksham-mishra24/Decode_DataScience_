-- FreshBasket Part 3: answer key
-- Run freshbasket_setup.sql, then freshbasket_part3_setup.sql.
USE freshbasket;

-- Q1
SELECT o.order_id, c.full_name, o.status FROM orders o JOIN customers c ON c.customer_id = o.customer_id;

-- Q2
SELECT p.product_name, k.category_name FROM products p JOIN categories k USING (category_id);

-- Q3
SELECT o.order_id, r.rider_name FROM orders o JOIN riders r ON r.rider_id = o.rider_id;

-- Q4
SELECT p.product_name, i.quantity, i.unit_price, i.quantity * i.unit_price AS line_total FROM order_items i JOIN products p ON p.product_id = i.product_id WHERE i.order_id = 1;

-- Q5
SELECT o.order_id, c.full_name, p.payment_mode, p.amount FROM orders o JOIN customers c ON c.customer_id = o.customer_id JOIN payments p ON p.order_id = o.order_id WHERE p.payment_mode = 'UPI';

-- Q6
SELECT c.full_name, o.order_id, p.product_name, k.category_name, i.quantity FROM customers c JOIN orders o ON o.customer_id = c.customer_id JOIN order_items i ON i.order_id = o.order_id JOIN products p ON p.product_id = i.product_id JOIN categories k ON k.category_id = p.category_id WHERE c.city = 'Kanpur';

-- Q7
SELECT c.full_name, o.order_id FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id;

-- Q8
SELECT c.full_name FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id WHERE o.order_id IS NULL;

-- Q9
SELECT p.product_name FROM products p LEFT JOIN (SELECT DISTINCT i.product_id FROM order_items i JOIN orders o ON o.order_id = i.order_id WHERE o.order_time >= '2026-09-01' AND o.order_time < '2026-10-01') s ON s.product_id = p.product_id WHERE s.product_id IS NULL;

-- Q10
SELECT c.full_name, COUNT(o.order_id) AS orders_placed FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id GROUP BY c.customer_id, c.full_name;

-- Q11
SELECT c.full_name, COUNT(o.order_id) AS cancelled FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'Cancelled' GROUP BY c.customer_id, c.full_name;

-- Q12
SELECT r.rider_name, o.order_id FROM orders o RIGHT JOIN riders r ON r.rider_id = o.rider_id;

-- Q13
SELECT c.full_name, r.rider_name FROM customers c LEFT JOIN riders r ON r.city = c.city UNION SELECT c.full_name, r.rider_name FROM customers c RIGHT JOIN riders r ON r.city = c.city;

-- Q14
SELECT k.category_name, m.mode FROM categories k CROSS JOIN (SELECT DISTINCT payment_mode AS mode FROM payments) m;

-- Q15
SELECT e.emp_name, m.emp_name AS manager FROM employees e LEFT JOIN employees m ON m.emp_id = e.manager_id;

-- Q16
SELECT e.emp_name, e.salary, m.emp_name AS manager, m.salary AS manager_salary FROM employees e JOIN employees m ON m.emp_id = e.manager_id WHERE e.salary > m.salary;

-- Q17
SELECT a.full_name, b.full_name AS neighbour, a.city FROM customers a JOIN customers b ON a.city = b.city AND a.customer_id < b.customer_id;

-- Q18
SELECT k.category_name, SUM(i.quantity * i.unit_price) AS revenue FROM categories k JOIN products p ON p.category_id = k.category_id JOIN order_items i ON i.product_id = p.product_id JOIN orders o ON o.order_id = i.order_id WHERE o.status = 'Delivered' GROUP BY k.category_name ORDER BY revenue DESC;

-- Q19
SELECT c.city, COUNT(DISTINCT o.order_id) AS orders_count, SUM(pm.amount) AS revenue FROM customers c JOIN orders o ON o.customer_id = c.customer_id JOIN payments pm ON pm.order_id = o.order_id WHERE pm.payment_status = 'Success' GROUP BY c.city ORDER BY revenue DESC;

-- Q20
SELECT o.order_id, pm.amount, SUM(i.quantity * i.unit_price) AS items_total FROM orders o JOIN payments pm ON pm.order_id = o.order_id JOIN order_items i ON i.order_id = o.order_id GROUP BY o.order_id, pm.amount HAVING pm.amount <> items_total;

-- Q21
SELECT product_name, price FROM products WHERE price > (SELECT AVG(price) FROM products);

-- Q22
SELECT product_name FROM products WHERE price = (SELECT MAX(price) FROM products);

-- Q23
SELECT full_name FROM customers WHERE customer_id IN (SELECT customer_id FROM orders WHERE status = 'Cancelled');

-- Q24
SELECT full_name FROM customers WHERE customer_id NOT IN (SELECT customer_id FROM orders);

-- Q25
SELECT rider_name FROM riders WHERE rider_id NOT IN (SELECT rider_id FROM orders);

-- Q26
SELECT r.rider_name FROM riders r WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.rider_id = r.rider_id);

-- Q27
SELECT c.full_name FROM customers c WHERE EXISTS (SELECT 1 FROM orders o JOIN payments p ON p.order_id = o.order_id WHERE o.customer_id = c.customer_id AND p.payment_mode = 'Cash');

-- Q28
SELECT product_name, category_id, price FROM products p WHERE price > (SELECT AVG(price) FROM products WHERE category_id = p.category_id);

-- Q29
SELECT category_id, product_name, price FROM products WHERE (category_id, price) IN (SELECT category_id, MAX(price) FROM products GROUP BY category_id);

-- Q30
SELECT product_name, price FROM products WHERE price > ANY (SELECT price FROM products WHERE category_id = 8) AND category_id = 3;

-- Q31
SELECT product_name, price FROM products WHERE price > ALL (SELECT price FROM products WHERE category_id = 5);

-- Q32
SELECT full_name, (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) AS order_count FROM customers c;

-- Q33
SELECT ROUND(AVG(n), 2) AS avg_items FROM (SELECT order_id, SUM(quantity) AS n FROM order_items GROUP BY order_id) t;

-- Q34
SELECT MAX(salary) AS second_highest FROM employees WHERE salary < (SELECT MAX(salary) FROM employees);

-- Q35
SELECT emp_name, salary FROM employees e WHERE 2 = (SELECT COUNT(DISTINCT salary) FROM employees WHERE salary > e.salary);

-- Q36
SELECT emp_name, city, salary FROM employees e WHERE salary = (SELECT MAX(salary) FROM employees WHERE city = e.city);

-- Q37
SELECT city FROM customers UNION SELECT city FROM employees;

-- Q38
SELECT city FROM customers UNION ALL SELECT city FROM riders;

-- Q39
SELECT full_name AS person, 'Customer' AS role FROM customers WHERE city = 'Kanpur' UNION ALL SELECT rider_name, 'Rider' FROM riders WHERE city = 'Kanpur' UNION ALL SELECT emp_name, 'Employee' FROM employees WHERE city = 'Kanpur' ORDER BY role, person;

-- Q40
SELECT city FROM customers INTERSECT SELECT city FROM employees;

-- Q41
SELECT city FROM customers EXCEPT SELECT city FROM employees;

-- Q42
SELECT city FROM riders EXCEPT SELECT city FROM employees;

-- Q43
SELECT customer_id FROM orders WHERE order_time < '2026-09-01' INTERSECT SELECT customer_id FROM orders WHERE order_time >= '2026-09-01';

-- Q44
SELECT customer_id FROM orders WHERE order_time < '2026-09-01' EXCEPT SELECT customer_id FROM orders WHERE order_time >= '2026-09-01';

-- Q45
WITH paid AS (SELECT * FROM payments WHERE payment_status = 'Success') SELECT COUNT(*), SUM(amount) FROM paid;

-- Q46
WITH spend AS (SELECT o.customer_id, SUM(p.amount) AS total FROM orders o JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY o.customer_id) SELECT c.full_name, s.total FROM spend s JOIN customers c USING (customer_id) ORDER BY s.total DESC LIMIT 5;

-- Q47
WITH spend AS (SELECT o.customer_id, SUM(p.amount) AS total FROM orders o JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY o.customer_id), avg_spend AS (SELECT AVG(total) AS a FROM spend) SELECT c.full_name, s.total FROM spend s JOIN customers c USING (customer_id) CROSS JOIN avg_spend WHERE s.total > a;

-- Q48
WITH m AS (SELECT DATE_FORMAT(order_time, '%Y-%m') AS mth, SUM(amount) AS rev FROM orders JOIN payments USING (order_id) WHERE payment_status = 'Success' GROUP BY mth) SELECT cur.mth, cur.rev, prev.rev AS previous, ROUND(100 * (cur.rev - prev.rev) / prev.rev, 1) AS growth_pct FROM m cur LEFT JOIN m prev ON prev.mth = DATE_FORMAT(DATE_SUB(CONCAT(cur.mth,'-01'), INTERVAL 1 MONTH), '%Y-%m') ORDER BY cur.mth;

-- Q49
WITH RECURSIVE n AS (SELECT 1 AS x UNION ALL SELECT x + 1 FROM n WHERE x < 10) SELECT x FROM n;

-- Q50
WITH RECURSIVE d AS (SELECT CAST('2026-07-01' AS DATE) AS day UNION ALL SELECT day + INTERVAL 1 DAY FROM d WHERE day < '2026-07-31') SELECT d.day, COUNT(o.order_id) AS orders_count FROM d LEFT JOIN orders o ON DATE(o.order_time) = d.day GROUP BY d.day ORDER BY d.day;

-- Q51
WITH RECURSIVE t AS (SELECT emp_id, emp_name, 1 AS lvl FROM employees WHERE manager_id IS NULL UNION ALL SELECT e.emp_id, e.emp_name, t.lvl + 1 FROM employees e JOIN t ON e.manager_id = t.emp_id) SELECT * FROM t ORDER BY lvl, emp_id;

-- Q52
WITH RECURSIVE team AS (SELECT emp_id, emp_name, salary FROM employees WHERE emp_id = 2 UNION ALL SELECT e.emp_id, e.emp_name, e.salary FROM employees e JOIN team ON e.manager_id = team.emp_id) SELECT COUNT(*) - 1 AS reports, SUM(salary) AS team_cost FROM team;

-- Q53
WITH RECURSIVE t AS (SELECT emp_id, CAST(emp_name AS CHAR(200)) AS path FROM employees WHERE manager_id IS NULL UNION ALL SELECT e.emp_id, CONCAT(t.path, ' > ', e.emp_name) FROM employees e JOIN t ON e.manager_id = t.emp_id) SELECT path FROM t ORDER BY path;

-- Q54
SELECT category_id, product_name, price FROM products p WHERE (SELECT COUNT(*) FROM products q WHERE q.category_id = p.category_id AND q.price > p.price) < 2 ORDER BY category_id, price DESC;

-- Q55
SELECT c.full_name FROM customers c JOIN orders o USING (customer_id) JOIN order_items i USING (order_id) JOIN products p USING (product_id) WHERE p.category_id IN (3,4) GROUP BY c.customer_id, c.full_name HAVING COUNT(DISTINCT p.category_id) = 2;

-- Q56
SELECT c.full_name, MAX(o.order_time) AS last_order FROM customers c LEFT JOIN orders o USING (customer_id) GROUP BY c.customer_id, c.full_name HAVING last_order IS NULL OR last_order < DATE_SUB('2026-12-31', INTERVAL 60 DAY);

