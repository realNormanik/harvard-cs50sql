DROP VIEW IF EXISTS message;
DROP TABLE IF EXISTS triplets;

-- 1. A small table to hold the cipher itself: which sentence, where to
--    start reading, how many characters to read, and in what order
--    the resulting phrases should be strung together
CREATE TABLE triplets (
    sentence_id INTEGER,
    start INTEGER,
    length INTEGER
);

-- 2. The eight triplets found on the detective's desk, in the order given
INSERT INTO triplets (sentence_id, start, length) VALUES
(14, 98, 4),
(114, 3, 5),
(618, 72, 9),
(630, 7, 3),
(932, 12, 5),
(2230, 50, 7),
(2346, 44, 10),
(3041, 14, 5);

-- 3. Decode the message: for each triplet, pull the matching sentence
--    and extract the specified substring, in the original triplet order
CREATE VIEW message AS
SELECT substr(sentences.sentence, triplets.start, triplets.length) AS phrase
FROM triplets
JOIN sentences ON triplets.sentence_id = sentences.id
ORDER BY triplets.rowid;
