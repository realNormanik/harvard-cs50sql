-- schema.sql
-- MySQL Database Schema for LinkedIn
-- Usage:
--   CREATE DATABASE `linkedin`;
--   USE `linkedin`;
--   SOURCE schema.sql;

-- ============================================================
-- Table: users
-- He represents the platform's users.
-- ============================================================
CREATE TABLE `users` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `first_name` VARCHAR(64) NOT NULL,
  `last_name` VARCHAR(64) NOT NULL,
  `username` VARCHAR(32) NOT NULL,
  `password_hash` CHAR(128) NOT NULL,
  `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE (`username`)
);

-- ============================================================
-- Table: schools
-- It represents the official accounts of schools and universities.
-- ============================================================
CREATE TABLE `schools` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `name` VARCHAR(128) NOT NULL,
  `type` ENUM("Primary", "Secondary", "Higher Education") NOT NULL,
  `location` VARCHAR(128) NOT NULL,
  `founded_year` SMALLINT UNSIGNED NOT NULL,
  PRIMARY KEY (`id`)
);

-- ============================================================
-- Table: companies
-- It represents the official websites of companies.
-- ============================================================
CREATE TABLE `companies` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `name` VARCHAR(128) NOT NULL,
  `industry` ENUM("Technology", "Education", "Business") NOT NULL,
  `location` VARCHAR(128) NOT NULL,
  PRIMARY KEY (`id`)
);

-- ============================================================
-- Table: connections
-- A mutual (bidirectional) relationship between two users.
-- CHECK ensures that user1_id < user2_id to avoid duplicates
-- (A, B) and (B, A) for the same relationship.
-- ============================================================
CREATE TABLE `connections` (
  `user1_id` INT UNSIGNED NOT NULL,
  `user2_id` INT UNSIGNED NOT NULL,
  `connected_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`user1_id`, `user2_id`),
  FOREIGN KEY (`user1_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  FOREIGN KEY (`user2_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  CHECK (`user1_id` < `user2_id`)
);

-- ============================================================
-- Table: school_affiliations
-- The user"s affiliation with the school (what their student status was or is).
-- ============================================================
CREATE TABLE `school_affiliations` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `school_id` INT UNSIGNED NOT NULL,
  `degree` VARCHAR(32) NOT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE DEFAULT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  FOREIGN KEY (`school_id`) REFERENCES `schools` (`id`) ON DELETE CASCADE,
  CHECK (`end_date` IS NULL OR `end_date` >= `start_date`)
);

-- ============================================================
-- Table: company_affiliations
-- The user"s affiliation with the company (employment history).
-- ============================================================
CREATE TABLE `company_affiliations` (
  `id` INT UNSIGNED AUTO_INCREMENT,
  `user_id` INT UNSIGNED NOT NULL,
  `company_id` INT UNSIGNED NOT NULL,
  `title` VARCHAR(64) NOT NULL,
  `start_date` DATE NOT NULL,
  `end_date` DATE DEFAULT NULL,
  PRIMARY KEY (`id`),
  FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  FOREIGN KEY (`company_id`) REFERENCES `companies` (`id`) ON DELETE CASCADE,
  CHECK (`end_date` IS NULL OR `end_date` >= `start_date`)
);

-- ============================================================
-- Sample data (Sample Data)
-- ============================================================
INSERT INTO `users` (`first_name`, `last_name`, `username`, `password_hash`)
VALUES
  ("Claudine", "Gay", "claudine", "password"),
  ("Reid", "Hoffman", "reid", "password");

INSERT INTO `schools` (`name`, `type`, `location`, `founded_year`)
VALUES
  ("Harvard University", "Higher Education", "Cambridge, Massachusetts", 1636);

INSERT INTO `companies` (`name`, `industry`, `location`)
VALUES
  ("LinkedIn", "Technology", "Sunnyvale, California");

INSERT INTO `school_affiliations` (`user_id`, `school_id`, `degree`, `start_date`, `end_date`)
VALUES
  (
    (SELECT `id` FROM `users` WHERE `username` = "claudine"),
    (SELECT `id` FROM `schools` WHERE `name` = "Harvard University"),
    "PhD",
    "1993-01-01",
    "1998-12-31"
  );

INSERT INTO `company_affiliations` (`user_id`, `company_id`, `title`, `start_date`, `end_date`)
VALUES
  (
    (SELECT `id` FROM `users` WHERE `username` = "reid"),
    (SELECT `id` FROM `companies` WHERE `name` = "LinkedIn"),
    "CEO and Chairman",
    "2003-01-01",
    "2007-02-01"
  );
