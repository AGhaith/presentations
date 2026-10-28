-- Instructor only. Run in a new, dedicated committee_workshop database.
-- Creates only public.users; it does not drop or overwrite existing tables.
BEGIN;
CREATE TABLE public.users (
  id INTEGER PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT UNIQUE,
  city TEXT NOT NULL,
  joined DATE DEFAULT CURRENT_DATE,
  track TEXT NOT NULL DEFAULT 'Backend' CHECK (track IN ('Backend', 'Frontend', 'Design', 'Data')),
  sessions_attended INTEGER NOT NULL DEFAULT 0 CHECK (sessions_attended >= 0),
  available_day TEXT NOT NULL DEFAULT 'Friday' CHECK (available_day IN ('Thursday', 'Friday', 'Saturday'))
);
COMMIT;
