-- FreshBasket Part 1: answer key
-- Run freshbasket_setup.sql first. Run Q49-Q60 in order.
-- Q58 and Q59 are MEANT to fail.
USE freshbasket;

-- Q1
SHOW TABLES;

-- Q2
DESCRIBE products;

-- Q3  (Returns 8 row(s))
SELECT * FROM categories;

-- Q4  (Returns 25 row(s))
SELECT full_name, city FROM customers;

-- Q5  (Returns 32 row(s))
SELECT product_name AS item, price AS mrp FROM products;

-- Q6  (Returns 6 row(s))
SELECT DISTINCT city FROM customers;

-- Q7  (Returns 8 row(s))
SELECT DISTINCT payment_mode, payment_status FROM payments;

-- Q8  (Returns 32 row(s))
SELECT product_name, price * stock_qty AS shelf_value FROM products;

-- Q9  (Returns 8 row(s))
SELECT rider_name, monthly_salary * 12 AS yearly_salary FROM riders;

-- Q10  (Returns 32 row(s))
SELECT product_name, price, ROUND(price * 0.9, 2) AS sale_price FROM products;

-- Q11  (Returns 5 row(s))
SELECT full_name, phone FROM customers WHERE city = 'Kanpur';

-- Q12  (Returns 5 row(s))
SELECT product_name, price FROM products WHERE price > 200;

-- Q13  (Returns 4 row(s))
SELECT product_name FROM products WHERE stock_qty = 0;

-- Q14  (Returns 5 row(s))
SELECT order_id, order_time FROM orders WHERE status = 'Cancelled';

-- Q15  (Returns 6 row(s))
SELECT * FROM customers WHERE is_member = 1;

-- Q16  (Returns 4 row(s))
SELECT product_name, stock_qty FROM products WHERE stock_qty > 0 AND stock_qty < 20;

-- Q17  (Returns 8 row(s))
SELECT full_name, city FROM customers WHERE city = 'Delhi' OR city = 'Mumbai';

-- Q18  (Returns 11 row(s))
SELECT * FROM payments WHERE payment_mode = 'Cash' AND amount > 300;

-- Q19  (Returns 8 row(s))
SELECT * FROM orders WHERE status <> 'Delivered';

-- Q20  (Returns 2 row(s))
SELECT full_name, city FROM customers WHERE (city = 'Kanpur' OR city = 'Lucknow') AND is_member = 1;

-- Q21  (Returns 5 row(s))
SELECT product_name, price, stock_qty FROM products WHERE price * stock_qty > 10000;

-- Q22  (Returns 6 row(s))
SELECT product_name, price, stock_qty FROM products WHERE (category_id = 3 AND price < 100) OR (category_id = 5 AND stock_qty > 100);

-- Q23  (Returns 9 row(s))
SELECT product_name, price FROM products WHERE price BETWEEN 50 AND 100;

-- Q24  (Returns 12 row(s))
SELECT full_name, city FROM customers WHERE city IN ('Pune','Bengaluru','Mumbai');

-- Q25  (Returns 4 row(s))
SELECT full_name FROM customers WHERE full_name LIKE 'A%';

-- Q26  (Returns 6 row(s))
SELECT product_name FROM products WHERE product_name LIKE '%1kg';

-- Q27  (Returns 2 row(s))
SELECT product_name FROM products WHERE product_name LIKE '%Butter%';

-- Q28  (Returns 7 row(s))
SELECT full_name, email FROM customers WHERE email LIKE '%@gmail.com';

-- Q29  (Returns 24 row(s))
SELECT product_name, category_id FROM products WHERE category_id NOT IN (1,2);

-- Q30  (Returns 10 row(s))
SELECT order_id, order_time FROM orders WHERE order_time >= '2026-08-01' AND order_time < '2026-09-01';

-- Q31  (Returns 9 row(s))
SELECT full_name FROM customers WHERE full_name LIKE '_a%';

-- Q32  (Returns 17 row(s))
SELECT order_id, coupon_code FROM orders WHERE coupon_code IN ('SAVE50','WELCOME') AND status = 'Delivered';

-- Q33  (Returns 3 row(s))
SELECT full_name FROM customers WHERE email IS NULL;

-- Q34  (Returns 23 row(s))
SELECT full_name, phone FROM customers WHERE phone IS NOT NULL;

-- Q35  (Returns 2 row(s))
SELECT rider_name, city FROM riders WHERE rating IS NULL;

-- Q36  (Returns 25 row(s))
SELECT full_name, COALESCE(phone, 'Not given') AS contact FROM customers;

-- Q37  (Returns 60 row(s))
SELECT order_id, COALESCE(coupon_code, 'NO COUPON') AS coupon FROM orders;

-- Q38  (Returns 46 row(s))
SELECT order_id, status, coupon_code FROM orders WHERE coupon_code <> 'SAVE50' OR coupon_code IS NULL;

-- Q39  (Returns 5 row(s))
SELECT full_name FROM customers WHERE email IS NULL OR phone IS NULL;

-- Q40  (Returns 5 row(s))
SELECT rider_name, rating FROM riders WHERE rating < 4.5 OR rating IS NULL;

-- Q41  (Returns 32 row(s))
SELECT product_name, price FROM products ORDER BY price DESC;

-- Q42  (Returns 25 row(s))
SELECT full_name, city FROM customers ORDER BY city, full_name;

-- Q43  (Returns 5 row(s))
SELECT product_name, price FROM products ORDER BY price DESC LIMIT 5;

-- Q44  (Returns 3 row(s))
SELECT full_name, signup_date FROM customers ORDER BY signup_date DESC LIMIT 3;

-- Q45  (Returns 5 row(s))
SELECT product_name, stock_qty FROM products WHERE stock_qty > 0 ORDER BY stock_qty LIMIT 5;

-- Q46  (Returns 10 row(s))
SELECT product_name, price FROM products ORDER BY price DESC, product_id LIMIT 10 OFFSET 10;

-- Q47  (Returns 8 row(s))
SELECT rider_name, rating FROM riders ORDER BY rating IS NULL, rating DESC;

-- Q48  (Returns 1 row(s))
SELECT DISTINCT price FROM products ORDER BY price DESC LIMIT 1 OFFSET 1;

-- Q49
CREATE TABLE feedback (feedback_id INT AUTO_INCREMENT PRIMARY KEY, order_id INT NOT NULL, stars TINYINT NOT NULL CHECK (stars BETWEEN 1 AND 5), comments VARCHAR(200), created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, FOREIGN KEY (order_id) REFERENCES orders(order_id));

-- Q50
ALTER TABLE customers ADD date_of_birth DATE;

-- Q51
ALTER TABLE products MODIFY product_name VARCHAR(100) NOT NULL;

-- Q52
INSERT INTO customers (customer_id, full_name, email, city, signup_date) VALUES (26, 'Zoya Ansari', 'zoya.ansari@gmail.com', 'Kanpur', '2026-12-25');

-- Q53
INSERT INTO products (product_id, product_name, category_id, price, stock_qty) VALUES (33, 'Kiwi 3 pcs', 1, 99, 40), (34, 'Green Peas 500g', 2, 55, 70);

-- Q54
UPDATE products SET stock_qty = stock_qty + 100 WHERE product_id = 7;

-- Q55
UPDATE products SET price = ROUND(price * 1.05, 2) WHERE category_id = 3;

-- Q56
UPDATE customers SET is_member = 1 WHERE city = 'Kanpur' AND signup_date < '2026-01-01';

-- Q57
DELETE FROM products WHERE product_id = 34;

-- Q58  (Fails on purpose)
-- INSERT INTO feedback (order_id, stars) VALUES (1, 9);   -- remove the leading dashes to see the error

-- Q59  (Fails on purpose)
-- DELETE FROM customers WHERE customer_id = 1;   -- remove the leading dashes to see the error

-- Q60
START TRANSACTION;
DELETE FROM payments WHERE payment_status = 'Refunded';
SELECT COUNT(*) FROM payments;
ROLLBACK;
SELECT COUNT(*) FROM payments;

