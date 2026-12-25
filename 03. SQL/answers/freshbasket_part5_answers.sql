-- FreshBasket Part 5: answer key
-- Run freshbasket_setup.sql, then freshbasket_part5_setup.sql. Run the answers in order.
-- Statements that are MEANT to fail are commented out; remove the dashes to see the error.
USE freshbasket;

-- Q1
CREATE VIEW v_kanpur_customers AS SELECT customer_id, full_name, phone, city FROM customers WHERE city = 'Kanpur';
SELECT * FROM v_kanpur_customers;

-- Q2
CREATE VIEW v_price_list AS SELECT product_name AS item, price AS mrp FROM products;
SELECT * FROM v_price_list WHERE mrp > 200;

-- Q3
CREATE VIEW v_order_summary AS SELECT o.order_id, c.full_name, o.order_time, o.status, p.amount, p.payment_mode FROM orders o JOIN customers c USING (customer_id) JOIN payments p USING (order_id);
SELECT * FROM v_order_summary WHERE payment_mode = 'UPI';

-- Q4
CREATE VIEW v_city_sales AS SELECT c.city, COUNT(*) AS orders_count, SUM(p.amount) AS revenue FROM customers c JOIN orders o USING (customer_id) JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY c.city;
SELECT * FROM v_city_sales ORDER BY revenue DESC;

-- Q5
SHOW FULL TABLES WHERE Table_type = 'VIEW';

-- Q6
SHOW CREATE VIEW v_price_list;

-- Q7
CREATE OR REPLACE VIEW v_price_list AS SELECT product_id, product_name AS item, price AS mrp, stock_qty FROM products;

-- Q8
CREATE VIEW v_low_stock AS SELECT product_id, product_name, stock_qty FROM products WHERE stock_qty < 20;
SELECT * FROM v_low_stock;

-- Q9
UPDATE products SET stock_qty = 100 WHERE product_id = 3;
SELECT * FROM v_low_stock;

-- Q10
UPDATE v_kanpur_customers SET phone = '9111111111' WHERE customer_id = 1;
SELECT phone FROM customers WHERE customer_id = 1;

-- Q11
-- UPDATE v_city_sales SET revenue = 0 WHERE city = 'Kanpur';   -- fails on purpose

-- Q12
CREATE VIEW v_dairy AS SELECT product_id, product_name, category_id, price, stock_qty FROM products WHERE category_id = 3 WITH CHECK OPTION;
INSERT INTO v_dairy VALUES (40, 'Cheese Slices', 3, 140, 30);

-- Q13
-- INSERT INTO v_dairy VALUES (41, 'Rusk', 4, 60, 30);   -- fails on purpose

-- Q14
CREATE VIEW v_cheap AS SELECT * FROM products WHERE price < 100;
CREATE VIEW v_cheap_stocked_local AS SELECT * FROM v_cheap WHERE stock_qty > 0 WITH LOCAL CHECK OPTION;
INSERT INTO v_cheap_stocked_local (product_id, product_name, category_id, price, stock_qty) VALUES (42, 'Imported Jam', 4, 450, 5);

-- Q15
CREATE VIEW v_cheap_stocked_all AS SELECT * FROM v_cheap WHERE stock_qty > 0 WITH CASCADED CHECK OPTION;
-- INSERT INTO v_cheap_stocked_all (product_id, product_name, category_id, price, stock_qty) VALUES (43, 'Imported Honey', 4, 450, 5);   -- fails on purpose

-- Q16
CREATE VIEW v_customer_public AS SELECT customer_id, CONCAT(LEFT(full_name, 1), '***') AS name_masked, city, CONCAT('******', RIGHT(phone, 4)) AS phone_masked FROM customers;
SELECT * FROM v_customer_public;

-- Q17
DROP USER IF EXISTS 'intern'@'localhost';
CREATE USER 'intern'@'localhost' IDENTIFIED BY 'Practice#2026';
GRANT SELECT ON freshbasket.v_customer_public TO 'intern'@'localhost';
SHOW GRANTS FOR 'intern'@'localhost';

-- Q18
CREATE SQL SECURITY INVOKER VIEW v_salary_invoker AS SELECT rider_name, monthly_salary FROM riders;

-- Q19
CREATE ALGORITHM = TEMPTABLE VIEW v_temp_prices AS SELECT product_name, price FROM products;
EXPLAIN SELECT * FROM v_temp_prices WHERE price > 100;

-- Q20
CREATE TABLE mv_daily_sales AS SELECT DATE(o.order_time) AS sale_date, SUM(p.amount) AS revenue FROM orders o JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY sale_date;
SELECT COUNT(*) FROM mv_daily_sales;

-- Q21
CREATE VIEW v_top_spenders AS SELECT c.full_name, SUM(p.amount) AS spend, DENSE_RANK() OVER (ORDER BY SUM(p.amount) DESC) AS rnk FROM customers c JOIN orders o USING (customer_id) JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY c.customer_id, c.full_name;
SELECT * FROM v_top_spenders WHERE rnk <= 3;

-- Q22
SELECT table_name, is_updatable, check_option FROM information_schema.views WHERE table_schema = 'freshbasket';

-- Q23
DROP VIEW IF EXISTS v_temp_prices, v_salary_invoker;

-- Q24
SHOW INDEX FROM order_history;

-- Q25
EXPLAIN SELECT * FROM order_history WHERE id = 5000;

-- Q26
EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;

-- Q27
CREATE INDEX idx_customer ON order_history (customer_id);
EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;

-- Q28
EXPLAIN ANALYZE SELECT * FROM order_history WHERE customer_id = 42;

-- Q29
CREATE UNIQUE INDEX uq_ref ON order_history (ref_code);
EXPLAIN SELECT * FROM order_history WHERE ref_code = 'FB00012345';

-- Q30
-- INSERT INTO order_history (customer_id, city, order_date, amount, status, ref_code) VALUES (1, 'Pune', '2026-12-25', 100, 'Delivered', 'FB00000001');   -- fails on purpose

-- Q31
CREATE INDEX idx_city_date ON order_history (city, order_date);
EXPLAIN SELECT * FROM order_history WHERE city = 'Kanpur' AND order_date = '2025-03-10';

-- Q32
EXPLAIN SELECT * FROM order_history WHERE city = 'Kanpur';

-- Q33
EXPLAIN SELECT * FROM order_history WHERE order_date = '2025-03-10';

-- Q34
EXPLAIN SELECT city, order_date FROM order_history WHERE city = 'Delhi' AND order_date >= '2026-10-01';

-- Q35
EXPLAIN SELECT * FROM order_history WHERE YEAR(order_date) = 2025;
CREATE INDEX idx_date ON order_history (order_date);
EXPLAIN SELECT COUNT(*) FROM order_history WHERE order_date >= '2025-03-01' AND order_date < '2025-04-01';

-- Q36
CREATE INDEX idx_year ON order_history ((YEAR(order_date)));
EXPLAIN SELECT * FROM order_history WHERE YEAR(order_date) = 2025;

-- Q37
EXPLAIN SELECT * FROM order_history WHERE ref_code LIKE 'FB000123%';
EXPLAIN SELECT * FROM order_history WHERE ref_code LIKE '%123';

-- Q38
CREATE INDEX idx_status ON order_history (status);
ANALYZE TABLE order_history;
EXPLAIN SELECT * FROM order_history WHERE status = 'Cancelled';
EXPLAIN SELECT * FROM order_history WHERE status = 'Delivered';

-- Q39
CREATE INDEX idx_amount_desc ON order_history (amount DESC);
EXPLAIN SELECT id, amount FROM order_history ORDER BY amount DESC LIMIT 10;

-- Q40
ALTER TABLE order_history ALTER INDEX idx_customer INVISIBLE;
EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;
ALTER TABLE order_history ALTER INDEX idx_customer VISIBLE;

-- Q41
CREATE INDEX idx_city_prefix ON customers (city(4));
SHOW INDEX FROM customers;

-- Q42
CREATE FULLTEXT INDEX ft_review ON reviews (review_text);
SELECT review_id, review_text FROM reviews WHERE MATCH(review_text) AGAINST ('fresh');

-- Q43
SELECT review_id FROM reviews WHERE MATCH(review_text) AGAINST ('+fresh -stale' IN BOOLEAN MODE);

-- Q44
CREATE SPATIAL INDEX sp_location ON dark_stores (location);
SELECT store_id, city, ROUND(ST_Distance_Sphere(location, ST_SRID(POINT(80.35, 26.47), 4326)) / 1000, 1) AS km FROM dark_stores ORDER BY km LIMIT 2;

-- Q45
CREATE INDEX idx_cover ON order_history (customer_id, order_date, amount);
EXPLAIN SELECT order_date, amount FROM order_history WHERE customer_id = 42;

-- Q46
SELECT index_name, GROUP_CONCAT(column_name ORDER BY seq_in_index) AS cols FROM information_schema.statistics WHERE table_schema = 'freshbasket' AND table_name = 'order_history' GROUP BY index_name;

-- Q47
DROP INDEX idx_customer ON order_history;

-- Q48
SELECT table_name, ROUND(data_length/1024/1024, 1) AS data_mb, ROUND(index_length/1024/1024, 1) AS index_mb FROM information_schema.tables WHERE table_schema = 'freshbasket' AND table_name = 'order_history';

