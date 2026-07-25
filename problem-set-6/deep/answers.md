# From the Deep

In this problem, you'll write freeform responses to the questions provided in the specification.

## Random Partitioning

Random partitioning ensures data is evenly distributed across boats regardless of when observations occur, which prevents any single boat from becoming a bottleneck. However, because there's no relationship between a timestamp and its storage location, queries for a specific time range must scan every boat, making reads inefficient.

## Partitioning by Hour

Partitioning by hour makes range queries very efficient, since a query for a known time window only needs to hit one boat. The major drawback is uneven load: because AquaByte collects most observations in the early morning hours, Boat A will store and process far more data than Boats B and C, creating a storage and performance imbalance.

## Partitioning by Hash Value

Hash partitioning avoids the hot-spot problem entirely, since hash values are evenly distributed regardless of when observations actually occur. It's also efficient for point lookups of a known timestamp. However, it's poor for range queries — since consecutive timestamps hash to arbitrary, unrelated values, a query for all observations in a given hour still requires scanning every boat.
