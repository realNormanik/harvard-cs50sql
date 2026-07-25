-- HomeKeeper: database schema
-- Tracks properties, rooms, items, warranties, service providers,
-- and both scheduled and historical home maintenance.

PRAGMA foreign_keys = ON;

-- Represents each physical property owned or rented by the household.
CREATE TABLE properties (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    address TEXT,
    purchase_date NUMERIC
);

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

-- Lookup table used to group similar items (e.g., "Appliance", "Electronics").
CREATE TABLE categories (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL UNIQUE
);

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

-- Represents contractors, repair technicians, and companies who perform work.
CREATE TABLE service_providers (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL,
    specialty TEXT,
    phone TEXT,
    email TEXT,
    rating INTEGER CHECK (rating IS NULL OR rating BETWEEN 1 AND 5)
);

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

-- Optimizations
--------------------------------------------------------------------------------

-- Speeds up browsing/filtering items by room or category.
CREATE INDEX idx_items_room ON items(room_id);
CREATE INDEX idx_items_category ON items(category_id);

-- Speeds up "which warranties are expiring soon?" range queries.
CREATE INDEX idx_warranties_end_date ON warranties(end_date);
CREATE INDEX idx_warranties_item ON warranties(item_id);

-- Speeds up "what maintenance is due soon?" queries.
CREATE INDEX idx_maintenance_tasks_next_due ON maintenance_tasks(next_due_date);
CREATE INDEX idx_maintenance_tasks_item ON maintenance_tasks(item_id);
CREATE INDEX idx_maintenance_tasks_room ON maintenance_tasks(room_id);

-- Speeds up retrieving an item"s full service history in chronological order.
CREATE INDEX idx_maintenance_logs_item_date ON maintenance_logs(item_id, performed_date);
CREATE INDEX idx_maintenance_logs_task ON maintenance_logs(task_id);
CREATE INDEX idx_maintenance_logs_provider ON maintenance_logs(provider_id);

-- Views
--------------------------------------------------------------------------------

-- Lists maintenance tasks due within the next 30 days, joined with
-- readable item/room/property names so applications don"t need to
-- repeat this join and date filter in every query.
CREATE VIEW upcoming_maintenance AS
SELECT
    maintenance_tasks.id AS task_id,
    maintenance_tasks.title,
    maintenance_tasks.next_due_date,
    maintenance_tasks.priority,
    items.name AS item_name,
    rooms.name AS room_name,
    properties.name AS property_name
FROM maintenance_tasks
LEFT JOIN items ON items.id = maintenance_tasks.item_id
LEFT JOIN rooms ON rooms.id = COALESCE(maintenance_tasks.room_id, items.room_id)
LEFT JOIN properties ON properties.id = rooms.property_id
WHERE maintenance_tasks.next_due_date <= date("now", "+30 days")
ORDER BY maintenance_tasks.next_due_date ASC;

-- Aggregates purchase price and total maintenance cost per item, to
-- answer "how much have I spent on this item in total?" without
-- requiring the application layer to compute the aggregation itself.
CREATE VIEW item_total_spend AS
SELECT
    items.id AS item_id,
    items.name AS item_name,
    items.purchase_price,
    COALESCE(SUM(maintenance_logs.cost), 0) AS total_maintenance_cost,
    COALESCE(items.purchase_price, 0) + COALESCE(SUM(maintenance_logs.cost), 0) AS total_cost_of_ownership
FROM items
LEFT JOIN maintenance_logs ON maintenance_logs.item_id = items.id
GROUP BY items.id;

-- Lists warranties that are still active, along with days remaining,
-- to answer "which warranties are still valid, and for how long?"
CREATE VIEW active_warranties AS
SELECT
    warranties.id AS warranty_id,
    items.name AS item_name,
    warranties.provider,
    warranties.end_date,
    CAST(julianday(warranties.end_date) - julianday("now") AS INTEGER) AS days_remaining
FROM warranties
JOIN items ON items.id = warranties.item_id
WHERE warranties.end_date >= date("now")
ORDER BY warranties.end_date ASC;
