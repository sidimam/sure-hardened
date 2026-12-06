# Changelog

## 2026-12-06
- **Ricostruzione il sabato** (03:30 UTC) invece del lunedì: su Unraid CA Auto Update aggiorna i container la domenica
  alle 00:00, così le correzioni della settimana arrivano il giorno dopo invece di sei giorni dopo.
- **prepare.sh: percorso assoluto.** In GitHub Actions `./prepare.sh src` passava a `docker run -v` un nome relativo,
  che Docker tratta come volume con nome: «Could not locate Gemfile» (run 47659821496). Ora la cartella diventa assoluta.
- **Prima versione** (Simone: «installa Sure con la massima attenzione ai livelli di sicurezza Trivy»). Tre immagini
  per Sure su Unraid, costruite e scansionate da GitHub Actions: `sure-hardened` (Sure v2026.11.30 stabile con
  `apt-get upgrade`, senza gemme di test e con image_processing 2.2.2, ruby-vips 2.3.0, oauth2 2.1.0, webauthn 3.5.2,
  rack 3.2.9, websocket-driver 0.9.2 come nel ramo principale di Sure), `sure-postgres:18` (Alpine aggiornata, senza
  gosu, utente 70) e `sure-redis:8` (Alpine aggiornata, utente 999). Ricostruzione settimanale, pubblicazione bloccata
  da Trivy 0.76.2 se resta una HIGH/CRITICAL correggibile; azioni fissate allo SHA.
  Prova su Unraid prima del push: Trivy sull'immagine ufficiale `stable` 5 CRITICAL e 109 HIGH (19 correggibili),
  sulla nostra 1 CRITICAL e 94 HIGH, tutte senza correzione in Debian (libvips e sistema base); Postgres da 1+39 a 0,
  Redis da 3 a 0. Avvio completo in rete temporanea con filesystem in sola lettura, `--cap-drop ALL` e
  `no-new-privileges`: `/up` 200, login 200, migrazioni, Sidekiq avviato, ridimensionamento con Vips 8.16.1 ok,
  Selenium assente.
