-- Ingredients used across the shop's donuts
CREATE TABLE ingredients (
    id INTEGER,
    name TEXT NOT NULL UNIQUE,
    unit TEXT NOT NULL,
    price_per_unit NUMERIC NOT NULL,
    PRIMARY KEY (id)
);

-- Donuts on the menu, past and present
CREATE TABLE donuts (
    id INTEGER,
    name TEXT NOT NULL,
    is_gluten_free BOOLEAN NOT NULL DEFAULT FALSE,
    price NUMERIC NOT NULL,
    PRIMARY KEY (id)
);

-- Which ingredients go into which donut
CREATE TABLE donuts_ingredients (
    donut_id INTEGER,
    ingredient_id INTEGER,
    PRIMARY KEY (donut_id, ingredient_id),
    FOREIGN KEY (donut_id) REFERENCES donuts(id),
    FOREIGN KEY (ingredient_id) REFERENCES ingredients(id)
);

-- Customers of the shop
CREATE TABLE customers (
    id INTEGER,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    PRIMARY KEY (id)
);

-- Online orders, each placed by exactly one customer
CREATE TABLE orders (
    id INTEGER,
    customer_id INTEGER NOT NULL,
    PRIMARY KEY (id),
    FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- Which donuts, and how many of each, belong to an order
CREATE TABLE orders_donuts (
    order_id INTEGER,
    donut_id INTEGER,
    quantity INTEGER NOT NULL DEFAULT 1,
    PRIMARY KEY (order_id, donut_id),
    FOREIGN KEY (order_id) REFERENCES orders(id),
    FOREIGN KEY (donut_id) REFERENCES donuts(id)
);
