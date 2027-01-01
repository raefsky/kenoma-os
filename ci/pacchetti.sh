#!/bin/bash
# Prepara tutti i pacchetti .deb di Kenoma. Li usa sia la costruzione dell'ISO sia il repository degli aggiornamenti.
# Uso: bash ci/pacchetti.sh <cartella di uscita>
set -euo pipefail
cd "$(dirname "$0")/.."
RADICE="$PWD"
mkdir -p "$1"; USCITA="$(cd "$1" && pwd)"
LAVORO="$(mktemp -d)"; trap 'rm -rf "$LAVORO"' EXIT
git config --global --add safe.directory "$RADICE" 2>/dev/null || true
DATA_KENOMA=$(git log -1 --format=%ct)

ultima_release() {  # nome-repository -> tag con il numero di versione più alto
  git ls-remote --tags --refs --sort=-v:refname "https://github.com/raefsky/$1.git" 'v*' | sed -n '1s#.*refs/tags/##p'
}

impacchetta() {  # cartella nome versione data dipendenze descrizione
  local d="$1"
  mkdir -p "$d/DEBIAN"
  cat > "$d/DEBIAN/control" <<CTL
Package: $2
Version: $3
Architecture: all
Maintainer: raefsky <raefsky@users.noreply.github.com>
Depends: $5
Section: misc
Priority: optional
Description: $6
CTL
  find "$d" -type d -exec chmod 755 {} +
  find "$d" -type f -exec chmod 644 {} +
  for x in "$d"/usr/bin/* "$d"/usr/local/bin/* "$d"/DEBIAN/postinst; do
    if [ -f "$x" ]; then chmod 755 "$x"; fi
  done
  SOURCE_DATE_EPOCH="$4" dpkg-deb --root-owner-group --build "$d" "$USCITA/$2_$3_all.deb" >/dev/null
}

# --- 1. Kenoma: programmi propri, temi, icone, schermata di avvio, indirizzo degli aggiornamenti ---
B="$LAVORO/base"
for p in usr/local/bin usr/local/share/applications usr/share/kenoma usr/share/applications usr/share/icons usr/share/plymouth usr/share/keyrings \
         etc/apt/apt.conf.d/99kenoma-nome etc/xdg/autostart etc/systemd/user etc/chromium/policies etc/apt/sources.list.d; do
  mkdir -p "$B/$(dirname "$p")"
  cp -a "config/includes.chroot_after_packages/$p" "$B/$p"
done
rm -rf "$B/usr/share/kenoma/deb"
cp VERSION "$B/usr/share/kenoma/versione"
mkdir -p "$B/DEBIAN"
cat > "$B/DEBIAN/postinst" <<'PI'
#!/bin/sh
set -e
gtk-update-icon-cache -q -f /usr/share/icons/hicolor 2>/dev/null || true
# dopo un aggiornamento (non durante la costruzione dell'ISO) rinnova la schermata di avvio
if [ "$1" = configure ] && [ -n "$2" ] && command -v update-initramfs >/dev/null; then update-initramfs -u || true; fi
PI
impacchetta "$B" kenoma-base "1.$DATA_KENOMA" "$DATA_KENOMA" "python3, gdebi, xdg-desktop-portal-gtk" "Kenoma OS, programmi e aspetto di base"

# --- 2. Le app web di Roby, dall'ultima release di ciascuna ---
W="$LAVORO/web"
mkdir -p "$W/usr/share/kenoma/app" "$W/usr/share/applications" "$W/usr/share/icons/hicolor/scalable/apps" "$W/usr/bin"
cp pacchetti/app-web/bin/kenoma-app "$W/usr/bin/"
cp pacchetti/app-web/icone/*.svg "$W/usr/share/icons/hicolor/scalable/apps/"
DATA_WEB=$DATA_KENOMA
# repository|Nome nel menu|Descrizione|Categorie|porta del server locale (vuota = si apre come file)
for riga in \
  "vignetta|Vignetta|Officina del Fumetto, per creare fumetti|Graphics;|" \
  "sottovoce|Sottovoce|Mixa voce e musica per i podcast|AudioVideo;Audio;|" \
  "Tag-liatelle|Tag-liatelle|Tag e copertine per MP3 e FLAC|AudioVideo;Audio;|" \
  "menabo|Menabò|Visualizzatore di immagini in stile camera oscura|Graphics;|47811" \
  "phoenix-neocollage|Phoenix NeoCollage|Collage creativo|Graphics;|47812"; do
  IFS='|' read -r repo nome desc categorie porta <<< "$riga"
  tag=$(ultima_release "$repo")
  [ -n "$tag" ] || { echo "ERRORE: nessuna release per $repo" >&2; exit 1; }
  dir="$W/usr/share/kenoma/app/$repo"
  git clone -q --depth 1 --branch "$tag" "https://github.com/raefsky/$repo.git" "$dir"
  t=$(git -C "$dir" log -1 --format=%ct); [ "$t" -gt "$DATA_WEB" ] && DATA_WEB=$t
  rm -rf "$dir/.git" "$dir/.github"
  [ -f "$dir/index.html" ] || { echo "ERRORE: $repo senza index.html" >&2; exit 1; }
  avvio="/usr/bin/kenoma-app $repo ${porta:-file} index.html"
  cat > "$W/usr/share/applications/kenoma-app-$repo.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=$nome
Comment=$desc
Exec=$avvio
Icon=kenoma-app-$repo
Terminal=false
Categories=$categorie
StartupWMClass=$repo
DESK
  echo "$repo $tag"
done
impacchetta "$W" kenoma-app-web "1.$DATA_WEB" "$DATA_WEB" "chromium, firefox-esr, python3" "Le app web di Kenoma OS"

# --- 3. I pacchetti che Roby pubblica nelle release ---
for coppia in "calendario:calendario-dautore" "pando-wood-wide-web:pando"; do
  repo=${coppia%:*}; nome=${coppia#*:}
  tag=$(ultima_release "$repo"); file="${nome}_${tag#v}_all.deb"
  curl -fsSL --retry 3 -o "$USCITA/$file" "https://github.com/raefsky/$repo/releases/download/$tag/$file"
  [ "$(dpkg-deb -f "$USCITA/$file" Package)" = "$nome" ]
  echo "$repo $tag"
done
# --- 4. Kenoma Viewer (visualizzatore di immagini): usa l'ultima release, se non c'è ancora usa il ramo principale ---
repo=kenoma-viewer-linux
tag=$(ultima_release "$repo")
dir="$LAVORO/$repo"
git clone -q --depth 1 ${tag:+--branch "$tag"} "https://github.com/raefsky/$repo.git" "$dir"
bash "$dir/costruisci-deb.sh" >/dev/null
file=$(ls "$dir"/uscita/kenoma-viewer_*_all.deb | head -1)
[ "$(dpkg-deb -f "$file" Package)" = "kenoma-viewer" ]
cp "$file" "$USCITA/"
echo "$repo ${tag:-ramo principale}"
ls -l "$USCITA"
