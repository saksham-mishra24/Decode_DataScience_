-- Extra tables for Part 5. Run freshbasket_setup.sql first. This may take a little while.
USE freshbasket;
DROP TABLE IF EXISTS order_history;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS dark_stores;
CREATE TABLE order_history (
  id INT AUTO_INCREMENT PRIMARY KEY,
  customer_id INT NOT NULL,
  city VARCHAR(30) NOT NULL,
  order_date DATE NOT NULL,
  amount DECIMAL(10,2) NOT NULL,
  status VARCHAR(15) NOT NULL,
  ref_code VARCHAR(20) NOT NULL
);
SET SESSION cte_max_recursion_depth = 200000;
INSERT INTO order_history (customer_id, city, order_date, amount, status, ref_code)
WITH RECURSIVE n AS (SELECT 1 AS x UNION ALL SELECT x + 1 FROM n WHERE x < 200000)
SELECT 1 + MOD(x * 7, 5000),
       ELT(1 + MOD(x, 6), 'Kanpur','Lucknow','Delhi','Bengaluru','Mumbai','Pune'),
       DATE_ADD('2023-01-01', INTERVAL MOD(x * 13, 1400) DAY),
       50 + MOD(x * 37, 1950),
       IF(MOD(x, 50) = 0, 'Cancelled', 'Delivered'),
       CONCAT('FB', LPAD(x, 8, '0'))
FROM n;
ANALYZE TABLE order_history;
CREATE TABLE reviews (
  review_id INT PRIMARY KEY,
  product_id INT NOT NULL,
  review_text TEXT NOT NULL
);
INSERT INTO reviews VALUES
(1,1,'Bananas were fresh and sweet'),(2,3,'Mango was too ripe and the box was damaged'),
(3,9,'Milk arrived cold and fresh'),(4,10,'Paneer was soft, delivery was late'),
(5,21,'Great coffee aroma, will order again'),(6,13,'Bread was stale and not fresh at all'),
(7,24,'Good quality rice'),(8,32,'Sunscreen pack was leaking');
CREATE TABLE dark_stores (
  store_id INT PRIMARY KEY,
  city VARCHAR(30) NOT NULL,
  location POINT NOT NULL SRID 4326
);
INSERT INTO dark_stores VALUES
(1,'Kanpur',ST_SRID(POINT(80.33,26.45),4326)),(2,'Lucknow',ST_SRID(POINT(80.95,26.85),4326)),
(3,'Delhi',ST_SRID(POINT(77.21,28.61),4326)),(4,'Mumbai',ST_SRID(POINT(72.88,19.08),4326)),
(5,'Pune',ST_SRID(POINT(73.86,18.52),4326)),(6,'Bengaluru',ST_SRID(POINT(77.59,12.97),4326));
