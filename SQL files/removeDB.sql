-- remove data base 

use flight_management_system;

-- step 1: bypass relational schema constraint blockages temporarily
set foreign_key_checks = 0;

-- step 2: drop database automation modules (stored procedures)
drop procedure if exists sp_bookflightsecure;
drop procedure if exists sp_updateflighttimes;
drop procedure if exists sp_applydynamicpricing;

-- step 3: drop logical query view modules
drop view if exists view_blacklisted_attempts;
drop view if exists view_active_schedules;
drop view if exists view_passenger_itineraries;

-- step 4: drop data containers (tables) securely in order
drop table if exists tickets;
drop table if exists bookings;
drop table if exists passengers;
drop table if exists farerules;
drop table if exists schedules;
drop table if exists seatconfiguration;
drop table if exists aircrafts;
drop table if exists routes;
drop table if exists airports;

-- step 5: completely remove the database container from the local machine
drop database if exists flight_management_system;

-- step 6: restore standard validation checks inside the ide
set foreign_key_checks = 1;