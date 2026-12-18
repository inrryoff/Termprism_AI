/*
 * URL pública centralizada das imagens e GIFs do Termprism.
 * Para alterar em todo o site e README de uma vez, execute:
 *   ./scripts/set_assets_url.sh https://seu-host-de-imagens.com
 */
export const ASSETS_BASE_URL = 'https://termprism-assets.web.app';

export function assetUrl(relativePath) {
  const clean = String(relativePath || '').replace(/^\/+/, '');
  return `${ASSETS_BASE_URL.replace(/\/+$/, '')}/${clean}`;
}
