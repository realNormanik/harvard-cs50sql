# CS50SQL – Final Project: HomeKeeper

## 📋 Task Description

This is the **Final Project** for [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/), Harvard University. Unlike previous problem sets, which worked from a fixed specification, the final project required designing an **original database from scratch** — choosing the subject, the scope, the entities, and the schema — and documenting every design decision in a `DESIGN.md` file, alongside a `schema.sql` defining the database structure and a `queries.sql` demonstrating how the database answers real questions.

The database designed for this project is **HomeKeeper**: a system to help a household track everything it owns — where each item is located, when it was purchased, whether it's still under warranty, and when it's due for maintenance or service. It's meant to replace the scattered mix of paper receipts, spreadsheets, and memory most households rely on to answer questions like *"Is the fridge still under warranty?"* or *"What maintenance is coming up this month?"*

📺 Video overview: [https://youtu.be/rI3-WLssAgE](https://youtu.be/rI3-WLssAgE)

## 🎯 Objective

The main objectives of this project were to get familiar with:

- designing a complete relational database schema from an original idea, rather than a given specification,
- scoping a project deliberately — deciding what's in scope and explicitly documenting what's out of scope,
- writing clear **functional requirements** describing what the database will and won't support,
- modeling a mix of relationship types: one-to-many relationships, nullable foreign keys for optional associations, and lookup tables for controlled vocabularies,
- choosing appropriate `ON DELETE` behaviors (`CASCADE` vs. `SET NULL`) based on the real-world meaning of each relationship,
- enforcing data integrity with `CHECK` constraints beyond simple type validation (date ordering, numeric ranges, enumerated values),
- designing **indexes** based on anticipated query patterns rather than adding them indiscriminately,
- creating **views** to encapsulate common joins and aggregations,
- producing an entity relationship diagram (ERD) to visually communicate a schema,
- documenting the limitations and trade-offs of a design honestly, rather than presenting it as flawless.

## 🛠️ Steps Taken

1. Brainstormed and scoped an original database idea, settling on a household inventory and maintenance tracker (**HomeKeeper**), and explicitly defined what would and wouldn't be included (e.g. no multi-user permissions, no IoT sensor data, no storage of binary files — only file paths/URLs).

2. Identified the core entities needed to support the project's functional requirements: `properties`, `rooms`, `categories`, `items`, `warranties`, `service_providers`, `maintenance_tasks`, and `maintenance_logs`.

3. Designed each table's columns, choosing SQLite types (`INTEGER`, `TEXT`, `NUMERIC`) based on affinity — `NUMERIC` for both dates (stored as ISO-8601 strings) and monetary values, `TEXT` for free-form or identifier-like data.

4. Decided on the relationships between entities and the appropriate foreign key behavior for each — `ON DELETE CASCADE` where a child row is meaningless without its parent (e.g. `warranties.item_id`), and `ON DELETE SET NULL` where deleting the parent shouldn't destroy the child's history (e.g. `items.room_id`, `items.category_id`).

5. Added `CHECK` constraints to enforce rules that pure typing can't express, such as `CHECK(end_date > start_date)` on warranties and `CHECK(rating BETWEEN 1 AND 5)` on service providers.

6. Wrote `schema.sql`, implementing all seven tables, their constraints, and their foreign keys.

7. Built an entity relationship diagram in Mermaid syntax to visualize how the tables connect.

8. Added indexes targeting the database's most common queries — filtering items by room/category, finding warranties expiring soon, finding upcoming maintenance, and retrieving an item's service history.

9. Created two views, `upcoming_maintenance` and `item_total_spend`, to encapsulate frequently-needed joins and aggregations so the application layer wouldn't need to repeat that logic.

10. Wrote `queries.sql`, demonstrating example queries that exercise the schema (e.g. items by room, expiring warranties, overdue maintenance, total spend per item/category/property).

11. Documented the full design — scope, functional requirements, entities, relationships, optimizations, and limitations — in `DESIGN.md`.

12. Recorded a video overview walking through the database and its design decisions.

13. Submitted the completed project using `submit50`.

## 🗂️ Schema Design

**`properties`** — the physical homes owned or rented by the household:

```sql
-- Represents each physical property owned or rented by the household.
CREATE TABLE properties (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    address TEXT,
    purchase_date NUMERIC
);
```

**`rooms`** — the spaces within a property, unique per property:

```sql
-- Represents the rooms within a property, used to organize items by location.
CREATE TABLE rooms (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    property_id INTEGER NOT NULL,
    name TEXT NOT NULL,
    floor TEXT,
    FOREIGN KEY (property_id) REFERENCES properties(id) ON DELETE CASCADE,
    -- Prevents duplicate room names within the same property.
    UNIQUE (property_id, name)
);
```

**`categories`** — a lookup table used to group similar items, kept separate to avoid inconsistent spelling/casing and to allow renaming a category everywhere at once:

```sql
-- Lookup table used to group similar items (e.g., "Appliance", "Electronics").
CREATE TABLE categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
);
```

**`items`** — the heart of the database, every physical possession being tracked. `room_id` and `category_id` use `ON DELETE SET NULL` so deleting a room or category un-assigns an item rather than destroying its record:

```sql
-- Represents every physical possession being tracked.
CREATE TABLE items (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    room_id INTEGER,
    category_id INTEGER,
    name TEXT NOT NULL,
    brand TEXT,
    model TEXT,
    serial_number TEXT,
    purchase_date NUMERIC,
    purchase_price NUMERIC CHECK (purchase_price IS NULL OR purchase_price >= 0),
    retailer TEXT,
    notes TEXT,
    -- Un-assigns (rather than deletes) items if their room or category is removed.
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE SET NULL,
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
);
```

**`warranties`** — coverage windows linked to items, using `ON DELETE CASCADE` since a warranty has no meaning without its item, and a `CHECK` to enforce logical date ordering:

```sql
-- Tracks warranty coverage for items. A warranty has no meaning without
-- its item, so it is deleted along with the item (ON DELETE CASCADE).
CREATE TABLE warranties (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    item_id INTEGER NOT NULL,
    provider TEXT,
    start_date NUMERIC NOT NULL,
    end_date NUMERIC NOT NULL,
    coverage_details TEXT,
    document_url TEXT,
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE,
    -- Enforces that a warranty"s end date comes after its start date.
    CHECK (end_date > start_date)
);
```

**`service_providers`** — contractors and technicians, with a personal 1–5 rating validated via `CHECK`:

```sql
-- Represents contractors, repair technicians, and companies who perform work.
CREATE TABLE service_providers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    specialty TEXT,
    phone TEXT,
    email TEXT,
    rating INTEGER CHECK (rating IS NULL OR rating BETWEEN 1 AND 5)
);
```

**`maintenance_tasks`** — the schedule of recurring or planned work, nullable on both `item_id` and `room_id` since some tasks (e.g. "Clean gutters") aren't tied to a single item:

```sql
-- Represents the schedule of recurring or one-off maintenance work.
-- Each task applies to an item, a room, or both, but not neither.
CREATE TABLE maintenance_tasks (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    item_id INTEGER,
    room_id INTEGER,
    title TEXT NOT NULL,
    description TEXT,
    -- How often the task recurs, in days. NULL for one-off tasks.
    frequency_days INTEGER CHECK (frequency_days IS NULL OR frequency_days > 0),
    next_due_date NUMERIC NOT NULL,
    priority TEXT NOT NULL DEFAULT "medium" CHECK (priority IN ("low", "medium", "high")),
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE,
    FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE CASCADE,
    CHECK (item_id IS NOT NULL OR room_id IS NOT NULL)
);
```

**`maintenance_logs`** — the historical record of work actually performed, nullable on `task_id` (for emergency repairs) and `provider_id` (for DIY work):

```sql
-- Represents the historical record of maintenance/repair work actually performed.
CREATE TABLE maintenance_logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    task_id INTEGER,
    item_id INTEGER,
    provider_id INTEGER,
    performed_date NUMERIC NOT NULL,
    cost NUMERIC NOT NULL DEFAULT 0 CHECK (cost >= 0),
    notes TEXT,
    -- Keeps the log entry even if the originating task is later deleted.
    FOREIGN KEY (task_id) REFERENCES maintenance_tasks(id) ON DELETE SET NULL,
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE SET NULL,
    FOREIGN KEY (provider_id) REFERENCES service_providers(id) ON DELETE SET NULL
);
```

## 🔗 Entity Relationship Diagram

```mermaid
erDiagram
    PROPERTIES ||--o{ ROOMS : contains
    ROOMS ||--o{ ITEMS : contains
    CATEGORIES ||--o{ ITEMS : classifies
    ITEMS ||--o{ WARRANTIES : "covered by"
    ITEMS ||--o{ MAINTENANCE_TASKS : "scheduled for"
    ROOMS ||--o{ MAINTENANCE_TASKS : "scheduled for"
    MAINTENANCE_TASKS ||--o{ MAINTENANCE_LOGS : "fulfilled by"
    ITEMS ||--o{ MAINTENANCE_LOGS : "performed on"
    SERVICE_PROVIDERS ||--o{ MAINTENANCE_LOGS : performs
```

- A property can contain many rooms; each room belongs to exactly one property.
- A room can contain many items; each item belongs to at most one room.
- A category can classify many items; each item belongs to at most one category.
- An item can have many warranties over its lifetime; each warranty belongs to exactly one item.
- An item or room can have many scheduled maintenance tasks; each task references at most one item and one room.
- A maintenance task can be fulfilled multiple times, producing many logs; each log references at most one task.
- A service provider can perform many maintenance logs; each log references at most one provider (nullable for DIY work).

## ⚡ Optimizations

- Indexes on `items.room_id` and `items.category_id`, since browsing items by room or category is a core use case.
- An index on `warranties.end_date`, to speed up the frequent "which warranties are expiring soon?" range query.
- An index on `maintenance_tasks.next_due_date`, for the equally frequent "what's due soon?" query.
- Indexes on `maintenance_logs.item_id` and `maintenance_logs.performed_date`, to speed up retrieving an item's full service history in chronological order.
- A view, `upcoming_maintenance`, joining `maintenance_tasks` with `items` and `rooms`, filtered to tasks due within 30 days.
- A view, `item_total_spend`, aggregating `maintenance_logs.cost` and `items.purchase_price` per item.

## 📤 Expected Output

Running `schema.sql` against a fresh SQLite database creates all seven tables, their constraints, indexes, and the two supporting views. `queries.sql` then demonstrates the database in action:

| Capability                                                                           | Supported                                                      |
|--------------------------------------------------------------------------------------|----------------------------------------------------------------|
| Add/update/remove properties, rooms, items, categories, providers, warranties, tasks | ✅                                                             |
| Query items by room or property                                                      | ✅                                                             |
| Query warranties that are active, expired, or expiring soon                          | ✅                                                             |
| Query maintenance history and total cost for a given item                            | ✅                                                             |
| Query maintenance tasks that are overdue or due soon                                 | ✅                                                             |
| Aggregate spend per item, category, or property                                      | ✅                                                             |
| Send notifications/reminders                                                         | ❌ (out of scope — belongs in an external app)                 |
| Track sold/discarded items without losing history                                    | ❌ (deleting an item cascades; would need an `is_active` flag) |

## 📚 What I Learned

By completing this project, I gained the following knowledge and skills:

- **End-to-End Database Design** – I practiced the full design process from scratch: scoping a problem, identifying entities, and translating real-world requirements into a normalized schema, rather than filling in a pre-defined structure.
- **Deliberate Scoping** – I learned the value of writing down explicitly what a system does *not* do, which forced clearer thinking about edge cases (e.g. sold items, multi-currency, IoT integration) up front.
- **Choosing `ON DELETE` Behavior Intentionally** – I reinforced that `CASCADE` and `SET NULL` aren't interchangeable defaults — the right choice depends on whether a child record has meaning without its parent.
- **`CHECK` Constraints for Business Rules** – I practiced encoding rules directly into the schema (date ordering, numeric ranges, enumerated values) so invalid data is rejected at the database level rather than relying on application code.
- **Index Design Driven by Query Patterns** – I learned to justify each index by the specific query it accelerates, rather than indexing every column indiscriminately.
- **Views for Encapsulating Complexity** – I gained practical experience using views to hide repeated join/aggregation logic behind a simple, reusable interface.
- **Entity Relationship Diagrams** – I practiced communicating a schema visually using Mermaid ERD syntax, in addition to describing it in prose.
- **Honest Documentation of Limitations** – I learned that a good design document doesn't just describe what a system does well — it also names its trade-offs and where a future version would need to evolve.

## 🔗 Task Source

This is the Final Project for [CS50's Introduction to Databases with SQL](https://cs50.harvard.edu/sql/), Harvard University - [Final Project](https://cs50.harvard.edu/sql/project/).

---

*This project is part of my learning journey through relational databases, SQL optimization, database indexing, query performance analysis, and efficient data retrieval as part of the CS50 SQL course.*