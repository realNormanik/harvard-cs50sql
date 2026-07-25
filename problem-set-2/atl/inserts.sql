INSERT INTO passengers (first_name, last_name, age)
VALUES ("Amelia", "Earhart", 39);

INSERT INTO airlines (name)
VALUES ("Delta");

INSERT INTO concourses (airline_id, concourse)
VALUES (1, "A"), (1, "B"), (1, "C"), (1, "D"), (1, "T");

INSERT INTO flights (flight_number, airline_id, origin", "destination, departure_time, arrival_time)
VALUES ("300", 1, "ATL", "BOS", "2023-08-03 18:46", "2023-08-03 21:09");

INSERT INTO check_ins (passenger_id, flight_id, check_in_time)
VALUES (1, 1, "2023-08-03 15:03");