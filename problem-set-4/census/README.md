# CS50SQL - Problem Set 4: Census Taker

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. Framed as working for the Nepali government, the goal was to take a single, raw `census` table — real data on families, households, and population sourced from [Open Data Nepal](https://opendatanepal.com) - and process it into a set of **views** that make common government record-keeping questions easy to answer.

Unlike previous problem sets, the task wasn't about designing tables or cleaning raw data, but about building a small **reporting layer** on top of an existing table: four independent views, each written in its own `.sql` file, that summarize the census data from a different angle (rural localities, national totals, per-district totals, and districts ranked by population).

## 🎯 Objective

The main objectives of this task were to get familiar with:

- creating and dropping views with `CREATE VIEW` and `DROP VIEW`,
- filtering rows by a substring match using `LIKE`,
- aggregating an entire table into a single summary row using `SUM()` with no `GROUP BY`,
- aggregating a table into one row per category using `SUM()` combined with `GROUP BY`,
- sorting aggregated results with `ORDER BY` to surface the largest values first,
- keeping each view **self-contained**, rather than building views on top of other views,
- validating a view's output against known, expected figures rather than trusting it blindly,
- testing the correctness of each view with `check50`,
- submitting the completed assignment using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code:

   ```bash
   cd
   wget https://cdn.cs50.net/sql/2024/x/psets/4/census.zip
   ```

2. Unzipped the distribution code and removed the archive:

   ```bash
   unzip census.zip
   rm census.zip
   ```

3. Navigated into the newly created folder:

   ```bash
   cd census
   ```

4. Inspected the folder contents with `ls`, confirming the presence of `census.db` alongside the `rural.sql`, `total.sql`, `by_district.sql`, and `most_populated.sql` files.

5. Opened the database and reviewed the single `census` table's schema and a sample of its rows:

   ```bash
   sqlite3 census.db
   ```

   ```sql
   .schema census
   SELECT * FROM "census" LIMIT 5;
   ```

   confirming the columns `id`, `district`, `locality`, `families`, `households`, `population`, `male`, and `female`.

6. Wrote `rural.sql`, filtering the `census` table for any record whose locality name contained `"rural"`, and kept every original column so the view could stand in for the base table when needed.

7. Wrote `total.sql`, summing each numeric column across the **entire** table with no `GROUP BY`, producing a single national-totals row.

8. Wrote `by_district.sql`, summing the same numeric columns but this time with `GROUP BY "district"`, producing one row per district.

9. Wrote `most_populated.sql`, reusing the same aggregation as `by_district.sql` but adding `ORDER BY "population" DESC`, so the most populated district appeared first.

10. Deliberately kept each view's query self-contained rather than querying an earlier view (e.g., `most_populated` doesn't select from `by_district`), per the specification's requirement that views not depend on one another.

11. Tested each view individually from within the `sqlite3` prompt:

    ```sql
    .read rural.sql
    .read total.sql
    .read by_district.sql
    .read most_populated.sql
    ```

    using `DROP VIEW name;` between iterations whenever a view needed to be redefined.

12. Cross-checked each view's output against the known reference figures from the assignment:

    - confirmed `rural` contained 461 records totaling 2,229,834 families,
    - confirmed `total` reported 5,642,674 households nationwide,
    - confirmed `by_district` showed the Mustang district with the second-lowest family count, 3,751,
    - confirmed `most_populated` ranked Kathmandu first, with 275,806 households.

13. Verified the correctness of all four views using:

    ```bash
    check50 cs50/problems/2024/sql/census
    ```

14. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/census
    ```

## 💻 Views Written

**rural.sql** — every census record belonging to a rural locality, with all original columns preserved:

```sql
CREATE VIEW rural AS
SELECT *
FROM census
WHERE locality LIKE "%rural%";
```

**total.sql** — a single row summing every numeric column across the whole country:

```sql
CREATE VIEW total AS
SELECT
    SUM(families) AS families,
    SUM(households) AS households,
    SUM(population) AS population,
    SUM(male) AS male,
    SUM(female) AS female
FROM census;
```

**by_district.sql** — one row per district, summing every numeric column within that district:

```sql
CREATE VIEW by_district AS
SELECT
    district,
    SUM(families) AS families,
    SUM(households) AS households,
    SUM(population) AS population,
    SUM(male) AS male,
    SUM(female) AS female
FROM census
GROUP BY district;
```

**most_populated.sql** — the same per-district totals, ranked from most to least populated:

```sql
CREATE VIEW most_populated AS
SELECT
    district,
    SUM(families) AS families,
    SUM(households) AS households,
    SUM(population) AS population,
    SUM(male) AS male,
    SUM(female) AS female
FROM census
GROUP BY district
ORDER BY population DESC;
```

## 📤 Expected Output

| View             | Confirms                                                                             |
|------------------|--------------------------------------------------------------------------------------|
| `rural`          | 461 records, totaling 2,229,834 families, all original `census` columns present      |
| `total`          | A single row with nationwide sums, including 5,642,674 households                    |
| `by_district`    | One row per district; Mustang correctly shows 3,751 families (second-lowest)         |
| `most_populated` | Districts ranked by population, descending; Kathmandu first, with 275,806 households |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Views as a Reporting Layer** - I practiced using `CREATE VIEW` to package a query as a reusable, named object, so downstream users can query it just like a table without re-deriving the same aggregation every time.
- **Substring Filtering with LIKE** - I reinforced how `LIKE '%text%'` matches any row containing a substring anywhere within a column, which was essential for identifying rural localities by name.
- **Aggregating Without GROUP BY** - I learned that `SUM()` (or any aggregate function) applied with no `GROUP BY` collapses an entire table into a single summary row, which is exactly what a "grand total" view needs.
- **Aggregating With GROUP BY** - I reinforced how adding `GROUP BY` to the same aggregate functions instead produces one summary row per distinct value of the grouping column.
- **Sorting Aggregated Results** - I practiced applying `ORDER BY` to the output of a `GROUP BY` query, to rank districts by a computed total rather than a raw column.
- **Keeping Views Independent** - I learned why views that depend on other views can become fragile (a change or drop upstream breaks everything downstream), and practiced writing each view as a fully self-contained query instead.
- **Validating Against Known Figures** - Since `check50` alone doesn't teach *why* a query works, I practiced cross-checking each view's output against reference numbers provided in the assignment, building confidence the aggregation logic was correct rather than just passing tests.
- **Iterating with DROP VIEW** - I used `DROP VIEW name;` to redefine a view cleanly while testing, rather than accumulating conflicting view definitions in the same database.
- **Submitting Work** - I reinforced the workflow of completing and submitting SQL assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 4: Census Taker](https://cs50.harvard.edu/sql/psets/4/census/).

Data retrieved from [Open Data Nepal](https://opendatanepal.com).

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and database design as part of the CS50 course.*