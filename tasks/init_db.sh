#!/usr/bin/env bash
# Initialize or reset the distribution tasks.db from schema.sql.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DB="$SCRIPT_DIR/tasks.db"
SCHEMA="$SCRIPT_DIR/schema.sql"

if [[ -f "$DB" ]]; then
    read -r -p "tasks.db exists. Reset? [y/N] " answer
    [[ "$answer" =~ ^[Yy]$ ]] || { echo "Aborted."; exit 0; }
    rm "$DB"
fi

sqlite3 "$DB" < "$SCHEMA"
echo "Initialized $DB"
sqlite3 -column -header "$DB" "SELECT id, name, status FROM milestones ORDER BY rowid"
echo ""
sqlite3 -column -header "$DB" "SELECT id, framework, status FROM framework_tests ORDER BY rowid"
