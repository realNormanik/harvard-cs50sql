# Design Document

By _realNormanik

Video overview: [https://youtu.be/rI3-WLssAgE](https://youtu.be/rI3-WLssAgE)

## Scope

The purpose of this database, HomeKeeper, is to help a household keep track of everything it owns, where each item is located, when it was purchased, whether it is still under warranty, and when it needs to be maintained or serviced. It is meant to replace the scattered mix of paper receipts, spreadsheets, and memory that most people rely on to answer questions like "Is the fridge still under warranty?", "Who serviced the boiler last year, and how much did that cost?", or "What maintenance is coming up this month?"

Included in the scope of the database is:

* **Properties**, the physical homes owned or rented by the household (a household may have more than one, e.g., a primary residence and a vacation home).
* **Rooms**, the spaces within each property, used to organize items by location.
* **Categories**, used to group similar items (e.g., "Major Appliance", "Electronics", "HVAC", "Furniture").
* **Items**, the physical possessions being tracked, along with their purchase details.
* **Warranties**, linked to items, tracking coverage windows and providers.
* **Service providers**, the companies or individuals who perform maintenance or repairs.
* **Maintenance tasks and logs**, both the schedule of upcoming/recurring work and the historical record of work actually performed, including cost.

Beyond the scope of the database is anything related to multi-user accounts or permissions (the database assumes a single household managing its own data), insurance claims processing, real-time data from smart-home/IoT sensors, and storage of the actual binary files for photos or scanned receipts — only URLs or file paths to such documents are stored, not the files themselves.

## Functional Requirements

This database supports:

* Adding, updating, and removing properties, rooms, items, categories, service providers, warranties, and maintenance tasks/logs.
* Querying which items are located in a given room or property.
* Querying which items have warranties that are active, expired, or expiring soon.
* Querying the maintenance history and total cost of servicing a given item over time.
* Querying which maintenance tasks are currently overdue or due soon, so the household can plan ahead.
* Aggregating total spend on maintenance and repairs per item, per category, or per property, to support budgeting decisions.

Beyond the scope of what a user can do with this database: it does not send notifications or reminders itself (that logic would live in an external application built on top of the database), and it does not gracefully track items that have been sold or discarded — deleting an item also removes its associated warranty and maintenance history, so a household that wants to retain historical records for items no longer owned would need to add an "is active" style flag rather than deleting rows outright.

## Representation

### Entities

The database includes seven entities, implemented as the following tables.

#### Properties

The `properties` table stores information about each physical property the household owns or rents. It includes:

* `id`, an `INTEGER` that serves as the primary key, with `AUTOINCREMENT` so IDs are never reused.
* `name`, `TEXT`, a human-readable label such as "Main House" or "Lake Cottage". This is required (`NOT NULL`).
* `address`, `TEXT`, the mailing address of the property.
* `purchase_date`, `NUMERIC` (stored as an ISO-8601 date), the date the property was acquired.

#### Rooms

The `rooms` table stores the rooms within a property. It includes:

* `id`, an `INTEGER` primary key.
* `property_id`, an `INTEGER` foreign key referencing `properties.id`. Each room belongs to exactly one property, so this column is `NOT NULL`.
* `name`, `TEXT NOT NULL`, e.g. "Kitchen" or "Garage".
* `floor`, `TEXT`, an optional label such as "Ground Floor" or "Basement".

A `UNIQUE(property_id, name)` constraint prevents duplicate room names within the same property.

#### Categories

The `categories` table is a small lookup table used to group items (e.g., "Major Appliance", "Electronics", "HVAC", "Furniture"). It includes:

* `id`, `INTEGER` primary key.
* `name`, `TEXT NOT NULL UNIQUE`, so the same category cannot be entered twice.

I chose to make this a separate lookup table rather than a plain text column on `items` in order to avoid inconsistent spelling/casing of category names and to make it trivial to rename a category everywhere at once.

#### Items

The `items` table is the heart of the database, representing every physical possession being tracked. It includes:

* `id`, `INTEGER` primary key.
* `room_id`, `INTEGER`, a foreign key referencing `rooms.id`, indicating where the item is located. This is nullable, since an item might be in storage or not yet assigned to a room.
* `category_id`, `INTEGER`, a foreign key referencing `categories.id`. Nullable, in case an item has not yet been categorized.
* `name`, `TEXT NOT NULL`, e.g. "Refrigerator".
* `brand`, `TEXT`, and `model`, `TEXT`, the manufacturer and model number.
* `serial_number`, `TEXT`, useful for warranty claims and service calls.
* `purchase_date`, `NUMERIC`, and `purchase_price`, `NUMERIC`, self-explanatory.
* `retailer`, `TEXT`, where the item was purchased.
* `notes`, `TEXT`, free-form notes.

I used `ON DELETE SET NULL` on the `room_id` and `category_id` foreign keys, so that deleting a room or category does not destroy item records — it simply un-assigns them, which felt safer than cascading deletes for data that took effort to enter.

#### Warranties

The `warranties` table tracks warranty coverage for items. It includes:

* `id`, `INTEGER` primary key.
* `item_id`, `INTEGER NOT NULL`, a foreign key referencing `items.id`. Here I used `ON DELETE CASCADE`, since a warranty has no meaning without its item.
* `provider`, `TEXT`, the company providing the warranty (which may differ from the retailer).
* `start_date` and `end_date`, `NUMERIC`, defining the coverage window. A `CHECK(end_date > start_date)` constraint enforces logical date ordering.
* `coverage_details`, `TEXT`, a description of what is covered.
* `document_url`, `TEXT`, a link or path to a scanned copy of the warranty document.

#### Service Providers

The `service_providers` table stores contractors, repair technicians, and companies. It includes:

* `id`, `INTEGER` primary key.
* `name`, `TEXT NOT NULL`.
* `specialty`, `TEXT`, e.g. "Plumbing", "HVAC", "Electrical".
* `phone`, `TEXT`, and `email`, `TEXT`.
* `rating`, `INTEGER`, a personal 1–5 rating, constrained via `CHECK(rating BETWEEN 1 AND 5)` so invalid ratings cannot be entered.

#### Maintenance Tasks

The `maintenance_tasks` table stores the schedule of recurring or planned maintenance work. It includes:

* `id`, `INTEGER` primary key.
* `item_id`, `INTEGER`, a foreign key referencing `items.id`. Nullable, since some tasks apply to a room or the property generally (e.g., "Clean gutters") rather than to a single item.
* `room_id`, `INTEGER`, a foreign key referencing `rooms.id`, for the same reason.
* `title`, `TEXT NOT NULL`, e.g. "Replace HVAC filter".
* `frequency_days`, `INTEGER`, how often the task recurs, in days. `NULL` for one-off tasks.
* `next_due_date`, `NUMERIC NOT NULL`, when the task is next due.
* `priority`, `TEXT`, constrained via `CHECK(priority IN ('low', 'medium', 'high'))`.

#### Maintenance Logs

The `maintenance_logs` table is the historical record of work actually performed. It includes:

* `id`, `INTEGER` primary key.
* `task_id`, `INTEGER`, a foreign key referencing `maintenance_tasks.id`. Nullable, since not all performed work originates from a scheduled task (e.g., emergency repairs).
* `item_id`, `INTEGER`, a foreign key referencing `items.id`, nullable for the same reason `maintenance_tasks.item_id` is nullable.
* `provider_id`, `INTEGER`, a foreign key referencing `service_providers.id`. Nullable, since some maintenance is done by the household itself (DIY).
* `performed_date`, `NUMERIC NOT NULL`.
* `cost`, `NUMERIC NOT NULL DEFAULT 0`, constrained via `CHECK(cost >= 0)`.
* `notes`, `TEXT`.

I chose `NUMERIC` for all date and monetary columns, which is SQLite's conventional affinity for both ISO-8601 date strings and decimal-like values, and I favored `TEXT` for anything free-form or identifier-like (names, notes, URLs) rather than constraining it further, since that data does not need to support arithmetic or precise range comparisons.

### Relationships

The entity relationship diagram below describes the relationships between the entities in the database.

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

As detailed by the diagram:

* One property can contain many rooms, but each room belongs to exactly one property (one-to-many).
* One room can contain many items, but each item belongs to at most one room (one-to-many, with `room_id` nullable on `items`).
* One category can classify many items, but each item belongs to at most one category (one-to-many).
* One item can have many warranties over its lifetime (e.g., a manufacturer's warranty followed by an extended warranty), but each warranty belongs to exactly one item (one-to-many).
* One item — or, alternatively, one room — can have many scheduled maintenance tasks, but each task references at most one item and one room (one-to-many from both sides, generally mutually exclusive in practice).
* One maintenance task can be fulfilled multiple times over its life, since each recurrence produces a new log entry, so one task relates to many logs (one-to-many).
* One service provider can perform many maintenance logs, but each log references at most one provider (one-to-many, nullable to allow for DIY work).

## Optimizations

Several indexes are created to optimize for the queries the database is expected to serve most often:

* An index on `items.room_id` and `items.category_id`, since browsing items by room or category is a core use case.
* An index on `warranties.end_date`, since one of the most common queries is "which warranties are expiring soon?" — a range query that benefits significantly from an index.
* An index on `maintenance_tasks.next_due_date`, for the same reason — the "what's due soon?" query is run frequently and benefits from sorting/filtering on this column.
* An index on `maintenance_logs.item_id` and `maintenance_logs.performed_date`, to speed up retrieving an item's full service history in chronological order.

Two views are also defined in `schema.sql`:

* `upcoming_maintenance`, which joins `maintenance_tasks` with `items` and `rooms` and filters to tasks due within the next 30 days, so applications don't need to repeat this join/filter logic in every query.
* `item_total_spend`, which aggregates `maintenance_logs.cost` and `items.purchase_price` per item, to answer "how much have I spent on this item in total?" without requiring the application layer to compute the aggregation itself.

## Limitations

The current design assumes a single household with no concept of user accounts or permissions; anyone with access to the database can view or modify all data. It also does not gracefully track the disposal or sale of items — deleting an item cascades and permanently removes its warranty and maintenance history, so households that want to retain historical records for sold items would need to add an `is_active` flag or an archival mechanism instead of using `DELETE`.

The design also assumes a single currency for all cost and price fields; a multi-currency household would need to add a `currency` column alongside each monetary value. Finally, `maintenance_tasks.frequency_days` models recurrence as a fixed number of days, which works well for tasks like "every 90 days" but does not cleanly express calendar-based recurrence such as "every first Monday of the month" — a more sophisticated recurrence-rule format (e.g., iCalendar's RRULE) would be needed to support that in a future version.
