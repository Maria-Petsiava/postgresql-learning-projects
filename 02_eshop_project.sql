-- ==========================================
-- PROJECT 2: E-SHOP RELATIONAL DATABASE
-- ==========================================

DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS customers CASCADE;

-- 1. Πίνακες & Περιορισμοί (Constraints)
CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL
);

CREATE TABLE products (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    stock INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id) ON DELETE CASCADE,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) DEFAULT 'Pending'
);

CREATE TABLE order_items (
    order_id INT REFERENCES orders(id) ON DELETE CASCADE,
    product_id INT REFERENCES products(id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price NUMERIC(10, 2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

-- 2. Εισαγωγή Δεδομένων
INSERT INTO customers (full_name, email) VALUES 
    ('Νίκος Αλεξίου', 'nikos@shop.gr'),
    ('Ελένη Κώστα', 'eleni@shop.gr');

INSERT INTO products (name, price, stock) VALUES 
    ('Laptop Pro 15', 1200.00, 10),
    ('Ασύρματο Ποντίκι', 25.50, 50),
    ('Μηχανικό Πληκτρολόγιο', 85.00, 30);

INSERT INTO orders (customer_id, status) VALUES (1, 'Completed');

INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES 
    (1, 1, 1, 1200.00),
    (1, 2, 2, 25.50);

-- 3. Business Reports
-- Ανενεργοί πελάτες
SELECT c.full_name, c.email
FROM customers c
LEFT JOIN orders o ON c.id = o.customer_id
WHERE o.id IS NULL;

-- Συνολικές πωλήσεις ανά προϊόν
SELECT 
    p.name AS product_name,
    COALESCE(SUM(oi.quantity), 0) AS total_sold
FROM products p
LEFT JOIN order_items oi ON p.id = oi.product_id
GROUP BY p.id, p.name
ORDER BY total_sold DESC;

-- Έσοδα ανά πελάτη (άνω των 500€)
SELECT 
    c.full_name,
    SUM(oi.quantity * oi.unit_price) AS total_spent
FROM customers c
INNER JOIN orders o ON c.id = o.customer_id
INNER JOIN order_items oi ON o.id = oi.order_id
GROUP BY c.id, c.full_name
HAVING SUM(oi.quantity * oi.unit_price) > 500;