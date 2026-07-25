WITH per_hit AS (
    SELECT players.id, players.first_name, players.last_name, salaries.salary / performances.H AS dph
    FROM players
    JOIN salaries ON players.id = salaries.player_id
    JOIN performances
      ON salaries.player_id = performances.player_id
      AND salaries.year = performances.year
    WHERE salaries.year = 2001 AND performances.H > 0
    ORDER BY dph ASC
    LIMIT 10
),
per_rbi AS (
    SELECT players.id, players.first_name, players.last_name, salaries.salary / performances.RBI AS dpr
    FROM players
    JOIN salaries ON players.id = salaries.player_id
    JOIN performances
      ON salaries.player_id = performances.player_id
      AND salaries.year = performances.year
    WHERE salaries.year = 2001 AND performances.RBI > 0
    ORDER BY dpr ASC
    LIMIT 10
)
SELECT per_hit.first_name, per_hit.last_name
FROM per_hit
JOIN per_rbi ON per_hit.id = per_rbi.id
ORDER BY per_hit.id ASC;
