.bail on
.mode csv
.import meteorites.csv temp_meteorites

CREATE TABLE "meteorites" (
    "id" INTEGER,
    "name" TEXT NOT NULL,
    "class" TEXT NOT NULL,
    "mass" NUMERIC,
    "discovery" TEXT NOT NULL CHECK("discovery" IN ("Fell", "Found")),
    "year" NUMERIC,
    "lat" NUMERIC,
    "long" NUMERIC,
    PRIMARY KEY("id")
);

INSERT INTO "meteorites" ("name", "class", "mass", "discovery", "year", "lat", "long")
SELECT
    "name",
    "class",
    ROUND(CAST(NULLIF(TRIM("mass"), '') AS REAL), 2),
    "discovery",
    NULLIF(TRIM("year"), ''),
    ROUND(CAST(NULLIF(TRIM("lat"), '') AS REAL), 2),
    ROUND(CAST(NULLIF(TRIM("long"), '') AS REAL), 2)
FROM "temp_meteorites"
WHERE "nametype" != 'Relict'
ORDER BY "year" ASC, "name" ASC;

DROP TABLE "temp_meteorites";
