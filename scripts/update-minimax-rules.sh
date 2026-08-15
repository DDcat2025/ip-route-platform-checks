#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_file="$repo_root/sources/minimax-domains.txt"
plain_file="$repo_root/rules/domains/minimax.txt"
shadowrocket_file="$repo_root/rules/shadowrocket/minimax.list"
clash_file="$repo_root/rules/clash/minimax.yaml"

tmp_domains="$(mktemp)"
tmp_plain="$(mktemp)"
tmp_shadowrocket="$(mktemp)"
tmp_clash="$(mktemp)"
trap 'rm -f "$tmp_domains" "$tmp_plain" "$tmp_shadowrocket" "$tmp_clash"' EXIT

awk '
  /^[[:space:]]*#/ || /^[[:space:]]*$/ { next }
  {
    domain = tolower($0)
    gsub(/^[[:space:]]+|[[:space:]]+$/, "", domain)
    if (!seen[domain]++) print domain
  }
' "$source_file" > "$tmp_domains"

while IFS= read -r domain; do
  if [[ ! "$domain" =~ ^([a-z0-9]([a-z0-9-]*[a-z0-9])?\.)+[a-z]{2,}$ ]]; then
    printf 'Invalid domain: %s\n' "$domain" >&2
    exit 1
  fi
done < "$tmp_domains"

cp "$tmp_domains" "$tmp_plain"

while IFS= read -r domain; do
  printf 'DOMAIN-SUFFIX,%s\n' "$domain"
done < "$tmp_domains" > "$tmp_shadowrocket"

{
  printf 'payload:\n'
  while IFS= read -r domain; do
    printf "  - '+.%s'\n" "$domain"
  done < "$tmp_domains"
} > "$tmp_clash"

mkdir -p "$(dirname "$plain_file")" "$(dirname "$shadowrocket_file")" "$(dirname "$clash_file")"
mv "$tmp_plain" "$plain_file"
mv "$tmp_shadowrocket" "$shadowrocket_file"
mv "$tmp_clash" "$clash_file"

printf 'Generated %s unique MiniMax domain suffix rules.\n' "$(wc -l < "$tmp_domains" | tr -d ' ')"
