-- Extra tables for Part 8. Run freshbasket_setup.sql first. This may take a little while.
USE freshbasket;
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
CREATE TABLE accounts (id INT PRIMARY KEY, owner VARCHAR(30), balance DECIMAL(10,2) NOT NULL CHECK (balance >= 0)) ENGINE=InnoDB;
INSERT INTO accounts VALUES (1,'Asha',1000),(2,'Ben',500),(3,'Chitra',800);
