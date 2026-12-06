# Redis per Sure (code di Sidekiq): immagine ufficiale Alpine con i pacchetti aggiornati, utente redis.
ARG REDIS_TAG=8-alpine
FROM docker.io/library/redis:${REDIS_TAG}
RUN apk upgrade --no-cache
USER 999:1000
