# CS50SQL - Problem Set 0: Normals

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to write a series of SQL queries against a database called `normals.db`, containing a single table named `normals`, to explore Climate Normal ocean temperature data collected by the National Oceanic and Atmospheric Administration (NOAA).

The dataset contains long-term average (30-year) ocean temperatures recorded at thousands of geographic coordinates around the world and at various depths, from the ocean surface down to 5500 meters. Each of the required SQL queries had to answer a specific question about normal ocean temperatures while returning only the data requested by the specification.

## 🎯 Objective

The main objectives of this task were to become familiar with:

- querying numerical and geographic datasets using SQL,
- filtering rows by latitude and longitude coordinates,
- retrieving values from different depth measurements,
- using aggregate functions such as `MIN`, `MAX`, `AVG`, and `COUNT`,
- rounding calculated values using `ROUND`,
- sorting query results with multiple `ORDER BY` conditions,
- limiting results with `LIMIT`,
- counting unique values using `DISTINCT`,
- writing custom SQL queries based on geographic constraints,
- validating SQL solutions using `check50` and submitting them with `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/0/normals.zip
   ```

2. Extracted the archive and removed the ZIP file:

   ```bash
   unzip normals.zip
   rm normals.zip
   ```

3. Navigated into the project directory:

   ```bash
   cd normals
   ```

4. Explored the provided database using `sqlite3` and inspected the `normals` table to understand its structure, including latitude, longitude, and ocean temperature measurements recorded at different depths.

5. Wrote each SQL query in its corresponding file (`1.sql` through `10.sql`) according to the assignment specification.

6. Tested each query individually inside SQLite using:

   ```bash
   .read FILENAME
   ```

7. Verified returned rows and columns against the expected outputs provided in the assignment.

8. Redirected query output to text files whenever necessary for easier inspection:

   ```bash
   cat FILENAME | sqlite3 normals.db > output.txt
   ```

9. Verified the correctness of all queries using:

   ```bash
   check50 cs50/problems/2024/sql/normals
   ```

10. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/normals
    ```

## 💻 Queries Written

**1.sql** — Normal ocean surface temperature in the Gulf of Maine (42.5° latitude, -69.5° longitude):

```sql
SELECT "0m"
FROM normals
WHERE latitude = 42.5
  AND longitude = -69.5;
```

**2.sql** — Normal temperature recorded by the deepest sensor (225m) at the same location:

```sql
SELECT "225m"
FROM normals
WHERE latitude = 42.5
  AND longitude = -69.5;
```

**3.sql** — Custom query retrieving temperatures at 0m, 100m, and 200m for a selected location:

```sql
SELECT "0m", "100m", "200m"
FROM normals
WHERE latitude = 10
  AND longitude = 70;
```

**4.sql** — Lowest normal ocean surface temperature:

```sql
SELECT MIN("0m")
FROM normals;
```

**5.sql** — Highest normal ocean surface temperature:

```sql
SELECT MAX("0m")
FROM normals;
```

**6.sql** — Ocean temperatures at 50 meters of depth within the Arabian Sea:

```sql
SELECT latitude, longitude, "50m"
FROM normals
WHERE latitude BETWEEN 0 AND 20
  AND longitude BETWEEN 55 AND 75;
```

**7.sql** — Average ocean surface temperature along the equator:

```sql
SELECT ROUND(AVG("0m"), 2)
AS "Average Equator Ocean Surface Temperature"
FROM normals
WHERE latitude BETWEEN -0.5 AND 0.5;
```

**8.sql** — Ten coldest ocean surface locations:

```sql
SELECT latitude, longitude, "0m"
FROM normals
ORDER BY "0m" ASC, latitude ASC
LIMIT 10;
```

**9.sql** — Ten warmest ocean surface locations:

```sql
SELECT latitude, longitude, "0m"
FROM normals
ORDER BY "0m" DESC, latitude ASC
LIMIT 10;
```

**10.sql** — Number of latitude values containing at least one observation:

```sql
SELECT COUNT(DISTINCT latitude)
FROM normals;
```

## 📤 Expected Output

Running each query against the provided `normals.db` database produced the following results, matching the assignment specification.

| File       | Columns | Rows   |
|------------|---------|--------|
| **1.sql**  | 1       | 1      |
| **2.sql**  | 1       | 1      |
| **3.sql**  | varies  | varies |
| **4.sql**  | 1       | 1      |
| **5.sql**  | 1       | 1      |
| **6.sql**  | 3       | 383    |
| **7.sql**  | 1       | 1      |
| **8.sql**  | 3       | 10     |
| **9.sql**  | 3       | 10     |
| **10.sql** | 1       | 1      |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Working with Geographic Data** - I learned how latitude and longitude coordinates can be queried to retrieve climate observations from specific locations around the world.
- **Analyzing Scientific Datasets** - I practiced exploring a real-world environmental database containing long-term climate observations collected by NOAA.
- **Aggregate Functions** - I strengthened my understanding of SQL aggregation using `MIN`, `MAX`, `AVG`, and `COUNT`, as well as how to combine them with `DISTINCT`.
- **Numerical Filtering** - I became more comfortable filtering ranges of numerical values using `BETWEEN`, particularly when working with geographic coordinates.
- **Sorting and Ranking** - I practiced ordering query results using multiple sorting conditions and selecting only the top records with `LIMIT`.
- **Data Presentation** - I learned how to improve query readability by assigning descriptive aliases to calculated columns and formatting averages using `ROUND`.
- **Database Exploration** - I gained additional experience inspecting database schemas and selecting only the columns needed from a wide table containing hundreds of measurements.
- **Testing and Verification** - I reinforced the habit of validating SQL queries incrementally, checking returned row counts, and verifying correctness with `check50`.
- **Scientific Data Interpretation** - Beyond SQL itself, I gained insight into how Climate Normals are used to establish long-term reference temperatures for Earth's oceans.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 0: Normals](https://cs50.harvard.edu/sql/psets/0/normals/).

Data retrieved from the **World Ocean Atlas 2023**, publicly available from the **National Oceanic and Atmospheric Administration (NOAA)**.

---

*This project demonstrates my understanding of fundamental SQL concepts, including querying scientific datasets, filtering geographic information, performing aggregate calculations, sorting results, and exploring relational databases using SQLite as part of Harvard University's CS50 SQL course.*