# CS50SQL - Problem Set 6: Sentimental Connect

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The objective was to design, from scratch, a **MySQL** database schema for LinkedIn — "the world's largest professional network" — capable of representing users, their affiliations with schools and companies, and the mutual connections between them.

Unlike previous SQLite-based assignments, this problem required working with **MySQL**, giving access to a different set of column types (`ENUM`, `TIMESTAMP`, `UNSIGNED` integers, etc.) and requiring careful consideration of normalization, constraints, and referential integrity to model a real-world social platform.

All statements were written in a single file, `schema.sql`, inside a folder called `sentimental-connect`.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- designing a relational database schema from a written specification,
- choosing appropriate MySQL data types (`ENUM`, `TIMESTAMP`, `DATE`, `UNSIGNED` integers, `CHAR`, `VARCHAR`),
- enforcing data integrity using `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, and `CHECK` constraints,
- modeling a **mutual (bidirectional)** relationship between rows of the same table,
- modeling **many-to-many** relationships through junction/associative tables,
- representing time-bound affiliations (start/end dates) between entities,
- normalizing a database to avoid data redundancy,
- populating a schema with sample data using `INSERT`,
- testing correctness with `check50`,
- submitting completed work using `submit50`.

## 🛠️ Steps Taken

1. Started a local MySQL server using Docker:

   ```bash
   docker container run --name mysql -p 3306:3306 -v /workspaces/$RepositoryName:/mnt -e MYSQL_ROOT_PASSWORD=crimson -d mysql
   ```

2. Connected to the server:

   ```bash
   mysql -h 127.0.0.1 -P 3306 -u root -p
   ```

3. Created a dedicated database and selected it for use:

   ```sql
   CREATE DATABASE `linkedin`;
   USE `linkedin`;
   ```

4. Analyzed the specification to identify the core entities (`users`, `schools`, `companies`) and the relationships between them (mutual connections, school affiliations, company affiliations).

5. Designed each table, choosing precise MySQL types for every column (e.g. `SMALLINT UNSIGNED` for `founded_year`, `ENUM` for restricted categories, `CHAR(128)` for a hashed password).

6. Wrote `schema.sql`, defining tables in dependency order so that foreign keys could reference already-created tables.

7. Added `CHECK` constraints to enforce logical rules directly at the database level (e.g. an affiliation's end date can't precede its start date).

8. Populated the schema with the required sample data using `INSERT` statements, relying on subqueries to resolve foreign keys by username/name instead of hardcoding IDs.

9. Loaded and tested the schema interactively:

   ```sql
   SOURCE schema.sql;
   ```

10. Verified the design was fully normalized and could represent all sample data without redundancy or anomalies.

11. Confirmed correctness using:

    ```bash
    check50 cs50/problems/2024/sql/sentimental/connect
    ```

12. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/sentimental/connect
    ```

## 💻 Schema Design

**`users`** — stores each person's identity and login credentials:

```sql
CREATE TABLE `users` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `first_name` VARCHAR(64) NOT NULL,
  `last_name` VARCHAR(64) NOT NULL,
  `username` VARCHAR(32) NOT NULL,
  `password_hash` CHAR(128) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE (`username`)
);
```
`password_hash` is sized at `CHAR(128)` to accommodate the output of common hashing algorithms, and `username` is constrained to be `UNIQUE` since it's used to identify and log in as a user.

**`schools`** — stores official school/university accounts, restricted to one of three types via `ENUM`:

```sql
CREATE TABLE `schools` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `name` VARCHAR(128) NOT NULL,
  `type` ENUM("Primary", "Secondary", "Higher Education") NOT NULL,
  `location` VARCHAR(128) NOT NULL,
  `founded_year` SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`)
);
```

**`companies`** — stores official company pages, restricted to one of three industries via `ENUM`:

```sql
CREATE TABLE `companies` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `name` VARCHAR(128) NOT NULL,
  `industry` ENUM("Technology", "Education", "Business") NOT NULL,
  `location` VARCHAR(128) NOT NULL,
  PRIMARY KEY (`id`)
);
```

**`connections`** — models a mutual, two-way relationship between two users. A composite primary key prevents duplicate connections, and a `CHECK` constraint enforces `user1_id < user2_id` so that the same pair can never be stored twice in reverse order:

```sql
CREATE TABLE `connections` (
  `user1_id` INT UNSIGNED NOT NULL,
  `user2_id` INT UNSIGNED NOT NULL,
  `connected_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user1_id`, `user2_id`),
  FOREIGN KEY (`user1_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  FOREIGN KEY (`user2_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CHECK (`user1_id` < `user2_id`)
);
```

**`school_affiliations`** — a junction table linking `users` and `schools`, recording the degree pursued and the affiliation's time span:

```sql
CREATE TABLE `school_affiliations` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `school_id` INT UNSIGNED NOT NULL,
  `degree` VARCHAR(32) NOT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE DEFAULT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  FOREIGN KEY (`school_id`) REFERENCES `schools` (`id`) ON DELETE CASCADE,
  CHECK (`end_date` IS NULL OR `end_date` >= `start_date`)
);
```

**`company_affiliations`** — a junction table linking `users` and `companies`, recording the job title and employment period:

```sql
CREATE TABLE `company_affiliations` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `company_id` INT UNSIGNED NOT NULL,
  `title` VARCHAR(64) NOT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE DEFAULT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CHECK (`end_date` IS NULL OR `end_date` >= `start_date`)
);
```

In both affiliation tables, `end_date` defaults to `NULL` to represent an ongoing affiliation, and a `CHECK` constraint guarantees that an end date, when present, never precedes the start date.

**Sample data** — populated using `INSERT` statements, resolving foreign keys through subqueries rather than hardcoded IDs, so the data stays valid even if auto-incremented IDs differ:

```sql
INSERT INTO `school_affiliations` (`user_id`, `school_id`, `degree`, `start_date`, `end_date`)
VALUES
  (
    (SELECT `id` FROM `users` WHERE `username` = "claudine"),
    (SELECT `id` FROM `schools` WHERE `name` = "Harvard University"),
    "PhD",
    "1993-01-01",
    "1998-12-31"
  );
```

## 📤 Expected Output

Running `schema.sql` against a fresh `linkedin` database creates all six tables and populates them with the required sample data:

| Table                  | Description                                                           |
|------------------------|-----------------------------------------------------------------------|
| `users`                | LinkedIn users, e.g. Claudine Gay (`claudine`), Reid Hoffman (`reid`) |
| `schools`              | School/university accounts, e.g. Harvard University (founded 1636)    |
| `companies`            | Company accounts, e.g. LinkedIn (Technology, Sunnyvale, California)   |
| `connections`          | Mutual connections between users                                      |
| `school_affiliations`  | Claudine Gay's PhD affiliation with Harvard (1993-1998)               |
| `company_affiliations` | Reid Hoffman's role as CEO and Chairman at LinkedIn (2003-2007)       |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **MySQL Data Types** - I learned to choose precise types for each column (`ENUM`, `TIMESTAMP`, `DATE`, `UNSIGNED` integers) instead of defaulting to generic ones, following MySQL's own guidance on choosing the right type.
- **Schema Design from a Specification** - I practiced translating a written, real-world specification into normalized tables and relationships.
- **Constraints as Data Integrity Tools** - I reinforced how `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, and `CHECK` constraints can enforce business rules directly at the database level, rather than relying on application code.
- **Modeling Bidirectional Relationships** - I learned a pattern for representing mutual, undirected relationships in a relational table using a composite key and an ordering `CHECK` constraint to prevent duplicate pairs.
- **Junction Tables** - I deepened my understanding of many-to-many relationships modeled through associative tables, including how to attach extra attributes (like `degree` or `title`) to the relationship itself.
- **Referential Integrity with `ON DELETE CASCADE`** - I learned how cascading deletes keep related data consistent when a parent row is removed.
- **Working with MySQL via Docker** - I gained hands-on experience running a MySQL server in a container and connecting to it from the command line.
- **Testing and Verification** - I practiced validating both the schema's correctness and its ability to represent real sample data using `check50`.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 6: Sentimental Connect](https://cs50.harvard.edu/sql/psets/6/connect/).

The assignment focuses on designing a normalized MySQL database schema for a professional networking platform, emphasizing correct type selection, constraint-based data integrity, and relationship modeling.

---

*This project is part of my learning journey through relational databases, SQL optimization, database indexing, query performance analysis, and efficient data retrieval as part of the CS50 SQL course.*