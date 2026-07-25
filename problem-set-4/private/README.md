# CS50SQL - Problem Set 4: The Private Eye

## 📋 Task Description

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course offered by Harvard University. Framed as a detective story, the goal was to decode a **book cipher** hidden as a list of numeric triplets, using the text of Arthur Conan Doyle's public-domain *The Adventures of Sherlock Holmes* as the key.

Each triplet in the cipher encodes a sentence number, a starting character within that sentence, and a message length. Reconstructing the hidden phrase for each triplet, in order, reveals the full message. All statements needed to reproduce the solution — creating any helper tables, inserting the cipher data, and defining the final view — had to be written in a single `private.sql` file, runnable from scratch against a fresh copy of `private.db`.

## 🎯 Objective

The main objectives of this task were to get familiar with:

- extracting a substring from a text column using SQLite's `substr(string, start, length)` function,
- joining a small, hand-entered dataset (the cipher's triplets) against a much larger existing table (`sentences`),
- preserving a specific, meaningful row order across a `JOIN`, rather than relying on default result ordering,
- creating a table and populating it with `INSERT` statements to hold auxiliary data not present in the original database,
- wrapping a multi-table query in a `CREATE VIEW` so the final answer could be retrieved with one simple `SELECT`,
- writing a fully self-contained `.sql` file capable of rebuilding an entire solution — tables, data, and view — from a fresh database,
- testing the correctness of the decoded message with `check50`,
- submitting the completed assignment using `submit50`.

## 🛠️ Steps Taken

1. Downloaded the distribution code:

   ```bash
   cd
   wget https://cdn.cs50.net/sql/2024/x/psets/4/private.zip
   ```

2. Unzipped the distribution code and removed the archive:

   ```bash
   unzip private.zip
   rm private.zip
   ```

3. Navigated into the newly created folder:

   ```bash
   cd private
   ```

4. Inspected the folder contents with `ls`, confirming the presence of `private.db` and `private.sql`.

5. Opened the database and inspected the `sentences` table's schema:

   ```bash
   sqlite3 private.db
   ```

   ```sql
   .schema sentences
   SELECT * FROM "sentences" LIMIT 5;
   ```

   confirming it held every sentence of *The Adventures of Sherlock Holmes*, each with an `id` and its `sentence` text.

6. Re-read the eight triplets found on the "desk," recognizing each one as `(sentence_id, start_character, length)`, per the book-cipher scheme described in the assignment.

7. Worked through the worked example in the assignment by hand first — triplet `2, 1, 8` against a few short sample sentences — to confirm the exact meaning of each of the three numbers before applying it to the real data.

8. Rather than looking up and hard-coding each phrase manually, created a small `triplets` table to hold the cipher data itself, including an explicit `position` column, so the eventual output could be reliably ordered exactly as the cipher intended (a plain `JOIN` offers no guarantee about row order on its own).

9. Inserted the eight triplets from the desk into the `triplets` table, in the order they appeared on the paper.

10. Wrote a `CREATE VIEW "message"` statement joining `triplets` to `sentences` on the sentence ID, using `substr("sentence", "start", "length")` to extract each phrase, and ordering the final output by the `position` column.

11. Tested the view directly:

    ```sql
    .read private.sql
    SELECT "phrase" FROM "message";
    ```

    reading the eight resulting rows in order to reveal the hidden message left by the detective.

12. Confirmed `private.sql`, when run against a **freshly downloaded** copy of `private.db`, fully recreated the `triplets` table, its data, and the `message` view from nothing.

13. Verified the correctness of the decoded message using:

    ```bash
    check50 cs50/problems/2024/sql/private
    ```

14. Submitted the completed assignment using:

    ```bash
    submit50 cs50/problems/2024/sql/private
    ```

## 💻 Query Written

**private.sql** — reconstructing the cipher data and decoding it into a view:

```sql
-- 1. A small table to hold the cipher itself: which sentence, where to
--    start reading, how many characters to read, and in what order
--    the resulting phrases should be strung together
CREATE TABLE triplets (
    sentence_id INTEGER,
    start INTEGER,
    length INTEGER
);

-- 2. The eight triplets found on the detective's desk, in the order given
INSERT INTO triplets (sentence_id, start, length) VALUES
(14, 98, 4),
(114, 3, 5),
(618, 72, 9),
(630, 7, 3),
(932, 12, 5),
(2230, 50, 7),
(2346, 44, 10),
(3041, 14, 5);

-- 3. Decode the message: for each triplet, pull the matching sentence
--    and extract the specified substring, in the original triplet order
CREATE VIEW message AS
SELECT substr(sentences.sentence, triplets.start, triplets.length) AS phrase
FROM triplets
JOIN sentences ON triplets.sentence_id = sentences.id
ORDER BY triplets.rowid;
```

Running `SELECT "phrase" FROM "message";` afterward returns the eight extracted phrases in cipher order — reading them one after another spells out the hidden message the detective left behind.

## 📤 Expected Output

Running `private.sql` against a fresh copy of `private.db`, then executing:

```sql
SELECT "phrase" FROM "message";
```

produces a `message` view with:

| Check     | Result                                                                    |
|-----------|---------------------------------------------------------------------------|
| View name | `message`                                                                 |
| Column    | Single column, `phrase`                                                   |
| Row count | 8, one phrase per triplet                                                 |
| Row order | Matches the order of the triplets on the desk                             |
| Content   | Reads coherently as a single message once the phrases are strung together |

## 📚 What I Learned

By completing this task, I gained the following knowledge and skills:

- **String Extraction with substr** - I practiced using `substr(string, start, length)` to pull a specific slice of characters out of a text column, based on values supplied by another table entirely.
- **Joining Hand-Entered Data Against an Existing Table** - I learned that a `JOIN` doesn't require both sides to come from "real" imported data — a small table I created and populated myself joined just as naturally against the pre-existing `sentences` table.
- **Preserving Meaningful Order** - I reinforced that SQL tables and `JOIN` results have no inherent row order; when order carries meaning (as it does for a cipher), it has to be captured explicitly, here via a dedicated `position` column and `ORDER BY`.
- **Views Built From Multiple Tables** - I practiced defining a `CREATE VIEW` whose underlying query spans more than one table, so a single, simple `SELECT` can later hide a `JOIN` and a `substr` calculation entirely.
- **Fully Reproducible Solutions** - I learned to write a `.sql` file that reconstructs *everything* it depends on — helper tables, inserted data, and the final view — so it can be run once against a completely fresh database and still work.
- **Working Backwards From a Spec** - Since the assignment specified the exact shape of the answer (`message` view, single `phrase` column, correct row order), I practiced designing my helper tables around producing exactly that shape, rather than the other way around.
- **Verifying by Hand First** - Working through the assignment's own worked example manually, before touching the real cipher, caught any misunderstanding of what each of the three triplet numbers meant before it could propagate into a wrong answer.
- **Submitting Work** - I reinforced the workflow of completing and submitting SQL assignments using the `submit50` tool.

## 🔗 Task Source

This task is part of the [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/) course, Harvard University - [Problem Set 4: The Private Eye](https://cs50.harvard.edu/sql/psets/4/private/).

Text retrieved from *The Adventures of Sherlock Holmes*, part of the public domain.

---

*This project is part of my learning journey through relational databases, SQL querying, data analysis, and database design as part of the CS50 course.*