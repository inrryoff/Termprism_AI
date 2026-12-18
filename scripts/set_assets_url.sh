#!/usr/bin/env bash
# Atualiza a URL base pública das imagens/GIFs em todo o site e documentação.
# Uso: ./scripts/set_assets_url.sh https://novo-host-de-imagens.exemplo

set -euo pipefail

if [[ $# -ne 1 ]]; then
  echo "Uso: $0 <https://nova-url-base>" >&2
  exit 1
fi

NEW_URL="${1%/}"
if [[ ! "$NEW_URL" =~ ^https://.+ ]]; then
  echo "Erro: a URL deve começar com https:// (recebido: $NEW_URL)" >&2
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

python3 - "$ROOT_DIR" "$NEW_URL" <<'PY'
import pathlib, re, sys

root = pathlib.Path(sys.argv[1])
new_url = sys.argv[2].rstrip('/')

cfg_file = root / 'Termprism_site' / 'assets-config.js'
cfg_text = cfg_file.read_text(encoding='utf-8')
m = re.search(r"export const ASSETS_BASE_URL = '([^']+)';", cfg_text)
if not m:
    raise SystemExit('Erro: não foi possível localizar ASSETS_BASE_URL em Termprism_site/assets-config.js')
old_url = m.group(1).rstrip('/')

if old_url == new_url:
    print(f'Nenhuma mudança necessária (URL já é {new_url}).')
    raise SystemExit(0)

targets = [
    root / 'README.md',
    root / 'assets' / 'README.md',
    root / 'Termprism_site' / 'assets-config.js',
    root / 'Termprism_site' / 'index.html',
    root / 'Termprism_site' / 'galeria.html',
    root / 'Termprism_site' / 'simulador.html',
    root / 'Termprism_site' / 'arquitetura.html',
    root / 'Termprism_site' / 'instalar.html',
    root / 'Termprism_site' / '404.html',
]

changed = 0
for path in targets:
    if not path.exists():
        continue
    text = path.read_text(encoding='utf-8')
    updated = text.replace(old_url, new_url)
    if updated != text:
        path.write_text(updated, encoding='utf-8')
        count = text.count(old_url)
        print(f'  ✓ {path.relative_to(root)} ({count} substituição/ões)')
        changed += 1

print(f'Concluído: {old_url} -> {new_url} ({changed} arquivo(s) atualizado(s)).')
PY
