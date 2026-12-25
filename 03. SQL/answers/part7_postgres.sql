-- PostgreSQL only. Self-contained: run in an empty practice database.
DROP EVENT TRIGGER IF EXISTS et_ddl_log;
DROP EVENT TRIGGER IF EXISTS et_no_drop;
DROP VIEW IF EXISTS v_stock;
DROP TABLE IF EXISTS stock, price_batch, ddl_log, batch_parent CASCADE;
CREATE TABLE stock (id INT PRIMARY KEY, item TEXT, qty INT, price NUMERIC(8,2));
INSERT INTO stock VALUES (1,'Milk',20,66),(2,'Bread',5,50);
CREATE TABLE price_batch (id SERIAL, note TEXT, rows_changed INT);

-- Q26 Statement-level trigger with a transition table
CREATE OR REPLACE FUNCTION f_batch() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  INSERT INTO price_batch(note, rows_changed) SELECT TG_OP, count(*) FROM new_rows;
  RETURN NULL;
END $$;
CREATE TRIGGER t_batch AFTER UPDATE ON stock
REFERENCING NEW TABLE AS new_rows FOR EACH STATEMENT EXECUTE FUNCTION f_batch();
UPDATE stock SET price = price + 1;
SELECT note, rows_changed FROM price_batch;

-- Q27 INSTEAD OF trigger on a view
CREATE VIEW v_stock AS SELECT id, item, qty FROM stock;
CREATE OR REPLACE FUNCTION f_view_delete() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  UPDATE stock SET qty = 0 WHERE id = OLD.id;
  RETURN OLD;
END $$;
CREATE TRIGGER t_view_delete INSTEAD OF DELETE ON v_stock FOR EACH ROW EXECUTE FUNCTION f_view_delete();
DELETE FROM v_stock WHERE id = 1;
SELECT id, item, qty FROM stock ORDER BY id;

-- Q28 TRUNCATE trigger
CREATE OR REPLACE FUNCTION f_no_truncate() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION 'Stock table cannot be truncated'; END $$;
CREATE TRIGGER t_no_truncate BEFORE TRUNCATE ON stock FOR EACH STATEMENT EXECUTE FUNCTION f_no_truncate();
-- TRUNCATE stock;   -- remove the dashes: fails on purpose

-- Q29 Conditional trigger with WHEN
CREATE OR REPLACE FUNCTION f_low() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN RAISE NOTICE 'Low stock: %', NEW.item; RETURN NEW; END $$;
CREATE TRIGGER t_low AFTER UPDATE OF qty ON stock FOR EACH ROW WHEN (NEW.qty < 10) EXECUTE FUNCTION f_low();
UPDATE stock SET qty = 3 WHERE id = 2;

-- Q30 Deferred constraint trigger: check at COMMIT
CREATE TABLE batch_parent (id INT PRIMARY KEY, total_qty INT);
CREATE OR REPLACE FUNCTION f_check_total() RETURNS trigger LANGUAGE plpgsql AS $$
BEGIN
  IF (SELECT sum(qty) FROM stock) <> (SELECT total_qty FROM batch_parent WHERE id = NEW.id) THEN
    RAISE EXCEPTION 'Total does not match stock';
  END IF;
  RETURN NULL;
END $$;
CREATE CONSTRAINT TRIGGER t_check_total AFTER INSERT ON batch_parent
DEFERRABLE INITIALLY DEFERRED FOR EACH ROW EXECUTE FUNCTION f_check_total();
BEGIN;
INSERT INTO batch_parent VALUES (1, 100);
UPDATE stock SET qty = 97 WHERE id = 1;
COMMIT;
SELECT * FROM batch_parent;

-- Q31 and Q32 Event (DDL) triggers: need superuser
CREATE TABLE ddl_log (command TEXT, at TIMESTAMP DEFAULT now());
CREATE OR REPLACE FUNCTION f_ddl_log() RETURNS event_trigger LANGUAGE plpgsql AS $$
BEGIN INSERT INTO ddl_log(command) VALUES (tg_tag); END $$;
CREATE EVENT TRIGGER et_ddl_log ON ddl_command_end EXECUTE FUNCTION f_ddl_log();
CREATE TABLE scratch (x INT);
SELECT command FROM ddl_log;
CREATE OR REPLACE FUNCTION f_no_drop() RETURNS event_trigger LANGUAGE plpgsql AS $$
BEGIN RAISE EXCEPTION 'Dropping objects is blocked'; END $$;
CREATE EVENT TRIGGER et_no_drop ON sql_drop EXECUTE FUNCTION f_no_drop();
-- DROP TABLE scratch;   -- remove the dashes: fails on purpose
DROP EVENT TRIGGER et_no_drop;
DROP EVENT TRIGGER et_ddl_log;
DROP TABLE scratch;
