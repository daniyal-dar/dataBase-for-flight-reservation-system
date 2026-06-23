-- Tables creation
create database flight_management_system;
use flight_management_system;

-- 1. create tables for airports
create table airports (
    airportcode varchar(10) not null,
    airportname varchar(120) not null,
    city varchar(60) not null,
    country varchar(60) not null default 'Pakistan',
    airportemail varchar(80) null,
    timezone varchar(40) not null default 'PKT UTC+05:00',
    primary key (airportcode),
    unique (airportname),
    unique (airportemail)
);


-- 2. create tables for routes
create table routes (
    routeid varchar(50) not null,
    originairportcode varchar(10) not null,
    destinationairportcode varchar(10) not null,
    distancemiles int not null,
    routetype varchar(20) not null default 'Domestic',
    routestatus varchar(20) not null default 'Active',
    routenote varchar(100) null,
    primary key (routeid),
    constraint fk_routes_origin foreign key (originairportcode)  references airports(airportcode)
	on update cascade
    on delete cascade,

    constraint fk_routes_destination foreign key (destinationairportcode) references airports(airportcode)
	on update cascade
	on delete cascade,

    constraint uq_route_pair unique (originairportcode, destinationairportcode),
    constraint chk_distance_positive check (distancemiles > 0),
    constraint chk_different_airports check (originairportcode <> destinationairportcode)
);

-- 3. create table for aircrafts
create table aircrafts (
    tailnumber varchar(50) not null,
    modelname varchar(100) not null,
    totalseats int not null,
    manufactureyear int not null,
    primary key (tailnumber)
);


-- 4. create table for seatconfiguration
create table seatconfiguration (
    seatid varchar(50) not null,
    seatnumber varchar(10) not null,
    class varchar(30) not null,
    iswindow boolean not null,
    tailnumber varchar(50),
    primary key (seatid),
    foreign key (tailnumber) references aircrafts(tailnumber)
        on delete cascade 
        on update cascade
);

-- 6. create table for schedules
create table schedules (
    scheduleid varchar(50) not null,
    departuretime datetime not null,
    arrivaltime datetime not null,
    tailnumber varchar(50),
    routeid varchar(50),
    primary key (scheduleid),
    foreign key (tailnumber) references aircrafts(tailnumber)
        on delete set null 
        on update cascade,
    foreign key (routeid) references routes(routeid)
        on delete set null 
        on update cascade
);

-- 5. create table for fare rules
create table farerules (
    fareid varchar(50) not null,
    baseprice decimal(10, 2) not null,
    class varchar(20) not null,
    isrefundable boolean not null,
    scheduleid varchar(50),
    primary key (fareid),
    foreign key (scheduleid) references schedules(scheduleid)
        on delete set null 
        on update cascade
);

-- 7. create table for passengers
create table passengers (
    passportnum     varchar(20)  not null,
    fullname        varchar(100) not null,
    dateofbirth     date         not null,
    nationality     varchar(50)  not null,
    email           varchar(100) not null,
    phonenum        varchar(20)  not null,
    isblacklisted   boolean     not null default false,
    primary key (passportnum)
);


-- 8. create table for bookings
Create table bookings (
    bookingref      varchar(50)  not null,
    passportnum     varchar(20),
    bookingdate     date         not null,
    bookingstatus   varchar(20) not null,
    primary key (bookingref),
    foreign key (passportnum)
        references passengers(passportnum)
        on delete set null
        on update cascade
);

-- 9. create table for tickets
create table tickets (
    ticketid varchar(50) not null,
    finalprice decimal(10, 2) not null,
    bookingref varchar(50),
    scheduleid varchar(50),
    seatid varchar(50),
    fareid varchar(50),
    primary key (ticketid),
    foreign key (bookingref) references bookings(bookingref)
        on delete set null 
        on update cascade,
    foreign key (scheduleid) references schedules(scheduleid)
        on delete set null 
        on update cascade,
    foreign key (seatid) references seatconfiguration(seatid)
        on delete set null 
        on update cascade,
    foreign key (fareid) references farerules(fareid)
        on delete set null 
        on update cascade
);