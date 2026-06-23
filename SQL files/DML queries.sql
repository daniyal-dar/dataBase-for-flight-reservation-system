-- DML queries


-- flight manifest generation

select
    s.scheduleid,
    b.bookingref,
    concat(originairport.city, ' to ', destinationairport.city) as flightroute,
    p.fullname as passengername,
    p.passportnum,
    seat.seatnumber,
    t.ticketid,
    t.finalprice
from tickets as t
inner join bookings as b 
	on t.bookingref = b.bookingref
inner join passengers as p 
	on b.passportnum = p.passportnum
inner join schedules as s 
	on t.scheduleid = s.scheduleid
inner join routes as r 
	on s.routeid = r.routeid
inner join airports as originairport 
	on r.originairportcode = originairport.airportcode
inner join airports as destinationairport 
	on r.destinationairportcode = destinationairport.airportcode
inner join seatconfiguration as seat 
	on t.seatid = seat.seatid
where s.scheduleid = 'pk001'
order by seat.seatnumber;


-- route connectivity map
select
    r.routeid,
    r.originairportcode,
    originairport.airportname as originairportname,
    originairport.city as origincity,
    r.destinationairportcode,
    destinationairport.airportname as destinationairportname,
    destinationairport.city as destinationcity,
    concat(originairport.city, ' to ', destinationairport.city) as routename,
    r.distancemiles,
    r.routetype,
    r.routestatus
from routes as r
inner join airports originairport
    on r.originairportcode = originairport.airportcode
inner join airports destinationairport
    on r.destinationairportcode = destinationairport.airportcode
order by r.routeid;


-- Route Revenue Tracker
 select 
    s.routeid,
    sum(t.finalprice) as total_revenue,
    avg(t.finalprice) as average_ticket_cost
from tickets as t
inner join schedules s on t.scheduleid = s.scheduleid
group by s.routeid;


-- Aircraft Capacity Utilization Check
select scheduleid, count(ticketid) as booked_seats
from tickets
group by scheduleid;


-- passenger pattern filter
select passportnum, fullname, email, nationality 
from passengers 
where email like '%@gmail.com' or fullname like '% jr.';

-- VIEW: active schedules creation
create view view_active_schedules as
select tailnumber, routeid, departuretime, arrivaltime
from schedules
where departuretime >= now();

-- VIEW: passenger itineraries creation
create view view_passenger_itineraries as
select 
    p.passportnum,
    p.fullname,
    p.email,
    p.nationality,
    b.bookingref,
    b.bookingdate,
    b.bookingstatus as paymentstatus
from passengers p
inner join bookings b on p.passportnum = b.passportnum;

-- calling view v1
select * from view_active_schedules;

-- calling view v2
select * from view_passenger_itineraries;

-- procedure 01: Stored Procedure: sp_BookFlightSecure
-- Purpose: Automated booking guard — prevents blacklisted passengers from booking.
-- Accepts: in_PassengerID, in_ScheduleID, in_SeatID, in_FareID
-- Logic: IF isBlacklisted = 1 → SIGNAL error. ELSE → INSERT into Tickets.
delimiter //

create procedure sp_bookflightsecure(
    in in_passportnum  varchar(20),
    in in_scheduleid   varchar(50),
    in in_seatid       varchar(50),
    in in_fareid       varchar(50)
)
begin
    declare v_isblacklisted boolean default null; -- initialized to null
    declare v_bookingref    varchar(50);
    declare v_ticketid      varchar(50);
    
    -- declare a handler to gracefully catch the "no data" (1329) error
    declare continue handler for sqlexception, not found set v_isblacklisted = null;

    -- step 1: check blacklist status
    select isblacklisted into v_isblacklisted
    from passengers
    where passportnum = in_passportnum;

    -- step 2: check validation results
    if v_isblacklisted is null then
        -- passenger wasn't found in the system
        signal sqlstate '45000'
        set message_text = 'booking denied: passenger record does not exist.';

    elseif v_isblacklisted = true then
        -- passenger is found but blacklisted
        signal sqlstate '45000'
        set message_text = 'booking denied: passenger is blacklisted.';

    -- step 3: otherwise proceed with booking
    else
        -- generate booking reference
        set v_bookingref = concat('b', floor(rand() * 90000) + 10000);
        set v_ticketid   = concat('tk', floor(rand() * 90000) + 10000);

        insert into bookings (bookingref, passportnum, bookingdate, bookingstatus)
        values (v_bookingref, in_passportnum, curdate(), 'confirmed');

        insert into tickets (ticketid, finalprice, bookingref, scheduleid, seatid, fareid)
        select v_ticketid, fr.baseprice, v_bookingref, in_scheduleid, in_seatid, in_fareid
        from farerules fr
        where fr.fareid = in_fareid;
    end if; 
end //
delimiter ;

-- call for procedure 01
CALL sp_bookflightsecure('ap987654', 'pk001', 'st001', 'fr001');

-- View_Blacklisted_Attempts
-- Purpose: Security log view — shows all booking attempts made by blacklisted passengers.
-- Joins Passengers and Bookings to surface unauthorised activity.
create view view_blacklisted_attempts as
select p.passportnum, p.fullname, p.email, b.bookingref, b.bookingdate, b.bookingstatus
from passengers p
inner join bookings b
on p.passportnum = b.passportnum
where p.isblacklisted = true;

-- calling of view blacklisted attempts
select * from view_blacklisted_attempts;

-- Procedure 02
-- This procedure runs an explicit logical check to prevent backwards time updates before ------ mutating information.
delimiter //
create procedure sp_updateflighttimes(
    in p_scheduleid varchar(50),
    in p_departuretime datetime,
    in p_arrivaltime datetime
)
begin
    if p_arrivaltime > p_departuretime then
        update schedules 
        set departuretime = p_departuretime, arrivaltime = p_arrivaltime
        where scheduleid = p_scheduleid;
    else
        signal sqlstate '45000' 
        set message_text = 'validation failed: arrival time must be after departure time.';
    end if;
end //
delimiter ;

-- calling procedure 02
call sp_updateflighttimes('pk001', '2026-07-01 08:00:00', '2026-07-01 11:30:00');


-- procedure 03: 
--  This tracking procedure counts current bookings for a targeted flight. If the total bookings cross a --- critical threshold limit (e.g., 5 bookings), it hikes up the values inside farerules by 15%.
delimiter //
create procedure sp_applydynamicpricing(
    in p_scheduleid varchar(50)
)
begin
    declare v_booking_count int;
    -- count booked seats for the flight
    select count(*) into v_booking_count 
    from tickets 
    where scheduleid = p_scheduleid;
    -- if occupancy passes threshold (e.g., 5 tickets), raise remaining base fare values by 15%
    if v_booking_count >= 5 then
        update farerules 
        set baseprice = baseprice * 1.15
        where scheduleid = p_scheduleid;
    end if;
end //
delimiter ;

-- calling procedure 03
call sp_applydynamicpricing('pk001');


-- High-Value Customer Filter (Nested Query)
select p.passportnum, p.fullname, p.email 
from passengers p
where exists (
    select 1 
    from bookings b
    inner join tickets t on b.bookingref = t.bookingref
    where b.passportnum = p.passportnum 
      and t.finalprice > (select avg(finalprice) from tickets)
);

