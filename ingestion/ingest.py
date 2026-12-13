"""
ingest.py
---------
Loads raw Olist CSV files into PostgreSQL staging tables.
Run this after `docker-compose up -d` and before `dbt run`.

Usage:
    cd ingestion
    python ingest.py
"""

import os
import sys
import logging
import pandas as pd
from sqlalchemy import create_engine, text
from config import DB_CONFIG, DATA_DIR, TABLES

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  %(levelname)-8s %(message)s",
    datefmt="%H:%M:%S",
)
logger = logging.getLogger(__name__)


def get_engine():
    url = (
        f"postgresql://{DB_CONFIG['user']}:{DB_CONFIG['password']}"
        f"@{DB_CONFIG['host']}:{DB_CONFIG['port']}/{DB_CONFIG['database']}"
    )
    return create_engine(url)


def create_schemas(engine):
    """Create raw, staging, and marts schemas if they don't exist."""
    schemas = ["raw", "staging", "marts"]
    with engine.begin() as conn:
        for schema in schemas:
            conn.execute(text(f"CREATE SCHEMA IF NOT EXISTS {schema}"))
    logger.info("Schemas ready: %s", ", ".join(schemas))


def load_table(engine, csv_filename: str, table_name: str) -> int:
    """Load a single CSV into raw.<table_name>. Returns row count."""
    filepath = os.path.join(DATA_DIR, csv_filename)

    if not os.path.exists(filepath):
        logger.warning("MISSING  %s — skipping", csv_filename)
        return 0

    df = pd.read_csv(filepath, low_memory=False)
    df.to_sql(table_name, engine, schema="raw", if_exists="replace", index=False)
    logger.info("LOADED   raw.%-40s  %7d rows", table_name, len(df))
    return len(df)


def main():
    logger.info("=== Olist Ingestion Pipeline ===")
    engine = get_engine()

    try:
        with engine.connect() as conn:
            conn.execute(text("SELECT 1"))
        logger.info("Database connection OK")
    except Exception as e:
        logger.error("Cannot connect to PostgreSQL: %s", e)
        logger.error("Make sure Docker is running: docker-compose up -d")
        sys.exit(1)

    create_schemas(engine)

    total_rows = 0
    for csv_file, table_name in TABLES.items():
        total_rows += load_table(engine, csv_file, table_name)

    logger.info("=== Done. %d total rows loaded. ===", total_rows)


if __name__ == "__main__":
    main()
