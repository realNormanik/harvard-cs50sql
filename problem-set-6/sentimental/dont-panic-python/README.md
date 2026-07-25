# CS50SQL - Problem Set 6: Don't Panic! (Python)

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The scenario casts the student as a "pentester" hired to perform a penetration test on a company's data system — this time by writing a **Python program** that automates the hack, rather than issuing SQL statements interactively.

The objective was to write a program, `hack.py`, that connects to a SQLite database called `dont-panic.db` using **CS50's Python library** and alters the administrator's password, prompting the user for the new password at runtime and safely inserting it into the query using a **prepared statement**.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- connecting to a SQLite database from within a Python program,
- using **CS50's library for Python** (`from cs50 import SQL`) to manage a database connection,
- executing SQL statements from Python using the `execute` method,
- accepting user input at runtime with `input()`,
- writing **prepared statements** with `?` placeholders instead of interpolating values directly into a query string,
- understanding why prepared statements protect against **SQL injection**,
- resetting a database to its original state using a provided `.sql` script,
- testing correctness with `check50`,
- submitting completed work using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/6/dont-panic-python.zip
   ```

2. Unzipped the archive and removed the downloaded ZIP file:

   ```bash
   unzip dont-panic-python.zip
   rm dont-panic-python.zip
   ```

3. Navigated into the project directory:

   ```bash
   cd dont-panic-python
   ```

4. Verified the project files using `ls`, confirming the presence of `dont-panic.db`, `hack.py`, and `reset.sql`.

5. Imported CS50's SQL library at the top of `hack.py` and opened a connection to the database:

   ```python
   from cs50 import SQL

   db = SQL("sqlite:///dont-panic.db")
   ```

6. Added a prompt so the program asks the user for a new administrator password at runtime:

   ```python
   password = input("Enter a password: ")
   ```

7. Wrote an `UPDATE` statement as a **prepared statement**, using `?` as a placeholder for the password instead of concatenating user input directly into the SQL string:

   ```python
   db.execute(
       """
       UPDATE "users"
       SET "password" = ?
       WHERE "username" = 'admin';
       """,
       password
   )
   ```

8. Ran the program with `python hack.py`, entered a test password, and verified the change by opening `dont-panic.db` with `sqlite3` and inspecting the `users` table.

9. Used `reset.sql` to restore the database to its original state whenever a test run needed to be repeated.

10. Confirmed correctness using:

    ```bash
    check50 cs50/problems/2024/sql/sentimental/dont-panic/python
    ```

11. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/sentimental/dont-panic/python
    ```

## 💻 Code Written

**`hack.py`** — connects to `dont-panic.db`, prompts for a new password, and updates the administrator's record using a prepared statement:

```python
from cs50 import SQL

db = SQL("sqlite:///dont-panic.db")
password = input("Enter a password: ")
db.execute(
    """
    UPDATE "users"
    SET "password" = ?
    WHERE "username" = 'admin';
    """,
    password
)
```

The `?` placeholder in the `SET "password" = ?` clause is filled in by the `execute` method using the `password` variable passed as its second argument. This keeps the user-supplied value separate from the SQL query text, so it's always treated as data — never as part of the SQL command itself.

## 📤 Expected Output

Running `hack.py` on a fresh copy of `dont-panic.db` prompts for a password, then updates the `admin` user's row:

```
$ python hack.py
Enter a password: hacked!
```

Inspecting the database afterward with `sqlite3 dont-panic.db` and querying the `users` table shows the `admin` account's `password` column updated to whatever value was entered at the prompt.

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Connecting Python to SQL** - I learned how to use CS50's Python library to open a connection to a SQLite database directly from a Python script, rather than through the `sqlite3` command-line shell.
- **The `execute` Method** - I practiced using `db.execute()` to run SQL statements from within a Python program and understood how it returns results for `SELECT` queries.
- **Prepared Statements** - I reinforced why prepared statements, using `?` placeholders and passing values as separate arguments, are the correct way to insert user-supplied input into a SQL query.
- **SQL Injection Prevention** - I gained a clearer, hands-on understanding of why building SQL strings by directly concatenating user input is dangerous, and how prepared statements eliminate that risk by never letting user input be interpreted as SQL syntax.
- **Combining Python Fundamentals with SQL** - I practiced basic Python concepts — imports, variables, and `input()` — in the context of a database-driven program.
- **Safe Database Testing** - I learned to use a provided `reset.sql` script to safely reset a database to a known state between test runs, an important habit when working with destructive operations like `UPDATE`.
- **Automating Database Operations** - I gained a better appreciation for how real-world applications programmatically interact with databases, rather than relying on manual, interactive SQL sessions.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 6: Don't Panic! (Python)](https://cs50.harvard.edu/sql/psets/6/dont-panic/python/).

The assignment focuses on connecting Python programs to SQLite databases and using prepared statements to safely incorporate user input into SQL queries.

---

*This project is part of my learning journey through relational databases, SQL optimization, database indexing, query performance analysis, and efficient data retrieval as part of the CS50 SQL course.*