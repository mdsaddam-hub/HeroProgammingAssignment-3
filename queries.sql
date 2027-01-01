-- Evement booking system management · queries.sql
-- Database: PostgreSQL
-- Tables Users: Event, Bookings

-- Query 1  Booking history
-- INNER JOIN across all three tables
-- booking ID from lowest to highest.
 SELECT
    b.id AS booking_id,u.name AS attendee_name,e.id AS event_id,
    e.title AS event_title,b.tickets_booked,b.total_price,b.status
 FROM bookings b
    INNER JOIN users u ON b.attendee_id = u.id
    INNER JOIN events e ON b.event_id = e.id
ORDER BY b.id ASC;

-- Query 2
-- Events with no booking history
-- Finds events that have never received any booking.
-- Uses NOT EXISTS to check whether an event has any booking record.
SELECT
    e.id AS event_id,e.title, e.category
FROM events e
 WHERE NOT EXISTS (
                 SELECT 1
                   FROM bookings b
                    WHERE b.event_id = e.id
                  )   
ORDER BY e.id ASC;

-- Query 3
-- Available tech events
-- Finds events that belong to the tech category.
-- available_seats > 0 checks that at least one seat is available.
SELECT
    id AS event_id,title,available_seats,price
FROM events
WHERE category = 'tech'
    AND available_seats > 0
    AND date >= '2027-02-01 09:00:00+06'
ORDER BY date ASC, id ASC;

-- Query 4
-- Ticket sales and revenue
-- INNER JOIN connects the events table with the bookings table
-- GROUP BY e.id, e.title groups bookings separately for each event.
-- HAVING COUNT(b.id) > 2 shows only events with more than two

 SELECT
    e.id AS event_id,e.title,
    COUNT(b.id) AS confirmed_bookings,
    SUM(b.tickets_booked) AS tickets_sold,
    SUM(b.total_price) AS revenue
 FROM events e
INNER JOIN bookings b ON e.id = b.event_id
  WHERE b.status = 'confirmed'
  GROUP BY e.id, e.title
  HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, event_id ASC;