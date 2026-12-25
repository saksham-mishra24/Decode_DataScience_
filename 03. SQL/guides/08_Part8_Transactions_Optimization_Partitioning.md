# ðŸ“• Part 8: Transactions, Optimization & Partitioning â€” Scale & Concurrency Architect (59 Missions)

> **Setup:** Pehle [`freshbasket_setup.sql`](../setup/freshbasket_setup.sql), phir [`freshbasket_part8_setup.sql`](../setup/freshbasket_part8_setup.sql) run karo.  
> **Answer Keys:** [`freshbasket_part8_answers.sql`](../answers/freshbasket_part8_answers.sql) Â· **Two-Window Exercises:** [`freshbasket_part8_two_sessions.sql`](../answers/freshbasket_part8_two_sessions.sql)  
> *Note: Har section ke andar questions ko order mein run karna.*

> **ðŸ’¬ Maya:** *"Week 8! Ab FreshBasket par ek saath hazaron log order kar rahe hain. Do log ek hi aakhri Mango khareedne ki koshish kar rahe hain, queries slow ho rahi hain, aur `order_history` table bahut badi ho gayi hai. Aaj **ACID Transactions**, **Query Optimization**, aur **Table Partitioning** seekhenge!"*

---

## Chapter 47: Transactions & Concurrency (All-or-Nothing & Two-Session Locking)

```mermaid
flowchart LR
    A["Session A: START TRANSACTION"] --> B["FOR UPDATE\n(Row Lock!)"]
    B --> C["Session B: Wait karega\nya NOWAIT / SKIP LOCKED"]
    B --> D["COMMIT / ROLLBACK\n(Lock release!)"]
```

- **Q1 (`S`)** Kya har statement default mein turant save hota hai? (`@@autocommit`)
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT @@autocommit;
  ```
  </details>

- **Q2 (`S`)** Asha (`id=1`) se Ben (`id=2`) ko â‚¹200 safely transfer karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  START TRANSACTION;
  UPDATE accounts SET balance = balance - 200 WHERE id = 1;
  UPDATE accounts SET balance = balance + 200 WHERE id = 2;
  COMMIT;
  SELECT * FROM accounts;
  ```
  </details>

- **Q3 (`S`)** Kisi ne transaction ke andar har product ka price â‚¹0.01 kar diya! Undo karo (`ROLLBACK`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  START TRANSACTION;
  UPDATE products SET price = 0.01;
  SELECT COUNT(*) FROM products WHERE price = 0.01;
  ROLLBACK;
  SELECT COUNT(*) FROM products WHERE price = 0.01;
  ```
  </details>

- **Q4 (`I`)** Asha se â‚¹100 lo, Chitra (`id=3`) ko credit cancel karo (`SAVEPOINT`), phir Ben ko do.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  START TRANSACTION;
  UPDATE accounts SET balance = balance - 100 WHERE id = 1;
  SAVEPOINT after_debit;
  UPDATE accounts SET balance = balance + 100 WHERE id = 3;
  ROLLBACK TO SAVEPOINT after_debit;
  UPDATE accounts SET balance = balance + 100 WHERE id = 2;
  COMMIT;
  SELECT * FROM accounts;
  ```
  </details>

- **Q5 (`B`)** `autocommit = 0` karo, account 3 delete karo, phir `ROLLBACK` se wapas lao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SET autocommit = 0;
  DELETE FROM accounts WHERE id = 3;
  ROLLBACK;
  SET autocommit = 1;
  SELECT COUNT(*) FROM accounts;
  ```
  </details>

- **Q6 (`C`)** Balance change karo, ek table create karo, phir `ROLLBACK` karo. Change abhi bhi kyun bacha hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `CREATE TABLE` (DDL) apne aap implicit `COMMIT` kar deta hai!
  ```sql
  START TRANSACTION;
  UPDATE accounts SET balance = 0 WHERE id = 1;
  CREATE TABLE scratch (x INT);
  ROLLBACK;
  SELECT balance FROM accounts WHERE id = 1;
  UPDATE accounts SET balance = 700 WHERE id = 1;
  DROP TABLE scratch;
  ```
  </details>

- **Q7 (`I`)** Ben ke balance se â‚¹5,000 zyada debit karne ki koshish karo. ACID ka kaunsa hissa use bachata hai? *(Consistency â€” `CHECK` constraint!)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  START TRANSACTION;
  -- UPDATE accounts SET balance = balance - 5000 WHERE id = 2;
  ROLLBACK;
  ```
  </details>

- **Q8â€“Q14 & Q16â€“Q20 (`I`/`C` â€” Two Query Windows `[A]` aur `[B]`):**  
  MySQL Workbench mein **2 alag query tabs/connections** kholo aur [`freshbasket_part8_two_sessions.sql`](../answers/freshbasket_part8_two_sessions.sql) ko line-by-line chalao:
  * **Q8â€“Q9:** Dirty Read (`READ UNCOMMITTED` vs `READ COMMITTED`)
  * **Q10â€“Q11:** Non-Repeatable Read vs `REPEATABLE READ` snapshot
  * **Q12:** Phantom Rows (`COUNT(*)` vs `COUNT(*) ... FOR UPDATE`)
  * **Q13â€“Q14:** Last item race condition vs `FOR UPDATE` lock
  * **Q16:** Lock wait timeout (`innodb_lock_wait_timeout = 3`)
  * **Q17:** Deadlock (MySQL chote transaction ko roll back karta hai; hamesha same lock order rakho!)
  * **Q18:** `FOR UPDATE NOWAIT` (wait ki jagah turant error!)
  * **Q19:** `FOR UPDATE SKIP LOCKED` (2 workers queue se alag-alag jobs uthate hain!)
  * **Q20:** `SERIALIZABLE` (plain `SELECT` bhi shared lock le leta hai!)

- **Q15 (`B`)** Current isolation level aur lock wait timeout check karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT @@transaction_isolation, @@innodb_lock_wait_timeout;
  ```
  </details>

---

## Chapter 48: Query Optimization (`EXPLAIN`, Hints & Anti-Patterns)

- **Q21 (`B`)** Customer 42 ki history slow hai. `(customer_id, order_date)` par index banakar speed badhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;
  CREATE INDEX idx_cust_date ON order_history (customer_id, order_date);
  EXPLAIN SELECT * FROM order_history WHERE customer_id = 42;
  ```
  </details>

- **Q22 (`I`)** `YEAR(order_date) = 2025 AND MONTH(order_date) = 3` ko index-friendly date range mein badlo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE INDEX idx_date ON order_history (order_date);
  EXPLAIN SELECT COUNT(*) FROM order_history WHERE order_date >= '2025-03-01' AND order_date < '2025-04-01';
  ```
  </details>

- **Q23 (`B`)** `ref_code` par unique index banakar instant lookup karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE UNIQUE INDEX uq_ref ON order_history (ref_code);
  EXPLAIN SELECT id, customer_id, amount FROM order_history WHERE ref_code = 'FB00099999';
  ```
  </details>

- **Q24 (`C`)** `amount * 1.18 > 2300` ko rewrite karo taaki `idx_amount` index kaam kare!
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Left side par math karne se index fail hota haiâ€”math ko right side le jaao!
  ```sql
  CREATE INDEX idx_amount ON order_history (amount);
  EXPLAIN SELECT id FROM order_history WHERE amount > 2300 / 1.18;
  ```
  </details>

- **Q25 (`C`)** `ref_code = 5` vs `ref_code = '5'` mein itna farak kyun hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `ref_code` text (`VARCHAR`) haiâ€”number `5` pass karne par MySQL ko har row ko number mein convert karna padta hai (index bypass!).
  ```sql
  EXPLAIN SELECT id FROM order_history WHERE ref_code = 5;
  EXPLAIN SELECT id FROM order_history WHERE ref_code = '5';
  ```
  </details>

- **Q26 (`C`)** `customer_id = 42 OR ref_code = 'FB00000010'` par `EXPLAIN` dekho (Index Merge!).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  EXPLAIN SELECT id FROM order_history WHERE customer_id = 42 OR ref_code = 'FB00000010';
  ```
  </details>

- **Q27 (`C`)** `OFFSET 100000` slow haiâ€”Keyset pagination (`WHERE (order_date, id) < (...)`) use karo!
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  EXPLAIN SELECT * FROM order_history WHERE (order_date, id) < ('2025-01-01', 100000) ORDER BY order_date DESC, id DESC LIMIT 20;
  ```
  </details>

- **Q28 (`I`)** `SELECT` mein subquery vs `LEFT JOIN` ka `select_type` compare karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  EXPLAIN SELECT c.full_name, COUNT(h.id) AS n FROM customers c LEFT JOIN order_history h ON h.customer_id = c.customer_id GROUP BY c.customer_id, c.full_name;
  ```
  </details>

- **Q29 (`C`)** City-wise totals ko sirf ek covering index (`city, amount`) se solve karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE INDEX idx_city_amount ON order_history (city, amount);
  EXPLAIN SELECT city, SUM(amount) FROM order_history GROUP BY city;
  ```
  </details>

- **Q30â€“Q35 (`I`/`C`)** `EXPLAIN ANALYZE`, `USE/FORCE/IGNORE INDEX`, `/*+ NO_INDEX(...) */`, `STRAIGHT_JOIN` / `JOIN_ORDER`, `MAX_EXECUTION_TIME` / `SET_VAR`, aur `ANALYZE TABLE` run karo.
  <details><summary>ðŸ’¡ Answers (Q30â€“Q35)</summary>

  ```sql
  EXPLAIN ANALYZE SELECT c.city, COUNT(*) FROM customers c JOIN orders o USING (customer_id) GROUP BY c.city;
  EXPLAIN SELECT * FROM order_history FORCE INDEX (idx_cust_date) WHERE customer_id = 42 AND order_date >= '2025-01-01';
  EXPLAIN SELECT /*+ NO_INDEX(h idx_cust_date) */ * FROM order_history h WHERE customer_id = 42;
  EXPLAIN SELECT STRAIGHT_JOIN c.full_name, o.order_id FROM orders o JOIN customers c USING (customer_id);
  SELECT /*+ MAX_EXECUTION_TIME(5000) */ COUNT(*) FROM order_history;
  ANALYZE TABLE order_history;
  ```
  </details>

- **Q36â€“Q40 (`B`/`I`/`C` â€” Architecture & Tuning Questions):**
  * **Q36:** `SELECT *` faltu columns bhejta hai aur covering index ko rokta hai.
  * **Q37:** Har customer ke liye alag query chalana **"N+1 problem"** haiâ€”ek `GROUP BY` query use karo!
  * **Q38:** Har index space leta hai aur `INSERT`/`UPDATE`/`DELETE` ko slow karta hai.
  * **Q39:** Leading `%` (`LIKE '%123'`) B-tree index use nahi kar saktaâ€”`FULLTEXT` ya reversed column index use karo.
  * **Q40:** Checklist: Slow query log / `EXPLAIN ANALYZE` se measure karo â†’ filters/joins par index check karo â†’ kam rows/columns lo â†’ ek change karke dobara measure karo.

---

## Chapter 49: Table Partitioning (Badi Tables Ko Tukdon Mein Baantna)

- **Q41â€“Q44 (`I`/`B`/`C`)** `order_history` ko year ke hisab se `RANGE` partitions mein baanto, row estimates dekho, aur prove karo ki 2025 query sirf 1 partition padhti hai (par `id = 100` saare partitions check karta hai!).
  <details><summary>ðŸ’¡ Answers (Q41â€“Q44)</summary>

  ```sql
  CREATE TABLE p_range (id INT NOT NULL, order_date DATE NOT NULL, amount DECIMAL(10,2), PRIMARY KEY (id, order_date))
  PARTITION BY RANGE (YEAR(order_date)) (
    PARTITION p2023 VALUES LESS THAN (2024),
    PARTITION p2024 VALUES LESS THAN (2025),
    PARTITION p2025 VALUES LESS THAN (2026),
    PARTITION p2026 VALUES LESS THAN (2027));
  INSERT INTO p_range SELECT id, order_date, amount FROM order_history;
  ANALYZE TABLE p_range;
  SELECT partition_name, table_rows FROM information_schema.partitions WHERE table_schema = 'freshbasket' AND table_name = 'p_range' ORDER BY partition_ordinal_position;
  EXPLAIN SELECT SUM(amount) FROM p_range WHERE order_date >= '2025-01-01' AND order_date < '2026-01-01';
  EXPLAIN SELECT * FROM p_range WHERE id = 100;
  ```
  </details>

- **Q45â€“Q49 (`I`/`B`/`C`)** 2027 insert fail hone par `p2027` add karo, `MAXVALUE` split (`REORGANIZE PARTITION`), `DROP PARTITION p2023`, aur `TRUNCATE PARTITION p2024` karo.
  <details><summary>ðŸ’¡ Answers (Q45â€“Q49)</summary>

  ```sql
  ALTER TABLE p_range ADD PARTITION (PARTITION p2027 VALUES LESS THAN (2028));
  INSERT INTO p_range VALUES (300000, '2027-05-01', 100);
  ALTER TABLE p_range ADD PARTITION (PARTITION pmax VALUES LESS THAN MAXVALUE);
  ALTER TABLE p_range REORGANIZE PARTITION pmax INTO (PARTITION p2028 VALUES LESS THAN (2029), PARTITION pmax VALUES LESS THAN MAXVALUE);
  ALTER TABLE p_range DROP PARTITION p2023;
  ALTER TABLE p_range TRUNCATE PARTITION p2024;
  ```
  </details>

- **Q50â€“Q59 (`I`/`C`)** `RANGE COLUMNS` (monthly), `LIST COLUMNS` (region), `LIST` (status), `HASH` & `KEY` partitioning, `COALESCE`/`ADD PARTITION`, Subpartitioning, `EXCHANGE PARTITION` (instant archive!), aur Partitioning limitations (PK mein partition key zaroori hai; Foreign keys supported nahi hain!).
  <details><summary>ðŸ’¡ Answers (Q50â€“Q57)</summary>

  ```sql
  CREATE TABLE p_city (id INT NOT NULL, city VARCHAR(30) NOT NULL, amount DECIMAL(10,2), PRIMARY KEY (id, city))
  PARTITION BY LIST COLUMNS (city) (
    PARTITION north VALUES IN ('Kanpur','Lucknow','Delhi'),
    PARTITION west VALUES IN ('Mumbai','Pune'),
    PARTITION south VALUES IN ('Bengaluru'));

  CREATE TABLE p_hash (id INT NOT NULL PRIMARY KEY, customer_id INT) PARTITION BY HASH (id) PARTITIONS 4;
  ALTER TABLE p_hash COALESCE PARTITION 2;
  ALTER TABLE p_hash ADD PARTITION PARTITIONS 3;

  CREATE TABLE archive_2025 LIKE p_range;
  ALTER TABLE archive_2025 REMOVE PARTITIONING;
  ALTER TABLE p_range EXCHANGE PARTITION p2025 WITH TABLE archive_2025;
  ```
  </details>

---
â¬…ï¸ [Part 7: Triggers](07_Part7_Triggers.md) Â· ðŸ  [Home](../README.md) Â· âž¡ï¸ [Part 9: Interview Prep & Case Studies](09_Part9_Interview_Case_Studies.md)
