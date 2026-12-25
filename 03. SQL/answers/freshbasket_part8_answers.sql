-- FreshBasket Part 8: answer key (transactions 1-7 and 15, optimization, partitioning)
-- Run freshbasket_setup.sql, then freshbasket_part8_setup.sql. Run the answers in order.
-- Statements that are MEANT to fail are commented out; remove the dashes to see the error.
USE freshbasket;

-- Q1
SELECT @@autocommit;

-- Q2
START TRANSACTION;
UPDATE accounts SET balance = balance - 200 WHERE id = 1;
UPDATE accounts SET balance = balance + 200 WHERE id = 2;
COMMIT;
SELECT * FROM accounts;

-- Q3
START TRANSACTION;
UPDATE products SET price = 0.01;
SELECT COUNT(*) FROM products WHERE price = 0.01;
ROLLBACK;
SELECT COUNT(*) FROM products WHERE price = 0.01;

-- Q4
START TRANSACTION;
UPDATE accounts SET balance = balance - 100 WHERE id = 1;
SAVEPOINT after_debit;
UPDATE accounts SET balance = balance + 100 WHERE id = 3;
ROLLBACK TO SAVEPOINT after_debit;
UPDATE accounts SET balance = balance + 100 WHERE id = 2;
COMMIT;
SELECT * FROM accounts;

-- Q5
SET autocommit = 0;
DELETE FROM accounts WHERE id = 3;
ROLLBACK;
SET autocommit = 1;
SELECT COUNT(*) FROM accounts;

-- Q6
START TRANSACTION;
UPDATE accounts SET balance = 0 WHERE id = 1;
CREATE TABLE scratch (x INT);
ROLLBACK;
SELECT balance FROM accounts WHERE id = 1;
UPDATE accounts SET balance = 700 WHERE id = 1;
DROP TABLE scratch;

-- Q7
START TRANSACTION;
-- UPDATE accounts SET balance = balance - 5000 WHERE id = 2;   -- fails on purpose

-- Q15
SELECT @@transaction_isolation, @@innodb_lock_wait_timeout;

-- Q21
EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;
CREATE INDEX idx_cust_date ON order_history (customer_id, order_date);
EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;

-- Q22
EXPLAIN SELECT COUNT(*) FROM order_history WHERE YEAR(order_date) = 2025 AND MONTH(order_date) = 3;
CREATE INDEX idx_date ON order_history (order_date);
EXPLAIN SELECT COUNT(*) FROM order_history WHERE order_date >= '2025-03-01' AND order_date < '2025-04-01';

-- Q23
CREATE UNIQUE INDEX uq_ref ON order_history (ref_code);
EXPLAIN SELECT id, customer_id, amount FROM order_history WHERE ref_code = 'FB00099999';

-- Q24
CREATE INDEX idx_amount ON order_history (amount);
EXPLAIN SELECT id FROM order_history WHERE amount * 1.18 > 2300;
EXPLAIN SELECT id FROM order_history WHERE amount > 2300 / 1.18;

-- Q25
EXPLAIN SELECT id FROM order_history WHERE ref_code = 5;
EXPLAIN SELECT id FROM order_history WHERE ref_code = '5';

-- Q26
EXPLAIN SELECT id FROM order_history WHERE customer_id = 42 OR ref_code = 'FB00000010';

-- Q27
EXPLAIN SELECT * FROM order_history ORDER BY order_date DESC, id DESC LIMIT 20 OFFSET 100000;
EXPLAIN SELECT * FROM order_history WHERE (order_date, id) < ('2025-01-01', 100000) ORDER BY order_date DESC, id DESC LIMIT 20;

-- Q28
EXPLAIN SELECT c.full_name, (SELECT COUNT(*) FROM order_history h WHERE h.customer_id = c.customer_id) AS n FROM customers c;
EXPLAIN SELECT c.full_name, COUNT(h.id) AS n FROM customers c LEFT JOIN order_history h ON h.customer_id = c.customer_id GROUP BY c.customer_id, c.full_name;

-- Q29
EXPLAIN SELECT city, SUM(amount) FROM order_history GROUP BY city;
CREATE INDEX idx_city_amount ON order_history (city, amount);
EXPLAIN SELECT city, SUM(amount) FROM order_history GROUP BY city;

-- Q30
EXPLAIN ANALYZE SELECT c.city, COUNT(*) FROM customers c JOIN orders o USING (customer_id) GROUP BY c.city;

-- Q31
EXPLAIN SELECT * FROM order_history USE INDEX (idx_date) WHERE customer_id = 42 AND order_date >= '2025-01-01';
EXPLAIN SELECT * FROM order_history FORCE INDEX (idx_cust_date) WHERE customer_id = 42 AND order_date >= '2025-01-01';
EXPLAIN SELECT * FROM order_history IGNORE INDEX (idx_cust_date) WHERE customer_id = 42 AND order_date >= '2025-01-01';

-- Q32
EXPLAIN SELECT /*+ NO_INDEX(h idx_cust_date) */ * FROM order_history h WHERE customer_id = 42;

-- Q33
EXPLAIN SELECT STRAIGHT_JOIN c.full_name, o.order_id FROM orders o JOIN customers c USING (customer_id);
EXPLAIN SELECT /*+ JOIN_ORDER(o, c) */ c.full_name, o.order_id FROM customers c JOIN orders o USING (customer_id);

-- Q34
SELECT /*+ MAX_EXECUTION_TIME(5000) */ COUNT(*) FROM order_history;
SELECT /*+ SET_VAR(sort_buffer_size = 4194304) */ id FROM order_history ORDER BY amount DESC LIMIT 3;

-- Q35
ANALYZE TABLE order_history;
SHOW INDEX FROM order_history;

-- Q41
CREATE TABLE p_range (id INT NOT NULL, order_date DATE NOT NULL, amount DECIMAL(10,2), PRIMARY KEY (id, order_date))
PARTITION BY RANGE (YEAR(order_date)) (
  PARTITION p2023 VALUES LESS THAN (2024),
  PARTITION p2024 VALUES LESS THAN (2025),
  PARTITION p2025 VALUES LESS THAN (2026),
  PARTITION p2026 VALUES LESS THAN (2027));
INSERT INTO p_range SELECT id, order_date, amount FROM order_history;

-- Q42
ANALYZE TABLE p_range;
SELECT partition_name, table_rows FROM information_schema.partitions WHERE table_schema = 'freshbasket' AND table_name = 'p_range' ORDER BY partition_ordinal_position;

-- Q43
EXPLAIN SELECT SUM(amount) FROM p_range WHERE order_date >= '2025-01-01' AND order_date < '2026-01-01';

-- Q44
EXPLAIN SELECT * FROM p_range WHERE id = 100;

-- Q45
-- INSERT INTO p_range VALUES (300000, '2027-05-01', 100);   -- fails on purpose

-- Q46
ALTER TABLE p_range ADD PARTITION (PARTITION p2027 VALUES LESS THAN (2028));
INSERT INTO p_range VALUES (300000, '2027-05-01', 100);

-- Q47
ALTER TABLE p_range ADD PARTITION (PARTITION pmax VALUES LESS THAN MAXVALUE);
ALTER TABLE p_range REORGANIZE PARTITION pmax INTO (PARTITION p2028 VALUES LESS THAN (2029), PARTITION pmax VALUES LESS THAN MAXVALUE);

-- Q48
ALTER TABLE p_range DROP PARTITION p2023;
SELECT MIN(order_date) FROM p_range;

-- Q49
ALTER TABLE p_range TRUNCATE PARTITION p2024;
SELECT COUNT(*) FROM p_range PARTITION (p2024);

-- Q50
CREATE TABLE p_month (id INT NOT NULL, order_date DATE NOT NULL, PRIMARY KEY (id, order_date))
PARTITION BY RANGE COLUMNS (order_date) (
  PARTITION m10 VALUES LESS THAN ('2026-11-01'),
  PARTITION m11 VALUES LESS THAN ('2026-12-01'),
  PARTITION m12 VALUES LESS THAN ('2027-01-01'));
INSERT INTO p_month SELECT id, order_date FROM order_history WHERE order_date >= '2026-10-01' AND order_date < '2027-01-01';
EXPLAIN SELECT * FROM p_month WHERE order_date = '2026-10-15';

-- Q51
CREATE TABLE p_city (id INT NOT NULL, city VARCHAR(30) NOT NULL, amount DECIMAL(10,2), PRIMARY KEY (id, city))
PARTITION BY LIST COLUMNS (city) (
  PARTITION north VALUES IN ('Kanpur','Lucknow','Delhi'),
  PARTITION west VALUES IN ('Mumbai','Pune'),
  PARTITION south VALUES IN ('Bengaluru'));
INSERT INTO p_city SELECT id, city, amount FROM order_history;
EXPLAIN SELECT SUM(amount) FROM p_city WHERE city = 'Pune';

-- Q52
CREATE TABLE p_status (id INT NOT NULL, status_code INT NOT NULL, PRIMARY KEY (id, status_code))
PARTITION BY LIST (status_code) (PARTITION open_orders VALUES IN (1,2), PARTITION closed_orders VALUES IN (3,4));
INSERT INTO p_status VALUES (1,1),(2,3),(3,4);
SELECT * FROM p_status PARTITION (closed_orders);

-- Q53
CREATE TABLE p_hash (id INT NOT NULL PRIMARY KEY, customer_id INT) PARTITION BY HASH (id) PARTITIONS 4;
INSERT INTO p_hash SELECT id, customer_id FROM order_history;
ANALYZE TABLE p_hash;
SELECT partition_name, table_rows FROM information_schema.partitions WHERE table_schema = 'freshbasket' AND table_name = 'p_hash';

-- Q54
CREATE TABLE p_key (ref_code VARCHAR(20) NOT NULL PRIMARY KEY) PARTITION BY KEY (ref_code) PARTITIONS 4;
INSERT INTO p_key SELECT ref_code FROM order_history LIMIT 10000;

-- Q55
ALTER TABLE p_hash COALESCE PARTITION 2;
ALTER TABLE p_hash ADD PARTITION PARTITIONS 3;
SELECT COUNT(*) FROM information_schema.partitions WHERE table_schema = 'freshbasket' AND table_name = 'p_hash';

-- Q56
CREATE TABLE p_sub (id INT NOT NULL, order_date DATE NOT NULL, PRIMARY KEY (id, order_date))
PARTITION BY RANGE (YEAR(order_date))
SUBPARTITION BY HASH (id) SUBPARTITIONS 2 (
  PARTITION old_data VALUES LESS THAN (2026),
  PARTITION new_data VALUES LESS THAN MAXVALUE);
SELECT partition_name, subpartition_name FROM information_schema.partitions WHERE table_schema = 'freshbasket' AND table_name = 'p_sub';

-- Q57
CREATE TABLE archive_2025 LIKE p_range;
ALTER TABLE archive_2025 REMOVE PARTITIONING;
ALTER TABLE p_range EXCHANGE PARTITION p2025 WITH TABLE archive_2025;
SELECT COUNT(*) FROM archive_2025;

-- Q58
-- CREATE TABLE p_bad (id INT PRIMARY KEY, order_date DATE NOT NULL) PARTITION BY HASH (YEAR(order_date)) PARTITIONS 4;   -- fails on purpose

-- Q59
-- ALTER TABLE p_range ADD CONSTRAINT fk_p FOREIGN KEY (id) REFERENCES customers(customer_id);   -- fails on purpose

-- Q36  SELECT * reads and sends columns you do not need, and usually stops a covering index from helping.
--      Compare: EXPLAIN SELECT * ... WHERE customer_id = 42;  with  EXPLAIN SELECT order_date ... WHERE customer_id = 42;

-- Q37  One query per customer is the "N+1" problem. Use one grouped query:
--      SELECT customer_id, COUNT(*) FROM order_history GROUP BY customer_id;

-- Q38  Every index takes space and must be updated on each INSERT, UPDATE or DELETE. Keep indexes that real queries use.

-- Q39  A leading % cannot use a B-tree index for lookup. Options: search by prefix, use FULLTEXT for words,
--      or store a reversed copy of the column and index it for "ends with" searches.

-- Q40  Measure (slow query log, EXPLAIN ANALYZE), check filters and joins have suitable indexes,
--      return fewer rows and columns, change one thing, then measure again.
