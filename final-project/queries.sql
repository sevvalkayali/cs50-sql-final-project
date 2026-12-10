-- ==========================================
-- 1. SEED DATA (INSERT)
-- ==========================================

-- Add departments
INSERT INTO "departments" ("name") VALUES
    ('Human Resources'),
    ('Information Technology'),
    ('Finance'),
    ('Operations'),
    ('Marketing');

-- Add positions
INSERT INTO "positions" ("name") VALUES
    ('Manager'),
    ('Specialist'),
    ('Software Developer'),
    ('Coordinator'),
    ('Intern');

-- Add employees
INSERT INTO "employees" ("name", "department_id", "position_id") VALUES
    ('Ahmet Yılmaz', 2, 1),
    ('Ayşe Kaya', 1, 2),
    ('Mehmet Demir', 2, 3),
    ('Zeynep Çelik', 3, 1),
    ('Can Öztürk', 4, 4);

-- Add companies
INSERT INTO "companies" ("name") VALUES
    ('TechNova Solutions'),
    ('Ege Lojistik A.Ş.'),
    ('Anadolu Finans Danışmanlık'),
    ('Kuzey Yazılım');

-- Add visitors
INSERT INTO "visitors" ("name", "company_id") VALUES
    ('Selin Arslan', 1),
    ('Burak Şahin', 2),
    ('Elif Yıldız', NULL),
    ('Emre Koç', 3),
    ('Deniz Aydın', 4);

-- Add visit types
INSERT INTO "visit_types" ("name") VALUES
    ('Business Meeting'),
    ('Job Interview'),
    ('Technical Maintenance'),
    ('Delivery / Courier'),
    ('Audit / Consultation');

-- Schedule appointments
INSERT INTO "appointments" ("employee_id", "visitor_id", "scheduled_for", "status") VALUES
    (1, 1, '2026-12-08 10:00:00', 'scheduled'),
    (2, 3, '2026-12-09 14:00:00', 'scheduled'),
    (3, 5, '2026-12-10 13:00:00', 'scheduled'),
    (4, 4, '2026-12-07 15:00:00', 'scheduled'),
    (5, 2, '2026-12-06 11:00:00', 'scheduled');

-- Record completed scheduled visits (check_out updated afterward to trigger completion)
INSERT INTO "visits" ("employee_id", "visitor_id", "visit_type_id", "appointment_id", "check_in", "notes") VALUES
    (1, 1, 1, 1, '2026-12-08 10:00:00', 'Q4 server infrastructure planning'),
    (2, 3, 2, 2, '2026-12-09 14:00:00', 'Junior developer interview');

-- Record completed walk-in visits
INSERT INTO "visits" ("employee_id", "visitor_id", "visit_type_id", "appointment_id", "check_in", "check_out", "notes") VALUES
    (5, 2, 4, NULL, '2026-12-09 16:00:00', '2026-12-09 16:20:00', 'Signed supply chain contracts delivered'),
    (1, 5, 3, NULL, '2026-12-05 09:30:00', '2026-12-05 12:00:00', 'Firewall hardware inspection');

-- Record active visits currently inside the facility
INSERT INTO "visits" ("employee_id", "visitor_id", "visit_type_id", "appointment_id", "check_in", "notes") VALUES
    (3, 5, 1, 3, '2026-12-10 13:00:00', 'API integration review'),
    (4, 4, 5, NULL, '2026-12-10 13:20:00', 'Year-end tax audit preparation');

-- ==========================================
-- 2. UPDATES & TRANSACTIONS
-- ==========================================

-- Update visit check-out time (automatically sets linked appointment status to 'completed')
UPDATE "visits"
SET "check_out" = '2026-12-08 11:15:00'
WHERE "id" = 1;

UPDATE "visits"
SET "check_out" = '2026-12-09 14:45:00'
WHERE "id" = 2;

-- Update appointment status for cancellation and no-show cases
UPDATE "appointments"
SET "status" = 'cancelled'
WHERE "id" = 4;

UPDATE "appointments"
SET "status" = 'no_show'
WHERE "id" = 5;

-- Register a new walk-in visitor and create their visit atomically using a transaction
BEGIN TRANSACTION;

INSERT INTO "visitors" ("name", "company_id")
VALUES ('Mert Yılmaz', (SELECT "id" FROM "companies" WHERE "name" = 'TechNova Solutions'));

INSERT INTO "visits" ("employee_id", "visitor_id", "visit_type_id", "notes")
VALUES (
    (SELECT "id" FROM "employees" WHERE "name" = 'Ahmet Yılmaz'),
    last_insert_rowid(),
    (SELECT "id" FROM "visit_types" WHERE "name" = 'Business Meeting'),
    'Unscheduled partnership discussion'
);

COMMIT;

-- ==========================================
-- 3. REPORTING & ANALYTICAL QUERIES (SELECT)
-- ==========================================

-- Find all visitors currently inside the facility using the active_visitors view
SELECT *
FROM "active_visitors";

-- Find all past and current visits for a given employee
SELECT
    "visitors"."name" AS "visitor_name",
    "visit_types"."name" AS "visit_type",
    "visits"."check_in",
    "visits"."check_out",
    "visits"."notes"
FROM "visits"
JOIN "visitors" ON "visits"."visitor_id" = "visitors"."id"
JOIN "visit_types" ON "visits"."visit_type_id" = "visit_types"."id"
WHERE "visits"."employee_id" = (
    SELECT "id"
    FROM "employees"
    WHERE "name" = 'Ahmet Yılmaz'
)
ORDER BY "visits"."check_in" DESC;

-- Find the average visit duration per employee using the view
SELECT *
FROM "employee_avg_visit_record"
ORDER BY "average visit duration" DESC;

-- Find the average visit duration for a specific employee
SELECT *
FROM "employee_avg_visit_record"
WHERE "employee name" = (
    SELECT "name"
    FROM "employees"
    WHERE "name" = 'Ayşe Kaya'
);

-- Find the most frequently visited employee
SELECT
    "employees"."name" AS "employee_name",
    "departments"."name" AS "department",
    COUNT("visits"."id") AS "total_visits"
FROM "visits"
JOIN "employees" ON "visits"."employee_id" = "employees"."id"
JOIN "departments" ON "employees"."department_id" = "departments"."id"
GROUP BY "employees"."id"
ORDER BY "total_visits" DESC
LIMIT 1;

-- Find the most frequent visitor
SELECT
    "visitors"."name" AS "visitor_name",
    "companies"."name" AS "company_name",
    COUNT("visits"."id") AS "visit_count"
FROM "visits"
JOIN "visitors" ON "visits"."visitor_id" = "visitors"."id"
LEFT JOIN "companies" ON "visitors"."company_id" = "companies"."id"
GROUP BY "visitors"."id"
ORDER BY "visit_count" DESC
LIMIT 1;

-- Generate daily visit report
SELECT
    strftime('%Y-%m-%d', "check_in") AS "visit_day",
    COUNT("id") AS "total_visits"
FROM "visits"
GROUP BY "visit_day"
ORDER BY "visit_day" DESC;

-- Generate weekly visit report
SELECT
    strftime('%Y-W%W', "check_in") AS "visit_week",
    COUNT("id") AS "total_visits"
FROM "visits"
GROUP BY "visit_week"
ORDER BY "visit_week" DESC;

-- Generate monthly visit report
SELECT
    strftime('%Y-%m', "check_in") AS "visit_month",
    COUNT("id") AS "total_visits"
FROM "visits"
GROUP BY "visit_month"
ORDER BY "visit_month" DESC;

-- Find departments with above-average visit volume using a CTE
WITH "department_visits" AS (
    SELECT
        "departments"."name" AS "department_name",
        COUNT("visits"."id") AS "visit_count"
    FROM "visits"
    JOIN "employees" ON "visits"."employee_id" = "employees"."id"
    JOIN "departments" ON "employees"."department_id" = "departments"."id"
    GROUP BY "departments"."id"
)
SELECT
    "department_name",
    "visit_count"
FROM "department_visits"
WHERE "visit_count" >= (
    SELECT AVG("visit_count")
    FROM "department_visits"
)
ORDER BY "visit_count" DESC;