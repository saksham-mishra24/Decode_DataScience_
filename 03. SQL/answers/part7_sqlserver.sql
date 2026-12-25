-- Microsoft SQL Server only. NOT TESTED: run on a personal practice server.
-- Q33 AFTER trigger using the inserted and deleted tables (works on many rows at once)
CREATE TABLE stock (id INT PRIMARY KEY, item VARCHAR(30), qty INT, price DECIMAL(8,2));
CREATE TABLE stock_audit (id INT, old_price DECIMAL(8,2), new_price DECIMAL(8,2));
INSERT INTO stock VALUES (1,'Milk',20,66),(2,'Bread',5,50);
GO
CREATE TRIGGER t_price_audit ON stock AFTER UPDATE AS
BEGIN
  SET NOCOUNT ON;
  INSERT INTO stock_audit
  SELECT d.id, d.price, i.price FROM inserted i JOIN deleted d ON d.id = i.id
  WHERE i.price <> d.price;
END;
GO
UPDATE stock SET price = price + 1;
SELECT * FROM stock_audit;
GO
-- Q34 INSTEAD OF trigger: a delete becomes "set quantity to zero"
CREATE TRIGGER t_soft_delete ON stock INSTEAD OF DELETE AS
BEGIN
  SET NOCOUNT ON;
  UPDATE s SET qty = 0 FROM stock s JOIN deleted d ON d.id = s.id;
END;
GO
DELETE FROM stock WHERE id = 1;
SELECT * FROM stock;
GO
-- Q35 DDL trigger: block dropping tables in this database
CREATE TRIGGER t_no_drop ON DATABASE FOR DROP_TABLE AS
BEGIN
  PRINT 'Dropping tables is blocked';
  ROLLBACK;
END;
GO
DROP TABLE stock_audit;   -- fails on purpose
GO
DROP TRIGGER t_no_drop ON DATABASE;
GO
-- Q36 Logon trigger: allow one login at most 3 sessions.
-- A faulty logon trigger can lock everyone out. Use a test server only.
USE master;
GO
CREATE LOGIN practice_user WITH PASSWORD = 'Practice#2026!';
GO
CREATE TRIGGER t_limit_sessions ON ALL SERVER WITH EXECUTE AS 'sa'
FOR LOGON AS
BEGIN
  IF ORIGINAL_LOGIN() = 'practice_user'
     AND (SELECT COUNT(*) FROM sys.dm_exec_sessions
          WHERE is_user_process = 1 AND original_login_name = 'practice_user') > 3
    ROLLBACK;
END;
GO
-- Clean up
DROP TRIGGER t_limit_sessions ON ALL SERVER;
DROP LOGIN practice_user;
GO
