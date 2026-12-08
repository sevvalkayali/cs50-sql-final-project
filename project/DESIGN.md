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

### Entities

In this section you should answer the following questions:

* Which entities will you choose to represent in your database?
* What attributes will those entities have?
* Why did you choose the types you did?
* Why did you choose the constraints you did?

### Relationships

In this section you should include your entity relationship diagram and describe the relationships between the entities in your database.

## Optimizations

In this section you should answer the following questions:

* Which optimizations (e.g., indexes, views) did you create? Why?

## Limitations

In this section you should answer the following questions:

* What are the limitations of your design?
* What might your database not be able to represent very well?
