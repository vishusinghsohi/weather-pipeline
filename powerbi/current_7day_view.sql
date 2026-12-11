-- Run this in BigQuery Studio before connecting Power BI.
-- Uses Halifax local dates to keep the dashboard focused on the current forecast.
-- This is a VIEW: it does not delete or modify the raw/analytics data.
CREATE OR REPLACE VIEW `modern-data-portfolio.weather_analytics.v_weather_current` AS
SELECT
  forecast_date,
  temp_max_c,
  temp_min_c,
  temp_swing_c,
  precipitation_mm,
  is_heavy_rain
FROM `modern-data-portfolio.weather_analytics.fct_weather_summary`
WHERE forecast_date >= CURRENT_DATE('America/Halifax')
  AND forecast_date < DATE_ADD(CURRENT_DATE('America/Halifax'), INTERVAL 7 DAY);
