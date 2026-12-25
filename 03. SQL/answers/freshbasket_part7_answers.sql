-- FreshBasket Part 7: answer key
-- Run freshbasket_setup.sql, freshbasket_part7_setup.sql, then these in order.
-- Calls that are MEANT to fail are commented out; remove the dashes to see the error.
USE freshbasket;

-- Q1
DROP TRIGGER IF EXISTS trg_customer_clean;
DELIMITER //
CREATE TRIGGER trg_customer_clean BEFORE INSERT ON customers
FOR EACH ROW SET NEW.full_name = TRIM(NEW.full_name), NEW.email = LOWER(TRIM(NEW.email)) //
DELIMITER ;
INSERT INTO customers (customer_id, full_name, email, city, signup_date) VALUES (31, '  Isha Gill ', 'ISHA@Gmail.com', 'Delhi', '2026-12-25');
SELECT full_name, email FROM customers WHERE customer_id = 31;

-- Q2
DROP TRIGGER IF EXISTS trg_rider_salary_min;
DELIMITER //
CREATE TRIGGER trg_rider_salary_min BEFORE INSERT ON riders
FOR EACH ROW BEGIN
  IF NEW.monthly_salary < 15000 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Salary is below the company minimum';
  END IF;
END //
DELIMITER ;
-- INSERT INTO riders VALUES (10, 'Test Rider', 'Pune', 'Bike', 9000, NULL);   -- fails on purpose

-- Q3
DROP TRIGGER IF EXISTS trg_order_time;
DELIMITER //
CREATE TRIGGER trg_order_time BEFORE INSERT ON orders
FOR EACH ROW BEGIN
  IF NEW.order_time > NOW() + INTERVAL 5 MINUTE THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order time cannot be in the future';
  END IF;
END //
DELIMITER ;
-- INSERT INTO orders VALUES (70, 1, NULL, '2030-01-01 10:00', 'Placed', NULL);   -- fails on purpose

-- Q4
DROP TRIGGER IF EXISTS trg_item_price;
DELIMITER //
CREATE TRIGGER trg_item_price BEFORE INSERT ON order_items
FOR EACH ROW SET NEW.unit_price = (SELECT price FROM products WHERE product_id = NEW.product_id) //
DELIMITER ;
INSERT INTO order_items VALUES (500, 60, 9, 1, 0);
SELECT * FROM order_items WHERE item_id = 500;

-- Q5
DROP TRIGGER IF EXISTS trg_stock_check;
DELIMITER //
CREATE TRIGGER trg_stock_check BEFORE INSERT ON order_items
FOR EACH ROW BEGIN
  DECLARE v_stock INT;
  SELECT stock_qty INTO v_stock FROM products WHERE product_id = NEW.product_id FOR UPDATE;
  IF v_stock < NEW.quantity THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough stock';
  END IF;
END //
DELIMITER ;
-- INSERT INTO order_items VALUES (501, 60, 3, 1, 0);   -- fails on purpose

-- Q6
DROP TRIGGER IF EXISTS trg_stock_reduce;
DELIMITER //
CREATE TRIGGER trg_stock_reduce AFTER INSERT ON order_items
FOR EACH ROW UPDATE products SET stock_qty = stock_qty - NEW.quantity WHERE product_id = NEW.product_id //
DELIMITER ;
INSERT INTO order_items VALUES (502, 60, 16, 3, 0);
SELECT stock_qty FROM products WHERE product_id = 16;

-- Q7
DROP TRIGGER IF EXISTS trg_welcome_log;
DELIMITER //
CREATE TRIGGER trg_welcome_log AFTER INSERT ON customers
FOR EACH ROW INSERT INTO activity_log (message) VALUES (CONCAT('New customer: ', NEW.full_name)) //
DELIMITER ;
INSERT INTO customers (customer_id, full_name, city, signup_date) VALUES (32, 'Yash Bedi', 'Pune', '2026-12-25');
SELECT message FROM activity_log;

-- Q8
DROP TRIGGER IF EXISTS trg_product_count_up;
DELIMITER //
CREATE TRIGGER trg_product_count_up AFTER INSERT ON products
FOR EACH ROW BEGIN
  INSERT INTO product_stats VALUES (NEW.category_id, 1)
  ON DUPLICATE KEY UPDATE product_count = product_count + 1;
END //
DELIMITER ;
INSERT INTO products (product_id, product_name, category_id, price, stock_qty) VALUES (50, 'Guava 500g', 1, 70, 25);
SELECT * FROM product_stats WHERE category_id = 1;

-- Q9
DROP TRIGGER IF EXISTS trg_updated_at;
DELIMITER //
CREATE TRIGGER trg_updated_at BEFORE UPDATE ON products
FOR EACH ROW SET NEW.updated_at = NOW() //
DELIMITER ;
UPDATE products SET stock_qty = 90 WHERE product_id = 1;
SELECT stock_qty, updated_at FROM products WHERE product_id = 1;

-- Q10
DROP TRIGGER IF EXISTS trg_price_guard;
DELIMITER //
CREATE TRIGGER trg_price_guard BEFORE UPDATE ON products
FOR EACH ROW BEGIN
  IF NEW.price > OLD.price * 1.5 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Price rise above 50 percent needs approval';
  END IF;
END //
DELIMITER ;
-- UPDATE products SET price = price * 3 WHERE product_id = 1;   -- fails on purpose

-- Q11
DROP TRIGGER IF EXISTS trg_status_guard;
DELIMITER //
CREATE TRIGGER trg_status_guard BEFORE UPDATE ON orders
FOR EACH ROW BEGIN
  IF OLD.status IN ('Delivered','Cancelled') AND NEW.status <> OLD.status THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A closed order cannot change status';
  END IF;
END //
DELIMITER ;
-- UPDATE orders SET status = 'Placed' WHERE order_id = 1;   -- fails on purpose

-- Q12
DROP TRIGGER IF EXISTS trg_stock_floor;
DELIMITER //
CREATE TRIGGER trg_stock_floor BEFORE UPDATE ON products
FOR EACH ROW SET NEW.stock_qty = GREATEST(NEW.stock_qty, 0) //
DELIMITER ;
UPDATE products SET stock_qty = -10 WHERE product_id = 2;
SELECT stock_qty FROM products WHERE product_id = 2;

-- Q13
DROP TRIGGER IF EXISTS trg_price_audit;
DELIMITER //
CREATE TRIGGER trg_price_audit AFTER UPDATE ON products
FOR EACH ROW BEGIN
  IF NOT (OLD.price <=> NEW.price) THEN
    INSERT INTO price_audit (product_id, old_price, new_price, changed_by)
    VALUES (OLD.product_id, OLD.price, NEW.price, CURRENT_USER());
  END IF;
END //
DELIMITER ;
UPDATE products SET price = price + 5 WHERE category_id = 2;
UPDATE products SET stock_qty = 5 WHERE product_id = 1;
SELECT product_id, old_price, new_price FROM price_audit;

-- Q14
DROP TRIGGER IF EXISTS trg_reorder;
DELIMITER //
CREATE TRIGGER trg_reorder AFTER UPDATE ON products
FOR EACH ROW BEGIN
  IF NEW.stock_qty < 10 AND OLD.stock_qty >= 10 THEN
    REPLACE INTO reorder_alerts (product_id, stock_left) VALUES (NEW.product_id, NEW.stock_qty);
  ELSEIF NEW.stock_qty >= 10 THEN
    DELETE FROM reorder_alerts WHERE product_id = NEW.product_id;
  END IF;
END //
DELIMITER ;
UPDATE products SET stock_qty = 4 WHERE product_id = 4;
SELECT product_id, stock_left FROM reorder_alerts;

-- Q15
DROP TRIGGER IF EXISTS trg_cancel_restock;
DELIMITER //
CREATE TRIGGER trg_cancel_restock AFTER UPDATE ON orders
FOR EACH ROW BEGIN
  IF NEW.status = 'Cancelled' AND OLD.status = 'Placed' THEN
    UPDATE products p
      JOIN (SELECT product_id, SUM(quantity) AS qty FROM order_items WHERE order_id = NEW.order_id GROUP BY product_id) i
        ON i.product_id = p.product_id
       SET p.stock_qty = p.stock_qty + i.qty;
    UPDATE payments SET payment_status = 'Refunded' WHERE order_id = NEW.order_id;
  END IF;
END //
DELIMITER ;
UPDATE orders SET status = 'Cancelled' WHERE order_id = 59;
SELECT payment_status FROM payments WHERE order_id = 59;

-- Q16
DROP TRIGGER IF EXISTS trg_protect_member;
DELIMITER //
CREATE TRIGGER trg_protect_member BEFORE DELETE ON customers
FOR EACH ROW BEGIN
  IF OLD.is_member = 1 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Members cannot be deleted directly';
  END IF;
END //
DELIMITER ;
-- DELETE FROM customers WHERE customer_id = 12;   -- fails on purpose

-- Q17
DROP TRIGGER IF EXISTS trg_protect_payment;
DELIMITER //
CREATE TRIGGER trg_protect_payment BEFORE DELETE ON payments
FOR EACH ROW BEGIN
  IF OLD.payment_status = 'Success' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Successful payments must be kept';
  END IF;
END //
DELIMITER ;
-- DELETE FROM payments WHERE order_id = 1;   -- fails on purpose

-- Q18
DROP TRIGGER IF EXISTS trg_review_archive;
DELIMITER //
CREATE TRIGGER trg_review_archive BEFORE DELETE ON reviews
FOR EACH ROW INSERT INTO deleted_reviews_archive (review_id, product_id, review_text) VALUES (OLD.review_id, OLD.product_id, OLD.review_text) //
DELIMITER ;
DELETE FROM reviews WHERE review_id = 2;
SELECT review_id, review_text FROM deleted_reviews_archive;

-- Q19
DROP TRIGGER IF EXISTS trg_product_count_down;
DELIMITER //
CREATE TRIGGER trg_product_count_down AFTER DELETE ON products
FOR EACH ROW UPDATE product_stats SET product_count = product_count - 1 WHERE category_id = OLD.category_id //
DELIMITER ;
DELETE FROM products WHERE product_id = 50;
SELECT * FROM product_stats WHERE category_id = 1;

-- Q20
DROP TRIGGER IF EXISTS trg_review_log;
DELIMITER //
CREATE TRIGGER trg_review_log AFTER DELETE ON reviews
FOR EACH ROW INSERT INTO activity_log (message) VALUES (CONCAT('Review ', OLD.review_id, ' deleted by ', CURRENT_USER())) //
DELIMITER ;
DELETE FROM reviews WHERE review_id = 3;
SELECT message FROM activity_log ORDER BY id DESC LIMIT 1;

-- Q21
DROP TRIGGER IF EXISTS trg_price_message;
DELIMITER //
CREATE TRIGGER trg_price_message AFTER UPDATE ON products
FOR EACH ROW FOLLOWS trg_price_audit
BEGIN
  IF NEW.price <> OLD.price THEN
    INSERT INTO activity_log (message) VALUES (CONCAT('Price changed: ', NEW.product_name));
  END IF;
END //
DELIMITER ;
SELECT trigger_name, action_order FROM information_schema.triggers
 WHERE trigger_schema = 'freshbasket' AND event_object_table = 'products' AND action_timing = 'AFTER' AND event_manipulation = 'UPDATE'
 ORDER BY action_order;

-- Q22
-- One trigger per event; REPLACE can fire delete and insert triggers
INSERT INTO activity_log (message) VALUES ('before replace test');
REPLACE INTO reviews VALUES (1, 1, 'Updated by REPLACE');
SELECT message FROM activity_log ORDER BY id;

-- Q23
DROP TRIGGER IF EXISTS trg_self_update;
DELIMITER //
CREATE TRIGGER trg_self_update AFTER INSERT ON reviews
FOR EACH ROW UPDATE reviews SET review_text = 'x' WHERE review_id = NEW.review_id //
DELIMITER ;
-- INSERT INTO reviews VALUES (9, 1, 'test');   -- fails on purpose

-- Q24
DROP TRIGGER IF EXISTS trg_self_update;
SHOW TRIGGERS;

-- Q25
SHOW CREATE TRIGGER trg_price_audit;

