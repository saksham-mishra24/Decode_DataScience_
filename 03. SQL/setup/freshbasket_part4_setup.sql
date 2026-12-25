-- Extra practice tables for Part 4. Run freshbasket_setup.sql first.
USE freshbasket;
DROP TABLE IF EXISTS app_logins;
DROP TABLE IF EXISTS signup_imports;
CREATE TABLE app_logins (
  customer_id INT NOT NULL,
  login_time DATETIME NOT NULL,
  PRIMARY KEY (customer_id, login_time)
);
INSERT INTO app_logins VALUES
(1,'2026-12-01 09:00'),(1,'2026-12-01 09:10'),(1,'2026-12-02 18:00'),(1,'2026-12-03 08:30'),(1,'2026-12-06 21:00'),(1,'2026-12-07 07:45'),
(2,'2026-12-02 12:00'),(2,'2026-12-04 12:30'),(2,'2026-12-05 13:00'),(2,'2026-12-06 13:10'),(2,'2026-12-07 14:00'),(2,'2026-12-07 14:20'),
(3,'2026-12-01 20:00'),(3,'2026-12-10 20:00'),
(4,'2026-12-08 10:00'),(4,'2026-12-09 10:05'),(4,'2026-12-10 10:15');
CREATE TABLE signup_imports (
  row_id INT PRIMARY KEY,
  email VARCHAR(80) NOT NULL,
  imported_at DATETIME NOT NULL
);
INSERT INTO signup_imports VALUES
(1,'asha@mail.com','2026-12-01 10:00'),(2,'ben@mail.com','2026-12-01 10:05'),(3,'asha@mail.com','2026-12-02 09:00'),
(4,'chitra@mail.com','2026-12-02 11:00'),(5,'ben@mail.com','2026-12-03 08:00'),(6,'asha@mail.com','2026-12-04 16:00');
