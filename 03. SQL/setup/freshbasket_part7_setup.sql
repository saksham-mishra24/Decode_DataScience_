-- Extra tables for Part 7. Run freshbasket_setup.sql first.
USE freshbasket;
CREATE TABLE price_audit (id INT AUTO_INCREMENT PRIMARY KEY, product_id INT, old_price DECIMAL(8,2), new_price DECIMAL(8,2), changed_by VARCHAR(100), changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE deleted_reviews_archive (review_id INT, product_id INT, review_text VARCHAR(200), deleted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE reviews (review_id INT PRIMARY KEY, product_id INT NOT NULL, review_text VARCHAR(200) NOT NULL);
INSERT INTO reviews VALUES (1,1,'Fresh and sweet'),(2,3,'Box was damaged'),(3,9,'Arrived cold');
CREATE TABLE activity_log (id INT AUTO_INCREMENT PRIMARY KEY, message VARCHAR(200), logged_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);
CREATE TABLE product_stats (category_id INT PRIMARY KEY, product_count INT NOT NULL);
INSERT INTO product_stats SELECT category_id, COUNT(*) FROM products GROUP BY category_id;
CREATE TABLE reorder_alerts (product_id INT PRIMARY KEY, stock_left INT, raised_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP);
ALTER TABLE products ADD updated_at DATETIME;
