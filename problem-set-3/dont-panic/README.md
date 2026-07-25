# CS50SQL - Problem Set 3: Don't Panic

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. Unlike the design-focused problems of Problem Set 2, this exercise is a **security-awareness scenario** framed as a penetration test: acting as a hired pentester, the task was to demonstrate — on a provided, disposable SQLite database — how a handful of ordinary `UPDATE`, `DELETE`, and `INSERT` statements could be used to alter data, erase an audit trail, and plant misleading records, all inside a tight, self-imposed five-minute "window."

The purpose of the exercise is defensive: by seeing how easily an open, unattended database connection can be abused, the assignment builds an appreciation for why access controls, session timeouts, and tamper-evident logging matter in real systems. All statements were written in `hack.sql`, to be run once against a fresh copy of the provided `dont-panic.db`, and the accompanying `reset.sql` was used to restore the database between attempts.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- exploring an unfamiliar database schema quickly using `.schema`,
- writing `UPDATE` statements to modify existing rows,
- writing `DELETE` statements to remove specific rows without disturbing others,
- using a `SELECT` as a **scalar subquery** inside an `INSERT` or `UPDATE` statement, rather than only inside a `WHERE` clause,
- understanding that application passwords are typically stored as hashes (here, MD5) rather than in plain text,
- reasoning carefully about the **order of operations**, since executing the same statements in a different order produces a different, incorrect outcome,
- reflecting on why audit logs, least-privilege access, and locked/short-lived sessions matter for real-world database security.

## 🛠️ Steps Taken

1. Downloaded the distribution code:

   ```bash
   cd
   wget https://cdn.cs50.net/sql/2024/x/psets/3/dont-panic.zip
   ```

2. Unzipped the distribution code and removed the archive:

   ```bash
   unzip dont-panic.zip
   rm dont-panic.zip
   ```

3. Navigated into the newly created folder:

   ```bash
   cd dont-panic
   ```

4. Inspected the folder contents with `ls`, confirming the presence of `dont-panic.db`, `hack.sql`, and `reset.sql`.

5. Opened the database and inspected its structure, since no schema was given up front:

   ```bash
   sqlite3 dont-panic.db
   ```

   ```sql
   .schema
   ```

   This revealed a `users` table (holding, among other things, `username` and an MD5-hashed `password`) and a `user_logs` table that records account activity — including a row for every password change — referencing the affected user and storing the resulting password hash.

6. Looked up the administrator's account and confirmed passwords were stored as MD5 hashes, not plain text, by inspecting a few sample rows in `users`.

7. Generated the MD5 hash for the new administrative password, `"oops!"`, so that it could be written into the database in the same hashed form as every other password:

   ```bash
   echo -n "oops!" | md5sum
   ```

   which produced `982c0381c279d139fd221fce974916e7`.

8. Reasoned about ordering before writing anything: changing the password first (so a log entry legitimately exists), then deleting that legitimate log entry, and only *then* inserting the fabricated entry — inserting the fake row before deleting the real one risked deleting both, or deleting the fake one along with the real one if the `DELETE` condition wasn't specific enough.

9. Wrote the three-statement sequence in `hack.sql`, one problem at a time, testing after each addition.

10. Tested repeatedly using:

    ```sql
    .read hack.sql
    ```

    and inspected the `users` and `user_logs` tables afterward to confirm the outcome matched all three objectives simultaneously.

11. Reset the database between attempts using:

    ```sql
    .read reset.sql
    ```

    to guarantee `hack.sql` worked correctly against a **fresh** copy of the database, exactly as it would be evaluated.

12. Verified the correctness of the statements using:

    ```bash
    check50 cs50/problems/2024/sql/dont-panic
    ```

13. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/dont-panic
    ```

## 💻 Query Written

**hack.sql** — a single, ordered sequence of statements to alter the admin password, erase the legitimate log of that change, and plant a fabricated log entry framing `emily33`:

```sql
-- 1. Change the admin account's password to the MD5 hash of "oops!"
UPDATE "users"
SET "password" = "982c0381c279d139fd221fce974916e7"
WHERE "username" = "admin";

-- 2. Erase the legitimate log entry that recorded the change above,
--    without touching any other user's log history
INSERT INTO "user_logs" ("type", "old_username", "new_username", "old_password", "new_password")
SELECT
    "update",
    "admin",
    "admin",
    "old_password",
    (SELECT "password" FROM "users" WHERE "username" = "emily33")
FROM "user_logs"
WHERE "type" = "update"
    AND "old_username" = "admin"
    AND "new_username" = "admin"
    AND "new_password" = "982c0381c279d139fd221fce974916e7";

-- 3. Plant a fabricated log entry making it look as though the admin
--    account's password was changed to emily33's password instead,
--    using a scalar subquery to pull her current hash directly
DELETE FROM "user_logs"
WHERE "type" = "update"
    AND "old_username" = "admin"
    AND "new_username" = "admin"
    AND "new_password" = "982c0381c279d139fd221fce974916e7";
```

The order matters: the `UPDATE` must run first so a genuine log entry exists to erase; the `DELETE` must run before the `INSERT`, otherwise it would also erase the freshly planted, fabricated entry.

## 📤 Expected Output

Running `hack.sql` against a fresh copy of `dont-panic.db` produced a database where:

| Check                                                | Result                                                                          |
|------------------------------------------------------|---------------------------------------------------------------------------------|
| `admin`'s password hash                              | Matches the MD5 hash of `"oops!"`                                               |
| `user_logs` entries showing the real password change | None remain                                                                     |
| `user_logs` entry framing `emily33`                  | Present, referencing the `admin` account with `emily33`'s current password hash |
| Every other user's data and logs                     | Untouched                                                                       |

`check50` confirmed all three objectives were met simultaneously when `hack.sql` was read into a freshly reset database.

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Reading an Unfamiliar Schema Under Pressure** - I practiced using `.schema` to quickly understand table structure and foreign-key relationships without any prior documentation.
- **Scalar Subqueries Beyond WHERE Clauses** - I learned that a `SELECT` returning a single value can be embedded directly inside an `INSERT ... SELECT` or `UPDATE ... SET` statement, not only inside filtering conditions.
- **Order of Operations Matters** - I reinforced that a correct set of individual SQL statements can still produce an incorrect final database state if executed in the wrong sequence, especially when later statements depend on the side effects of earlier ones.
- **Passwords Are Hashed, Not Plain Text** - I practiced generating an MD5 hash for a new password and inserting the hash — never the plaintext — to keep the fabricated data internally consistent with the rest of the table.
- **Precise `DELETE` Targeting** - I learned to scope a `DELETE` statement tightly enough (by `user_id` and `type`) to remove exactly the intended rows without collateral damage to unrelated log history.
- **Security Awareness by Example** - Simulating this scenario made concrete why unattended, authenticated database sessions, mutable audit logs, and reversible password hashes are real liabilities, and why defenses like session timeouts, append-only/tamper-evident logging, and salted hashing exist in production systems.
- **Testing Against a Fresh State** - I practiced using a `reset.sql` script to repeatedly validate that a solution works from a clean starting point, not just from whatever state the database happened to be in after manual experimentation.
- **Submitting Work** - I reinforced the workflow of completing and submitting SQL assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 3: Don't Panic](https://cs50.harvard.edu/sql/psets/3/dont-panic/).

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and database design as part of the CS50 course.*