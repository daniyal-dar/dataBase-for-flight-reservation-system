# Flight Reservation System Database

A robust, relational database schema designed to manage the backend operations of a commercial flight reservation system. This system efficiently handles flight schedules, passenger bookings, aircraft data, seat allocations, and payment tracking.

## 🚀 Features

*   **Flight & Schedule Management:** Tracks flights, routes, airports, and real-time departure/arrival schedules.
*   **Passenger & Booking System:** Handles user profiles, booking statuses (e.g., Confirmed, Pending, Cancelled), and multi-passenger reservations.
*   **Seat Allocation:** Manages aircraft configurations, cabin classes (Economy, Business, First Class), and prevents double-booking of seats.
*   **Payment Tracking:** Records transactions, payment methods, and invoice statuses linked directly to bookings.

## 🛠️ Tech Stack & Prerequisites

*   **Database Engine:** MySQL / PostgreSQL / SQL Server *(Choose your database system)*
*   **Tools Used:** DB Designer / SQL Workbench / DBeaver

## 📊 Database Schema (ERD)

The database consists of the following core entities:

*   `Airports` (Code, Name, City, Country)
*   `Flights` (FlightNumber, Airline, SourceAirport, DestinationAirport)
*   `Schedules` (ScheduleID, FlightNumber, DepartureTime, ArrivalTime, Price)
*   `Passengers` (PassengerID, FirstName, LastName, Email, PassportNumber)
*   `Bookings` (BookingID, PassengerID, ScheduleID, BookingDate, Status)
*   `Seats` (SeatID, AircraftModel, SeatNumber, Class)
*   `Payments` (PaymentID, BookingID, Amount, PaymentDate, PaymentMethod)

## 💻 Getting Started

### 1. Clone the Repository
```bash
git clone [https://github.com/daniyal-dar/dataBase-for-flight-reservation-system.git](https://github.com/daniyal-dar/dataBase-for-flight-reservation-system.git)
cd dataBase-for-flight-reservation-system
