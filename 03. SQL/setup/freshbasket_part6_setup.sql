-- Extra tables for Part 6. Run freshbasket_setup.sql, then freshbasket_part3_setup.sql, then this file.
USE freshbasket;
DROP TABLE IF EXISTS wallets;
DROP TABLE IF EXISTS error_log;
CREATE TABLE wallets (
  customer_id INT PRIMARY KEY,
  balance DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (balance >= 0)
);
INSERT INTO wallets VALUES (1,1000),(2,250),(3,0),(4,5000);
CREATE TABLE error_log (
  log_id INT AUTO_INCREMENT PRIMARY KEY,
  source VARCHAR(60),
  message VARCHAR(255),
  logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
