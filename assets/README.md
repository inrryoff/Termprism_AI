# Termprism — Mídias e GIFs (Hospedagem Externa)

> **Por que este diretório só mostra este `README.md` no GitHub?**  
> O Git/GitHub não suporta symlinks apontando para URLs HTTP/HTTPS. Para evitar inflar o histórico do repositório com ~15 MB de GIFs e imagens binárias, o `.gitignore` ignora os arquivos de mídia em `assets/*` (exceto este arquivo), mantendo a pasta visível e organizada.

## URL Pública Atual

- **Base URL:** `https://termprism-assets.web.app`
- **Showcase principal:** [showcase-hero.gif](https://termprism-assets.web.app/gifs/showcase-hero.gif)
- **Showcase de presets:** [showcase-presets.gif](https://termprism-assets.web.app/gifs/showcase-presets.gif)
- **Showcase de revelações:** [showcase-reveal.gif](https://termprism-assets.web.app/gifs/showcase-reveal.gif)
- **Ícone oficial:** [termprism-ico.png](https://termprism-assets.web.app/termprism-ico.png)
- **Arte Hero (WebP / JPG):** [hero-prism.webp](https://termprism-assets.web.app/hero-prism.webp) · [hero-prism.jpg](https://termprism-assets.web.app/hero-prism.jpg)
- **Arte Studio (WebP / JPG):** [studio-craft.webp](https://termprism-assets.web.app/studio-craft.webp) · [studio-craft.jpg](https://termprism-assets.web.app/studio-craft.jpg)

## Estrutura Local Esperada

```text
assets/
├── README.md                  # Este índice (versionado no Git)
├── termprism-ico.png          # Ícone oficial do site e README
├── hero-prism.{webp,jpg}      # Arte principal da página inicial
├── studio-craft.{webp,jpg}    # Arte editorial da página inicial
└── gifs/
    ├── showcase-hero.gif
    ├── showcase-presets.gif
    ├── showcase-reveal.gif
    ├── presets/               # 31 GIFs (--preset <nome>)
    ├── reveal/                # 14 GIFs (-e <efeito>)
    └── modes/                 # 16 GIFs (-m 0..15)
```

## Como Enviar as Mídias para o Host Externo

```bash
# 1. Conferir arquivos e tamanho total (sem enviar)
./scripts/upload_assets.sh --dry-run

# 2. Enviar para um site dedicado no Firebase Hosting (mesmo projeto "termprism")
./scripts/upload_assets.sh --firebase termprism-assets

# 3. Ou enviar para Cloudflare R2 (via rclone ou awscli)
./scripts/upload_assets.sh --r2 meu-bucket/termprism-assets

# 4. Ou publicar em um repositório separado (GitHub Pages / jsDelivr)
./scripts/upload_assets.sh --gh-pages https://github.com/inrryoff/termprism-assets.git
```

## Trocar a URL Pública em Todo o Projeto

Depois de hospedar os arquivos em outro domínio ou CDN, atualize automaticamente `README.md`, `assets/README.md`, `Termprism_site/assets-config.js`, `Termprism_site/*.html` e `Termprism_site/gallery-app.js`:

```bash
./scripts/set_assets_url.sh https://seu-dominio-de-imagens.exemplo
```
