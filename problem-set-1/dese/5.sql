SELECT city, COUNT(*) AS schools
FROM schools
WHERE type = "Public School"
GROUP BY city
HAVING schools <= 3
ORDER BY schools DESC, city ASC;
