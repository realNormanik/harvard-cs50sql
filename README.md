# CS50 SQL: Introduction to Databases with SQL - Problem Sets

This repository contains my solutions to the problem sets from **[CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/)**, Harvard University's course on relational databases, taught by David J. Malan and Carter Zenke.

Over the course of this class, I moved from writing my first `SELECT` statements against a single table through to designing and scaling a database of my own - along the way exploring normalization, joins, views, indexes, and how SQL connects to real applications written in Python and served by MySQL and PostgreSQL.

## 📚 About the Course

CS50 SQL is entirely focused on relational databases: how to create, read, update, and delete data stored in rows and columns; how to model real-world entities and relationships using tables, types, triggers, and constraints; how to normalize data to eliminate redundancy; how to join tables via primary and foreign keys; and how to automate and expedite searches with views and indexes. The course begins with **SQLite** for portability, and moves toward **MySQL** and **PostgreSQL** for scalability, along with connecting SQL to an external language (**Python**).

The course is organized into seven weekly themes - **Querying, Relating, Designing, Writing, Viewing, Optimizing, and Scaling** - each followed by a problem set, and closes with an original final project.

## 🗂️ Repository Structure

Each folder in this repository corresponds to one problem set exercise, and includes its own `README.md` describing the specific problem, my implementation, and what I learned from it in more detail.

| Problem Set   | Topic      | Projects                                                                                                                            |
|---------------|------------|-------------------------------------------------------------------------------------------------------------------------------------|
| Problem Set 0 | Querying   | `cyberphase`, `normals`, `players`, `views` - basic `SELECT` statements, filtering, pattern matching, and views over a single table |
| Problem Set 1 | Relating   | `dese`, `moneyball`, `packages` - importing real-world datasets and querying across related tables with joins and aggregation       |
| Problem Set 2 | Designing  | `atl`, `donuts` - designing normalized relational schemas from a written specification                                              |
| Problem Set 3 | Writing    | `dont-panic`, `meteorites` - writing and cleaning up SQL statements, including data correction and querying with subqueries         |
| Problem Set 4 | Viewing    | `bnb`, `census`, `private` - designing schemas and using views to simplify recurring, complex queries                               |
| Problem Set 5 | Optimizing | `harvard`, `snap` - writing queries that make effective use of indexes, verified with `EXPLAIN QUERY PLAN`                          |
| Problem Set 6 | Scaling    | `deep` (analyzing trade-offs of distributed database partitioning strategies), `sentimental/connect` (designing a MySQL schema for a LinkedIn-style platform), `sentimental/dont-panic-python` (connecting Python to SQLite and using prepared statements to prevent SQL injection) |
| Final Project | -          | `homekeeper` - an original relational database, **HomeKeeper**, designed from scratch to help a household track its possessions, warranties, and maintenance history |

## 🎯 What I Learned

Working through CS50 SQL gave me a solid, practical foundation in relational database design and query writing:

- **Querying fundamentals** - filtering with `WHERE`, pattern matching with `LIKE`, sorting and limiting results, and aggregating data with `COUNT`, `GROUP BY`, and `ORDER BY`.
- **Relating data across tables** - writing `JOIN`s and subqueries to answer questions that span multiple tables, and using set operations like `INTERSECT` to find relationships between rows.
- **Schema design** - translating a written, real-world specification into a normalized set of tables, choosing precise column types, and deciding between SQLite and MySQL types depending on the platform.
- **Constraints as integrity tools** - using `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, and `CHECK` constraints to enforce business rules directly at the database level, including composite keys and self-referencing relationships (e.g. mutual connections between users).
- **Foreign key behavior** - choosing between `ON DELETE CASCADE` and `ON DELETE SET NULL` based on whether a child record has meaning without its parent.
- **Views** - encapsulating frequently-needed joins and filters behind a reusable, named query.
- **Indexes and query optimization** - understanding how indexes speed up lookups, and using `EXPLAIN QUERY PLAN` to verify that a query actually uses the index it's meant to.
- **Distributed database trade-offs** - reasoning through random, range-based, and hash-based partitioning strategies for scaling a database across multiple nodes, and the trade-off each makes between even data distribution and query efficiency.
- **Connecting SQL to Python** - using CS50's Python library to open a database connection, execute queries from a script, and safely incorporate user input using **prepared statements**.
- **Security-mindedness** - understanding why prepared statements (`?` placeholders) prevent SQL injection, by ensuring user input is always treated as data and never as part of the SQL command itself.
- **End-to-end project design** - scoping an original database idea, documenting functional requirements and limitations honestly, and communicating a schema visually with an entity relationship diagram, culminating in the **HomeKeeper** final project.

More than any single query or syntax rule, this course shaped how I think about data: identifying the entities and relationships behind a real-world problem before writing a single line of SQL, and always asking not just "does this query return the right answer?" but "will it still perform well at scale, and is the data it touches protected?"

## 🎓 Certificate

Upon completing the course, I was awarded the official CS50 SQL certificate from Harvard University (HarvardX):

**[View my CS50 SQL Certificate](https://cs50.harvard.edu/certificates/2522fe99-943b-4059-972a-300bef91158c)**

## 🔗 Course Information

- Course homepage: [https://cs50.harvard.edu/sql/](https://cs50.harvard.edu/sql/)
- Instructors: David J. Malan, Carter Zenke
- Institution: Harvard University

---

*Each subfolder in this repository contains a dedicated README with a detailed breakdown of that specific problem, my implementation, and the concepts it reinforced.*