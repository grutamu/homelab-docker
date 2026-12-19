#!/bin/sh
set -eu

DUMP_DIR="/source/db-dumps"
mkdir -p "$DUMP_DIR"

echo "[pre-backup] Dumping databases in parallel (immich, netbox, paperless, grimmory)..."

(
  PGPASSWORD="$IMMICH_DB_PASSWORD" pg_dump \
    -h immich_postgres -U "$IMMICH_DB_USER" immich \
    > "$DUMP_DIR/immich.sql.tmp" \
    && mv "$DUMP_DIR/immich.sql.tmp" "$DUMP_DIR/immich.sql"
) &
pid_immich=$!

(
  PGPASSWORD="$NETBOX_DB_PASSWORD" pg_dump \
    -h netbox-postgres -U netbox netbox \
    > "$DUMP_DIR/netbox.sql.tmp" \
    && mv "$DUMP_DIR/netbox.sql.tmp" "$DUMP_DIR/netbox.sql"
) &
pid_netbox=$!

(
  PGPASSWORD="$PAPERLESS_DB_PASSWORD" pg_dump \
    -h paperless-db-1 -U paperless paperless \
    > "$DUMP_DIR/paperless.sql.tmp" \
    && mv "$DUMP_DIR/paperless.sql.tmp" "$DUMP_DIR/paperless.sql"
) &
pid_paperless=$!

# MariaDB, not postgres — grimmory is the only stack on it. The raw data dir
# under /docker-data/grimmory/mariadb is swept by the file-level backup too,
# but a live InnoDB dir copied mid-write is not guaranteed restorable; this
# dump is the consistent copy.
(
  mariadb-dump --single-transaction \
    -h grimmory-mariadb -u grimmory -p"$GRIMMORY_DB_PASSWORD" grimmory \
    > "$DUMP_DIR/grimmory.sql.tmp" \
    && mv "$DUMP_DIR/grimmory.sql.tmp" "$DUMP_DIR/grimmory.sql"
) &
pid_grimmory=$!

rc=0
wait "$pid_immich"    || { echo "[pre-backup] ERROR: immich dump failed" >&2; rc=1; }
wait "$pid_netbox"    || { echo "[pre-backup] ERROR: netbox dump failed" >&2; rc=1; }
wait "$pid_paperless" || { echo "[pre-backup] ERROR: paperless dump failed" >&2; rc=1; }
wait "$pid_grimmory"  || { echo "[pre-backup] ERROR: grimmory dump failed" >&2; rc=1; }

if [ "$rc" -ne 0 ]; then
  rm -f "$DUMP_DIR"/*.sql.tmp
  exit "$rc"
fi

echo "[pre-backup] Done."
