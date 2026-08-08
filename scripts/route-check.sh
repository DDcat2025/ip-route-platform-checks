#!/usr/bin/env bash
set -u

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPORT_DIR="$ROOT_DIR/reports"
mkdir -p "$REPORT_DIR"
REPORT="$REPORT_DIR/route-check-$(date +%Y%m%d-%H%M%S).md"

trace_fields='^(ip|colo|loc|http|tls|warp)='

ai_urls=(
  "https://api.openai.com"
  "https://chatgpt.com"
  "https://api.anthropic.com"
  "https://claude.ai"
  "https://www.anthropic.com"
  "https://gemini.google.com"
  "https://aistudio.google.com"
  "https://generativelanguage.googleapis.com"
  "https://api.mistral.ai"
  "https://api.x.ai"
  "https://openrouter.ai"
  "https://api.perplexity.ai"
)

platform_urls=(
  "https://www.google.com"
  "https://www.youtube.com"
  "https://github.com"
  "https://api.github.com"
  "https://x.com"
  "https://www.reddit.com"
  "https://discord.com"
  "https://web.telegram.org"
  "https://www.cloudflare.com"
  "https://www.apple.com"
  "https://www.microsoft.com"
  "https://www.amazon.com"
  "https://stripe.com"
  "https://vercel.com"
)

hosts=(
  "chatgpt.com"
  "api.openai.com"
  "claude.ai"
  "api.anthropic.com"
  "gemini.google.com"
  "aistudio.google.com"
  "github.com"
  "api.github.com"
  "google.com"
  "youtube.com"
  "x.com"
  "reddit.com"
)

run_section() {
  local title="$1"
  shift
  {
    echo
    echo "## $title"
    echo
    echo '```text'
    "$@"
    echo '```'
  } >> "$REPORT"
}

http_head() {
  local url="$1"
  curl -I -L -s --connect-timeout 8 --max-time 20 "$url" | sed -n '1,12p'
}

cf_trace() {
  local url="$1"
  curl -L -s --connect-timeout 8 --max-time 20 "$url/cdn-cgi/trace" | grep -E "$trace_fields" || true
}

{
  echo "# Route Check Report"
  echo
  echo "- generated_at: $(date -u '+%Y-%m-%dT%H:%M:%SZ')"
  echo "- local_time: $(date)"
  echo "- machine: $(uname -a)"
} > "$REPORT"

run_section "Public Egress IP" bash -c 'curl -s --connect-timeout 8 --max-time 20 https://ipinfo.io/json; echo; curl -s --connect-timeout 8 --max-time 20 https://ifconfig.me/all'
run_section "Cloudflare Trace" bash -c "curl -s --connect-timeout 8 --max-time 20 https://www.cloudflare.com/cdn-cgi/trace | grep -E '$trace_fields' || true"

{
  echo
  echo "## AI Platform Trace And HTTPS"
  echo
  echo '```text'
  for url in "${ai_urls[@]}"; do
    echo "===== $url ====="
    cf_trace "$url"
    http_head "$url"
    echo
  done
  echo '```'
} >> "$REPORT"

{
  echo
  echo "## Common Platform HTTPS"
  echo
  echo '```text'
  for url in "${platform_urls[@]}"; do
    echo "===== $url ====="
    http_head "$url"
    echo
  done
  echo '```'
} >> "$REPORT"

{
  echo
  echo "## DNS Compare"
  echo
  echo '```text'
  for host in "${hosts[@]}"; do
    echo "===== $host ====="
    if command -v dig >/dev/null 2>&1; then
      echo "[system]"
      dig +short "$host"
      echo "[1.1.1.1]"
      dig @1.1.1.1 +short "$host"
      echo "[8.8.8.8]"
      dig @8.8.8.8 +short "$host"
    else
      nslookup "$host"
    fi
    echo
  done
  echo '```'
} >> "$REPORT"

{
  echo
  echo "## TLS Certificates"
  echo
  echo '```text'
  for host in chatgpt.com api.openai.com claude.ai api.anthropic.com github.com google.com; do
    echo "===== $host ====="
    echo | openssl s_client -servername "$host" -connect "$host:443" 2>/dev/null | openssl x509 -noout -subject -issuer -dates || true
    echo
  done
  echo '```'
} >> "$REPORT"

{
  echo
  echo "## Local Proxy And Route"
  echo
  echo '```text'
  echo "[proxy env]"
  env | grep -iE '^(http_proxy|https_proxy|all_proxy|no_proxy)=' || true
  echo
  if command -v scutil >/dev/null 2>&1; then
    echo "[macOS scutil --proxy]"
    scutil --proxy
    echo
  fi
  echo "[interfaces]"
  ifconfig | grep -E '^[a-zA-Z0-9]+:|inet |utun|ppp|en[0-9]' || true
  echo
  echo "[routes]"
  netstat -rn | sed -n '1,80p' || true
  echo '```'
} >> "$REPORT"

echo "Report written to: $REPORT"
