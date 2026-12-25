#!/bin/sh
# Costruisce l'ISO. Da eseguire come root dentro Debian 13 (o in un contenitore debian:trixie).
set -eu
cd "$(dirname "$0")"
VERSION="$(cat VERSION)"
# alcuni sistemi (per esempio il caricamento dal sito GitHub) perdono il permesso di esecuzione
chmod +x auto/* ci/*.sh config/hooks/live/*.hook.chroot config/includes.chroot_after_packages/usr/local/bin/* 2>/dev/null || true
# i pacchetti di Kenoma e delle app, installati poi da un hook
rm -rf config/includes.chroot_after_packages/usr/share/kenoma/deb
bash ci/pacchetti.sh config/includes.chroot_after_packages/usr/share/kenoma/deb
lb config
lb build 2>&1 | tee build.log
bash ci/verifica-iso.sh
mkdir -p out
for f in ./*.iso; do
  mv "$f" "out/kenoma-os-${VERSION}-amd64.iso"
done
ls -lh out/
