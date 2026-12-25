-- FreshBasket Part 8: two-session exercises
-- Open TWO query windows (two connections): session A and session B.
-- Run the lines one at a time, in the order written.
-- Run the two setup files again before each exercise.
USE freshbasket;   -- run in both windows

-- ===== Q8: Dirty read =====
SET SESSION TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;   -- [B]
START TRANSACTION;   -- [A]
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- [A]
SELECT balance FROM accounts WHERE id = 1;   -- [B] shows 900.00
ROLLBACK;   -- [A]
SELECT balance FROM accounts WHERE id = 1;   -- [B] shows 1000.00

-- ===== Q9: READ COMMITTED hides uncommitted data =====
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;   -- [B]
START TRANSACTION;   -- [A]
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- [A]
SELECT balance FROM accounts WHERE id = 1;   -- [B] shows 1000.00
ROLLBACK;   -- [A]

-- ===== Q10: Non-repeatable read =====
SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;   -- [B]
START TRANSACTION;   -- [B]
SELECT balance FROM accounts WHERE id = 1;   -- [B] shows 1000.00
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- [A]
SELECT balance FROM accounts WHERE id = 1;   -- [B] shows 900.00
COMMIT;   -- [B]

-- ===== Q11: REPEATABLE READ snapshot =====
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;   -- [B]
START TRANSACTION;   -- [B]
SELECT balance FROM accounts WHERE id = 1;   -- [B] shows 1000.00
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- [A]
SELECT balance FROM accounts WHERE id = 1;   -- [B] shows 1000.00
COMMIT;   -- [B]
SELECT balance FROM accounts WHERE id = 1;   -- [B] shows 900.00

-- ===== Q12: Phantom rows =====
SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;   -- [B]
START TRANSACTION;   -- [B]
SELECT COUNT(*) FROM accounts;   -- [B] shows 3
INSERT INTO accounts VALUES (4,'Dev',100);   -- [A]
SELECT COUNT(*) FROM accounts;   -- [B] shows 3
SELECT COUNT(*) FROM accounts FOR UPDATE;   -- [B] shows 4
COMMIT;   -- [B]

-- ===== Q13: Two buyers, last item, no locking =====
UPDATE products SET stock_qty = 1 WHERE product_id = 1;   -- [A]
START TRANSACTION;   -- [A]
START TRANSACTION;   -- [B]
SELECT stock_qty FROM products WHERE product_id = 1;   -- [A] shows 1
SELECT stock_qty FROM products WHERE product_id = 1;   -- [B] shows 1
UPDATE products SET stock_qty = 0 WHERE product_id = 1;   -- [A]
COMMIT;   -- [A]
UPDATE products SET stock_qty = 0 WHERE product_id = 1;   -- [B]
COMMIT;   -- [B]

-- ===== Q14: Two buyers with FOR UPDATE =====
UPDATE products SET stock_qty = 1 WHERE product_id = 1;   -- [A]
START TRANSACTION;   -- [A]
START TRANSACTION;   -- [B]
SELECT stock_qty FROM products WHERE product_id = 1 FOR UPDATE;   -- [A] shows 1
SELECT stock_qty FROM products WHERE product_id = 1 FOR UPDATE;   -- [B] waits until the other session finishes
UPDATE products SET stock_qty = 0 WHERE product_id = 1;   -- [A]
COMMIT;   -- [A]
ROLLBACK;   -- [B]

-- ===== Q16: Lock wait timeout =====
SET SESSION innodb_lock_wait_timeout = 3;   -- [B]
START TRANSACTION;   -- [A]
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- [A]
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- [B] error 1205: Lock wait timeout exceeded; try restarting transaction
ROLLBACK;   -- [A]

-- ===== Q17: Deadlock =====
START TRANSACTION;   -- [A]
START TRANSACTION;   -- [B]
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- [A]
UPDATE accounts SET balance = balance - 100 WHERE id = 2;   -- [B]
UPDATE accounts SET balance = balance - 100 WHERE id = 2;   -- [A] waits until the other session finishes
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- [B] error 1213: Deadlock found when trying to get lock; try restarting transaction
ROLLBACK;   -- [A]
ROLLBACK;   -- [B]

-- ===== Q18: NOWAIT =====
START TRANSACTION;   -- [A]
SELECT balance FROM accounts WHERE id = 1 FOR UPDATE;   -- [A] shows 1000.00
SELECT balance FROM accounts WHERE id = 1 FOR UPDATE NOWAIT;   -- [B] error 3572: Statement aborted because lock(s) could not be acquired immediately and NOWAIT is set.
ROLLBACK;   -- [A]

-- ===== Q19: SKIP LOCKED job queue =====
START TRANSACTION;   -- [A]
SELECT id FROM accounts ORDER BY id LIMIT 1 FOR UPDATE;   -- [A] shows 1
START TRANSACTION;   -- [B]
SELECT id FROM accounts ORDER BY id LIMIT 1 FOR UPDATE SKIP LOCKED;   -- [B] shows 2
ROLLBACK;   -- [A]
ROLLBACK;   -- [B]

-- ===== Q20: SERIALIZABLE =====
SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;   -- [B]
SET SESSION innodb_lock_wait_timeout = 3;   -- [A]
START TRANSACTION;   -- [B]
SELECT balance FROM accounts WHERE id = 1;   -- [B] shows 1000.00
UPDATE accounts SET balance = balance - 100 WHERE id = 1;   -- [A] error 1205: Lock wait timeout exceeded; try restarting transaction
COMMIT;   -- [B]

