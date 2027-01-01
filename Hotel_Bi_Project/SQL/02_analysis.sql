-- KPIs
SELECT COUNT(*) AS total_bookings, SUM(is_canceled) AS canceled,
  ROUND(100.0*AVG(is_canceled),2) AS cancellation_rate,
  ROUND(100.0*AVG(is_repeated_guest),2) AS repeated_guest_rate,
  SUM(stays_in_weekend_nights+stays_in_week_nights) AS total_nights,
  ROUND(AVG(stays_in_weekend_nights+stays_in_week_nights),2) AS average_stay,
  ROUND(AVG(adr),2) AS average_adr, ROUND(AVG(lead_time),1) AS average_lead_time
FROM FactBookings;

-- Réservations et annulations par hôtel
SELECT h.Hotel_Name, COUNT(*) AS bookings, ROUND(100.0*AVG(f.is_canceled),2) AS cancellation_rate
FROM FactBookings f JOIN DimHotel h USING (hotel_id) GROUP BY 1 ORDER BY 2 DESC;

-- Par segment de marché
SELECT m.market_segment, COUNT(*) AS bookings, ROUND(100.0*AVG(f.is_canceled),2) AS cancellation_rate
FROM FactBookings f JOIN DimMarket m USING (market_id) GROUP BY 1 ORDER BY 2 DESC;

-- Top 10 pays
SELECT c.country, COUNT(*) AS bookings
FROM FactBookings f JOIN DimCustomer c USING (customer_id) GROUP BY 1 ORDER BY 2 DESC LIMIT 10;

-- Évolution mensuelle
SELECT substr(arrival_date,1,7) AS month, COUNT(*) AS bookings,
  ROUND(100.0*AVG(is_canceled),2) AS cancellation_rate
FROM FactBookings GROUP BY 1 ORDER BY 1;
