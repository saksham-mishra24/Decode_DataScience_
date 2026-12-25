# ðŸ“’ Part 6: Stored Procedures & Functions â€” Backend Automation Lab (45 Missions + Interview)

> **Setup:** Pehle [`freshbasket_setup.sql`](../setup/freshbasket_setup.sql), phir [`freshbasket_part3_setup.sql`](../setup/freshbasket_part3_setup.sql), phir [`freshbasket_part6_setup.sql`](../setup/freshbasket_part6_setup.sql) run karo (`wallets` aur `error_log` add hote hain).  
> **Answer Key File:** [`freshbasket_part6_answers.sql`](../answers/freshbasket_part6_answers.sql)  
> *Note: Routine banane se pehle `DELIMITER //` lagana zaroori hai taaki andar ke `;` query ko beech mein na tod dein.*

> **ðŸ’¬ Maya:** *"Week 6! Roz-roz ek hi query type karne ki jagah hum database mein reusable buttons (`CALL sp_name()`) aur custom formulas (`FUNCTION`) save karenge!"*

---

## Chapter 28: Procedures & Parameters (`IN`, `OUT`, `INOUT`)

- **Q1 (`S`)** Product list dikhane wala `sp_all_products` procedure banao aur call karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_all_products;
  DELIMITER //
  CREATE PROCEDURE sp_all_products()
  SELECT product_name, price FROM products; //
  DELIMITER ;
  CALL sp_all_products();
  ```
  </details>

- **Q2 (`S`)** Ek dashboard procedure `sp_dashboard` banao jo customer count aur orders by status dono return kare (`BEGIN ... END`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_dashboard;
  DELIMITER //
  CREATE PROCEDURE sp_dashboard()
  BEGIN
    SELECT COUNT(*) AS customers FROM customers;
    SELECT status, COUNT(*) AS orders_count FROM orders GROUP BY status;
  END //
  DELIMITER ;
  CALL sp_dashboard();
  ```
  </details>

- **Q3 (`S`)** Kisi bhi city ke customers dikhane wala `sp_customers_in_city(IN p_city)` banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_customers_in_city;
  DELIMITER //
  CREATE PROCEDURE sp_customers_in_city(IN p_city VARCHAR(30))
  SELECT full_name, phone FROM customers WHERE city = p_city; //
  DELIMITER ;
  CALL sp_customers_in_city('Kanpur');
  ```
  </details>

- **Q4 (`B`)** Min aur Max price range wale products dikhane wala procedure banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_products_between;
  DELIMITER //
  CREATE PROCEDURE sp_products_between(IN p_min DECIMAL(8,2), IN p_max DECIMAL(8,2))
  SELECT product_name, price FROM products WHERE price BETWEEN p_min AND p_max ORDER BY price; //
  DELIMITER ;
  CALL sp_products_between(50, 100);
  ```
  </details>

- **Q5 (`B`)** `OUT` parameter mein customer ka order count wapas bhejo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_order_count;
  DELIMITER //
  CREATE PROCEDURE sp_order_count(IN p_customer INT, OUT p_count INT)
  SELECT COUNT(*) INTO p_count FROM orders WHERE customer_id = p_customer; //
  DELIMITER ;
  CALL sp_order_count(4, @n);
  SELECT @n;
  ```
  </details>

- **Q6 (`B`)** `INOUT` variable mein 18% tax add karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_apply_tax;
  DELIMITER //
  CREATE PROCEDURE sp_apply_tax(INOUT p_amount DECIMAL(10,2))
  SET p_amount = p_amount * 1.18; //
  DELIMITER ;
  SET @bill = 500;
  CALL sp_apply_tax(@bill);
  SELECT @bill;
  ```
  </details>

- **Q7 (`I`)** Ek category ka product count aur average price dono `OUT` parameters mein return karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_category_stats;
  DELIMITER //
  CREATE PROCEDURE sp_category_stats(IN p_cat INT, OUT p_items INT, OUT p_avg DECIMAL(8,2))
  SELECT COUNT(*), AVG(price) INTO p_items, p_avg FROM products WHERE category_id = p_cat; //
  DELIMITER ;
  CALL sp_category_stats(3, @i, @a);
  SELECT @i, @a;
  ```
  </details>

- **Q8 (`I`)** Word se products search karo; agar `NULL` pass ho toh sab kuch dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_search;
  DELIMITER //
  CREATE PROCEDURE sp_search(IN p_word VARCHAR(30))
  SELECT product_name FROM products WHERE product_name LIKE CONCAT('%', IFNULL(p_word, ''), '%'); //
  DELIMITER ;
  CALL sp_search('butter');
  CALL sp_search(NULL);
  ```
  </details>

---

## Chapter 29: Variables, Conditions & Validation (`DECLARE`, `IF`, `CASE`, `SIGNAL`)

- **Q9 (`B`)** Product ka stock status (`No such product`, `Out of stock`, `Low`, `Healthy`) report karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_stock_status;
  DELIMITER //
  CREATE PROCEDURE sp_stock_status(IN p_id INT)
  BEGIN
    DECLARE v_stock INT;
    SELECT stock_qty INTO v_stock FROM products WHERE product_id = p_id;
    IF v_stock IS NULL THEN SELECT 'No such product' AS result;
    ELSEIF v_stock = 0 THEN SELECT 'Out of stock' AS result;
    ELSEIF v_stock < 20 THEN SELECT 'Low' AS result;
    ELSE SELECT 'Healthy' AS result;
    END IF;
  END //
  DELIMITER ;
  CALL sp_stock_status(3);
  ```
  </details>

- **Q10 (`I`)** `CASE` statement se delivery fee nikalo: member ya â‚¹500+ â†’ 0, â‚¹200+ â†’ 25, warna 40.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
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
  CALL sp_delivery_fee(300, 0, @b);
  SELECT @b;
  ```
  </details>

- **Q11 (`B`)** Aaj ki date (`CURDATE()`) ke saath naya customer register karo aur nayi row dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_add_customer;
  DELIMITER //
  CREATE PROCEDURE sp_add_customer(IN p_id INT, IN p_name VARCHAR(60), IN p_city VARCHAR(30))
  BEGIN
    INSERT INTO customers (customer_id, full_name, city, signup_date) VALUES (p_id, p_name, p_city, CURDATE());
    SELECT * FROM customers WHERE customer_id = p_id;
  END //
  DELIMITER ;
  CALL sp_add_customer(30, 'Nitin Arora', 'Kanpur');
  ```
  </details>

- **Q12 (`I`)** Product restock karo, par galat quantity ya unknown ID par `SIGNAL` error phenko!
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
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
  ```
  </details>

- **Q13 (`B`)** `-5` units ke saath restock call karke error dekho.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  -- CALL sp_restock(3, -5);
  ```
  </details>

---

## Chapter 30: Loops & Cursors

- **Q14 (`B`)** `WHILE` loop se `1,2,...,n` text banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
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
  ```
  </details>

- **Q15 (`I`)** `REPEAT` loop se batao â‚¹1,500/month bachakar â‚¹10,000 kitne mahino mein honge.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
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
  ```
  </details>

- **Q16 (`I`)** `LOOP`, `LEAVE`, aur `ITERATE` se `n` tak ke even numbers dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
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
  ```
  </details>

- **Q17 (`C`)** Cursor se 4+ delivered orders wale har customer ko ek-ek karke member banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_member_upgrade;
  DELIMITER //
  CREATE PROCEDURE sp_member_upgrade()
  BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_id INT;
    DECLARE cur CURSOR FOR SELECT customer_id FROM orders WHERE status = 'Delivered' GROUP BY customer_id HAVING COUNT(*) >= 4;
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
  ```
  </details>

- **Q18 (`C`)** Cursor aur temporary table se city-wise customer report banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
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
  ```
  </details>

---

## Chapter 31: Error Handling (`HANDLER`, `GET DIAGNOSTICS`, `RESIGNAL`)

- **Q19 (`I`)** Duplicate category (error 1062) par friendly message dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_safe_add_category;
  DELIMITER //
  CREATE PROCEDURE sp_safe_add_category(IN p_id INT, IN p_name VARCHAR(30))
  BEGIN
    DECLARE EXIT HANDLER FOR 1062 SELECT 'Category already exists' AS result;
    INSERT INTO categories VALUES (p_id, p_name);
    SELECT 'Added' AS result;
  END //
  DELIMITER ;
  CALL sp_safe_add_category(9, 'Frozen');
  CALL sp_safe_add_category(9, 'Frozen');
  ```
  </details>

- **Q20 (`C`)** Kisi bhi failed insert ka asli error message `error_log` mein record karo (`GET DIAGNOSTICS`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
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
  ```
  </details>

- **Q21â€“Q22 (`C`/`I`)** Failure log karo par `RESIGNAL` se caller ko error bhi bhejo, phir duplicate ID se test karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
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
  -- CALL sp_strict_add(1, 'Fruits');
  ```
  </details>

---

## Chapter 32: Transactions & Real Workflows (All-or-Nothing!)

- **Q23â€“Q25 (`C`/`I`)** Wallets ke beech safe money transfer banao (`START TRANSACTION`, `FOR UPDATE`, `ROLLBACK`), aur over-balance / missing wallet par test karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_wallet_transfer;
  DELIMITER //
  CREATE PROCEDURE sp_wallet_transfer(IN p_from INT, IN p_to INT, IN p_amount DECIMAL(10,2))
  BEGIN
    DECLARE v_balance DECIMAL(10,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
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
  ```
  </details>

- **Q26 (`C`)** Order place karne ka atomic procedure: stock kam karo, phir `orders`, `order_items`, `payments` ek saath save karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_place_order;
  DELIMITER //
  CREATE PROCEDURE sp_place_order(IN p_order INT, IN p_customer INT, IN p_product INT, IN p_qty INT, IN p_mode VARCHAR(10))
  BEGIN
    DECLARE v_price DECIMAL(8,2);
    DECLARE v_item INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    IF p_qty IS NULL OR p_qty <= 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity must be positive'; END IF;
    START TRANSACTION;
    UPDATE products SET stock_qty = stock_qty - p_qty WHERE product_id = p_product AND stock_qty >= p_qty;
    IF ROW_COUNT() = 0 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough stock'; END IF;
    SELECT price INTO v_price FROM products WHERE product_id = p_product;
    INSERT INTO orders VALUES (p_order, p_customer, NULL, NOW(), 'Placed', NULL);
    SELECT MAX(item_id) + 1 INTO v_item FROM order_items;
    INSERT INTO order_items VALUES (v_item, p_order, p_product, p_qty, v_price);
    INSERT INTO payments VALUES (p_order, p_order, p_mode, v_price * p_qty, 'Pending');
    COMMIT;
  END //
  DELIMITER ;
  CALL sp_place_order(61, 1, 16, 2, 'UPI');
  ```
  </details>

- **Q27 (`C`)** Placed order cancel karne ka procedure: stock wapas karo aur payment `'Refunded'` mark karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_cancel_order;
  DELIMITER //
  CREATE PROCEDURE sp_cancel_order(IN p_order INT)
  BEGIN
    DECLARE v_status VARCHAR(15);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION BEGIN ROLLBACK; RESIGNAL; END;
    START TRANSACTION;
    SELECT status INTO v_status FROM orders WHERE order_id = p_order FOR UPDATE;
    IF v_status IS NULL OR v_status <> 'Placed' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Only placed orders can be cancelled'; END IF;
    UPDATE products p JOIN order_items i ON i.product_id = p.product_id SET p.stock_qty = p.stock_qty + i.quantity WHERE i.order_id = p_order;
    UPDATE orders SET status = 'Cancelled' WHERE order_id = p_order;
    UPDATE payments SET payment_status = 'Refunded' WHERE order_id = p_order;
    COMMIT;
  END //
  DELIMITER ;
  CALL sp_cancel_order(61);
  ```
  </details>

---

## Chapter 33: Advanced Procedures (Dynamic SQL, Pagination, Recursion)

- **Q28 (`C`)** User ko sort column aur direction choose karne doâ€”par whitelist check ke saath (SQL injection rokne ke liye!).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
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
  ```
  </details>

- **Q29 (`I`)** Variables ke saath pagination (`LIMIT v_offset, p_size`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_page;
  DELIMITER //
  CREATE PROCEDURE sp_page(IN p_page INT, IN p_size INT)
  BEGIN
    DECLARE v_offset INT DEFAULT (GREATEST(p_page, 1) - 1) * p_size;
    SELECT product_id, product_name FROM products ORDER BY product_id LIMIT v_offset, p_size;
  END //
  DELIMITER ;
  CALL sp_page(2, 5);
  ```
  </details>

- **Q30 (`C`)** Recursive CTE wale procedure se manager aur uski poori team dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_team;
  DELIMITER //
  CREATE PROCEDURE sp_team(IN p_manager INT)
  BEGIN
    WITH RECURSIVE t AS (
      SELECT emp_id, emp_name FROM employees WHERE emp_id = p_manager
      UNION ALL
      SELECT e.emp_id, e.emp_name FROM employees e JOIN t ON e.manager_id = t.emp_id
    )
    SELECT * FROM t;
  END //
  DELIMITER ;
  CALL sp_team(2);
  ```
  </details>

- **Q31 (`C`)** Khud ko call karne wale procedure se factorial nikalo (`max_sp_recursion_depth`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP PROCEDURE IF EXISTS sp_factorial;
  DELIMITER //
  CREATE PROCEDURE sp_factorial(IN p_n INT, OUT p_result BIGINT)
  BEGIN
    DECLARE v_prev BIGINT;
    IF p_n <= 1 THEN SET p_result = 1;
    ELSE CALL sp_factorial(p_n - 1, v_prev); SET p_result = p_n * v_prev;
    END IF;
  END //
  DELIMITER ;
  SET SESSION max_sp_recursion_depth = 20;
  CALL sp_factorial(5, @f);
  SELECT @f;
  ```
  </details>

---

## Chapter 34â€“35: User-Defined Functions & Managing Routines (Q32â€“Q45)

- **Q32â€“Q35 (`S`/`B`)** Custom functions banao: `fn_with_tax` (18%), `fn_first_name`, `fn_mask_phone`, aur `fn_price_band` (`Budget`/`Regular`/`Premium`).
  <details><summary>ðŸ’¡ Answers (Q32â€“Q35)</summary>

  ```sql
  DROP FUNCTION IF EXISTS fn_with_tax;
  DELIMITER //
  CREATE FUNCTION fn_with_tax(p_amount DECIMAL(10,2)) RETURNS DECIMAL(10,2) DETERMINISTIC
  RETURN ROUND(p_amount * 1.18, 2); //
  DELIMITER ;

  DROP FUNCTION IF EXISTS fn_first_name;
  DELIMITER //
  CREATE FUNCTION fn_first_name(p_name VARCHAR(60)) RETURNS VARCHAR(60) DETERMINISTIC
  RETURN SUBSTRING_INDEX(TRIM(p_name), ' ', 1); //
  DELIMITER ;

  DROP FUNCTION IF EXISTS fn_mask_phone;
  DELIMITER //
  CREATE FUNCTION fn_mask_phone(p_phone VARCHAR(15)) RETURNS VARCHAR(15) DETERMINISTIC
  RETURN IF(p_phone IS NULL, 'Not given', CONCAT('******', RIGHT(p_phone, 4))); //
  DELIMITER ;

  DROP FUNCTION IF EXISTS fn_price_band;
  DELIMITER //
  CREATE FUNCTION fn_price_band(p_price DECIMAL(8,2)) RETURNS VARCHAR(10) DETERMINISTIC
  BEGIN
    IF p_price < 50 THEN RETURN 'Budget';
    ELSEIF p_price <= 150 THEN RETURN 'Regular';
    END IF;
    RETURN 'Premium';
  END //
  DELIMITER ;
  ```
  </details>

- **Q36â€“Q39 (`I`/`C`)** `fn_order_total`, `fn_tier` (Gold/Silver/Bronze), `fn_working_days` (Sundays chhodkar), aur `fn_valid_email` banao.
  <details><summary>ðŸ’¡ Answers (Q36â€“Q39)</summary>

  ```sql
  DROP FUNCTION IF EXISTS fn_order_total;
  DELIMITER //
  CREATE FUNCTION fn_order_total(p_order INT) RETURNS DECIMAL(10,2) NOT DETERMINISTIC READS SQL DATA
  RETURN (SELECT COALESCE(SUM(quantity * unit_price), 0) FROM order_items WHERE order_id = p_order); //
  DELIMITER ;

  DROP FUNCTION IF EXISTS fn_tier;
  DELIMITER //
  CREATE FUNCTION fn_tier(p_customer INT) RETURNS VARCHAR(10) NOT DETERMINISTIC READS SQL DATA
  BEGIN
    DECLARE v_spend DECIMAL(10,2);
    SELECT COALESCE(SUM(p.amount), 0) INTO v_spend FROM orders o JOIN payments p USING (order_id) WHERE o.customer_id = p_customer AND p.payment_status = 'Success';
    RETURN CASE WHEN v_spend >= 2000 THEN 'Gold' WHEN v_spend >= 1000 THEN 'Silver' ELSE 'Bronze' END;
  END //
  DELIMITER ;

  DROP FUNCTION IF EXISTS fn_working_days;
  DELIMITER //
  CREATE FUNCTION fn_working_days(p_start DATE, p_end DATE) RETURNS INT DETERMINISTIC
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

  DROP FUNCTION IF EXISTS fn_valid_email;
  DELIMITER //
  CREATE FUNCTION fn_valid_email(p_email VARCHAR(80)) RETURNS TINYINT DETERMINISTIC
  RETURN IFNULL(p_email REGEXP '^[A-Za-z0-9._-]+@[A-Za-z0-9.-]+[.][A-Za-z]+$', 0); //
  DELIMITER ;
  ```
  </details>

- **Q40â€“Q45 (`S`/`B`/`I`/`C`)** Routines list karo, deterministic check karo, comment/invoker add karo, clerk ko `GRANT EXECUTE` do, `COMMIT` in function test karo (reject hota hai!), aur cleanup karo.
  <details><summary>ðŸ’¡ Answers (Q40â€“Q45)</summary>

  ```sql
  SHOW PROCEDURE STATUS WHERE Db = 'freshbasket';
  SHOW FUNCTION STATUS WHERE Db = 'freshbasket';
  SELECT routine_name, routine_type, sql_data_access, is_deterministic FROM information_schema.routines WHERE routine_schema = 'freshbasket';
  ALTER PROCEDURE sp_all_products COMMENT 'Lists names and prices' SQL SECURITY INVOKER;
  DROP USER IF EXISTS 'clerk'@'localhost';
  CREATE USER 'clerk'@'localhost' IDENTIFIED BY 'Practice#2026';
  GRANT EXECUTE ON PROCEDURE freshbasket.sp_restock TO 'clerk'@'localhost';
  DROP PROCEDURE IF EXISTS sp_numbers;
  DROP FUNCTION IF EXISTS fn_first_name;
  ```
  </details>

---

## Chapter 36: Interview Questions (Bol Kar Practice Karo!)
* Procedure aur Function mein kya farak hai?
* Stored procedures ke kya fayde aur nuksan hain?
* Cursors se zyada set-based queries kyun pasand ki jaati hain?
* `SIGNAL` aur `RESIGNAL` mein kya farak hai?
* Variables, cursors, aur handlers ka declaration order kyun matter karta hai?
* Dynamic SQL se SQL injection kaise ho sakta hai?

---
â¬…ï¸ [Part 5: Views & Indexes](05_Part5_Views_Indexes.md) Â· ðŸ  [Home](../README.md) Â· âž¡ï¸ [Part 7: Triggers](07_Part7_Triggers.md)
