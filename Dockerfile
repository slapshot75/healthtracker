# Produktions-Image der App (Coolify baut daraus). Nur die Dateien, die die App braucht.
FROM nginx:1.27-alpine
COPY index.html manifest.json sw.js /usr/share/nginx/html/
COPY css /usr/share/nginx/html/css
COPY icons /usr/share/nginx/html/icons
COPY js/app.js js/pwa.js /usr/share/nginx/html/js/
COPY js/supabase.js /opt/app/supabase.js.template
COPY deploy/40-inject.sh /docker-entrypoint.d/40-inject.sh
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
RUN chmod +x /docker-entrypoint.d/40-inject.sh
