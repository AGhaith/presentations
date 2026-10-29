-- PostgreSQL recap | NUSU GitHub & Databases workshop
-- Open in Beekeeper Studio using your existing workshop connection.
-- Prerequisite: run 01-schema.sql and 02-seed.sql once in an empty database.
-- Run each SELECT separately to compare results. Run the CRUD block in full.
-- This file does not create tables or permanently change the workshop data.

-- 1. From files to a database
-- Scattered CSV files make validation, querying and concurrent edits harder.
-- A database organizes data and applies rules consistently.
-- A table has columns (fields) and rows (records).
-- public is the schema; users is our one workshop table.
-- Its columns: id, name, email, city, joined, track,
-- sessions_attended, available_day.
SELECT * FROM public.users;

-- 2. Read: choose columns and filter rows
-- SQL keywords describe the operation; single quotes surround text values.
SELECT name, email
FROM public.users
WHERE city = 'Cairo';

-- AND requires every condition to match. >= means greater than or equal to.
SELECT name, city, sessions_attended
FROM public.users
WHERE city = 'Giza'
  AND track = 'Design'
  AND sessions_attended >= 2;

-- OR allows either city. Parentheses group it before applying AND.
SELECT name, city, track
FROM public.users
WHERE (city = 'Cairo' OR city = 'Giza')
  AND track = 'Backend';

-- 3. CRUD: Create, Read, Update, Delete
-- BEGIN starts a transaction; ROLLBACK undoes every change in it.
-- Run everything from BEGIN through ROLLBACK together.
-- ID 1001 must be unused (the original seed uses 1-1000).
-- If a statement fails, run ROLLBACK before trying again.
BEGIN;

INSERT INTO public.users (id, name, city)
VALUES (1001, 'Mona Said', 'Cairo');
-- Other columns use their defaults or NULL where allowed by the schema.

SELECT * FROM public.users WHERE id = 1001;

UPDATE public.users
SET city = 'Giza'
WHERE id = 1001;

SELECT * FROM public.users WHERE id = 1001;

DELETE FROM public.users
WHERE id = 1001;

SELECT * FROM public.users WHERE id = 1001;
-- No rows: the demo member was deleted within this transaction.

ROLLBACK;
-- All changes above are undone. The original 1,000 rows remain.
-- Without WHERE, UPDATE and DELETE affect every row: check it first.

-- 4. Keys, constraints and relationships
-- PRIMARY KEY: a unique, non-NULL identifier (users.id).
-- NOT NULL: a value is required. UNIQUE: duplicate non-NULL emails fail.
-- DEFAULT supplies an omitted value. CHECK restricts allowed values.
-- A foreign key references a key in another table.
-- Slide example, for reading only (do not create another workshop table):
-- CREATE TABLE registrations (
--   id INTEGER PRIMARY KEY,
--   user_id INTEGER NOT NULL REFERENCES public.users(id),
--   event TEXT NOT NULL,
--   status TEXT NOT NULL
-- );
-- One-to-many: a user can have many registrations; each belongs to one user.
-- Many-to-many: registrations could link users and a separate events table
-- using user_id and event_id. Our runnable kit keeps only public.users.

-- 5. Aggregate functions: summarize many rows in one result
SELECT
  COUNT(*) AS members,
  SUM(sessions_attended) AS total_sessions,
  AVG(sessions_attended) AS average_sessions,
  MIN(sessions_attended) AS fewest_sessions,
  MAX(sessions_attended) AS most_sessions
FROM public.users;
-- members = 1000 with the original seed.

-- COUNT(*) counts rows; COUNT(email) counts non-NULL emails.
-- SUM, AVG, MIN and MAX ignore NULL values.
SELECT COUNT(*) AS members, COUNT(email) AS members_with_email
FROM public.users;

-- MIN and MAX also work with dates.
SELECT MIN(joined) AS earliest_join_date, MAX(joined) AS latest_join_date
FROM public.users;

-- WHERE filters rows before the aggregate is calculated.
SELECT COUNT(*) AS backend_members
FROM public.users
WHERE track = 'Backend';

-- 6. SQL and NoSQL
-- PostgreSQL is relational: tables, defined columns, constraints and keys.
-- Other SQL database examples from the deck: MySQL and SQLite.
-- NoSQL covers document, key-value and graph models.
-- MongoDB is the document example; its JSON-like documents are not SQL.

-- 7. Pair challenge recap
-- Write one query returning one row with one number: 67.
-- Combine COUNT(*) with the city, track, attendance and availability criteria
-- supplied by the instructor. Show the query/result and explain your filters.
-- The first verified correct query wins; then submit your answer through a PR.

-- 8. Git/GitHub connection (terminal commands, not SQL)
-- Git tracks local history; GitHub hosts the repository and pull requests.
-- Review status/diff, add your answer .sql file, commit, push your branch,
-- then open a pull request for review using the workshop's Git workflow.
