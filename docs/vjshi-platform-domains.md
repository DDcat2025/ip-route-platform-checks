# 光厂（VJshi）全平台直连规则

这组规则把光厂（VJshi）的第一方域名和平台专用服务域名统一交给 `DIRECT`。核心规则是 `DOMAIN-SUFFIX,vjshi.com`：它同时覆盖主站、站内 API，以及图片、视频、音乐、静态资源、开放平台等现有和未来的第一方子域，无需逐个追赶新增子域。

2026-09-15 的公开页面与运行时配置核验到的第一方服务包括 `www.vjshi.com`、`open.vjshi.com`、`restatic.vjshi.com`、`s1.vjshi.com`、`pic.vjshi.com`、`dimg.vjshi.com`、`mp4.vjshi.com`、`dmp4.vjshi.com`、`lmp4.vjshi.com`、`ma.vjshi.com`、`od.vjshi.com`、`pp.vjshi.com`、`spic.vjshi.com` 和 `svideo.vjshi.com`；它们都已被一条后缀规则覆盖。光厂[官方关于页](https://www.vjshi.com/about)明确主站及运营主体，[官方开放平台](https://www.vjshi.com/open/introduction)也使用同一站点体系。

## 覆盖范围

源清单位于 [`sources/vjshi-direct-domains.txt`](../sources/vjshi-direct-domains.txt)，包含三类规则：

1. `DOMAIN-SUFFIX,vjshi.com`：覆盖全部 VJshi 第一方子域。
2. `DOMAIN,vjshi.soboten.com`：覆盖官网链接的光厂专用客服入口，但不把整个 `soboten.com` 设为直连。
3. 光厂公开运行时配置所列的专用阿里云 OSS 上传、预览桶：只加入完整桶域名，不匹配共享的 `aliyuncs.com` 或区域 OSS 根域。

百度统计、Google Tag Manager、问卷、验证码、友情链接、支付通道及其他共享第三方服务不属于光厂专属域名，因此没有扩大为直连规则。这样既覆盖平台自己的业务链路，也不会顺带改变其他网站的路由。

## Shadowrocket

远程规则文件为 [`rules/shadowrocket/vjshi-direct.list`](../rules/shadowrocket/vjshi-direct.list)。在主配置中把策略明确指定为 `DIRECT`，并把这条 `RULE-SET` 放在宽泛代理规则和 `FINAL` 之前：

```ini
RULE-SET,https://raw.githubusercontent.com/DDcat2025/ip-route-platform-checks/main/rules/shadowrocket/vjshi-direct.list,DIRECT
```

远程 payload 本身不携带策略；真正决定直连的是主配置中 `RULE-SET` 行末的 `DIRECT`。如果客户端前面已有更高优先级的同域规则，仍需调整顺序。

## Mihomo / Clash.Meta

规则文件为 [`rules/mihomo/vjshi-direct.yaml`](../rules/mihomo/vjshi-direct.yaml)，使用 `classical` 行为：

```yaml
rule-providers:
  vjshi-direct:
    type: http
    behavior: classical
    url: https://raw.githubusercontent.com/DDcat2025/ip-route-platform-checks/main/rules/mihomo/vjshi-direct.yaml
    path: ./ruleset/vjshi-direct.yaml
    interval: 86400

rules:
  - RULE-SET,vjshi-direct,DIRECT
```

同样应把 `RULE-SET,vjshi-direct,DIRECT` 放在覆盖面更大的代理规则及 `MATCH` 之前。

## 纯域名清单

[`rules/domains/vjshi-direct.txt`](../rules/domains/vjshi-direct.txt)提供一行一个域名的版本，便于转换到 Surge、sing-box、AdGuard 或自建 DNS 规则。转换时应把第一行 `vjshi.com` 解释为后缀匹配，其余平台专用第三方域名解释为精确匹配。

## 生成与校验

所有产物都由同一源清单生成，避免不同客户端格式发生漂移：

```bash
python3 scripts/build-vjshi-rules.py
python3 scripts/check-vjshi-routes.py
```

校验覆盖三种格式的一致性、重复项、规则语法、第一方任意子域命中、平台专用第三方端点命中，以及共享阿里云 OSS、客服、统计域名不被误匹配。生成器应保持幂等；提交前还应运行 `git diff --check`。

## 边界说明

“全平台直连”指光厂第一方域名及公开配置中能明确归属于光厂的专用服务域名。平台未来若更换上传桶、客服厂商或增加新的第三方专用域名，需要更新源清单；临时灰度域名、App 内私有接口和共享第三方基础设施无法由静态清单永久穷尽。仓库校验只能证明规则文件本身正确，实际是否直连仍以客户端连接日志中的最终命中规则和出口为准。
