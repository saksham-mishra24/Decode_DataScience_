-- Case study databases for Part 9. Self-contained.
DROP DATABASE IF EXISTS practice_bank;
CREATE DATABASE practice_bank; USE practice_bank;
CREATE TABLE accounts (acc_id INT PRIMARY KEY, holder VARCHAR(40), branch VARCHAR(30));
CREATE TABLE txns (txn_id INT PRIMARY KEY, acc_id INT, txn_time DATETIME, kind VARCHAR(6), amount DECIMAL(10,2), FOREIGN KEY (acc_id) REFERENCES accounts(acc_id));
INSERT INTO accounts VALUES (1,'Isha','Kanpur'),(2,'Jai','Lucknow'),(3,'Kiran','Kanpur'),(4,'Leela','Delhi');
INSERT INTO txns VALUES
(1,1,'2026-10-01 10:00','CREDIT',50000),(2,1,'2026-10-05 12:00','DEBIT',12000),(3,2,'2026-10-06 09:00','CREDIT',20000),
(4,2,'2026-10-06 09:02','DEBIT',9000),(5,2,'2026-10-06 09:04','DEBIT',9500),(6,2,'2026-10-06 09:06','DEBIT',1000),
(7,3,'2026-10-10 15:00','CREDIT',15000),(8,1,'2026-11-01 10:00','CREDIT',50000),(9,3,'2026-11-12 11:00','DEBIT',4000);

DROP DATABASE IF EXISTS practice_hospital;
CREATE DATABASE practice_hospital; USE practice_hospital;
CREATE TABLE doctors (doctor_id INT PRIMARY KEY, name VARCHAR(40), speciality VARCHAR(30));
CREATE TABLE visits (visit_id INT PRIMARY KEY, doctor_id INT, patient VARCHAR(40), visit_date DATE, fee DECIMAL(8,2), FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id));
INSERT INTO doctors VALUES (1,'Dr Rao','Heart'),(2,'Dr Sen','Skin'),(3,'Dr Iqbal','Bone');
INSERT INTO visits VALUES
(1,1,'Meena','2026-09-01',800),(2,1,'Meena','2026-09-20',800),(3,2,'Tarun','2026-09-03',500),
(4,1,'Uma','2026-09-04',800),(5,2,'Meena','2026-10-02',500),(6,1,'Tarun','2026-11-15',900),(7,2,'Uma','2026-12-01',500);

DROP DATABASE IF EXISTS practice_school;
CREATE DATABASE practice_school; USE practice_school;
CREATE TABLE students (student_id INT PRIMARY KEY, name VARCHAR(40), class CHAR(2));
CREATE TABLE marks (student_id INT, subject VARCHAR(20), score INT CHECK (score BETWEEN 0 AND 100), PRIMARY KEY (student_id, subject), FOREIGN KEY (student_id) REFERENCES students(student_id));
INSERT INTO students VALUES (1,'Anu','10'),(2,'Bilal','10'),(3,'Charu','10'),(4,'Dinesh','11'),(5,'Esha','11');
INSERT INTO marks VALUES
(1,'Maths',91),(1,'Science',84),(1,'English',77),(2,'Maths',65),(2,'Science',92),(2,'English',81),
(3,'Maths',91),(3,'Science',58),(3,'English',32),(4,'Maths',73),(4,'Science',69),(4,'English',88),(5,'Maths',29),(5,'Science',75),(5,'English',90);
