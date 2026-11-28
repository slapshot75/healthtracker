#!/bin/sh
# Kopiert die Daten (Public-Schema) aus dem Supabase-Projekt in den laufenden Selfhost-Stack.
# Aufruf (Repo-Wurzel, Stack läuft, Schema ist durch init-Skripte angelegt):
#   SUPABASE_DB_URL='postgresql://postgres.<ref>:<PASSWORT>@<host>:5432/postgres' \
#   COMPOSE_PROJECT=ry117mf4dr6g1be7c4fzptvw \
#     sh selfhost/migrate-from-supabase.sh
# Die URL kommt aus dem Supabase-Dashboard (Connect → Direct / Session pooler) und
# wird nur als Umgebungsvariable übergeben, nie gespeichert.
#
# Ablauf: pg_dump (Data-only, Container postgres:17; \restrict-Zeilen entfernt) → Ziel-Tabellen leeren →
# Import → Sequenzen auf max(id) setzen. Auth-Benutzer wird NICHT kopiert (siehe README).
set -eu

: "${SUPABASE_DB_URL:?SUPABASE_DB_URL fehlt (Supabase Dashboard → Connect)}"

# Auf Coolify läuft der Stack unter einem eigenen Projektnamen: COMPOSE_PROJECT=<Coolify-UUID>.
# Die .env ist dort nicht als Datei vorhanden (Variablen kommen aus Coolify), daher optional.
ENVF=""
[ -f selfhost/.env ] && ENVF="--env-file selfhost/.env"
COMPOSE="docker compose ${COMPOSE_PROJECT:+-p $COMPOSE_PROJECT} -f selfhost/docker-compose.yml $ENVF"
TABLES="purin_history purin_today walk_history indoor_history lebensmittel"
DUMP=$(mktemp)

echo "1/4 Export aus Supabase …"
TABLE_ARGS=""
for t in $TABLES; do TABLE_ARGS="$TABLE_ARGS --table=public.$t"; done
docker run --rm -e SRC="$SUPABASE_DB_URL" postgres:17-alpine \
  sh -c "pg_dump \"\$SRC\" --data-only --no-owner --no-privileges $TABLE_ARGS" \
  | grep -v -E '^\\(un)?restrict ' | grep -v -E '^SET transaction_timeout' > "$DUMP"
echo "    $(wc -l < "$DUMP") Zeilen exportiert"

echo "2/4 Ziel-Tabellen leeren (Basisdaten aus init werden ersetzt) …"
$COMPOSE exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d postgres -c \
  "TRUNCATE $(echo $TABLES | sed 's/ /, /g') RESTART IDENTITY;"

echo "3/4 Import …"
$COMPOSE exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d postgres < "$DUMP"

echo "4/4 Sequenzen auf höchste id setzen …"
for t in $TABLES; do
  $COMPOSE exec -T db psql -v ON_ERROR_STOP=1 -U postgres -d postgres -q -c \
    "SELECT setval(pg_get_serial_sequence('public.$t', 'id'), COALESCE((SELECT MAX(id) FROM public.$t), 0) + 1, false);" >/dev/null
done

echo "Zeilen je Tabelle im Ziel:"
for t in $TABLES; do
  printf '  %-18s ' "$t"
  $COMPOSE exec -T db psql -U postgres -d postgres -tAc "SELECT COUNT(*) FROM public.$t"
done

rm -f "$DUMP"
echo "Fertig. Dump-Datei wieder gelöscht."
