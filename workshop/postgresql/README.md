# One-table workshop database

Use your existing PostgreSQL connection in Beekeeper Studio.

1. Run **01-schema.sql** to create `public.users`.
2. Run **02-seed.sql** to insert 1,000 fictional members.
3. Check the import:

```sql
SELECT COUNT(*) FROM public.users;
-- 1000
```

The table has `id`, `name`, `email`, `city`, `joined`, `track`, `sessions_attended`, and `available_day`.

The challenge filter returns exactly 67 members:

```sql
SELECT *
FROM public.users
WHERE city = 'Cairo'
  AND track = 'Backend'
  AND sessions_attended >= 3
  AND available_day = 'Saturday'
ORDER BY id;
```

There are no pair accounts, extra schemas, extra tables or additional setup scripts. Pairs are simply groups working together.

For live INSERT, UPDATE and DELETE demonstrations, use a transaction and finish with `ROLLBACK;` so the challenge data remains unchanged. The seeded IDs are 1–1000, so use an unused ID such as 1001 for a demonstration insert.

The scripts create and insert data without dropping existing tables. Run them once in the intended empty workshop database; they are not reset scripts.

## Presentation recap

Open **03-recap.sql** in Beekeeper Studio after setup. It recaps database basics, SELECT, WHERE/AND/OR, CRUD, keys and relationships, aggregate functions, SQL vs NoSQL, and the challenge/submission workflow. Run SELECT examples separately and the complete BEGIN-to-ROLLBACK CRUD block together; its changes are undone. The relationship example is commented out so the kit still uses only `public.users`.
