# CS50SQL - Problem Set 1: Packages, Please

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The goal was to investigate a series of missing package reports using a database called `packages.db`, which simulates the package delivery system of the city of Boston.

Rather than writing predefined SQL queries, this assignment focused on exploring a relational database to solve three independent delivery mysteries. Using only the information stored in the database, I had to determine:

- the current address or location of each missing package,
- the type of that location (such as residential or commercial),
- the contents of the package.

Throughout the investigation, every SQL query and the reasoning behind it had to be documented in `log.sql`, while the final answers for each mystery were recorded in `answers.txt`.

## 🎯 Objective

The main objectives of this task were to become familiar with:

- exploring an unfamiliar relational database schema,
- analyzing relationships between multiple tables using primary and foreign keys,
- writing increasingly complex `SELECT` queries,
- joining data from several related tables using `JOIN`,
- filtering results with `WHERE`,
- sorting records with `ORDER BY`,
- tracing historical events using timestamps,
- investigating real-world scenarios through SQL queries,
- documenting the reasoning process using SQL comments,
- verifying the correctness of the solution using `check50`,
- submitting the completed assignment using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/1/packages.zip
   ```

2. Unzipped the distribution code and removed the archive:

   ```bash
   unzip packages.zip
   rm packages.zip
   ```

3. Navigated into the newly created folder:

   ```bash
   cd packages
   ```

4. Inspected the folder contents with `ls`, confirming the presence of:

   - `packages.db`
   - `log.sql`
   - `answers.txt`

5. Opened the database using:

   ```bash
   sqlite3 packages.db
   ```

6. Explored the database schema by examining the available tables:

   - `addresses`
   - `drivers`
   - `packages`
   - `scans`

7. Investigated the structure of each table to understand how package deliveries were represented through foreign-key relationships.

8. Solved each of the three package mysteries by writing SQL queries that progressively narrowed down the possible package, destination, and delivery history.

9. Documented every SQL query in `log.sql`, adding descriptive SQL comments explaining the purpose of each query and the reasoning behind the investigation.

10. Recorded the final location, location type, and package contents for each mystery in `answers.txt`.

11. Verified the correctness of the completed investigation using:

   ```bash
   check50 cs50/problems/2024/sql/packages
   ```

12. Submitted the completed assignment using:

   ```bash
   submit50 cs50/problems/2024/sql/packages
   ```

## 💻 Investigation Overview

The assignment consisted of solving three independent delivery investigations.

### **1. The Lost Letter**

Using the sender's address, the recipient's address, and information about the package, I traced the delivery history to determine whether the congratulatory letter had reached its intended destination and identified its current location.

### **2. The Devious Delivery**

This investigation involved identifying a package with no sender address. Using clues about its contents together with the package tracking history, I determined where the package ultimately ended up.

### **3. The Forgotten Gift**

For the final investigation, I reconstructed the package's journey from its sender to its intended recipient by analyzing scans, timestamps, delivery drivers, and package movements in order to determine its final location.

## 📤 Expected Output

After completing the investigation, the following files were produced:

| File            | Purpose                                                                                                                         |
|-----------------|---------------------------------------------------------------------------------------------------------------------------------|
| **log.sql**     | Complete investigation log containing every SQL query together with explanatory SQL comments documenting the reasoning process. |
| **answers.txt** | Final answers describing the current location, location type, and contents of each missing package.                             |

The completed files successfully passed the automated correctness tests provided by CS50.

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Database Exploration** - I learned how to examine an unfamiliar database schema before writing queries, identifying tables, relationships, and relevant columns.
- **Table Relationships** - I reinforced my understanding of primary keys and foreign keys by connecting data across multiple related tables.
- **JOIN Operations** - I practiced combining data from several tables using SQL joins to reconstruct package delivery histories.
- **Investigative Querying** - I learned how to approach SQL as a problem-solving tool, gradually narrowing down possible results using multiple queries instead of attempting to solve everything at once.
- **Filtering Data** - I improved my ability to use `WHERE` clauses to isolate relevant records based on addresses, package contents, delivery actions, and timestamps.
- **Sorting and Tracking Events** - I practiced using `ORDER BY` to reconstruct chronological sequences of package scans and deliveries.
- **Reading Delivery Logs** - I learned how event logs can be analyzed to determine the current state of an object within a relational database.
- **Documenting SQL Work** - I gained experience writing clear SQL comments that explain both the purpose of individual queries and the overall investigation process.
- **Testing and Verification** - I verified the correctness of my work using `check50`, ensuring that every investigation produced the expected results.
- **Submitting Work** - I reinforced the workflow of submitting completed assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 1: Packages, Please](https://cs50.harvard.edu/sql/psets/1/packages/).

Boston street names were retrieved from geographic.org. All package data, names, addresses, and delivery records included in the assignment are fictional and were created solely for educational purposes.

---

*This project is part of my learning journey through relational databases, SQL querying, and database investigation techniques as part of the CS50 course.*