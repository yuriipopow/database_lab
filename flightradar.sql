CREATE DATABASE IF NOT EXISTS flightradar;
USE flightradar;

DROP TABLE IF EXISTS flight_positions;
DROP TABLE IF EXISTS flight_history;
DROP TABLE IF EXISTS flight_crew;
DROP TABLE IF EXISTS flights;
DROP TABLE IF EXISTS routes;
DROP TABLE IF EXISTS pilots;
DROP TABLE IF EXISTS aircrafts;
DROP TABLE IF EXISTS aircraft_types;
DROP TABLE IF EXISTS airlines;
DROP TABLE IF EXISTS airports;


CREATE TABLE aircraft_types (
    type_id INT AUTO_INCREMENT PRIMARY KEY,
    manufacturer VARCHAR(50) NOT NULL,
    model VARCHAR(50) NOT NULL,
    capacity INT NOT NULL,
    range_km INT NOT NULL
) ENGINE=INNODB;

CREATE TABLE airlines (
    airline_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    icao_code CHAR(3),
    iata_code CHAR(2),
    country VARCHAR(50)
) ENGINE=INNODB;

CREATE TABLE aircrafts (
    aircraft_id INT AUTO_INCREMENT PRIMARY KEY,
    registration VARCHAR(10) NOT NULL UNIQUE,
    serial_number VARCHAR(30),
    type_id INT,
    total_flight_hours INT DEFAULT 0,
    airline_id INT,
    FOREIGN KEY (type_id) REFERENCES aircraft_types (type_id),
    FOREIGN KEY (airline_id) REFERENCES airlines (airline_id)
) ENGINE=INNODB;

CREATE INDEX idx_aircraft_airline ON aircrafts (airline_id);
CREATE INDEX idx_aircraft_type ON aircrafts (type_id);

CREATE TABLE airports (
    airport_id INT AUTO_INCREMENT PRIMARY KEY,
    iata_code CHAR(3) UNIQUE,
    icao_code CHAR(4) UNIQUE,
    name VARCHAR(100),
    city VARCHAR(50),
    country VARCHAR(50)
) ENGINE=INNODB;

CREATE TABLE pilots (
    pilot_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50),
    license_number VARCHAR(20),
    experience_years INT
) ENGINE=INNODB;

CREATE TABLE routes (
    route_id INT AUTO_INCREMENT PRIMARY KEY,
    departure_airport_id INT,
    arrival_airport_id INT,
    distance_km INT,
    FOREIGN KEY (departure_airport_id) REFERENCES airports (airport_id),
    FOREIGN KEY (arrival_airport_id) REFERENCES airports (airport_id)
) ENGINE=INNODB;

CREATE INDEX idx_departure_airport ON routes (departure_airport_id);
CREATE INDEX idx_arrival_airport ON routes (arrival_airport_id);

CREATE TABLE flights (
    flight_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_number VARCHAR(10),
    airline_id INT,
    aircraft_id INT,
    route_id INT,
    scheduled_departure DATETIME,
    scheduled_arrival DATETIME,
    status ENUM('scheduled', 'departed', 'landed', 'cancelled') DEFAULT 'scheduled',
    FOREIGN KEY (airline_id) REFERENCES airlines (airline_id),
    FOREIGN KEY (aircraft_id) REFERENCES aircrafts (aircraft_id),
    FOREIGN KEY (route_id) REFERENCES routes (route_id)
) ENGINE=INNODB;

CREATE INDEX idx_flight_number ON flights (flight_number);
CREATE INDEX idx_flight_airline ON flights (airline_id);
CREATE INDEX idx_flight_route ON flights (route_id);

CREATE TABLE flight_crew (
    flight_id INT NOT NULL,
    pilot_id INT NOT NULL,
    role ENUM('captain', 'co-pilot'),
    PRIMARY KEY (flight_id, pilot_id),
    FOREIGN KEY (flight_id) REFERENCES flights (flight_id),
    FOREIGN KEY (pilot_id) REFERENCES pilots (pilot_id)
) ENGINE=INNODB;

CREATE INDEX idx_crew_pilot ON flight_crew (pilot_id);

CREATE TABLE flight_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_id INT,
    actual_departure DATETIME,
    actual_arrival DATETIME,
    flight_duration_min INT,
    FOREIGN KEY (flight_id) REFERENCES flights (flight_id)
) ENGINE=INNODB;

CREATE INDEX idx_history_flight ON flight_history (flight_id);

CREATE TABLE flight_positions (
    position_id INT AUTO_INCREMENT PRIMARY KEY,
    flight_id INT,
    latitude DECIMAL(9,6),
    longitude DECIMAL(9,6),
    altitude_m INT,
    speed_kmh INT,
    timestamp DATETIME,
    aircraft_id INT,
    FOREIGN KEY (flight_id) REFERENCES flights (flight_id),
    FOREIGN KEY (aircraft_id) REFERENCES aircrafts (aircraft_id)
) ENGINE=INNODB;

CREATE INDEX idx_position_flight ON flight_positions (flight_id);
CREATE INDEX idx_position_aircraft ON flight_positions (aircraft_id);



INSERT INTO aircraft_types (manufacturer, model, capacity, range_km) VALUES
('Airbus', 'A320', 180, 6100),
('Boeing', '737-800', 189, 5430),
('Embraer', 'E190', 114, 4400),
('Airbus', 'A350', 300, 15000),
('Boeing', '787-9', 296, 14140),
('ATR', '72-600', 70, 1500),
('Bombardier', 'CRJ900', 90, 2200),
('Cessna', 'Citation X', 12, 6000),
('Sukhoi', 'Superjet 100', 98, 4500),
('Boeing', '747-400', 416, 13450);

INSERT INTO airlines (name, icao_code, iata_code, country) VALUES
('Lufthansa', 'DLH', 'LH', 'Germany'),
('Turkish Airlines', 'THY', 'TK', 'Turkey'),
('LOT Polish Airlines', 'LOT', 'LO', 'Poland'),
('Air France', 'AFR', 'AF', 'France'),
('KLM', 'KLM', 'KL', 'Netherlands'),
('Ryanair', 'RYR', 'FR', 'Ireland'),
('Wizz Air', 'WZZ', 'W6', 'Hungary'),
('British Airways', 'BAW', 'BA', 'UK'),
('Qatar Airways', 'QTR', 'QR', 'Qatar'),
('Austrian Airlines', 'AUA', 'OS', 'Austria');

INSERT INTO aircrafts (registration, serial_number, type_id, total_flight_hours, airline_id) VALUES
('D-AIAB', '12345', 1, 5200, 1),
('TC-JHK', '22346', 2, 4800, 2),
('SP-LNA', '32347', 3, 4100, 3),
('F-HAFR', '42348', 4, 8000, 4),
('PH-BXA', '52349', 2, 7300, 5),
('EI-DCL', '62350', 6, 3000, 6),
('HA-LWC', '72351', 7, 2700, 7),
('G-BAWT', '82352', 8, 5400, 8),
('A7-BCZ', '92353', 5, 6600, 9),
('OE-LWB', '10354', 9, 2500, 10);

INSERT INTO airports (iata_code, icao_code, name, city, country) VALUES
('FRA', 'EDDF', 'Frankfurt Airport', 'Frankfurt', 'Germany'),
('IST', 'LTFM', 'Istanbul Airport', 'Istanbul', 'Turkey'),
('WAW', 'EPWA', 'Warsaw Chopin', 'Warsaw', 'Poland'),
('CDG', 'LFPG', 'Charles de Gaulle', 'Paris', 'France'),
('AMS', 'EHAM', 'Schiphol Airport', 'Amsterdam', 'Netherlands'),
('DUB', 'EIDW', 'Dublin Airport', 'Dublin', 'Ireland'),
('BUD', 'LHBP', 'Budapest Airport', 'Budapest', 'Hungary'),
('LHR', 'EGLL', 'Heathrow', 'London', 'UK'),
('DOH', 'OTHH', 'Hamad Intl', 'Doha', 'Qatar'),
('VIE', 'LOWW', 'Vienna Intl', 'Vienna', 'Austria');

INSERT INTO pilots (name, license_number, experience_years) VALUES
('John Smith', 'LIC001', 12),
('Mark Taylor', 'LIC002', 8),
('David Lee', 'LIC003', 15),
('Adam Novak', 'LIC004', 5),
('Pierre Dubois', 'LIC005', 20),
('Hans Muller', 'LIC006', 7),
('Lukas Kowalski', 'LIC007', 10),
('Alex Johnson', 'LIC008', 14),
('Richard Brown', 'LIC009', 11),
('James Bond', 'LIC010', 9);

INSERT INTO routes (departure_airport_id, arrival_airport_id, distance_km) VALUES
(1, 2, 1860),
(2, 3, 1450),
(3, 4, 1320),
(4, 5, 430),
(5, 6, 760),
(6, 7, 1750),
(7, 8, 1460),
(8, 9, 5200),
(9, 10, 4200),
(10, 1, 870);

INSERT INTO flights (flight_number, airline_id, aircraft_id, route_id, scheduled_departure, scheduled_arrival, status) VALUES
('LH123', 1, 1, 1, '2025-11-12 08:00:00', '2025-11-12 10:00:00', 'scheduled'),
('TK456', 2, 2, 2, '2025-11-12 09:30:00', '2025-11-12 11:00:00', 'scheduled'),
('LO789', 3, 3, 3, '2025-11-12 10:00:00', '2025-11-12 11:40:00', 'scheduled'),
('AF111', 4, 4, 4, '2025-11-12 11:00:00', '2025-11-12 12:00:00', 'scheduled'),
('KL222', 5, 5, 5, '2025-11-12 07:00:00', '2025-11-12 08:00:00', 'scheduled'),
('FR333', 6, 6, 6, '2025-11-12 14:00:00', '2025-11-12 15:30:00', 'scheduled'),
('WZ444', 7, 7, 7, '2025-11-12 13:00:00', '2025-11-12 14:30:00', 'scheduled'),
('BA555', 8, 8, 8, '2025-11-12 15:00:00', '2025-11-12 20:00:00', 'scheduled'),
('QR666', 9, 9, 9, '2025-11-12 22:00:00', '2025-11-13 03:00:00', 'scheduled'),
('OS777', 10, 10, 10, '2025-11-12 06:00:00', '2025-11-12 07:00:00', 'scheduled');

INSERT INTO flight_crew (flight_id, pilot_id, role) VALUES
(1, 1, 'captain'),
(1, 2, 'co-pilot'),
(2, 3, 'captain'),
(2, 4, 'co-pilot'),
(3, 5, 'captain'),
(3, 6, 'co-pilot'),
(4, 7, 'captain'),
(4, 8, 'co-pilot'),
(5, 9, 'captain'),
(5, 10, 'co-pilot');

INSERT INTO flight_history (flight_id, actual_departure, actual_arrival, flight_duration_min) VALUES
(1, '2025-11-12 08:05:00', '2025-11-12 09:55:00', 110),
(2, '2025-11-12 09:40:00', '2025-11-12 10:55:00', 75),
(3, '2025-11-12 10:10:00', '2025-11-12 11:50:00', 100),
(4, '2025-11-12 11:10:00', '2025-11-12 12:05:00', 55),
(5, '2025-11-12 07:05:00', '2025-11-12 08:10:00', 65),
(6, '2025-11-12 14:05:00', '2025-11-12 15:35:00', 90),
(7, '2025-11-12 13:05:00', '2025-11-12 14:40:00', 95),
(8, '2025-11-12 15:10:00', '2025-11-12 19:55:00', 285),
(9, '2025-11-12 22:10:00', '2025-11-13 02:55:00', 285),
(10, '2025-11-12 06:10:00', '2025-11-12 07:10:00', 60);

INSERT INTO flight_positions (flight_id, latitude, longitude, altitude_m, speed_kmh, timestamp, aircraft_id) VALUES
(1, 50.1109, 8.6821, 11000, 800, '2025-11-12 08:30:00', 1),
(2, 41.0082, 28.9784, 10500, 780, '2025-11-12 10:00:00', 2),
(3, 52.2297, 21.0122, 11200, 810, '2025-11-12 10:30:00', 3),
(4, 48.8566, 2.3522, 11800, 830, '2025-11-12 11:30:00', 4),
(5, 52.3676, 4.9041, 10000, 750, '2025-11-12 07:30:00', 5),
(6, 53.3498, -6.2603, 9500, 700, '2025-11-12 14:45:00', 6),
(7, 47.4979, 19.0402, 10100, 770, '2025-11-12 13:45:00', 7),
(8, 51.5072, -0.1276, 11900, 850, '2025-11-12 16:30:00', 8),
(9, 25.2854, 51.5310, 12200, 900, '2025-11-12 23:30:00', 9),
(10, 48.2082, 16.3738, 9800, 740, '2025-11-12 06:30:00', 10);