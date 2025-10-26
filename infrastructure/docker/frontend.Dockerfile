FROM ghcr.io/cirruslabs/flutter:3.24 AS builder

WORKDIR /app

COPY ../../frontend_flutter ./frontend_flutter

RUN cd frontend_flutter \
    && flutter pub get \
    && flutter build web --release

FROM nginx:1.27-alpine

COPY --from=builder /app/frontend_flutter/build/web /usr/share/nginx/html

EXPOSE 80
