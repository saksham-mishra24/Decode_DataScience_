# ðŸ“˜ Part 1: Foundations â€” FreshBasket Mein Aapka Pehla Hafta (60 Missions)

> **Setup:** Sirf [`freshbasket_setup.sql`](../setup/freshbasket_setup.sql) run karo.  
> **Answer Key File:** [`freshbasket_part1_answers.sql`](../answers/freshbasket_part1_answers.sql)  
> **Levels:** `S` Starter Â· `B` Basic Â· `I` Intermediate Â· `C` Challenge

---

## ðŸ—ºï¸ FreshBasket Database Ka Naksha

```mermaid
erDiagram
    CUSTOMERS ||--o{ ORDERS : "places"
    RIDERS ||--o{ ORDERS : "delivers"
    ORDERS ||--|{ ORDER_ITEMS : "contains"
    ORDERS ||--|| PAYMENTS : "paid via"
    CATEGORIES ||--|{ PRODUCTS : "groups"
    PRODUCTS ||--o{ ORDER_ITEMS : "ordered in"
```

---

## Chapter 1: Exploring & `SELECT` (Data Ko Dekhna Seekho)

> **ðŸ’¬ Maya (Operations Lead):** *"Welcome to FreshBasket! Aaj Day 1 haiâ€”database kholo aur dekho humare paas kya-kya tables aur products pade hain."*

> [!TIP]
> **30-Second Cheat Sheet:** `SELECT columns FROM table;` data padhta hai. `AS` column ko nickname deta hai, aur `DISTINCT` duplicate rows hata deta hai.

- **Q1 (`S`)** Aapka pehla din hai. Database mein saari tables ki list dikhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SHOW TABLES;
  ```
  </details>

- **Q2 (`S`)** `products` table ke columns aur unke data types check karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `DESCRIBE` command table ka structure dikhata hai.
  ```sql
  DESCRIBE products;
  ```
  </details>

- **Q3 (`S`)** Product categories ke baare mein sab kuch dikhao. *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT * FROM categories;
  ```
  </details>

- **Q4 (`S`)** **Marketing:** Har customer ka naam (`full_name`) aur `city` chahiye. *(25 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, city FROM customers;
  ```
  </details>

- **Q5 (`S`)** Ek price list print karo jisme column headings `item` aur `mrp` hon. *(32 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `AS` use karke nickname do.
  ```sql
  SELECT product_name AS item, price AS mrp FROM products;
  ```
  </details>

- **Q6 (`B`)** Humare customers kin-kin cities se aate hain? (Duplicate mat dikhana!) *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT DISTINCT city FROM customers;
  ```
  </details>

- **Q7 (`B`)** `payment_mode` aur `payment_status` ke kaun-kaun se unique combinations exist karte hain? *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `DISTINCT` poori row par kaam karta hai.
  ```sql
  SELECT DISTINCT payment_mode, payment_status FROM payments;
  ```
  </details>

- **Q8 (`B`)** **Finance:** Har product ke shelf par rakhe stock ki total value (`price * stock_qty`) dikhao. *(32 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price * stock_qty AS shelf_value FROM products;
  ```
  </details>

- **Q9 (`I`)** **HR:** Har rider ki yearly salary (`monthly_salary * 12`) dikhao. *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT rider_name, monthly_salary * 12 AS yearly_salary FROM riders;
  ```
  </details>

- **Q10 (`C`)** Festival sale ke liye har product ka price aur 10% off ke baad wala price (2 decimals tak) dikhao. *(32 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `ROUND(..., 2)` use karo.
  ```sql
  SELECT product_name, price, ROUND(price * 0.9, 2) AS sale_price FROM products;
  ```
  </details>

---

## Chapter 2: Filtering with `WHERE` (Kaam Ki Rows Chhanto)

> **ðŸ’¬ Priya (Support):** *"Subah se calls aa rahe hainâ€”out-of-stock items aur cancelled orders alag nikalne hain. `WHERE` lagao!"*

- **Q11 (`S`)** **Kanpur Team:** Kanpur ke customers ka naam aur phone number chahiye. *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, phone FROM customers WHERE city = 'Kanpur';
  ```
  </details>

- **Q12 (`S`)** Kaunse products â‚¹200 se mehange hain? *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price FROM products WHERE price > 200;
  ```
  </details>

- **Q13 (`S`)** Kaunse products out of stock (`stock_qty = 0`) hain? *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name FROM products WHERE stock_qty = 0;
  ```
  </details>

- **Q14 (`S`)** **Support:** Cancelled orders ki ID aur time chahiye. *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, order_time FROM orders WHERE status = 'Cancelled';
  ```
  </details>

- **Q15 (`S`)** Saare paid members (`is_member = 1`) ki list dikhao. *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT * FROM customers WHERE is_member = 1;
  ```
  </details>

- **Q16 (`B`)** Kaunse products low stock mein hain (0 se zyada, par 20 units se kam)? *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, stock_qty FROM products WHERE stock_qty > 0 AND stock_qty < 20;
  ```
  </details>

- **Q17 (`B`)** Delhi ya Mumbai ke customers ki list do. *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, city FROM customers WHERE city = 'Delhi' OR city = 'Mumbai';
  ```
  </details>

- **Q18 (`B`)** **Auditor:** â‚¹300 se upar ki Cash payments dikhao. *(11 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT * FROM payments WHERE payment_mode = 'Cash' AND amount > 300;
  ```
  </details>

- **Q19 (`B`)** Wo saare orders dikhao jo `Delivered` **nahi** hain. *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Not equal ke liye `<>` use hota hai.
  ```sql
  SELECT * FROM orders WHERE status <> 'Delivered';
  ```
  </details>

- **Q20 (`I`)** Kanpur ya Lucknow ke paid members ko tasting event mein invite karo. *(2 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `OR` ko brackets `(...)` mein band karna mat bhoolna!
  ```sql
  SELECT full_name, city FROM customers WHERE (city = 'Kanpur' OR city = 'Lucknow') AND is_member = 1;
  ```
  </details>

- **Q21 (`I`)** Kin products mein â‚¹10,000 se zyada ka stock pada hai? *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price, stock_qty FROM products WHERE price * stock_qty > 10000;
  ```
  </details>

- **Q22 (`C`)** Dairy items (`category_id = 3`) jo â‚¹100 se kam hain, **aur** Snacks (`category_id = 5`) jinka stock 100 se zyada hai, dono ek saath dikhao. *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price, stock_qty FROM products WHERE (category_id = 3 AND price < 100) OR (category_id = 5 AND stock_qty > 100);
  ```
  </details>

---

## Chapter 3: `BETWEEN`, `IN` aur `LIKE` (Smart Shortcuts)

- **Q23 (`S`)** â‚¹50 se â‚¹100 ke beech wale products dhoondho. *(9 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price FROM products WHERE price BETWEEN 50 AND 100;
  ```
  </details>

- **Q24 (`S`)** Pune, Bengaluru, ya Mumbai ke customers dikhao. *(12 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, city FROM customers WHERE city IN ('Pune','Bengaluru','Mumbai');
  ```
  </details>

- **Q25 (`S`)** Jin customers ka naam `A` se shuru hota hai, unhe dikhao. *(4 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name FROM customers WHERE full_name LIKE 'A%';
  ```
  </details>

- **Q26 (`B`)** Kin product names ke end mein `1kg` aata hai? *(6 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name FROM products WHERE product_name LIKE '%1kg';
  ```
  </details>

- **Q27 (`B`)** Ek customer ne `"butter"` search kiya. App ko kya dikhana chahiye? *(2 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name FROM products WHERE product_name LIKE '%Butter%';
  ```
  </details>

- **Q28 (`B`)** Kaunse customers Gmail (`@gmail.com`) use karte hain? *(7 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, email FROM customers WHERE email LIKE '%@gmail.com';
  ```
  </details>

- **Q29 (`B`)** Fruits aur Vegetables (`category_id` 1 aur 2) ko chhodkar baaki saare products dikhao. *(24 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, category_id FROM products WHERE category_id NOT IN (1,2);
  ```
  </details>

- **Q30 (`I`)** August 2026 mein place hue saare orders dikhao. *(10 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `order_time` mein time bhi hota hai, isliye `BETWEEN` ki jagah `>=` aur `<` safe rehta hai.
  ```sql
  SELECT order_id, order_time FROM orders WHERE order_time >= '2026-08-01' AND order_time < '2026-09-01';
  ```
  </details>

- **Q31 (`I`)** Wo customer names dikhao jinka **doosra akshar (2nd letter)** `a` hai. *(9 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `_` matlab bilkul 1 character.
  ```sql
  SELECT full_name FROM customers WHERE full_name LIKE '_a%';
  ```
  </details>

- **Q32 (`C`)** Kaunse `Delivered` orders mein `SAVE50` ya `WELCOME` coupon use hua tha? *(17 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, coupon_code FROM orders WHERE coupon_code IN ('SAVE50','WELCOME') AND status = 'Delivered';
  ```
  </details>

---

## Chapter 4: Missing Values (`NULL` Ka Jaadu aur Trap!)

> [!WARNING]
> **Remember:** `NULL` ka matlab zero ya khali space nahiâ€”iska matlab hai *"unknown / missing"*. `= NULL` kabhi kaam nahi karta; hamesha `IS NULL` ya `IS NOT NULL` use karo!

- **Q33 (`S`)** Kiska email address missing hai? *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name FROM customers WHERE email IS NULL;
  ```
  </details>

- **Q34 (`S`)** Jin customers ke paas phone number hai, unki list do. *(23 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, phone FROM customers WHERE phone IS NOT NULL;
  ```
  </details>

- **Q35 (`B`)** Kin riders ko abhi tak rating nahi mili hai? *(2 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT rider_name, city FROM riders WHERE rating IS NULL;
  ```
  </details>

- **Q36 (`B`)** Har customer ka phone dikhao, aur jahan missing ho wahan `'Not given'` print karo. *(25 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, COALESCE(phone, 'Not given') AS contact FROM customers;
  ```
  </details>

- **Q37 (`B`)** Har order ka coupon dikhao, aur jahan koi coupon na ho wahan `'NO COUPON'` likho. *(60 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, COALESCE(coupon_code, 'NO COUPON') AS coupon FROM orders;
  ```
  </details>

- **Q38 (`I`)** Wo orders dikhao jinme `SAVE50` use **nahi** hua (bina coupon wale orders bhi aane chahiye!). *(46 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT order_id, status, coupon_code FROM orders WHERE coupon_code <> 'SAVE50' OR coupon_code IS NULL;
  ```
  </details>

- **Q39 (`I`)** Kin customers ki contact details adhoori hain (email nahi hai ya phone nahi hai)? *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name FROM customers WHERE email IS NULL OR phone IS NULL;
  ```
  </details>

- **Q40 (`C`)** Kin riders ko coaching chahiye: rating 4.5 se kam hai, ya rating hi nahi hai? *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT rider_name, rating FROM riders WHERE rating < 4.5 OR rating IS NULL;
  ```
  </details>

---

## Chapter 5: Sorting & Limiting (`ORDER BY` & `LIMIT`)

- **Q41 (`S`)** Products ko sabse mehange se sabse saste order mein dikhao. *(32 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price FROM products ORDER BY price DESC;
  ```
  </details>

- **Q42 (`S`)** Customers ko pehle `city` se, aur phir `full_name` se sort karo. *(25 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, city FROM customers ORDER BY city, full_name;
  ```
  </details>

- **Q43 (`B`)** Sabse mehange 5 products kaunse hain? *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, price FROM products ORDER BY price DESC LIMIT 5;
  ```
  </details>

- **Q44 (`B`)** 3 sabse naye customers kaun hain? *(3 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT full_name, signup_date FROM customers ORDER BY signup_date DESC LIMIT 3;
  ```
  </details>

- **Q45 (`B`)** Jo products abhi stock mein hain (`stock_qty > 0`), unme se sabse kam stock wale 5 dikhao. *(5 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT product_name, stock_qty FROM products WHERE stock_qty > 0 ORDER BY stock_qty LIMIT 5;
  ```
  </details>

- **Q46 (`I`)** App ek page par 10 products dikhati hai (sabse mehanga pehle). **Page 2** dikhao! *(10 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Tie-breaker ke liye `product_id` bhi sort mein add karo, aur `OFFSET 10` lagao.
  ```sql
  SELECT product_name, price FROM products ORDER BY price DESC, product_id LIMIT 10 OFFSET 10;
  ```
  </details>

- **Q47 (`I`)** Riders ko rating ke hisab se rank karo, par unrated (`NULL`) riders ko sabse neeche rakho. *(8 rows)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `rating IS NULL` false (0) pehle aata hai aur true (1) baad mein!
  ```sql
  SELECT rider_name, rating FROM riders ORDER BY rating IS NULL, rating DESC;
  ```
  </details>

- **Q48 (`C`)** **Interview Classic:** Doosra sabse bada (2nd highest) product price kya hai? *(1 row)*
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  SELECT DISTINCT price FROM products ORDER BY price DESC LIMIT 1 OFFSET 1;
  ```
  </details>

---

## Chapter 6: Data Banana & Badalna (Order Mein Run Karna: Q49â€“Q60)

> **ðŸ’¬ Maya:** *"Ab aap sirf dekh nahi raheâ€”database mein naya table aur naye records daalne ka time aa gaya hai! Dhyaan se ek-ek karke chalana."*

- **Q49 (`B`)** Ek `feedback` table banao: `feedback_id` (auto-increment PK), `order_id` (required, `orders` se linked), `stars` (1 se 5 tak), `comments` (optional), `created_at` (timestamp).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  CREATE TABLE feedback (
    feedback_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    stars TINYINT NOT NULL CHECK (stars BETWEEN 1 AND 5),
    comments VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
  );
  ```
  </details>

- **Q50 (`S`)** `customers` table mein `date_of_birth` column add karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  ALTER TABLE customers ADD date_of_birth DATE;
  ```
  </details>

- **Q51 (`B`)** `product_name` ki length 100 characters tak badhao (still `NOT NULL`).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  ALTER TABLE products MODIFY product_name VARCHAR(100) NOT NULL;
  ```
  </details>

- **Q52 (`S`)** Zoya Ansari (ID 26, Kanpur, `zoya.ansari@gmail.com`, signup `2026-12-25`) ko register karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  INSERT INTO customers (customer_id, full_name, email, city, signup_date)
  VALUES (26, 'Zoya Ansari', 'zoya.ansari@gmail.com', 'Kanpur', '2026-12-25');
  ```
  </details>

- **Q53 (`B`)** Ek hi statement mein 2 products add karo: ID 33 (`Kiwi 3 pcs`, cat 1, â‚¹99, 40 units) aur ID 34 (`Green Peas 500g`, cat 2, â‚¹55, 70 units).
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  INSERT INTO products (product_id, product_name, category_id, price, stock_qty)
  VALUES (33, 'Kiwi 3 pcs', 1, 99, 40), (34, 'Green Peas 500g', 2, 55, 70);
  ```
  </details>

- **Q54 (`S`)** Tomato 500g (ID 7) ke 100 units aa gaye hain. Stock update karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  UPDATE products SET stock_qty = stock_qty + 100 WHERE product_id = 7;
  ```
  </details>

- **Q55 (`B`)** Saare dairy items (`category_id = 3`) ke prices 5% badhao.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  UPDATE products SET price = ROUND(price * 1.05, 2) WHERE category_id = 3;
  ```
  </details>

- **Q56 (`I`)** Kanpur ke un customers ko membership (`is_member = 1`) do jinhone 2026 se pehle join kiya tha.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  UPDATE customers SET is_member = 1 WHERE city = 'Kanpur' AND signup_date < '2026-01-01';
  ```
  </details>

- **Q57 (`S`)** Green Peas (ID 34) galti se add ho gaya tha. Use delete karo.
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  DELETE FROM products WHERE product_id = 34;
  ```
  </details>

- **Q58 (`I`)** Order 1 ke liye **9-star** rating save karne ki koshish karo. Kya hota hai aur kyun?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  Database mana kar dega (`CHECK constraint violated`) kyunki `stars` sirf 1 se 5 ke beech ho sakte hain!
  ```sql
  INSERT INTO feedback (order_id, stars) VALUES (1, 9);
  ```
  </details>

- **Q59 (`I`)** Customer 1 ko delete karne ki koshish karo. Database kyun mana karta hai?
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  `FOREIGN KEY` constraint rok leta hai kyunki Customer 1 ke orders pehle se `orders` table mein maujood hainâ€”orphan orders nahi chhod sakte!
  ```sql
  DELETE FROM customers WHERE customer_id = 1;
  ```
  </details>

- **Q60 (`C`)** Ek transaction ke andar `Refunded` payments delete karo, rows count karo, aur phir `ROLLBACK` karke wapas le aao!
  <details><summary>ðŸ’¡ Hint & Answer</summary>

  ```sql
  START TRANSACTION;
  DELETE FROM payments WHERE payment_status = 'Refunded';
  SELECT COUNT(*) FROM payments;
  ROLLBACK;
  SELECT COUNT(*) FROM payments;
  ```
  </details>

---
â¬…ï¸ [Back to Home](../README.md) Â· âž¡ï¸ [Next: Part 2 â€” Functions, GROUP BY & HAVING](02_Part2_Functions_Grouping.md)
