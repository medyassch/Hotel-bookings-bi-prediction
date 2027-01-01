-- Schéma en étoile (mêmes tables que le dashboard), construit depuis stg_bookings
DROP VIEW IF EXISTS v_ml_bookings;
DROP TABLE IF EXISTS FactBookings; DROP TABLE IF EXISTS DimDate; DROP TABLE IF EXISTS DimHotel;
DROP TABLE IF EXISTS DimMarket; DROP TABLE IF EXISTS DimCustomer; DROP TABLE IF EXISTS clean;

CREATE TABLE clean AS
SELECT DISTINCT * FROM stg_bookings;

CREATE TABLE DimHotel (hotel_id INTEGER PRIMARY KEY, Hotel_Name TEXT UNIQUE);
INSERT INTO DimHotel (Hotel_Name) SELECT DISTINCT hotel FROM clean;

CREATE TABLE DimMarket (market_id INTEGER PRIMARY KEY, market_segment TEXT, distribution_channel TEXT);
INSERT INTO DimMarket (market_segment, distribution_channel)
SELECT DISTINCT market_segment, distribution_channel FROM clean;

CREATE TABLE DimCustomer (customer_id INTEGER PRIMARY KEY, country TEXT, customer_type TEXT);
INSERT INTO DimCustomer (country, customer_type)
SELECT DISTINCT COALESCE(country, 'Unknown'), customer_type FROM clean;

CREATE TABLE DimDate AS
SELECT DISTINCT
  printf('%04d-%02d-%02d', arrival_date_year,
    (instr('JanFebMarAprMayJunJulAugSepOctNovDec', substr(arrival_date_month,1,3)) + 2) / 3,
    arrival_date_day_of_month) AS arrival_date,
  arrival_date_year, arrival_date_month AS reservation_month, arrival_date_week_number
FROM clean;

CREATE TABLE FactBookings AS
SELECT h.hotel_id, m.market_id, cu.customer_id,
  printf('%04d-%02d-%02d', c.arrival_date_year,
    (instr('JanFebMarAprMayJunJulAugSepOctNovDec', substr(c.arrival_date_month,1,3)) + 2) / 3,
    c.arrival_date_day_of_month) AS arrival_date,
  c.is_canceled, c.is_repeated_guest, c.lead_time, c.adr,
  c.stays_in_weekend_nights, c.stays_in_week_nights, c.adults,
  COALESCE(c.children, 0) AS children, c.babies, c.meal, c.reserved_room_type,
  c.deposit_type, c.previous_cancellations, c.previous_bookings_not_canceled,
  COALESCE(c.agent, 0) AS agent, COALESCE(c.company, 0) AS company,
  c.total_of_special_requests
FROM clean c
JOIN DimHotel h ON h.Hotel_Name = c.hotel
JOIN DimMarket m ON m.market_segment = c.market_segment AND m.distribution_channel = c.distribution_channel
JOIN DimCustomer cu ON cu.country = COALESCE(c.country, 'Unknown') AND cu.customer_type = c.customer_type;

DROP TABLE clean;

-- Variables connues au moment de la réservation (pour la prédiction)
CREATE VIEW v_ml_bookings AS
SELECT f.arrival_date, d.arrival_date_month, h.Hotel_Name AS hotel,
  m.market_segment, m.distribution_channel, cu.customer_type,
  f.lead_time, f.adr, f.stays_in_weekend_nights, f.stays_in_week_nights,
  f.adults, f.children, f.babies, f.meal, f.reserved_room_type, f.deposit_type,
  f.is_repeated_guest, f.previous_cancellations, f.previous_bookings_not_canceled,
  f.agent, f.company, f.total_of_special_requests, f.is_canceled
FROM FactBookings f
JOIN DimHotel h USING (hotel_id)
JOIN DimMarket m USING (market_id)
JOIN DimCustomer cu USING (customer_id)
JOIN (SELECT DISTINCT arrival_date, reservation_month AS arrival_date_month FROM DimDate) d USING (arrival_date);
