INSERT INTO ingredients (name, unit, price_per_unit)
VALUES ("Cocoa", "pound", 5.00),
       ("Sugar", "pound", 2.00),
       ("Flour", "pound", 1.00),
       ("Buttermilk", "gallon", 3.00),
       ("Sprinkles", "pound", 4.00);

INSERT INTO donuts (name, is_gluten_free, price)
VALUES ("Belgian Dark Chocolate", FALSE, 4.00),
       ("Back-To-School Sprinkles", FALSE, 4.00);

-- the relationship between doughnuts and their ingredients
INSERT INTO donuts_ingredients (donut_id, ingredient_id)
VALUES
    (1, (SELECT id FROM ingredients WHERE name = "Cocoa")),
    (1, (SELECT id FROM ingredients WHERE name = "Flour")),
    (1, (SELECT id FROM ingredients WHERE name = "Buttermilk")),
    (1, (SELECT id FROM ingredients WHERE name = "Sugar")),
    (2, (SELECT id FROM ingredients WHERE name = "Flour")),
    (2, (SELECT id FROM ingredients WHERE name = "Buttermilk")),
    (2, (SELECT id FROM ingredients WHERE name = "Sugar")),
    (2, (SELECT id FROM ingredients WHERE name = "Sprinkles"));

INSERT INTO customers (first_name, last_name)
VALUES ("Luis", "Singh");

INSERT INTO orders (customer_id)
VALUES ((SELECT id FROM customers WHERE first_name = "Luis" AND last_name = "Singh"));

INSERT INTO orders_donuts (order_id, donut_id, quantity)
VALUES
    (1, (SELECT id FROM donuts WHERE name = "Belgian Dark Chocolate"), 3),
    (1, (SELECT id FROM donuts WHERE name = "Back-To-School Sprinkles"), 2);
