# Postgres per Sure: immagine ufficiale Alpine con i pacchetti aggiornati e senza gosu.
# gosu (binario Go) serve solo quando il container parte come root per scendere all'utente postgres:
# su Unraid il container gira già come utente postgres (--user 70:70), quindi non serve e porta solo CVE di Go.
ARG PG_TAG=18-alpine
FROM docker.io/library/postgres:${PG_TAG}
RUN apk upgrade --no-cache && rm -f /usr/local/bin/gosu
USER 70:70
