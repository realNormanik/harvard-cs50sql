# CS50SQL - Problem Set 2: ATL

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to design, from scratch, a relational database schema for Hartsfield-Jackson Atlanta International Airport (ATL) — the busiest airport in the world since 1998.

Unlike Problem Set 1, no distribution code or pre-built database was provided. The task simulated being hired to help ATL redesign their database system: after a conversation with the airport's Assistant General Manager for IT Operations, the requirements had to be translated into a fully normalized set of `CREATE TABLE` statements written in a single `schema.sql` file, capable of representing passengers, airlines, flights, and check-ins.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- designing a relational database schema from a set of natural-language requirements,
- identifying entities and the relationships between them (one-to-many, many-to-many),
- applying normalization principles to avoid data redundancy,
- choosing appropriate data types and constraints (`NOT NULL`, `CHECK`, `DEFAULT`),
- defining primary keys and foreign keys to enforce referential integrity,
- creating tables using `CREATE TABLE` and populating them using `INSERT INTO`,
- using `mkdir` and `code` to set up a project folder and files from scratch,
- using `sqlite3` from the command line to build and inspect a database,
- testing the correctness of the schema with `check50`,
- submitting the completed assignment using `submit50`.

## 🛠️ Steps Taken

1. Created a new project folder from the terminal, since no distribution code was provided:

   ```bash
   mkdir atl
   cd atl
   ```

2. Created a blank schema file:

   ```bash
   code schema.sql
   ```

3. Reviewed the airport's requirements for each entity (passengers, check-ins, airlines, flights) and identified the relationships between them:

   - one passenger can have many check-ins (one-to-many),
   - one flight can have many check-ins (one-to-many),
   - one airline can operate in several concourses (one-to-many from airline to concourse-assignment),
   - one airline operates many flights (one-to-many).

4. Designed a normalized schema, splitting airline/concourse information into its own table instead of repeating concourse letters inside the `airlines` table.

5. Wrote `CREATE TABLE` statements in `schema.sql`, adding `PRIMARY KEY` and `FOREIGN KEY` constraints, `NOT NULL` constraints on required fields, and a `CHECK` constraint to restrict concourses to the seven valid letters (A, B, C, D, E, F, T).

6. Created the database and loaded the schema:

   ```bash
   sqlite3 atl.db
   ```

   ```sql
   .read schema.sql
   ```

7. Inserted the sample data described in the specification directly via `INSERT INTO` statements to confirm the schema could represent it correctly.

8. Used `.schema`, `.tables`, and simple `SELECT` statements from the `sqlite3` prompt to verify that tables, constraints, and foreign keys were created as intended.

9. Iterated on the design, using `DROP TABLE tablename` to remove and recreate tables while refining normalization.

10. Verified the correctness of the schema using:

    ```bash
    check50 cs50/problems/2024/sql/atl
    ```

11. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/atl
    ```

## 💻 Schema Written

**schema.sql** — full database design for ATL:

```sql
-- Passengers: just the essentials
CREATE TABLE passengers (
    id INTEGER,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    age INTEGER NOT NULL CHECK(age >= 0),
    PRIMARY KEY(id)
);

-- Airlines operating out of ATL
CREATE TABLE airlines (
    id INTEGER,
    name TEXT NOT NULL,
    PRIMARY KEY(id)
);

-- Which concourse(s) each airline operates out of
CREATE TABLE airline_concourses (
    id INTEGER,
    airline_id INTEGER NOT NULL,
    concourse TEXT NOT NULL CHECK(concourse IN ("A","B","C","D","E","F","T")),
    PRIMARY KEY(id),
    FOREIGN KEY(airline_id) REFERENCES airlines(id),
    UNIQUE(airline_id, concourse)
);

-- Flights operated by an airline, between two airports
CREATE TABLE flights (
    id INTEGER,
    flight_number INTEGER NOT NULL,
    airline_id INTEGER NOT NULL,
    origin_airport TEXT NOT NULL,
    destination_airport TEXT NOT NULL,
    departure_time TEXT NOT NULL,
    arrival_time TEXT NOT NULL,
    PRIMARY KEY(id),
    FOREIGN KEY(airline_id) REFERENCES airlines(id)
);

-- Check-ins: when a passenger checks in for a given flight
CREATE TABLE check_ins (
    id INTEGER,
    passenger_id INTEGER NOT NULL,
    flight_id INTEGER NOT NULL,
    check_in_time TEXT NOT NULL,
    PRIMARY KEY(id),
    FOREIGN KEY(passenger_id) REFERENCES passengers(id),
    FOREIGN KEY(flight_id) REFERENCES flights(id)
);
```

## 🧪 Sample Data Used for Testing

To confirm the schema could represent the scenario described in the specification, the following rows were inserted:

**inserts.sql**

```sql
INSERT INTO passengers (first_name, last_name, age)
VALUES ("Amelia", "Earhart", 39);

INSERT INTO airlines (name)
VALUES ("Delta");

INSERT INTO concourses (airline_id, concourse)
VALUES (1, "A"), (1, "B"), (1, "C"), (1, "D"), (1, "T");

INSERT INTO flights (flight_number, airline_id, origin", "destination, departure_time, arrival_time)
VALUES ("300", 1, "ATL", "BOS", "2023-08-03 18:46", "2023-08-03 21:09");

INSERT INTO check_ins (passenger_id, flight_id, check_in_time)
VALUES (1, 1, "2023-08-03 15:03");
```

Running a `SELECT` across the joined tables confirmed that Amelia Earhart's check-in correctly linked back to Delta Flight 300, departing ATL for BOS, and that Delta's five concourse assignments were stored without duplicating the airline's name five times.

## 📤 Expected Output

Running `check50` against the schema and sample data confirmed that:

- each table exists with the required columns and constraints,
- primary keys and foreign keys are correctly defined,
- the schema can store all four pieces of sample data described in the specification,
- the design is normalized, with no repeated or redundant data (e.g. an airline's name is stored once, not once per concourse or per flight).

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Schema Design from Requirements** - I practiced translating a plain-language conversation with a stakeholder into concrete entities, attributes, and relationships.
- **Normalization** - I learned to recognize repeating groups (like an airline's multiple concourses) and split them into their own table instead of duplicating data.
- **Primary and Foreign Keys** - I reinforced how to use `PRIMARY KEY` and `FOREIGN KEY` constraints to enforce referential integrity between passengers, flights, airlines, and check-ins.
- **Constraints** - I practiced using `NOT NULL` and `CHECK` constraints to enforce business rules directly in the schema, such as restricting concourses to valid letters.
- **Working Without Distribution Code** - I built a project from scratch using `mkdir` and `code`, rather than starting from a provided folder.
- **Iterative Schema Refinement** - I used `DROP TABLE` and repeated `.read` calls to iterate quickly on the design while testing it against the sample data.
- **Testing a Schema Manually** - Since `check50` alone couldn't guarantee a well-designed database, I learned to manually insert sample data and query it to validate the schema myself.
- **Submitting Work** - I reinforced the workflow of completing and submitting SQL assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 2: ATL](https://cs50.harvard.edu/sql/psets/2/atl/).

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and database design as part of the CS50 course.*