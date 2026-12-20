# Kenoma OS

Distro Linux personale, leggera e in italiano, basata su **Debian 13 "trixie"** con desktop **XFCE**.
Aspetto ispirato a macOS ma con identità propria: dock in basso, barra in alto, tema chiaro e scuro
con cambio automatico, accento arancio come la fenice del logo.

> Stato: **versione 0.1, mai ancora costruita.** Il primo avvio del workflow può dare errori da correggere.

## Come funziona (in breve)

Questo repository contiene la **ricetta**, non la distro già pronta.
GitHub Actions la "cucina" da solo e produce un file **ISO** da mettere su una chiavetta.

1. Vai nella scheda **Actions** del repository.
2. Scegli **Costruisci Kenoma OS** e premi **Run workflow**.
3. Dopo 40-90 minuti trovi l'ISO tra gli **Artifacts** (oppure, per le versioni con tag `v0.1`, nelle **Releases**).
4. Prova l'ISO prima in una macchina virtuale (VirtualBox o GNOME Boxes), poi sul mini PC.

Il primo passo del workflow controlla che ogni pacchetto esista in Debian 13 e ti dice quali mancano.

## Cosa c'è dentro

| Cartella o file | A cosa serve |
|---|---|
| `auto/config` | Impostazioni di base: Debian 13, italiano, firmware non liberi, ISO avviabile da USB |
| `config/package-lists/kenoma.list.chroot` | Elenco dei programmi installati |
| `config/includes.chroot_after_packages/usr/share/kenoma/pacchetti-opzionali.txt` | Pacchetti "se disponibili" |
| `config/hooks/live/` | Passaggi automatici: app di Roby da GitHub, tema, impostazioni di sistema |
| `config/includes.chroot_after_packages/` | File copiati nel sistema: script, configurazioni, logo, sfondi, icone, installatore |
| `ci/verifica-pacchetti.sh` | Controllo dei nomi dei pacchetti |
| `.github/workflows/build-iso.yml` | Il "forno": costruisce l'ISO su GitHub |

## Scelte principali

- **Lingua e tastiera:** italiano, fuso orario Europe/Rome.
- **Installatore:** Calamares. Ingresso con password. Accesso automatico spuntabile; cifratura del disco proposta.
- **Cartella Attività:** creata al primo accesso con Lavoro (Didattica, Riunioni, Documenti, Progetti), Podcast, Musica, Grafica, Video, Scrittura, Studio, Archivio. Ogni cartella ha la sua icona.
- **Tema:** chiaro dalle 7 alle 19, scuro di sera. Si cambia con `kenoma-tema chiaro|scuro|auto` o da Kenoma Setup.
- **Programmi:** Firefox ESR, Chromium, Audacity, VLC, KeePassXC, Atril, Timeshift, GParted.
- **Non inclusi (si installano dopo):** VeraCrypt, OnlyOffice, kDrive. Flatpak è facoltativo, da Kenoma Setup.
- **App di Roby:** vignetta, sottovoce, Tag-liatelle, pando-wood-wide-web, menabo, phoenix-neocollage, scaricate da github.com/raefsky durante la costruzione.
- **Sicurezza:** firewall attivo, aggiornamenti di sicurezza automatici, AppArmor, impostazioni di kernel più sicure, criteri per Firefox e Chromium, zram al posto di un grande swap.

## Hardware di riferimento

Bosgame E2 Neo: Ryzen 5 3500U (Vega 8), 16 GB RAM, SSD 256 GB, un monitor HP 24fw Full HD.
Stampante Samsung Xpress M2022W (driver Samsung Unified Linux Driver da installare dopo), HP Envy 4527 (HPLIP e SANE).

## Lista di prova per il primo avvio

- [ ] L'ISO si avvia da USB (UEFI)
- [ ] Il desktop è in italiano, tastiera italiana
- [ ] Wi-Fi e Bluetooth funzionano (altrimenti: Kenoma Setup, "Hardware", e manda il file)
- [ ] L'installatore parte e porta a termine l'installazione
- [ ] Dock, barra in alto e tema chiaro e scuro
- [ ] Le cartelle Attività con le icone
- [ ] Le sei app di Roby si aprono dal menu
- [ ] Firefox e Chromium con uBlock Origin
- [ ] Stampa e scansione con HP Envy 4527
- [ ] Stampante Samsung (dopo il driver)
- [ ] Secure Boot (se attivo nel BIOS)

## Da fare nelle prossime versioni

- Schermata di avvio (GRUB e Plymouth) con il marchio Kenoma
- Icone personalizzate per le sei app
- Verifica dell'ID dell'estensione uBlock Origin Lite per Chromium
- Pannello di benvenuto al primo avvio
- Firma dell'ISO

## Se l'ISO supera 2 GB

GitHub non accetta file oltre circa 2 GB nelle release. In quel caso il workflow li divide in parti `kenoma-os-parte-00.part`, `...-01.part`. Per riunirle:

```
cat kenoma-os-parte-*.part > kenoma-os.iso
sha256sum -c SHA256SUMS
```

## Licenze

Da decidere. Il tema delle finestre è Arc (GPL-3.0, pacchetto Debian), le icone sono WhiteSur (GPL-3.0). Poppins (nel logo) è OFL. Il logo di Kenoma OS è di Roby.
