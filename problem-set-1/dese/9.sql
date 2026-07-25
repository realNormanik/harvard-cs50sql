SELECT name
FROM (
    SELECT districts.name AS name, SUM(expenditures.pupils) AS pupils
    FROM districts
    JOIN expenditures
    ON districts.id = expenditures.district_id
    GROUP BY districts.name
)
ORDER BY pupils ASC
LIMIT 1;
