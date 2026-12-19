#!/usr/bin/env bash
set -Eeuo pipefail

site_dir="_site"
rm -rf -- "$site_dir"
mkdir -p "$site_dir/legal" "$site_dir/assets" "$site_dir/downloads"

required_pages=(
  index.html
  monitor.html
  control-plane.html
  contact.html
  privacy.html
  voorwaarden.html
  robots.txt
  CNAME
)

for page in "${required_pages[@]}"; do
  if [[ ! -s "$page" ]]; then
    echo "Ontbrekend websitebestand: $page" >&2
    exit 1
  fi
  cp -- "$page" "$site_dir/$page"
done

optional_pages=(
  apps.html
  binnenkort.html
  media.html
  devtools.html
)
for page in "${optional_pages[@]}"; do
  if [[ -s "$page" ]]; then
    cp -- "$page" "$site_dir/$page"
  else
    echo "Optionele pagina overgeslagen: $page"
  fi
done

legal_pages=(
  legal/index.html
  legal/privacy.html
  legal/cookies.html
  legal/voorwaarden.html
  legal/wettelijke-vermeldingen.html
)
for page in "${legal_pages[@]}"; do
  if [[ -s "$page" ]]; then
    mkdir -p "$site_dir/$(dirname "$page")"
    cp -- "$page" "$site_dir/$page"
  fi
done

if [[ ! -d assets ]]; then
  echo "Ontbrekende assetmap: assets" >&2
  exit 1
fi
cp -a assets/. "$site_dir/assets/"
if [[ -s downloads/Mikis13Stream.apk ]]; then
  cp -- downloads/Mikis13Stream.apk "$site_dir/downloads/Mikis13Stream.apk"
fi

{
  cat <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
XML
  sitemap_pages=(
    index.html
    monitor.html
    apps.html
    binnenkort.html
    media.html
    devtools.html
    control-plane.html
    contact.html
  )
  for page in "${sitemap_pages[@]}"; do
    if [[ -s "$site_dir/$page" ]]; then
      printf '  <url><loc>https://www.mikis13.nl/%s</loc></url>\n' "$page"
    fi
  done
  for page in legal/privacy.html legal/voorwaarden.html; do
    if [[ -s "$site_dir/$page" ]]; then
      printf '  <url><loc>https://www.mikis13.nl/%s</loc></url>\n' "$page"
    fi
  done
  echo '</urlset>'
} > "$site_dir/sitemap.xml"
