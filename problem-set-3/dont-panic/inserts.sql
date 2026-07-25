SELECT "password" FROM "users" WHERE "username" = "admin";

SELECT * FROM "user_logs" WHERE "new_password" = "982c0381c279d139fd221fce974916e7";

SELECT * FROM "user_logs"
WHERE "old_username" = "admin" AND "new_username" = "admin"
AND "new_password" = (SELECT "password" FROM "users" WHERE "username" = "emily33");
