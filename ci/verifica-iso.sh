#!/bin/bash
# Dopo la costruzione: controlla che dentro il sistema dell'ISO ci siano gli strumenti indispensabili
# per installare Kenoma e per collegarsi in Wi-Fi. Se ne manca uno, la costruzione fallisce.
set -euo pipefail
fs="${1:-binary/live/filesystem.squashfs}"
elenco=$(mktemp); trap 'rm -f "$elenco"' EXIT
unsquashfs -l "$fs" > "$elenco"
mancanti=0
for f in usr/sbin/mkfs.fat usr/sbin/mkfs.ext4 usr/sbin/sfdisk usr/sbin/mkswap usr/bin/unsquashfs usr/bin/rsync \
         usr/bin/efibootmgr usr/sbin/grub-install usr/lib/grub/x86_64-efi/modinfo.sh \
         usr/lib/shim/shimx64.efi.signed usr/sbin/cryptsetup usr/sbin/wpa_supplicant usr/bin/calamares; do
  if grep -qx "squashfs-root/$f" "$elenco"; then echo "ok      $f"
  else echo "MANCA   $f"; mancanti=$((mancanti+1)); fi
done
if [ "$mancanti" -gt 0 ]; then echo "ERRORE: nell'ISO mancano $mancanti strumenti indispensabili" >&2; exit 1; fi
