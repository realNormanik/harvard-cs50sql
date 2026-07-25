CREATE VIEW june_vacancies AS
SELECT listings.id AS id,
       listings.property_type AS property_type,
       listings.host_name AS host_name,
       COUNT(availabilities.id) AS days_vacant
FROM listings
JOIN availabilities ON listings.id = availabilities.listing_id
WHERE availabilities.available = "TRUE"
  AND strftime("%Y-%m", availabilities.date) = "2023-06"
GROUP BY listings.id;
