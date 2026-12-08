# Design Document

By Şevval KAYALI

Video overview: <URL HERE>

## Scope

The purpose of this database is to manage and track visitors entering and leaving a company. The system stores visitor information, the employees they are visiting, the purpose of their visits, and their arrival and departure times.

In addition, the database supports daily, weekly, and monthly reports to help management monitor visitor traffic more efficiently. These reports provide insights into visitor activity, employee visits, and overall visitor patterns within the company.

The database includes the following entities:

* Visitors,including their basic informations and the company/organizations they represent.
* Companies,including the names and types of organizations associated with visitors.
* Employees,including their names,departments and positions.
* Departments,representing the different departments within the company.
* Visits,including the visitor,the employee they are meeting. The purpose of the visit,entry and exist times and additional notes.

Out of scope are employee salaries,financial records,payroll information and other data unrelated to visitor management. 

## Functional Requirements

In this section you should answer the following questions:

* What should a user be able to do with your database?
* What's beyond the scope of what a user should be able to do with your database?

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
