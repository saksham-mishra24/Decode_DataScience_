# ðŸ† Part 9: Interview Preparation & Case Studies â€” Final Boss Arena (25 Missions + Theory)

> **Setup:** Pehle [`freshbasket_setup.sql`](../setup/freshbasket_setup.sql), phir [`freshbasket_part9_setup.sql`](../setup/freshbasket_part9_setup.sql) run karo (yeh `practice_bank`, `practice_hospital`, aur `practice_school` databases banata hai).  
> **Answer Key File:** [`freshbasket_part9_answers.sql`](../answers/freshbasket_part9_answers.sql)

> **ðŸ’¬ Maya:** *"Congratulations! Aapne FreshBasket ka poora journey complete kar liya. Ab time hai real interviews aur naye industriesâ€”**Bank, Hospital, aur School**â€”ke case studies solve karne ka!"*

---

## Chapter 50: Real-World Case Studies (Bank, Hospital, School)

### ðŸ¦ Bank (`USE practice_bank;`)
- **Q1 (`I`)** Har account holder ka balance dikhao (jin accounts mein koi transaction nahi unka bhi).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  USE practice_bank;
  SELECT a.holder, SUM(IF(t.kind = 'CREDIT', t.amount, -t.amount)) AS balance FROM accounts a LEFT JOIN txns t USING (acc_id) GROUP BY a.acc_id, a.holder;
  ```
  </details>

- **Q2 (`I`)** Har account ka running balance dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT acc_id, txn_id, SUM(IF(kind = 'CREDIT', amount, -amount)) OVER (PARTITION BY acc_id ORDER BY txn_time, txn_id) AS running_balance FROM txns;
  ```
  </details>

- **Q3 (`B`)** Kisne kabhi koi transaction nahi kiya?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT a.holder FROM accounts a WHERE NOT EXISTS (SELECT 1 FROM txns t WHERE t.acc_id = a.acc_id);
  ```
  </details>

- **Q4 (`C`)** **Fraud Check:** Kaunse accounts mein 10 minutes ke andar 3 debits hue?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT DISTINCT acc_id FROM (SELECT acc_id, kind, txn_time, LAG(txn_time, 2) OVER (PARTITION BY acc_id, kind ORDER BY txn_time) AS two_back FROM txns) x WHERE kind = 'DEBIT' AND TIMESTAMPDIFF(MINUTE, two_back, txn_time) <= 10;
  ```
  </details>

- **Q5 (`I`)** Branch-wise total credits aur debits dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT branch, COALESCE(SUM(IF(kind = 'CREDIT', amount, 0)), 0) AS credits, COALESCE(SUM(IF(kind = 'DEBIT', amount, 0)), 0) AS debits FROM accounts LEFT JOIN txns USING (acc_id) GROUP BY branch;
  ```
  </details>

### ðŸ¥ Hospital (`USE practice_hospital;`)
- **Q6 (`B`)** Har doctor ke visits aur income dikhao (bina visits wale doctors bhi).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  USE practice_hospital;
  SELECT d.name, COUNT(v.visit_id) AS visits, COALESCE(SUM(v.fee), 0) AS income FROM doctors d LEFT JOIN visits v USING (doctor_id) GROUP BY d.doctor_id, d.name ORDER BY income DESC;
  ```
  </details>

- **Q7 (`I`)** Kin patients ne 1 se zyada doctors ko dikhaya?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT patient, COUNT(DISTINCT doctor_id) AS doctors_seen FROM visits GROUP BY patient HAVING doctors_seen > 1;
  ```
  </details>

- **Q8 (`C`)** 30 din ke andar usi doctor ke paas repeat visits dhoondho.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT patient, visit_date FROM (SELECT patient, visit_date, DATEDIFF(visit_date, LAG(visit_date) OVER (PARTITION BY patient, doctor_id ORDER BY visit_date)) AS gap FROM visits) x WHERE gap <= 30;
  ```
  </details>

- **Q9 (`C`)** **Retention:** Kitne patients apni pehli visit ke 30 ya zyada din baad wapas aaye?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH f AS (SELECT patient, MIN(visit_date) AS first_visit FROM visits GROUP BY patient) SELECT COUNT(DISTINCT v.patient) AS returned, (SELECT COUNT(*) FROM f) AS total FROM visits v JOIN f USING (patient) WHERE v.visit_date >= f.first_visit + INTERVAL 30 DAY;
  ```
  </details>

### ðŸŽ“ School (`USE practice_school;`)
- **Q10 (`B`)** Total marks ke hisab se students ko rank karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  USE practice_school;
  SELECT s.name, SUM(score) AS total, ROUND(AVG(score), 1) AS average FROM students s JOIN marks m USING (student_id) GROUP BY s.student_id, s.name ORDER BY total DESC;
  ```
  </details>

- **Q11 (`I`)** Har subject ka topper dhoondho (ties ke saath).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT subject, name, score FROM (SELECT subject, name, score, DENSE_RANK() OVER (PARTITION BY subject ORDER BY score DESC) AS r FROM marks JOIN students USING (student_id)) x WHERE r = 1;
  ```
  </details>

- **Q12 (`I`)** Kaun har subject mein pass hua (40 ya zyada)?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT name FROM students JOIN marks USING (student_id) GROUP BY student_id, name HAVING MIN(score) >= 40;
  ```
  </details>

- **Q13 (`C`)** Pivot karke har subject ke liye ek column wala report card banao!
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT name, MAX(IF(subject = 'Maths', score, NULL)) AS maths, MAX(IF(subject = 'Science', score, NULL)) AS science, MAX(IF(subject = 'English', score, NULL)) AS english FROM students JOIN marks USING (student_id) GROUP BY student_id, name;
  ```
  </details>

---

## Chapter 51: Find the Bug (`USE freshbasket;`)

- **Q14 (`B`)** Bug: `SELECT city, COUNT(*) FROM customers WHERE COUNT(*) > 4 GROUP BY city;`
  <details><summary>ðŸ’¡ Fix & Reason</summary>

  `WHERE` mein aggregate nahi chal saktaâ€”`HAVING` use karo!
  ```sql
  SELECT city, COUNT(*) FROM customers GROUP BY city HAVING COUNT(*) > 4;
  ```
  </details>

- **Q15 (`S`)** Bug: `SELECT full_name FROM customers WHERE phone = NULL;`
  <details><summary>ðŸ’¡ Fix & Reason</summary>

  `NULL` ke liye `IS NULL` chahiye!
  ```sql
  SELECT full_name FROM customers WHERE phone IS NULL;
  ```
  </details>

- **Q16 (`I`)** Bug: `... FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id WHERE o.status = 'Placed';`
  <details><summary>ðŸ’¡ Fix & Reason</summary>

  `WHERE o.status = 'Placed'` `LEFT JOIN` ko `INNER JOIN` bana deta hai! Condition ko `ON` mein rakho.
  ```sql
  SELECT c.full_name, o.order_id FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'Placed';
  ```
  </details>

- **Q17 (`I`)** Bug: `WHERE city = 'Delhi' OR city = 'Pune' AND is_member = 1`
  <details><summary>ðŸ’¡ Fix & Reason</summary>

  `AND` pehle chalta haiâ€”`OR` par brackets lagao!
  ```sql
  SELECT full_name FROM customers WHERE (city = 'Delhi' OR city = 'Pune') AND is_member = 1;
  ```
  </details>

- **Q18 (`C`)** Bug: `orders`, `payments`, aur `order_items` teeno join karke `SUM(payment_amount)` karne par total bahut zyada aata hai!
  <details><summary>ðŸ’¡ Fix & Reason</summary>

  Do child tables join karne se rows multiply ho jaati hainâ€”pehle `order_items` ko aggregate karo!
  ```sql
  SELECT SUM(p.amount) AS paid, SUM(i.total) AS items FROM payments p JOIN (SELECT order_id, SUM(quantity * unit_price) AS total FROM order_items GROUP BY order_id) i USING (order_id);
  ```
  </details>

- **Q19 (`C`)** Bug: `SELECT product_name, ROW_NUMBER() OVER (ORDER BY price DESC) AS rn FROM products WHERE rn <= 3;`
  <details><summary>ðŸ’¡ Fix & Reason</summary>

  Window function ko `WHERE` mein filter nahi kar sakteâ€”subquery/CTE mein wrap karo!
  ```sql
  SELECT * FROM (SELECT product_name, ROW_NUMBER() OVER (ORDER BY price DESC) AS rn FROM products) x WHERE rn <= 3;
  ```
  </details>

---

## Chapter 52: Predict the Output (Pehle Guess Karo, Phir Click!)

- **Q20 (`I`)** `10, NULL, 20` par `COUNT(*)`, `COUNT(x)`, `SUM(x)`, `AVG(x)` kya denge?
  <details><summary>ðŸ’¡ Output</summary>

  `3, 2, 30, 15.0000` (`COUNT(*)` NULL ginta hai; baaki aggregates NULL skip karte hain!)
  </details>

- **Q21 (`I`)** `NULL = NULL`, `NULL <=> NULL`, `5 + NULL`, `CONCAT('a', NULL)`?
  <details><summary>ðŸ’¡ Output</summary>

  `NULL, 1, NULL, NULL` (`<=>` NULL-safe equal operator hai!)
  </details>

- **Q22 (`C`)** `SELECT 1 WHERE 3 NOT IN (1, 2, NULL);`
  <details><summary>ðŸ’¡ Output</summary>

  **No rows!** (`NOT IN` list mein `NULL` ho toh hamesha empty result aata hai!)
  </details>

- **Q23 (`I`)** `50, 50, 40` par `RANK()` aur `DENSE_RANK()`?
  <details><summary>ðŸ’¡ Output</summary>

  `(50, 1, 1)`, `(50, 1, 1)`, `(40, 3, 2)`
  </details>

- **Q24 (`C`)** `SELECT 1 UNION SELECT 1 UNION ALL SELECT 1;`
  <details><summary>ðŸ’¡ Output</summary>

  `1` aur `1` (2 rowsâ€”pehle `UNION` duplicate hatata hai, phir `UNION ALL` ek aur `1` jod deta hai!)
  </details>

- **Q25 (`C`)** `7 / 2`, `7 DIV 2`, `ROUND(2.5)`, `FLOOR(-2.5)`, `'5' + 3`?
  <details><summary>ðŸ’¡ Output</summary>

  `3.5000, 3, 3, -3, 8`
  </details>

---

## Chapter 53â€“56: Interview Revision, Mock Rounds & Final Projects

### ðŸ“– Quick Theory Revision
* **Query Logical Execution Order:** `FROM` â†’ `WHERE` â†’ `GROUP BY` â†’ `HAVING` â†’ Window Functions â†’ `SELECT` â†’ `DISTINCT` â†’ `ORDER BY` â†’ `LIMIT`
* **DELETE vs TRUNCATE vs DROP:** `DELETE` chosen rows hatata hai (rollbackable); `TRUNCATE` poori table khali karta hai (DDL); `DROP` table ko hi uda deta hai.
* **CHAR vs VARCHAR / DECIMAL vs FLOAT:** `CHAR` fixed length; `DECIMAL` exact paise ke liye (kyunki `FLOAT` approximate hota hai!).
* **SQL Injection Prevention:** Prepared statements + least-privilege accounts.
* **Backup & Restore:** `mysqldump --single-transaction --routines --triggers -u root -p freshbasket > backup.sql`

### â±ï¸ Mock Interview Rounds
| Round | Time | Questions to Practice |
| :--- | :--- | :--- |
| **Fresher** | 30 mins | Part 1 Q48 Â· Part 3 Q8, Q34 Â· Part 9 Q14, Q15, Q20 |
| **1â€“2 Years** | 45 mins | Part 3 Q28 Â· Part 4 Q10, Q23 Â· Part 8 Q22, Q23 |
| **Data Analyst** | 45 mins | Part 4 Q39, Q40, Q45 Â· Part 9 Q9, Q13 |
| **Data Engineer** | 45 mins | Part 4 Q16, Q43 Â· Part 8 Q27, Q41, Q57 |
| **Backend Dev** | 45 mins | Part 6 Q23, Q26 Â· Part 8 Q14, Q17 |

### ðŸš€ Final Portfolio Projects (Blank Database Se Banao!)
1. **Library System:** Members, books, copies, loans + overdue fine function + issue-book procedure + trigger blocking double loan.
2. **Cinema Booking:** Shows, seats, bookings + unique key & transaction se double booking roko.
3. **Gym Tracker:** Plans, members, attendance + renewal reminders, attendance streaks, revenue view.
4. **FreshBasket Dashboard:** Monthly revenue, retention, top products, low stock + `EXPLAIN` se justified indexes!

---
â¬…ï¸ [Part 8: Transactions, Optimization & Partitioning](08_Part8_Transactions_Optimization_Partitioning.md) Â· ðŸ  [Home](../README.md)
