# Static site: serve index.html with nginx.
# Multi-arch friendly (matches the linux/amd64,linux/arm64 build in the workflows).
FROM nginx:1.27-alpine

# Replace the default welcome page with your site.
COPY index.html /usr/share/nginx/html/index.html

# Sensible caching for static assets and a basic health endpoint.
RUN printf '%s\n' \
    'server {' \
    '    listen       80;' \
    '    server_name  _;' \
    '    root         /usr/share/nginx/html;' \
    '    index        index.html;' \
    '' \
    '    location / {' \
    '        try_files $uri $uri/ /index.html;' \
    '    }' \
    '' \
    '    location = /healthz {' \
    '        access_log off;' \
    '        add_header Content-Type text/plain;' \
    '        return 200 "ok\n";' \
    '    }' \
    '}' > /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD wget -qO- http://127.0.0.1/healthz || exit 1

# nginx:alpine's default entrypoint runs the official startup scripts and CMD.
