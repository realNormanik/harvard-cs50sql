-- HomeKeeper: representative queries
-- Grouped by operation type (INSERT, SELECT, UPDATE, DELETE).
--
-- NOTE ON DATES: all dates below are written relative to date('now')
-- (e.g., date('now', '+10 days')) rather than fixed calendar dates.
-- This means the demo data stays meaningful no matter when this file
-- is actually run, and the sample SELECT queries below will always
-- return non-empty results.
--
-- NOTE ON STRUCTURE: rows are split into two groups. "Core demo data"
-- is never deleted or pushed out of range by the UPDATE/DELETE
-- statements below, so it remains available to demonstrate the
-- upcoming_maintenance, item_total_spend, and active_warranties views
-- even after the entire file has been executed. "Practice data" exists
-- solely to demonstrate UPDATE/DELETE syntax and its cascading effects.

-- INSERT — core demo data
--------------------------------------------------------------------------------

INSERT INTO properties (name, address, purchase_date)
VALUES ('Main House', 'ul. Kwiatowa 12, Pruszków', '2019-06-01');

INSERT INTO rooms (property_id, name, floor)
VALUES (1, 'Kitchen', 'Ground Floor');

INSERT INTO rooms (property_id, name, floor)
VALUES (1, 'Living Room', 'Ground Floor');

INSERT INTO categories (name)
VALUES ('Major Appliance');

INSERT INTO service_providers (name, specialty, phone, email, rating)
VALUES ('CoolFix Sp. z o.o.', 'Appliance Repair', '+48 500 100 200', 'kontakt@coolfix.pl', 5);

INSERT INTO items (room_id, category_id, name, brand, model, serial_number, purchase_date, purchase_price, retailer)
VALUES (1, 1, 'Refrigerator', 'Bosch', 'KGN39VLEB', 'SN123456789', '2023-03-15', 3499.00, 'MediaExpert');

-- Warranty ending within the next 60 days, so it shows up in the
-- active_warranties demo query.
INSERT INTO warranties (item_id, provider, start_date, end_date, coverage_details, document_url)
VALUES (1, 'Bosch', date('now', '-1 year'), date('now', '+45 days'),
        'Parts and labor for manufacturing defects', 'https://example.com/docs/warranty1.pdf');

-- Recurring task due within the next 30 days, so it shows up in
-- the upcoming_maintenance demo query.
INSERT INTO maintenance_tasks (item_id, title, description, frequency_days, next_due_date, priority)
VALUES (1, 'Clean condenser coils', 'Vacuum the coils on the back/underside of the fridge',
        180, date('now', '+10 days'), 'medium');

-- One-off task tied to a room rather than a specific item, also due
-- within the next 30 days.
INSERT INTO maintenance_tasks (room_id, title, description, next_due_date, priority)
VALUES (1, 'Repaint kitchen ceiling', NULL, date('now', '+20 days'), 'low');

-- A completed job tied to the recurring task above.
INSERT INTO maintenance_logs (task_id, item_id, provider_id, performed_date, cost, notes)
VALUES (1, 1, 1, date('now', '-30 days'), 150.00, 'Coils cleaned, no issues found');

-- An unscheduled/DIY repair (no task_id, no provider), contributing
-- to the item's total cost of ownership.
INSERT INTO maintenance_logs (item_id, performed_date, cost, notes)
VALUES (1, date('now', '-10 days'), 0, 'Replaced door seal myself after noticing a small leak');


-- INSERT — practice data (used only to demonstrate UPDATE/DELETE below)
--------------------------------------------------------------------------------

INSERT INTO rooms (property_id, name, floor)
VALUES (1, 'Storage', 'Basement');

INSERT INTO service_providers (name, specialty, phone, email, rating)
VALUES ('Temp Serwis', 'General Repair', '+48 600 300 400', 'kontakt@tempserwis.pl', 3);

INSERT INTO items (room_id, category_id, name, brand, model, serial_number, purchase_date, purchase_price, retailer)
VALUES (2, 1, 'Washing Machine', 'Samsung', 'WW90T4540AE', 'SN987654321', '2022-01-10', 2199.00, 'MediaExpert');

INSERT INTO items (room_id, category_id, name, brand, model, purchase_date, purchase_price)
VALUES (3, 1, 'Old Toolbox', 'Stanley', NULL, '2015-05-01', 89.00);

-- Recurring task used to demonstrate advancing next_due_date via UPDATE.
INSERT INTO maintenance_tasks (item_id, title, frequency_days, next_due_date, priority)
VALUES (3, 'Check drain hose', 30, date('now', '+5 days'), 'low');

-- One-off task used to demonstrate DELETE (cancelling a task).
INSERT INTO maintenance_tasks (item_id, title, next_due_date, priority)
VALUES (3, 'Descale washing machine', date('now', '+100 days'), 'low');

-- Log entry used to demonstrate DELETE (removing a mistaken entry).
INSERT INTO maintenance_logs (item_id, provider_id, performed_date, cost, notes)
VALUES (3, 2, date('now', '-5 days'), 80.00, 'Entered by mistake — wrong appliance');


-- SELECT
--------------------------------------------------------------------------------

-- List all items in a given room, most recently purchased first.
SELECT id, name, brand, model, purchase_date, purchase_price
FROM items
WHERE room_id = 1
ORDER BY purchase_date DESC;

-- List all items in a given property, across all its rooms.
SELECT items.name, items.brand, rooms.name AS room_name
FROM items
JOIN rooms ON rooms.id = items.room_id
JOIN properties ON properties.id = rooms.property_id
WHERE properties.name = 'Main House';

-- List all items by category.
SELECT items.name, categories.name AS category
FROM items
JOIN categories ON categories.id = items.category_id
ORDER BY categories.name, items.name;

-- Find warranties expiring within the next 60 days (using the active_warranties view).
SELECT item_name, provider, end_date, days_remaining
FROM active_warranties
WHERE days_remaining <= 60;

-- Find all expired warranties.
SELECT items.name AS item_name, warranties.provider, warranties.end_date
FROM warranties
JOIN items ON items.id = warranties.item_id
WHERE warranties.end_date < date('now')
ORDER BY warranties.end_date DESC;

-- List maintenance tasks due in the next 30 days (using the upcoming_maintenance view).
SELECT title, next_due_date, priority, item_name, room_name, property_name
FROM upcoming_maintenance;

-- List all overdue maintenance tasks (next_due_date already in the past).
SELECT title, next_due_date, priority
FROM maintenance_tasks
WHERE next_due_date < date('now')
ORDER BY next_due_date ASC;

-- Full maintenance history for a single item, most recent first.
SELECT
    maintenance_logs.performed_date,
    maintenance_logs.cost,
    maintenance_logs.notes,
    service_providers.name AS provider_name
FROM maintenance_logs
LEFT JOIN service_providers ON service_providers.id = maintenance_logs.provider_id
WHERE maintenance_logs.item_id = 1
ORDER BY maintenance_logs.performed_date DESC;

-- Total cost of ownership (purchase price + all maintenance) per item (using the item_total_spend view).
SELECT item_name, purchase_price, total_maintenance_cost, total_cost_of_ownership
FROM item_total_spend
ORDER BY total_cost_of_ownership DESC;

-- Total maintenance spend grouped by category, across all items.
SELECT
    categories.name AS category,
    COALESCE(SUM(maintenance_logs.cost), 0) AS total_spent
FROM categories
LEFT JOIN items ON items.category_id = categories.id
LEFT JOIN maintenance_logs ON maintenance_logs.item_id = items.id
GROUP BY categories.id
ORDER BY total_spent DESC;

-- Total maintenance spend grouped by property.
SELECT
    properties.name AS property_name,
    COALESCE(SUM(maintenance_logs.cost), 0) AS total_spent
FROM properties
LEFT JOIN rooms ON rooms.property_id = properties.id
LEFT JOIN items ON items.room_id = rooms.id
LEFT JOIN maintenance_logs ON maintenance_logs.item_id = items.id
GROUP BY properties.id
ORDER BY total_spent DESC;

-- Find the top-rated service providers who specialize in a given field.
SELECT name, specialty, phone, email, rating
FROM service_providers
WHERE specialty = 'Appliance Repair'
ORDER BY rating DESC;

-- Search items by keyword in name, brand, or model.
SELECT name, brand, model
FROM items
WHERE name LIKE '%fridge%'
   OR name LIKE '%Refrigerator%'
   OR brand LIKE '%Bosch%'
   OR model LIKE '%Bosch%';

-- Count how many items each provider has serviced, and the total billed.
SELECT
    service_providers.name AS provider_name,
    COUNT(maintenance_logs.id) AS jobs_completed,
    SUM(maintenance_logs.cost) AS total_billed
FROM service_providers
JOIN maintenance_logs ON maintenance_logs.provider_id = service_providers.id
GROUP BY service_providers.id
ORDER BY total_billed DESC;


-- UPDATE
--------------------------------------------------------------------------------

-- Move the refrigerator to a different room (e.g., after rearranging
-- furniture). Both rooms exist for the rest of the file, so this only
-- changes which room name shows up in later queries — it does not
-- remove the item from the demo data.
UPDATE items
SET room_id = 2
WHERE id = 1;

-- Advance a recurring task's next due date after it has just been
-- completed (practice data — does not affect the core demo queries).
UPDATE maintenance_tasks
SET next_due_date = date(next_due_date, '+' || frequency_days || ' days')
WHERE id = 3;

-- Correct a service provider's contact phone number (cosmetic change,
-- does not remove any data used by the demo queries).
UPDATE service_providers
SET phone = '+48 500 999 888'
WHERE name = 'CoolFix Sp. z o.o.';

-- Extend a warranty after purchasing an extended coverage plan. The
-- new end date is still within 60 days of today, so the warranty
-- keeps showing up in the active_warranties demo query.
UPDATE warranties
SET end_date = date('now', '+55 days'),
    coverage_details = 'Extended: parts and labor for manufacturing defects'
WHERE id = 1;

-- Raise the priority of a maintenance task (cosmetic change, task
-- remains within the 30-day window used by upcoming_maintenance).
UPDATE maintenance_tasks
SET priority = 'high'
WHERE id = 2;


-- DELETE
--------------------------------------------------------------------------------
-- Every statement below targets practice data only (item 3, its tasks,
-- the Storage room, and the Temp Serwis provider), so none of it
-- affects the core demo data used by the three key SELECT queries
-- (upcoming_maintenance, item_total_spend, active_warranties).

-- Remove a maintenance log entry that was logged by mistake.
DELETE FROM maintenance_logs
WHERE notes = 'Entered by mistake — wrong appliance';

-- Cancel a scheduled maintenance task (its historical logs, if any,
-- are kept, since maintenance_logs.task_id uses ON DELETE SET NULL).
DELETE FROM maintenance_tasks
WHERE title = 'Descale washing machine';

-- Remove a service provider the household no longer works with
-- (past maintenance_logs referencing it are kept, provider_id becomes NULL).
DELETE FROM service_providers
WHERE name = 'Temp Serwis';

-- Remove an item entirely (its warranties and maintenance tasks are
-- removed via ON DELETE CASCADE; its maintenance_logs remain, with
-- item_id set to NULL, preserving the cost history).
DELETE FROM items
WHERE name = 'Washing Machine';

-- Remove a room (its items are un-assigned via ON DELETE SET NULL,
-- not deleted — the Old Toolbox will remain with room_id = NULL).
DELETE FROM rooms
WHERE name = 'Storage';


-- FINAL CHECK
--------------------------------------------------------------------------------
-- The three queries below are the ones featured in the video demo.
-- They are guaranteed to return at least one row, even after every
-- INSERT/UPDATE/DELETE statement above has been executed, because the
-- core demo data (item 1, its warranty, and its two maintenance tasks)
-- is never touched by the practice UPDATE/DELETE statements.

SELECT title, next_due_date, priority, item_name, room_name
FROM upcoming_maintenance;

SELECT item_name, purchase_price, total_maintenance_cost, total_cost_of_ownership
FROM item_total_spend;

SELECT item_name, provider, end_date, days_remaining
FROM active_warranties
WHERE days_remaining <= 60;
