# CS50SQL – Problem Set 0: 36 Views

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to write a series of SQL queries against a database called `views.db`, containing a single table named `views`, to analyze a collection of **72 Japanese woodblock prints** created by **Katsushika Hokusai** and **Utagawa Hiroshige**.

Besides traditional metadata such as print titles and artists, the database also contains numerical image analysis metrics including **average color**, **brightness**, **contrast**, and **entropy**. Each SQL query explores different aspects of these artworks by combining textual information with computational image statistics.

## 🎯 Objective

The main objectives of this task were to become familiar with:

- querying artwork metadata using SQL,
- filtering text using pattern matching with `LIKE`,
- calculating aggregate statistics with `COUNT`, `AVG`, and `MAX`,
- formatting numerical results using `ROUND`,
- sorting results using `ORDER BY`,
- limiting returned rows with `LIMIT`,
- renaming output columns using `AS`,
- designing an original SQL query,
- validating SQL solutions using `check50` and submitting them with `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/0/views.zip
   ```

2. Extracted the archive and removed the ZIP file:

   ```bash
   unzip views.zip
   rm views.zip
   ```

3. Navigated into the project directory:

   ```bash
   cd views
   ```

4. Opened the database with `sqlite3` and explored the `views` table to understand its schema, including artwork titles, artists, and image analysis metrics such as brightness, contrast, entropy, and average color.

5. Wrote each SQL query in its corresponding file (`1.sql` through `10.sql`) according to the assignment requirements.

6. Tested every query individually using:

   ```bash
   .read FILENAME
   ```

7. Compared the returned rows and columns against the expected outputs provided in the assignment specification.

8. Redirected query results to text files whenever necessary:

   ```bash
   cat FILENAME | sqlite3 views.db > output.txt
   ```

9. Verified the correctness of all required queries using:

   ```bash
   check50 cs50/problems/2024/sql/views
   ```

10. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/views
    ```

## 💻 Queries Written

**1.sql** — Japanese and English titles of every print:

```sql
SELECT japanese_title, english_title
FROM views;
```

**2.sql** — Average colors of Hokusai prints whose English title contains "river":

```sql
SELECT average_color
FROM views
WHERE artist = "Hokusai"
  AND english_title LIKE "%river%";
```

**3.sql** — Number of Hokusai prints containing "Fuji" in the English title:

```sql
SELECT COUNT(*)
FROM views
WHERE artist = "Hokusai"
  AND english_title LIKE "%Fuji%";
```

**4.sql** — Number of Hiroshige prints referring to the "Eastern Capital":

```sql
SELECT COUNT(*)
FROM views
WHERE artist = "Hiroshige"
  AND english_title LIKE "%Eastern Capital%";
```

**5.sql** — Highest contrast value among Hokusai prints:

```sql
SELECT MAX(contrast) AS "Maximum Contrast"
FROM views
WHERE artist = "Hokusai";
```

**6.sql** — Average entropy of Hiroshige prints:

```sql
SELECT ROUND(AVG(entropy), 2) AS "Hiroshige Average Entropy"
FROM views
WHERE artist = "Hiroshige";
```

**7.sql** — Five brightest prints by Hiroshige:

```sql
SELECT english_title
FROM views
WHERE artist = "Hiroshige"
ORDER BY brightness DESC
LIMIT 5;
```

**8.sql** — Five Hokusai prints with the lowest contrast:

```sql
SELECT english_title
FROM views
WHERE artist = "Hokusai"
ORDER BY contrast ASC
LIMIT 5;
```

**9.sql** — Brightest print in the database:

```sql
SELECT english_title, artist
FROM views
ORDER BY brightness DESC
LIMIT 1;
```

**10.sql** — Original query of my choice using aliases, filtering, and sorting:

```sql
SELECT english_title, brightness AS "Brightness Level"
FROM views
WHERE artist = "Hokusai"
ORDER BY brightness ASC;
```

## 📤 Expected Output

Running each query against the provided `views.db` database produced the following results, matching the assignment specification.

| File       | Columns | Rows   |
|------------|---------|--------|
| **1.sql**  | 2       | 26     |
| **2.sql**  | 1       | 14     |
| **3.sql**  | 1       | 1      |
| **4.sql**  | 1       | 26     |
| **5.sql**  | 1       | 1      |
| **6.sql**  | 1       | 2      |
| **7.sql**  | 1       | 6      |
| **8.sql**  | 1       | 1      |
| **9.sql**  | 2       | 1      |
| **10.sql** | varies  | varies |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Working with Cultural Datasets** – I learned how SQL can be applied to analyze collections of artwork rather than traditional business or scientific data.
- **Pattern Matching** – I practiced using the `LIKE` operator to search for specific words and phrases within artwork titles.
- **Aggregate Functions** – I strengthened my understanding of SQL aggregation using `COUNT`, `AVG`, and `MAX` to summarize image analysis statistics.
- **Sorting and Ranking** – I learned how to rank records by numerical values such as brightness, contrast, and entropy using `ORDER BY` and `LIMIT`.
- **Column Aliases** – I practiced renaming calculated columns with `AS` to improve the readability of query outputs.
- **Image Metadata Analysis** – I gained insight into how computational image metrics such as brightness, contrast, average color, and entropy can be queried and analyzed using SQL.
- **Database Exploration** – I continued developing the habit of exploring an unfamiliar database schema before writing SQL queries.
- **Testing and Verification** – I reinforced an effective SQL workflow by testing queries incrementally, validating expected outputs, and using `check50` to verify correctness.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University – [Problem Set 0: 36 Views](https://cs50.harvard.edu/sql/psets/0/views/).

Images and titles of prints were retrieved from:

- https://en.wikipedia.org/wiki/Thirty-six_Views_of_Mount_Fuji
- https://en.wikipedia.org/wiki/Thirty-six_Views_of_Mount_Fuji_(Hiroshige)

---

*This project demonstrates my understanding of fundamental SQL concepts, including filtering, pattern matching, aggregation, sorting, and querying artwork metadata using SQLite as part of Harvard University's CS50 SQL course.*