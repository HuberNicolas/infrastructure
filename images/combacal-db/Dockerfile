# MariaDB with the demo data of the SupplyManager (fixtures of the admin panel). The official image imports
# the dump only when the data volume is empty; later starts keep the data.
FROM mariadb:10.11
COPY demo.sql /docker-entrypoint-initdb.d/10-demo.sql
