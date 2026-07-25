-- Passengers: just the essentials
CREATE TABLE passengers (
    id INTEGER,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    age INTEGER NOT NULL CHECK(age >= 0),
    PRIMARY KEY(id)
);

-- Airlines operating out of ATL
CREATE TABLE airlines (
    id INTEGER,
    name TEXT NOT NULL,
    PRIMARY KEY(id)
);

-- Which concourse(s) each airline operates out of
CREATE TABLE airline_concourses (
    id INTEGER,
    airline_id INTEGER NOT NULL,
    concourse TEXT NOT NULL CHECK(concourse IN ("A","B","C","D","E","F","T")),
    PRIMARY KEY(id),
    FOREIGN KEY(airline_id) REFERENCES airlines(id),
    UNIQUE(airline_id, concourse)
);

-- Flights operated by an airline, between two airports
CREATE TABLE flights (
    id INTEGER,
    flight_number INTEGER NOT NULL,
    airline_id INTEGER NOT NULL,
    origin_airport TEXT NOT NULL,
    destination_airport TEXT NOT NULL,
    departure_time TEXT NOT NULL,
    arrival_time TEXT NOT NULL,
    PRIMARY KEY(id),
    FOREIGN KEY(airline_id) REFERENCES airlines(id)
);

-- Check-ins: when a passenger checks in for a given flight
CREATE TABLE check_ins (
    id INTEGER,
    passenger_id INTEGER NOT NULL,
    flight_id INTEGER NOT NULL,
    check_in_time TEXT NOT NULL,
    PRIMARY KEY(id),
    FOREIGN KEY(passenger_id) REFERENCES passengers(id),
    FOREIGN KEY(flight_id) REFERENCES flights(id)
);
