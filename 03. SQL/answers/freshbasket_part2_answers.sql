-- FreshBasket Part 2: answer key
-- Run freshbasket_setup.sql, then freshbasket_part2_setup.sql.
USE freshbasket;

-- Q1
SELECT CONCAT(full_name, ' (', city, ')') AS label FROM customers;

-- Q2
SELECT CONCAT_WS(' | ', full_name, email, phone) AS contact FROM customers;

-- Q3
SELECT UPPER(city), LOWER(full_name) FROM customers;

-- Q4
SELECT full_name, CHAR_LENGTH(full_name) AS chars, LENGTH(full_name) AS bytes FROM customers;

-- Q5
SELECT lead_id, TRIM(raw_name) FROM raw_leads;

-- Q6
SELECT LTRIM(raw_name), RTRIM(raw_name), TRIM(LEADING '0' FROM raw_phone) FROM raw_leads;

-- Q7
SELECT product_name, LEFT(product_name, 3) AS code FROM products;

-- Q8
SELECT RIGHT(phone, 4), SUBSTRING(phone, 1, 5), MID(phone, 6, 5) FROM customers;

-- Q9
SELECT SUBSTRING_INDEX(full_name, ' ', 1) AS first_name, SUBSTRING_INDEX(full_name, ' ', -1) AS last_name FROM customers;

-- Q10
SELECT email, SUBSTRING_INDEX(email, '@', -1) AS domain FROM customers WHERE email IS NOT NULL;

-- Q11
SELECT raw_email, INSTR(raw_email, '@') AS a, LOCATE('.', raw_email) AS b, POSITION('@' IN raw_email) AS c FROM raw_leads;

-- Q12
SELECT REPLACE(REPLACE(REPLACE(raw_phone, '-', ''), ' ', ''), '+', '') AS digits FROM raw_leads;

-- Q13
SELECT CONCAT(REPEAT('*', 6), RIGHT(phone, 4)) AS masked FROM customers WHERE phone IS NOT NULL;

-- Q14
SELECT INSERT(phone, 3, 5, 'XXXXX') FROM customers WHERE phone IS NOT NULL;

-- Q15
SELECT CONCAT('FB-', LPAD(order_id, 6, '0')) AS invoice_no FROM orders;

-- Q16
SELECT CONCAT(RPAD(product_name, 30, '.'), SPACE(2), price) AS menu_line FROM products;

-- Q17
SELECT coupon_code, REVERSE(coupon_code) FROM orders WHERE coupon_code IS NOT NULL;

-- Q18
SELECT product_name, FORMAT(price * stock_qty, 2) AS stock_value FROM products;

-- Q19
SELECT CONCAT(UPPER(LEFT(TRIM(raw_name), 1)), LOWER(SUBSTRING(SUBSTRING_INDEX(TRIM(raw_name), ' ', 1), 2)), ' ', UPPER(LEFT(SUBSTRING_INDEX(TRIM(raw_name), ' ', -1), 1)), LOWER(SUBSTRING(SUBSTRING_INDEX(TRIM(raw_name), ' ', -1), 2))) AS clean_name FROM raw_leads;

-- Q20
SELECT STRCMP('FRESH10','fresh10'), STRCMP('A','B'), STRCMP('B','A');

-- Q21
SELECT order_id, status FROM orders ORDER BY FIELD(status, 'Placed', 'Cancelled', 'Delivered'), order_id;

-- Q22
SELECT lead_id FROM raw_leads WHERE FIND_IN_SET('dairy', interests) > 0;

-- Q23
SELECT ELT(2, 'Bronze','Silver','Gold'), ASCII('A'), CHAR(65 USING utf8mb4), ORD('a');

-- Q24
SELECT HEX('FB'), UNHEX('4642') = 'FB', BIN(10), QUOTE('Raj''s shop');

-- Q25
SELECT full_name, SOUNDEX(full_name) FROM customers WHERE SOUNDEX('Meera') = SOUNDEX(SUBSTRING_INDEX(full_name,' ',1));

-- Q26
SELECT product_name, ROUND(price * 1.18, 1), CEIL(price * 1.18), FLOOR(price * 1.18), TRUNCATE(price * 1.18, 1) FROM products;

-- Q27
SELECT order_id, amount, ROUND(amount, -1) AS nearest_ten FROM payments;

-- Q28
SELECT product_name, price - 100 AS gap, ABS(price - 100), SIGN(price - 100) FROM products;

-- Q29
SELECT product_name, stock_qty DIV 12 AS cartons, MOD(stock_qty, 12) AS loose FROM products;

-- Q30
SELECT order_id FROM orders WHERE MOD(order_id, 10) = 0;

-- Q31
SELECT POW(1.05, 3), SQRT(144), EXP(1), LN(100), LOG10(1000), PI();

-- Q32
SELECT product_name, GREATEST(price * 0.8, 50) AS floor_price, LEAST(price, 300) AS capped FROM products;

-- Q33
SELECT product_name FROM products ORDER BY RAND() LIMIT 3;

-- Q34
SELECT CURDATE(), CURTIME(), NOW(), SYSDATE();

-- Q35
SELECT order_id, DATE(order_time), TIME(order_time) FROM orders;

-- Q36
SELECT order_id, YEAR(order_time), MONTH(order_time), DAY(order_time), MONTHNAME(order_time), QUARTER(order_time) FROM orders;

-- Q37
SELECT order_id, DAYNAME(order_time) FROM orders WHERE DAYOFWEEK(order_time) IN (1,7);

-- Q38
SELECT order_id FROM orders WHERE HOUR(order_time) >= 18;

-- Q39
SELECT order_id, DAYOFYEAR(order_time), WEEK(order_time), MINUTE(order_time), EXTRACT(YEAR_MONTH FROM order_time) FROM orders;

-- Q40
SELECT order_id, DATE_FORMAT(order_time, '%d-%b-%Y %h:%i %p') AS printed FROM orders;

-- Q41
SELECT lead_id, STR_TO_DATE(joined_text, '%d/%m/%Y') AS joined FROM raw_leads;

-- Q42
SELECT product_name, DATEDIFF(expiry_date, '2026-12-31') AS days_left FROM products WHERE expiry_date IS NOT NULL;

-- Q43
SELECT product_name, expiry_date FROM products WHERE expiry_date BETWEEN '2027-01-01' AND DATE_ADD('2027-01-01', INTERVAL 60 DAY);

-- Q44
SELECT order_id, DATE_ADD(order_time, INTERVAL 30 MINUTE) AS promised, DATE_SUB(order_time, INTERVAL 1 DAY) AS day_before FROM orders;

-- Q45
SELECT full_name, TIMESTAMPDIFF(MONTH, signup_date, '2026-12-31') AS months FROM customers;

-- Q46
SELECT TIMEDIFF('2026-12-25 19:05:00', '2026-12-25 18:20:00');

-- Q47
SELECT LAST_DAY('2028-02-10'), MAKEDATE(2026, 100);

-- Q48
SELECT order_id, UNIX_TIMESTAMP(order_time), FROM_UNIXTIME(UNIX_TIMESTAMP(order_time)) FROM orders LIMIT 3;

-- Q49
SELECT product_name, IF(stock_qty = 0, 'Out', 'Available') AS availability FROM products;

-- Q50
SELECT rider_name, IFNULL(rating, 'New rider') AS rating FROM riders;

-- Q51
SELECT product_name, CASE WHEN price < 50 THEN 'Budget' WHEN price <= 150 THEN 'Regular' ELSE 'Premium' END AS band FROM products;

-- Q52
SELECT order_id, CASE status WHEN 'Placed' THEN 'Preparing' WHEN 'Delivered' THEN 'Done' ELSE 'Closed' END AS message FROM orders;

-- Q53
SELECT product_name, price / NULLIF(stock_qty, 0) AS ratio FROM products;

-- Q54
SELECT full_name, COALESCE(email, phone, 'Unreachable') AS reach_on FROM customers;

-- Q55
SELECT CAST(price AS SIGNED), CONCAT('Rs ', CAST(price AS CHAR)), CONVERT('2026-12-25', DATE) FROM products LIMIT 5;

-- Q56
SELECT lead_id, raw_email FROM raw_leads WHERE TRIM(raw_email) NOT REGEXP '^[A-Za-z0-9._]+@[A-Za-z0-9.]+\\.[a-z]+$' OR raw_email IS NULL;

-- Q57
SELECT lead_id, REGEXP_REPLACE(raw_phone, '[^0-9]', '') AS digits FROM raw_leads;

-- Q58
SELECT product_name, REGEXP_SUBSTR(product_name, '[0-9]+ ?(kg|g|ml|L)') AS pack, REGEXP_INSTR(product_name, '[0-9]') AS first_digit FROM products;

-- Q59
SELECT event_id, JSON_UNQUOTE(JSON_EXTRACT(details, '$.action')) AS action, JSON_UNQUOTE(JSON_EXTRACT(details, '$.device')) AS device FROM app_events;

-- Q60
SELECT event_id FROM app_events WHERE JSON_UNQUOTE(JSON_EXTRACT(details, '$.action')) = 'search' AND JSON_EXTRACT(details, '$.results') = 0;

-- Q61
SELECT event_id, JSON_LENGTH(details, '$.tags') AS tags FROM app_events WHERE JSON_CONTAINS(details, '"dairy"', '$.tags');

-- Q62
SELECT JSON_OBJECT('id', customer_id, 'name', full_name) FROM customers WHERE city = 'Kanpur';

-- Q63
SELECT DATABASE(), CURRENT_USER(), VERSION(), UUID();

-- Q64
SELECT COUNT(*) FROM customers;

-- Q65
SELECT COUNT(*) AS all_rows, COUNT(email) AS with_email, COUNT(DISTINCT city) AS cities FROM customers;

-- Q66
SELECT SUM(amount) FROM payments WHERE payment_status = 'Success';

-- Q67
SELECT ROUND(AVG(price), 2) FROM products;

-- Q68
SELECT MIN(price), MAX(price) FROM products;

-- Q69
SELECT AVG(rating), AVG(COALESCE(rating, 0)) FROM riders;

-- Q70
SELECT SUM(price * stock_qty) FROM products;

-- Q71
SELECT ROUND(STDDEV_POP(amount),2), ROUND(STDDEV_SAMP(amount),2), ROUND(VAR_POP(amount),2), ROUND(VAR_SAMP(amount),2) FROM payments;

-- Q72
SELECT city, COUNT(*) AS customers FROM customers GROUP BY city;

-- Q73
SELECT status, COUNT(*) FROM orders GROUP BY status;

-- Q74
SELECT payment_mode, COUNT(*) AS n, SUM(amount) AS total, ROUND(AVG(amount),2) AS avg_amt FROM payments WHERE payment_status = 'Success' GROUP BY payment_mode;

-- Q75
SELECT category_id, COUNT(*), MIN(price), MAX(price) FROM products GROUP BY category_id;

-- Q76
SELECT DATE_FORMAT(order_time, '%Y-%m') AS mth, COUNT(*) FROM orders GROUP BY mth ORDER BY mth;

-- Q77
SELECT city, is_member, COUNT(*) FROM customers GROUP BY city, is_member;

-- Q78
SELECT city, COUNT(*) AS n FROM customers GROUP BY city HAVING COUNT(*) > 4;

-- Q79
SELECT customer_id, COUNT(*) AS orders_placed FROM orders GROUP BY customer_id HAVING COUNT(*) >= 4;

-- Q80
SELECT product_id, SUM(quantity) AS units FROM order_items GROUP BY product_id ORDER BY units DESC, product_id LIMIT 5;

-- Q81
SELECT order_id, SUM(quantity * unit_price) AS bill FROM order_items GROUP BY order_id HAVING bill > 500;

-- Q82
SELECT city, GROUP_CONCAT(full_name ORDER BY full_name SEPARATOR ', ') AS names FROM customers GROUP BY city;

-- Q83
SELECT SUM(status = 'Delivered') AS delivered, SUM(status = 'Cancelled') AS cancelled, ROUND(100 * AVG(status = 'Cancelled'), 2) AS cancel_pct FROM orders;

-- Q84
SELECT DATE_FORMAT(order_time, '%Y-%m') AS mth, COUNT(CASE WHEN coupon_code IS NOT NULL THEN 1 END) AS with_coupon, COUNT(CASE WHEN coupon_code IS NULL THEN 1 END) AS without_coupon FROM orders GROUP BY mth ORDER BY mth;

-- Q85
SELECT payment_mode, SUM(amount) FROM payments GROUP BY payment_mode WITH ROLLUP;

-- Q86
SELECT category_id, JSON_ARRAYAGG(product_name) FROM products GROUP BY category_id;

-- Q87
SELECT CASE WHEN price < 50 THEN 'Budget' WHEN price <= 150 THEN 'Regular' ELSE 'Premium' END AS band, COUNT(*) FROM products GROUP BY band;

-- Q88
SELECT DAYNAME(order_time) AS day_name, COUNT(*) AS n FROM orders GROUP BY day_name ORDER BY n DESC, day_name LIMIT 1;

-- Q89
SELECT email, COUNT(*) FROM customers WHERE email IS NOT NULL GROUP BY email HAVING COUNT(*) > 1;

-- Q90
SELECT category_id, SUM(stock_qty = 0) AS out_of_stock, COUNT(*) AS total FROM products GROUP BY category_id HAVING out_of_stock > 0;

