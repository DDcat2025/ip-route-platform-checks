#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
source_base="https://raw.githubusercontent.com/v2fly/domain-list-community/master/data"
extra_file="$repo_root/sources/bytedance-extra-domains.txt"
shadowrocket_output="$repo_root/rules/shadowrocket/bytedance.list"
plain_output="$repo_root/rules/domains/bytedance.txt"
download_dir="$(mktemp -d)"
records_file="$download_dir/records.tsv"
normalized_file="$download_dir/normalized.tsv"

cleanup() {
  find "$download_dir" -type f -delete
  rmdir "$download_dir"
}
trap cleanup EXIT

source_files=(
  bytedance
  bytedance-ai-!cn
  dola
  doubao
  douyin
  fqnovel
  juejin
  lark
  feishu
  lark-global
  tiktok
  trae
  volcengine
  dongchedi
)

export source_base download_dir
printf '%s\n' "${source_files[@]}" |
  xargs -n 1 -P 6 sh -c '
    source_name="$1"
    curl --fail --location --silent --show-error \
      --retry 3 --connect-timeout 10 --max-time 60 \
      --output "$download_dir/$source_name" \
      "$source_base/$source_name"
  ' _

for source_name in "${source_files[@]}"; do
  awk '
      {
        sub(/\r$/, "")
        sub(/[[:space:]]+#.*/, "")
      }
      /^[[:space:]]*$/ || /^[[:space:]]*#/ || /^include:/ { next }
      {
        value = $1
        if (value ~ /^regexp:/) next
        if (value ~ /^full:/) {
          sub(/^full:/, "", value)
          print "DOMAIN\t" tolower(value)
        } else {
          print "DOMAIN-SUFFIX\t" tolower(value)
        }
      }
    ' "$download_dir/$source_name" >> "$records_file"
done

awk '
  /^[[:space:]]*$/ || /^[[:space:]]*#/ { next }
  $1 == "DOMAIN" || $1 == "DOMAIN-SUFFIX" {
    print $1 "\t" tolower($2)
  }
' "$extra_file" >> "$records_file"

awk -F '\t' '
  $1 != "DOMAIN" && $1 != "DOMAIN-SUFFIX" { next }
  $2 !~ /^([a-z0-9_*-]+\.)*[a-z0-9_-]+\.[a-z0-9_-]+$/ { next }
  { print $1 "\t" $2 }
' "$records_file" | LC_ALL=C sort -u > "$normalized_file"

shadowrocket_tmp="$(mktemp "$repo_root/rules/shadowrocket/bytedance.list.XXXXXX")"
plain_tmp="$(mktemp "$repo_root/rules/domains/bytedance.txt.XXXXXX")"

{
  printf '%s\n' \
    '# NAME: ByteDance Platforms' \
    '# FORMAT: Shadowrocket remote rule-set payload (policy is assigned by RULE-SET)' \
    '# SOURCE: v2fly/domain-list-community (MIT) plus sources/bytedance-extra-domains.txt' \
    '# PRIORITY: jimeng.jianying.com is intentionally first'
  printf 'DOMAIN,jimeng.jianying.com\n'
  awk -F '\t' '$2 != "jimeng.jianying.com" { print $1 "," $2 }' "$normalized_file"
} > "$shadowrocket_tmp"

{
  printf 'jimeng.jianying.com\n'
  awk -F '\t' '$2 != "jimeng.jianying.com" { print $2 }' "$normalized_file" | LC_ALL=C sort -u
} > "$plain_tmp"

mv "$shadowrocket_tmp" "$shadowrocket_output"
mv "$plain_tmp" "$plain_output"

printf 'Updated %s (%s rules)\n' "$shadowrocket_output" "$(grep -cE '^(DOMAIN|DOMAIN-SUFFIX),' "$shadowrocket_output")"
printf 'Updated %s (%s domains)\n' "$plain_output" "$(wc -l < "$plain_output" | tr -d ' ')"
