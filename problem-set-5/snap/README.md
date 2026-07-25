# CS50SQL - Problem Set 5: In a Snap

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The objective was to write a series of optimized SQL queries against a database called `snap.db`, which simulates the backend of a photo messaging application similar to Snapchat.

The database stores information about users, friendships, and messages exchanged between users. Unlike previous SQL assignments focused solely on correctness, this problem also emphasized **query performance**. Each solution was required to make effective use of existing database indexes, ensuring that frequently executed queries could scale efficiently to support thousands of users communicating in real time.

Each of the five required queries had to be written in its own `.sql` file (`1.sql` through `5.sql`). In addition to returning the correct results, every query had to utilize the index specified in the assignment, verified using SQLite's `EXPLAIN QUERY PLAN` command.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- querying relational databases efficiently,
- understanding how database indexes improve query performance,
- verifying query execution plans using `EXPLAIN QUERY PLAN`,
- filtering records with `WHERE` clauses,
- grouping data using `GROUP BY`,
- calculating aggregate values with `COUNT`,
- sorting results using `ORDER BY`,
- limiting results with `LIMIT`,
- combining result sets using `INTERSECT`,
- writing subqueries to retrieve related data,
- working with automatically created primary-key indexes,
- optimizing SQL queries for real-world applications,
- testing query correctness with `check50`,
- submitting completed work using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/5/snap.zip
   ```

2. Unzipped the archive and removed the downloaded ZIP file:

   ```bash
   unzip snap.zip
   rm snap.zip
   ```

3. Navigated into the project directory:

   ```bash
   cd snap
   ```

4. Verified the project files using `ls`, confirming the presence of `snap.db` together with the empty `1.sql` through `5.sql` files.

5. Opened the database using:

   ```bash
   sqlite3 snap.db
   ```

6. Explored the database schema and relationships between the following tables:

   - `users`
   - `friends`
   - `messages`

7. Examined the available indexes and analyzed how they could be used to optimize each query.

8. Implemented each required SQL query in its corresponding `.sql` file.

9. Tested every query interactively using:

   ```bash
   .read FILENAME
   ```

10. Verified that each query utilized the required index by executing:

```sql
EXPLAIN QUERY PLAN
```

11. Confirmed the correctness of all queries using:

```bash
check50 cs50/problems/2024/sql/snap
```

12. Submitted the completed assignment using:

```bash
submit50 cs50/problems/2024/sql/snap
```

## 💻 Queries Written

**1.sql** — Usernames of users who logged in since January 1, 2024:

```sql
SELECT username
FROM users
WHERE last_login_date >= "2024-01-01";
```

**2.sql** — Expiration timestamp of the message with ID 151:

```sql
SELECT expires_timestamp
FROM messages
WHERE id = 151;
```

**3.sql** — IDs of the three users who receive the most messages from `creativewisdom377`:

```sql
SELECT to_user_id
FROM messages
WHERE from_user_id = (
    SELECT id
    FROM users
    WHERE username = "creativewisdom377"
)
GROUP BY to_user_id
ORDER BY COUNT(*) DESC
LIMIT 3;
```

**4.sql** — Username of the user who has received the highest number of messages:

```sql
SELECT username
FROM users
WHERE id = (
    SELECT to_user_id
    FROM messages
    GROUP BY to_user_id
    ORDER BY COUNT(*) DESC
    LIMIT 1
);
```

**5.sql** — User IDs of the mutual friends shared by `lovelytrust487` and `exceptionalinspiration482`:

```sql
SELECT friend_id
FROM friends
WHERE user_id = (
    SELECT id
    FROM users
    WHERE username = "lovelytrust487"
)

INTERSECT

SELECT friend_id
FROM friends
WHERE user_id = (
    SELECT id
    FROM users
    WHERE username = "exceptionalinspiration482"
);
```

## 📤 Expected Output

Running each query against the provided `snap.db` returns the data requested in the assignment while utilizing the required database indexes.

| File      | Description                                                  |
|-----------|--------------------------------------------------------------|
| **1.sql** | Usernames of users active since 2024-01-01                   |
| **2.sql** | Expiration timestamp of message ID 151                       |
| **3.sql** | Top three recipients of messages sent by `creativewisdom377` |
| **4.sql** | Username of the most popular recipient                       |
| **5.sql** | User IDs of mutual friends between two specified users       |

Each query was additionally verified using **EXPLAIN QUERY PLAN** to ensure the required indexes were used during execution, satisfying both the correctness and performance requirements of the assignment.

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Database Indexes** - I learned how indexes significantly improve query performance by reducing the amount of data SQLite must scan.
- **Query Optimization** - I practiced writing SQL queries that are not only correct but also efficient enough for applications handling thousands of users.
- **EXPLAIN QUERY PLAN** - I learned how to analyze SQLite's execution plans to verify whether queries utilize indexes or perform unnecessary table scans.
- **Primary Key Indexes** - I gained a better understanding of SQLite's automatically generated indexes for primary keys and how they contribute to efficient lookups.
- **Aggregate Queries** - I reinforced my understanding of `COUNT`, `GROUP BY`, `ORDER BY`, and `LIMIT` while ranking users based on messaging activity.
- **Subqueries** - I improved my ability to write nested queries to retrieve related information without unnecessary joins.
- **Set Operations** - I learned how to use `INTERSECT` to efficiently identify mutual relationships between users.
- **Real-World SQL Performance** - I gained practical experience balancing correctness and execution speed, an essential skill when developing database-backed applications.
- **Testing and Verification** - I practiced validating both correctness and performance using `check50` and `EXPLAIN QUERY PLAN`.
- **Efficient Database Design** - I developed a better understanding of how relational databases support messaging applications through optimized schemas and indexing strategies.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 5: In a Snap](https://cs50.harvard.edu/sql/psets/5/snap/).

The assignment focuses on implementing the core functionality of a fictional photo messaging application while emphasizing efficient SQL query design through the use of indexes and query execution analysis.

---

*This project is part of my learning journey through relational databases, SQL optimization, database indexing, query performance analysis, and efficient data retrieval as part of the CS50 SQL course.*
