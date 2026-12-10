PRAGMA foreign_keys = ON;

---------- DROP EXISTING OBJECTS ----------

DROP VIEW IF EXISTS "employee_visit_record";
DROP VIEW IF EXISTS "employee_avg_visit_record";

DROP TRIGGER IF EXISTS "appointment_in_progress";
DROP TRIGGER IF EXISTS "appointment_complete";
DROP TRIGGER IF EXISTS "validate_checkout";

DROP TABLE IF EXISTS "visits";
DROP TABLE IF EXISTS "appointments";
DROP TABLE IF EXISTS "employees";
DROP TABLE IF EXISTS "visitors";
DROP TABLE IF EXISTS "departments";
DROP TABLE IF EXISTS "positions";
DROP TABLE IF EXISTS "companies";
DROP TABLE IF EXISTS "visit_types";

----------TABLES----------

--Departments table

create table departments(
"id" integer primary key autoincrement,
"name" text not null unique
);

--Positions table

create table positions(
"id" integer primary key autoincrement,
"name" text not null unique
);

--Employees table

create table employees(
"id" integer primary key autoincrement,
"name" text not null unique,
"department_id" integer not null,
"position_id" integer not null,
foreign key ("department_id") references "departments"("id"),
foreign key ("position_id") references "positions"("id")
);

--companies table

create table companies(
"id" integer primary key autoincrement,
"name" text not null unique
);

--Visitors table

create table visitors(
"id" integer primary key autoincrement,
"name" text not null unique,
"company_id" integer,
foreign key ("company_id") references "companies"("id")
);

--visit_types table

create table visit_types(
"id" integer primary key autoincrement,
"name" text not null unique
);

--Appointments table

create table appointments(
"id" integer primary key autoincrement,
"employee_id" integer not null,
"visitor_id" integer not null,
"scheduled_for" datetime,
"status" TEXT NOT NULL DEFAULT 'scheduled' CHECK (
            "status" IN ('scheduled', 'completed', 'cancelled', 'no_show','in_progress')
        ),
"created_at" datetime default current_timestamp,
foreign key("employee_id") references "employees"("id"),
foreign key("visitor_id") references "visitors"("id")
);

--Visits table

create table "visits"(
"id" integer primary key autoincrement,
"employee_id" Integer not null,
"visitor_id" integer not null,
"visit_type_id" integer not null,
"appointment_id" integer ,
"check_in" datetime default current_timestamp,
"check_out" text,
"notes" text,
foreign key("employee_id") references "employees"("id"),
foreign key("appointment_id") references "appointments" ("id"),
foreign key("visitor_id") references "visitors"("id")
);

----------TRIGGERS----------

--Trigger for updating appointment status after visit

CREATE TRIGGER "appointment_complete"
AFTER UPDATE OF "check_out" ON "visits"
FOR EACH ROW 
WHEN OLD.check_out IS NULL
AND NEW.check_out IS NOT NULL
AND NEW.appointment_id IS NOT NULL
BEGIN UPDATE "appointments"
SET "status"='completed'
WHERE "id"=NEW.appointment_id;
END;

-- Trigger for not allowing defining the chek_out time befor check_in time

CREATE TRIGGER "validate_checkout"
BEFORE UPDATE OF "check_out" ON "visits"
FOR EACH ROW 
WHEN NEW.check_out IS NOT NULL
AND  NEW.check_out< OLD.check_in
BEGIN SELECT RAISE(ABORT,'Checkout cannot be earlier than check-in.');
END;

--Trigger for updating appointment status after creating a visit record

CREATE TRIGGER "appointment_in_progress"
AFTER INSERT ON "visits"
FOR EACH ROW
WHEN NEW.appointment_id IS NOT NULL
BEGIN UPDATE "appointments"
SET "status"='in_progress'
WHERE id=NEW.appointment_id
AND "status"='scheduled';
END;

----------VIEWS----------

--view for viewing all of the visits an employee 1 had

CREATE VIEW IF NOT EXISTS "employee_visit_record" AS 
SELECT employees.name as 'employee name',visitors.name as 
'visitor name',visit_types.name as 'visit type' ,ROUND(
    (julianday(visits.check_out) - julianday(visits.check_in)) * 1440,
    2
) AS "visit duration (minutes)"
FROM visits 
JOIN employees ON visits.employee_id=employees.id
JOIN visitors ON visits.visitor_id=visitors.id
JOIN visit_types ON visits.visit_type_id=visit_types.id
WHERE "visits"."employee_id"=(SELECT "id" FROM "employees" WHERE "name"='Bill GATES');


--view for viewing all of the average visit durations per employee had
CREATE VIEW IF NOT EXISTS "employee_avg_visit_record" AS 
SELECT employees.name as 'employee name',ROUND(
    AVG(
        (julianday(visits.check_out) - julianday(visits.check_in)) * 1440
    ),
    2
) AS "average visit duration"
FROM visits 
JOIN employees ON visits.employee_id=employees.id
JOIN visitors ON visits.visitor_id=visitors.id
JOIN visit_types ON visits.visit_type_id=visit_types.id
WHERE visits.check_out IS NOT NULL
GROUP BY visits.employee_id;

--View for active visitors

CREATE VIEW IF NOT EXISTS "active_visitors" AS
SELECT visitors.name as "visitor name",employees.name AS "Employee Name" FROM visitors
join visits on visitors.id=visits.visitor_id
join employees on visits.employee_id=employees.id
where visits.check_out is null;

---------- INDEXES ----------

-- Speeds up employee-based visit lookups and average duration calculations
CREATE INDEX "idx_visits_employee_id" ON "visits" ("employee_id");

-- Speeds up visitor history and frequent visitor queries
CREATE INDEX "idx_visits_visitor_id" ON "visits" ("visitor_id");

-- Speeds up daily, weekly, and monthly date-range reporting
CREATE INDEX "idx_visits_check_in" ON "visits" ("check_in");

-- Partial index to quickly list visitors currently inside the facility
CREATE INDEX "idx_visits_active" ON "visits" ("check_out") WHERE "check_out" IS NULL;

-- Speeds up filtering scheduled or active appointments by status and date
CREATE INDEX "idx_appointments_status_date" ON "appointments" ("status", "scheduled_for");

-- Speeds up employee lookups by department and position
CREATE INDEX "idx_employees_dept_pos" ON "employees" ("department_id", "position_id");