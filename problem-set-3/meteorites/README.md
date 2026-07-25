# CS50SQL - Problem Set 3: Meteorites

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to act as a data engineer at NASA, importing a real-world CSV of historical meteorite landings — sourced from [NASA's Open Data Portal](https://data.nasa.gov/dataset/meteorite-landings) — into a clean, well-structured SQLite database.

Unlike Problem Set 2, this task wasn't about designing a schema from a conversation, but about **data cleaning**: taking a messy CSV with missing values, unrounded decimals, irrelevant columns, and a "Relict" category that shouldn't be included, and producing a tidy `meteorites` table, correctly sorted and re-numbered, ready for analysis by other engineers. All import and cleaning statements were written in a single `import.sql` file inside a `meteorites` folder, with a separate `inserts.sql` file used to spot-check the result.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- controlling `sqlite3`'s import behavior with dot-commands (`.bail`, `.mode`),
- importing an external CSV file into SQLite using `.import`, letting SQLite infer a staging table's columns directly from the CSV header,
- cleaning data **inline**, inside a single `SELECT`, rather than through a series of separate `UPDATE` statements,
- converting empty CSV values into proper SQL `NULL`s with `NULLIF`,
- trimming stray whitespace from text fields before treating them as numbers,
- casting text to a numeric type and rounding it to a fixed precision in one expression,
- filtering out unwanted rows directly inside an `INSERT ... SELECT`,
- controlling row order and having SQLite auto-assign new primary keys during that transfer,
- dropping a temporary table once it's no longer needed,
- writing separate, read-only sanity-check queries to verify a cleaning pipeline's output,
- testing the correctness of the cleaning pipeline with `check50`,
- submitting the completed assignment using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code:

   ```bash
   cd
   wget https://cdn.cs50.net/sql/2024/x/psets/3/meteorites.zip
   ```

2. Unzipped the distribution code and removed the archive:

   ```bash
   unzip meteorites.zip
   rm meteorites.zip
   ```

3. Navigated into the newly created folder:

   ```bash
   cd meteorites
   ```

4. Inspected the folder contents with `ls`, confirming the presence of `meteorites.csv` alongside the (initially empty) `import.sql` file.

5. Opened `meteorites.csv` to inspect its columns and spot messiness up front: some columns weren't needed for the final table at all, `mass`, `year`, `lat`, and `long` had empty (and sometimes whitespace-padded) values scattered throughout, decimal values weren't rounded, and a `nametype` column marked some rows as `"Relict"`.

6. Rather than hand-writing a `CREATE TABLE` for the staging table, set `.mode csv` and let `.import` create `temp_meteorites` automatically, inferring its columns directly from the CSV's header row. Added `.bail on` first, so the script stops immediately if any statement fails instead of silently continuing.

7. Ran the import early, before writing any cleaning logic, to check that the raw data landed correctly:

   ```bash
   cat import.sql | sqlite3 meteorites.db
   ```

   ```sql
   SELECT * FROM "temp_meteorites" LIMIT 10;
   ```

8. Defined the final `meteorites` table with exactly the eight required columns, an auto-incrementing `id` as its primary key, `NOT NULL` on `name`, `class`, and `discovery`, and a `CHECK` constraint restricting `discovery` to `'Fell'` or `'Found'`.

9. Instead of cleaning `temp_meteorites` in place with a series of `UPDATE` statements, did all the cleaning **inline**, inside the `SELECT` that feeds the final `INSERT`:

   - `TRIM(...)` to strip any stray whitespace from `mass`, `year`, `lat`, and `long` before treating them as numbers,
   - `NULLIF(TRIM(...), '')` to turn any now-trimmed empty string into a real `NULL`, since `.import` loads blank CSV fields as empty strings rather than `NULL`,
   - `CAST(... AS REAL)` to convert the cleaned text into a numeric type for `mass`, `lat`, and `long`,
   - `ROUND(..., 2)` wrapped around each cast, rounding `mass`, `lat`, and `long` to the nearest hundredth in a single expression.

10. Filtered out `"Relict"` meteorites directly in the `WHERE` clause of the same `INSERT ... SELECT`, rather than deleting them from the staging table beforehand.

11. Ordered the same `SELECT` by `year` ascending, then by `name` alphabetically, so that letting SQLite auto-assign the primary key (since no `id` was included in the `INSERT`'s column list) produced IDs in exactly the order required by the specification.

12. Dropped `temp_meteorites` at the end of `import.sql`, once it was no longer needed.

13. Repeatedly re-tested the whole pipeline from scratch, since `import.sql` needed to work against a **fresh** database every time:

    ```bash
    rm meteorites.db
    cat import.sql | sqlite3 meteorites.db
    ```

14. Wrote a separate `inserts.sql` file containing read-only queries to spot-check the result without modifying `import.sql` itself: reviewing the final schema, previewing the first ten rows in `id` order, counting how many rows had a `NULL` mass, counting the total number of rows, and previewing rows where `mass` was populated.

15. Ran the checks with:

    ```bash
    cat inserts.sql | sqlite3 meteorites.db
    ```

    confirming NULLs appeared where the CSV had blanks, decimals were rounded, `"Relict"` rows were absent, and rows were sorted and numbered correctly.

16. Verified the correctness of the cleaning pipeline using:

    ```bash
    check50 cs50/problems/2024/sql/meteorites
    ```

17. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/meteorites
    ```

## 💻 Code Written

**import.sql** — importing and cleaning the meteorite data in a single pass:

```sql
.bail on
.mode csv
.import meteorites.csv temp_meteorites

CREATE TABLE "meteorites" (
    "id" INTEGER,
    "name" TEXT NOT NULL,
    "class" TEXT NOT NULL,
    "mass" NUMERIC,
    "discovery" TEXT NOT NULL CHECK("discovery" IN ("Fell", "Found")),
    "year" NUMERIC,
    "lat" NUMERIC,
    "long" NUMERIC,
    PRIMARY KEY("id")
);

INSERT INTO "meteorites" ("name", "class", "mass", "discovery", "year", "lat", "long")
SELECT
    "name",
    "class",
    ROUND(CAST(NULLIF(TRIM("mass"), '') AS REAL), 2),
    "discovery",
    NULLIF(TRIM("year"), ''),
    ROUND(CAST(NULLIF(TRIM("lat"), '') AS REAL), 2),
    ROUND(CAST(NULLIF(TRIM("long"), '') AS REAL), 2)
FROM "temp_meteorites"
WHERE "nametype" != 'Relict'
ORDER BY "year" ASC, "name" ASC;

DROP TABLE "temp_meteorites";
```

**inserts.sql** — read-only sanity checks run against the finished database:

```sql
.schema meteorites

SELECT "id", "name", "year" FROM "meteorites" ORDER BY "id" LIMIT 10;

SELECT COUNT(*) FROM "meteorites" WHERE "mass" IS NULL;

SELECT COUNT(*) FROM "meteorites";

SELECT "mass", "lat", "long" FROM "meteorites" WHERE "mass" IS NOT NULL LIMIT 10;
```

## 🧪 What the Checks in `inserts.sql` Confirm

| Query                                                            | What it verifies                                                                                          |
|------------------------------------------------------------------|-----------------------------------------------------------------------------------------------------------|
| `.schema meteorites`                                             | The final table's structure matches the specification exactly (column names, types, constraints).         |
| `SELECT "id", "name", "year" ... ORDER BY "id" LIMIT 10`         | IDs start at 1 and increase in the same order as `year` (then `name`), confirming the `ORDER BY` in the `INSERT` correctly drove primary-key assignment.      |
| `SELECT COUNT(*) WHERE "mass" IS NULL`                           | Empty `mass` values from the CSV were converted to real `NULL`s rather than left as empty strings or `0`. |
| `SELECT COUNT(*) FROM "meteorites"`                              |                   The total row count reflects the CSV **minus** every `"Relict"` entry.                  |
| `SELECT "mass", "lat", "long" WHERE "mass" IS NOT NULL LIMIT 10` |                     Populated decimal values are rounded to exactly two decimal places.                   |

## 📤 Expected Output

Running `import.sql` against a fresh database produced a `meteorites` table where:

| Check                                        | Result                                                      |
|----------------------------------------------|-------------------------------------------------------------|
| Missing `mass`, `year`, `lat`, `long` values | Represented as `NULL`, not empty or whitespace-only strings |
| Decimal columns (`mass`, `lat`, `long`)      | Rounded to the nearest hundredth                            |
| `nametype = 'Relict'` rows                   | Fully excluded                                              |
| Row order                                    | Oldest `year` first, ties broken alphabetically by `name`   |
| `id` values                                  | Auto-assigned starting at 1, matching the sort order above  |
| Extra CSV columns (e.g. `nametype`)          | Not present in the final table                              |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **SQLite Dot-Commands for Imports** - I practiced using `.mode csv` and `.import` together, and learned that `.import` will auto-create a destination table (with `TEXT` columns matching the CSV header) if that table doesn't already exist — an alternative to hand-writing a staging schema.
- **Failing Fast** - I learned that `.bail on` stops a script at its first error, which is safer than letting later statements run against a database that's already in a broken, half-imported state.
- **Cleaning Inline vs. Cleaning in Place** - I saw that data cleaning doesn't have to happen through a sequence of `UPDATE` statements against a staging table; it can just as well happen inside the `SELECT` of an `INSERT ... SELECT`, computing the cleaned value at transfer time instead of mutating the staging data first.
- **NULLIF for Turning Blanks into NULLs** - I learned to use `NULLIF(expression, '')` as a compact way to convert an empty string into `NULL`, instead of writing a separate conditional `UPDATE`.
- **Trimming Before Casting** - I reinforced why `TRIM()` matters before `CAST(... AS REAL)`: stray leading or trailing whitespace in a CSV field can otherwise interfere with a clean numeric conversion.
- **Composable Expressions** - I practiced nesting `TRIM`, `NULLIF`, `CAST`, and `ROUND` into a single expression per column, rather than spreading the same cleaning logic across several statements.
- **Filtering During Transfer** - I combined a `WHERE` clause with `INSERT INTO ... SELECT` to exclude unwanted rows (`"Relict"` entries) while moving data between tables.
- **Controlling Auto-Generated Keys via Sort Order** - I confirmed that when a target table has an `INTEGER PRIMARY KEY` and no explicit `id` is provided in an `INSERT ... SELECT`, SQLite assigns new IDs in the order the rows are selected — meaning `ORDER BY` before the transfer directly determines the final ID assignment.
- **Separating Cleaning From Verification** - I learned to keep the cleaning pipeline (`import.sql`) and its verification queries (`inserts.sql`) in separate files, so re-running checks never risks accidentally re-running (and duplicating) the import itself.
- **Iterative, Idempotent Testing** - I practiced deleting and rebuilding the database from scratch (`rm meteorites.db`) after every change, to guarantee `import.sql` worked correctly from a clean state rather than relying on leftover manual fixes.
- **Submitting Work** - I reinforced the workflow of completing and submitting SQL assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 3: Meteorites](https://cs50.harvard.edu/sql/psets/3/meteorites/).

Meteorite data retrieved from [NASA's Open Data Portal](https://data.nasa.gov/dataset/meteorite-landings).

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and database design as part of the CS50 course.*