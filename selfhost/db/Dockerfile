# Postgres-Image mit eingebauten Init-Skripten (statt Bind-Mounts zur Laufzeit).
# Build-Kontext: Repo-Wurzel (siehe docker-compose.yml).
# Grund: Bind-Mounts auf dem Server wurden zu Verzeichnissen, der Init brach ab.
FROM supabase/postgres:15.8.1.085
COPY selfhost/db/init/00-roles.sh /docker-entrypoint-initdb.d/00-roles.sh
COPY supabase/supabase_setup.sql /docker-entrypoint-initdb.d/10-setup.sql
COPY supabase/2026-11-09-indoor-history.sql /docker-entrypoint-initdb.d/15-indoor-history.sql
COPY supabase/2026-11-09-auth-rls.sql /docker-entrypoint-initdb.d/20-auth-rls.sql
RUN chmod 755 /docker-entrypoint-initdb.d/00-roles.sh
