-- =====================================
-- 1. FOOD ITEMS TABLE
-- =====================================

CREATE TABLE IF NOT EXISTS food_items (
    food_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    ingredients TEXT[] NOT NULL DEFAULT '{}',
    image VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================
-- 2. CUSTOMERS TABLE
-- =====================================

CREATE TABLE IF NOT EXISTS customers (
    customer_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    address TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- =====================================
-- 3. ORDERS TABLE
-- =====================================

CREATE TABLE IF NOT EXISTS orders (
    order_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount NUMERIC(10,2) NOT NULL CHECK (total_amount >= 0),
    status VARCHAR(30) DEFAULT 'Pending',

    CONSTRAINT fk_customer
    FOREIGN KEY (customer_id)
    REFERENCES customers(customer_id)
);

-- =====================================
-- 4. ORDER ITEMS TABLE
-- =====================================

CREATE TABLE IF NOT EXISTS order_items (
    order_item_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INTEGER NOT NULL,
    food_id INTEGER NOT NULL,
    quantity INTEGER NOT NULL CHECK (quantity >= 1),
    unit_price NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0),

    CONSTRAINT fk_order
    FOREIGN KEY (order_id)
    REFERENCES orders(order_id)
    ON DELETE CASCADE,

    CONSTRAINT fk_food
    FOREIGN KEY (food_id)
    REFERENCES food_items(food_id)
);

-- =====================================
-- INSERT FOOD ITEMS
-- =====================================

INSERT INTO food_items
(name, description, price, ingredients, image)
VALUES

(
'Margherita Pizza',
'Classic Italian pizza with mozzarella & basil.',
850,
ARRAY['Dough', 'Tomato Sauce', 'Mozzarella', 'Basil'],
'Margherita Pizza.jpg'
),

(
'Cheeseburger',
'Juicy beef burger with cheese & veggies.',
550,
ARRAY['Beef Patty', 'Cheese', 'Bun', 'Lettuce'],
'Cheeseburger.jpg'
),

(
'BBQ Chicken',
'Smoky grilled BBQ chicken.',
1200,
ARRAY['Chicken', 'BBQ Sauce', 'Spices'],
'BBQ Chicken.jpg'
),

(
'Vegetable Stir Fry',
'Fresh vegetables sautéed with soy sauce and spices.',
650,
ARRAY['Broccoli', 'Carrot', 'Bell Pepper', 'Soy Sauce', 'Garlic'],
'Vegetable Stir Fry.jpg'
),

(
'Pasta Alfredo',
'Creamy Alfredo pasta with parmesan cheese.',
700,
ARRAY['Pasta', 'Cream', 'Parmesan', 'Garlic', 'Butter'],
'Pasta Alfredo.jpg'
),

(
'Fresh Fruit Smoothie',
'Blend of fresh fruits for a healthy treat.',
350,
ARRAY['Banana', 'Strawberry', 'Mango', 'Yogurt', 'Honey'],
'Fresh Fruit Smoothie.jpg'
)

ON CONFLICT (name) DO NOTHING;

-- =====================================
-- CREATE INDEXES
-- =====================================

CREATE INDEX IF NOT EXISTS idx_orders_customer
ON orders(customer_id);

CREATE INDEX IF NOT EXISTS idx_order_items_order
ON order_items(order_id);

CREATE INDEX IF NOT EXISTS idx_order_items_food
ON order_items(food_id);
SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'public'
ORDER BY table_name;
SELECT table_schema, table_name
FROM information_schema.tables
WHERE table_type = 'BASE TABLE'
ORDER BY table_schema, table_name;
SELECT * FROM public.orders;
SELECT * FROM public.order_items;
SELECT * FROM public.food_items;
SELECT * FROM public.customers;
SELECT
    o.order_id,
    c.name AS customer,
    c.phone,
    c.address,
    f.name AS food_item,
    oi.quantity,
    oi.unit_price,
    o.total_amount,
    o.status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN order_items oi ON o.order_id = oi.order_id
JOIN food_items f ON oi.food_id = f.food_id
ORDER BY o.order_id DESC;