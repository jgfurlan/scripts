#!/usr/bin/env zsh
# Seguro em zsh e não quebra com glob vazio

set -e          # aborta em erro
set -u          # erro se usar var não definida
set -o pipefail # falha se algum comando do pipe falhar

# === Configuráveis ===
: ${CLEAN_TMP_DIR:="$HOME/tmp"}          # mude para $HOME/temp se quiser
: ${CLEAN_CACHE_DAYS:="10"}              # dias para manter no cache
: ${XDG_CACHE_HOME:="$HOME/.cache"}      # cache padrão
: ${CLEAN_DOWNLOADS_DAYS:="30"}

# Garante existência das pastas
mkdir -p "$CLEAN_TMP_DIR" "$XDG_CACHE_HOME"

# Limpa SOMENTE o conteúdo de tmp, não a pasta
# (evita erro quando vazio e é seguro)
if [[ -d "$HOME/Downloads" ]]; then
  find "$HOME/Downloads" -type f -mtime +$CLEAN_DOWNLOADS_DAYS -print -delete
fi

if [[ -d "$CLEAN_TMP_DIR" ]]; then
  find "$CLEAN_TMP_DIR" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
fi

# Limp

