# Selbst gehosteter Stack (Postgres statt Supabase)

Ersetzt Supabase durch: Postgres (`supabase/postgres`), PostgREST (`/rest/v1`), GoTrue (`/auth/v1`) und nginx (App). App, API und Auth laufen unter einer Domain. Der Service Worker cached `/rest/v1` und `/auth/v1` nicht.

## Lokal starten
```bash
node selfhost/gen-keys.mjs > selfhost/.env     # Passwörter und JWT-Keys erzeugen (nur einmal)
docker compose -f selfhost/docker-compose.yml --env-file selfhost/.env up -d --build
```
App: http://localhost:8080

## Benutzer anlegen (Registrierung ist aus)
```bash
set -a; . selfhost/.env; set +a
curl -X POST http://localhost:8080/auth/v1/admin/users \
  -H "apikey: $ANON_KEY" -H "Authorization: Bearer $SERVICE_KEY" \
  -H "Content-Type: application/json" \
  -d '{"email":"DEINE@MAIL","password":"DEIN-PASSWORT","email_confirm":true}'
```

## Zurücksetzen
`docker compose ... down -v` löscht das Datenbank-Volume. Die Init-Skripte laufen dann beim nächsten Start neu.

## Hinweise
- `selfhost/.env` enthält Geheimnisse und steht in `.gitignore`.
- Init-Skripte laufen nur bei leerem Volume. Änderungen an `supabase/*.sql` wirken auf einer bestehenden Datenbank nicht automatisch.
- Für Coolify: `PUBLIC_URL` auf die echte Domain setzen, die Umgebungsvariablen in Coolify eintragen, den `web`-Dienst über Traefik mit TLS veröffentlichen. Der Port 8080 entfällt dann.
