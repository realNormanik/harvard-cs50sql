# CS50SQL - Problem Set 2: Connect

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to design, from scratch, a relational database schema for a simplified version of LinkedIn — "the world's largest professional network."

As with the ATL problem, no distribution code or pre-built database was provided. The task simulated designing the database behind LinkedIn's platform: users had to be represented alongside schools, companies, and — most importantly — the connections between them, all expressed as a set of `CREATE TABLE` statements in a single `schema.sql` file inside a `connect` folder.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- designing a relational database schema from a set of natural-language requirements,
- modeling **many-to-many relationships** using junction ("join") tables,
- representing a **mutual, symmetric relationship** (user-to-user connections) without duplicating rows,
- attaching extra attributes to a relationship itself (e.g. degree, job title, start/end dates), not just to an entity,
- applying normalization principles to avoid data redundancy,
- choosing appropriate data types and constraints (`NOT NULL`, `UNIQUE`, `CHECK`),
- defining primary keys and foreign keys to enforce referential integrity,
- creating tables using `CREATE TABLE` and populating them using `INSERT INTO`,
- using `sqlite3` from the command line to build and inspect a database,
- testing the correctness of the schema with `check50`,
- submitting the completed assignment using `submit50`.

## 🛠️ Steps Taken

1. Created a new project folder from the terminal, since no distribution code was provided:

   ```bash
   mkdir connect
   cd connect
   code schema.sql
   ```

2. Reviewed LinkedIn's requirements for each entity (users, schools, companies) and, separately, for each type of connection (user-user, user-school, user-company).

3. Identified the relationships between entities:

   - a user can be affiliated with **many** schools, and a school can have **many** alumni → many-to-many, requiring a join table (`school_affiliations`) that also carries its own attributes (start date, end date, degree),
   - a user can be affiliated with **many** companies, and a company can have **many** employees, past and present → same pattern, another join table (`company_affiliations`) carrying start date, end date, and title,
   - a user can be connected to **many** other users, and the relationship is **mutual** (symmetric) rather than one-directional → a single `connections` table, storing each pair exactly once.

4. Designed a normalized schema with five tables: `users`, `schools`, `companies`, `connections`, `school_affiliations`, and `company_affiliations`.

5. Added a `CHECK` constraint on the `connections` table to guarantee each mutual connection is stored as a **single row**, preventing both duplicate rows (A-B and B-A) and a user connecting to themselves.

6. Wrote `CREATE TABLE` statements in `schema.sql`, with `PRIMARY KEY` and `FOREIGN KEY` constraints, `NOT NULL` on required fields, and `UNIQUE` on `username` to prevent duplicate accounts.

7. Created the database and loaded the schema:

   ```bash
   sqlite3 connect.db
   ```

   ```sql
   .read schema.sql
   ```

8. Inserted the sample data described in the specification directly via `INSERT INTO` statements to confirm the schema could represent it correctly.

9. Used `.schema`, `.tables`, and `SELECT` statements joining across tables to verify that a user's school and company affiliations, along with their details, were retrievable correctly.

10. Iterated on the design using `DROP TABLE tablename`, refining how the mutual `connections` relationship was modeled until it stored no redundant rows.

11. Verified the correctness of the schema using:

    ```bash
    check50 cs50/problems/2024/sql/connect
    ```

12. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/connect
    ```

## 💻 Schema Written

**schema.sql** — full database design for Connect:

```sql
-- Users of the platform
CREATE TABLE users (
    id INTEGER,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    username TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    PRIMARY KEY (id)
);

-- Schools and universities with official pages
CREATE TABLE schools (
    id INTEGER,
    name TEXT NOT NULL,
    type TEXT NOT NULL,
    location TEXT NOT NULL,
    founded INTEGER,
    PRIMARY KEY (id)
);

-- Companies with official pages
CREATE TABLE companies (
    id INTEGER,
    name TEXT NOT NULL,
    industry TEXT NOT NULL,
    location TEXT NOT NULL,
    PRIMARY KEY (id)
);

-- Mutual (two-way) connections between users, stored once per pair
CREATE TABLE connections (
    user_id INTEGER,
    connected_user_id INTEGER,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (connected_user_id) REFERENCES users(id),
    PRIMARY KEY (user_id, connected_user_id),
    CHECK (user_id < connected_user_id)
);

-- A user's affiliation with a school (attendance/degree)
CREATE TABLE affiliations_schools (
    id INTEGER,
    user_id INTEGER NOT NULL,
    school_id INTEGER NOT NULL,
    start_date NUMERIC NOT NULL,
    end_date NUMERIC,
    degree TEXT,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (school_id) REFERENCES schools(id)
);

-- A user's affiliation with a company (employment)
CREATE TABLE affiliations_companies (
    id INTEGER,
    user_id INTEGER NOT NULL,
    company_id INTEGER NOT NULL,
    start_date NUMERIC NOT NULL,
    end_date NUMERIC,
    title TEXT,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (company_id) REFERENCES companies(id)
);
```

## 🧪 Sample Data Used for Testing

To confirm the schema could represent the scenario described in the specification, the following rows were inserted:

**inserts.sql**

```sql
INSERT INTO users (first_name, last_name, username, password)
VALUES ("Alan", "Garber", "alan", "password"),
       ("Reid", "Hoffman", "reid", "password");

INSERT INTO schools (name, type, location, founded)
VALUES ("Harvard University", "University", "Cambridge, Massachusetts", 1636);

INSERT INTO companies (name, industry, location)
VALUES ("LinkedIn", "Technology", "Sunnyvale, California");

INSERT INTO affiliations_schools (user_id, school_id, start_date, end_date, degree)
VALUES (1, 1, "1973-09-01", "1976-06-01", "BA");

INSERT INTO affiliations_companies (user_id, company_id, start_date, end_date, title)
VALUES (2, 1, "2003-01-01", "2007-02-01", "CEO and Chairman");
```

Running `SELECT` statements joining `school_affiliations` back to `users` and `schools` confirmed that Alan Garber's BA at Harvard (1973-1976) was correctly linked, and similarly that Reid Hoffman's tenure as CEO and Chairman of LinkedIn (2003-2007) was retrievable through `company_affiliations`.

## 📤 Expected Output

Running `check50` against the schema and sample data confirmed that:

- each table exists with the required columns and constraints,
- primary keys and foreign keys are correctly defined,
- the schema can store all six pieces of sample data described in the specification,
- mutual user-to-user connections are stored as a single row per pair rather than being duplicated,
- affiliations carry their own attributes (dates, degree, title) rather than forcing that information onto the `users`, `schools`, or `companies` tables.

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Many-to-Many Relationships** - I practiced modeling relationships where both sides can relate to many rows on the other side (users ↔ schools, users ↔ companies) using dedicated join tables.
- **Relationships With Their Own Attributes** - I learned that when a relationship itself carries data (like a degree, a job title, or start/end dates), that data belongs on the join table, not on either of the two entities it connects.
- **Modeling Symmetric Relationships** - I learned a common trick for representing mutual, undirected relationships (like LinkedIn connections) in a single row per pair, using a `CHECK` constraint to enforce a consistent ordering and avoid duplicate or self-referential rows.
- **Normalization** - I reinforced how to avoid redundant data by separating entities (users, schools, companies) from the relationships that connect them.
- **Constraints** - I practiced using `UNIQUE` to prevent duplicate usernames and `CHECK` to enforce relationship-level business rules directly in the schema.
- **Working Without Distribution Code** - I built a project from scratch, deciding independently how many tables were needed and how they should relate to one another.
- **Testing a Schema Manually** - Since `check50` alone couldn't guarantee good design, I learned to manually insert sample data and run joined `SELECT` queries to validate the schema myself.
- **Submitting Work** - I reinforced the workflow of completing and submitting SQL assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 2: Connect](https://cs50.harvard.edu/sql/psets/2/connect/).

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and database design as part of the CS50 course.*