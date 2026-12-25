# ðŸ““ Part 5: Views & Indexes â€” Speed & Privacy Tuner (48 Missions + Interview)

> **Setup:** Pehle [`freshbasket_setup.sql`](../setup/freshbasket_setup.sql), phir [`freshbasket_part5_setup.sql`](../setup/freshbasket_part5_setup.sql) run karo (yeh **200,000-row** `order_history` table, `reviews`, aur `dark_stores` add karta hai).  
> **Answer Key File:** [`freshbasket_part5_answers.sql`](../answers/freshbasket_part5_answers.sql)  
> *Note: Questions ko order mein run karna.*

> **ðŸ’¬ Maya:** *"Week 5! FreshBasket bada ho raha haiâ€”ab 2 lakh rows ka `order_history` aa gaya hai aur queries slow ho rahi hain! Saath hi interns ko sabka phone number nahi dikhana. Aaj **Views** (privacy & saved queries) aur **Indexes** (rocket speed!) seekhenge."*

---

## Chapter 25: Views (Saved Virtual Tables)

- **Q1 (`S`)** Kanpur team ke liye ek view `v_kanpur_customers` banao aur use padho. *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE VIEW v_kanpur_customers AS SELECT customer_id, full_name, phone, city FROM customers WHERE city = 'Kanpur';
  SELECT * FROM v_kanpur_customers;
  ```
  </details>

- **Q2 (`S`)** Friendly column names (`item`, `mrp`) ke saath `v_price_list` view banao, phir â‚¹200 se upar wale items dikhao. *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE VIEW v_price_list AS SELECT product_name AS item, price AS mrp FROM products;
  SELECT * FROM v_price_list WHERE mrp > 200;
  ```
  </details>

- **Q3 (`B`)** 3 tables se `v_order_summary` view banao aur `UPI` par filter karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE VIEW v_order_summary AS SELECT o.order_id, c.full_name, o.order_time, o.status, p.amount, p.payment_mode FROM orders o JOIN customers c USING (customer_id) JOIN payments p USING (order_id);
  SELECT * FROM v_order_summary WHERE payment_mode = 'UPI';
  ```
  </details>

- **Q4 (`I`)** Order count aur successful revenue ke saath `v_city_sales` view banao. *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE VIEW v_city_sales AS SELECT c.city, COUNT(*) AS orders_count, SUM(p.amount) AS revenue FROM customers c JOIN orders o USING (customer_id) JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY c.city;
  SELECT * FROM v_city_sales ORDER BY revenue DESC;
  ```
  </details>

- **Q5 (`B`)** Database mein sirf views ki list dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SHOW FULL TABLES WHERE Table_type = 'VIEW';
  ```
  </details>

- **Q6 (`B`)** `v_price_list` view ki definition dekho.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SHOW CREATE VIEW v_price_list;
  ```
  </details>

- **Q7 (`B`)** `v_price_list` ko drop kiye bina usme `product_id` aur `stock_qty` add karo (`CREATE OR REPLACE`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE OR REPLACE VIEW v_price_list AS SELECT product_id, product_name AS item, price AS mrp, stock_qty FROM products;
  ```
  </details>

- **Q8 (`S`)** 20 units se kam stock wale items ka `v_low_stock` view banao. *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE VIEW v_low_stock AS SELECT product_id, product_name, stock_qty FROM products WHERE stock_qty < 20;
  SELECT * FROM v_low_stock;
  ```
  </details>

- **Q9 (`B`)** Product 3 ko 100 units par restock karo, phir `v_low_stock` dobara padho. Kya badla?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Product 3 view se gayab ho gaya kyunki view hamesha live data dikhata hai!
  ```sql
  UPDATE products SET stock_qty = 100 WHERE product_id = 3;
  SELECT * FROM v_low_stock;
  ```
  </details>

- **Q10 (`I`)** `v_kanpur_customers` view ke through customer 1 ka phone update karo. Kya asli table badli?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Haan, simple views updatable hote hain!
  ```sql
  UPDATE v_kanpur_customers SET phone = '9111111111' WHERE customer_id = 1;
  SELECT phone FROM customers WHERE customer_id = 1;
  ```
  </details>

- **Q11 (`I`)** `v_city_sales` mein revenue update karne ki koshish karo. Kyun fail hota hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `GROUP BY` / `SUM` wale views updatable nahi hote!
  ```sql
  -- UPDATE v_city_sales SET revenue = 0 WHERE city = 'Kanpur';
  ```
  </details>

- **Q12 (`I`)** `WITH CHECK OPTION` ke saath `v_dairy` view banao aur `'Cheese Slices'` add karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE VIEW v_dairy AS SELECT product_id, product_name, category_id, price, stock_qty FROM products WHERE category_id = 3 WITH CHECK OPTION;
  INSERT INTO v_dairy VALUES (40, 'Cheese Slices', 3, 140, 30);
  ```
  </details>

- **Q13 (`I`)** `v_dairy` ke through bakery item `'Rusk'` (`category_id = 4`) add karne ki koshish karo. Kya hota hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `WITH CHECK OPTION` use reject kar dega!
  ```sql
  -- INSERT INTO v_dairy VALUES (41, 'Rusk', 4, 60, 30);
  ```
  </details>

- **Q14 (`C`)** `<100` price view ke upar `stock_qty > 0` view banao `WITH LOCAL CHECK OPTION` se. â‚¹450 ka item kyun insert ho jata hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `LOCAL` sirf current view (`stock_qty > 0`) check karta hai, neeche wale view (`price < 100`) ko nahi!
  ```sql
  CREATE VIEW v_cheap AS SELECT * FROM products WHERE price < 100;
  CREATE VIEW v_cheap_stocked_local AS SELECT * FROM v_cheap WHERE stock_qty > 0 WITH LOCAL CHECK OPTION;
  INSERT INTO v_cheap_stocked_local (product_id, product_name, category_id, price, stock_qty) VALUES (42, 'Imported Jam', 4, 450, 5);
  ```
  </details>

- **Q15 (`C`)** Ab `WITH CASCADED CHECK OPTION` se try karo. Ab kyun reject hota hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `CASCADED` neeche ke sabhi views ki conditions bhi check karta hai!
  ```sql
  CREATE VIEW v_cheap_stocked_all AS SELECT * FROM v_cheap WHERE stock_qty > 0 WITH CASCADED CHECK OPTION;
  -- INSERT INTO v_cheap_stocked_all (product_id, product_name, category_id, price, stock_qty) VALUES (43, 'Imported Honey', 4, 450, 5);
  ```
  </details>

- **Q16 (`I`)** Naam aur phone mask karne wala `v_customer_public` view banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE VIEW v_customer_public AS SELECT customer_id, CONCAT(LEFT(full_name, 1), '***') AS name_masked, city, CONCAT('******', RIGHT(phone, 4)) AS phone_masked FROM customers;
  SELECT * FROM v_customer_public;
  ```
  </details>

- **Q17 (`C`)** Ek `intern` user banao jo sirf masked view padh sake. *(Admin rights chahiye)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP USER IF EXISTS 'intern'@'localhost';
  CREATE USER 'intern'@'localhost' IDENTIFIED BY 'Practice#2026';
  GRANT SELECT ON freshbasket.v_customer_public TO 'intern'@'localhost';
  SHOW GRANTS FOR 'intern'@'localhost';
  ```
  </details>

- **Q18 (`C`)** Caller ki permissions check karne wala view banao (`SQL SECURITY INVOKER`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE SQL SECURITY INVOKER VIEW v_salary_invoker AS SELECT rider_name, monthly_salary FROM riders;
  ```
  </details>

- **Q19 (`C`)** `TEMPTABLE` algorithm se view banao aur `EXPLAIN` dekho.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE ALGORITHM = TEMPTABLE VIEW v_temp_prices AS SELECT product_name, price FROM products;
  EXPLAIN SELECT * FROM v_temp_prices WHERE price > 100;
  ```
  </details>

- **Q20 (`C`)** MySQL mein materialized views nahi hoteâ€”daily sales ko table mein store karo (`mv_daily_sales`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE TABLE mv_daily_sales AS SELECT DATE(o.order_time) AS sale_date, SUM(p.amount) AS revenue FROM orders o JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY sale_date;
  SELECT COUNT(*) FROM mv_daily_sales;
  ```
  </details>

- **Q21 (`C`)** Ranks ke saath `v_top_spenders` view banao aur top 3 dikhao. *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE VIEW v_top_spenders AS SELECT c.full_name, SUM(p.amount) AS spend, DENSE_RANK() OVER (ORDER BY SUM(p.amount) DESC) AS rnk FROM customers c JOIN orders o USING (customer_id) JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY c.customer_id, c.full_name;
  SELECT * FROM v_top_spenders WHERE rnk <= 3;
  ```
  </details>

- **Q22 (`I`)** `information_schema.views` se check karo kaunse views updatable hain.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT table_name, is_updatable, check_option FROM information_schema.views WHERE table_schema = 'freshbasket';
  ```
  </details>

- **Q23 (`S`)** 2 bekaar views ko safely drop karo (`IF EXISTS`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP VIEW IF EXISTS v_temp_prices, v_salary_invoker;
  ```
  </details>

---

## Chapter 26: Indexes (2 Lakh Rows Ko Milliseconds Mein Search Karna!)

```mermaid
flowchart LR
    A["Bina Index (type: ALL)"] --> B["200,000 rows scan!\nSlow ðŸ¢"]
    C["Index Ke Saath (type: ref/const)"] --> D["Sirf zaroori rows!\nSuper Fast âš¡"]
```

- **Q24 (`S`)** `order_history` par pehle se kaunse indexes hain?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SHOW INDEX FROM order_history;
  ```
  </details>

- **Q25 (`S`)** `id = 5000` par `EXPLAIN` chalao. Kaunsa index use hua?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `PRIMARY` index!
  ```sql
  EXPLAIN SELECT * FROM order_history WHERE id = 5000;
  ```
  </details>

- **Q26 (`B`)** `customer_id = 42` par `EXPLAIN` chalao. Kitni rows scan hongi?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Lagbhag poori 200,000 rows (`type = ALL`)!
  ```sql
  EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;
  ```
  </details>

- **Q27 (`B`)** `customer_id` par index banao aur plan compare karo!
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE INDEX idx_customer ON order_history (customer_id);
  EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;
  ```
  </details>

- **Q28 (`I`)** Query ka actual execution time dekho (`EXPLAIN ANALYZE`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  EXPLAIN ANALYZE SELECT * FROM order_history WHERE customer_id = 42;
  ```
  </details>

- **Q29 (`I`)** `ref_code` par `UNIQUE INDEX` banao aur `'FB00012345'` search karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE UNIQUE INDEX uq_ref ON order_history (ref_code);
  EXPLAIN SELECT * FROM order_history WHERE ref_code = 'FB00012345';
  ```
  </details>

- **Q30 (`B`)** Duplicate `ref_code` insert karne ki koshish karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Unique index error dekar rok dega!
  ```sql
  -- INSERT INTO order_history (customer_id, city, order_date, amount, status, ref_code) VALUES (1, 'Pune', '2026-12-25', 100, 'Delivered', 'FB00000001');
  ```
  </details>

- **Q31 (`I`)** `(city, order_date)` par composite index banao aur dono par search karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE INDEX idx_city_date ON order_history (city, order_date);
  EXPLAIN SELECT * FROM order_history WHERE city = 'Kanpur' AND order_date = '2025-03-10';
  ```
  </details>

- **Q32 (`I`)** Sirf `city` par search karo. Kya wahi index use hota hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Haan, kyunki `city` composite index ka leftmost column hai!
  ```sql
  EXPLAIN SELECT * FROM order_history WHERE city = 'Kanpur';
  ```
  </details>

- **Q33 (`C`)** Sirf `order_date` par search karo. Index kyun use nahi hua? *(Leftmost prefix rule!)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  EXPLAIN SELECT * FROM order_history WHERE order_date = '2025-03-10';
  ```
  </details>

- **Q34 (`C`)** Sirf `city` aur `order_date` select karo. `Extra` mein `Using index` ka kya matlab hai? *(Covering indexâ€”table padhne ki zaroorat hi nahi padi!)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  EXPLAIN SELECT city, order_date FROM order_history WHERE city = 'Delhi' AND order_date >= '2026-10-01';
  ```
  </details>

- **Q35 (`C`)** `YEAR(order_date) = 2025` vs date range compare karo. Normal index kaunsa use kar sakta hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Date range! Function lagane se normal index bypass ho jata hai.
  ```sql
  EXPLAIN SELECT * FROM order_history WHERE YEAR(order_date) = 2025;
  CREATE INDEX idx_date ON order_history (order_date);
  EXPLAIN SELECT COUNT(*) FROM order_history WHERE order_date >= '2025-03-01' AND order_date < '2025-04-01';
  ```
  </details>

- **Q36 (`C`)** `YEAR(order_date)` ke liye Functional Index banao!
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE INDEX idx_year ON order_history ((YEAR(order_date)));
  EXPLAIN SELECT * FROM order_history WHERE YEAR(order_date) = 2025;
  ```
  </details>

- **Q37 (`I`)** `LIKE 'FB000123%'` aur `LIKE '%123'` compare karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Leading `%` index use nahi kar sakta!
  ```sql
  EXPLAIN SELECT * FROM order_history WHERE ref_code LIKE 'FB000123%';
  EXPLAIN SELECT * FROM order_history WHERE ref_code LIKE '%123';
  ```
  </details>

- **Q38 (`C`)** `status` index karke `'Cancelled'` vs `'Delivered'` compare karo. Ek ke liye zyada useful kyun hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `'Cancelled'` kam rows hain (high selectivity), jabki `'Delivered'` zyada rows hain toh MySQL full scan pasand karta hai!
  ```sql
  CREATE INDEX idx_status ON order_history (status);
  ANALYZE TABLE order_history;
  EXPLAIN SELECT * FROM order_history WHERE status = 'Cancelled';
  EXPLAIN SELECT * FROM order_history WHERE status = 'Delivered';
  ```
  </details>

- **Q39 (`I`)** Descending index se top 10 largest orders jaldi nikalo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE INDEX idx_amount_desc ON order_history (amount DESC);
  EXPLAIN SELECT id, amount FROM order_history ORDER BY amount DESC LIMIT 10;
  ```
  </details>

- **Q40 (`C`)** Index drop kiye bina use `INVISIBLE` karke test karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  ALTER TABLE order_history ALTER INDEX idx_customer INVISIBLE;
  EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;
  ALTER TABLE order_history ALTER INDEX idx_customer VISIBLE;
  ```
  </details>

- **Q41 (`B`)** `customers.city` ke pehle 4 characters par prefix index banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE INDEX idx_city_prefix ON customers (city(4));
  SHOW INDEX FROM customers;
  ```
  </details>

- **Q42 (`I`)** `FULLTEXT` index se `'fresh'` wale reviews dhoondho. *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE FULLTEXT INDEX ft_review ON reviews (review_text);
  SELECT review_id, review_text FROM reviews WHERE MATCH(review_text) AGAINST ('fresh');
  ```
  </details>

- **Q43 (`C`)** `BOOLEAN MODE` mein `'fresh'` par `'stale'` nahi wale reviews dhoondho. *(2 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT review_id FROM reviews WHERE MATCH(review_text) AGAINST ('+fresh -stale' IN BOOLEAN MODE);
  ```
  </details>

- **Q44 (`C`)** `SPATIAL` index aur `ST_Distance_Sphere` se lat 26.47, lon 80.35 ke sabse kareeb 2 dark stores dhoondho. *(2 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE SPATIAL INDEX sp_location ON dark_stores (location);
  SELECT store_id, city, ROUND(ST_Distance_Sphere(location, ST_SRID(POINT(80.35, 26.47), 4326)) / 1000, 1) AS km FROM dark_stores ORDER BY km LIMIT 2;
  ```
  </details>

- **Q45 (`C`)** `(customer_id, order_date, amount)` par covering index banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE INDEX idx_cover ON order_history (customer_id, order_date, amount);
  EXPLAIN SELECT order_date, amount FROM order_history WHERE customer_id = 42;
  ```
  </details>

- **Q46 (`I`)** Har index ke columns order mein dikhao (`information_schema.statistics`). Functional index mein column khali kyun hota hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT index_name, GROUP_CONCAT(column_name ORDER BY seq_in_index) AS cols FROM information_schema.statistics WHERE table_schema = 'freshbasket' AND table_name = 'order_history' GROUP BY index_name;
  ```
  </details>

- **Q47 (`B`)** Redundant `idx_customer` drop karo (kyunki `idx_cover` pehle se `customer_id` se shuru hota hai!).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DROP INDEX idx_customer ON order_history;
  ```
  </details>

- **Q48 (`I`)** Data aur indexes kitni disk space le rahe hain?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT table_name, ROUND(data_length/1024/1024, 1) AS data_mb, ROUND(index_length/1024/1024, 1) AS index_mb FROM information_schema.tables WHERE table_schema = 'freshbasket' AND table_name = 'order_history';
  ```
  </details>

---

## Chapter 27: Interview Questions (Bol Kar Practice Karo!)
* View aur Table mein kya farak hai?
* View kab updatable nahi hota?
* InnoDB mein Clustered aur Secondary index mein kya farak hai?
* Har column par index kyun nahi lagate?
* Composite index mein column order kyun matter karta hai?
* Covering index kya hota hai?
* MySQL kab index ko ignore kar sakta hai?
* Primary key aur Unique index mein kya farak hai?

---
â¬…ï¸ [Part 4: Window Functions](04_Part4_Window_Functions.md) Â· ðŸ  [Home](../README.md) Â· âž¡ï¸ [Part 6: Stored Procedures & Functions](06_Part6_Procedures_Functions.md)
