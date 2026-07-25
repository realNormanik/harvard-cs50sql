# CS50SQL - Problem Set 1: Moneyball

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to analyze Major League Baseball data using SQL queries in order to help the Oakland Athletics find valuable players while working with a limited budget.

The assignment was inspired by the analytical approach presented in *Moneyball: The Art of Winning an Unfair Game*, where teams use statistics and data analysis to identify undervalued players who can contribute significantly despite having lower salaries.

Using a database called `moneyball.db`, containing information about MLB players, teams, performances, and salaries, the objective was to answer questions about player value, team performance, salary trends, and efficiency.

Each of the 12 required queries had to be written in its own `.sql` file (`1.sql` through `12.sql`), returning only the data necessary to answer the corresponding question — without making assumptions about row `id` values and while ensuring that related information from different tables was correctly matched.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- analyzing real-world datasets using SQL,
- understanding relationships between multiple database tables,
- combining information using `JOIN` operations,
- filtering data with `WHERE` clauses,
- calculating statistics using aggregate functions such as `AVG`, `SUM`, and `COUNT`,
- performing calculations directly inside SQL queries,
- sorting and limiting query results with `ORDER BY` and `LIMIT`,
- using aliases with `AS` to improve query readability,
- comparing player performance against salary information,
- identifying undervalued players using statistical analysis,
- working with large datasets efficiently,
- using `sqlite3` from the command line to execute SQL queries,
- verifying query correctness using `check50`,
- submitting completed solutions using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/1/moneyball.zip
   ```

2. Unzipped the distribution code and removed the archive:

   ```bash
   unzip moneyball.zip
   rm moneyball.zip
   ```

3. Navigated into the newly created folder:

   ```bash
   cd moneyball
   ```

4. Inspected the folder contents with `ls`, confirming the presence of:

   - `moneyball.db`
   - empty `1.sql` through `12.sql` files

5. Opened the database using:

   ```bash
   sqlite3 moneyball.db
   ```

6. Explored the database schema and relationships between the following tables:

   - `players`
   - `teams`
   - `performances`
   - `salaries`

7. Examined how player information, team data, performance statistics, and salary records were connected through primary and foreign keys.

8. Wrote each SQL query in its corresponding `.sql` file, solving each analytical problem one step at a time.

9. Tested queries during development using:

   ```bash
   .read FILENAME
   ```

   from inside the `sqlite3` prompt to verify returned data.

10. Redirected query output to files when needed for easier inspection:

   ```bash
   cat FILENAME | sqlite3 moneyball.db > output.txt
   ```

11. Compared query results against the expected number of columns and rows provided in the problem specification.

12. Verified the correctness of all queries using:

   ```bash
   check50 cs50/problems/2024/sql/moneyball
   ```

13. Submitted the completed assignment using:

   ```bash
   submit50 cs50/problems/2024/sql/moneyball
   ```

## 💻 Queries Written

**1.sql** — Average player salary by year:

```sql
SELECT year, ROUND(AVG(salary), 2) AS "average salary"
FROM salaries
GROUP BY year
ORDER BY year DESC;
```

**2.sql** — Salary history of Cal Ripken Jr.:

```sql
SELECT salaries.year, salaries.salary
FROM salaries
JOIN players ON salaries.player_id = players.id
WHERE players.first_name = "Cal" AND players.last_name = "Ripken"
ORDER BY salaries.year DESC;
```

**3.sql** — Home run history of Ken Griffey Jr.:

```sql
SELECT performances.year, performances.HR
FROM performances
JOIN players ON performances.player_id = players.id
WHERE players.first_name = "Ken"
  AND players.last_name = "Griffey"
  AND players.birth_year = 1969
ORDER BY performances.year DESC;
```

**4.sql** — The 50 lowest-paid players in 2001:

```sql
SELECT players.first_name, players.last_name, salaries.salary
FROM salaries
JOIN players ON salaries.player_id = players.id
WHERE salaries.year = 2001
ORDER BY salaries.salary ASC, players.first_name ASC, players.last_name ASC, players.id ASC
LIMIT 50;
```

**5.sql** — Teams Satchel Paige played for:

```sql
SELECT DISTINCT teams.name
FROM teams
JOIN performances ON teams.id = performances.team_id
JOIN players ON performances.player_id = players.id
WHERE players.first_name = "Satchel" AND players.last_name = "Paige";
```

**6.sql** — Teams with the most hits in 2001:

```sql
SELECT teams.name, SUM(performances.H) AS "total hits"
FROM performances
JOIN teams ON performances.team_id = teams.id
WHERE performances.year = 2001
GROUP BY teams.id
ORDER BY "total hits" DESC
LIMIT 5;
```

**7.sql** — Player with the highest salary in MLB history:

```sql
SELECT players.first_name, players.last_name
FROM salaries
JOIN players ON salaries.player_id = players.id
ORDER BY salaries.salary DESC
LIMIT 1;
```

**8.sql** — Salary of the player with the most home runs in 2001:

```sql
SELECT salaries.salary
FROM performances
JOIN salaries
  ON performances.player_id = salaries.player_id
  AND performances.year = salaries.year
WHERE performances.year = 2001
ORDER BY performances.HR DESC
LIMIT 1;
```

**9.sql** — Five lowest-paying teams by average salary in 2001:

```sql
SELECT teams.name, ROUND(AVG(salaries.salary), 2) AS "average salary"
FROM salaries
JOIN teams ON salaries.team_id = teams.id
WHERE salaries.year = 2001
GROUP BY teams.id
ORDER BY "average salary" ASC
LIMIT 5;
```

**10.sql** — Player salary and home run report:

```sql
SELECT players.first_name, players.last_name, salaries.salary, performances.HR, salaries.year
FROM players
JOIN salaries ON players.id = salaries.player_id
JOIN performances
  ON salaries.player_id = performances.player_id
  AND salaries.year = performances.year
ORDER BY players.id ASC, salaries.year DESC, performances.HR DESC, salaries.salary DESC;
```

**11.sql** — The 10 least expensive players per hit in 2001:

```sql
SELECT players.first_name, players.last_name, salaries.salary / performances.H AS "dollars per hit"
FROM players
JOIN salaries ON players.id = salaries.player_id
JOIN performances
  ON salaries.player_id = performances.player_id
  AND salaries.year = performances.year
WHERE salaries.year = 2001 AND performances.H > 0
ORDER BY "dollars per hit" ASC, players.first_name ASC, players.last_name ASC
LIMIT 10;
```

**12.sql** — Players among the cheapest per hit and cheapest per RBI:

```sql
WITH per_hit AS (
    SELECT players.id, players.first_name, players.last_name, salaries.salary / performances.H AS dph
    FROM players
    JOIN salaries ON players.id = salaries.player_id
    JOIN performances
      ON salaries.player_id = performances.player_id
      AND salaries.year = performances.year
    WHERE salaries.year = 2001 AND performances.H > 0
    ORDER BY dph ASC
    LIMIT 10
),
per_rbi AS (
    SELECT players.id, players.first_name, players.last_name, salaries.salary / performances.RBI AS dpr
    FROM players
    JOIN salaries ON players.id = salaries.player_id
    JOIN performances
      ON salaries.player_id = performances.player_id
      AND salaries.year = performances.year
    WHERE salaries.year = 2001 AND performances.RBI > 0
    ORDER BY dpr ASC
    LIMIT 10
)
SELECT per_hit.first_name, per_hit.last_name
FROM per_hit
JOIN per_rbi ON per_hit.id = per_rbi.id
ORDER BY per_hit.id ASC;
```

This query finds players who provided strong value both in terms of hits and runs batted in compared with their salaries.

## 📤 Expected Output

Running each query against the provided `moneyball.db` produced the following results, matching the counts specified in the problem:

| File       | Columns | Rows   |
|------------|---------|--------|
| **1.sql**  | 2       | 17     |
| **2.sql**  | 2       | 17     |
| **3.sql**  | 2       | 13     |
| **4.sql**  | 3       | 50     |
| **5.sql**  | 1       | 3      |
| **6.sql**  | 2       | 5      |
| **7.sql**  | 2       | 1      |
| **8.sql**  | 1       | 1      |
| **9.sql**  | 2       | 5      |
| **10.sql** | 5       | 14,915 |
| **11.sql** | 3       | 10     |
| **12.sql** | 2       | 6      |

The completed queries successfully returned the expected number of rows and columns and passed the automated verification provided by CS50.

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Data-Driven Analysis** - I learned how SQL can be used not only for retrieving information but also for analyzing real-world datasets and supporting decision-making.
- **Relational Database Queries** - I strengthened my understanding of how multiple related tables can be combined to answer complex analytical questions.
- **JOIN Operations** - I improved my ability to connect player, team, salary, and performance data using relationships between tables.
- **Aggregate Functions** - I practiced using functions such as `AVG` and `SUM` to calculate statistics and compare groups of data.
- **Mathematical Calculations in SQL** - I learned how to perform calculations directly inside queries, such as determining dollars spent per hit or per RBI.
- **Aliases and Readable Queries** - I practiced using `AS` to create meaningful column names that make query results easier to understand.
- **Sorting Complex Results** - I improved my ability to use multiple sorting conditions with `ORDER BY` to handle situations where multiple records have equal values.
- **Filtering Large Datasets** - I learned how to efficiently narrow large datasets to find relevant information, such as the most valuable or cheapest players.
- **Subqueries** - I gained experience using nested queries to compare results across different calculations and identify players meeting multiple conditions.
- **Database Investigation** - I practiced exploring an unfamiliar database structure before writing analytical queries.
- **Testing and Verification** - I learned to test SQL queries incrementally, compare results with expected outputs, and use `check50` to verify correctness.
- **Submitting Work** - I reinforced the process of submitting completed assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 1: Moneyball](https://cs50.harvard.edu/sql/psets/1/moneyball/).

Narrative adapted from the book by Michael Lewis, *Moneyball: The Art of Winning an Unfair Game*. Data adapted from the Lahman Baseball Database, licensed under the Creative Commons Attribution-ShareAlike 3.0 Unported License.

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and using databases to uncover insights hidden within large datasets as part of the CS50 course.*