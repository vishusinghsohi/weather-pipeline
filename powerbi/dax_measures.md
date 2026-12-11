# Power BI DAX measures

First create the BigQuery view in `current_7day_view.sql`, then connect the table `v_weather_current` in Power BI using **Google BigQuery > DirectQuery**.

Select **Modeling > New measure**. Create these measures **one at a time**.

## Average high temperature
```dax
Average High (°C) = AVERAGE('v_weather_current'[temp_max_c])
```

## Average low temperature
```dax
Average Low (°C) = AVERAGE('v_weather_current'[temp_min_c])
```

## Total forecast precipitation
```dax
Total Precipitation (mm) = SUM('v_weather_current'[precipitation_mm])
```

## Days above educational heavy-rain threshold
```dax
Heavy-Rain Days =
CALCULATE(
    COUNTROWS('v_weather_current'),
    'v_weather_current'[is_heavy_rain] = TRUE()
)
```

## Average temperature swing
```dax
Average Temperature Swing (°C) = AVERAGE('v_weather_current'[temp_swing_c])
```

## Forecast days
```dax
Forecast Days = DISTINCTCOUNT('v_weather_current'[forecast_date])
```

## Note

These measures operate on the **current seven-day** BigQuery view rather than all historic forecast target dates. The `is_heavy_rain` flag is a **project-defined threshold of > 5 mm forecast precipitation** and is not an official warning classification.
