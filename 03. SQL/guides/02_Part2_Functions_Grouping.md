# ðŸ“— Part 2: Functions, `GROUP BY` & `HAVING` â€” Data Cleaner & Analyst (90 Missions)

> **Setup:** Pehle [`freshbasket_setup.sql`](../setup/freshbasket_setup.sql) run karo, phir [`freshbasket_part2_setup.sql`](../setup/freshbasket_part2_setup.sql) run karo (yeh `raw_leads` aur JSON `app_events` tables add karta hai).  
> **Answer Key File:** [`freshbasket_part2_answers.sql`](../answers/freshbasket_part2_answers.sql)

> **ðŸ’¬ Maya (Operations Lead):** *"Week 2 mein aapka promotion ho gaya hai! Ab aap sirf rows nahi nikal raheâ€”messy marketing leads clean karna, tax/dates calculate karna, JSON app events padhna, aur management ke liye `GROUP BY` reports banana aapka kaam hai."*

---

## Chapter 7: String Functions (Text Ki Safai-Sutai)

- **Q1 (`S`)** Har customer ko `Name (City)` format mein print karo. *(Hint: `CONCAT`)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT CONCAT(full_name, ' (', city, ')') AS label FROM customers;
  ```
  </details>

- **Q2 (`S`)** `|` se alag ki gayi contact line banao, bina extra `|` ke jab koi value missing ho. *(Hint: `CONCAT_WS`)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT CONCAT_WS(' | ', full_name, email, phone) AS contact FROM customers;
  ```
  </details>

- **Q3 (`S`)** Cities ko CAPITAL letters mein aur names ko small letters mein dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT UPPER(city), LOWER(full_name) FROM customers;
  ```
  </details>

- **Q4 (`S`)** Har customer name mein kitne characters hain aur kitne bytes hain, count karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, CHAR_LENGTH(full_name) AS chars, LENGTH(full_name) AS bytes FROM customers;
  ```
  </details>

- **Q5 (`S`)** `raw_leads` mein names ke aage-peeche ke extra spaces hatao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT lead_id, TRIM(raw_name) FROM raw_leads;
  ```
  </details>

- **Q6 (`B`)** Lead names ko sirf left se, sirf right se trim karo, aur phone ke aage ke `0` hatao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT LTRIM(raw_name), RTRIM(raw_name), TRIM(LEADING '0' FROM raw_phone) FROM raw_leads;
  ```
  </details>

- **Q7 (`S`)** Har product name se 3-letter code banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, LEFT(product_name, 3) AS code FROM products;
  ```
  </details>

- **Q8 (`B`)** Har phone ke aakhri 4, pehle 5, aur baaki 5 digits dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT RIGHT(phone, 4), SUBSTRING(phone, 1, 5), MID(phone, 6, 5) FROM customers;
  ```
  </details>

- **Q9 (`B`)** Full names ko `first_name` aur `last_name` mein todo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT SUBSTRING_INDEX(full_name, ' ', 1) AS first_name, SUBSTRING_INDEX(full_name, ' ', -1) AS last_name FROM customers;
  ```
  </details>

- **Q10 (`B`)** Har customer ka email domain (jaise `gmail.com`) nikalo. *(22 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT email, SUBSTRING_INDEX(email, '@', -1) AS domain FROM customers WHERE email IS NOT NULL;
  ```
  </details>

- **Q11 (`B`)** Lead emails mein `@` aur `.` kahan aate hain? `0` ka kya matlab hai? *(0 matlab wo character mila hi nahi!)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT raw_email, INSTR(raw_email, '@') AS a, LOCATE('.', raw_email) AS b, POSITION('@' IN raw_email) AS c FROM raw_leads;
  ```
  </details>

- **Q12 (`B`)** Lead phones se `-`, spaces, aur `+` hatao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT REPLACE(REPLACE(REPLACE(raw_phone, '-', ''), ' ', ''), '+', '') AS digits FROM raw_leads;
  ```
  </details>

- **Q13 (`I`)** Phone numbers ko mask karo taaki sirf aakhri 4 digits dikhein (jaise `******0001`). *(23 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT CONCAT(REPEAT('*', 6), RIGHT(phone, 4)) AS masked FROM customers WHERE phone IS NOT NULL;
  ```
  </details>

- **Q14 (`I`)** Har phone ke digits 3 se 7 ko `XXXXX` se chhupao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT INSERT(phone, 3, 5, 'XXXXX') FROM customers WHERE phone IS NOT NULL;
  ```
  </details>

- **Q15 (`B`)** `FB-000015` jaise invoice numbers banao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT CONCAT('FB-', LPAD(order_id, 6, '0')) AS invoice_no FROM orders;
  ```
  </details>

- **Q16 (`I`)** Ek menu print karo jahan product name ke baad dots `...` aur phir price ho.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT CONCAT(RPAD(product_name, 30, '.'), SPACE(2), price) AS menu_line FROM products;
  ```
  </details>

- **Q17 (`S`)** Har used coupon code ko ulta (`REVERSE`) dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT coupon_code, REVERSE(coupon_code) FROM orders WHERE coupon_code IS NOT NULL;
  ```
  </details>

- **Q18 (`B`)** Stock value ko comma separators ke saath (`FORMAT`) dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, FORMAT(price * stock_qty, 2) AS stock_value FROM products;
  ```
  </details>

- **Q19 (`C`)** Messy lead names ko proper case (jaise `Ravi Kumar`) mein badlo. *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT CONCAT(
    UPPER(LEFT(TRIM(raw_name), 1)),
    LOWER(SUBSTRING(SUBSTRING_INDEX(TRIM(raw_name), ' ', 1), 2)),
    ' ',
    UPPER(LEFT(SUBSTRING_INDEX(TRIM(raw_name), ' ', -1), 1)),
    LOWER(SUBSTRING(SUBSTRING_INDEX(TRIM(raw_name), ' ', -1), 2))
  ) AS clean_name FROM raw_leads;
  ```
  </details>

- **Q20 (`B`)** `'FRESH10'` vs `'fresh10'`, `'A'` vs `'B'`, aur `'B'` vs `'A'` compare karo (`STRCMP`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `0` = equal, `-1` = pehla chota, `1` = pehla bada.
  ```sql
  SELECT STRCMP('FRESH10','fresh10'), STRCMP('A','B'), STRCMP('B','A');
  ```
  </details>

- **Q21 (`I`)** Orders ko custom order mein sort karo: pehle `Placed`, phir `Cancelled`, phir `Delivered`.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, status FROM orders ORDER BY FIELD(status, 'Placed', 'Cancelled', 'Delivered'), order_id;
  ```
  </details>

- **Q22 (`I`)** Kaunse leads `dairy` mein interested hain? *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT lead_id FROM raw_leads WHERE FIND_IN_SET('dairy', interests) > 0;
  ```
  </details>

- **Q23 (`C`)** `'Bronze','Silver','Gold'` mein se 2nd item chuno, aur `A` / `a` ke ASCII codes dekho.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT ELT(2, 'Bronze','Silver','Gold'), ASCII('A'), CHAR(65 USING utf8mb4), ORD('a');
  ```
  </details>

- **Q24 (`C`)** `'FB'` ko hex aur wapas, `10` ko binary mein, aur `'Raj''s shop'` ko safely quote karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT HEX('FB'), UNHEX('4642') = 'FB', BIN(10), QUOTE('Raj''s shop');
  ```
  </details>

- **Q25 (`C`)** Ek caller bolti hai uska naam *"Meera"* jaisa sound karta hai. Use dhoondho! *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, SOUNDEX(full_name) FROM customers WHERE SOUNDEX('Meera') = SOUNDEX(SUBSTRING_INDEX(full_name,' ',1));
  ```
  </details>

---

## Chapter 8: Numeric Functions (Dhande Ka Math)

- **Q26 (`S`)** Prices mein 18% GST jodo aur `ROUND`, `CEIL`, `FLOOR`, `TRUNCATE` compare karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, ROUND(price * 1.18, 1), CEIL(price * 1.18), FLOOR(price * 1.18), TRUNCATE(price * 1.18, 1) FROM products;
  ```
  </details>

- **Q27 (`B`)** Har payment ko nearest 10 par round karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, amount, ROUND(amount, -1) AS nearest_ten FROM payments;
  ```
  </details>

- **Q28 (`B`)** Har price â‚¹100 se kitni door hai (`ABS`) aur kis direction mein (`SIGN`)?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price - 100 AS gap, ABS(price - 100), SIGN(price - 100) FROM products;
  ```
  </details>

- **Q29 (`I`)** Stock ko 12-12 ke cartons mein pack karo: kitne poore cartons aur kitne loose items bache?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, stock_qty DIV 12 AS cartons, MOD(stock_qty, 12) AS loose FROM products;
  ```
  </details>

- **Q30 (`B`)** Har 10th order ko gift milta hai. Winners dhoondho! *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id FROM orders WHERE MOD(order_id, 10) = 0;
  ```
  </details>

- **Q31 (`B`)** 3 saal ke liye 5% compound growth (`POW`), `SQRT(144)`, `EXP(1)`, `LN(100)`, `LOG10(1000)`, `PI()` nikalo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT POW(1.05, 3), SQRT(144), EXP(1), LN(100), LOG10(1000), PI();
  ```
  </details>

- **Q32 (`I`)** Clearance price = 80% of price, par kabhi â‚¹50 se kam nahi (`GREATEST`). Display price â‚¹300 par cap karo (`LEAST`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, GREATEST(price * 0.8, 50) AS floor_price, LEAST(price, 300) AS capped FROM products;
  ```
  </details>

- **Q33 (`S`)** Lucky offer ke liye 3 random products chuno.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name FROM products ORDER BY RAND() LIMIT 3;
  ```
  </details>

---

## Chapter 9: Date & Time Functions (Kab Kya Hua?)

- **Q34 (`S`)** Aaj ki date aur abhi ka time dikhao. `NOW()` aur `SYSDATE()` mein kya farak hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `NOW()` statement start hone ka time deta hai; `SYSDATE()` exact call time deta hai.
  ```sql
  SELECT CURDATE(), CURTIME(), NOW(), SYSDATE();
  ```
  </details>

- **Q35 (`S`)** Har order ki `DATE` aur `TIME` alag-alag dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, DATE(order_time), TIME(order_time) FROM orders;
  ```
  </details>

- **Q36 (`S`)** Har order ka year, month, day, month name aur quarter nikalo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, YEAR(order_time), MONTH(order_time), DAY(order_time), MONTHNAME(order_time), QUARTER(order_time) FROM orders;
  ```
  </details>

- **Q37 (`B`)** Weekend (Saturday/Sunday) wale orders dhoondho. *(17 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, DAYNAME(order_time) FROM orders WHERE DAYOFWEEK(order_time) IN (1,7);
  ```
  </details>

- **Q38 (`B`)** Shaam 6 baje (18:00) ya uske baad aaye orders dikhao. *(14 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id FROM orders WHERE HOUR(order_time) >= 18;
  ```
  </details>

- **Q39 (`I`)** Har order ka day of year, week number, minute, aur year-month dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, DAYOFYEAR(order_time), WEEK(order_time), MINUTE(order_time), EXTRACT(YEAR_MONTH FROM order_time) FROM orders;
  ```
  </details>

- **Q40 (`B`)** Order times ko `01-Jul-2026 10:35 AM` format mein print karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, DATE_FORMAT(order_time, '%d-%b-%Y %h:%i %p') AS printed FROM orders;
  ```
  </details>

- **Q41 (`I`)** `raw_leads` ki text dates (`dd/mm/yyyy`) ko asli `DATE` mein badlo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT lead_id, STR_TO_DATE(joined_text, '%d/%m/%Y') AS joined FROM raw_leads;
  ```
  </details>

- **Q42 (`B`)** 31 Dec 2026 ke hisab se har product ke expire hone mein kitne din bache hain? *(28 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, DATEDIFF(expiry_date, '2026-12-31') AS days_left FROM products WHERE expiry_date IS NOT NULL;
  ```
  </details>

- **Q43 (`I`)** 1 Jan 2027 ke 60 din ke andar kaunse products expire ho rahe hain? *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, expiry_date FROM products WHERE expiry_date BETWEEN '2027-01-01' AND DATE_ADD('2027-01-01', INTERVAL 60 DAY);
  ```
  </details>

- **Q44 (`B`)** Promised delivery time (+30 mins) aur order se 1 din pehle ka time dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, DATE_ADD(order_time, INTERVAL 30 MINUTE) AS promised, DATE_SUB(order_time, INTERVAL 1 DAY) AS day_before FROM orders;
  ```
  </details>

- **Q45 (`I`)** 31 Dec 2026 tak har customer ko humare saath kitne poore mahine ho gaye?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, TIMESTAMPDIFF(MONTH, signup_date, '2026-12-31') AS months FROM customers;
  ```
  </details>

- **Q46 (`B`)** 18:20 par place hua order 19:05 par deliver hua. Kitna time laga?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT TIMEDIFF('2026-12-25 19:05:00', '2026-12-25 18:20:00');
  ```
  </details>

- **Q47 (`I`)** Feb 2028 ka aakhri din aur 2026 ka 100th din nikalo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT LAST_DAY('2028-02-10'), MAKEDATE(2026, 100);
  ```
  </details>

- **Q48 (`C`)** 3 order times ko Unix timestamps mein badlo aur wapas convert karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, UNIX_TIMESTAMP(order_time), FROM_UNIXTIME(UNIX_TIMESTAMP(order_time)) FROM orders LIMIT 3;
  ```
  </details>

---

## Chapter 10: Conditional & Conversion Functions (`IF`, `CASE`, `CAST`)

- **Q49 (`S`)** Har product ko `'Out'` ya `'Available'` label do.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, IF(stock_qty = 0, 'Out', 'Available') AS availability FROM products;
  ```
  </details>

- **Q50 (`S`)** Jahan rider rating `NULL` ho wahan `'New rider'` dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT rider_name, IFNULL(rating, 'New rider') AS rating FROM riders;
  ```
  </details>

- **Q51 (`B`)** Products ko price bands mein baanto: `<50` Budget, `<=150` Regular, baaki Premium.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, CASE WHEN price < 50 THEN 'Budget' WHEN price <= 150 THEN 'Regular' ELSE 'Premium' END AS band FROM products;
  ```
  </details>

- **Q52 (`B`)** Order statuses ko customer message mein badlo: `Placed` â†’ Preparing, `Delivered` â†’ Done, baaki â†’ Closed.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, CASE status WHEN 'Placed' THEN 'Preparing' WHEN 'Delivered' THEN 'Done' ELSE 'Closed' END AS message FROM orders;
  ```
  </details>

- **Q53 (`I`)** `price / stock_qty` nikalo bina divide-by-zero error ke!
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price / NULLIF(stock_qty, 0) AS ratio FROM products;
  ```
  </details>

- **Q54 (`B`)** Email chuno, nahi toh phone, nahi toh `'Unreachable'`.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, COALESCE(email, phone, 'Unreachable') AS reach_on FROM customers;
  ```
  </details>

- **Q55 (`I`)** Price ko integer aur text mein badlo, aur `'2026-12-25'` ko `DATE` mein.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT CAST(price AS SIGNED), CONCAT('Rs ', CAST(price AS CHAR)), CONVERT('2026-12-25', DATE) FROM products LIMIT 5;
  ```
  </details>

---

## Chapter 11: Regex, JSON & System Functions

- **Q56 (`I`)** Missing ya galat format wale lead emails dhoondho. *(2 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT lead_id, raw_email FROM raw_leads WHERE TRIM(raw_email) NOT REGEXP '^[A-Za-z0-9._]+@[A-Za-z0-9.]+\\.[a-z]+$' OR raw_email IS NULL;
  ```
  </details>

- **Q57 (`I`)** Lead phones mein sirf digits rakho (`REGEXP_REPLACE`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT lead_id, REGEXP_REPLACE(raw_phone, '[^0-9]', '') AS digits FROM raw_leads;
  ```
  </details>

- **Q58 (`C`)** Product names se pack size (jaise `1kg`, `200g`) nikalo aur pehla digit kahan aata hai batao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, REGEXP_SUBSTR(product_name, '[0-9]+ ?(kg|g|ml|L)') AS pack, REGEXP_INSTR(product_name, '[0-9]') AS first_digit FROM products;
  ```
  </details>

- **Q59 (`B`)** Har `app_events` row se `action` aur `device` nikalo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT event_id, JSON_UNQUOTE(JSON_EXTRACT(details, '$.action')) AS action, JSON_UNQUOTE(JSON_EXTRACT(details, '$.device')) AS device FROM app_events;
  ```
  </details>

- **Q60 (`I`)** Kaunse searches mein 0 results aaye? *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT event_id FROM app_events WHERE JSON_UNQUOTE(JSON_EXTRACT(details, '$.action')) = 'search' AND JSON_EXTRACT(details, '$.results') = 0;
  ```
  </details>

- **Q61 (`C`)** Kaunse events `dairy` tagged hain, aur unme kitne tags hain? *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT event_id, JSON_LENGTH(details, '$.tags') AS tags FROM app_events WHERE JSON_CONTAINS(details, '"dairy"', '$.tags');
  ```
  </details>

- **Q62 (`I`)** Kanpur customers ko JSON object mein convert karo. *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT JSON_OBJECT('id', customer_id, 'name', full_name) FROM customers WHERE city = 'Kanpur';
  ```
  </details>

- **Q63 (`B`)** Current database, user, server version aur ek UUID dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT DATABASE(), CURRENT_USER(), VERSION(), UUID();
  ```
  </details>

---

## Chapter 12: Aggregate Functions (`COUNT`, `SUM`, `AVG`, `MIN`, `MAX`)

- **Q64 (`S`)** Total kitne customers hain?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT COUNT(*) FROM customers;
  ```
  </details>

- **Q65 (`B`)** Total customers, email wale customers, aur unique cities count karo. Numbers alag kyun hain?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `COUNT(email)` `NULL` values ko skip kar deta hai!
  ```sql
  SELECT COUNT(*) AS all_rows, COUNT(email) AS with_email, COUNT(DISTINCT city) AS cities FROM customers;
  ```
  </details>

- **Q66 (`S`)** Total successful payment amount kya hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT SUM(amount) FROM payments WHERE payment_status = 'Success';
  ```
  </details>

- **Q67 (`S`)** Average product price kya hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT ROUND(AVG(price), 2) FROM products;
  ```
  </details>

- **Q68 (`S`)** Sabse sasta aur sabse mehanga price kya hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT MIN(price), MAX(price) FROM products;
  ```
  </details>

- **Q69 (`I`)** Average rider rating compare karo: unrated riders ko ignore karke vs unhe `0` maankar. Kaunsa fair hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `NULL` ignore karna fair haiâ€”naya rider zero rated nahi hota!
  ```sql
  SELECT AVG(rating), AVG(COALESCE(rating, 0)) FROM riders;
  ```
  </details>

- **Q70 (`B`)** Poore store ke total stock ki value kya hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT SUM(price * stock_qty) FROM products;
  ```
  </details>

- **Q71 (`C`)** Payment amounts kitne spread out hain? Population aur sample standard deviation/variance compare karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT ROUND(STDDEV_POP(amount),2), ROUND(STDDEV_SAMP(amount),2), ROUND(VAR_POP(amount),2), ROUND(VAR_SAMP(amount),2) FROM payments;
  ```
  </details>

---

## Chapter 13: `GROUP BY` & `HAVING` (Management Reports)

```mermaid
flowchart LR
    A["FROM"] --> B["WHERE\n(rows filter)"]
    B --> C["GROUP BY\n(buckets banao)"]
    C --> D["HAVING\n(buckets filter)"]
    D --> E["SELECT"]
```

- **Q72 (`S`)** Har city mein kitne customers hain? *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT city, COUNT(*) AS customers FROM customers GROUP BY city;
  ```
  </details>

- **Q73 (`S`)** Status ke hisab se orders count karo. *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT status, COUNT(*) FROM orders GROUP BY status;
  ```
  </details>

- **Q74 (`B`)** Successful payments ke liye har `payment_mode` ka count, total, aur average dikhao. *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT payment_mode, COUNT(*) AS n, SUM(amount) AS total, ROUND(AVG(amount),2) AS avg_amt FROM payments WHERE payment_status = 'Success' GROUP BY payment_mode;
  ```
  </details>

- **Q75 (`B`)** Har category mein kitne products hain aur min/max price kya hai? *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT category_id, COUNT(*), MIN(price), MAX(price) FROM products GROUP BY category_id;
  ```
  </details>

- **Q76 (`B`)** Har mahine kitne orders place hue? *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT DATE_FORMAT(order_time, '%Y-%m') AS mth, COUNT(*) FROM orders GROUP BY mth ORDER BY mth;
  ```
  </details>

- **Q77 (`I`)** City aur membership (`is_member`) ke hisab se customers count karo. *(9 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT city, is_member, COUNT(*) FROM customers GROUP BY city, is_member;
  ```
  </details>

- **Q78 (`B`)** Kin cities mein 4 se zyada customers hain? *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT city, COUNT(*) AS n FROM customers GROUP BY city HAVING COUNT(*) > 4;
  ```
  </details>

- **Q79 (`I`)** Kin customers ne 4 ya zyada orders kiye hain? *(7 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT customer_id, COUNT(*) AS orders_placed FROM orders GROUP BY customer_id HAVING COUNT(*) >= 4;
  ```
  </details>

- **Q80 (`I`)** Units ordered ke hisab se top 5 products kaunse hain? *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_id, SUM(quantity) AS units FROM order_items GROUP BY product_id ORDER BY units DESC, product_id LIMIT 5;
  ```
  </details>

- **Q81 (`I`)** Kaunse orders â‚¹500 se zyada ke hain? *(32 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, SUM(quantity * unit_price) AS bill FROM order_items GROUP BY order_id HAVING bill > 500;
  ```
  </details>

- **Q82 (`I`)** Har city ke saare customer names ek hi cell mein comma-separated dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT city, GROUP_CONCAT(full_name ORDER BY full_name SEPARATOR ', ') AS names FROM customers GROUP BY city;
  ```
  </details>

- **Q83 (`C`)** Ek hi row mein `delivered` count, `cancelled` count, aur cancellation percentage dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT SUM(status = 'Delivered') AS delivered, SUM(status = 'Cancelled') AS cancelled, ROUND(100 * AVG(status = 'Cancelled'), 2) AS cancel_pct FROM orders;
  ```
  </details>

- **Q84 (`C`)** Har mahine coupon wale aur bina coupon wale orders count karo. *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT DATE_FORMAT(order_time, '%Y-%m') AS mth, COUNT(CASE WHEN coupon_code IS NOT NULL THEN 1 END) AS with_coupon, COUNT(CASE WHEN coupon_code IS NULL THEN 1 END) AS without_coupon FROM orders GROUP BY mth ORDER BY mth;
  ```
  </details>

- **Q85 (`I`)** Payment mode ke hisab se total payments, ek grand total row ke saath (`WITH ROLLUP`). *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT payment_mode, SUM(amount) FROM payments GROUP BY payment_mode WITH ROLLUP;
  ```
  </details>

- **Q86 (`I`)** Har category ke products ko ek JSON array mein dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT category_id, JSON_ARRAYAGG(product_name) FROM products GROUP BY category_id;
  ```
  </details>

- **Q87 (`C`)** Har price band (Budget/Regular/Premium) mein kitne products hain? *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT CASE WHEN price < 50 THEN 'Budget' WHEN price <= 150 THEN 'Regular' ELSE 'Premium' END AS band, COUNT(*) FROM products GROUP BY band;
  ```
  </details>

- **Q88 (`C`)** Kis weekday par sabse zyada orders aate hain? *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT DAYNAME(order_time) AS day_name, COUNT(*) AS n FROM orders GROUP BY day_name ORDER BY n DESC, day_name LIMIT 1;
  ```
  </details>

- **Q89 (`I`)** **Interview Classic:** Check karo ki koi email 2 baar registered toh nahi hai. Empty result ka kya matlab hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Empty result matlab sabhi emails unique hainâ€”koi duplicate nahi!
  ```sql
  SELECT email, COUNT(*) FROM customers WHERE email IS NOT NULL GROUP BY email HAVING COUNT(*) > 1;
  ```
  </details>

- **Q90 (`C`)** Kin categories mein kam se kam ek out-of-stock product hai, aur us category mein total kitne products hain? *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT category_id, SUM(stock_qty = 0) AS out_of_stock, COUNT(*) AS total FROM products GROUP BY category_id HAVING out_of_stock > 0;
  ```
  </details>

---
â¬…ï¸ [Part 1: Foundations](01_Part1_Foundations.md) Â· ðŸ  [Home](../README.md) Â· âž¡ï¸ [Part 3: Joins, Subqueries & CTEs](03_Part3_Joins_Subqueries_CTEs.md)
