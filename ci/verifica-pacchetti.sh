#!/bin/bash
# Controlla che tutti i pacchetti dell'elenco esistano in Debian 13 prima di costruire l'ISO.
# Va eseguito dentro un contenitore debian:trixie.
set -u
LISTA="config/package-lists/kenoma.list.chroot"
OPZ="config/includes.chroot_after_packages/usr/share/kenoma/pacchetti-opzionali.txt"

# abilita anche la sezione non-free-firmware (firmware AMD, Realtek, ecc.)
if [ -f /etc/apt/sources.list.d/debian.sources ]; then
  sed -i 's/^Components: main$/Components: main non-free-firmware/' /etc/apt/sources.list.d/debian.sources
fi
apt-get update -qq

mancanti=0
echo "== Pacchetti principali =="
while read -r p; do
  p="${p%%#*}"; p="$(echo "$p" | xargs)"
  [ -z "$p" ] && continue
  if ! apt-cache show "$p" >/dev/null 2>&1; then
    echo "MANCA: $p"
    mancanti=$((mancanti+1))
  fi
done < "$LISTA"

echo "== Paperwork (prova di installazione, da Kenoma Setup) =="
apt-get install -s --install-recommends paperwork-gtk paperwork-gtk-l10n-en tesseract-ocr-ita tesseract-ocr-eng aspell-it sane-airscan >/dev/null \
  && echo "Paperwork: installabile" || echo "ATTENZIONE: Paperwork non installabile"

echo "== Pacchetti opzionali (non bloccano la costruzione) =="
while read -r p; do
  p="${p%%#*}"; p="$(echo "$p" | xargs)"
  [ -z "$p" ] && continue
  apt-cache show "$p" >/dev/null 2>&1 || echo "non presente (verrà saltato): $p"
done < "$OPZ"

if [ "$mancanti" -gt 0 ]; then
  echo
  echo "ERRORE: $mancanti pacchetti principali non esistono in Debian 13. Correggi config/package-lists/kenoma.list.chroot"
  exit 1
fi
echo "Tutti i pacchetti principali sono presenti."
