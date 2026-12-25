# ðŸ“™ Part 3: Joins, Subqueries, Set Operators & CTEs â€” Business Detective (56 Missions)

> **Setup:** Pehle [`freshbasket_setup.sql`](../setup/freshbasket_setup.sql), phir [`freshbasket_part3_setup.sql`](../setup/freshbasket_part3_setup.sql) run karo (yeh `employees` table aur ek naya rider add karta hai).  
> **Answer Key File:** [`freshbasket_part3_answers.sql`](../answers/freshbasket_part3_answers.sql)

> **ðŸ’¬ Maya:** *"Week 3! Ab hum alag-alag tables ko aapas mein jodenge (`JOIN`), query ke andar query likhenge (Subquery), aur `WITH` (CTEs) se bade business puzzles solve karenge!"*

---

## Chapter 14: Joins (Tables Ko Jodna â€” Excel VLOOKUP Jaisa!)

```mermaid
flowchart LR
    C["customers"] -- "INNER JOIN: sirf matching" --> R1["Customers with orders"]
    C -- "LEFT JOIN: sabhi customers" --> R2["Customers + NULL agar order nahi"]
```

- **Q1 (`S`)** Har order ke saath customer ka naam dikhao. *(60 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT o.order_id, c.full_name, o.status FROM orders o JOIN customers c ON c.customer_id = o.customer_id;
  ```
  </details>

- **Q2 (`S`)** Har product ke saath uski `category_name` dikhao. *(32 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT p.product_name, k.category_name FROM products p JOIN categories k USING (category_id);
  ```
  </details>

- **Q3 (`S`)** Har order kis rider ne deliver kiya? (Sirf rider wale orders dikhao.) *(52 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT o.order_id, r.rider_name FROM orders o JOIN riders r ON r.rider_id = o.rider_id;
  ```
  </details>

- **Q4 (`B`)** Order 1 ka bill print karo line totals ke saath. *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT p.product_name, i.quantity, i.unit_price, i.quantity * i.unit_price AS line_total FROM order_items i JOIN products p ON p.product_id = i.product_id WHERE i.order_id = 1;
  ```
  </details>

- **Q5 (`B`)** UPI orders ko customer name aur amount ke saath dikhao. *(29 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT o.order_id, c.full_name, p.payment_mode, p.amount FROM orders o JOIN customers c ON c.customer_id = o.customer_id JOIN payments p ON p.order_id = o.order_id WHERE p.payment_mode = 'UPI';
  ```
  </details>

- **Q6 (`I`)** Kanpur ke customers ne kya-kya khareeda (category aur quantity ke saath)? *(28 rows Â· 5 tables!)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT c.full_name, o.order_id, p.product_name, k.category_name, i.quantity FROM customers c JOIN orders o ON o.customer_id = c.customer_id JOIN order_items i ON i.order_id = o.order_id JOIN products p ON p.product_id = i.product_id JOIN categories k ON k.category_id = p.category_id WHERE c.city = 'Kanpur';
  ```
  </details>

- **Q7 (`B`)** Saare customers aur unke orders dikhaoâ€”unhe bhi jinhone kabhi order nahi kiya. *(64 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT c.full_name, o.order_id FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id;
  ```
  </details>

- **Q8 (`B`)** Kisne signup toh kiya par kabhi order nahi kiya? *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT c.full_name FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id WHERE o.order_id IS NULL;
  ```
  </details>

- **Q9 (`I`)** Kaunse products September 2026 mein bilkul nahi bike? *(14 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT p.product_name FROM products p LEFT JOIN (SELECT DISTINCT i.product_id FROM order_items i JOIN orders o ON o.order_id = i.order_id WHERE o.order_time >= '2026-09-01' AND o.order_time < '2026-10-01') s ON s.product_id = p.product_id WHERE s.product_id IS NULL;
  ```
  </details>

- **Q10 (`I`)** Har customer ke orders count karo (jahan 0 ho wahan 0 dikhao). `COUNT(o.order_id)` kyun, `COUNT(*)` kyun nahi?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `COUNT(*)` `NULL` row ko bhi 1 gin lega, jabki `COUNT(o.order_id)` `NULL` ko skip karke 0 dega!
  ```sql
  SELECT c.full_name, COUNT(o.order_id) AS orders_placed FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id GROUP BY c.customer_id, c.full_name;
  ```
  </details>

- **Q11 (`C`)** Har customer ke cancelled orders count karo (0 ke saath). *(25 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `o.status = 'Cancelled'` ko `ON` mein rakho, `WHERE` mein nahi!
  ```sql
  SELECT c.full_name, COUNT(o.order_id) AS cancelled FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'Cancelled' GROUP BY c.customer_id, c.full_name;
  ```
  </details>

- **Q12 (`I`)** Har rider aur unki deliveries dikhao (bina delivery wale riders bhi). *(53 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT r.rider_name, o.order_id FROM orders o RIGHT JOIN riders r ON r.rider_id = o.rider_id;
  ```
  </details>

- **Q13 (`C`)** Customers aur riders ko city se match karo, dono taraf ke unmatched rows rakhte hue (`FULL OUTER JOIN` in MySQL). *(38 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT c.full_name, r.rider_name FROM customers c LEFT JOIN riders r ON r.city = c.city UNION SELECT c.full_name, r.rider_name FROM customers c RIGHT JOIN riders r ON r.city = c.city;
  ```
  </details>

- **Q14 (`I`)** Category aur payment mode ka har combination banao (`CROSS JOIN`). *(24 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT k.category_name, m.mode FROM categories k CROSS JOIN (SELECT DISTINCT payment_mode AS mode FROM payments) m;
  ```
  </details>

- **Q15 (`I`)** Har employee ke saath uske manager ka naam dikhao (Self join). *(12 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT e.emp_name, m.emp_name AS manager FROM employees e LEFT JOIN employees m ON m.emp_id = e.manager_id;
  ```
  </details>

- **Q16 (`C`)** Kaun apne manager se zyada kamata hai? *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT e.emp_name, e.salary, m.emp_name AS manager, m.salary AS manager_salary FROM employees e JOIN employees m ON m.emp_id = e.manager_id WHERE e.salary > m.salary;
  ```
  </details>

- **Q17 (`C`)** Ek hi city mein rehne wale customers ke pairs banao, bina repeat kiye. *(40 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT a.full_name, b.full_name AS neighbour, a.city FROM customers a JOIN customers b ON a.city = b.city AND a.customer_id < b.customer_id;
  ```
  </details>

- **Q18 (`I`)** Delivered revenue ke hisab se categories ko rank karo. *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT k.category_name, SUM(i.quantity * i.unit_price) AS revenue FROM categories k JOIN products p ON p.category_id = k.category_id JOIN order_items i ON i.product_id = p.product_id JOIN orders o ON o.order_id = i.order_id WHERE o.status = 'Delivered' GROUP BY k.category_name ORDER BY revenue DESC;
  ```
  </details>

- **Q19 (`C`)** City-wise order count aur successful revenue dikhao. *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT c.city, COUNT(DISTINCT o.order_id) AS orders_count, SUM(pm.amount) AS revenue FROM customers c JOIN orders o ON o.customer_id = c.customer_id JOIN payments pm ON pm.order_id = o.order_id WHERE pm.payment_status = 'Success' GROUP BY c.city ORDER BY revenue DESC;
  ```
  </details>

- **Q20 (`C`)** **Audit:** Wo orders dhoondho jahan payment aur items ka sum match nahi karta. Empty result ka kya matlab hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Empty result matlab saare bills 100% accurate hain!
  ```sql
  SELECT o.order_id, pm.amount, SUM(i.quantity * i.unit_price) AS items_total FROM orders o JOIN payments pm ON pm.order_id = o.order_id JOIN order_items i ON i.order_id = o.order_id GROUP BY o.order_id, pm.amount HAVING pm.amount <> items_total;
  ```
  </details>

---

## Chapter 15: Subqueries (Query Ke Andar Query!)

- **Q21 (`S`)** Kaunse products average price se mehange hain? *(11 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price FROM products WHERE price > (SELECT AVG(price) FROM products);
  ```
  </details>

- **Q22 (`S`)** Sabse mehanga product kaunsa hai? *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name FROM products WHERE price = (SELECT MAX(price) FROM products);
  ```
  </details>

- **Q23 (`B`)** Kiska order kabhi cancel hua hai? *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name FROM customers WHERE customer_id IN (SELECT customer_id FROM orders WHERE status = 'Cancelled');
  ```
  </details>

- **Q24 (`B`)** Question 8 (`never ordered`) ko `NOT IN` se solve karo. *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name FROM customers WHERE customer_id NOT IN (SELECT customer_id FROM orders);
  ```
  </details>

- **Q25 (`C`)** `NOT IN` se bina orders wale riders dhoondho. Result khali kyun aata hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Kyunki `orders.rider_id` mein `NULL` values hain, aur `NOT IN (..., NULL)` hamesha UNKNOWN/empty deta hai!
  ```sql
  SELECT rider_name FROM riders WHERE rider_id NOT IN (SELECT rider_id FROM orders);
  ```
  </details>

- **Q26 (`C`)** Question 25 ko `NOT EXISTS` se fix karo! *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT r.rider_name FROM riders r WHERE NOT EXISTS (SELECT 1 FROM orders o WHERE o.rider_id = r.rider_id);
  ```
  </details>

- **Q27 (`I`)** Kisne kabhi Cash se pay kiya hai (`EXISTS`)? *(10 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT c.full_name FROM customers c WHERE EXISTS (SELECT 1 FROM orders o JOIN payments p ON p.order_id = o.order_id WHERE o.customer_id = c.customer_id AND p.payment_mode = 'Cash');
  ```
  </details>

- **Q28 (`I`)** Kaunse products apni hi category ke average se mehange hain (Correlated)? *(13 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, category_id, price FROM products p WHERE price > (SELECT AVG(price) FROM products WHERE category_id = p.category_id);
  ```
  </details>

- **Q29 (`I`)** Har category ka sabse mehanga product dikhao. *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT category_id, product_name, price FROM products WHERE (category_id, price) IN (SELECT category_id, MAX(price) FROM products GROUP BY category_id);
  ```
  </details>

- **Q30 (`I`)** Kaunse dairy items (`3`) kisi bhi personal care item (`8`) se mehange hain (`ANY`)? *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price FROM products WHERE price > ANY (SELECT price FROM products WHERE category_id = 8) AND category_id = 3;
  ```
  </details>

- **Q31 (`I`)** Kaunse products saare snacks (`5`) se mehange hain (`ALL`)? *(9 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price FROM products WHERE price > ALL (SELECT price FROM products WHERE category_id = 5);
  ```
  </details>

- **Q32 (`B`)** `SELECT` mein subquery use karke har customer ka order count dikhao. *(25 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, (SELECT COUNT(*) FROM orders o WHERE o.customer_id = c.customer_id) AS order_count FROM customers c;
  ```
  </details>

- **Q33 (`I`)** Har order mein average kitne units hote hain (`FROM` mein subquery)?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT ROUND(AVG(n), 2) AS avg_items FROM (SELECT order_id, SUM(quantity) AS n FROM order_items GROUP BY order_id) t;
  ```
  </details>

- **Q34 (`I`)** **Interview Classic:** Second-highest employee salary nikalo. *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT MAX(salary) AS second_highest FROM employees WHERE salary < (SELECT MAX(salary) FROM employees);
  ```
  </details>

- **Q35 (`C`)** Bina `LIMIT` ke 3rd-highest salary nikalo. *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT emp_name, salary FROM employees e WHERE 2 = (SELECT COUNT(DISTINCT salary) FROM employees WHERE salary > e.salary);
  ```
  </details>

- **Q36 (`C`)** Har city mein top earner kaun hai? *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT emp_name, city, salary FROM employees e WHERE salary = (SELECT MAX(salary) FROM employees WHERE city = e.city);
  ```
  </details>

---

## Chapter 16: Set Operators (`UNION`, `INTERSECT`, `EXCEPT`)

> [!NOTE]
> `INTERSECT` aur `EXCEPT` ke liye MySQL 8.0.31 ya naya version chahiye.

- **Q37 (`S`)** Customers aur employees ki saari cities dikhao (unique). *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT city FROM customers UNION SELECT city FROM employees;
  ```
  </details>

- **Q38 (`B`)** Customers aur riders ki cities duplicates ke saath dikhao (`UNION ALL`). *(34 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT city FROM customers UNION ALL SELECT city FROM riders;
  ```
  </details>

- **Q39 (`I`)** Kanpur ke customers, riders, aur employees ki ek directory banao role ke saath. *(11 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name AS person, 'Customer' AS role FROM customers WHERE city = 'Kanpur' UNION ALL SELECT rider_name, 'Rider' FROM riders WHERE city = 'Kanpur' UNION ALL SELECT emp_name, 'Employee' FROM employees WHERE city = 'Kanpur' ORDER BY role, person;
  ```
  </details>

- **Q40 (`B`)** Kaunsi cities mein customers aur employees dono hain? *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT city FROM customers INTERSECT SELECT city FROM employees;
  ```
  </details>

- **Q41 (`B`)** Kaunsi customer cities mein koi employee nahi hai? *(2 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT city FROM customers EXCEPT SELECT city FROM employees;
  ```
  </details>

- **Q42 (`I`)** Kaunsi rider cities mein koi employee nahi hai? *(2 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT city FROM riders EXCEPT SELECT city FROM employees;
  ```
  </details>

- **Q43 (`C`)** Kisne September se pehle bhi order kiya aur September ke baad bhi? *(11 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT customer_id FROM orders WHERE order_time < '2026-09-01' INTERSECT SELECT customer_id FROM orders WHERE order_time >= '2026-09-01';
  ```
  </details>

- **Q44 (`C`)** Kisne September se pehle order kiya par uske baad kabhi nahi? *(2 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT customer_id FROM orders WHERE order_time < '2026-09-01' EXCEPT SELECT customer_id FROM orders WHERE order_time >= '2026-09-01';
  ```
  </details>

---

## Chapter 17: Common Table Expressions (CTEs & `WITH RECURSIVE`)

- **Q45 (`S`)** Successful payments ko ek CTE mein rakho, phir count aur total nikalo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH paid AS (SELECT * FROM payments WHERE payment_status = 'Success') SELECT COUNT(*), SUM(amount) FROM paid;
  ```
  </details>

- **Q46 (`B`)** Top 5 spenders kaun hain? *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH spend AS (SELECT o.customer_id, SUM(p.amount) AS total FROM orders o JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY o.customer_id) SELECT c.full_name, s.total FROM spend s JOIN customers c USING (customer_id) ORDER BY s.total DESC LIMIT 5;
  ```
  </details>

- **Q47 (`I`)** Kaun average paying customer se zyada kharch karta hai (2 CTEs)? *(9 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH spend AS (SELECT o.customer_id, SUM(p.amount) AS total FROM orders o JOIN payments p USING (order_id) WHERE p.payment_status = 'Success' GROUP BY o.customer_id), avg_spend AS (SELECT AVG(total) AS a FROM spend) SELECT c.full_name, s.total FROM spend s JOIN customers c USING (customer_id) CROSS JOIN avg_spend WHERE s.total > a;
  ```
  </details>

- **Q48 (`C`)** Monthly revenue, pichle mahine ka revenue, aur growth percentage dikhao. *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH m AS (SELECT DATE_FORMAT(order_time, '%Y-%m') AS mth, SUM(amount) AS rev FROM orders JOIN payments USING (order_id) WHERE payment_status = 'Success' GROUP BY mth) SELECT cur.mth, cur.rev, prev.rev AS previous, ROUND(100 * (cur.rev - prev.rev) / prev.rev, 1) AS growth_pct FROM m cur LEFT JOIN m prev ON prev.mth = DATE_FORMAT(DATE_SUB(CONCAT(cur.mth,'-01'), INTERVAL 1 MONTH), '%Y-%m') ORDER BY cur.mth;
  ```
  </details>

- **Q49 (`B`)** `WITH RECURSIVE` se 1 se 10 tak numbers generate karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH RECURSIVE n AS (SELECT 1 AS x UNION ALL SELECT x + 1 FROM n WHERE x < 10) SELECT x FROM n;
  ```
  </details>

- **Q50 (`C`)** July 2026 ke har din ke orders count karo (jin din 0 orders the wo bhi!). *(31 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH RECURSIVE d AS (SELECT CAST('2026-07-01' AS DATE) AS day UNION ALL SELECT day + INTERVAL 1 DAY FROM d WHERE day < '2026-07-31') SELECT d.day, COUNT(o.order_id) AS orders_count FROM d LEFT JOIN orders o ON DATE(o.order_time) = d.day GROUP BY d.day ORDER BY d.day;
  ```
  </details>

- **Q51 (`I`)** Company mein har employee ka hierarchy level dikhao. *(12 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH RECURSIVE t AS (SELECT emp_id, emp_name, 1 AS lvl FROM employees WHERE manager_id IS NULL UNION ALL SELECT e.emp_id, e.emp_name, t.lvl + 1 FROM employees e JOIN t ON e.manager_id = t.emp_id) SELECT * FROM t ORDER BY lvl, emp_id;
  ```
  </details>

- **Q52 (`C`)** Operations Head (`emp_id = 2`) ko kitne log report karte hain aur poori team ki salary cost kya hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH RECURSIVE team AS (SELECT emp_id, emp_name, salary FROM employees WHERE emp_id = 2 UNION ALL SELECT e.emp_id, e.emp_name, e.salary FROM employees e JOIN team ON e.manager_id = team.emp_id) SELECT COUNT(*) - 1 AS reports, SUM(salary) AS team_cost FROM team;
  ```
  </details>

- **Q53 (`C`)** Har employee ki reporting chain (`CEO > Head > Manager`) print karo. *(12 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH RECURSIVE t AS (SELECT emp_id, CAST(emp_name AS CHAR(200)) AS path FROM employees WHERE manager_id IS NULL UNION ALL SELECT e.emp_id, CONCAT(t.path, ' > ', e.emp_name) FROM employees e JOIN t ON e.manager_id = t.emp_id) SELECT path FROM t ORDER BY path;
  ```
  </details>

---

## Chapter 18: Mixed Challenges

- **Q54 (`C`)** Har category ke 2 sabse mehange products dikhao. *(16 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT category_id, product_name, price FROM products p WHERE (SELECT COUNT(*) FROM products q WHERE q.category_id = p.category_id AND q.price > p.price) < 2 ORDER BY category_id, price DESC;
  ```
  </details>

- **Q55 (`C`)** Kisne Dairy (3) aur Bakery (4) dono items khareede hain? *(7 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT c.full_name FROM customers c JOIN orders o USING (customer_id) JOIN order_items i USING (order_id) JOIN products p USING (product_id) WHERE p.category_id IN (3,4) GROUP BY c.customer_id, c.full_name HAVING COUNT(DISTINCT p.category_id) = 2;
  ```
  </details>

- **Q56 (`C`)** 31 Dec 2026 tak kisne 60 din se order nahi kiya ya kabhi order nahi kiya? *(13 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT c.full_name, MAX(o.order_time) AS last_order FROM customers c LEFT JOIN orders o USING (customer_id) GROUP BY c.customer_id, c.full_name HAVING last_order IS NULL OR last_order < DATE_SUB('2026-12-31', INTERVAL 60 DAY);
  ```
  </details>

---
â¬…ï¸ [Part 2: Functions & Grouping](02_Part2_Functions_Grouping.md) Â· ðŸ  [Home](../README.md) Â· âž¡ï¸ [Part 4: Window Functions](04_Part4_Window_Functions.md)
