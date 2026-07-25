# CS50SQL - Problem Set 1: DESE

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to write a series of SQL queries against a database called `dese.db`, containing information about Massachusetts public school districts, schools, expenditures, graduation rates, and staff evaluations.

The assignment simulated the work of a data analyst at the Massachusetts Department of Elementary and Secondary Education (DESE). Using the provided relational database, each SQL query answered a practical question related to public education, such as identifying schools with perfect graduation rates, analyzing district expenditures, comparing teacher evaluations, and discovering trends across school districts.

Each of the 13 required queries had to be written in its own `.sql` file (`1.sql` through `13.sql`), returning only the data necessary to answer the corresponding question—no unnecessary columns, no assumptions about row `id` values, and no additional processing outside SQL.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- querying multiple related tables in a relational database,
- combining data using `JOIN` operations,
- filtering records with `WHERE` clauses,
- grouping data using `GROUP BY`,
- calculating aggregate values with functions such as `COUNT` and `AVG`,
- sorting query results with `ORDER BY`,
- limiting results with `LIMIT`,
- using subqueries to compare values against aggregate statistics,
- analyzing real-world educational data stored in a relational database,
- using `sqlite3` from the command line to execute SQL queries,
- testing the correctness of the written queries with `check50`,
- submitting the completed assignment using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/1/dese.zip
   ```

2. Unzipped the distribution code and removed the archive:

   ```bash
   unzip dese.zip
   rm dese.zip
   ```

3. Navigated into the newly created folder:

   ```bash
   cd dese
   ```

4. Inspected the folder contents with `ls`, confirming the presence of `dese.db` alongside the empty `1.sql` through `13.sql` files.

5. Opened the database with:

   ```bash
   sqlite3 dese.db
   ```

6. Explored the database schema to understand the relationships between the following tables:

   - `districts`
   - `schools`
   - `graduation_rates`
   - `expenditures`
   - `staff_evaluations`

7. Examined the available columns and foreign-key relationships before writing any queries.

8. Wrote each SQL query directly in its corresponding `.sql` file, solving one problem at a time.

9. Tested each query during development using:

   ```bash
   .read FILENAME
   ```

   from within the `sqlite3` prompt to inspect the returned rows and columns.

10. Where helpful, redirected query output into a text file for easier inspection:

   ```bash
   cat FILENAME | sqlite3 dese.db > output.txt
   ```

11. Compared the number of returned rows and columns against the expected results listed in the assignment specification.

12. Verified the correctness of all queries using:

   ```bash
   check50 cs50/problems/2024/sql/dese
   ```

13. Submitted the completed assignment using:

   ```bash
   submit50 cs50/problems/2024/sql/dese
   ```

## 💻 Queries Written

**1.sql** — Names and cities of all public schools in Massachusetts:

```sql
SELECT name, city
FROM schools
WHERE type = "Public School";
```

**2.sql** — Names of school districts that are no longer operational:

```sql
SELECT name
FROM districts
WHERE name LIKE "%(non-op)";
```

**3.sql** — Average per-pupil expenditure across all Massachusetts school districts:

```sql
SELECT AVG(per_pupil_expenditure) AS "Average District Per-Pupil Expenditure"
FROM expenditures;
```

**4.sql** — The ten cities with the highest number of public schools:

```sql
SELECT city, COUNT(*) AS schools
FROM schools
WHERE type = "Public School"
GROUP BY city
ORDER BY schools DESC, city ASC
LIMIT 10;
```

**5.sql** — Cities with three or fewer public schools:

```sql
SELECT city, COUNT(*) AS schools
FROM schools
WHERE type = "Public School"
GROUP BY city
HAVING schools <= 3
ORDER BY schools DESC, city ASC;
```

**6.sql** — Names of schools that achieved a 100% graduation rate:

```sql
SELECT DISTINCT schools.name
FROM schools
JOIN graduation_rates
ON schools.id = graduation_rates.school_id
WHERE graduation_rates.graduated = 100;
```

**7.sql** — Names of all schools belonging to the Cambridge school district:

```sql
SELECT schools.name
FROM schools
JOIN districts
ON schools.district_id = districts.id
WHERE districts.name = "Cambridge";
```

**8.sql** — Names of all school districts together with the number of enrolled pupils:

```sql
SELECT districts.name, SUM(expenditures.pupils) AS pupils
FROM districts
JOIN expenditures
ON districts.id = expenditures.district_id
GROUP BY districts.name;
```

**9.sql** — Name of the school district with the smallest student population:

```sql
SELECT name
FROM (
    SELECT districts.name AS name, SUM(expenditures.pupils) AS pupils
    FROM districts
    JOIN expenditures
    ON districts.id = expenditures.district_id
    GROUP BY districts.name
)
ORDER BY pupils ASC
LIMIT 1;
```

**10.sql** — Ten public school districts with the highest per-pupil expenditures:

```sql
SELECT districts.name, expenditures.per_pupil_expenditure
FROM districts
JOIN expenditures
ON districts.id = expenditures.district_id
WHERE districts.type = "Public School District"
ORDER BY expenditures.per_pupil_expenditure DESC
LIMIT 10;
```

**11.sql** — School names together with district per-pupil expenditure and graduation rate, ordered by expenditure:

```sql
SELECT schools.name, expenditures.per_pupil_expenditure, graduation_rates.graduated
FROM schools
JOIN districts
ON schools.district_id = districts.id
JOIN expenditures
ON districts.id = expenditures.district_id
JOIN graduation_rates
ON schools.id = graduation_rates.school_id
ORDER BY expenditures.per_pupil_expenditure DESC, schools.name ASC;
```

**12.sql** — Public school districts with above-average per-pupil expenditures and above-average percentages of teachers rated as exemplary:

```sql
SELECT districts.name, expenditures.per_pupil_expenditure, staff_evaluations.exemplary
FROM districts
JOIN expenditures ON districts.id = expenditures.district_id
JOIN staff_evaluations ON districts.id = staff_evaluations.district_id
WHERE districts.type = 'Public School District'
  AND expenditures.per_pupil_expenditure > (SELECT AVG(per_pupil_expenditure) FROM expenditures)
  AND staff_evaluations.exemplary > (SELECT AVG(exemplary) FROM staff_evaluations)
ORDER BY staff_evaluations.exemplary DESC, expenditures.per_pupil_expenditure DESC;
```

**13.sql** — An original query of my own involving a `JOIN`, exploring additional relationships within the educational data:

```sql
SELECT schools.name, expenditures.per_pupil_expenditure, graduation_rates.graduated
FROM schools
JOIN districts
ON schools.district_id = districts.id
JOIN expenditures
ON districts.id = expenditures.district_id
JOIN graduation_rates
ON schools.id = graduation_rates.school_id
ORDER BY graduation_rates.graduated DESC, expenditures.per_pupil_expenditure DES
```

## 📤 Expected Output

Running each query against the provided `dese.db` produced the following results, matching the counts specified in the problem:

| File       | Columns | Rows   |
|------------|---------|--------|
| **1.sql**  | 2       | 1,761  |
| **2.sql**  | 1       | 121    |
| **3.sql**  | 1       | 1      |
| **4.sql**  | 2       | 10     |
| **5.sql**  | 2       | 201    |
| **6.sql**  | 1       | 9      |
| **7.sql**  | 1       | 17     |
| **8.sql**  | 2       | 396    |
| **9.sql**  | 1       | 1      |
| **10.sql** | 2       | 10     |
| **11.sql** | 3       | 391    |
| **12.sql** | 3       | 65     |
| **13.sql** | varies  | varies |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Working with Relational Databases** - I strengthened my understanding of how related tables interact through primary and foreign keys, allowing complex datasets to be queried efficiently.
- **JOIN Operations** - I practiced combining data from multiple tables using SQL joins to answer questions that could not be solved from a single table alone.
- **Aggregate Functions** - I reinforced my understanding of functions such as `COUNT` and `AVG`, using them to summarize educational data and calculate meaningful statistics.
- **Grouping Data** - I learned how to use `GROUP BY` to aggregate records by cities and school districts, enabling comparisons between different regions.
- **Subqueries** - I gained experience writing subqueries to compare values against calculated averages, making it possible to identify districts that exceeded statewide benchmarks.
- **Sorting and Limiting Results** - I practiced organizing query results using `ORDER BY` and returning only the most relevant records with `LIMIT`.
- **Real-World Data Analysis** - I learned how SQL can be applied to analyze public education data, including school performance, district funding, graduation rates, and staff evaluations.
- **Database Exploration** - I became more confident exploring an unfamiliar database schema before writing queries, identifying relationships between tables and determining which data was relevant to each problem.
- **Testing and Verification** - I practiced testing each query incrementally, comparing row and column counts against the expected results, and verifying correctness using `check50`.
- **Submitting Work** - I reinforced the workflow of completing and submitting SQL assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 1: DESE](https://cs50.harvard.edu/sql/psets/1/dese/).

Data assembled from the Massachusetts Department of Elementary and Secondary Education’s public data sets.

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and database design as part of the CS50 course.*