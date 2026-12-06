#!/bin/bash
# Prepara i sorgenti di Sure per la build irrobustita (usato da GitHub Actions e per le prove su Unraid).
# 1. scarica Sure al tag scritto in VERSION (solo versioni stabili, mai le -alpha);
# 2. applica al Gemfile le correzioni di sicurezza già entrate nel ramo principale di Sure
#    (commit 36f1cf8bb: image_processing >= 2.2.1 e ruby-vips esplicito);
# 3. aggiorna nel Gemfile.lock solo le gemme elencate in gem-updates.txt (bundle lock --conservative),
#    dentro un container ruby, così il resto delle dipendenze resta quello provato dagli sviluppatori;
# 4. copia il nostro Dockerfile sopra quello di Sure.
# Uso: ./prepare.sh [cartella]   (default: ./src)
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
DEST="${1:-$HERE/src}"
# percorso assoluto: con un nome relativo `docker run -v src:/src` creerebbe un volume chiamato «src»
case "$DEST" in /*) ;; *) DEST="$PWD/$DEST" ;; esac
REF="$(tr -d '[:space:]' < "$HERE/VERSION")"
case "$REF" in *-alpha*|*-beta*|*-rc*) echo "VERSION=$REF non è una versione stabile" >&2; exit 1;; esac
RUBY_VERSION="$(sed -n 's/^ARG RUBY_VERSION=//p' "$HERE/Dockerfile")"

rm -rf "$DEST"
git clone -q --depth 1 --branch "$REF" https://github.com/we-promise/sure.git "$DEST"
git -C "$DEST" rev-parse HEAD > "$DEST/.sure-commit"
grep -q "^$RUBY_VERSION\$" "$DEST/.ruby-version" || { echo "Ruby di Sure ($(cat "$DEST/.ruby-version")) diverso da quello del Dockerfile ($RUBY_VERSION)" >&2; exit 1; }

# Correzione del Gemfile (come nel commit 36f1cf8bb di Sure); idempotente.
if grep -q '^gem "image_processing", ">= 1.2"$' "$DEST/Gemfile"; then
  # ~> 2.2.2 (non >= come nel ramo principale): resta sulla serie 2.2 che gli sviluppatori hanno provato.
  sed -i.bak 's/^gem "image_processing", ">= 1.2"$/gem "image_processing", "~> 2.2.2"\ngem "ruby-vips", "~> 2.2"/' "$DEST/Gemfile"
  rm -f "$DEST/Gemfile.bak"
fi

GEMS="$(grep -vE '^\s*(#|$)' "$HERE/gem-updates.txt" | tr '\n' ' ')"
BUNDLER="$(tail -1 "$DEST/Gemfile.lock" | tr -d '[:space:]')"
docker run --rm -v "$DEST":/src -w /src -e BUNDLE_FROZEN=false -e BUNDLE_DEPLOYMENT=false "ruby:$RUBY_VERSION-slim" \
  sh -c "gem install -q --no-document bundler -v $BUNDLER >/dev/null && bundle lock --update $GEMS --conservative" >/dev/null
# La cartella è stata scritta da root nel container: rendila di nuovo dell'utente.
docker run --rm -v "$DEST":/src alpine:3 chown -R "$(id -u):$(id -g)" /src

cp "$HERE/Dockerfile" "$DEST/Dockerfile"
echo "Sure $REF ($(cut -c1-9 "$DEST/.sure-commit")) pronto in $DEST; gemme aggiornate:"
git -C "$DEST" diff --unified=0 Gemfile.lock | grep -E '^[-+]    [a-z]' || true
