# ðŸ“” Part 7: Triggers â€” Database Security Guard (36 Missions + Interview)

> **Setup (Q1â€“Q25):** Pehle [`freshbasket_setup.sql`](../setup/freshbasket_setup.sql), phir [`freshbasket_part7_setup.sql`](../setup/freshbasket_part7_setup.sql) run karo.  
> **Answer Key File:** [`freshbasket_part7_answers.sql`](../answers/freshbasket_part7_answers.sql)  
> **PostgreSQL & SQL Server:** [`part7_postgres.sql`](../answers/part7_postgres.sql) Â· [`part7_sqlserver.sql`](../answers/part7_sqlserver.sql)

> **ðŸ’¬ Maya:** *"Aakhri hafta! **Trigger** ek automatic security guard haiâ€”jaise hi koi table mein `INSERT`, `UPDATE`, ya `DELETE` karta hai, trigger khud-ba-khud chal padta hai. `NEW` matlab aane wali nayi row, aur `OLD` matlab pehle se rakhi purani row!"*

```mermaid
flowchart LR
    E["INSERT / UPDATE / DELETE"] --> B["BEFORE Trigger\n(Data clean ya block karo!)"]
    B --> T["Table Mein Change"]
    T --> A["AFTER Trigger\n(Audit log ya stock update karo!)"]
```

---

## Chapter 37: `BEFORE INSERT` (Clean & Check)

- **Q1 (`S`)** Sign-up names trim karo aur emails lowercase karo save hone se pehle.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_customer_clean;
  DELIMITER //
  CREATE TRIGGER trg_customer_clean BEFORE INSERT ON customers
  FOR EACH ROW SET NEW.full_name = TRIM(NEW.full_name), NEW.email = LOWER(TRIM(NEW.email)) //
  DELIMITER ;
  ```
  </details>

- **Q2 (`B`)** â‚¹15,000 se kam salary wale riders ko reject karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_rider_salary_min;
  DELIMITER //
  CREATE TRIGGER trg_rider_salary_min BEFORE INSERT ON riders
  FOR EACH ROW BEGIN
    IF NEW.monthly_salary < 15000 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Salary is below the company minimum'; END IF;
  END //
  DELIMITER ;
  ```
  </details>

- **Q3 (`B`)** Future date wale orders reject karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_order_time;
  DELIMITER //
  CREATE TRIGGER trg_order_time BEFORE INSERT ON orders
  FOR EACH ROW BEGIN
    IF NEW.order_time > NOW() + INTERVAL 5 MINUTE THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order time cannot be in the future'; END IF;
  END //
  DELIMITER ;
  ```
  </details>

- **Q4 (`I`)** App galat item price bhejti haiâ€”hamesha `products` table se asli price uthao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_item_price;
  DELIMITER //
  CREATE TRIGGER trg_item_price BEFORE INSERT ON order_items
  FOR EACH ROW SET NEW.unit_price = (SELECT price FROM products WHERE product_id = NEW.product_id) //
  DELIMITER ;
  ```
  </details>

- **Q5 (`C`)** Jab stock kam ho toh `order_items` insert reject karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_stock_check;
  DELIMITER //
  CREATE TRIGGER trg_stock_check BEFORE INSERT ON order_items
  FOR EACH ROW BEGIN
    DECLARE v_stock INT;
    SELECT stock_qty INTO v_stock FROM products WHERE product_id = NEW.product_id FOR UPDATE;
    IF v_stock < NEW.quantity THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough stock'; END IF;
  END //
  DELIMITER ;
  ```
  </details>

---

## Chapter 38: `AFTER INSERT` (Nayi Rows Par Reaction)

- **Q6 (`I`)** Item bikne par stock kam karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_stock_reduce;
  DELIMITER //
  CREATE TRIGGER trg_stock_reduce AFTER INSERT ON order_items
  FOR EACH ROW UPDATE products SET stock_qty = stock_qty - NEW.quantity WHERE product_id = NEW.product_id //
  DELIMITER ;
  ```
  </details>

- **Q7 (`S`)** Har naye customer ke liye `activity_log` mein message likho.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_welcome_log;
  DELIMITER //
  CREATE TRIGGER trg_welcome_log AFTER INSERT ON customers
  FOR EACH ROW INSERT INTO activity_log (message) VALUES (CONCAT('New customer: ', NEW.full_name)) //
  DELIMITER ;
  ```
  </details>

- **Q8 (`I`)** Har category ka product count `product_stats` mein up to date rakho.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_product_count_up;
  DELIMITER //
  CREATE TRIGGER trg_product_count_up AFTER INSERT ON products
  FOR EACH ROW BEGIN
    INSERT INTO product_stats VALUES (NEW.category_id, 1) ON DUPLICATE KEY UPDATE product_count = product_count + 1;
  END //
  DELIMITER ;
  ```
  </details>

---

## Chapter 39: `BEFORE UPDATE` (Changes Control Karo)

- **Q9 (`S`)** Har product update par `updated_at = NOW()` set karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_updated_at;
  DELIMITER //
  CREATE TRIGGER trg_updated_at BEFORE UPDATE ON products
  FOR EACH ROW SET NEW.updated_at = NOW() //
  DELIMITER ;
  ```
  </details>

- **Q10 (`B`)** 50% se zyada price badhane par block karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_price_guard;
  DELIMITER //
  CREATE TRIGGER trg_price_guard BEFORE UPDATE ON products
  FOR EACH ROW BEGIN
    IF NEW.price > OLD.price * 1.5 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Price rise above 50 percent needs approval'; END IF;
  END //
  DELIMITER ;
  ```
  </details>

- **Q11 (`I`)** `Delivered` ya `Cancelled` orders ka status change hone se roko.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_status_guard;
  DELIMITER //
  CREATE TRIGGER trg_status_guard BEFORE UPDATE ON orders
  FOR EACH ROW BEGIN
    IF OLD.status IN ('Delivered','Cancelled') AND NEW.status <> OLD.status THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'A closed order cannot change status'; END IF;
  END //
  DELIMITER ;
  ```
  </details>

- **Q12 (`B`)** Stock ko kabhi 0 se neeche mat jaane do (0 par clamp karo). Reject karna kab behtar hota hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Jab data loss ya overselling rokni ho tab reject karna behtar hai!
  ```sql
  DROP TRIGGER IF EXISTS trg_stock_floor;
  DELIMITER //
  CREATE TRIGGER trg_stock_floor BEFORE UPDATE ON products
  FOR EACH ROW SET NEW.stock_qty = GREATEST(NEW.stock_qty, 0) //
  DELIMITER ;
  ```
  </details>

---

## Chapter 40: `AFTER UPDATE` (Audit & Follow Up)

- **Q13 (`I`)** Sirf tabhi `price_audit` mein entry karo jab price sach mein badle (`NOT (OLD.price <=> NEW.price)`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_price_audit;
  DELIMITER //
  CREATE TRIGGER trg_price_audit AFTER UPDATE ON products
  FOR EACH ROW BEGIN
    IF NOT (OLD.price <=> NEW.price) THEN
      INSERT INTO price_audit (product_id, old_price, new_price, changed_by) VALUES (OLD.product_id, OLD.price, NEW.price, CURRENT_USER());
    END IF;
  END //
  DELIMITER ;
  ```
  </details>

- **Q14 (`C`)** Stock 10 se kam hone par `reorder_alerts` daalo, aur restock hone par hatao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_reorder;
  DELIMITER //
  CREATE TRIGGER trg_reorder AFTER UPDATE ON products
  FOR EACH ROW BEGIN
    IF NEW.stock_qty < 10 AND OLD.stock_qty >= 10 THEN REPLACE INTO reorder_alerts (product_id, stock_left) VALUES (NEW.product_id, NEW.stock_qty);
    ELSEIF NEW.stock_qty >= 10 THEN DELETE FROM reorder_alerts WHERE product_id = NEW.product_id;
    END IF;
  END //
  DELIMITER ;
  ```
  </details>

- **Q15 (`C`)** Jab `Placed` order cancel ho, toh stock wapas karo aur payment `'Refunded'` mark karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_cancel_restock;
  DELIMITER //
  CREATE TRIGGER trg_cancel_restock AFTER UPDATE ON orders
  FOR EACH ROW BEGIN
    IF NEW.status = 'Cancelled' AND OLD.status = 'Placed' THEN
      UPDATE products p JOIN (SELECT product_id, SUM(quantity) AS qty FROM order_items WHERE order_id = NEW.order_id GROUP BY product_id) i ON i.product_id = p.product_id SET p.stock_qty = p.stock_qty + i.qty;
      UPDATE payments SET payment_status = 'Refunded' WHERE order_id = NEW.order_id;
    END IF;
  END //
  DELIMITER ;
  ```
  </details>

---

## Chapter 41â€“43: `DELETE` Triggers & Trigger Behaviour (Q16â€“Q25)

- **Q16â€“Q18 (`B`/`I`)** `BEFORE DELETE`: Paid members ko delete hone se roko, successful payments bachao, aur delete hone se pehle review archive karo.
  <details><summary>ðŸ’¡ Answers (Q16â€“Q18)</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_protect_member;
  DELIMITER //
  CREATE TRIGGER trg_protect_member BEFORE DELETE ON customers
  FOR EACH ROW BEGIN IF OLD.is_member = 1 THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Members cannot be deleted directly'; END IF; END //
  DELIMITER ;

  DROP TRIGGER IF EXISTS trg_protect_payment;
  DELIMITER //
  CREATE TRIGGER trg_protect_payment BEFORE DELETE ON payments
  FOR EACH ROW BEGIN IF OLD.payment_status = 'Success' THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Successful payments must be kept'; END IF; END //
  DELIMITER ;

  DROP TRIGGER IF EXISTS trg_review_archive;
  DELIMITER //
  CREATE TRIGGER trg_review_archive BEFORE DELETE ON reviews
  FOR EACH ROW INSERT INTO deleted_reviews_archive (review_id, product_id, review_text) VALUES (OLD.review_id, OLD.product_id, OLD.review_text) //
  DELIMITER ;
  ```
  </details>

- **Q19â€“Q20 (`I`/`B`)** `AFTER DELETE`: Product delete par category count kam karo, aur review delete karne wale ko log karo.
  <details><summary>ðŸ’¡ Answers (Q19â€“Q20)</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_product_count_down;
  DELIMITER //
  CREATE TRIGGER trg_product_count_down AFTER DELETE ON products
  FOR EACH ROW UPDATE product_stats SET product_count = product_count - 1 WHERE category_id = OLD.category_id //
  DELIMITER ;

  DROP TRIGGER IF EXISTS trg_review_log;
  DELIMITER //
  CREATE TRIGGER trg_review_log AFTER DELETE ON reviews
  FOR EACH ROW INSERT INTO activity_log (message) VALUES (CONCAT('Review ', OLD.review_id, ' deleted by ', CURRENT_USER())) //
  DELIMITER ;
  ```
  </details>

- **Q21â€“Q25 (`C`/`S`/`B`)** `FOLLOWS` se trigger order set karo, `REPLACE` par kaunse triggers chalte hain dekho, self-updating trigger kyun fail hota hai (infinite loop prevention!), trigger drop aur inspect karo.
  <details><summary>ðŸ’¡ Answers (Q21â€“Q25)</summary>

  ```sql
  DROP TRIGGER IF EXISTS trg_price_message;
  DELIMITER //
  CREATE TRIGGER trg_price_message AFTER UPDATE ON products FOR EACH ROW FOLLOWS trg_price_audit
  BEGIN IF NEW.price <> OLD.price THEN INSERT INTO activity_log (message) VALUES (CONCAT('Price changed: ', NEW.product_name)); END IF; END //
  DELIMITER ;

  DROP TRIGGER IF EXISTS trg_self_update;
  SHOW TRIGGERS;
  SHOW CREATE TRIGGER trg_price_audit;
  ```
  </details>

---

## Chapter 44â€“45: PostgreSQL & SQL Server Triggers (Q26â€“Q36)

- **Q26â€“Q32 (`C`/`I` â€” PostgreSQL):** Empty Postgres DB mein [`part7_postgres.sql`](../answers/part7_postgres.sql) dekho: Statement-level triggers, `INSTEAD OF` view triggers, `TRUNCATE` block, `WHEN` clause, Deferred constraint triggers, aur Event triggers (`CREATE`/`DROP` logging & blocking).
- **Q33â€“Q36 (`C` â€” SQL Server):** [`part7_sqlserver.sql`](../answers/part7_sqlserver.sql) dekho *(untested reference)*: `inserted`/`deleted` tables, `INSTEAD OF` delete, DDL triggers, aur Logon triggers.

---

## Chapter 46: Interview Questions (Bol Kar Practice Karo!)
* `BEFORE` aur `AFTER` triggers mein kya farak hai?
* Row-level aur Statement-level triggers kaise alag hote hain?
* MySQL triggers `TRUNCATE` ya foreign key cascades par kyun nahi chalte?
* Trigger ki jagah constraint kab use karna chahiye?
* Triggers debug karna mushkil kyun hota hai?
* Jab trigger error raise karta hai toh original statement ke saath kya hota hai?

---
â¬…ï¸ [Part 6: Stored Procedures & Functions](06_Part6_Procedures_Functions.md) Â· ðŸ  [Home](../README.md) Â· âž¡ï¸ [Part 8: Transactions, Optimization & Partitioning](08_Part8_Transactions_Optimization_Partitioning.md)
