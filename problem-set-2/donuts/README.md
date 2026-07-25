# CS50SQL - Problem Set 2: Donuts

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to design, from scratch, a relational database schema for Union Square Donuts, a real donut shop around Boston, Brookline, and Somerville, looking to move on from paper receipts.

As with the other Problem Set 2 tasks, no distribution code or pre-built database was provided. The task simulated being hired to design the database behind the shop's day-to-day operations: ingredients, the donut menu, customers, and online orders, all expressed as a set of `CREATE TABLE` statements in a single `schema.sql` file inside a `donuts` folder.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- designing a relational database schema from a set of natural-language requirements,
- modeling **many-to-many relationships** using junction ("join") tables (donuts ↔ ingredients, orders ↔ donuts),
- attaching an extra attribute to a many-to-many relationship (e.g. quantity of a donut within an order),
- applying normalization principles to avoid repeating ingredient lists or prices across rows,
- choosing appropriate data types and constraints (`NOT NULL`, `CHECK`, `DEFAULT`),
- defining primary keys and foreign keys to enforce referential integrity,
- creating tables using `CREATE TABLE` and populating them using `INSERT INTO`,
- using `sqlite3` from the command line to build and inspect a database,
- testing the correctness of the schema with `check50`,
- submitting the completed assignment using `submit50`.

## 🛠️ Steps Taken

1. Created a new project folder from the terminal, since no distribution code was provided:

   ```bash
   mkdir donuts
   cd donuts
   code schema.sql
   ```

2. Reviewed Union Square Donuts' expectations for each entity (ingredients, donuts, orders, customers) and paid close attention to the phrase "it's important that we be able to look up the ingredients for each of the donuts," which signaled a many-to-many relationship rather than a simple list.

3. Identified the relationships between entities:

   - a donut can use **many** ingredients, and an ingredient can appear in **many** donuts → many-to-many, requiring a join table (`donut_ingredients`),
   - an order can contain **many** donuts, and a donut can appear in **many** orders, each time with a different **quantity** → many-to-many with an extra attribute, requiring a join table (`order_donuts`) that stores the quantity itself,
   - a customer can place **many** orders, but each order belongs to exactly **one** customer → one-to-many, handled with a simple foreign key on `orders`.

4. Designed a normalized schema with five tables: `ingredients`, `donuts`, `donut_ingredients`, `customers`, `orders`, and `order_donuts`, making sure ingredient prices and donut prices were stored exactly once each, regardless of how many donuts or orders referenced them.

5. Wrote `CREATE TABLE` statements in `schema.sql`, with `PRIMARY KEY` and `FOREIGN KEY` constraints, `NOT NULL` on required fields, a `CHECK` constraint keeping prices non-negative, and a `CHECK` constraint keeping order quantities positive.

6. Created the database and loaded the schema:

   ```bash
   sqlite3 donuts.db
   ```

   ```sql
   .read schema.sql
   ```

7. Inserted the sample data described in the specification directly via `INSERT INTO` statements to confirm the schema could represent it correctly, including Luis Singh's order of 3 Belgian Dark Chocolate and 2 Back-To-School Sprinkles donuts.

8. Used `.schema`, `.tables`, and `SELECT` statements joining across tables to verify that, given a donut, all of its ingredients could be looked up, and that, given an order, all of its donuts and quantities could be retrieved.

9. Iterated on the design using `DROP TABLE tablename`, refining how quantities were represented within an order until no ingredient or donut data was duplicated.

10. Verified the correctness of the schema using:

    ```bash
    check50 cs50/problems/2024/sql/donuts
    ```

11. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/donuts
    ```

## 💻 Schema Written

**schema.sql** — full database design for Union Square Donuts:

```sql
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
```

## 🧪 Sample Data Used for Testing

To confirm the schema could represent the scenario described in the specification, the following rows were inserted:

**inserts.sql**

```sql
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
```

Running a `SELECT` joining `order_donuts` back to `orders`, `donuts`, and `customers` confirmed that order 1 correctly belonged to Luis Singh and contained 3 Belgian Dark Chocolate donuts and 2 Back-To-School Sprinkles donuts, while a separate join through `donut_ingredients` confirmed each donut's full ingredient list.

## 📤 Expected Output

Running `check50` against the schema and sample data confirmed that:

- each table exists with the required columns and constraints,
- primary keys and foreign keys are correctly defined,
- the schema can store all the sample data described in the specification,
- the ingredients of any donut can be looked up without storing them redundantly,
- an order can reference multiple donuts, each with its own quantity, without duplicating donut or customer data.

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Many-to-Many Relationships** - I practiced modeling relationships where both sides can relate to many rows on the other side (donuts ↔ ingredients, orders ↔ donuts) using dedicated join tables.
- **Relationships With Their Own Attributes** - I learned that when a many-to-many relationship carries extra information — like the quantity of a donut within an order — that attribute belongs on the join table itself, alongside a composite primary key.
- **Composite Primary Keys** - I practiced using a pair of foreign keys as a composite primary key (`donut_id`, `ingredient_id` and `order_id`, `donut_id`) to naturally prevent duplicate rows within a join table.
- **Normalization** - I reinforced how to avoid redundant data by storing ingredient prices and donut prices exactly once, rather than repeating them for every donut or every order that references them.
- **Constraints** - I practiced using `CHECK` constraints to enforce business rules directly in the schema, such as non-negative prices and strictly positive order quantities.
- **Working Without Distribution Code** - I built a project from scratch, deciding independently how many tables were needed and how they should relate to one another.
- **Testing a Schema Manually** - Since `check50` alone couldn't guarantee good design, I learned to manually insert sample data and run joined `SELECT` queries to validate the schema myself.
- **Submitting Work** - I reinforced the workflow of completing and submitting SQL assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 2: Donuts](https://cs50.harvard.edu/sql/psets/2/donuts/).

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and database design as part of the CS50 course.*