-- In this SQL file, write (and comment!) the schema of your database, including the CREATE TABLE, CREATE INDEX, CREATE VIEW, etc. statements that compose it--Represent the employees in the company
CREATE TABLE
    IF NOT EXISTS "employees" (
        "id" INTEGER,
        "first_name" TEXT NOT NULL,
        "last_name" TEXT NOT NULL,
        "department_id" INTEGER NOT NULL,
        "position" TEXT NOT NULL,
        PRIMARY KEY ("id"),
        FOREIGN KEY ("department_id") REFERENCES "departments" ("id")
    );

--Represent the Visitors
CREATE TABLE
    IF NOT EXISTS "visitors" (
        "id" INTEGER NOT NULL,
        "first_name" text NOT NULL,
        "last_name" text NOT NULL,
        "company_id" INTEGER,
        PRIMARY KEY ("id"),
        FOREIGN KEY ("company_id") REFERENCES "companies" ("id")
    );

--Represent the Companies
CREATE TABLE
    IF NOT EXISTS "companies" (
        "id" INTEGER,
        "name" TEXT UNIQUE,
        PRIMARY KEY ("id")
    );

--Represent Departments
CREATE TABLE
    IF NOT EXISTS "departments" (
        "id" INTEGER NOT NULL,
        "name" TEXT UNIQUE,
        PRIMARY KEY ("id")
    );

--Represent Visit types
CREATE TABLE
    IF NOT EXISTS "visit_types" (
        "id" INTEGER NOT NULL,
        "name" text NOT NULL,
        PRIMARY key ("id")
    );

--Represent Appointments
CREATE TABLE
    IF NOT EXISTS "appointments" (
        "id" INTEGER NOT NULL,
        "visitor_id" INTEGER,
        "employee_id" INTEGER,
        "appointment_date" TEXT,
        "visit_type_id" INTEGER,
        "topic" text,
        "status" TEXT NOT NULL DEFAULT 'scheduled' CHECK (
            "status" IN ('scheduled', 'completed', 'cancelled', 'no_show')
        ),
        "created_at" DATETIME DEFAULT CURRENT_TIMESTAMP,
        PRIMARY KEY ("id"),
        FOREIGN KEY ("visitor_id") REFERENCES "visitors" ("id"),
        FOREIGN KEY ("employee_id") REFERENCES "employees" ("id"),
        FOREIGN KEY ("visit_type_id") REFERENCES "visit_types" ("id")
    );

--Represent Visits
CREATE TABLE
    IF NOT EXISTS "visits" (
        "id" INTEGER NOT NULL,
        "visitor_id" INTEGER,
        "employee_id" INTEGER,
        "appointment_id" INTEGER,
        "visit_type_id" INTEGER,
        "check_in" DATETIME DEFAULT CURRENT_TIMESTAMP,
        "check_out" text,
        "notes" text,
        PRIMARY KEY ("id"),
        FOREIGN KEY ("visitor_id") REFERENCES "visitors" ("id"),
        FOREIGN key ("appointment_id") REFERENCES "appointments" ("id"),
        FOREIGN key ("visit_type_id") REFERENCES "visit_types" ("id"),
        FOREIGN key ("employee_id") REFERENCES "employees" ("id")
    );

--Represent Visit Logs
CREATE TABLE IF NOT EXISTS "visit_logs"(
    "id" INTEGER NOT NULL PRIMARY KEY,
    "visit_id" INTEGER,
    "action" TEXT,
    "created_at" DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY ("visit_id") references "visits"("id")
);

-- Speeds up retrieving logs for a specific visit.
CREATE INDEX "visit_logs_visit_id_index"
ON "visit_logs" ("visit_id");

CREATE INDEX "visits_employee_id_index" ON "visits" ("employee_id");

CREATE INDEX "appointment_date_index" ON "appointments" ("appointment_date");

CREATE INDEX "active_visits_index" ON "visits" ("employee_id")
WHERE
    "check_out" IS NULL;

CREATE INDEX "visitor_name_index"
ON "visitors" ("last_name", "first_name");

-- automatically creates a log when a visitor checks in.
CREATE TRIGGER "visitor_check_in_log"
AFTER INSERT ON "visits"
FOR EACH ROW
BEGIN
INSERT INTO "visit_logs"(
    "visit_id",
    "action"
)
VALUES(
    NEW.id,
    'check_in'
);
END;

-- automatically creates a log when a visitor checks out.
CREATE TRIGGER "visitor_check_out_log"
AFTER UPDATE OF "check_out" ON "visits"
FOR EACH ROW
WHEN NEW.check_out IS NOT NULL
AND OLD.check_out IS NULL
BEGIN INSERT INTO "visit_logs"(
    "visit_id",
    "action"
)
VALUES(
    NEW.id,
    'check_out'
);
END;

--
CREATE TRIGGER "appointment_complete"
AFTER update OF "check_out" ON "visits"
FOR EACH ROW
BEGIN UPDATE "appointments"
SET "status"='completed'
where "id"=NEW.appointment_id;
END;


