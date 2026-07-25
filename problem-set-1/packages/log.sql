-- *** The Lost Letter ***

-- Find sender address.
SELECT *
FROM addresses
WHERE address = "900 Somerville Avenue";

-- Find recipient address. The description contains a typo,
-- so search for the actual street name.
SELECT *
FROM addresses
WHERE address LIKE "%Finnigan%";

-- Find the package sent between those addresses.
SELECT *
FROM packages
WHERE from_address_id = 432
  AND to_address_id = 854;

-- Check package scans.
SELECT *
FROM scans
WHERE package_id = 384
ORDER BY timestamp;

-- Find final location.
SELECT *
FROM addresses
WHERE id = 854;


-- *** The Devious Delivery ***

-- Find packages with no sender address.
SELECT *
FROM packages
WHERE from_address_id IS NULL;

-- Check scans for that package.
SELECT *
FROM scans
WHERE package_id = 5098
ORDER BY timestamp;

-- Determine final location.
SELECT *
FROM addresses
WHERE id = 348;


-- *** The Forgotten Gift ***

-- Find sender and recipient addresses.
SELECT *
FROM addresses
WHERE address IN ("109 Tileston Street", "728 Maple Place");

-- Find the package.
SELECT *
FROM packages
WHERE from_address_id = 9873
  AND to_address_id = 4983;

-- Check package history.
SELECT *
FROM scans
WHERE package_id = 9523
ORDER BY timestamp;

-- Determine where the package currently is.
SELECT *
FROM addresses
WHERE id = 7432;

-- Determine who currently has the package.
SELECT *
FROM drivers
WHERE id = 17;
