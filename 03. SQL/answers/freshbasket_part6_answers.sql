-- FreshBasket Part 6: answer key
-- Run freshbasket_setup.sql, freshbasket_part3_setup.sql, freshbasket_part6_setup.sql, then these in order.
-- Calls that are MEANT to fail are commented out; remove the dashes to see the error.
USE freshbasket;

-- Q1
DROP PROCEDURE IF EXISTS sp_all_products;
DELIMITER //
CREATE PROCEDURE sp_all_products()
SELECT product_name, price FROM products; //
DELIMITER ;
CALL sp_all_products();

-- Q2
DROP PROCEDURE IF EXISTS sp_dashboard;
DELIMITER //
CREATE PROCEDURE sp_dashboard()
BEGIN
  SELECT COUNT(*) AS customers FROM customers;
  SELECT status, COUNT(*) AS orders_count FROM orders GROUP BY status;
END //
DELIMITER ;
CALL sp_dashboard();

-- Q3
DROP PROCEDURE IF EXISTS sp_customers_in_city;
DELIMITER //
CREATE PROCEDURE sp_customers_in_city(IN p_city VARCHAR(30))
SELECT full_name, phone FROM customers WHERE city = p_city; //
DELIMITER ;
CALL sp_customers_in_city('Kanpur');

-- Q4
DROP PROCEDURE IF EXISTS sp_products_between;
DELIMITER //
CREATE PROCEDURE sp_products_between(IN p_min DECIMAL(8,2), IN p_max DECIMAL(8,2))
SELECT product_name, price FROM products WHERE price BETWEEN p_min AND p_max ORDER BY price; //
DELIMITER ;
CALL sp_products_between(50, 100);

-- Q5
DROP PROCEDURE IF EXISTS sp_order_count;
DELIMITER //
CREATE PROCEDURE sp_order_count(IN p_customer INT, OUT p_count INT)
SELECT COUNT(*) INTO p_count FROM orders WHERE customer_id = p_customer; //
DELIMITER ;
CALL sp_order_count(4, @n);
SELECT @n;

-- Q6
DROP PROCEDURE IF EXISTS sp_apply_tax;
DELIMITER //
CREATE PROCEDURE sp_apply_tax(INOUT p_amount DECIMAL(10,2))
SET p_amount = p_amount * 1.18; //
DELIMITER ;
SET @bill = 500;
CALL sp_apply_tax(@bill);
SELECT @bill;

-- Q7
DROP PROCEDURE IF EXISTS sp_category_stats;
DELIMITER //
CREATE PROCEDURE sp_category_stats(IN p_cat INT, OUT p_items INT, OUT p_avg DECIMAL(8,2))
SELECT COUNT(*), AVG(price) INTO p_items, p_avg FROM products WHERE category_id = p_cat; //
DELIMITER ;
CALL sp_category_stats(3, @i, @a);
SELECT @i, @a;

-- Q8
DROP PROCEDURE IF EXISTS sp_search;
DELIMITER //
CREATE PROCEDURE sp_search(IN p_word VARCHAR(30))
SELECT product_name FROM products WHERE product_name LIKE CONCAT('%', IFNULL(p_word, ''), '%'); //
DELIMITER ;
CALL sp_search('butter');
CALL sp_search(NULL);

-- Q9
DROP PROCEDURE IF EXISTS sp_stock_status;
DELIMITER //
CREATE PROCEDURE sp_stock_status(IN p_id INT)
BEGIN
  DECLARE v_stock INT;
  SELECT stock_qty INTO v_stock FROM products WHERE product_id = p_id;
  IF v_stock IS NULL THEN
    SELECT 'No such product' AS result;
  ELSEIF v_stock = 0 THEN
    SELECT 'Out of stock' AS result;
  ELSEIF v_stock < 20 THEN
    SELECT 'Low' AS result;
  ELSE
    SELECT 'Healthy' AS result;
  END IF;
END //
DELIMITER ;
CALL sp_stock_status(3);
CALL sp_stock_status(14);
CALL sp_stock_status(999);

-- Q10
DROP PROCEDURE IF EXISTS sp_delivery_fee;
DELIMITER //
CREATE PROCEDURE sp_delivery_fee(IN p_amount DECIMAL(10,2), IN p_member TINYINT, OUT p_fee INT)
BEGIN
  CASE
    WHEN p_member = 1 OR p_amount >= 500 THEN SET p_fee = 0;
    WHEN p_amount >= 200 THEN SET p_fee = 25;
    ELSE SET p_fee = 40;
  END CASE;
END //
DELIMITER ;
CALL sp_delivery_fee(150, 0, @a);
CALL sp_delivery_fee(300, 0, @b);
CALL sp_delivery_fee(100, 1, @c);
SELECT @a, @b, @c;

-- Q11
DROP PROCEDURE IF EXISTS sp_add_customer;
DELIMITER //
CREATE PROCEDURE sp_add_customer(IN p_id INT, IN p_name VARCHAR(60), IN p_city VARCHAR(30))
BEGIN
  INSERT INTO customers (customer_id, full_name, city, signup_date) VALUES (p_id, p_name, p_city, CURDATE());
  SELECT * FROM customers WHERE customer_id = p_id;
END //
DELIMITER ;
CALL sp_add_customer(30, 'Nitin Arora', 'Kanpur');

-- Q12
DROP PROCEDURE IF EXISTS sp_restock;
DELIMITER //
CREATE PROCEDURE sp_restock(IN p_id INT, IN p_qty INT)
BEGIN
  IF p_qty IS NULL OR p_qty <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity must be positive';
  END IF;
  UPDATE products SET stock_qty = stock_qty + p_qty WHERE product_id = p_id;
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product not found';
  END IF;
END //
DELIMITER ;
CALL sp_restock(3, 50);
SELECT stock_qty FROM products WHERE product_id = 3;

-- Q13
-- CALL sp_restock(3, -5);   -- fails on purpose

-- Q14
DROP PROCEDURE IF EXISTS sp_numbers;
DELIMITER //
CREATE PROCEDURE sp_numbers(IN p_n INT)
BEGIN
  DECLARE i INT DEFAULT 1;
  DECLARE v_list VARCHAR(500) DEFAULT '';
  WHILE i <= p_n DO
    SET v_list = CONCAT_WS(',', NULLIF(v_list, ''), i);
    SET i = i + 1;
  END WHILE;
  SELECT v_list;
END //
DELIMITER ;
CALL sp_numbers(10);

-- Q15
DROP PROCEDURE IF EXISTS sp_savings_plan;
DELIMITER //
CREATE PROCEDURE sp_savings_plan(IN p_target DECIMAL(10,2), IN p_monthly DECIMAL(10,2))
BEGIN
  DECLARE v_total DECIMAL(10,2) DEFAULT 0;
  DECLARE v_months INT DEFAULT 0;
  REPEAT
    SET v_total = v_total + p_monthly;
    SET v_months = v_months + 1;
  UNTIL v_total >= p_target END REPEAT;
  SELECT v_months AS months_needed;
END //
DELIMITER ;
CALL sp_savings_plan(10000, 1500);

-- Q16
DROP PROCEDURE IF EXISTS sp_even_numbers;
DELIMITER //
CREATE PROCEDURE sp_even_numbers(IN p_n INT)
BEGIN
  DECLARE i INT DEFAULT 0;
  DECLARE v_list VARCHAR(500) DEFAULT '';
  my_loop: LOOP
    SET i = i + 1;
    IF i > p_n THEN LEAVE my_loop; END IF;
    IF MOD(i, 2) = 1 THEN ITERATE my_loop; END IF;
    SET v_list = CONCAT_WS(',', NULLIF(v_list, ''), i);
  END LOOP;
  SELECT v_list;
END //
DELIMITER ;
CALL sp_even_numbers(20);

-- Q17
DROP PROCEDURE IF EXISTS sp_member_upgrade;
DELIMITER //
CREATE PROCEDURE sp_member_upgrade()
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_id INT;
  DECLARE cur CURSOR FOR
    SELECT customer_id FROM orders WHERE status = 'Delivered' GROUP BY customer_id HAVING COUNT(*) >= 4;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO v_id;
    IF v_done = 1 THEN LEAVE read_loop; END IF;
    UPDATE customers SET is_member = 1 WHERE customer_id = v_id;
  END LOOP;
  CLOSE cur;
  SELECT COUNT(*) AS members FROM customers WHERE is_member = 1;
END //
DELIMITER ;
CALL sp_member_upgrade();

-- Q18
DROP PROCEDURE IF EXISTS sp_city_report;
DELIMITER //
CREATE PROCEDURE sp_city_report()
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_city VARCHAR(30);
  DECLARE cur CURSOR FOR SELECT DISTINCT city FROM customers ORDER BY city;
  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
  DROP TEMPORARY TABLE IF EXISTS city_report;
  CREATE TEMPORARY TABLE city_report (city VARCHAR(30), customers INT);
  OPEN cur;
  read_loop: LOOP
    FETCH cur INTO v_city;
    IF v_done THEN LEAVE read_loop; END IF;
    INSERT INTO city_report SELECT v_city, COUNT(*) FROM customers WHERE city = v_city;
  END LOOP;
  CLOSE cur;
  SELECT * FROM city_report;
END //
DELIMITER ;
CALL sp_city_report();

-- Q19
DROP PROCEDURE IF EXISTS sp_safe_add_category;
DELIMITER //
CREATE PROCEDURE sp_safe_add_category(IN p_id INT, IN p_name VARCHAR(30))
BEGIN
  DECLARE EXIT HANDLER FOR 1062
    SELECT 'Category already exists' AS result;
  INSERT INTO categories VALUES (p_id, p_name);
  SELECT 'Added' AS result;
END //
DELIMITER ;
CALL sp_safe_add_category(9, 'Frozen');
CALL sp_safe_add_category(9, 'Frozen');

-- Q20
DROP PROCEDURE IF EXISTS sp_logged_insert;
DELIMITER //
CREATE PROCEDURE sp_logged_insert(IN p_id INT, IN p_name VARCHAR(30))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    GET DIAGNOSTICS CONDITION 1 @msg = MESSAGE_TEXT;
    INSERT INTO error_log (source, message) VALUES ('sp_logged_insert', @msg);
    SELECT 'Failed, see error_log' AS result;
  END;
  INSERT INTO categories VALUES (p_id, p_name);
END //
DELIMITER ;
CALL sp_logged_insert(1, 'Fruits');
SELECT source, message FROM error_log;

-- Q21
DROP PROCEDURE IF EXISTS sp_strict_add;
DELIMITER //
CREATE PROCEDURE sp_strict_add(IN p_id INT, IN p_name VARCHAR(30))
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    INSERT INTO error_log (source, message) VALUES ('sp_strict_add', 'insert failed');
    RESIGNAL;
  END;
  INSERT INTO categories VALUES (p_id, p_name);
END //
DELIMITER ;
-- The next call fails on purpose, after writing to the log
SELECT 'procedure created' AS status;

-- Q22
-- CALL sp_strict_add(1, 'Fruits');   -- fails on purpose

-- Q23
DROP PROCEDURE IF EXISTS sp_wallet_transfer;
DELIMITER //
CREATE PROCEDURE sp_wallet_transfer(IN p_from INT, IN p_to INT, IN p_amount DECIMAL(10,2))
BEGIN
  DECLARE v_balance DECIMAL(10,2);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  IF p_amount IS NULL OR p_amount <= 0 OR p_from = p_to THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Invalid transfer';
  END IF;
  START TRANSACTION;
  SELECT balance INTO v_balance FROM wallets WHERE customer_id = p_from FOR UPDATE;
  IF v_balance IS NULL OR v_balance < p_amount THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance';
  END IF;
  UPDATE wallets SET balance = balance - p_amount WHERE customer_id = p_from;
  UPDATE wallets SET balance = balance + p_amount WHERE customer_id = p_to;
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Receiver has no wallet';
  END IF;
  COMMIT;
END //
DELIMITER ;
CALL sp_wallet_transfer(1, 2, 300);
SELECT * FROM wallets;

-- Q24
-- CALL sp_wallet_transfer(2, 1, 100000);   -- fails on purpose

-- Q25
-- Money must not vanish when the receiver does not exist
-- CALL sp_wallet_transfer(1, 99, 50);   -- fails on purpose

-- Q26
DROP PROCEDURE IF EXISTS sp_place_order;
DELIMITER //
CREATE PROCEDURE sp_place_order(IN p_order INT, IN p_customer INT, IN p_product INT, IN p_qty INT, IN p_mode VARCHAR(10))
BEGIN
  DECLARE v_price DECIMAL(8,2);
  DECLARE v_item INT;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  IF p_qty IS NULL OR p_qty <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity must be positive';
  END IF;
  START TRANSACTION;
  UPDATE products SET stock_qty = stock_qty - p_qty
   WHERE product_id = p_product AND stock_qty >= p_qty;
  IF ROW_COUNT() = 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough stock';
  END IF;
  SELECT price INTO v_price FROM products WHERE product_id = p_product;
  INSERT INTO orders VALUES (p_order, p_customer, NULL, NOW(), 'Placed', NULL);
  -- practice only: a real system would use AUTO_INCREMENT for these IDs
  SELECT MAX(item_id) + 1 INTO v_item FROM order_items;
  INSERT INTO order_items VALUES (v_item, p_order, p_product, p_qty, v_price);
  INSERT INTO payments VALUES (p_order, p_order, p_mode, v_price * p_qty, 'Pending');
  COMMIT;
END //
DELIMITER ;
CALL sp_place_order(61, 1, 16, 2, 'UPI');
SELECT * FROM order_items WHERE order_id = 61;

-- Q27
DROP PROCEDURE IF EXISTS sp_cancel_order;
DELIMITER //
CREATE PROCEDURE sp_cancel_order(IN p_order INT)
BEGIN
  DECLARE v_status VARCHAR(15);
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;
  START TRANSACTION;
  SELECT status INTO v_status FROM orders WHERE order_id = p_order FOR UPDATE;
  IF v_status IS NULL OR v_status <> 'Placed' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only placed orders can be cancelled';
  END IF;
  UPDATE products p JOIN order_items i ON i.product_id = p.product_id
     SET p.stock_qty = p.stock_qty + i.quantity
   WHERE i.order_id = p_order;
  UPDATE orders SET status = 'Cancelled' WHERE order_id = p_order;
  UPDATE payments SET payment_status = 'Refunded' WHERE order_id = p_order;
  COMMIT;
END //
DELIMITER ;
CALL sp_cancel_order(61);
SELECT status FROM orders WHERE order_id = 61;

-- Q28
DROP PROCEDURE IF EXISTS sp_sorted_products;
DELIMITER //
CREATE PROCEDURE sp_sorted_products(IN p_column VARCHAR(20), IN p_dir VARCHAR(4))
BEGIN
  IF p_column NOT IN ('price','product_name','stock_qty') OR p_dir NOT IN ('ASC','DESC') THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Sort option not allowed';
  END IF;
  SET @sql = CONCAT('SELECT product_name, price, stock_qty FROM products ORDER BY ', p_column, ' ', p_dir, ' LIMIT 5');
  PREPARE stmt FROM @sql;
  EXECUTE stmt;
  DEALLOCATE PREPARE stmt;
END //
DELIMITER ;
CALL sp_sorted_products('price', 'DESC');

-- Q29
DROP PROCEDURE IF EXISTS sp_page;
DELIMITER //
CREATE PROCEDURE sp_page(IN p_page INT, IN p_size INT)
BEGIN
  DECLARE v_offset INT DEFAULT (GREATEST(p_page, 1) - 1) * p_size;
  SELECT product_id, product_name FROM products ORDER BY product_id LIMIT v_offset, p_size;
END //
DELIMITER ;
CALL sp_page(2, 5);

-- Q30
DROP PROCEDURE IF EXISTS sp_team;
DELIMITER //
CREATE PROCEDURE sp_team(IN p_manager INT)
BEGIN
  WITH RECURSIVE t AS (
    SELECT emp_id, emp_name FROM employees WHERE emp_id = p_manager
    UNION ALL
    SELECT e.emp_id, e.emp_name FROM employees e JOIN t ON e.manager_id = t.emp_id)
  SELECT * FROM t;
END //
DELIMITER ;
CALL sp_team(2);

-- Q31
DROP PROCEDURE IF EXISTS sp_factorial;
DELIMITER //
CREATE PROCEDURE sp_factorial(IN p_n INT, OUT p_result BIGINT)
BEGIN
  DECLARE v_prev BIGINT;
  IF p_n <= 1 THEN
    SET p_result = 1;
  ELSE
    CALL sp_factorial(p_n - 1, v_prev);
    SET p_result = p_n * v_prev;
  END IF;
END //
DELIMITER ;
SET SESSION max_sp_recursion_depth = 20;
CALL sp_factorial(5, @f);
SELECT @f;

-- Q32
DROP FUNCTION IF EXISTS fn_with_tax;
DELIMITER //
CREATE FUNCTION fn_with_tax(p_amount DECIMAL(10,2))
RETURNS DECIMAL(10,2)
DETERMINISTIC
RETURN ROUND(p_amount * 1.18, 2); //
DELIMITER ;
SELECT product_name, price, fn_with_tax(price) AS with_tax FROM products LIMIT 5;

-- Q33
DROP FUNCTION IF EXISTS fn_first_name;
DELIMITER //
CREATE FUNCTION fn_first_name(p_name VARCHAR(60))
RETURNS VARCHAR(60)
DETERMINISTIC
RETURN SUBSTRING_INDEX(TRIM(p_name), ' ', 1); //
DELIMITER ;
SELECT fn_first_name(full_name) FROM customers LIMIT 5;

-- Q34
DROP FUNCTION IF EXISTS fn_mask_phone;
DELIMITER //
CREATE FUNCTION fn_mask_phone(p_phone VARCHAR(15))
RETURNS VARCHAR(15)
DETERMINISTIC
RETURN IF(p_phone IS NULL, 'Not given', CONCAT('******', RIGHT(p_phone, 4))); //
DELIMITER ;
SELECT full_name, fn_mask_phone(phone) FROM customers LIMIT 8;

-- Q35
DROP FUNCTION IF EXISTS fn_price_band;
DELIMITER //
CREATE FUNCTION fn_price_band(p_price DECIMAL(8,2))
RETURNS VARCHAR(10)
DETERMINISTIC
BEGIN
  IF p_price < 50 THEN RETURN 'Budget';
  ELSEIF p_price <= 150 THEN RETURN 'Regular';
  END IF;
  RETURN 'Premium';
END //
DELIMITER ;
SELECT fn_price_band(price) AS band, COUNT(*) FROM products GROUP BY band;

-- Q36
DROP FUNCTION IF EXISTS fn_order_total;
DELIMITER //
CREATE FUNCTION fn_order_total(p_order INT)
RETURNS DECIMAL(10,2)
NOT DETERMINISTIC READS SQL DATA
RETURN (SELECT COALESCE(SUM(quantity * unit_price), 0) FROM order_items WHERE order_id = p_order); //
DELIMITER ;
SELECT order_id, fn_order_total(order_id) AS total FROM orders WHERE fn_order_total(order_id) > 1000;

-- Q37
DROP FUNCTION IF EXISTS fn_tier;
DELIMITER //
CREATE FUNCTION fn_tier(p_customer INT)
RETURNS VARCHAR(10)
NOT DETERMINISTIC READS SQL DATA
BEGIN
  DECLARE v_spend DECIMAL(10,2);
  SELECT COALESCE(SUM(p.amount), 0) INTO v_spend
    FROM orders o JOIN payments p USING (order_id)
   WHERE o.customer_id = p_customer AND p.payment_status = 'Success';
  RETURN CASE WHEN v_spend >= 2000 THEN 'Gold' WHEN v_spend >= 1000 THEN 'Silver' ELSE 'Bronze' END;
END //
DELIMITER ;
SELECT fn_tier(customer_id) AS tier, COUNT(*) FROM customers GROUP BY tier;

-- Q38
DROP FUNCTION IF EXISTS fn_working_days;
DELIMITER //
CREATE FUNCTION fn_working_days(p_start DATE, p_end DATE)
RETURNS INT
DETERMINISTIC
BEGIN
  DECLARE v_day DATE DEFAULT p_start;
  DECLARE v_count INT DEFAULT 0;
  WHILE v_day <= p_end DO
    IF DAYOFWEEK(v_day) <> 1 THEN SET v_count = v_count + 1; END IF;
    SET v_day = v_day + INTERVAL 1 DAY;
  END WHILE;
  RETURN v_count;
END //
DELIMITER ;
SELECT fn_working_days('2026-12-01', '2026-12-31') AS days;

-- Q39
DROP FUNCTION IF EXISTS fn_valid_email;
DELIMITER //
CREATE FUNCTION fn_valid_email(p_email VARCHAR(80))
RETURNS TINYINT
DETERMINISTIC
RETURN IFNULL(p_email REGEXP '^[A-Za-z0-9._-]+@[A-Za-z0-9.-]+[.][A-Za-z]+$', 0); //
DELIMITER ;
SELECT fn_valid_email('a@b.com') AS good, fn_valid_email('a#b.com') AS bad, fn_valid_email(NULL) AS missing;

-- Q40
SHOW PROCEDURE STATUS WHERE Db = 'freshbasket';
SHOW FUNCTION STATUS WHERE Db = 'freshbasket';

-- Q41
SHOW CREATE PROCEDURE sp_wallet_transfer;
SELECT routine_name, routine_type, sql_data_access, is_deterministic
  FROM information_schema.routines WHERE routine_schema = 'freshbasket';

-- Q42
ALTER PROCEDURE sp_all_products COMMENT 'Lists names and prices' SQL SECURITY INVOKER;

-- Q43
DROP USER IF EXISTS 'clerk'@'localhost';
CREATE USER 'clerk'@'localhost' IDENTIFIED BY 'Practice#2026';
GRANT EXECUTE ON PROCEDURE freshbasket.sp_restock TO 'clerk'@'localhost';
SHOW GRANTS FOR 'clerk'@'localhost';

-- Q44
-- DROP FUNCTION IF EXISTS fn_broken;
-- DELIMITER //
-- CREATE FUNCTION fn_broken() RETURNS INT DETERMINISTIC
-- BEGIN
--   COMMIT;
--   RETURN 1;
-- END //
-- DELIMITER ;

-- Q45
DROP PROCEDURE IF EXISTS sp_numbers;
DROP FUNCTION IF EXISTS fn_first_name;

