# ðŸ“• Part 4: Window Functions â€” Growth & Retention Pro (45 Missions)

> **Setup:** Pehle [`freshbasket_setup.sql`](../setup/freshbasket_setup.sql), phir [`freshbasket_part3_setup.sql`](../setup/freshbasket_part3_setup.sql), phir [`freshbasket_part4_setup.sql`](../setup/freshbasket_part4_setup.sql) run karo (yeh `app_logins` aur `signup_imports` add karta hai).  
> **Answer Key File:** [`freshbasket_part4_answers.sql`](../answers/freshbasket_part4_answers.sql)

> **ðŸ’¬ Maya:** *"Week 4! `GROUP BY` saari rows ko sikod kar ek row bana deta haiâ€”par kabhi-kabhi humein har row bhi chahiye hoti hai AUR uske bagal mein total/rank/previous value bhi! Yahi kaam **Window Functions** (`OVER (...)`) karte hain."*

```mermaid
flowchart LR
    G["GROUP BY\n10 rows -> 3 summary rows"]
    W["WINDOW FUNCTION (OVER)\n10 rows -> 10 rows (har row ke saath rank/total!)"]
```

---

## Chapter 19: `OVER` aur `PARTITION BY`

- **Q1 (`S`)** Har product ke price ke bagal mein overall average price dikhao. *(32 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price, AVG(price) OVER () AS overall_avg FROM products;
  ```
  </details>

- **Q2 (`S`)** Har customer ke bagal mein dikhao ki unke city mein total kitne customers hain. *(25 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, city, COUNT(*) OVER (PARTITION BY city) AS city_customers FROM customers;
  ```
  </details>

- **Q3 (`B`)** Har product apni category ke average price se kitna door hai? *(32 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, category_id, price, price - AVG(price) OVER (PARTITION BY category_id) AS vs_category FROM products;
  ```
  </details>

- **Q4 (`B`)** Har successful payment total successful revenue ka kitna percentage hai? *(52 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, ROUND(100 * amount / SUM(amount) OVER (), 2) AS pct FROM payments WHERE payment_status = 'Success';
  ```
  </details>

---

## Chapter 20: Ranking (`ROW_NUMBER`, `RANK`, `DENSE_RANK`, `NTILE`)

> [!TIP]
> **Farak yaad rakho:** `ROW_NUMBER` kabhi tie nahi karta (1,2,3,4). `RANK` tie par number skip karta hai (1,2,2,4). `DENSE_RANK` skip nahi karta (1,2,2,3).

- **Q5 (`S`)** Saare orders ko time ke order mein number do (`ROW_NUMBER`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, order_time, ROW_NUMBER() OVER (ORDER BY order_time) AS seq FROM orders;
  ```
  </details>

- **Q6 (`B`)** Har customer ki visits number karo: 1st order, 2nd order, etc.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, customer_id, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_time) AS visit_no FROM orders;
  ```
  </details>

- **Q7 (`B`)** Products ko price ke hisab se `RANK` karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price, RANK() OVER (ORDER BY price DESC) AS rnk FROM products;
  ```
  </details>

- **Q8 (`I`)** Employee salaries par teeno ranking functions ek named `WINDOW w` use karke compare karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT emp_name, salary, ROW_NUMBER() OVER w AS rn, RANK() OVER w AS rnk, DENSE_RANK() OVER w AS dense FROM employees WINDOW w AS (ORDER BY salary DESC);
  ```
  </details>

- **Q9 (`I`)** Third-highest salary nikalo (`DENSE_RANK`). *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT * FROM (SELECT emp_name, salary, DENSE_RANK() OVER (ORDER BY salary DESC) AS d FROM employees) t WHERE d = 3;
  ```
  </details>

- **Q10 (`I`)** Har category ke top 2 costliest products dikhao. *(16 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT * FROM (SELECT category_id, product_name, price, ROW_NUMBER() OVER (PARTITION BY category_id ORDER BY price DESC, product_id) AS rn FROM products) t WHERE rn <= 2;
  ```
  </details>

- **Q11 (`I`)** Har city mein best-paid employee kaun hai? *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT * FROM (SELECT city, emp_name, salary, RANK() OVER (PARTITION BY city ORDER BY salary DESC) AS r FROM employees) t WHERE r = 1;
  ```
  </details>

- **Q12 (`I`)** Har customer ka sirf latest order dikhao. *(21 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT * FROM (SELECT o.*, ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_time DESC) AS rn FROM orders o) t WHERE rn = 1;
  ```
  </details>

- **Q13 (`B`)** Products ko 4 price groups (`NTILE(4)`) mein baanto.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price, NTILE(4) OVER (ORDER BY price) AS quartile FROM products;
  ```
  </details>

- **Q14 (`C`)** Har rider ki salary baakiyon ke muqable kahan khadi hai (`PERCENT_RANK`, `CUME_DIST`)?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT rider_name, monthly_salary, PERCENT_RANK() OVER (ORDER BY monthly_salary) AS pr, CUME_DIST() OVER (ORDER BY monthly_salary) AS cd FROM riders;
  ```
  </details>

- **Q15 (`C`)** Kaunse products price mein top 20% mein aate hain? *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT * FROM (SELECT product_name, price, CUME_DIST() OVER (ORDER BY price DESC) AS cd FROM products) t WHERE cd <= 0.2;
  ```
  </details>

- **Q16 (`I`)** `signup_imports` mein duplicate sign-up rows dhoondho (har email ka sabse pehla import original maankar). *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT * FROM (SELECT row_id, email, ROW_NUMBER() OVER (PARTITION BY email ORDER BY imported_at) AS rn FROM signup_imports) t WHERE rn > 1;
  ```
  </details>

- **Q17 (`C`)** Duplicates delete karo, par har email ka **latest** import bachakar rakho! (Q16 ke baad run karo.)
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DELETE FROM signup_imports WHERE row_id IN (SELECT row_id FROM (SELECT row_id, ROW_NUMBER() OVER (PARTITION BY email ORDER BY imported_at DESC) AS rn FROM signup_imports) t WHERE rn > 1);
  ```
  </details>

---

## Chapter 21: `LAG` aur `LEAD` (Pichli aur Agli Row Dekhna)

- **Q18 (`S`)** Har payment ke saath pichle payment ka amount dikhao (`LAG`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, LAG(amount) OVER (ORDER BY order_id) AS previous FROM payments;
  ```
  </details>

- **Q19 (`S`)** Har order ke baad agla order kab aaya (`LEAD`)?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, LEAD(order_time) OVER (ORDER BY order_time) AS next_order FROM orders;
  ```
  </details>

- **Q20 (`I`)** Ek customer ke lagatar 2 orders ke beech kitne dinon ka gap tha?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT customer_id, order_id, DATEDIFF(order_time, LAG(order_time) OVER (PARTITION BY customer_id ORDER BY order_time)) AS gap_days FROM orders;
  ```
  </details>

- **Q21 (`B`)** Pichle payment se kitna change aaya (pehli row ke liye `0` maan lo)?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, amount - LAG(amount, 1, 0) OVER (ORDER BY order_id) AS diff FROM payments;
  ```
  </details>

- **Q22 (`I`)** 2 payments peeche aur 2 payments aage ke amounts dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, LAG(amount, 2) OVER (ORDER BY order_id) AS two_back, LEAD(amount, 2) OVER (ORDER BY order_id) AS two_ahead FROM payments;
  ```
  </details>

- **Q23 (`C`)** Bina self-join ke month-on-month revenue growth % nikalo. *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH m AS (SELECT DATE_FORMAT(order_time, '%Y-%m') AS mth, SUM(amount) AS rev FROM orders JOIN payments USING (order_id) WHERE payment_status = 'Success' GROUP BY mth) SELECT mth, rev, ROUND(100 * (rev - LAG(rev) OVER (ORDER BY mth)) / LAG(rev) OVER (ORDER BY mth), 1) AS growth_pct FROM m;
  ```
  </details>

---

## Chapter 22: `FIRST_VALUE`, `LAST_VALUE` aur `NTH_VALUE`

- **Q24 (`B`)** Har product ke bagal mein uski category ka sabse sasta product dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT category_id, product_name, FIRST_VALUE(product_name) OVER (PARTITION BY category_id ORDER BY price, product_id) AS cheapest FROM products;
  ```
  </details>

- **Q25 (`C`)** `LAST_VALUE` se category ka sabse mehanga product dikhao. Frame clause kyun zaroori hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Default frame sirf `CURRENT ROW` tak ruk jata hai, isliye `UNBOUNDED FOLLOWING` likhna padta hai!
  ```sql
  SELECT category_id, product_name, LAST_VALUE(product_name) OVER (PARTITION BY category_id ORDER BY price, product_id ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS costliest FROM products;
  ```
  </details>

- **Q26 (`I`)** Har employee ke saamne second-highest salary dikhao (`NTH_VALUE`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT emp_name, salary, NTH_VALUE(salary, 2) OVER (ORDER BY salary DESC ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING) AS second_best FROM employees;
  ```
  </details>

---

## Chapter 23: Running Totals & Frames

- **Q27 (`B`)** Successful revenue ka running total dikhao. *(52 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, SUM(amount) OVER (ORDER BY order_id) AS running_total FROM payments WHERE payment_status = 'Success';
  ```
  </details>

- **Q28 (`I`)** Har successful order ke baad customer ka lifetime spend track karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT o.customer_id, o.order_id, p.amount, SUM(p.amount) OVER (PARTITION BY o.customer_id ORDER BY o.order_time) AS lifetime_value FROM orders o JOIN payments p USING (order_id) WHERE p.payment_status = 'Success';
  ```
  </details>

- **Q29 (`B`)** Har order ke bagal mein ab tak ke orders ki ginti aur latest time dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, COUNT(*) OVER (ORDER BY order_time) AS orders_so_far, MAX(order_time) OVER (ORDER BY order_time) AS latest FROM orders;
  ```
  </details>

- **Q30 (`I`)** Ab tak dekha gaya highest aur lowest payment track karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, MAX(amount) OVER (ORDER BY order_id) AS record_so_far, MIN(amount) OVER (ORDER BY order_id) AS lowest_so_far FROM payments;
  ```
  </details>

- **Q31 (`I`)** 3-payment moving average nikalo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, ROUND(AVG(amount) OVER (ORDER BY order_id ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 2) AS moving_avg FROM payments;
  ```
  </details>

- **Q32 (`I`)** Har payment mein uske ek peeche aur ek aage wale payment ko jodo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, SUM(amount) OVER (ORDER BY order_id ROWS BETWEEN 1 PRECEDING AND 1 FOLLOWING) AS around FROM payments;
  ```
  </details>

- **Q33 (`C`)** Har payment se lekar aakhri payment tak kitna amount bacha hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, SUM(amount) OVER (ORDER BY order_id ROWS BETWEEN CURRENT ROW AND UNBOUNDED FOLLOWING) AS remaining FROM payments;
  ```
  </details>

- **Q34 (`C`)** `ROWS` vs `RANGE` se price ka running total compare karoâ€”barabar prices par fark kyun aata hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `RANGE` equal values ko ek saath jodta hai; `ROWS` ek-ek row karke.
  ```sql
  SELECT price, product_name, SUM(price) OVER (ORDER BY price ROWS UNBOUNDED PRECEDING) AS by_rows, SUM(price) OVER (ORDER BY price RANGE UNBOUNDED PRECEDING) AS by_range FROM products;
  ```
  </details>

- **Q35 (`C`)** Har order ke liye pichle 7 dinon ke orders count karo (`RANGE` with `INTERVAL`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, order_time, COUNT(*) OVER (ORDER BY order_time RANGE BETWEEN INTERVAL 7 DAY PRECEDING AND CURRENT ROW) AS orders_last_7_days FROM orders;
  ```
  </details>

- **Q36 (`C`)** Har product ke â‚¹10 ke daayre (`Â±10`) mein kitne products hain?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT price, COUNT(*) OVER (ORDER BY price RANGE BETWEEN 10 PRECEDING AND 10 FOLLOWING) AS similar_priced FROM products;
  ```
  </details>

---

## Chapter 24: Business & Interview Problems

- **Q37 (`C`)** Median product price nikalo. *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH r AS (SELECT price, ROW_NUMBER() OVER (ORDER BY price) AS rn, COUNT(*) OVER () AS n FROM products) SELECT AVG(price) AS median FROM r WHERE rn IN (FLOOR((n + 1) / 2), CEIL((n + 1) / 2));
  ```
  </details>

- **Q38 (`I`)** Categories ko stock value se rank karo aur har ek ka % share dikhao. *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH s AS (SELECT category_id, SUM(price * stock_qty) AS v FROM products GROUP BY category_id) SELECT category_id, v, RANK() OVER (ORDER BY v DESC) AS rnk, ROUND(100 * v / SUM(v) OVER (), 2) AS share FROM s;
  ```
  </details>

- **Q39 (`C`)** Kaunse best-selling products milkar pehle 80% item sales banate hain (Pareto 80/20)? *(16 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH s AS (SELECT product_id, SUM(quantity * unit_price) AS rev FROM order_items GROUP BY product_id), t AS (SELECT product_id, rev, SUM(rev) OVER (ORDER BY rev DESC, product_id) AS run, SUM(rev) OVER () AS total FROM s) SELECT product_id, rev, ROUND(100 * run / total, 1) AS cum_pct FROM t WHERE run - rev < 0.8 * total;
  ```
  </details>

- **Q40 (`C`)** Lagatar login days ki har streak dhoondho (Gaps & Islands). *(7 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH d AS (SELECT DISTINCT customer_id, DATE(login_time) AS day FROM app_logins), g AS (SELECT customer_id, day, DATE_SUB(day, INTERVAL ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY day) DAY) AS grp FROM d) SELECT customer_id, MIN(day) AS start_day, MAX(day) AS end_day, COUNT(*) AS days FROM g GROUP BY customer_id, grp ORDER BY customer_id, start_day;
  ```
  </details>

- **Q41 (`C`)** Kin customers ne 3 ya zyada din lagatar login kiya, aur unki longest streak kya thi? *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH d AS (SELECT DISTINCT customer_id, DATE(login_time) AS day FROM app_logins), g AS (SELECT customer_id, DATE_SUB(day, INTERVAL ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY day) DAY) AS grp FROM d), s AS (SELECT customer_id, COUNT(*) AS days FROM g GROUP BY customer_id, grp) SELECT customer_id, MAX(days) AS longest FROM s GROUP BY customer_id HAVING longest >= 3;
  ```
  </details>

- **Q42 (`C`)** Har customer ke logins ke beech ke date gaps dikhao. *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH d AS (SELECT DISTINCT customer_id, DATE(login_time) AS day FROM app_logins), g AS (SELECT customer_id, day, LEAD(day) OVER (PARTITION BY customer_id ORDER BY day) AS next_day FROM d) SELECT customer_id, day + INTERVAL 1 DAY AS gap_start, next_day - INTERVAL 1 DAY AS gap_end FROM g WHERE DATEDIFF(next_day, day) > 1;
  ```
  </details>

- **Q43 (`C`)** Logins ko sessions mein baanto (30+ min idle = naya session). *(17 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH f AS (SELECT customer_id, login_time, CASE WHEN TIMESTAMPDIFF(MINUTE, LAG(login_time) OVER (PARTITION BY customer_id ORDER BY login_time), login_time) <= 30 THEN 0 ELSE 1 END AS is_new FROM app_logins) SELECT customer_id, login_time, SUM(is_new) OVER (PARTITION BY customer_id ORDER BY login_time) AS session_no FROM f;
  ```
  </details>

- **Q44 (`I`)** Har customer ka pehla aur latest payment mode dikhao. *(21 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT DISTINCT customer_id, FIRST_VALUE(payment_mode) OVER (PARTITION BY customer_id ORDER BY order_time) AS first_mode, FIRST_VALUE(payment_mode) OVER (PARTITION BY customer_id ORDER BY order_time DESC) AS latest_mode FROM orders JOIN payments USING (order_id);
  ```
  </details>

- **Q45 (`C`)** Har mahine kitne **naye** aur kitne **returning** customers the? *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  WITH c AS (SELECT customer_id, DATE_FORMAT(order_time, '%Y-%m') AS mth, DATE_FORMAT(MIN(order_time) OVER (PARTITION BY customer_id), '%Y-%m') AS first_mth FROM orders) SELECT mth, COUNT(DISTINCT CASE WHEN mth = first_mth THEN customer_id END) AS new_customers, COUNT(DISTINCT CASE WHEN mth > first_mth THEN customer_id END) AS returning_customers FROM c GROUP BY mth ORDER BY mth;
  ```
  </details>

---
â¬…ï¸ [Part 3: Joins, Subqueries & CTEs](03_Part3_Joins_Subqueries_CTEs.md) Â· ðŸ  [Home](../README.md) Â· âž¡ï¸ [Part 5: Views & Indexes](05_Part5_Views_Indexes.md)
