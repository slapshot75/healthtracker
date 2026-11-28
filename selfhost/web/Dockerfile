# Build-Kontext: Repo-Wurzel (siehe docker-compose.yml)
FROM nginx:1.27-alpine
COPY index.html manifest.json sw.js /usr/share/nginx/html/
COPY css /usr/share/nginx/html/css
COPY icons /usr/share/nginx/html/icons
COPY js/app.js js/pwa.js /usr/share/nginx/html/js/
COPY js/supabase.js /opt/app/supabase.js.template
COPY selfhost/web/40-inject.sh /docker-entrypoint.d/40-inject.sh
COPY selfhost/web/nginx.conf /etc/nginx/conf.d/default.conf
RUN chmod +x /docker-entrypoint.d/40-inject.sh
