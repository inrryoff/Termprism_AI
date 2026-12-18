#!/usr/bin/env bash
# Termprism — Upload da pasta assets/ para hospedagem externa de mídia.
# Compatível com Termux (Android), Linux e macOS.
#
# Exemplos:
#   ./scripts/upload_assets.sh --dry-run
#   ./scripts/upload_assets.sh --firebase [SITE_ID]
#   ./scripts/upload_assets.sh --r2 <remote:bucket/path>
#   ./scripts/upload_assets.sh --gh-pages <git_remote_url> [branch]

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ASSETS_DIR="${ASSETS_DIR:-$ROOT_DIR/assets}"
MODE="${1:-}"

usage() {
  cat <<'USAGE'
Uso: ./scripts/upload_assets.sh <modo> [argumentos]

Modos disponíveis:
  --dry-run                         Lista os arquivos e tamanho total sem enviar
  --firebase [SITE_ID]              Faz deploy via firebase.assets.json (padrão: termprism-assets)
  --r2 <remote:bucket/prefix>       Envia via rclone (ou aws s3 sync com S3_ENDPOINT)
  --gh-pages <repo_url> [branch]    Envia assets/ para um repo/branch de mídia (padrão: gh-pages)
  --help                            Exibe esta ajuda

Variáveis opcionais:
  ASSETS_DIR                        Caminho da pasta local de mídia (padrão: ./assets)
  S3_ENDPOINT                       Endpoint S3/R2 caso use awscli no modo --r2
USAGE
}

if [[ -z "$MODE" || "$MODE" == "--help" || "$MODE" == "-h" ]]; then
  usage
  exit 0
fi

if [[ ! -d "$ASSETS_DIR" ]]; then
  echo "Erro: diretório de assets não encontrado em: $ASSETS_DIR" >&2
  exit 1
fi

if [[ -L "$ASSETS_DIR" ]]; then
  echo "Erro: $ASSETS_DIR ainda é um symlink. Converta para diretório real antes do upload." >&2
  exit 1
fi

FILE_COUNT="$(find "$ASSETS_DIR" -type f ! -name 'README.md' ! -name '.*' | wc -l | tr -d ' ')"
TOTAL_SIZE="$(du -sh "$ASSETS_DIR" | awk '{print $1}')"

echo "Pasta: $ASSETS_DIR"
echo "Arquivos de mídia: $FILE_COUNT ($TOTAL_SIZE)"

if [[ "$FILE_COUNT" -eq 0 ]]; then
  echo "Aviso: nenhum arquivo de mídia encontrado em $ASSETS_DIR (apenas README.md)." >&2
  exit 1
fi

case "$MODE" in
  --dry-run)
    echo "--- Lista de arquivos que seriam enviados ---"
    find "$ASSETS_DIR" -type f ! -name 'README.md' ! -name '.*' | sort
    ;;

  --firebase)
    SITE_ID="${2:-termprism-assets}"
    if ! command -v firebase >/dev/null 2>&1; then
      echo "Erro: Firebase CLI não instalado. Instale com: npm install -g firebase-tools" >&2
      exit 1
    fi
    TMP_CFG="$(mktemp "$ROOT_DIR/.firebase-assets-XXXXXX.json")"
    trap 'rm -f "$TMP_CFG"' EXIT
    python3 - "$ROOT_DIR/firebase.assets.json" "$TMP_CFG" "$SITE_ID" <<'PY'
import json, sys
src, dst, site = sys.argv[1], sys.argv[2], sys.argv[3]
with open(src, 'r', encoding='utf-8') as f:
    cfg = json.load(f)
cfg['hosting']['site'] = site
with open(dst, 'w', encoding='utf-8') as f:
    json.dump(cfg, f, indent=2)
PY
    echo "Publicando $ASSETS_DIR no site Firebase Hosting '$SITE_ID'..."
    (cd "$ROOT_DIR" && firebase deploy --config "$TMP_CFG" --only hosting)
    echo "Concluído! URL pública: https://${SITE_ID}.web.app"
    echo "Para atualizar os links no site e README:"
    echo "  ./scripts/set_assets_url.sh https://${SITE_ID}.web.app"
    ;;

  --r2)
    TARGET="${2:-}"
    if [[ -z "$TARGET" ]]; then
      echo "Erro: informe o destino (ex.: r2:termprism-assets ou s3://bucket/prefix)." >&2
      exit 1
    fi
    if command -v rclone >/dev/null 2>&1 && [[ "$TARGET" != s3://* ]]; then
      echo "Enviando via rclone para '$TARGET'..."
      rclone copy "$ASSETS_DIR" "$TARGET" \
        --exclude "README.md" \
        --exclude ".*" \
        --header-upload "Cache-Control: public, max-age=31536000, immutable" \
        --progress
    elif command -v aws >/dev/null 2>&1 && [[ "$TARGET" == s3://* ]]; then
      AWS_ARGS=(s3 sync "$ASSETS_DIR" "$TARGET" --exclude "README.md" --exclude ".*" --cache-control "public, max-age=31536000, immutable")
      if [[ -n "${S3_ENDPOINT:-}" ]]; then
        AWS_ARGS+=(--endpoint-url "$S3_ENDPOINT")
      fi
      echo "Enviando via aws s3 sync para '$TARGET'..."
      aws "${AWS_ARGS[@]}"
    else
      echo "Erro: instale 'rclone' (para remote:bucket) ou 'awscli' (para s3://bucket)." >&2
      exit 1
    fi
    echo "Upload concluído! Atualize os links com ./scripts/set_assets_url.sh <URL_PUBLICA>"
    ;;

  --gh-pages)
    REMOTE_URL="${2:-}"
    BRANCH="${3:-gh-pages}"
    if [[ -z "$REMOTE_URL" ]]; then
      echo "Erro: informe a URL do repositório de mídia (ex.: https://github.com/inrryoff/termprism-assets.git)." >&2
      exit 1
    fi
    TMP_REPO="$(mktemp -d)"
    trap 'rm -rf "$TMP_REPO"' EXIT
    echo "Preparando snapshot de $ASSETS_DIR para branch '$BRANCH' em $REMOTE_URL..."
    cp -a "$ASSETS_DIR/." "$TMP_REPO/"
    rm -f "$TMP_REPO/README.md"
    touch "$TMP_REPO/.nojekyll"
    (
      cd "$TMP_REPO"
      git init -b "$BRANCH" >/dev/null
      git add -A
      git commit -m "chore(assets): sync $FILE_COUNT media files" >/dev/null
      git remote add origin "$REMOTE_URL"
      git push --force origin "$BRANCH"
    )
    echo "Concluído! Se for um repo GitHub Pages, atualize os links com ./scripts/set_assets_url.sh <URL_PUBLICA>"
    ;;

  *)
    echo "Erro: modo desconhecido '$MODE'." >&2
    usage
    exit 1
    ;;
esac
