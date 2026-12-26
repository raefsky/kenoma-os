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

# Contenuto della 1.0
for f in usr/bin/xfce4-screensaver usr/local/bin/kenoma-nome etc/apt/apt.conf.d/99kenoma-nome; do
  if grep -qx "squashfs-root/$f" "$elenco"; then echo "ok      $f"
  else echo "MANCA   $f"; mancanti=$((mancanti+1)); fi
done
for f in usr/bin/flatpak usr/bin/riseup-vpn usr/bin/protonvpn-app usr/bin/gnome-keyring-daemon; do
  if grep -qx "squashfs-root/$f" "$elenco"; then echo "DA TOGLIERE $f"; mancanti=$((mancanti+1))
  else echo "tolto   $f"; fi
done
tmp=$(mktemp -d)
unsquashfs -q -n -f -d "$tmp/r" "$fs" usr/lib/os-release etc/os-release etc/issue usr/share/kenoma/versione >/dev/null 2>&1 || true
( cd "$tmp/r"; ls -l etc/os-release usr/lib/os-release usr/share/kenoma/versione; head -n3 usr/lib/os-release; cat etc/issue ) || true
if ! grep -q '^PRETTY_NAME="Kenoma OS' "$tmp/r/usr/lib/os-release"; then echo "MANCA   il nome Kenoma OS"; mancanti=$((mancanti+1)); fi
rm -rf "$tmp"
if [ "$mancanti" -gt 0 ]; then echo "ERRORE: l'ISO non ha il contenuto previsto" >&2; exit 1; fi
