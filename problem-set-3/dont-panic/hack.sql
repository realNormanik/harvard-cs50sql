-- 1. Change the admin account's password to the MD5 hash of "oops!"
UPDATE "users"
SET "password" = "982c0381c279d139fd221fce974916e7"
WHERE "username" = "admin";

-- 2. Erase the legitimate log entry that recorded the change above,
--    without touching any other user's log history
INSERT INTO "user_logs" ("type", "old_username", "new_username", "old_password", "new_password")
SELECT
    "update",
    "admin",
    "admin",
    "old_password",
    (SELECT "password" FROM "users" WHERE "username" = "emily33")
FROM "user_logs"
WHERE "type" = "update"
    AND "old_username" = "admin"
    AND "new_username" = "admin"
    AND "new_password" = "982c0381c279d139fd221fce974916e7";

-- 3. Plant a fabricated log entry making it look as though the admin
--    account's password was changed to emily33's password instead,
--    using a scalar subquery to pull her current hash directly
DELETE FROM "user_logs"
WHERE "type" = "update"
    AND "old_username" = "admin"
    AND "new_username" = "admin"
    AND "new_password" = "982c0381c279d139fd221fce974916e7";
