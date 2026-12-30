#!/bin/sh
# Turns the Privacy Policy and Terms of Use pages public or private.
#   scripts/set-legal-public.sh true    footer links on, noindex off, both pages in sitemap.xml
#   scripts/set-legal-public.sh false   footer links off, noindex on, both pages out of sitemap.xml
# Safe to run more than once. It edits index.html, privacy/index.html, terms/index.html, sitemap.xml and site.config.
set -eu
mode="${1:-}"
case "$mode" in true|false) ;; *) echo "usage: $0 true|false" >&2; exit 2 ;; esac
cd "$(dirname "$0")/.."

LINKS='<span class="legal-links"> &middot; <a href="/privacy/" style="color:inherit">Privacy Policy</a> &middot; <a href="/terms/" style="color:inherit">Terms of Use</a></span>'
export LINKS

for f in index.html privacy/index.html terms/index.html; do
  perl -0pi -e 's{<span class="legal-links">.*?</span>}{}s' "$f"
  if [ "$mode" = true ]; then perl -0pi -e 's{</footer>}{$ENV{LINKS}</footer>}' "$f"; fi
done

for f in privacy/index.html terms/index.html; do
  perl -0pi -e 's{^[ \t]*<meta name="robots" content="noindex" />\n}{}m' "$f"
  if [ "$mode" = false ]; then perl -0pi -e 's{(<link rel="canonical"[^\n]*\n)}{$1  <meta name="robots" content="noindex" />\n}' "$f"; fi
done

{
  echo '<?xml version="1.0" encoding="UTF-8"?>'
  echo '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">'
  echo '  <url><loc>https://dockett.ai/</loc></url>'
  if [ "$mode" = true ]; then
    echo '  <url><loc>https://dockett.ai/privacy/</loc></url>'
    echo '  <url><loc>https://dockett.ai/terms/</loc></url>'
  fi
  echo '</urlset>'
} > sitemap.xml

printf '# Set by scripts/set-legal-public.sh. Do not edit by hand.\nlegalPagesPublic=%s\n' "$mode" > site.config
echo "legalPagesPublic=$mode"
