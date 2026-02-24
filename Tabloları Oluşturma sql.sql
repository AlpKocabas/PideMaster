
DROP TABLE IF EXISTS OrderItems CASCADE;
DROP TABLE IF EXISTS Rota CASCADE;
DROP TABLE IF EXISTS Recipe CASCADE;
DROP TABLE IF EXISTS Inventory CASCADE;
DROP TABLE IF EXISTS Orders CASCADE;
DROP TABLE IF EXISTS Address CASCADE;
DROP TABLE IF EXISTS Items CASCADE;
DROP TABLE IF EXISTS Ingredients CASCADE;
DROP TABLE IF EXISTS Shift CASCADE;
DROP TABLE IF EXISTS Staff CASCADE;
DROP TABLE IF EXISTS Customers CASCADE;



-- 1. Customers (Müşteriler)
CREATE TABLE Customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20) UNIQUE,
    email VARCHAR(100) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 2. Staff (Personel)
CREATE TABLE Staff (
    staff_id SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    role VARCHAR(50), 
    salary DECIMAL(10, 2),
    hire_date DATE
);

-- 3. Shift (Vardiya Tanımları)
CREATE TABLE Shift (
    shift_id SERIAL PRIMARY KEY,
    shift_name VARCHAR(50), 
    start_time TIME,
    end_time TIME
);

-- 4. Ingredients (Malzemeler)
CREATE TABLE Ingredients (
    ingredient_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    unit_type VARCHAR(20), 
    cost_per_unit DECIMAL(10, 2) 
);

-- 5. Items (Menü Ürünleri)
CREATE TABLE Items (
    item_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    price DECIMAL(10, 2) NOT NULL,
    category VARCHAR(50), 
    is_active BOOLEAN DEFAULT TRUE
);

-- 6. Address (Adresler - Customers'a bağlı)
CREATE TABLE Address (
    address_id SERIAL PRIMARY KEY,
    customer_id INT,
    address_title VARCHAR(50),
    city VARCHAR(50),
    district VARCHAR(50),
    street VARCHAR(100),
    building_no VARCHAR(20),
    floor_no VARCHAR(10),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON DELETE CASCADE
);

-- 7. Inventory (Envanter - Ingredients'e bağlı)
CREATE TABLE Inventory (
    inventory_id SERIAL PRIMARY KEY,
    ingredient_id INT,
    quantity_on_hand DECIMAL(10, 3), 
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ingredient_id) REFERENCES Ingredients(ingredient_id)
);

-- 8. Recipe (Reçeteler - Items ve Ingredients'e bağlı)
CREATE TABLE Recipe (
    recipe_id SERIAL PRIMARY KEY,
    item_id INT,
    ingredient_id INT,
    quantity_required DECIMAL(10, 3), 
    FOREIGN KEY (item_id) REFERENCES Items(item_id),
    FOREIGN KEY (ingredient_id) REFERENCES Ingredients(ingredient_id)
);

-- 9. Rota (Vardiya Çizelgesi - Staff ve Shift'e bağlı)
CREATE TABLE Rota (
    rota_id SERIAL PRIMARY KEY,
    staff_id INT,
    shift_id INT,
    work_date DATE,
    is_present BOOLEAN DEFAULT FALSE, 
    FOREIGN KEY (staff_id) REFERENCES Staff(staff_id),
    FOREIGN KEY (shift_id) REFERENCES Shift(shift_id)
);

-- 10. Orders (Siparişler - Customers ve Address'e bağlı)
CREATE TABLE Orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT,
    address_id INT,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    delivery_time TIMESTAMP,
    total_price DECIMAL(10, 2),
    status VARCHAR(50), 
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (address_id) REFERENCES Address(address_id)
);

-- 11. OrderItems (Sipariş Detayları - Orders ve Items'a bağlı)
CREATE TABLE OrderItems (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT,
    item_id INT,
    quantity INT NOT NULL,
    unit_price DECIMAL(10, 2) NOT NULL, 
    FOREIGN KEY (order_id) REFERENCES Orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES Items(item_id)
);