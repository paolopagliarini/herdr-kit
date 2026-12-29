#!/bin/sh
# Installa il kit sopra un Herdr già installato (Mac e Linux).
#
#   install.sh           mette la Herdr modificata, la configurazione e il comando "assistente"
#   install.sh --torna   rimette Herdr e la configurazione di prima
set -eu

BASE="${HERDR_KIT_URL:-https://github.com/paolopagliarini/herdr-kit/releases/latest/download}"
BIN="${HERDR_INSTALL_DIR:-$HOME/.local/bin}"
CONF="${XDG_CONFIG_HOME:-$HOME/.config}/herdr"

dici() { printf '  > %s\n' "$1"; }
ferma() { printf '  x %s\n' "$1" >&2; exit 1; }
del_kit() { "$1" --default-config 2>/dev/null | grep pane_outer_top_border >/dev/null; }
riapri() {
  if "$BIN/herdr" session list 2>/dev/null | grep running >/dev/null; then
    dici "Herdr è aperto. Quando gli agenti hanno finito: herdr server stop (li chiude), poi riaprilo con herdr"
  else
    dici "fatto: aprilo con herdr"
  fi
}

torna() {
  [ -e "$BIN/herdr.prima-del-kit" ] || [ -e "$CONF/config.toml.prima-del-kit" ] || [ -e "$CONF/config.toml.nuova-col-kit" ] || ferma "non c'è niente da rimettere"
  if [ -e "$BIN/herdr.prima-del-kit" ]; then mv -f "$BIN/herdr.prima-del-kit" "$BIN/herdr"; dici "rimesso Herdr di prima"
  elif [ -e "$BIN/herdr" ] && del_kit "$BIN/herdr"; then rm -f "$BIN/herdr"; dici "tolta la Herdr del kit"; fi
  if [ -e "$CONF/config.toml" ] && [ -e "$CONF/config.toml.prima-del-kit" ]; then
    mv -f "$CONF/config.toml" "$CONF/config.toml.del-kit"; mv -f "$CONF/config.toml.prima-del-kit" "$CONF/config.toml"
    dici "rimessa la configurazione di prima; quella del kit è in config.toml.del-kit"
  elif [ -e "$CONF/config.toml.nuova-col-kit" ]; then
    mv -f "$CONF/config.toml" "$CONF/config.toml.del-kit"; dici "tolta la configurazione del kit; è in config.toml.del-kit"
  fi
  rm -f "$CONF/config.toml.nuova-col-kit" "$BIN/assistente"
  dici "se Herdr è aperto, chiudilo con herdr server stop e riaprilo"
}

case "${1:-}" in
  "") ;;
  --torna) torna; exit 0 ;;
  *) sed -n '4,5p' "$0"; exit 1 ;;
esac

case "$(uname -s)" in
  Darwin) os=macos ;;
  Linux) os=linux ;;
  *) ferma "il kit è per Mac e Linux" ;;
esac
case "$(uname -m)" in
  arm64|aarch64) arch=aarch64 ;;
  x86_64|amd64) arch=x86_64 ;;
  *) ferma "processore non previsto: $(uname -m)" ;;
esac
file="herdr-$os-$arch"

command -v curl >/dev/null || ferma "serve curl"
if ! command -v herdr >/dev/null && [ ! -x "$BIN/herdr" ]; then
  ferma "prima installa Herdr: curl -fsSL https://herdr.dev/install.sh | sh"
fi

tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
dici "scarico $file"
for f in "$file" config.toml assistente SHA256SUMS; do
  curl -fsSL --retry 3 "$BASE/$f" -o "$tmp/$f" || ferma "non riesco a scaricare $f"
done
if command -v shasum >/dev/null; then impronta() { shasum -a 256 "$1"; }; else impronta() { sha256sum "$1"; }; fi
for f in "$file" config.toml assistente; do
  attesa="$(awk -v f="$f" '$2 == f { print $1 }' "$tmp/SHA256SUMS")"
  [ -n "$attesa" ] && [ "$(impronta "$tmp/$f" | awk '{ print $1 }')" = "$attesa" ] || ferma "$f è arrivato rovinato: riprova"
done
chmod 755 "$tmp/$file" "$tmp/assistente"
del_kit "$tmp/$file" || ferma "la Herdr scaricata non parte su questo computer: niente è cambiato"

mkdir -p "$BIN" "$CONF"
if [ -e "$BIN/herdr" ] && ! del_kit "$BIN/herdr"; then
  cp -p "$BIN/herdr" "$BIN/herdr.prima-del-kit"; dici "Herdr di prima salvato in $BIN/herdr.prima-del-kit"
fi
# Copia e poi rinomina: se si ferma a metà, il programma installato resta quello di prima.
cp "$tmp/$file" "$BIN/herdr.nuovo" && mv -f "$BIN/herdr.nuovo" "$BIN/herdr"
cp "$tmp/assistente" "$BIN/assistente.nuovo" && mv -f "$BIN/assistente.nuovo" "$BIN/assistente"
dici "installato $("$BIN/herdr" --version) con le modifiche del kit"

if [ -e "$CONF/config.toml" ] && grep '^# herdr-kit' "$CONF/config.toml" >/dev/null; then
  dici "la tua configurazione del kit resta com'è"
else
  if [ -e "$CONF/config.toml" ]; then
    mv "$CONF/config.toml" "$CONF/config.toml.prima-del-kit"; dici "configurazione di prima salvata in $CONF/config.toml.prima-del-kit"
  else
    : > "$CONF/config.toml.nuova-col-kit"
  fi
  cp "$tmp/config.toml" "$CONF/config.toml"
fi

hash -r 2>/dev/null || true
if [ "$(command -v herdr || true)" != "$BIN/herdr" ]; then
  case "${SHELL:-}" in */bash) rc="$HOME/.bashrc" ;; *) rc="$HOME/.zshrc" ;; esac
  dici "manca un passo: il terminale non trova ancora il comando herdr. Incolla questa riga, poi chiudi e riapri il terminale"
  printf "\n      echo 'export PATH=\"%s:\$PATH\"' >> \"%s\"\n\n" "$BIN" "$rc"
fi
riapri
