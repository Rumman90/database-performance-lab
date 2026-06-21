#!/bin/bash

/opt/mssql/bin/sqlservr &

echo "Waiting for SQL Server to start..."

until /opt/mssql-tools18/bin/sqlcmd \
  -S localhost \
  -U sa \
  -P "$MSSQL_SA_PASSWORD" \
  -C \
  -Q "SELECT 1" > /dev/null 2>&1
do
  sleep 5
done

echo "Running SQL Server init scripts..."

if [ ! -f /var/opt/mssql/.initialized ]; then
  /opt/mssql-tools18/bin/sqlcmd \
    -S localhost \
    -U sa \
    -P "$MSSQL_SA_PASSWORD" \
    -C \
    -i /docker-entrypoint-initdb.d/init.sql

  /opt/mssql-tools18/bin/sqlcmd \
    -S localhost \
    -U sa \
    -P "$MSSQL_SA_PASSWORD" \
    -C \
    -i /docker-entrypoint-initdb.d/seed.sql

  touch /var/opt/mssql/.initialized
  echo "SQL Server initialization completed."
else
  echo "SQL Server already initialized. Skipping scripts."
fi

wait