#!/bin/sh
# Läuft beim Container-Start (nginx-Entrypoint). Setzt Platzhalter aus der Umgebung.
set -e
: "${PUBLIC_URL:?PUBLIC_URL fehlt}"
: "${ANON_KEY:?ANON_KEY fehlt}"
sed -e "s|SUPABASE_URL_PLACEHOLDER|${PUBLIC_URL}|g" \
    -e "s|SUPABASE_KEY_PLACEHOLDER|${ANON_KEY}|g" \
    /opt/app/supabase.js.template > /usr/share/nginx/html/js/supabase.js
