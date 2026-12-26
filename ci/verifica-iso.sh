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

# Solo informazione: quali profili di stampa per la Samsung M2022 sono nell'ISO
tmp=$(mktemp -d)
unsquashfs -q -n -f -d "$tmp/r" "$fs" usr/share/ppd usr/share/cups/drv usr/share/cups/model >/dev/null 2>&1 || true
echo "== Profili di stampa M202x trovati:"
{ grep -rhioE 'M202[0-9]?[^"/]{0,20}' "$tmp/r" 2>/dev/null; grep -ioE '[^/]*m202[^/]*' "$elenco"; } | sort -u | head -20 || true
rm -rf "$tmp"
