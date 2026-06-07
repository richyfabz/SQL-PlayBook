-- =============================================================
-- FILE: 00_setup/shopdb.sql
-- PURPOSE: Creates the sample e-commerce database used across
--          all SQL Playbook examples.
-- RUN THIS FIRST before any other folder.
-- =============================================================

DROP DATABASE IF EXISTS shopdb;
CREATE DATABASE shopdb;
USE shopdb;

-- -------------------------
-- CUSTOMERS
-- -------------------------
CREATE TABLE customers (
    customer_id   INT           AUTO_INCREMENT PRIMARY KEY,
    full_name     VARCHAR(100)  NOT NULL,
    email         VARCHAR(150)  NOT NULL UNIQUE,
    city          VARCHAR(80),
    state         VARCHAR(50),
    signup_date   DATE          NOT NULL,
    is_active     TINYINT(1)    DEFAULT 1
);

-- -------------------------
-- CATEGORIES
-- -------------------------
CREATE TABLE categories (
    category_id   INT          AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(80)  NOT NULL,
    parent_id     INT          DEFAULT NULL,  -- self-referencing for sub-categories
    FOREIGN KEY (parent_id) REFERENCES categories(category_id)
);

-- -------------------------
-- PRODUCTS
-- -------------------------
CREATE TABLE products (
    product_id    INT             AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(150)    NOT NULL,
    category_id   INT,
    price         DECIMAL(10, 2)  NOT NULL,
    stock_qty     INT             DEFAULT 0,
    created_at    DATETIME        DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- -------------------------
-- ORDERS
-- -------------------------
CREATE TABLE orders (
    order_id      INT           AUTO_INCREMENT PRIMARY KEY,
    customer_id   INT           NOT NULL,
    order_date    DATETIME      DEFAULT CURRENT_TIMESTAMP,
    status        ENUM('pending','processing','shipped','delivered','cancelled') DEFAULT 'pending',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- -------------------------
-- ORDER ITEMS
-- -------------------------
CREATE TABLE order_items (
    item_id       INT             AUTO_INCREMENT PRIMARY KEY,
    order_id      INT             NOT NULL,
    product_id    INT             NOT NULL,
    quantity      INT             NOT NULL DEFAULT 1,
    unit_price    DECIMAL(10, 2)  NOT NULL,  -- price at time of purchase (may differ from current)
    FOREIGN KEY (order_id)    REFERENCES orders(order_id),
    FOREIGN KEY (product_id)  REFERENCES products(product_id)
);

-- -------------------------
-- PAYMENTS
-- -------------------------
CREATE TABLE payments (
    payment_id     INT             AUTO_INCREMENT PRIMARY KEY,
    order_id       INT             NOT NULL UNIQUE,
    amount         DECIMAL(10, 2)  NOT NULL,
    method         ENUM('card','bank_transfer','wallet','cash') DEFAULT 'card',
    paid_at        DATETIME        DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- -------------------------
-- REVIEWS
-- -------------------------
CREATE TABLE reviews (
    review_id     INT           AUTO_INCREMENT PRIMARY KEY,
    product_id    INT           NOT NULL,
    customer_id   INT           NOT NULL,
    rating        TINYINT       CHECK (rating BETWEEN 1 AND 5),
    comment       TEXT,
    reviewed_at   DATETIME      DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id)  REFERENCES products(product_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- =============================================================
-- SEED DATA
-- =============================================================

INSERT INTO customers (full_name, email, city, state, signup_date, is_active) VALUES
('Amara Osei',       'amara@email.com',   'Lagos',    'Lagos',      '2022-01-15', 1),
('Tunde Bello',      'tunde@email.com',   'Abuja',    'FCT',        '2022-03-10', 1),
('Nkechi Adeyemi',   'nkechi@email.com',  'Ibadan',   'Oyo',        '2022-05-22', 1),
('Chidi Okeke',      'chidi@email.com',   'Enugu',    'Enugu',      '2022-07-08', 0),
('Fatima Musa',      'fatima@email.com',  'Kano',     'Kano',       '2023-01-03', 1),
('Emeka Nwosu',      'emeka@email.com',   'Lagos',    'Lagos',      '2023-02-17', 1),
('Sade Afolabi',     'sade@email.com',    'Lagos',    'Lagos',      '2023-04-29', 1),
('Umar Danjuma',     'umar@email.com',    'Kaduna',   'Kaduna',     '2023-06-11', 0),
('Chisom Eze',       'chisom@email.com',  'Owerri',   'Imo',        '2023-09-05', 1),
('Blessing Obi',     'blessing@email.com','Port Harcourt','Rivers', '2024-01-20', 1);

INSERT INTO categories (name, parent_id) VALUES
('Electronics',  NULL),
('Phones',       1),
('Laptops',      1),
('Fashion',      NULL),
('Men',          4),
('Women',        4),
('Home & Garden',NULL);

INSERT INTO products (name, category_id, price, stock_qty) VALUES
('iPhone 14',           2,  850000.00, 15),
('Samsung Galaxy A54',  2,  320000.00, 40),
('MacBook Air M2',      3, 1200000.00,  8),
('HP Pavilion 15',      3,  480000.00, 20),
('Men Ankara Shirt',    5,   12500.00,100),
('Women Gown',          6,   18000.00, 60),
('Garden Hose 20m',     7,    9800.00, 35),
('Wireless Earbuds',    2,   45000.00, 55),
('Office Chair',        7,   95000.00, 12),
('Men Sneakers',        5,   28000.00, 80);

INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2024-01-05 10:30:00', 'delivered'),
(2, '2024-01-12 14:00:00', 'delivered'),
(3, '2024-02-01 09:15:00', 'shipped'),
(1, '2024-02-14 16:45:00', 'delivered'),
(5, '2024-03-03 11:00:00', 'processing'),
(6, '2024-03-18 13:30:00', 'delivered'),
(7, '2024-04-02 08:20:00', 'cancelled'),
(9, '2024-04-15 17:00:00', 'delivered'),
(10,'2024-05-01 12:10:00', 'pending'),
(2, '2024-05-20 10:45:00', 'delivered');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
(1, 1,  1, 850000.00),
(1, 8,  1,  45000.00),
(2, 3,  1, 1200000.00),
(3, 6,  2,  18000.00),
(4, 2,  1, 320000.00),
(5, 5,  3,  12500.00),
(6, 9,  1,  95000.00),
(7, 10, 2,  28000.00),
(8, 4,  1, 480000.00),
(9, 7,  1,   9800.00),
(10,1,  1, 850000.00),
(10,8,  2,  45000.00);

INSERT INTO payments (order_id, amount, method, paid_at) VALUES
(1,  895000.00, 'card',          '2024-01-05 10:35:00'),
(2, 1200000.00, 'bank_transfer', '2024-01-12 14:10:00'),
(4,  320000.00, 'wallet',        '2024-02-14 16:50:00'),
(6,   95000.00, 'card',          '2024-03-18 13:35:00'),
(8,  480000.00, 'bank_transfer', '2024-04-15 17:05:00'),
(10, 940000.00, 'card',          '2024-05-20 10:50:00');

INSERT INTO reviews (product_id, customer_id, rating, comment) VALUES
(1, 1, 5, 'Excellent phone, very fast!'),
(3, 2, 4, 'Great laptop but pricey.'),
(6, 3, 3, 'Nice gown but sizing was off.'),
(2, 1, 4, 'Good value for money.'),
(8, 6, 5, 'Sound quality is amazing.'),
(9, 8, 2, 'Chair arrived with a scratch.');
