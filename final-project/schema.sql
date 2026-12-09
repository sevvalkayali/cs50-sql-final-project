drop table if exists employees
drop table if exists visitors
drop table if exists visits
drop table if exists appointments
drop table if exists departments
drop table if exists positions
drop table if exists companies
drop table if exists visit_types
----------TABLES----------

--Departments table

create table departments(
"id" integer primary key auto increment,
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
foreign key "department_id" references "departments"("id"),
foreign key "position_id" references "positions"("id")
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
"company_id" integer
foreign key "company_id" references "companies"("id")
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
AND WHEN NEW.check_out< OLD.check_in
BEGIN SELECT RAISE(ABORT,'Checkout cannot be earlier than check-in.');
END;

--Trigger for updating appointment status after creating a visit record

CREATE TRIGGER "appointment_in_progress"
AFTER INSERT OF "check_in" ON "visits"
FOR EACH ROW 
AND OLD.appointment_id IS NOT NULL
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
WHERE "visits.employee_id"=(SELECT "id" FROM "employees" WHERE "name"='Bill GATES');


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
GROUP BY visits.employee_id;