#!/usr/bin/env bash
# Rebuild the database from the raw ESPN exports and rerun every query.
# Needs Python 3 and PostgreSQL. Connection settings come from the usual
# PG* environment variables (PGHOST, PGPORT, PGUSER, PGDATABASE).
set -euo pipefail
cd "$(dirname "$0")"

python3 clean_data.py
psql -X -q -v ON_ERROR_STOP=1 -f sql/01_schema.sql
psql -X -q -v ON_ERROR_STOP=1 -f sql/02_load.sql
psql -X -q -v ON_ERROR_STOP=1 -f sql/03_analysis.sql | tee results/analysis_output.txt
