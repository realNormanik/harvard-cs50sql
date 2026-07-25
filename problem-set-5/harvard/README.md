# CS50SQL - Problem Set 5: your.harvard

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. The objective was to optimize the performance of a database named `harvard.db`, which models Harvard University's course registration system, similar to the real-world **my.harvard** platform.

Unlike previous SQL assignments focused on writing queries, this problem emphasized **database optimization through indexing**. Rather than modifying existing SQL queries, the goal was to analyze common database access patterns and design an efficient indexing strategy that would significantly reduce query execution time while minimizing unnecessary disk usage.

The assignment simulated the work of a database engineer responsible for improving the responsiveness of a university course registration system used by thousands of students.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- designing efficient database indexes,
- understanding the trade-offs between query performance and storage space,
- identifying frequently accessed columns suitable for indexing,
- creating both single-column and composite indexes,
- optimizing relational databases without modifying existing queries,
- analyzing query execution using `EXPLAIN QUERY PLAN`,
- understanding how indexes affect `JOIN` performance,
- improving lookup speed for filtering and sorting operations,
- working with many-to-many relationships,
- testing database optimization strategies,
- submitting completed assignments using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/5/harvard.zip
   ```

2. Extracted the project files and removed the ZIP archive:

   ```bash
   unzip harvard.zip
   rm harvard.zip
   ```

3. Navigated into the project directory:

   ```bash
   cd harvard
   ```

4. Verified the project contents using `ls`, confirming the presence of `harvard.db` and `indexes.sql`.

5. Opened the database with:

   ```bash
   sqlite3 harvard.db
   ```

6. Explored the database schema and relationships between the following tables:

   - `students`
   - `courses`
   - `enrollments`
   - `requirements`
   - `satisfies`

7. Analyzed the set of typical `SELECT` queries provided in the assignment to determine which columns were accessed most frequently.

8. Designed a set of indexes that balanced execution speed with storage efficiency.

9. Loaded the indexes into SQLite during development using:

   ```bash
   .read indexes.sql
   ```

10. Evaluated the effectiveness of each index using:

```sql
EXPLAIN QUERY PLAN
```

11. Iteratively refined the indexing strategy by removing and recreating indexes where necessary.

12. Verified the final solution using:

```bash
check50 cs50/problems/2024/sql/harvard
```

13. Submitted the completed assignment using:

```bash
submit50 cs50/problems/2024/sql/harvard
```

## 💻 Indexes Created

The following indexes were created to improve the performance of the most common database operations:

```sql
DROP INDEX IF EXISTS "idx_enrollments_student_id";
DROP INDEX IF EXISTS "idx_enrollments_course_id";
DROP INDEX IF EXISTS "idx_courses_semester_department_number";
DROP INDEX IF EXISTS "idx_courses_semester_title";
DROP INDEX IF EXISTS "idx_satisfies_course_id";
DROP INDEX IF EXISTS "idx_satisfies_requirement_id";

CREATE INDEX "idx_enrollments_student_id"
ON "enrollments"("student_id");

CREATE INDEX "idx_enrollments_course_id"
ON "enrollments"("course_id");

CREATE INDEX "idx_courses_semester_department_number"
ON "courses"("semester", "department", "number");

CREATE INDEX "idx_courses_semester_title"
ON "courses"("semester", "title");

CREATE INDEX "idx_satisfies_course_id"
ON "satisfies"("course_id");

CREATE INDEX "idx_satisfies_requirement_id"
ON "satisfies"("requirement_id");
```

### Purpose of the indexes

- **`idx_enrollments_student_id`** - Accelerates lookups of courses taken by a specific student.
- **`idx_enrollments_course_id`** - Improves performance when retrieving students enrolled in a particular course.
- **`idx_courses_semester_department_number`** - Optimizes searches for courses filtered by semester, department, and course number.
- **`idx_courses_semester_title`** - Speeds up queries that retrieve course titles offered during a specific semester.
- **`idx_satisfies_course_id`** - Improves joins between courses and the requirements they satisfy.
- **`idx_satisfies_requirement_id`** - Accelerates searches for courses fulfilling a particular academic requirement.

## 🔍 Query Plan Verification

To verify that the created indexes were actually used by SQLite, the following command was executed during development:

```sql
EXPLAIN QUERY PLAN

SELECT "courses"."title", "courses"."semester"
FROM "enrollments"
JOIN "courses" ON "enrollments"."course_id" = "courses"."id"
JOIN "students" ON "enrollments"."student_id" = "students"."id"
WHERE "students"."id" = 3;
```

Using `EXPLAIN QUERY PLAN` made it possible to inspect the database engine's execution strategy and confirm that the designed indexes were being utilized instead of full table scans whenever appropriate.

## 📤 Expected Outcome

Unlike previous assignments, this problem did not require returning specific query results. Instead, success was measured by the effectiveness of the indexing strategy.

The completed solution achieves the following goals:

- significantly reduces lookup time for common queries,
- improves the performance of `JOIN` operations,
- speeds up filtering by frequently used columns,
- minimizes unnecessary table scans,
- balances execution speed with storage overhead by avoiding unnecessary indexes.

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Database Index Design** - I learned how to determine which columns benefit most from indexing based on real query patterns.
- **Performance Optimization** - I practiced improving database performance without changing application logic or SQL queries.
- **Composite Indexes** - I gained experience designing multi-column indexes to optimize filtering and sorting across multiple fields.
- **Query Execution Analysis** - I strengthened my understanding of `EXPLAIN QUERY PLAN` and how SQLite chooses execution strategies.
- **JOIN Optimization** - I learned how indexes improve joins between related tables in many-to-many relationships.
- **Storage vs Performance Trade-offs** - I gained practical experience balancing faster query execution against additional disk space required by indexes.
- **Database Engineering** - I developed a better understanding of how database administrators optimize production systems for large numbers of users.
- **Iterative Optimization** - I practiced refining indexing strategies by testing, removing, and recreating indexes until achieving an efficient solution.
- **Real-World Database Design** - I saw how indexing decisions directly affect the responsiveness of large applications such as university course registration systems.
- **Testing and Verification** - I reinforced the workflow of validating database optimizations using `EXPLAIN QUERY PLAN` and `check50`.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University -[Problem Set 5: your.harvard](https://cs50.harvard.edu/sql/psets/5/your.harvard/).

The assignment focuses on database optimization through the creation of efficient indexes, demonstrating how thoughtful indexing strategies can dramatically improve the performance of real-world applications without modifying existing SQL queries.

---

*This project is part of my learning journey through relational databases, SQL optimization, database indexing, query execution analysis, and performance engineering as part of the CS50 SQL course.*
