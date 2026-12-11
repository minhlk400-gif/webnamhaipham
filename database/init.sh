#!/bin/sh
set -eu
SQLCMD=/opt/mssql-tools18/bin/sqlcmd

echo "Waiting for SQL Server..."
until "$SQLCMD" -S db -U sa -P "$MSSQL_SA_PASSWORD" -C -I -b -Q "SELECT 1" >/dev/null 2>&1; do
  sleep 2
done

initialized=$("$SQLCMD" -S db -U sa -P "$MSSQL_SA_PASSWORD" -C -I -b -h -1 -W -d master -Q "IF DB_ID(N'library_db') IS NOT NULL AND OBJECT_ID(N'library_db.dbo.roles', N'U') IS NOT NULL SELECT 1 ELSE SELECT 0" | tr -d '[:space:]')
if [ "$initialized" = "1" ]; then
  echo "Library database is already initialized."
  exit 0
fi

echo "Initializing library database..."
"$SQLCMD" -S db -U sa -P "$MSSQL_SA_PASSWORD" -C -I -b -i /database/library.sql
"$SQLCMD" -S db -U sa -P "$MSSQL_SA_PASSWORD" -C -I -b -i /database/002_merge_additions.sql
"$SQLCMD" -S db -U sa -P "$MSSQL_SA_PASSWORD" -C -I -b -i /database/003_borrow_requests.sql
"$SQLCMD" -S db -U sa -P "$MSSQL_SA_PASSWORD" -C -I -b -i /database/004.sql
echo "Database initialization complete."
