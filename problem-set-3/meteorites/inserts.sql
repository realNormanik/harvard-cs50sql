.schema meteorites

SELECT "id", "name", "year" FROM "meteorites" ORDER BY "id" LIMIT 10;

SELECT COUNT(*) FROM "meteorites" WHERE "mass" IS NULL;

SELECT COUNT(*) FROM "meteorites";

SELECT "mass", "lat", "long" FROM "meteorites" WHERE "mass" IS NOT NULL LIMIT 10;
