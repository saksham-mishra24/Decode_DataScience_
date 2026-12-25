-- Extra practice tables for Part 2. Run freshbasket_setup.sql first.
USE freshbasket;
DROP TABLE IF EXISTS raw_leads;
DROP TABLE IF EXISTS app_events;
CREATE TABLE raw_leads (
  lead_id INT PRIMARY KEY,
  raw_name VARCHAR(60),
  raw_email VARCHAR(80),
  raw_phone VARCHAR(25),
  joined_text VARCHAR(20),
  interests VARCHAR(100)
);
INSERT INTO raw_leads VALUES
(1,'  ravi KUMAR ','Ravi.K@GMAIL.com','+91-98765-00001','05/11/2026','fruits,dairy'),
(2,'SUNITA devi','sunita@yahoo.in ','98765 00002','17/11/2026','bakery'),
(3,'mohd. aslam','aslam#mail.com','9876500003','02/12/2026','snacks,beverages,dairy'),
(4,'Geeta  Rani',NULL,'09876500004','09/12/2026',''),
(5,'john mathew  ','john.m@outlook.com','98765-0005','21/12/2026','staples,dairy');
CREATE TABLE app_events (
  event_id INT PRIMARY KEY,
  customer_id INT NOT NULL,
  details JSON NOT NULL
);
INSERT INTO app_events VALUES
(1,1,'{"action":"search","term":"milk","device":"Android","results":4}'),
(2,2,'{"action":"add_to_cart","product_id":10,"device":"iOS","tags":["offer","dairy"]}'),
(3,3,'{"action":"search","term":"mango","device":"Web","results":0}'),
(4,1,'{"action":"checkout","device":"Android","tags":["upi"]}'),
(5,4,'{"action":"search","term":"atta","device":"iOS","results":2}');
