# Ecommerce Analytics Pipeline

End-to-end data engineering pipeline built on 100k+ real Brazilian e-commerce transactions (Olist dataset). Ingests raw CSV data into PostgreSQL, transforms it with dbt, and surfaces business metrics in a Power BI dashboard.

## Architecture

```
Kaggle CSV files
      │
      ▼
 ingest.py (Python / pandas)
      │  bulk loads into
      ▼
 PostgreSQL — raw schema
 (Docker container)
      │
      ▼
 dbt models
  ├── staging/   (views — clean & rename raw tables)
  └── marts/     (tables — business logic & aggregations)
      │
      ▼
 Power BI Dashboard
  ├── Revenue Overview
  ├── Customer Segmentation
  └── Seller Performance
```

## Tech Stack

| Layer | Tool |
|---|---|
| Ingestion | Python 3.11, pandas, SQLAlchemy |
| Storage | PostgreSQL 15 (Docker) |
| Transformation | dbt-core 1.7, dbt-postgres |
| Orchestration | *(Project 2 — Apache Airflow)* |
| Visualisation | Power BI Desktop |

## Dataset

**Brazilian E-Commerce Public Dataset by Olist** — 100k orders, 2016–2018.

Download from Kaggle: https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce

Place the extracted CSV files in `data/raw/`.

## Quick Start

### 1. Prerequisites

- Docker Desktop running
- Python 3.9+
- dbt-postgres (`pip install dbt-postgres`)

### 2. Clone and install

```bash
git clone https://github.com/<your-username>/ecommerce-analytics-pipeline.git
cd ecommerce-analytics-pipeline
pip install -r requirements.txt
```

### 3. Start PostgreSQL

```bash
docker-compose up -d
# Verify it's running:
docker ps
```

### 4. Download data

Download the Olist dataset from Kaggle and place all CSV files in `data/raw/`.

### 5. Run ingestion

```bash
cd ingestion
python ingest.py
```

Expected output:
```
LOADED   raw.raw_customers     99441 rows
LOADED   raw.raw_orders        99441 rows
LOADED   raw.raw_order_items  112650 rows
...
=== Done. ~600,000 total rows loaded. ===
```

### 6. Configure dbt

Copy the dbt profile to your home directory:

```bash
# Windows
copy dbt_project\profiles.yml %USERPROFILE%\.dbt\profiles.yml

# Mac/Linux
cp dbt_project/profiles.yml ~/.dbt/profiles.yml
```

### 7. Run dbt

```bash
cd dbt_project
dbt deps
dbt run
dbt test
```

Expected:
```
Running 8 models ...  OK
Finished running 8 models in 4.2s
```

### 8. Connect Power BI

Open Power BI Desktop → Get Data → PostgreSQL:
- Server: `localhost`
- Database: `olist_db`
- Load tables: `marts.fct_revenue`, `marts.dim_customers`, `marts.fct_seller_performance`

## dbt Models

```
models/
├── staging/              # Views: clean column names, cast types
│   ├── sources.yml
│   ├── stg_orders.sql
│   ├── stg_customers.sql
│   ├── stg_order_items.sql
│   ├── stg_order_reviews.sql
│   ├── stg_products.sql
│   └── stg_sellers.sql
└── marts/                # Tables: business logic
    ├── schema.yml
    ├── fct_revenue.sql           — revenue per delivered order
    ├── dim_customers.sql         — lifetime value + customer segments
    └── fct_seller_performance.sql — revenue & ratings per seller
```

## Key Metrics Produced

| Metric | Model |
|---|---|
| Monthly / weekly revenue | `fct_revenue` |
| Average order value | `fct_revenue` |
| Customer lifetime value | `dim_customers` |
| Customer segments (one-time / repeat / loyal) | `dim_customers` |
| Top sellers by revenue | `fct_seller_performance` |
| Average review score per seller | `fct_seller_performance` |

## Project Structure

```
ecommerce-analytics-pipeline/
├── docker-compose.yml       # PostgreSQL container
├── requirements.txt
├── .gitignore
├── ingestion/
│   ├── config.py            # DB connection + table map
│   └── ingest.py            # CSV → PostgreSQL loader
├── data/
│   └── raw/                 # Place Kaggle CSVs here (gitignored)
├── dbt_project/
│   ├── dbt_project.yml
│   ├── profiles.yml         # Copy to ~/.dbt/profiles.yml
│   └── models/
│       ├── staging/
│       └── marts/
└── dashboard/
    └── README.md            # Power BI connection instructions
```

---

*Part of a 3-project data engineering portfolio. See also:*
- *Project 2: [Pipeline Orchestration with Apache Airflow](../pipeline-orchestration-airflow)*
- *Project 3: [Cloud Pipeline on GCP/BigQuery](../ecommerce-pipeline-gcp)*
