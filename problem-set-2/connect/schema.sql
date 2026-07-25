-- Users of the platform
CREATE TABLE users (
    id INTEGER,
    first_name TEXT NOT NULL,
    last_name TEXT NOT NULL,
    username TEXT NOT NULL UNIQUE,
    password TEXT NOT NULL,
    PRIMARY KEY (id)
);

-- Schools and universities with official pages
CREATE TABLE schools (
    id INTEGER,
    name TEXT NOT NULL,
    type TEXT NOT NULL,
    location TEXT NOT NULL,
    founded INTEGER,
    PRIMARY KEY (id)
);

-- Companies with official pages
CREATE TABLE companies (
    id INTEGER,
    name TEXT NOT NULL,
    industry TEXT NOT NULL,
    location TEXT NOT NULL,
    PRIMARY KEY (id)
);

-- Mutual (two-way) connections between users, stored once per pair
CREATE TABLE connections (
    user_id INTEGER,
    connected_user_id INTEGER,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (connected_user_id) REFERENCES users(id),
    PRIMARY KEY (user_id, connected_user_id),
    CHECK (user_id < connected_user_id)
);

-- A user's affiliation with a school (attendance/degree)
CREATE TABLE affiliations_schools (
    id INTEGER,
    user_id INTEGER NOT NULL,
    school_id INTEGER NOT NULL,
    start_date NUMERIC NOT NULL,
    end_date NUMERIC,
    degree TEXT,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (school_id) REFERENCES schools(id)
);

-- A user's affiliation with a company (employment)
CREATE TABLE affiliations_companies (
    id INTEGER,
    user_id INTEGER NOT NULL,
    company_id INTEGER NOT NULL,
    start_date NUMERIC NOT NULL,
    end_date NUMERIC,
    title TEXT,
    PRIMARY KEY (id),
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (company_id) REFERENCES companies(id)
);
