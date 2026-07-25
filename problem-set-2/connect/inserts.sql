INSERT INTO users (first_name, last_name, username, password)
VALUES ("Alan", "Garber", "alan", "password"),
       ("Reid", "Hoffman", "reid", "password");

INSERT INTO schools (name, type, location, founded)
VALUES ("Harvard University", "University", "Cambridge, Massachusetts", 1636);

INSERT INTO companies (name, industry, location)
VALUES ("LinkedIn", "Technology", "Sunnyvale, California");

INSERT INTO affiliations_schools (user_id, school_id, start_date, end_date, degree)
VALUES (1, 1, "1973-09-01", "1976-06-01", "BA");

INSERT INTO affiliations_companies (user_id, company_id, start_date, end_date, title)
VALUES (2, 1, "2003-01-01", "2007-02-01", "CEO and Chairman");
