# MiniMax 全产品域名与代理分流清单

更新日期：2026-08-14

## 结论

本规则以 **10 个可公开验证的一方根域名** 覆盖 MiniMax 当前产品、国内外入口、API、静态资源和仍在使用的兼容入口。规则使用 `DOMAIN-SUFFIX`，因此一条根域名会覆盖该域名下全部现有及未来子域名；10 条后缀规则并不等于只覆盖 10 个网站。

“所有”在这里的准确边界是：截至更新日期，MiniMax 官方网站、官方产品页、官方开放平台、公司披露文件以及产品网页实际引用中可以公开验证的域名。无法从公网证明的内网、灰度、临时域名不作虚假承诺。

## 产品覆盖矩阵

| 产品 / 服务 | 当前或兼容入口 | 主规则覆盖 | 证据与说明 |
| --- | --- | --- | --- |
| MiniMax 公司与研究 | `www.minimax.io`、`www.minimaxi.com`、`www.minimax.cn` | `minimax.io`、`minimaxi.com`、`minimax.cn` | 国际、国内及官方镜像根域名 |
| MiniMax Code / Agent / Chat | `code.minimax.io`、`agent.minimax.io`、`code.minimaxi.com`、`agent.minimaxi.com`、`chat.minimax.io` | 上述三个 MiniMax 根域名 | `code.minimax.io` 当前会转入 Agent；Mavis、MaxHermes、MaxClaw 等 Agent 能力共用该入口；Chat 作为兼容入口保留 |
| MiniMax Design / Hub | `design.minimax.io`、`hub.minimax.io`、`design.minimaxi.com`、`hub.minimaxi.com` | `minimax.io`、`minimaxi.com` | 现名 Design，Hub 域名仍作为入口/品牌兼容 |
| 海螺 AI（国内） | `hailuoai.com`、`hailuoai.com/agent` | `hailuoai.com` | 国内网页、App、Video/Media Agent 产品入口 |
| Hailuo AI（海外） | `hailuoai.video`、`hailuo.ai` | `hailuoai.video`、`hailuo.ai` | 当前海外视频入口及历史兼容入口；同时覆盖 Video/Media Agent 和各自 CDN 子域名 |
| MiniMax Audio / Music | `minimax.io/audio`、`minimax.io/audio/music` | `minimax.io`、`minimax.chat`、`hailuo.ai` | 产品页面在主站路径下，媒体资源使用 MiniMax/Hailuo 一方资源域名 |
| Talkie | `talkie-ai.com`、`www.talkie-ai.com` | `talkie-ai.com` | Talkie Chat、Create、Community、Claw 等功能共用该根域；后缀规则同时覆盖 `api`、`cdn`、`create` 等子域名 |
| 星野 | `www.xingyeai.com`、`m.xingyeai.com`、`www.xingyeai.com/create` | `xingyeai.com`、`xaminim.com` | 官网、App 下载、创作中心及移动/支持域名；官方页面源码可见 `xaminim.com` 子域名 |
| MiniMax 开放平台 / API | `platform.minimax.io`、`platform.minimaxi.com`、`platform.minimax.cn`、`api.minimax.chat` | `minimax.io`、`minimaxi.com`、`minimax.cn`、`minimax.chat` | 国内外文档、控制台、API、Token Plan、MCP Server 与旧入口 |
| 一方文件与 CDN | `file.cdn.minimax.io`、`filecdn.minimax.chat`、`cdn.hailuo.ai`、`cdn.hailuoai.com`、`cdn.hailuoai.video` | 对应根域名 | 官方页面实际引用的图片、音频、视频和下载资源 |

MiniMax M3 / M2 系列、Hailuo/H3 视频模型、Speech、Music 等属于模型而不是独立域名产品；它们的介绍、体验和 API 已由公司主站、Audio/Hailuo 产品与开放平台根域覆盖，不需要为每个模型追加一条规则。

## 根域名清单

```text
minimax.io
minimaxi.com
minimax.cn
minimax.chat
hailuoai.com
hailuoai.video
hailuo.ai
talkie-ai.com
xingyeai.com
xaminim.com
```

## Shadowrocket / Surge

可直接引用：

```ini
RULE-SET,https://raw.githubusercontent.com/DDcat2025/ip-route-platform-checks/main/rules/shadowrocket/minimax.list,PROXY
```

或复制规则内容：

```ini
DOMAIN-SUFFIX,minimax.io
DOMAIN-SUFFIX,minimaxi.com
DOMAIN-SUFFIX,minimax.cn
DOMAIN-SUFFIX,minimax.chat
DOMAIN-SUFFIX,hailuoai.com
DOMAIN-SUFFIX,hailuoai.video
DOMAIN-SUFFIX,hailuo.ai
DOMAIN-SUFFIX,talkie-ai.com
DOMAIN-SUFFIX,xingyeai.com
DOMAIN-SUFFIX,xaminim.com
```

把最后的 `PROXY` 换成你配置中的实际策略组名称。

## Clash / Mihomo

`rules/clash/minimax.yaml` 是 `behavior: domain` 的 Rule Provider 内容。配置示例：

```yaml
rule-providers:
  minimax:
    type: http
    behavior: domain
    format: yaml
    path: ./ruleset/minimax.yaml
    url: https://raw.githubusercontent.com/DDcat2025/ip-route-platform-checks/main/rules/clash/minimax.yaml
    interval: 86400

rules:
  - RULE-SET,minimax,PROXY
```

## 有意排除的共享第三方域名

产品网页还会使用 Google / Apple 登录与应用商店、Cloudflare、AWS CloudFront、阿里云 OSS、微信/QQ、飞书、Notion、Discord、Facebook、TikTok、YouTube、统计及支付服务。这些域名并非 MiniMax 专用；将它们放入主规则会让大量无关应用一起走代理，因此不收录。

如果特定登录、付款或下载流程失败，应当在代理日志中抓取当次请求，再把确认必要的第三方主机加入个人补充规则，而不是把整个共享平台域名永久并入本清单。

## 维护与验证

重新生成规则：

```bash
./scripts/update-minimax-rules.sh
```

维护源位于 `sources/minimax-domains.txt`。生成器会去重、校验域名格式，并同步生成纯域名、Shadowrocket / Surge 和 Clash / Mihomo 三种格式。

## 主要公开依据

- MiniMax 国际官网产品矩阵：<https://www.minimax.io/>
- MiniMax 中国官网产品矩阵：<https://www.minimaxi.com/>
- MiniMax Agent：<https://agent.minimax.io/>
- MiniMax Design：<https://design.minimax.io/>
- 海螺 AI 国内：<https://hailuoai.com/>
- Hailuo AI 海外：<https://hailuoai.video/>
- MiniMax Audio / Music：<https://www.minimax.io/audio>
- Talkie：<https://www.talkie-ai.com/>
- 星野：<https://www.xingyeai.com/>
- MiniMax 开放平台：<https://platform.minimax.io/>
- MiniMax 2025 年报对产品组合的披露：<https://www.hkexnews.hk/listedco/listconews/sehk/2026/0422/2026042202118.pdf>

## 边界说明

- 本清单是静态分流规则，不等同于网络可用性保证。
- DNS 成功或首页 HTTP 200 不能证明登录、支付、上传、下载、SSE、WebSocket、长视频生成全部正常。
- MiniMax 可能随时上线新根域名。建议定期对官方入口和代理连接日志做差异检查，确认后再更新维护源。
