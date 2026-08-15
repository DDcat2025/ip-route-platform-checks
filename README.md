# IP Route & Platform Connectivity Checks

一套用于排查代理、VPN、TUN、系统代理、DNS、Cloudflare 节点、平台连通性和出口地区的命令集合。原始思路来自 `Claude / Anthropic IP 线路测试`，这里扩展为覆盖 AI、搜索、开发者、社交、云服务、支付与常用地区敏感平台的全套检查。

## 快速开始

macOS 或 Linux 推荐直接运行 Bash 脚本。脚本会检测当前出口 IP、DNS、常见平台 HTTPS 状态、Cloudflare Trace 字段，并输出一个 Markdown 报告到 `reports/` 目录。

```bash
git clone https://github.com/DDcat2025/ip-route-platform-checks.git
cd ip-route-platform-checks
chmod +x scripts/route-check.sh
./scripts/route-check.sh
```

Windows PowerShell 推荐用下面的命令运行。脚本会输出类似的 Markdown 报告，适合在 Clash、Shadowrocket、WARP、公司网络或家庭宽带之间做 A/B 对比。

```powershell
git clone https://github.com/DDcat2025/ip-route-platform-checks.git
cd ip-route-platform-checks
powershell -ExecutionPolicy Bypass -File .\scripts\route-check.ps1
```

## MiniMax 全产品分流规则

仓库同时提供 MiniMax 全产品域名后缀规则，覆盖 MiniMax Code / Agent / Chat、MiniMax Design / Hub、海螺 AI、MiniMax Audio / Music、Talkie、星野、开放平台及其一方静态资源域名。

- [产品与域名映射](docs/minimax-platform-domains.md)
- [Shadowrocket / Surge 规则](rules/shadowrocket/minimax.list)
- [Clash / Mihomo Rule Provider](rules/clash/minimax.yaml)
- [纯域名后缀清单](rules/domains/minimax.txt)
- [可维护源清单](sources/minimax-domains.txt)

Shadowrocket 示例：

```ini
RULE-SET,https://raw.githubusercontent.com/DDcat2025/ip-route-platform-checks/main/rules/shadowrocket/minimax.list,PROXY
```

主清单只收录 MiniMax 一方或产品专用域名。Google / Apple 登录、应用商店、支付、统计、Discord、飞书等共享第三方域名不会被强制代理，避免影响其他应用。运行 `scripts/update-minimax-rules.sh` 可从维护源重新生成各客户端规则。

## 一键检测命令

这组命令适合先确认“当前请求到底从哪里出去”。`ipinfo.io` 和 `ifconfig.me` 用来查看公网出口，Cloudflare Trace 用来查看经过 Cloudflare 的站点看到的 `ip`、`colo`、`loc`、`tls`、`warp` 等字段。短连接成功只能说明基础网络可达，不能等同于长连接、WebSocket、图片生成流式接口一定稳定。

```bash
curl -s https://ipinfo.io/json
curl -s https://ifconfig.me/all
curl -s https://www.cloudflare.com/cdn-cgi/trace | grep -E '^(ip|colo|loc|http|tls|warp)='
```

## AI 平台检测

AI 平台建议分成“API 域名”和“网页产品域名”分别看，因为它们可能走不同 CDN、不同风控策略或不同代理规则。`/cdn-cgi/trace` 只适用于启用了 Cloudflare Trace 的域名；如果返回 HTML、404 或空内容，不代表平台不可用，只代表该域名不提供这个 Trace 端点。

```bash
for url in \
  https://api.openai.com \
  https://chatgpt.com \
  https://api.anthropic.com \
  https://claude.ai \
  https://www.anthropic.com \
  https://gemini.google.com \
  https://aistudio.google.com \
  https://generativelanguage.googleapis.com \
  https://api.mistral.ai \
  https://api.x.ai \
  https://openrouter.ai \
  https://api.perplexity.ai
do
  echo "===== $url ====="
  curl -L -s --connect-timeout 8 --max-time 20 "$url/cdn-cgi/trace" | grep -E '^(ip|colo|loc|http|tls|warp)=' || true
  curl -I -L -s --connect-timeout 8 --max-time 20 "$url" | sed -n '1,8p'
  echo
done
```

## OpenAI / Claude 对比

这组命令用于精确对比 ChatGPT、OpenAI API、Claude Web、Anthropic API 看到的出口信息。重点看 `ip` 是否一致、`loc` 是否符合预期、`colo` 是否稳定，以及 `warp` 是否显示经过 Cloudflare WARP。

```bash
for url in \
  https://api.openai.com \
  https://chatgpt.com \
  https://api.anthropic.com \
  https://claude.ai \
  https://www.anthropic.com
do
  echo "===== $url ====="
  curl -s --connect-timeout 8 --max-time 20 "$url/cdn-cgi/trace" | grep -E '^(ip|colo|loc|http|tls|warp)=' || true
  echo
done
```

## 常用平台 HTTPS 检测

这组命令只看平台首页或主要域名的 HTTP 状态、跳转、CDN 响应头和握手耗时。`403`、`404`、`405` 不一定是失败，很多平台会拒绝命令行 User-Agent 或根路径访问；真正要关注的是 DNS 是否解析、TLS 是否成功、连接是否超时、地区是否被重定向。

```bash
for url in \
  https://www.google.com \
  https://www.youtube.com \
  https://github.com \
  https://api.github.com \
  https://x.com \
  https://www.reddit.com \
  https://discord.com \
  https://web.telegram.org \
  https://www.cloudflare.com \
  https://www.apple.com \
  https://www.microsoft.com \
  https://www.amazon.com \
  https://stripe.com \
  https://vercel.com
do
  echo "===== $url ====="
  curl -I -L -s --connect-timeout 8 --max-time 20 "$url" | sed -n '1,12p'
  echo
done
```

## DNS 解析检测

DNS 解析要分“系统默认 DNS”和“指定公共 DNS”比较。若系统默认 DNS 返回的 IP、CNAME、地区 CDN 与 `1.1.1.1` 或 `8.8.8.8` 差异很大，可能是代理软件的 DNS 策略、运营商 DNS、污染、分流规则或 DoH 配置在影响结果。

```bash
for host in \
  chatgpt.com api.openai.com \
  claude.ai api.anthropic.com \
  gemini.google.com aistudio.google.com \
  github.com api.github.com \
  google.com youtube.com x.com reddit.com
do
  echo "===== $host ====="
  dig +short "$host"
  dig @1.1.1.1 +short "$host"
  dig @8.8.8.8 +short "$host"
  echo
done
```

## TLS 与证书检测

TLS 检测用于发现公司网络、代理软件、抓包工具或安全软件是否做了证书替换。正常情况下，证书链应该由平台自身或常见 CA 签发；如果 Issuer 显示本地代理、公司根证书、杀毒软件名称，需要单独判断是否影响目标平台。

```bash
for host in chatgpt.com api.openai.com claude.ai api.anthropic.com github.com google.com
do
  echo "===== $host ====="
  echo | openssl s_client -servername "$host" -connect "$host:443" 2>/dev/null | openssl x509 -noout -subject -issuer -dates
  echo
done
```

## WebSocket 检测

部分聊天、实时协作和流式生成依赖 WebSocket 或长连接。下面的命令只能做基础握手检查；如果短连接正常但应用仍失败，需要进一步用浏览器开发者工具或平台日志看具体断点。

```bash
curl -I -s --http1.1 \
  -H 'Connection: Upgrade' \
  -H 'Upgrade: websocket' \
  -H 'Sec-WebSocket-Key: SGVsbG8sIHdvcmxkIQ==' \
  -H 'Sec-WebSocket-Version: 13' \
  https://chatgpt.com/
```

## 代理模式 A/B 检测

排查代理时建议一次只改一个变量。先记录“直连、系统代理、TUN 模式、WARP、手机热点”各自的出口 IP、`loc`、`colo`、DNS 结果和平台 HTTP 状态，再比较差异；不要只凭某一次 `curl` 成功或失败判断根因。

```bash
echo "Current proxy env:"
env | grep -iE '^(http_proxy|https_proxy|all_proxy|no_proxy)=' || true

echo "macOS system proxy:"
scutil --proxy

echo "Network interfaces:"
ifconfig | grep -E '^[a-zA-Z0-9]+:|inet |utun|ppp|en[0-9]'

echo "Routes:"
netstat -rn | sed -n '1,80p'
```

## Windows 常用命令

Windows 上优先用 PowerShell 自带命令看 DNS、TLS 和 HTTP 状态。`curl.exe` 指向 Windows 自带 curl，避免 PowerShell 旧版里 `curl` 被别名映射到 `Invoke-WebRequest`。

```powershell
curl.exe -s https://ipinfo.io/json
curl.exe -s https://www.cloudflare.com/cdn-cgi/trace
Resolve-DnsName chatgpt.com
Resolve-DnsName claude.ai
Test-NetConnection chatgpt.com -Port 443
Test-NetConnection api.openai.com -Port 443
Test-NetConnection claude.ai -Port 443
Get-ChildItem Env:*proxy*
netsh winhttp show proxy
ipconfig /all
route print
```

## 字段说明

| 字段 | 含义 | 判断方式 |
| --- | --- | --- |
| `ip` | 目标网站看到的公网出口 IP | 与代理节点、IP 查询网站交叉确认 |
| `colo` | Cloudflare 边缘节点 | 常见为 LAX、SJC、NRT、HKG、SIN 等机场代码 |
| `loc` | Cloudflare 判断的出口国家或地区 | 与目标平台支持地区对照 |
| `http` | HTTP 协议版本 | 可辅助判断代理链路是否降级 |
| `tls` | TLS 版本 | 常见为 TLS 1.2 或 TLS 1.3 |
| `warp` | 是否经过 Cloudflare WARP | `on`、`off` 或其他状态 |
| HTTP 状态码 | 平台返回状态 | `200/301/302/403/404/405` 都可能表示 TLS 和连通性正常 |

## 结果判断建议

如果 `ipinfo.io` 显示的出口国家和目标平台 Trace 的 `loc` 不一致，优先相信目标平台自己的 Trace，因为风控通常以目标平台看到的 IP 和 ASN 为准。如果 API 域名正常、网页域名失败，问题可能在浏览器环境、Cookie、WebSocket、前端资源域名或分流规则；如果网页正常、API 域名失败，问题可能在 API 域名分流、TLS 握手、SNI、HTTP/2、请求头或平台权限。

如果短 `curl -I` 正常但实际应用里流式响应失败，不要把它直接归因为 IP 不通。长连接、HTTP/2、WebSocket、SSE、图片上传、文件下载和浏览器扩展路径都可能走到不同的失败点，下一步应该按代理模式 A/B 记录同一时间窗口下的结果，再看应用日志。
