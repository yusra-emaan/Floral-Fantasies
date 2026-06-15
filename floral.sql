-- =============================================
-- FLORAL FANTASIES DATABASE
-- CS-2101 Database Systems Project
-- =============================================

CREATE DATABASE IF NOT EXISTS floralDB;
USE floralDB;

-- =============================================
-- TABLE 1: CATEGORIES (Lab 01, 04)
-- =============================================
CREATE TABLE IF NOT EXISTS categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL,
    description TEXT
);

-- =============================================
-- TABLE 2: USERS (Lab 01, 04 - Constraints)
-- =============================================
CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role ENUM('customer', 'admin') DEFAULT 'customer',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- TABLE 3: PRODUCTS (Lab 01, 04 - FK)
-- =============================================
CREATE TABLE IF NOT EXISTS products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    description TEXT,
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0,
    image VARCHAR(255),
    category_id INT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
    ON DELETE SET NULL ON UPDATE CASCADE
);

-- =============================================
-- TABLE 4: ORDERS (Lab 04 - FK, Lab 12 - Transactions)
-- =============================================
CREATE TABLE IF NOT EXISTS orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    total_amount DECIMAL(10,2) NOT NULL,
    tax DECIMAL(10,2) NOT NULL,
    status ENUM('pending','confirmed','shipped','delivered','cancelled') DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- =============================================
-- TABLE 5: ORDER ITEMS (Lab 06 - Joins)
-- =============================================
CREATE TABLE IF NOT EXISTS order_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- =============================================
-- TABLE 6: CART (Lab 04 - FK)
-- =============================================
CREATE TABLE IF NOT EXISTS cart (
    cart_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    added_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- =============================================
-- TABLE 7: AUDIT LOG for Triggers (Lab 11)
-- =============================================
CREATE TABLE IF NOT EXISTS order_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT,
    user_id INT,
    action VARCHAR(50),
    old_status VARCHAR(50),
    new_status VARCHAR(50),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS user_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    email VARCHAR(100),
    action VARCHAR(50),
    action_time DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- =============================================
-- INDEX (Lab 08)
-- =============================================
CREATE INDEX idx_product_name ON products(product_name);
CREATE INDEX idx_user_email ON users(email);
CREATE INDEX idx_order_user ON orders(user_id);
CREATE UNIQUE INDEX idx_cart_user_product ON cart(user_id, product_id);

-- =============================================
-- INSERT SAMPLE DATA
-- =============================================
INSERT INTO categories (category_name, description) VALUES
('Floral', 'Fresh floral fragrances'),
('Oriental', 'Warm and spicy oriental scents'),
('Fresh', 'Light and clean fresh scents'),
('Woody', 'Deep and earthy woody notes');

INSERT INTO products (product_name, description, price, stock, image, category_id) VALUES
('Good Girl👠', 'Bold elegant fragrance by Carolina Herrera', 50.00, 100, 'images/product-1.jpeg', 1),
('Chance Channel🍓', 'Fresh floral scent by Chanel', 33.00, 80, 'images/product-2.jpeg', 1),
('Miss Dior🎀', 'Romantic floral fragrance by Dior', 46.70, 90, 'images/product-3.jpeg', 1),
('l\'interdit Givenchy🥀', 'Daring floral fragrance by Givenchy', 50.50, 70, 'images/product-4.jpeg', 1),
('Ellis Brooklyn SWEET🧁', 'Sweet gourmand fragrance', 50.00, 60, 'images/product-5.jpeg', 2),
('Viva La Juicy👢', 'Playful fruity floral scent', 60.04, 50, 'images/product-6.jpeg', 1),
('Tocca Cleopatra🌙', 'Exotic oriental fragrance', 44.00, 75, 'images/product-7.jpeg', 2),
('Delina Marly🌸', 'Elegant rose fragrance by Parfums de Marly', 50.00, 40, 'images/product-8.jpeg', 1),
('Gucci Guilty🖤', 'Bold oriental floral by Gucci', 70.00, 65, 'images/product-9.jpeg', 2),
('Dior Sauvage⚡', 'Fresh aromatic fragrance by Dior', 65.00, 85, 'images/product-10.jpeg', 3),
('Valentino🍒', 'Floral oriental fragrance', 54.06, 55, 'images/product-11.jpeg', 1),
('Victoria\'s Secret Tease🍩', 'Playful floral fragrance', 50.00, 95, 'images/product-12.jpeg', 1);

-- =============================================
-- VIEW (Lab 07)
-- =============================================
CREATE OR REPLACE VIEW ProductsView AS
SELECT p.product_id, p.product_name, p.price, p.stock,
       c.category_name, p.image
FROM products p
LEFT JOIN categories c ON p.category_id = c.category_id;

CREATE OR REPLACE VIEW OrderSummaryView AS
SELECT o.order_id, u.full_name, u.email,
       o.total_amount, o.tax, o.status, o.created_at
FROM orders o
JOIN users u ON o.user_id = u.user_id;

-- =============================================
-- STORED PROCEDURES (Lab 10)
-- =============================================
DELIMITER $$

-- Get all products
CREATE PROCEDURE GetAllProducts()
BEGIN
    SELECT * FROM ProductsView;
END$$

-- Get products by category
CREATE PROCEDURE GetProductsByCategory(IN cat_id INT)
BEGIN
    SELECT * FROM ProductsView WHERE category_id = cat_id;
END$$

-- Place order with transaction (Lab 12)
CREATE PROCEDURE PlaceOrder(
    IN p_user_id INT,
    IN p_total DECIMAL(10,2),
    IN p_tax DECIMAL(10,2),
    OUT p_order_id INT
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_order_id = -1;
    END;

    START TRANSACTION;
        INSERT INTO orders(user_id, total_amount, tax, status)
        VALUES(p_user_id, p_total, p_tax, 'pending');
        SET p_order_id = LAST_INSERT_ID();
    COMMIT;
END$$

-- Get order history for user (Lab 09 - Subquery)
CREATE PROCEDURE GetUserOrders(IN p_user_id INT)
BEGIN
    SELECT o.order_id, o.total_amount, o.tax, o.status, o.created_at,
        (SELECT COUNT(*) FROM order_items oi WHERE oi.order_id = o.order_id) AS total_items
    FROM orders o
    WHERE o.user_id = p_user_id
    ORDER BY o.created_at DESC;
END$$

-- Get dashboard stats (Lab 03 - Aggregate)
CREATE PROCEDURE GetDashboardStats()
BEGIN
    SELECT
        (SELECT COUNT(*) FROM users WHERE role='customer') AS total_customers,
        (SELECT COUNT(*) FROM products) AS total_products,
        (SELECT COUNT(*) FROM orders) AS total_orders,
        (SELECT IFNULL(SUM(total_amount),0) FROM orders WHERE status != 'cancelled') AS total_revenue;
END$$

DELIMITER ;

-- =============================================
-- TRIGGERS (Lab 11)
-- =============================================
DELIMITER $$

-- Trigger: Log when order status changes
CREATE TRIGGER trg_order_status_update
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    IF OLD.status <> NEW.status THEN
        INSERT INTO order_audit(order_id, user_id, action, old_status, new_status)
        VALUES(NEW.order_id, NEW.user_id, 'STATUS_CHANGE', OLD.status, NEW.status);
    END IF;
END$$

-- Trigger: Log when new user registers
CREATE TRIGGER trg_user_register
AFTER INSERT ON users
FOR EACH ROW
BEGIN
    INSERT INTO user_audit(user_id, email, action)
    VALUES(NEW.user_id, NEW.email, 'REGISTERED');
END$$

-- Trigger: Log when user deleted
CREATE TRIGGER trg_user_delete
BEFORE DELETE ON users
FOR EACH ROW
BEGIN
    INSERT INTO user_audit(user_id, email, action)
    VALUES(OLD.user_id, OLD.email, 'DELETED');
END$$

-- Trigger: Reduce stock when order item added
CREATE TRIGGER trg_reduce_stock
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
    UPDATE products SET stock = stock - NEW.quantity
    WHERE product_id = NEW.product_id;
END$$

DELIMITER ;

