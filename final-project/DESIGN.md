# Design Document

By Şevval KAYALI

Video overview: <URL HERE>

## Scope
The purpose of this Visitor Management and Reporting database is to transform the paper-based visitor recording system into a digital one. The system aims to make visitor tracking more accessible and efficient by transforming paper-based records into usable and analyzable data.

The database is designed to reduce paper consumption and provide faster access to historical visitor records. It aims to support daily, weekly, and monthly reporting, allowing companies to analyze visitor traffic, frequent visitors, visits to employees, and average visit duration.

The intended users of the database are reception staff and company managers. Reception staff are responsible for registering visitors, creating visit records, and recording arrival and departure times. Company managers can use visitor reports to analyze visitor activity and support operational decision-making.

The database includes the following entities:

* Visitors: Basic visitor information and the companies they represent.

* Companies: Information about organizations associated with visitors.

* Employees: Employee names, departments, and positions.

* Departments: Different departments within the company.

* Visit Types: Categories representing different purposes of visits.

* Appointments: Information about scheduled visits and their statuses.

* Visits: Information about actual visits, including scheduled and walk-in visits, arrival and departure times, and additional notes.

Financial information, employee salaries, sensitive personal information, and other data unrelated to visitor management are outside the scope of this database.

## Functional Requirements

* Reception staff can create visit records.
* Reception staff can schedule an appointment.
* Reception staff can update the visit records upon check_out.
* reception staff can update the appointment in case os cancellation or no show. 
* Manager can access the records of visitors who are currently in the company.
* Manager can access the past records.
* Manager can see the average visit duration per employee.
* Manager can see the most frequently visited employee.
* Manager can see the the most frequent visitor.
* Manager can see daily, weekly, and monthly reports of the records.
* Admin can create new employee.
* Admin can create new department.
* Admin can soft delete an employee record.
* Admin can perform CRUD operations within the database.
## Representation

Entities are captured in SQLite tables with the following schema.

### Entities

The database includes the following entities:

### Visitors

The  `visitors` table includes:

* `id`, which specifies the unique ID for each visitor as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied, ensuring that every visitor can be uniquely identified.

* `name`, which specifies the visitor's full name as `TEXT`, given that TEXT is appropriate for storing names. The `NOT NULL` constraint ensures that every visitor has a name.

* `company_id`, which specifies the ID of the company associated with the visitor as an `INTEGER`. This column has the `FOREIGN KEY` constraint applied, referencing the id column in the companies table. This relationship ensures that a visitor can only be associated with an existing company. It can be `NULL` if the visitor does not represent a company.

### Companies

The `companies` table includes:

* `id`, which specifies the unique ID for each company as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.

* `name`, which specifies the company's name as `TEXT`. The `NOT NULL` constraint ensures that every company has a name, while the `UNIQUE` constraint prevents duplicate company records.

## Departments

The `departments` table includes:

* `id`, which specifies the unique ID for each department as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.
* `name`, which specifies the department's name as `TEXT`. The `NOT NULL` constraint ensures that a department always has a name. The `UNIQUE` constraint ensures that no two departments have the same name.

## Positions

The `positions` table includes:

* `id`, which specifies the unique ID for each position as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.
* `name`, which specifies the position title as `TEXT`. The `NOT NULL` constraint ensures that every position has a title, while the `UNIQUE` constraint prevents duplicate position names.

## Employees

The `employees` table includes:

* `id`, which specifies the unique ID for each employee as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.

* `name`, which specifies the employee's full name as `TEXT`. The `NOT NULL` constraint ensures that every employee has a name.

* `department_id`, which specifies the ID of the department to which the employee belongs as an `INTEGER`. This column has the `FOREIGN KEY` constraint applied, referencing the id column in the departments table. This ensures that every employee is associated with an existing department.

* `position_id`, which specifies the ID of the employee's position as an `INTEGER`. This column has the `FOREIGN KEY` constraint applied, referencing the id column in the positions table. This ensures that every employee is assigned an existing position.

## Visit Types

The `visit_types` table includes:

* `id`, which specifies the unique ID for each visit type as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.
* `name`, which specifies the category or purpose of a visit as `TEXT`. The `NOT NULL` constraint ensures that every visit type has a name, while the `UNIQUE` constraint prevents duplicate visit types.

## Appointments

The appointments table includes:

* `id`, which specifies the unique ID for each appointment as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.

* `employee_id`, which specifies the ID of the employee who is expected to meet the visitor as an `INTEGER`. This column has the `FOREIGN KEY` constraint applied, referencing the id column in the employees table.

* `visitor_id`, which specifies the ID of the visitor who has scheduled the appointment as an `INTEGER`. This column has the `FOREIGN KEY` constraint applied, referencing the id column in the visitors table.

* `status`, which specifies the current status of the appointment as `TEXT`. The `NOT NULL` constraint ensures that every appointment has a status. The `DEFAULT` `'scheduled'` constraint automatically assigns the status scheduled when a new appointment is created. A `CHECK` constraint restricts the possible values to scheduled, completed, cancelled, and no_show.

* `created_at`, which specifies the date and time when the appointment record was created. It is represented as `DATETIME`, with `DEFAULT CURRENT_TIMESTAMP` automatically assigning the current timestamp when a new appointment is inserted.

## Visits
The visits table includes:

* `id`, which specifies the unique ID for each visit as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.

* `employee_id`, which specifies the ID of the employee receiving the visitor as an `INTEGER`. This column has the `FOREIGN KEY` constraint applied, referencing the id column in the employees table.

* `visitor_id`, which specifies the ID of the visitor as an `INTEGER`. This column has the `FOREIGN KEY` constraint applied, referencing the id column in the visitors table.

* `visit_type_id`, which specifies the category of the visit as an `INTEGER`. This column has the `FOREIGN KEY` constraint applied, referencing the id column in the visit_types table.

* `appointment_id`, which specifies the ID of the appointment associated with the visit as an `INTEGER`. This column has the `FOREIGN KEY` constraint applied, referencing the id column in the appointments table. This field is optional because a visitor may arrive without a previously scheduled appointment.

* `check_in`, which specifies the date and time when the visitor checks in. It is represented as `DATETIME`, with `DEFAULT CURRENT_TIMESTAMP` automatically recording the current date and time when a visit is created.

* `check_out`, which specifies the date and time when the visitor leaves the facility. It is represented as `TEXT` to store the date and time in SQLite's supported textual datetime format. This field can remain NULL until the visitor checks out.

* `notes`, which stores additional information about the visit as `TEXT`. This field is optional and can be used to record relevant details about the visit.

### Relationships

The below entity relationship diagram describes the relationships among the entities in the database.

![ER Diagram](diagram.png)

As detailed by the diagram:

* One company can be associated with 0 to many visitors. 0, if no visitors from that company have been registered, and many if multiple visitors are associated with the same company. A visitor can be associated with 0 or 1 company, since some visitors may not represent a company.

* One department can have 0 to many employees. 0, if no employees have been assigned to that department, and many if multiple employees work in the same department. Each employee belongs to one and only one department.

* One position can be assigned to 0 to many employees. 0, if no employees currently hold that position, and many if multiple employees share the same position. Each employee has one and only one position.

* One visitor can make 0 to many appointments. 0, if the visitor has not scheduled any appointments, and many if the visitor schedules multiple appointments. Each appointment belongs to one and only one visitor.

* One employee can receive 0 to many appointments. 0, if no appointments have been assigned to that employee, and many if multiple visitors schedule appointments with the same employee. Each appointment is assigned to one and only one employee.

* One visitor can have 0 to many visit records. 0, if the visitor has never visited the facility, and many if the visitor has visited the facility multiple times. Each visit record belongs to one and only one visitor.

* One employee can receive 0 to many visits. 0, if the employee has never received a visitor, and many if multiple visits have been associated with that employee. Each visit is associated with one and only one employee.

* One visit type can be associated with 0 to many visits. 0, if no visits of that type have been recorded, and many if multiple visits share the same type. Each visit is assigned to one and only one visit type.

* An appointment can be associated with 0 to many visits. 0, if the appointment has not resulted in an actual visit, and many if multiple visit records are associated with the same appointment. Each visit can be associated with 0 or 1 appointment. 0, if the visitor arrives without a scheduled appointment, and 1 if the visit is associated with an existing appointment.
## Optimizations

Per the typical queries in `queries.sql`, reception staff and company managers frequently filter and aggregate visit records by host employee, visitor, and date range. For that reason, indexes are created on the `employee_id`, `visitor_id`, and `check_in` columns in the `visits` table to avoid full table scans when retrieving employee visit histories, identifying frequent visitors, and generating daily, weekly, or monthly traffic reports. Similarly, a composite index is created on the `status` and `scheduled_for` columns in the `appointments` table to speed up filtering upcoming and in-progress appointments, while a composite index on `department_id` and `position_id` in the `employees` table accelerates cross-department reporting joins.

To optimize real-time facility occupancy checks, a partial index is created on the `check_out` column in the `visits` table (`WHERE check_out IS NULL`). Because active visits represent only a small fraction of historical records, this partial index keeps memory overhead minimal while making current visitor lookups nearly instantaneous. In addition to indexing, three views—`active_visitors`, `employee_visit_record`, and `employee_avg_visit_record`—are defined to encapsulate recurring multi-table joins and `julianday()` duration calculations, allowing end users to retrieve complex operational reports with simple `SELECT` statements.

## Limitations

The current schema assumes individual visits and appointments occurring between a single visitor and a single host employee. Group meetings involving multiple company employees or multi-person visitor delegations cannot be represented under a single unified event without shifting to a many-to-many relationship using junction tables between visits and participants.

Furthermore, because the `name` columns in both `visitors` and `employees` enforce a `UNIQUE` constraint and the schema omits secondary personal identifiers such as email addresses, phone numbers, or national ID numbers, the database cannot represent two distinct individuals who share the exact same full name. Finally, the design models a single physical facility and does not track physical security details such as temporary visitor badge numbers, access card assignments, or multi-branch office locations.

