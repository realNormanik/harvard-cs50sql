SELECT title, topic
FROM episodes
WHERE season = 1
AND topic IS NOT NULL;
