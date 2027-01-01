EventHive — Event Management & Ticket Booking System
Batch 8 · Assignment 3 · PostgreSQL
Project Overview
EventHive is a PostgreSQL database project for an event management and ticket booking system.

It stores users, events, and bookings, and answers practical questions such as which events have never received a booking, which events are popular, and how much revenue each event has earned from confirmed bookings.

The project demonstrates relational database design using primary keys, foreign keys, constraints, and the four core SQL query types: joins, existence checks, filtering, and grouping.
Design Considerations
- The database has three tables: users, events, and bookings.
- Users can have two roles: attendee and organizer. The default role is attendee.
- Both attendees and organizers can book tickets. However, an organizer can only book tickets for events organized by someone else.
- One organizer can organize multiple events, but each event belongs to one organizer.
- One user can make multiple bookings, and one event can receive multiple bookings.
- The bookings table connects users and events, creating a Many-to-Many relationship.
- User roles and booking statuses use CHECK constraints instead of ENUM types, so the allowed values are easy to change later.
- Each booking must contain at least one ticket.
- A confirmed booking reduces the available seats by the number of tickets booked.
- Cancelling a booking restores the reserved seats but keeps the booking record in the database.
- Cancelled bookings are excluded from ticket sales and revenue calculations.
- A booking keeps its total price as it was at the time of booking. Later changes to an event's ticket price do not affect previous bookings.
- Event capacity must be greater than zero, and available seats must always stay between zero and total capacity.
- Ticket prices cannot be negative and monetary amounts use two decimal places.
- Passwords are stored as hashes, never as plain text.
- Every table has created_at and updated_at timestamps that fill in automatically.
- The updated_at timestamp is refreshed whenever a row changes.
- SQL keywords are written in UPPERCASE and every table has a short alias to keep the queries readable.

Database Tables


Users Table
Stores the people who use the EventHive platform, including attendees and event organizers.

Attributes:
- id (Primary Key, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at, updated_at

Events Table
Stores information about the events organized through the EventHive platform.

Attributes:
- id (Primary Key, auto-generated)
- title (required, not unique because different events can share the same title)
- description (required)
- category (required)
- date (date and time, required)
- location (required)
- total_seats (greater than 0)
- available_seats (between 0 and total_seats)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users)
- created_at, updated_at

Bookings Table
Stores every ticket booking made by users. It connects users and events and keeps the booking information.

Attributes:
- id (Primary Key, auto-generated)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (at least 1)
- total_price (0 or more, fixed at booking time)
- status (confirmed or cancelled, default confirmed)
- created_at, updated_at

Table Relationships

 
## Table Relationships

| **Relationship** | **Forward** | **Reverse** | **Meaning** |
| ---------------- | ----------- | ----------- | ----------- |
| User → Events | 1:N | N:1 | A user acting as an organizer can organize zero or more events. Each event belongs to one organizer. |
| User → Bookings | 1:N | N:1 | A user can make zero or more bookings. Each booking belongs to one user. |
| Event → Bookings | 1:N | N:1 | An event can receive zero or more bookings. Each booking is for one event. |
| Users ↔ Events | M:N | M:N | A user can book many events and an event can have many users. The bookings table sits in the middle and holds extra data such as ticket quantity, total price and status. |


## ERD [https://tinyurl.com/5d539nr4]

## queries.sql Explanation

All four queries are written in the queries.sql file, in order, and each one is labelled with a comment.

---

### Query 1: INNER JOIN

**Requirement:**  
Show every booking with the attendee's name, event ID, event title, ticket quantity, original booking total, and booking status, ordered by booking ID from lowest to highest.

**Explanation:**  
The bookings table is joined to users through attendee_id and to events through event_id, both with INNER JOIN.

Every booking has a valid user and a valid event because of the foreign keys, so no booking is lost.

Both confirmed and cancelled bookings appear in the result because there is no status filter. The original booking total is displayed from the bookings table, and ORDER BY booking ID ASC sorts the results from lowest to highest.

---

### Query 2: NOT EXISTS

**Requirement:**  
Find events that have never received a booking.

**Explanation:**  
For each event, the inner SELECT looks for any row in bookings that references that event through event_id.

NOT EXISTS keeps an event only when the inner SELECT finds no matching booking.

An event with only cancelled bookings still has booking history, so it is not listed. The result is sorted by event ID in ascending order.

---

### Query 3: WHERE

**Requirement:**  
List tech events that have at least one available seat and start on or after 1 February 2027 at 09:00 in Dhaka.

**Explanation:**  
Three conditions are joined with AND: the category must be tech, available_seats must be greater than zero, and the event date must be on or after the fixed cutoff of 2027-02-01 09:00:00+06.

Events with no available seats or events starting before the specified date and time are filtered out.

The result is sorted by event date first and event ID second, both in ascending order.

---

### Query 4: GROUP BY and HAVING

**Requirement:**  
Find events with more than two confirmed bookings and show the number of confirmed bookings, total tickets sold, and revenue earned from those bookings.

**Explanation:**  
The events table is joined to the bookings table through event_id using INNER JOIN.

WHERE filters out cancelled bookings before grouping, so only confirmed bookings are included in the calculations.

GROUP BY event ID and event title creates one group for each event. Grouping by event ID keeps two different events with the same title separate.

COUNT calculates the number of confirmed bookings, while SUM calculates the total tickets sold and the total revenue from confirmed bookings.

HAVING removes groups with two or fewer confirmed bookings because it filters groups after the aggregate calculations.

The result is sorted by revenue in descending order (highest first). If two events have the same revenue, the event with the smaller ID appears first.

---

## Key Features

- Clean three-table database design with proper primary keys, foreign keys, and constraints.
- User management with attendee and organizer roles.
- Event management with seat capacity and ticket pricing.
- Booking history that includes both confirmed and cancelled bookings.
- Seat availability management during booking and cancellation.
- Original booking total preserved at booking time.
- Use of INNER JOIN, NOT EXISTS, WHERE, GROUP BY, HAVING, COUNT, and SUM.
- Cancelled bookings excluded from ticket sales and revenue calculations.
- Events with the same title are kept separate using event IDs in grouping.
- Queries designed to work with changing database records.

---

## Viva Video



**Video Link:** [https://tinyurl.com/5d539nr4]

---

## Conclusion

EventHive shows how a relational database can be designed to manage an event management and ticket booking system.

It uses three related tables with primary keys, foreign keys, and constraints to maintain valid relationships and data consistency.

The four SQL queries demonstrate joins, existence checks, filtering, and grouping to answer practical questions about booking history, events without bookings, available tech events, and ticket sales and revenue.

Overall, EventHive provides a structured PostgreSQL database solution for managing users, events, bookings, seat availability, and event revenue.