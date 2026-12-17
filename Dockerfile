# syntax=docker/dockerfile:1
FROM --platform=$BUILDPLATFORM rust:1-bookworm AS build
RUN apt-get update \
 && apt-get install -y --no-install-recommends git clang cmake \
 && rm -rf /var/lib/apt/lists/*
RUN rustup target add wasm32-unknown-unknown \
 && cargo install trunk --locked
ARG PDFCRAFT_REF=main
ADD https://github.com/storytold/pdfcraft.git#${PDFCRAFT_REF} /src
WORKDIR /src/apps/pdfcraft-web
RUN trunk build --release
WORKDIR /src
RUN cargo xtask models dist/web/models && rm -f dist/web/models/*.part

FROM nginx:alpine
COPY --from=build /src/dist/web /usr/share/nginx/html
COPY <<'EOF' /etc/nginx/conf.d/default.conf
server {
    listen 80;
    root /usr/share/nginx/html;
    index index.html;
    gzip on;
    gzip_min_length 1024;
    gzip_types application/wasm application/javascript text/javascript text/html;
    location ~* \.(wasm|js)$ {
        add_header Cache-Control "public, max-age=31536000, immutable" always;
        add_header Cross-Origin-Opener-Policy "same-origin" always;
        add_header X-Content-Type-Options "nosniff" always;
    }
    location / {
        try_files $uri $uri/ =404;
        add_header Cache-Control "no-cache" always;
        add_header Cross-Origin-Opener-Policy "same-origin" always;
        add_header X-Content-Type-Options "nosniff" always;
    }
}
EOF
EXPOSE 80
