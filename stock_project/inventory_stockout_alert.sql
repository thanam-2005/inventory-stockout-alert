-- Inventory Stock-out Alert System (MySQL 8+)

CREATE DATABASE IF NOT EXISTS inventory_alert;
USE inventory_alert;

CREATE TABLE suppliers (
    supplier_id    INT PRIMARY KEY,
    supplier_name  VARCHAR(100) NOT NULL,
    lead_time_days INT NOT NULL          -- days taken to deliver after ordering
);

CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    product_name  VARCHAR(100) NOT NULL,
    current_stock INT NOT NULL CHECK (current_stock >= 0),
    supplier_id   INT NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE sales (
    sale_id    INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    quantity   INT NOT NULL CHECK (quantity > 0),
    sale_date  DATE NOT NULL,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

INSERT INTO suppliers VALUES
(1, 'Sri Traders', 5),
(2, 'KVM Agencies', 4),
(3, 'Anbu Distributors', 3);

INSERT INTO products VALUES
(1, 'Rice 5kg', 20, 1),
(2, 'Cooking Oil 1L', 18, 2),
(3, 'Bath Soap', 50, 3),
(4, 'Salt 1kg', 5, 3);

INSERT INTO sales (product_id, quantity, sale_date) VALUES
(1, 20, '2026-12-04'), (1, 25, '2026-12-08'), (1, 15, '2026-12-11'),
(2, 12, '2026-12-05'), (2, 18, '2026-12-10'),
(3, 10, '2026-12-06');

-- Stock-out alert, based on the last 10 days of sales.
-- A fixed date is used so the sample data always works.
-- For live data, replace '2026-12-12' with CURDATE().
CREATE VIEW stock_alerts AS
WITH recent AS (
    SELECT product_id, SUM(quantity) / 10 AS avg_daily
    FROM sales
    WHERE sale_date >  DATE_SUB('2026-12-12', INTERVAL 10 DAY)
      AND sale_date <= '2026-12-12'
    GROUP BY product_id
)
SELECT p.product_name,
       p.current_stock,
       ROUND(r.avg_daily, 1)                   AS avg_daily_sales,
       ROUND(p.current_stock / r.avg_daily, 1) AS days_left,
       s.lead_time_days,
       CASE
           WHEN p.current_stock = 0 THEN 'OUT OF STOCK'
           WHEN r.avg_daily IS NULL THEN 'NO RECENT SALES'
           WHEN p.current_stock / r.avg_daily <= s.lead_time_days THEN 'ORDER NOW'
           WHEN p.current_stock / r.avg_daily <= s.lead_time_days + 3 THEN 'ORDER SOON'
           ELSE 'OK'
       END AS alert,
       -- enough for the delivery time plus 7 extra days
       GREATEST(CEIL(COALESCE(r.avg_daily, 0) * (s.lead_time_days + 7))
                - p.current_stock, 0)          AS suggested_order_qty
FROM products p
JOIN suppliers s ON s.supplier_id = p.supplier_id
LEFT JOIN recent r ON r.product_id = p.product_id;

-- Trigger: check and reduce stock automatically on every new sale
DELIMITER //
CREATE TRIGGER before_sale_insert
BEFORE INSERT ON sales
FOR EACH ROW
BEGIN
    IF NEW.quantity > (SELECT current_stock FROM products
                       WHERE product_id = NEW.product_id) THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Not enough stock';
    END IF;
    UPDATE products
    SET current_stock = current_stock - NEW.quantity
    WHERE product_id = NEW.product_id;
END//

-- Stored procedure: add stock when the supplier delivers
CREATE PROCEDURE add_stock(IN p_id INT, IN p_qty INT)
BEGIN
    IF p_qty IS NULL OR p_qty <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Quantity must be positive';
    END IF;
    UPDATE products
    SET current_stock = current_stock + p_qty
    WHERE product_id = p_id;
END//
DELIMITER ;

-- ===== Demo =====
SELECT * FROM stock_alerts ORDER BY days_left IS NULL, days_left;

INSERT INTO sales (product_id, quantity, sale_date) VALUES (1, 5, '2026-12-12');
SELECT * FROM stock_alerts WHERE product_name = 'Rice 5kg';   -- stock 15, ORDER NOW

CALL add_stock(1, 100);
SELECT * FROM stock_alerts WHERE product_name = 'Rice 5kg';   -- stock 115, OK

-- ===== Reports =====
-- Top selling products
SELECT p.product_name, SUM(s.quantity) AS total_sold
FROM sales s
JOIN products p ON p.product_id = s.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_sold DESC;

-- Suppliers to contact today
SELECT sp.supplier_name, a.product_name, a.suggested_order_qty
FROM stock_alerts a
JOIN products p   ON p.product_name = a.product_name
JOIN suppliers sp ON sp.supplier_id = p.supplier_id
WHERE a.alert IN ('OUT OF STOCK', 'ORDER NOW');
