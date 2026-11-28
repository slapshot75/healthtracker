#!/bin/sh
# Läuft beim Container-Start (nginx-Entrypoint). Setzt die Supabase-Platzhalter
# aus den Coolify-Umgebungsvariablen. Ohne Werte startet der Container nicht.
set -e
: "${SUPABASE_URL:?SUPABASE_URL fehlt (Coolify: Environment Variables)}"
: "${SUPABASE_ANON_KEY:?SUPABASE_ANON_KEY fehlt (Coolify: Environment Variables)}"
sed -e "s|SUPABASE_URL_PLACEHOLDER|${SUPABASE_URL}|g" \
    -e "s|SUPABASE_KEY_PLACEHOLDER|${SUPABASE_ANON_KEY}|g" \
    /opt/app/supabase.js.template > /usr/share/nginx/html/js/supabase.js
