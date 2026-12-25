#!/bin/bash
# Crea il repository apt firmato di Kenoma nella cartella indicata. La chiave deve essere già in GPG.
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="$1"
bash ci/pacchetti.sh "$OUT"
cd "$OUT"
dpkg-scanpackages --multiversion . /dev/null > Packages
gzip -9kf Packages
apt-ftparchive -o APT::FTPArchive::Release::Origin=Kenoma -o APT::FTPArchive::Release::Label=Kenoma release . > ../Release.tmp
mv ../Release.tmp Release
gpg --batch --yes --clearsign -o InRelease Release
gpg --batch --yes --armor --detach-sign -o Release.gpg Release
echo '<!DOCTYPE html><meta charset="utf-8"><title>Kenoma OS</title><p>Archivio degli aggiornamenti di Kenoma OS.' > index.html
