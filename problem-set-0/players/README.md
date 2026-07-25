# CS50SQL - Problem Set 0: Players

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to write a series of SQL queries against a database called `players.db`, containing a single table named `players`, to answer questions about Major League Baseball (MLB) players who played between **1871 and 2023**.

The dataset contains historical information about thousands of professional baseball players, including their names, batting and throwing preferences, physical characteristics, birthplaces, and career dates. Each required SQL query had to retrieve only the information requested by the assignment while following the specification exactly.

## 🎯 Objective

The main objectives of this task were to become familiar with:

- querying historical datasets using SQL,
- filtering records using text, numeric values, and dates,
- handling missing values with `IS NULL`,
- sorting query results using multiple columns,
- calculating aggregate statistics with `COUNT` and `AVG`,
- rounding numerical results with `ROUND`,
- renaming output columns using `AS`,
- combining multiple filtering conditions with `WHERE`,
- designing an original SQL query,
- validating SQL solutions using `check50` and submitting them with `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/0/players.zip
   ```

2. Extracted the archive and removed the ZIP file:

   ```bash
   unzip players.zip
   rm players.zip
   ```

3. Navigated into the project directory:

   ```bash
   cd players
   ```

4. Opened the database using `sqlite3` and explored the `players` table to understand the available columns, including player information, career dates, and birthplace data.

5. Wrote each SQL query in its corresponding file (`1.sql` through `10.sql`) according to the assignment requirements.

6. Tested every query individually using:

   ```bash
   .read FILENAME
   ```

7. Compared returned rows and columns with the expected outputs described in the problem specification.

8. Redirected query results to text files whenever necessary:

   ```bash
   cat FILENAME | sqlite3 players.db > output.txt
   ```

9. Verified the correctness of all required queries using:

   ```bash
   check50 cs50/problems/2024/sql/players
   ```

10. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/players
    ```

## 💻 Queries Written

**1.sql** — Hometown (city, state, and country) of Jackie Robinson:

```sql
SELECT birth_city, birth_state, birth_country
FROM players
WHERE first_name = "Jackie"
  AND last_name = "Robinson";
```

**2.sql** — Side Babe Ruth batted from:

```sql
SELECT bats
FROM players
WHERE first_name = "Babe"
  AND last_name = "Ruth";
```

**3.sql** — IDs of players with a missing debut date:

```sql
SELECT id
FROM players
WHERE debut IS NULL;
```

**4.sql** — Players not born in the United States:

```sql
SELECT first_name, last_name
FROM players
WHERE birth_country <> "USA"
ORDER BY first_name, last_name;
```

**5.sql** — Right-handed batters:

```sql
SELECT first_name, last_name
FROM players
WHERE bats = "R"
ORDER BY first_name, last_name;
```

**6.sql** — Players born in Pittsburgh, Pennsylvania:

```sql
SELECT first_name, last_name, debut
FROM players
WHERE birth_city = "Pittsburgh"
  AND birth_state = "PA"
ORDER BY debut DESC, first_name, last_name;
```

**7.sql** — Number of players who bat right and throw left, or vice versa:

```sql
SELECT COUNT(*)
FROM players
WHERE (bats = "R" AND throws = "L")
  OR (bats = "L" AND throws = "R");
```

**8.sql** — Average height and weight of players who debuted on or after January 1, 2000:

```sql
SELECT ROUND(AVG(height), 2) AS "Average Height",
  ROUND(AVG(weight), 2) AS "Average Weight"
FROM players
WHERE debut >= "2000-01-01";
```

**9.sql** — Players whose final MLB game was played in 2022:

```sql
SELECT first_name, last_name
FROM players
WHERE final_game BETWEEN "2022-01-01" AND "2022-12-31"
ORDER BY first_name, last_name;
```

**10.sql** — Original query of my choice using aliases, filtering, and sorting:

```sql
SELECT first_name, last_name,
weight AS Pounds
FROM players
WHERE weight > 200
ORDER BY weight DESC;
```

## 📤 Expected Output

Running each query against the provided `players.db` database produced the following results, matching the assignment specification.

| File       | Columns | Rows   |
|------------|---------|--------|
| **1.sql**  | 3       | 1      |
| **2.sql**  | 1       | 1      |
| **3.sql**  | 1       | 213    |
| **4.sql**  | 2       | 2814   |
| **5.sql**  | 2       | 12878  |
| **6.sql**  | 3       | 134    |
| **7.sql**  | 1       | 1      |
| **8.sql**  | 2       | 1      |
| **9.sql**  | 2       | 516    |
| **10.sql** | varies  | varies |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Filtering Large Datasets** - I practiced querying a historical database containing thousands of MLB player records using different filtering techniques.
- **Handling Missing Data** - I learned how to identify incomplete records using `IS NULL`, an essential concept when working with real-world datasets.
- **Working with Dates** - I strengthened my understanding of filtering records using date comparisons and date ranges to answer questions about player careers.
- **Aggregate Functions** - I reinforced my knowledge of `COUNT` and `AVG`, including formatting numerical results with `ROUND` for improved readability.
- **Sorting Data** - I practiced ordering results using multiple columns and combining ascending and descending sorting rules.
- **Column Aliases** - I learned how to improve query readability by renaming output columns with `AS`.
- **Combining Conditions** - I became more comfortable constructing compound `WHERE` clauses using `AND` and `OR` to express complex filtering logic.
- **Database Exploration** - I gained additional experience exploring an unfamiliar database schema before designing SQL queries.
- **Testing and Verification** - I continued developing good SQL workflow practices by testing queries incrementally, validating row counts, and using `check50` to verify correctness.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 0: Players](https://cs50.harvard.edu/sql/psets/0/players/).

Data retrieved and adapted from the **Baseball Databank** project, licensed under the **Creative Commons Attribution-ShareAlike 3.0 Unported License**.

---

*This project demonstrates my understanding of fundamental SQL concepts, including filtering, sorting, aggregation, handling missing data, working with dates, and querying real-world relational databases using SQLite as part of Harvard University's CS50 SQL course.*