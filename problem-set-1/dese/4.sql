SELECT city, COUNT(*) AS schools
FROM schools
WHERE type = "Public School"
GROUP BY city
ORDER BY schools DESC, city ASC
LIMIT 10;
