# Selbst gehosteter Stack (Postgres statt Supabase)

Ersetzt Supabase durch: Postgres (`supabase/postgres`), PostgREST (`/rest/v1`), GoTrue (`/auth/v1`) und nginx (App). App, API und Auth laufen unter einer Domain. Der Service Worker cached `/rest/v1` und `/auth/v1` nicht.

## Lokal starten
```bash
node selfhost/gen-keys.mjs > selfhost/.env     # Passwörter und JWT-Keys erzeugen (nur einmal)
docker compose -f selfhost/docker-compose.yml --env-file selfhost/.env up -d --build
```
App: http://localhost:8080 (nur mit `ports: - "8080:80"` im web-Dienst, sonst kein Zugriff von außen; auf dem VPS läuft der Zugriff über Traefik)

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
- Für Coolify: `PUBLIC_URL` auf die echte Domain setzen, die Umgebungsvariablen in Coolify eintragen, den `web`-Dienst über Traefik mit TLS veröffentlichen. Die Port-Freigabe ist aus der Compose-Datei entfernt.

## Daten aus Supabase übernehmen (einmalig beim Umzug)
1. Im Supabase-Dashboard unter **Connect** die Verbindungs-URL (Direct oder Session pooler) mit dem Datenbank-Passwort kopieren. Sie wird nur als Umgebungsvariable übergeben.
2. Auf dem VPS im Repo, Stack läuft:
   ```bash
   SUPABASE_DB_URL='postgresql://postgres.<ref>:<PASSWORT>@<host>:5432/postgres' \
     sh selfhost/migrate-from-supabase.sh
   ```
   Das Skript exportiert die fünf Tabellen (Data-only), leert die Ziel-Tabellen (die Basisdaten `lebensmittel` kommen aus dem Init-Skript und werden ersetzt), importiert und setzt die `id`-Sequenzen auf `max(id)+1`. Danach zeigt es die Zeilenzahlen.
3. **Login-Benutzer neu anlegen** (Auth-Benutzer werden nicht kopiert). Den Befehl aus „Benutzer anlegen“ oben mit der bisherigen E-Mail und einem neuen Passwort ausführen. Die App-Daten hängen an `user_id = 'mario'`, nicht an der Auth-ID, daher bleiben sie gültig.
4. Prüfen: Zeilenzahlen mit dem Supabase-Dashboard vergleichen, dann in der App einloggen und Historie/Gesamtverbrauch ansehen.

## Lokal getestet
- `docker compose ... up -d --build`: Stack startet, App liefert 200, `/rest/v1` ohne Login liefert keine Zeilen (RLS), Login über `/auth/v1/token` liefert Token, Schreiben und Lesen mit Token funktionieren.
- Migrationsskript gegen den lokalen Stack: Export, Import und Sequenz-Reset funktionieren.
