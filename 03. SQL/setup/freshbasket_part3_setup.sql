-- Extra practice table for Part 3. Run freshbasket_setup.sql first.
USE freshbasket;
DROP TABLE IF EXISTS employees;
CREATE TABLE employees (
  emp_id INT PRIMARY KEY,
  emp_name VARCHAR(60) NOT NULL,
  job_title VARCHAR(40) NOT NULL,
  city VARCHAR(30) NOT NULL,
  salary DECIMAL(10,2) NOT NULL,
  manager_id INT,
  FOREIGN KEY (manager_id) REFERENCES employees(emp_id)
);
INSERT INTO employees VALUES
(1,'Asha Bhatt','CEO','Delhi',250000,NULL),
(2,'Dev Kapoor','Operations Head','Delhi',160000,1),
(3,'Farah Ali','Technology Head','Bengaluru',180000,1),
(4,'Gopal Nair','City Manager','Kanpur',90000,2),
(5,'Hema Sinha','City Manager','Mumbai',95000,2),
(6,'Ishaan Roy','Developer','Bengaluru',85000,3),
(7,'Jaya Paul','Data Analyst','Bengaluru',70000,3),
(8,'Kabir Sen','Store Lead','Kanpur',42000,4),
(9,'Lata Bose','Store Lead','Kanpur',95000,4),
(10,'Mohit Dube','Store Lead','Mumbai',48000,5),
(11,'Nisha Rana','Developer','Bengaluru',85000,3),
(12,'Om Prakash','Packer','Kanpur',22000,8);
-- A newly hired rider who has not delivered anything yet
REPLACE INTO riders VALUES (9,'Farid Shaikh','Pune','Bike',16000,NULL);
