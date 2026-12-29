#!/usr/bin/env bash
# prova.sh <herdr del kit>: installa e disinstalla il kit in una cartella finta, senza toccare il computer.
set -euo pipefail
QUI="$(cd "$(dirname "$0")" && pwd)"; NUOVO="$1"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
for v in $(env | cut -d= -f1 | grep '^HERDR_' || true); do unset "$v"; done
ok() { echo "ok  $1"; }
uguali() { cmp -s "$1" "$2" || { echo "NO  $3"; exit 1; }; ok "$3"; }

case "$(uname -s)" in Darwin) os=macos ;; *) os=linux ;; esac
case "$(uname -m)" in arm64|aarch64) arch=aarch64 ;; *) arch=x86_64 ;; esac
mkdir -p "$T/rete" "$T/casa/.local/bin" "$T/casa/.config/herdr"
cp "$NUOVO" "$T/rete/herdr-$os-$arch"; cp "$QUI/config.toml" "$QUI/assistente" "$T/rete/"
(cd "$T/rete"; if command -v shasum >/dev/null; then shasum -a 256 -- *; else sha256sum -- *; fi > "$T/somme"; mv "$T/somme" SHA256SUMS)
export HOME="$T/casa" PATH="$T/casa/.local/bin:/usr/bin:/bin" HERDR_KIT_URL="file://$T/rete"; unset XDG_CONFIG_HOME
B="$HOME/.local/bin"; C="$HOME/.config/herdr"

if sh "$QUI/install.sh" >"$T/u" 2>&1; then echo "NO  senza Herdr deve fermarsi"; exit 1; fi
grep 'prima installa Herdr' "$T/u" >/dev/null; ok "senza Herdr si ferma e dice cosa fare"

printf '#!/bin/sh\necho "herdr 0.9.5"\n' > "$T/vecchio"; chmod 755 "$T/vecchio"; cp -p "$T/vecchio" "$B/herdr"
echo '# mia' > "$T/mia"; cp "$T/mia" "$C/config.toml"
sh "$QUI/install.sh"
uguali "$B/herdr" "$NUOVO" "Herdr del kit installata"
uguali "$C/config.toml" "$QUI/config.toml" "configurazione installata"
uguali "$C/config.toml.prima-del-kit" "$T/mia" "configurazione di prima salvata"
"$B/herdr" config check; ok "configurazione valida"
echo '# colore mio' >> "$C/config.toml"; cp "$C/config.toml" "$T/toccata"
sh "$QUI/install.sh" >/dev/null
uguali "$C/config.toml" "$T/toccata" "la seconda volta non tocca le mie modifiche"
uguali "$B/herdr.prima-del-kit" "$T/vecchio" "la seconda volta tiene il primo originale"
sh "$QUI/install.sh" --torna >/dev/null
uguali "$B/herdr" "$T/vecchio" "torna: Herdr di prima"
uguali "$C/config.toml" "$T/mia" "torna: configurazione di prima"
[ ! -e "$B/assistente" ]; ok "torna: tolto assistente"

PATH=/usr/bin:/bin SHELL=/bin/zsh sh "$QUI/install.sh" >"$T/u"; riga="$(grep 'echo .export PATH' "$T/u")"
sh -c "$riga"; [ "$(PATH=/usr/bin:/bin sh -c '. "$HOME/.zshrc"; command -v herdr')" = "$B/herdr" ]; ok "la riga per il terminale funziona"
sh "$QUI/install.sh" --torna >/dev/null
rm "$C"/*; sh "$QUI/install.sh" >/dev/null; sh "$QUI/install.sh" --torna >/dev/null
[ ! -e "$C/config.toml" ]; ok "torna: senza configurazione di prima non ne resta una"
echo x >> "$T/rete/config.toml"
if sh "$QUI/install.sh" >/dev/null 2>&1; then echo "NO  file rovinato accettato"; exit 1; fi
uguali "$B/herdr" "$T/vecchio" "con un file rovinato non cambia niente"
echo "tutto a posto"
