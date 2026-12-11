# Halifax Weather Intelligence — Power BI Dashboard

**Status:** The interactive Power BI Desktop report is completed and stored in this repository as a downloadable `.pbix`, with screenshots from both report pages. **Power BI Service publishing and public access have not been verified.** This directory also includes a theme, BigQuery rolling-seven-day view SQL and DAX measure documentation.

## Report and screenshots

- [Download interactive report (.pbix)](reports/Halifax%20Weather%20Intelligence.pbix)
- [Forecast overview screenshot](screenshots/dashboard_overview.png)
- [Forecast explorer screenshot](screenshots/forecast_explorer.png)

![Weather dashboard overview](screenshots/dashboard_overview.png)

![Weather forecast explorer](screenshots/forecast_explorer.png)

The report uses a BigQuery **DirectQuery** model. Report values depend on permission to access its configured Google Cloud project. The screenshots are point-in-time, not a live web embed.

## Data flow

```mermaid
flowchart LR
  API[Open-Meteo API] --> PY[Python + dlt]
  PY --> RAW[(BigQuery raw_weather_daily)]
  RAW --> DBT[dbt fct_weather_summary]
  DBT --> ANALYTICS[(BigQuery analytics table)]
  ANALYTICS --> VIEW[BigQuery v_weather_current view]
  VIEW --> PBI[Power BI Desktop / Service]
  GH[GitHub Actions daily schedule] -.-> PY
  GH -.-> DBT
```

## Step 1: Create the current-seven-day view

1. Open [Google BigQuery Studio](https://console.cloud.google.com/bigquery).
2. Choose Google Cloud project `modern-data-portfolio`.
3. Paste and run `powerbi/current_7day_view.sql`.
4. Confirm the view exists at `modern-data-portfolio.weather_analytics.v_weather_current`.
5. Preview it. There should be at most 7 forecast dates, depending on when the latest ingestion completed.

The existing dbt model can retain past dates after repeated merge loads. This view filters to the next seven Halifax calendar dates without changing the existing pipeline.

## Step 2: Connect Power BI

1. Open **Power BI Desktop** on Windows.
2. **Home > Get data > More > Google BigQuery > Connect**.
3. Enter billing/project info if requested; use `modern-data-portfolio` as your project.
4. Sign in with a Google identity with permission to read the dataset and create BigQuery query jobs.
5. Select `modern-data-portfolio > weather_analytics > v_weather_current`.
6. Choose **DirectQuery** and **Load**.

Microsoft documentation: [Google BigQuery connector](https://learn.microsoft.com/en-us/power-query/connectors/google-bigquery). The BigQuery connector supports Import and DirectQuery.

## Step 3: Import the theme

Use Power BI Desktop's **Design > Import theme** (older versions may have theme commands on View). Select `powerbi/halifax_weather_theme.json`.

Theme palette:
- Page background: `#0B1625` (navy)
- Visual/card background: `#172B40` (set per visual when required)
- Primary text: `#F8FAFC`
- Accent blue: `#60A5FA`
- Teal: `#2DD4BF`
- Precipitation: `#38BDF8`

If the report page remains light, use **Format page > Canvas background** to set `#0B1625` with 0% transparency; adjust card/chart text to `#F8FAFC`.

## Step 4: Create measures

See `powerbi/dax_measures.md`. Create each DAX measure using **Modeling > New measure**, one at a time.

## Step 5: Explore the existing report visuals (16:9 page)

| Placement | Visual | Fields |
| --- | --- | --- |
| Row 1 | Text box | Halifax Weather Intelligence — 7-Day Forecast |
| Row 2 | Card #1 | `Average High (°C)` |
| Row 2 | Card #2 | `Average Low (°C)` |
| Row 2 | Card #3 | `Total Precipitation (mm)` |
| Row 2 | Card #4 | `Heavy-Rain Days` |
| Row 3 left | Line chart | X-axis `forecast_date`; Y `temp_max_c`, `temp_min_c` (Average) |
| Row 3 right | Column chart | X-axis `forecast_date`; Y `precipitation_mm` (Sum) |
| Row 4 | Table | `forecast_date`, `temp_max_c`, `temp_min_c`, `temp_swing_c`, `precipitation_mm`, `is_heavy_rain` |

For the line/column charts, use the actual `forecast_date` rather than the automatically created date hierarchy. Sort dates ascending. Use appropriately named units, e.g. °C and mm.

**Optional:** Add a KPI showing `Forecast Days` to verify that the data source is up to date.

## Step 6: Publish to Power BI Service when ready

1. Download and open [`Halifax Weather Intelligence.pbix`](reports/Halifax%20Weather%20Intelligence.pbix) in Power BI Desktop. Save a working copy locally.
2. Use **Home > Publish** and choose a Power BI workspace if your account permits.
3. In Power BI Service, configure the BigQuery cloud connection credentials.
4. Confirm the report shows updated results after a successful scheduled GitHub Actions run.
5. If you need an open report to update without manual action, configure automatic page refresh if your workspace/license supports it. On shared capacity, fixed-interval automatic page refresh has a minimum interval of **30 minutes**.

**Important:** DirectQuery is cloud-connected, but it is not push-based real-time streaming. Viewing or refreshing the report can execute billable BigQuery queries. Public sharing/embedding is subject to Power BI tenant and licensing policies. Never publish Google service-account keys.

## Recruiter-ready deliverables

- [x] Dashboard overview screenshot
- [x] Forecast explorer screenshot
- [x] Downloadable `.pbix` Power BI Desktop report
- [x] Main repository README showcasing the report
- [ ] Published Power BI Service report link, if sharing permissions permit
- [ ] Additional pipeline run screenshot and notes, if desired

**References:** [BigQuery connector](https://learn.microsoft.com/en-us/power-query/connectors/google-bigquery), [Power BI themes](https://learn.microsoft.com/en-us/power-bi/create-reports/desktop-report-themes), [Automatic page refresh](https://learn.microsoft.com/en-us/power-bi/create-reports/desktop-automatic-page-refresh).
