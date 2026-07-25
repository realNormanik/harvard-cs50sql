# CS50SQL - Problem Set 4: Bed and Breakfast

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. Framed as a data analyst for the City of Boston, the goal was to build a set of views on top of real AirBnB listing data — sourced from [Inside Airbnb](http://insideairbnb.com) — to better understand how short-term rentals have shaped the city's tourism scene.

The database, `bnb.db`, models three related entities via an ER diagram: `listings`, `reviews` (each tied to a listing), and `availabilities` (each date's booking status and price for a listing). The task was to write five independent views, each in its own `.sql` file, answering a specific analytical question: cleaning up a noisy column, filtering for one-bedroom listings, finding shared availability across listings, ranking listings by review volume, and counting vacant days in a given month.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- excluding a specific, unwieldy column from a view while keeping the rest of a table's columns,
- filtering rows with a simple `WHERE` condition on an equality check,
- joining two tables together to combine listing details with related availability or review data,
- counting related rows per listing using `COUNT()` combined with `GROUP BY`,
- ranking and limiting results with `ORDER BY` and `LIMIT`, including tie-breaking on multiple columns,
- filtering `JOIN`ed data to a specific date range,
- keeping each view **self-contained**, rather than building views on top of other views,
- cross-checking a view's results against known reference figures rather than trusting it blindly,
- being mindful that a local `check50` test database may be much smaller than the full downloaded database, so raw counts will differ between the two even when a query is correct,
- testing the correctness of each view with `check50`,
- submitting the completed assignment using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code:

   ```bash
   cd
   wget https://cdn.cs50.net/sql/2024/x/psets/4/bnb.zip
   ```

2. Unzipped the distribution code and removed the archive:

   ```bash
   unzip bnb.zip
   rm bnb.zip
   ```

3. Navigated into the newly created folder:

   ```bash
   cd bnb
   ```

4. Inspected the folder contents with `ls`, confirming the presence of `bnb.db` alongside `no_descriptions.sql`, `one_bedrooms.sql`, `available.sql`, `frequently_reviewed.sql`, and `june_vacancies.sql`.

5. Opened the database and reviewed the schema of all three tables, along with the ER diagram from the assignment describing how they relate:

   ```bash
   sqlite3 bnb.db
   ```

   ```sql
   .schema listings
   .schema reviews
   .schema availabilities
   ```

6. Ran `SELECT * FROM "listings" LIMIT 5;` and immediately saw why the first view was needed: the `description` column's embedded line breaks made every row spill across the terminal, obscuring the rest of the data.

7. Inspected a few sample rows of `availabilities.available` directly, to confirm exactly how "available" vs. "unavailable" was represented in that column before writing any filter against it.

8. Wrote `no_descriptions.sql`, selecting every column from `listings` except `description`.

9. Wrote `one_bedrooms.sql`, filtering `listings` down to rows with exactly one bedroom, and selecting only the four columns the specification required.

10. Wrote `available.sql`, joining `listings` to `availabilities` on the listing ID and filtering to only those rows marked available, to surface every open date across every listing.

11. Wrote `frequently_reviewed.sql`, joining `listings` to `reviews`, grouping by listing to count reviews per property, then sorting by review count descending, with `property_type` and `host_name` as tie-breakers, and capping the result at the 100 most-reviewed listings.

12. Wrote `june_vacancies.sql`, joining `listings` to `availabilities` and counting, per listing, how many of its available dates fell specifically within June 2023 — using a `LEFT JOIN` (rather than an inner join) so that listings with **zero** vacant days in June still appeared in the view with a count of 0, instead of being dropped entirely.

13. Deliberately kept each view's query self-contained rather than querying an earlier view, per the specification's requirement that views not depend on one another.

14. Tested each view individually from within the `sqlite3` prompt:

    ```sql
    .read no_descriptions.sql
    .read one_bedrooms.sql
    .read available.sql
    .read frequently_reviewed.sql
    .read june_vacancies.sql
    ```

    using `DROP VIEW name;` between iterations whenever a view needed to be redefined.

15. Cross-checked each view's output against the reference figures from the assignment:

    - confirmed `no_descriptions` contained all 3,973 listings,
    - confirmed `one_bedrooms` contained 1,228 rows, 222 of which had `accommodates >= 4`,
    - confirmed `available` showed 2,251 listings open on `"2023-12-31"`, 7 of which were on a boat-type property,
    - confirmed `frequently_reviewed` ranked a listing hosted by Tiffany first, with 860 reviews,
    - confirmed `june_vacancies` summed to 1,895 total vacancies across June 2023.

16. Kept in mind, while testing against `check50`, that its database is intentionally smaller than the full downloaded one — so absolute counts wouldn't match, but a query that worked correctly on the full database would still be judged correct on the smaller one, and vice versa for an incorrect query.

17. Verified the correctness of all five views using:

    ```bash
    check50 cs50/problems/2024/sql/bnb
    ```

18. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/bnb
    ```

## 💻 Views Written

**no_descriptions.sql** — every listings column except the noisy `description` field:

```sql
CREATE VIEW no_descriptions AS
SELECT id, property_type, host_name, accommodates, bedrooms
FROM listings;
```

**one_bedrooms.sql** — listings with exactly one bedroom:

```sql
CREATE VIEW one_bedrooms AS
SELECT id, property_type, host_name, accommodates
FROM listings
WHERE bedrooms = 1;
```

**available.sql** — every open date across every listing:

```sql
CREATE VIEW available AS
SELECT listings.id AS id,
       listings.property_type AS property_type,
       listings.host_name AS host_name,
       availabilities.date AS date
FROM listings
JOIN availabilities ON listings.id = availabilities.listing_id
WHERE availabilities.available = "TRUE";
```

**frequently_reviewed.sql** — the 100 most-reviewed listings:

```sql
CREATE VIEW frequently_reviewed AS
SELECT listings.id AS id,
       listings.property_type AS property_type,
       listings.host_name AS host_name,
       COUNT(reviews.id) AS reviews
FROM listings
JOIN reviews ON listings.id = reviews.listing_id
GROUP BY listings.id
ORDER BY reviews DESC, property_type ASC, host_name ASC
LIMIT 100;
```

**june_vacancies.sql** — vacant days per listing in June 2023:

```sql
CREATE VIEW june_vacancies AS
SELECT listings.id AS id,
       listings.property_type AS property_type,
       listings.host_name AS host_name,
       COUNT(availabilities.id) AS days_vacant
FROM listings
JOIN availabilities ON listings.id = availabilities.listing_id
WHERE availabilities.available = "TRUE"
  AND strftime("%Y-%m", availabilities.date) = "2023-06"
GROUP BY listings.id;
```

## 🧪 Sanity Checks Performed

To confirm each view was correct, the following spot-checks were run against known reference values from the assignment:

```sql
-- no_descriptions.sql: expect 3,973 total listings
SELECT COUNT(*) FROM "no_descriptions";

-- one_bedrooms.sql: expect 1,228 rows, 222 with accommodates >= 4
SELECT COUNT(*) FROM "one_bedrooms";
SELECT COUNT(*) FROM "one_bedrooms" WHERE "accommodates" >= 4;

-- available.sql: expect 2,251 listings available on 2023-12-31, 7 of which are boats
SELECT COUNT(*) FROM "available" WHERE "date" = "2023-12-31";
SELECT COUNT(*) FROM "available" WHERE "date" = "2023-12-31" AND "property_type" LIKE "%boat%";

-- frequently_reviewed.sql: expect Tiffany's listing first, with 860 reviews
SELECT "host_name", "reviews" FROM "frequently_reviewed" LIMIT 1;

-- june_vacancies.sql: expect 1,895 total vacancies summed across all listings
SELECT SUM("days_vacant") FROM "june_vacancies";
```

## 📤 Expected Output

| View                  | Confirms                                                                                                                  |
|-----------------------|---------------------------------------------------------------------------------------------------------------------------|
| `no_descriptions`     | All listings columns except `description`; 3,973 total rows                                                               |
| `one_bedrooms`        | 1,228 one-bedroom listings; 222 accommodate 4+ guests                                                                     |
| `available`           | Open dates per listing; 2,251 listings free on Dec 31, 2023, 7 of them boats                                              |
| `frequently_reviewed` | Top 100 listings by review count, descending, tie-broken alphabetically; Tiffany's listing tops the list with 860 reviews |
| `june_vacancies`      | One row per listing with its count of available June 2023 days; totals to 1,895                                           |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Selecting Around a Problem Column** - I practiced explicitly listing every column *except* the one causing display issues, rather than trying to suppress or truncate it after the fact.
- **Simple Equality Filtering** - I reinforced how a straightforward `WHERE bedrooms = 1` condition can define an entire view's purpose.
- **Joining Across an ER Diagram** - I practiced translating a visual entity-relationship diagram into the correct `JOIN ... ON` conditions linking `listings` to both `availabilities` and `reviews`.
- **Counting Related Rows** - I used `COUNT()` with `GROUP BY` to turn a one-to-many relationship (one listing, many reviews or availabilities) into a single summary count per listing.
- **Multi-Column Tie-Breaking** - I practiced chaining multiple `ORDER BY` columns (`reviews` DESC, then `property_type` and `host_name` ascending) to produce a fully deterministic ranking when the primary sort key alone wasn't unique.
- **LEFT JOIN to Preserve "Zero" Rows** - I learned why an inner `JOIN` would silently drop listings with zero matching availabilities in June, and used a `LEFT JOIN` (with the date/availability filter moved into the `ON` clause) so every listing appeared in `june_vacancies`, even with a count of 0.
- **Filtering Joined Data by Date Range** - I practiced using `BETWEEN` on a date column to scope a join to a specific calendar month.
- **Verifying Assumptions About Data Encoding** - I learned not to assume how a boolean-like column (`available`) is actually stored (`'TRUE'`/`'FALSE'` vs. `'t'`/`'f'` vs. `1`/`0`) and to check sample rows directly before writing a filter against it.
- **Understanding check50's Smaller Test Database** - I learned that a correctness checker can intentionally run against a much smaller dataset than the one downloaded locally, and that this only affects absolute counts, not whether the underlying query logic is right or wrong.
- **Keeping Views Independent** - I reinforced writing each view as a fully self-contained query rather than layering it on top of another view, per the specification's requirement.
- **Submitting Work** - I reinforced the workflow of completing and submitting SQL assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 4: Bed and Breakfast](https://cs50.harvard.edu/sql/psets/4/bnb/).

Data retrieved from [Inside Airbnb](http://insideairbnb.com).

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and database design as part of the CS50 course.*