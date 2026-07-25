# CS50SQL - Problem Set 0: Cyberchase

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to write a series of SQL queries against a database called `cyberchase.db`, containing a single table named `episodes`, to answer a set of questions about the animated PBS educational series *Cyberchase*. The show follows Jackie, Matt, and Inez as they team up with Digit, a "cybird," to stop Hacker from taking over Cyberspace, teaching math, science, and problem-solving skills along the way.

Each of the 13 required queries had to be written in its own `.sql` file (`1.sql` through `13.sql`), returning only the data necessary to answer the corresponding question — no extra columns, no assumptions about row `id` values.

## 🎯 Objective

The main objectives of this task were to get familiar with:
- writing basic `SELECT` queries with `WHERE` clauses to filter rows,
- using comparison and logical operators (`=`, `AND`, `OR`, `IS NULL`) to express precise conditions,
- pattern matching with `LIKE` to search inside text columns,
- filtering date ranges using `BETWEEN`,
- aggregate functions such as `COUNT` and the `DISTINCT` keyword,
- sorting results with `ORDER BY`, in both ascending and descending order,
- designing an original query of my own involving a compound `WHERE` condition,
- using `sqlite3` from the command line to load and query a `.db` file,
- the tools provided by CS50 for verifying the correctness (`check50`) of the written queries, as well as submitting the solution (`submit50`).

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/0/cyberchase.zip
   ```

2. Unzipped the distribution code and removed the archive:

   ```bash
   unzip cyberchase.zip
   rm cyberchase.zip
   ```

3. Navigated into the newly created folder:

   ```bash
   cd cyberchase
   ```

4. Inspected the folder contents with `ls`, confirming the presence of `cyberchase.db` alongside the empty `1.sql` through `13.sql` files.

5. Opened the database with `sqlite3 cyberchase.db` to explore the `episodes` table and its columns (`id`, `season`, `episode_in_season`, `title`, `topic`, `air_date`, `production_code`) before writing any queries.

6. Wrote each query directly in its corresponding `.sql` file, one problem at a time.

7. Tested each query as it was written using:

   ```bash
   .read FILENAME
   ```

   run from inside the `sqlite3` prompt, to inspect the returned rows and columns.

8. Cross-checked row and column counts against the expected results listed in the problem specification (e.g., confirming `1.sql` returned exactly 26 rows and 1 column).

9. Where helpful, redirected query output to a text file for easier inspection:

   ```bash
   cat FILENAME | sqlite3 cyberchase.db > output.txt
   ```

10. Verified the correctness of all queries using the `check50` tool:

   ```bash
   check50 cs50/problems/2024/sql/cyberchase
   ```

11. Submitted the completed solution using the `submit50` tool:

   ```bash
   submit50 cs50/problems/2024/sql/cyberchase
   ```

## 💻 Queries Written

**1.sql** — Titles of all episodes in Season 1:

```sql
SELECT title FROM episodes WHERE season = 1;
```

**2.sql** — Season number and title of the first episode of every season:

```sql
SELECT season, title FROM episodes WHERE episode_in_season = 1;
```

**3.sql** — Production code for the episode "Hackerized!":

```sql
SELECT production_code FROM episodes WHERE title = "Hackerized!";
```

**4.sql** — Titles of episodes that do not yet have a listed topic:

```sql
SELECT title FROM episodes WHERE topic IS NULL;
```

**5.sql** — Title of the holiday episode that aired on December 31st, 2004:

```sql
SELECT title FROM episodes WHERE air_date = "2004-12-31";
```

**6.sql** — Titles of Season 6 (2008) episodes released early, in 2007:

```sql
SELECT title FROM episodes
WHERE season = 6 AND air_date BETWEEN "2007-01-01" AND "2007-12-31";
```

**7.sql** — Titles and topics of all episodes teaching fractions:

```sql
SELECT title, topic FROM episodes WHERE topic LIKE "%fractions%";
```

**8.sql** — Count of episodes released from 2018 to 2023, inclusive:

```sql
SELECT COUNT(*) FROM episodes
WHERE air_date BETWEEN "2018-01-01" AND "2023-12-31";
```

**9.sql** — Count of episodes released in Cyberchase's first 6 years, 2002 to 2007, inclusive:

```sql
SELECT COUNT(*) FROM episodes
WHERE air_date BETWEEN "2002-01-01" AND "2007-12-31";
```

**10.sql** — IDs, titles, and production codes of all episodes, ordered by production code:

```sql
SELECT id, title, production_code FROM episodes
ORDER BY production_code ASC;
```

**11.sql** — Titles of Season 5 episodes, in reverse alphabetical order:

```sql
SELECT title FROM episodes
WHERE season = 5
ORDER BY title DESC;
```

**12.sql** — Count of unique episode titles:

```sql
SELECT COUNT(DISTINCT title) FROM episodes;
```

**13.sql** — An original query of my choice, using a compound `WHERE` condition to find episodes that teach about money or budgeting:

```sql
SELECT title, topic FROM episodes
WHERE topic LIKE '%money%' OR topic LIKE "%budgeting%";
```

## 📤 Expected Output

Running each query against the provided `cyberchase.db` produced the following results, matching the counts specified in the problem:

| File       | Columns | Rows                  |
|------------|---------|-----------------------|
| **1.sql**  | 1       | 26                    |
| **2.sql**  | 2       | 14                    |
| **3.sql**  | 1       | 1                     |
| **4.sql**  | 1       | 26                    |
| **5.sql**  | 1       | 1                     |
| **6.sql**  | 1       | 2                     |
| **7.sql**  | 2       | 6                     |
| **8.sql**  | 1       | 1                     |
| **9.sql**  | 1       | 1                     |
| **10.sql** | 3       | 140                   |
| **11.sql** | 1       | 10                    |
| **12.sql** | 1       | 1                     |
| **13.sql** | 2       | varies (custom query) |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Basic Querying** - I practiced writing `SELECT` statements with `WHERE` clauses to filter rows on exact matches, `NULL` checks, and text patterns.
- **Pattern Matching** - I learned how to use `LIKE` with wildcards (`%`) to search for substrings within a column, such as finding topics that mention "fractions" or "money."
- **Date Filtering** - I practiced using `BETWEEN` to filter rows within a date range, which is especially useful for questions involving specific years or time windows.
- **Aggregate Functions** - I reinforced my understanding of `COUNT`, including how combining it with `DISTINCT` changes the result by counting only unique values.
- **Sorting Results** - I learned how `ORDER BY` can sort results in ascending (`ASC`, the default) or descending (`DESC`) order, and how this applies to both numeric and text columns.
- **Combining Conditions** - I practiced combining multiple conditions with `AND`/`OR` to express more precise, compound filters, both for the required exercises and for my own original query in `13.sql`.
- **Database Exploration** - I got hands-on experience opening a `.db` file with `sqlite3` and inspecting a table's schema and contents before writing queries against it.
- **Testing and Verification** - I practiced testing queries incrementally with `.read`, comparing row/column counts against expected results, and using `check50` to automatically verify correctness.
- **Submitting Work** - I learned how to properly submit a completed assignment using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 0: Cyberchase](https://cs50.harvard.edu/sql/psets/0/cyberchase/).

Data retrieved from [en.wikipedia.org/wiki/List_of_Cyberchase_episodes](https://en.wikipedia.org/wiki/List_of_Cyberchase_episodes).

---

*This project is part of my learning journey through the basics of databases and SQL as part of the CS50 course.*