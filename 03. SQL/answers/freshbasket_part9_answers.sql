-- FreshBasket Part 9: answer key
-- Run freshbasket_setup.sql and freshbasket_part9_setup.sql first.

-- Q1
USE practice_bank;
SELECT a.holder, SUM(IF(t.kind = 'CREDIT', t.amount, -t.amount)) AS balance FROM accounts a LEFT JOIN txns t USING (acc_id) GROUP BY a.acc_id, a.holder;

-- Q2
USE practice_bank;
SELECT acc_id, txn_id, SUM(IF(kind = 'CREDIT', amount, -amount)) OVER (PARTITION BY acc_id ORDER BY txn_time, txn_id) AS running_balance FROM txns;

-- Q3
USE practice_bank;
SELECT a.holder FROM accounts a WHERE NOT EXISTS (SELECT 1 FROM txns t WHERE t.acc_id = a.acc_id);

-- Q4
USE practice_bank;
SELECT DISTINCT acc_id FROM (SELECT acc_id, kind, txn_time, LAG(txn_time, 2) OVER (PARTITION BY acc_id, kind ORDER BY txn_time) AS two_back FROM txns) x WHERE kind = 'DEBIT' AND TIMESTAMPDIFF(MINUTE, two_back, txn_time) <= 10;

-- Q5
USE practice_bank;
SELECT branch, COALESCE(SUM(IF(kind = 'CREDIT', amount, 0)), 0) AS credits, COALESCE(SUM(IF(kind = 'DEBIT', amount, 0)), 0) AS debits FROM accounts LEFT JOIN txns USING (acc_id) GROUP BY branch;

-- Q6
USE practice_hospital;
SELECT d.name, COUNT(v.visit_id) AS visits, COALESCE(SUM(v.fee), 0) AS income FROM doctors d LEFT JOIN visits v USING (doctor_id) GROUP BY d.doctor_id, d.name ORDER BY income DESC;

-- Q7
USE practice_hospital;
SELECT patient, COUNT(DISTINCT doctor_id) AS doctors_seen FROM visits GROUP BY patient HAVING doctors_seen > 1;

-- Q8
USE practice_hospital;
SELECT patient, visit_date FROM (SELECT patient, visit_date, DATEDIFF(visit_date, LAG(visit_date) OVER (PARTITION BY patient, doctor_id ORDER BY visit_date)) AS gap FROM visits) x WHERE gap <= 30;

-- Q9
USE practice_hospital;
WITH f AS (SELECT patient, MIN(visit_date) AS first_visit FROM visits GROUP BY patient) SELECT COUNT(DISTINCT v.patient) AS returned, (SELECT COUNT(*) FROM f) AS total FROM visits v JOIN f USING (patient) WHERE v.visit_date >= f.first_visit + INTERVAL 30 DAY;

-- Q10
USE practice_school;
SELECT s.name, SUM(score) AS total, ROUND(AVG(score), 1) AS average FROM students s JOIN marks m USING (student_id) GROUP BY s.student_id, s.name ORDER BY total DESC;

-- Q11
USE practice_school;
SELECT subject, name, score FROM (SELECT subject, name, score, DENSE_RANK() OVER (PARTITION BY subject ORDER BY score DESC) AS r FROM marks JOIN students USING (student_id)) x WHERE r = 1;

-- Q12
USE practice_school;
SELECT name FROM students JOIN marks USING (student_id) GROUP BY student_id, name HAVING MIN(score) >= 40;

-- Q13
USE practice_school;
SELECT name, MAX(IF(subject = 'Maths', score, NULL)) AS maths, MAX(IF(subject = 'Science', score, NULL)) AS science, MAX(IF(subject = 'English', score, NULL)) AS english FROM students JOIN marks USING (student_id) GROUP BY student_id, name;

-- Q14
-- Fixed: WHERE cannot use an aggregate, so use HAVING
USE freshbasket;
SELECT city, COUNT(*) FROM customers GROUP BY city HAVING COUNT(*) > 4;

-- Q15
-- Fixed: NULL needs IS NULL
USE freshbasket;
SELECT full_name FROM customers WHERE phone IS NULL;

-- Q16
-- Fixed: the right-table test belongs in ON, or the LEFT JOIN becomes an inner join
USE freshbasket;
SELECT c.full_name, o.order_id FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'Placed';

-- Q17
-- Fixed: brackets, because AND is applied before OR
USE freshbasket;
SELECT full_name FROM customers WHERE (city = 'Delhi' OR city = 'Pune') AND is_member = 1;

-- Q18
-- Fixed: joining two child tables multiplies rows, so total the items first
USE freshbasket;
SELECT SUM(p.amount) AS paid, SUM(i.total) AS items FROM payments p JOIN (SELECT order_id, SUM(quantity * unit_price) AS total FROM order_items GROUP BY order_id) i USING (order_id);

-- Q19
-- Fixed: a window result cannot be filtered in WHERE
USE freshbasket;
SELECT * FROM (SELECT product_name, ROW_NUMBER() OVER (ORDER BY price DESC) AS rn FROM products) x WHERE rn <= 3;

-- Q20
-- Result: 3, 2, 30, 15.0000
SELECT COUNT(*), COUNT(x), SUM(x), AVG(x) FROM (SELECT 10 AS x UNION ALL SELECT NULL UNION ALL SELECT 20) t;

-- Q21
-- Result: NULL, 1, NULL, NULL
SELECT NULL = NULL, NULL <=> NULL, 5 + NULL, CONCAT('a', NULL);

-- Q22
-- Result: no rows
SELECT 1 WHERE 3 NOT IN (1, 2, NULL);

-- Q23
-- Result: 50, 1, 1 | 50, 1, 1 | 40, 3, 2
SELECT x, RANK() OVER w, DENSE_RANK() OVER w FROM (SELECT 50 AS x UNION ALL SELECT 50 UNION ALL SELECT 40) t WINDOW w AS (ORDER BY x DESC);

-- Q24
-- Result: 1 | 1
SELECT 1 AS x UNION SELECT 1 UNION ALL SELECT 1;

-- Q25
-- Result: 3.5000, 3, 3, -3, 8
SELECT 7 / 2, 7 DIV 2, ROUND(2.5), FLOOR(-2.5), '5' + 3;

