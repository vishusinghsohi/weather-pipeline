# Halifax Weather Data Pipeline | Power BI Analytics

[![Daily Weather Pipeline](https://github.com/vishusinghsohi/weather-pipeline/actions/workflows/daily_pipeline.yml/badge.svg)](https://github.com/vishusinghsohi/weather-pipeline/actions/workflows/daily_pipeline.yml)
![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![BigQuery](https://img.shields.io/badge/Warehouse-Google%20BigQuery-4285F4?logo=googlecloud&logoColor=white)
![dbt](https://img.shields.io/badge/Transform-dbt-FF694B)

An end-to-end **batch data engineering project** that retrieves Halifax's seven-day weather forecast from the [Open-Meteo API](https://open-meteo.com/), loads records into **Google BigQuery** using Python and **dlt**, transforms and tests them with **dbt**, and automates execution with **GitHub Actions**. An interactive **Power BI Desktop report** connects to a current-seven-day BigQuery view through **DirectQuery**.

**What it demonstrates:** REST API integration, JSON transformation, retries and error handling, ELT architecture, merge-based loading, cloud warehousing, SQL modeling, data quality testing, credential management, and scheduled automation.

## Architecture

```mermaid
flowchart LR
    A["Open-Meteo Forecast API<br/>Halifax, NS"] --> B["Python requests<br/>ingest_weather.py"]
    B --> C["dlt resource<br/>merge on forecast date"]
    C --> D[("BigQuery raw_weather<br/>raw_weather_daily")]
    D --> E["dbt Core + SQL<br/>fct_weather_summary"]
    E --> F[("BigQuery weather_analytics<br/>fct_weather_summary")]
    F --> V["BigQuery view<br/>v_weather_current"]
    V --> G["Power BI Desktop<br/>DirectQuery report"]
    H["GitHub Actions<br/>daily at 12:00 UTC"] -. "runs" .-> B
    H -. "dbt run + test" .-> E
```

The ingestion and dbt stages are implemented, and an interactive Power BI Desktop report is checked into this repository. **Power BI Service publishing and a public viewing link are not yet verified.**

## Pipeline workflow

1. **Extract:** Python calls Open-Meteo's forecast endpoint for Halifax (44.6488, -63.5752), requesting the daily maximum temperature, minimum temperature, and precipitation for seven days.
2. **Handle errors:** `requests.Session`, `HTTPAdapter`, and `urllib3.Retry` handle eligible temporary API failures with retries and timeouts.
3. **Load:** A `dlt.resource` yields one record per forecast date and merges it into BigQuery using `time` as the logical key.
4. **Transform:** dbt materializes `fct_weather_summary` as a BigQuery table, calculating daily temperature swing and an educational heavy-rain flag (`precipitation_mm > 5`).
5. **Test:** dbt checks uniqueness and required columns; the scheduled workflow runs selected model tests.
6. **Automate:** GitHub Actions installs dependencies, authenticates to Google Cloud, runs ingestion, and executes dbt run and test.

## Technology stack

| Layer | Tools |
| --- | --- |
| Source | Open-Meteo forecast API |
| Ingestion | Python 3.12, requests, dlt |
| Warehouse | Google Cloud BigQuery |
| Transformations & tests | dbt Core, SQL, YAML |
| Automation | GitHub Actions |
| Version control | Git, GitHub |
| Visualization | **Power BI Desktop** (interactive `.pbix`, BigQuery DirectQuery) |

## Warehouse tables

| BigQuery dataset / table | Purpose |
| --- | --- |
| `raw_weather.raw_weather_daily` | Daily forecast data loaded by dlt |
| `weather_analytics.fct_weather_summary` | Analytics-ready forecast, built by dbt |

The analytics model contains these fields:

| Column | Description |
| --- | --- |
| `forecast_date` | Forecast target date |
| `temp_max_c` | Maximum forecast temperature in °C |
| `temp_min_c` | Minimum forecast temperature in °C |
| `temp_swing_c` | Rounded max minus min temperature |
| `precipitation_mm` | Forecast precipitation in millimetres |
| `is_heavy_rain` | Boolean flag when forecast precipitation exceeds 5 mm |

This dataset contains **forecasts, not verified observed weather measurements**.

## Repository structure

```text
weather-pipeline/
├── .github/workflows/daily_pipeline.yml  # Scheduled ELT + dbt tests
├── dbt_project/
│   ├── dbt_project.yml
│   └── models/example/
│       ├── fct_weather_summary.sql        # Analytics model
│       ├── source.yml                     # BigQuery source definition
│       └── schema.yml                     # Model descriptions/tests
├── powerbi/
│   ├── reports/Halifax Weather Intelligence.pbix
│   ├── screenshots/dashboard_overview.png
│   ├── screenshots/forecast_explorer.png
│   ├── current_7day_view.sql               # BigQuery rolling seven-day view
│   ├── dax_measures.md
│   └── README.md
├── ingest_weather.py                      # API and dlt pipeline
├── requirements.txt                       # Python dependencies
├── .gitignore                             # Ignore credentials and generated files
└── LICENSE
```

## Run locally (Windows PowerShell)

**Prerequisites:** Python 3.12, a Google Cloud project with BigQuery enabled, a service account with appropriate dataset/job permissions, and a configured [dbt BigQuery profile](https://docs.getdbt.com/docs/core/connect-data-platform/bigquery-setup).

```powershell
git clone https://github.com/vishusinghsohi/weather-pipeline.git
cd weather-pipeline
python -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

Configure a local service-account credentials file securely and point the environment variable at it (replace the placeholder path):

```powershell
$env:GOOGLE_APPLICATION_CREDENTIALS = "C:\path\to\your\service-account.json"
python ingest_weather.py
```

Configure `%USERPROFILE%\.dbt\profiles.yml` with a BigQuery connection appropriate for your own project. The repository's GitHub Actions workflow shows the expected `dbt_project` profile structure. Then run:

```powershell
cd dbt_project
dbt debug
dbt run --select fct_weather_summary
dbt test --select fct_weather_summary
```

**Security:** Do not commit service-account JSON keys or `.env` files. GitHub Actions uses a repository secret named `GCP_CREDENTIALS`; this secret is not included in the source repository.

## Automation and evidence

The [Daily Weather Pipeline workflow](https://github.com/vishusinghsohi/weather-pipeline/actions/workflows/daily_pipeline.yml) runs on a UTC cron schedule (`0 12 * * *`) and can also be started manually with `workflow_dispatch`.

The workflow includes:
- Dependency installation on an Ubuntu runner.
- Google Cloud authentication via the `GCP_CREDENTIALS` repository secret.
- Python weather ingestion.
- `dbt run --select fct_weather_summary`.
- `dbt test --select fct_weather_summary`.

**[View workflow execution history →](https://github.com/vishusinghsohi/weather-pipeline/actions)**

GitHub Actions cron jobs may start later than the exact scheduled minute. Automated daily runs are batch updates, not a streaming weather feed.

## Lessons learned and limitations

- API responses can time out; the ingestion client implements retry and timeout handling.
- Using `merge` prevents repeated forecast dates from being appended as separate logical records, but **it does not automatically delete dates that fall outside the new seven-day window**.
- The existing analytics model does not filter old forecast dates, but the Power BI report uses a separate **rolling seven-day BigQuery view**, defined in [`powerbi/current_7day_view.sql`](powerbi/current_7day_view.sql).
- Source-level tests are defined in `source.yml`; the current workflow explicitly runs selected weather **model** tests. Source tests can be run separately with `dbt test --select source:raw_weather`.
- Raw weather forecasts can change as new predictions are published. This design does not retain every prior forecast version.

## Planned improvements (not implemented yet)

- Containerize the existing Python ingestion with **Docker**.
- Collect historical hourly weather data and preserve raw/curated files in **Google Cloud Storage**.
- Use **PySpark** to process larger multi-city historical datasets.
- Add broader dbt validity and freshness checks and a deliberate forecast retention strategy.
- Introduce **Apache Airflow** for multi-stage orchestration once the additional workloads are in place.
- Publish the existing **Power BI** forecast report to Power BI Service with appropriate credentials and sharing permissions; add a separate historical-weather page when historical data exists.

## Project purpose

This is an educational portfolio project demonstrating how a lightweight Python API integration becomes a testable, cloud-based, scheduled **ELT pipeline**. The repository includes working source code and a record of GitHub Actions runs; planned extensions are listed separately from implemented functionality.

## Interactive Power BI dashboard

The **Halifax Weather Intelligence** report is available as a downloadable Power BI Desktop file. It connects to `modern-data-portfolio.weather_analytics.v_weather_current` using BigQuery **DirectQuery** rather than a static CSV. The source pipeline updates on a daily GitHub Actions schedule; data freshness still depends on successful pipeline runs and Power BI queries.

**[Download the Power BI report (.pbix)](powerbi/reports/Halifax%20Weather%20Intelligence.pbix)** · [Power BI documentation and setup](powerbi/README.md) · [DAX measures](powerbi/dax_measures.md)

### Forecast overview

![Halifax Weather Intelligence — forecast overview](powerbi/screenshots/dashboard_overview.png)

### Forecast explorer

![Halifax Weather Intelligence — interactive forecast explorer](powerbi/screenshots/forecast_explorer.png)

The report contains interactive forecast-date selections, temperature and precipitation charts, summary metrics, and page navigation. The screenshots reflect a point-in-time Power BI Desktop rendering; forecast values will change with new API data. The **>5 mm rain flag is a project-defined threshold, not an official weather alert**.

**Availability:** The `.pbix` is hosted here for portfolio review and local download. It is **not yet a publicly accessible Power BI Service report**. Opening the report and refreshing live BigQuery queries requires authorized Google Cloud access.

### Recreate the BigQuery connection

1. Run the [rolling seven-day view SQL](powerbi/current_7day_view.sql) in your own BigQuery environment.
2. Open the [Power BI Desktop report](powerbi/reports/Halifax%20Weather%20Intelligence.pbix).
3. Sign in to Google BigQuery with an account authorized for the project, dataset and query jobs.

> **Security:** Never commit Google Cloud service-account keys. The Power BI report should be reviewed for data-source metadata and sensitive content before public distribution.
