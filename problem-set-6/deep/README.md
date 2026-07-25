# CS50SQL - Problem Set 6: From the Deep

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. Unlike previous assignments, this problem involved no SQL code at all — it was a **conceptual, written analysis** of trade-offs in distributed database design.

The scenario involves a fictional remote submarine, the AquaByte Explorer, which continuously sends ocean-floor observations up to a network of surface boats for storage. Each observation is uniquely identified by the exact timestamp at which it was collected, and observations occur most frequently between midnight and 1am. The task was to evaluate three different **partitioning strategies** for distributing this data across three boats (Boat A, Boat B, and Boat C), reasoning about the trade-offs between even data distribution and query efficiency.

All answers were written in a file called `answers.md`.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- the concept of **data partitioning** in distributed database systems,
- evaluating the trade-offs between **even data distribution** and **query efficiency**,
- understanding **random partitioning** and its impact on write balance vs. read cost,
- understanding **range partitioning** (partitioning by hour) and how uneven data patterns can create "hot spots",
- understanding **hash partitioning** and how consistent, evenly-distributed hash functions avoid hot spots,
- reasoning about the difference between **range queries** and **point lookups** under different partitioning schemes,
- articulating technical trade-offs clearly and concisely in writing.

## 🛠️ Steps Taken

1. Downloaded the distribution code using:

   ```bash
   wget https://cdn.cs50.net/sql/2024/x/psets/6/deep.zip
   ```

2. Unzipped the archive and removed the downloaded ZIP file:

   ```bash
   unzip deep.zip
   rm deep.zip
   ```

3. Navigated into the project directory:

   ```bash
   cd deep
   ```

4. Verified the project files using `ls`, confirming the presence of the empty `answers.md` file.

5. Reviewed the six sample AquaByte observations from November 1st, 2023, and identified that most occurred between midnight and 1am.

6. Worked through each of the three proposed partitioning strategies — **Random Partitioning**, **Partitioning by Hour**, and **Partitioning by Hash Value** — reasoning through the guided thought questions for each (distribution evenness and query scope) before writing the final freeform analysis.

7. Wrote a 2-3 sentence analysis for each strategy in `answers.md`, weighing its advantages against its drawbacks.

8. Submitted the completed assignment using:

   ```bash
   submit50 cs50/problems/2024/sql/deep
   ```

## 💻 Analysis Written

**Random Partitioning** — observations are sent to a random boat, independent of their timestamp:

> Random partitioning ensures data is evenly distributed across boats regardless of when observations occur, which prevents any single boat from becoming a bottleneck. However, because there's no relationship between a timestamp and its storage location, queries for a specific time range must scan every boat, making reads inefficient.

**Partitioning by Hour** — observations are routed to a boat based on a fixed range of hours (Boat A: 0-7, Boat B: 8-15, Boat C: 16-23):

> Partitioning by hour makes range queries very efficient, since a query for a known time window only needs to hit one boat. The major drawback is uneven load: because AquaByte collects most observations in the early morning hours, Boat A will store and process far more data than Boats B and C, creating a storage and performance imbalance.

**Partitioning by Hash Value** — observations are routed to a boat based on a consistent, evenly-distributed hash of their timestamp:

> Hash partitioning avoids the hot-spot problem entirely, since hash values are evenly distributed regardless of when observations actually occur. It's also efficient for point lookups of a known timestamp. However, it's poor for range queries — since consecutive timestamps hash to arbitrary, unrelated values, a query for all observations in a given hour still requires scanning every boat.

## 📤 Expected Output

`answers.md` contains a short written analysis for each of the three partitioning strategies, addressing both the distribution of data across boats and the number of boats a query would need to touch:

| Section                        | Even Distribution?     | Query Scope for a Time Range                | Query Scope for a Point Lookup |
|--------------------------------|------------------------|---------------------------------------------|--------------------------------|
| **Random Partitioning**        | Yes                    | All boats                                   | All boats                      |
| **Partitioning by Hour**       | No (Boat A overloaded) | One boat (if range aligns with a partition) | One boat                       |
| **Partitioning by Hash Value** | Yes                    | All boats                                   | One boat                       |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **Partitioning Strategies** - I learned three fundamental approaches to distributing data across multiple nodes: random, range-based, and hash-based partitioning.
- **The Distribution vs. Query-Efficiency Trade-off** - I developed a clearer understanding of how the strategy that best balances load across nodes (random, hash) is often the worst for range queries, and vice versa.
- **Hot Spots** - I learned how uneven, real-world data patterns (like AquaByte's early-morning observation spikes) can turn a seemingly reasonable partitioning scheme, like partitioning by hour, into a performance bottleneck on a single node.
- **Range Queries vs. Point Lookups** - I reinforced the distinction between querying for a single known key versus a range of keys, and how that distinction changes which partitioning strategy is optimal.
- **Consistent Hashing Intuition** - I gained a better intuitive understanding of why a good hash function must be both consistent (same input → same output) and evenly distributing, and how those two properties combine to avoid hot spots while still enabling fast point lookups.
- **Distributed Systems Trade-off Analysis** - I practiced articulating the pros and cons of a system design decision concisely and precisely, a skill directly applicable to real-world database architecture choices.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 6: From the Deep](https://cs50.harvard.edu/sql/psets/6/deep/).

The assignment focuses on the conceptual foundations of distributed database design, emphasizing partitioning strategy trade-offs rather than SQL syntax.

---

*This project is part of my learning journey through relational databases, SQL optimization, database indexing, query performance analysis, and efficient data retrieval as part of the CS50 SQL course.*