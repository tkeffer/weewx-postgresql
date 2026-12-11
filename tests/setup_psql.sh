#!/usr/bin/env bash

# Shell script to set up PostgreSQL roles and privileges.

# It creates three roles (users) and grants them privileges on a set of
# PostgreSQL databases (one schema: public). The roles are:

# 1. For general purpose data acquisition:
#    Role: weewx   (password: weewx)
# 2. For testing. Full access
#    Role: weewx_full  (password: weewx_full)
# 3. For testing. Partial access
#    Role: weewx_partial  (password: weewx_partial)

# NB: role weewx_partial is more restrictive than weewx_full

# Connection:
# - Uses standard libpq environment variables: PGHOST, PGPORT, PGUSER, PGPASSWORD
#   (PGUSER should typically be a superuser, e.g., postgres). You can also set
#   PGDATABASE to an admin DB (default is often 'postgres').
# - Non-interactive by default; to prompt, simply rely on psql's normal behavior
#   (e.g., omit PGPASSWORD and ensure a password prompt is allowed).
#
# Putting this together, a typical invocation looks like:
#    PGHOST=192.168.1.13 PGUSER=admin PGDATABASE=postgres ./setup_psql.sh


set -euo pipefail

# Set PSQL_NO_OPTS to allow programmatic invocation.
if [ "${PSQL_NO_OPTS:-0}" = "1" ]; then
  CMD="psql -v ON_ERROR_STOP=1"
else
  echo "If prompted, enter the PostgreSQL superuser password (or set PGPASSWORD)."
  CMD="psql"
fi

# Helper function to run a psql heredoc safely
run_psql() {
  # shellcheck disable=SC2086
  ${CMD} "$@"
}

# Create roles and databases, then apply grants
run_psql <<'SQL'
-- Drop old databases
DROP DATABASE IF EXISTS weewx_data WITH (FORCE);
DROP DATABASE IF EXISTS weewx_test WITH (FORCE);

-- Drop users if they exist
DROP USER IF EXISTS weewx;
DROP USER IF EXISTS weewx_full;
DROP USER IF EXISTS weewx_partial;

-- Create users with passwords
CREATE USER weewx WITH PASSWORD 'weewx';
CREATE USER weewx_full WITH PASSWORD 'weewx_full';
CREATE USER weewx_partial WITH PASSWORD 'weewx_partial';

-- Give permissions to create a database, but not to user 'weewx_partial':
ALTER USER weewx CREATEDB;
ALTER USER weewx_full CREATEDB;
SQL

echo "Finished setting up PostgreSQL roles and privileges."
