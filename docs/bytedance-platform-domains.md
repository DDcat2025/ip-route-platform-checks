# 字节跳动旗下平台域名与分流规则

首要入口：[即梦 AI — https://jimeng.jianying.com/ai-tool/home/](https://jimeng.jianying.com/ai-tool/home/)。该链接按要求固定在平台清单和生成规则的第一位，规则同时覆盖 `jianying.com`、`jimeng.com` 及即梦/剪映共用的静态资源域名。

这份清单面向实际分流，不把“所有”包装成无法验证的绝对承诺。它覆盖字节跳动公开确认的现行产品、可核验的品牌入口、登录/API/图片/视频/CDN 根域，以及一部分仍可能被客户端调用的历史域名；内部域名、临时灰度域名和共享第三方 CDN 会持续变化，不能仅靠静态清单永久覆盖。平台归属主要以字节跳动官网、官方服务中心和产品官网为依据，底层域名以 [v2fly/domain-list-community](https://github.com/v2fly/domain-list-community/tree/master/data) 的 MIT 许可数据为基础，并增加当前公开产品根域。

## 平台入口

| 顺序 | 类别 | 平台或服务 | 主要入口 | 规则覆盖的核心根域 |
| ---: | --- | --- | --- | --- |
| 1 | AI 创作 | 即梦 AI | https://jimeng.jianying.com/ai-tool/home/ | `jimeng.jianying.com`、`jianying.com`、`jimeng.com` |
| 2 | AI 助手 | 豆包 | https://www.doubao.com/ | `doubao.com`、`doubaocdn.com` |
| 3 | AI 开发 | 扣子 Coze | https://www.coze.cn/ | `coze.cn`、`coze.com`、`cozecdn.com`、`coze.site` |
| 4 | AI 编程 | TRAE 中国版 | https://www.trae.cn/ | `trae.cn`、`trae.com.cn`、`marscode.cn` |
| 5 | AI 编程 | TRAE 国际版 | https://www.trae.ai/ | `trae.ai`、`marscode.com` |
| 6 | AI 助手 | Dola / Cici | https://www.dola.com/ | `dola.com`、`cici.com`、`ciciai.com` |
| 7 | 视频创作 | 剪映 | https://www.jianying.com/ | `jianying.com`、`vlabimg.com`、`vlabstatic.com`、`vlabvod.com` |
| 8 | 视频创作 | CapCut / Dreamina | https://www.capcut.com/ | `capcut.com`、`capcut.cn`、`capcutcdn-us.com` |
| 9 | 内容平台 | 抖音 | https://www.douyin.com/ | `douyin.com`、`douyincdn.com`、`douyinpic.com`、`douyinvod.com` |
| 10 | 内容平台 | 抖音火山版 | https://www.huoshan.com/ | `huoshan.com`、`huoshancdn.com`、`huoshanvod.com` |
| 11 | 内容平台 | 今日头条 | https://www.toutiao.com/ | `toutiao.com`、`toutiaoapi.com`、`toutiaoimg.com`、`toutiaovod.com` |
| 12 | 视频平台 | 西瓜视频 | https://www.ixigua.com/ | `ixigua.com`、`ixiguavideo.com`、`bdxiguaimg.com`、`bdxiguavod.com` |
| 13 | 阅读平台 | 番茄小说 | https://changdunovel.com/ | `changdunovel.com`、`fanqienovel.com`、`fqnovel.com`、`novelfm.com` |
| 14 | 短剧平台 | 红果短剧 | App 服务入口，无独立官网列入 | `reading.snssdk.com` 及字节内容基础域名 |
| 15 | 音乐平台 | 汽水音乐 | https://www.qishui.com/ | `qishui.com`、`qishui.cn`、`qishuimusic.cn` |
| 16 | 内容社区 | 皮皮虾 | https://mp.pipix.com/ | `pipix.com`、`ppximg.com`、`ppxstatic.com`、`ppxvod.com` |
| 17 | 开发者社区 | 掘金 | https://juejin.cn/ | `juejin.cn`、`juejin.im`、`xitu.io` |
| 18 | 汽车平台 | 懂车帝 | https://www.dongchedi.com/ | `dongchedi.com`、`dcarapi.com`、`dcarimg.com`、`dcarvod.com` |
| 19 | 健康平台 | 小荷健康 | https://www.xiaohe.cn/ | `xiaohe.cn` 及字节共享基础域名 |
| 20 | 影像工具 | FaceU 激萌 | https://faceu.mobi/ | `faceu.com`、`faceu.mobi` |
| 21 | 影像工具 | 轻颜相机 | https://m.ulikecam.com/ | `ulikecam.com` |
| 22 | 海外内容 | TikTok / TikTok Shop | https://www.tiktok.com/ | `tiktok.com`、`tiktokcdn.com`、`tiktokv.com`、`tiktokrow-cdn.com` |
| 23 | 海外社区 | Lemon8 | https://www.lemon8-app.com/ | `lemon8-app.com` |
| 24 | 企业协作 | 飞书 | https://www.feishu.cn/ | `feishu.cn`、`feishu.net`、`feishucdn.com`、`feishuimg.com` |
| 25 | 企业协作 | Lark | https://www.larksuite.com/ | `larksuite.com`、`larksuitecdn.com`、`larkoffice.com` |
| 26 | 云与 AI | 火山引擎 | https://www.volcengine.com/ | `volcengine.com`、`volces.com`、`volccdn.com`、`volc-dns.com` |
| 27 | 海外云服务 | BytePlus | https://www.byteplus.com/ | `byteplus.com`、`bytepluscdn.com` 及 BytePlus API 域名 |
| 28 | 广告平台 | 巨量引擎 | https://www.oceanengine.com/ | `oceanengine.com` |
| 29 | 广告平台 | 穿山甲 / Pangle | https://www.pangleglobal.com/ | `pangleglobal.com`、`pangle.cn` 及 Pangolin SDK 域名 |
| 30 | XR 硬件 | PICO | https://www.picoxr.com/ | `picoxr.com`、`picovr.com`、`pico-interactive.com` |
| 31 | 游戏 | MOONTON / Mobile Legends | https://www.mobilelegends.com/ | `mobilelegends.com`、`moonton.com` |
| 32 | 音乐发行 | SoundOn | https://www.soundon.global/ | `soundon.global` |
| 33 | 教育 AI | Gauth | https://www.gauthmath.com/ | `gauthmath.com` |
| 34 | 海外影像 | Hypic | https://hypic.com/ | `hypic.com` |

平台表不单独罗列抖音电商、TikTok Shop、飞书开放平台等同一根域下的子产品，因为 `DOMAIN-SUFFIX` 已经覆盖其子域。已停止或并入其他产品的 Musical.ly、Helo、内涵段子等不作为“现行平台入口”，但规则快照保留部分旧域名，以避免旧客户端、跳转和登录链路漏匹配。

## 规则使用与维护

Shadowrocket 远程规则位于 [`rules/shadowrocket/bytedance.list`](../rules/shadowrocket/bytedance.list)，它是无策略的 rule-set payload，使用者需要在主配置中指定策略组。若希望全部字节流量经过某个代理节点，把 `ByteDance` 替换为自己的代理策略组；若国内产品需要中国大陆出口，也应指向对应的回国线路，而不是盲目使用海外 `PROXY`。

```ini
RULE-SET,https://raw.githubusercontent.com/DDcat2025/ip-route-platform-checks/main/rules/shadowrocket/bytedance.list,ByteDance
```

纯域名文件位于 [`rules/domains/bytedance.txt`](../rules/domains/bytedance.txt)，适合转换成 Clash、Surge、sing-box、AdGuard 或自建 DNS 规则。运行 `./scripts/update-bytedance-rules.sh` 会从上游 MIT 数据重新生成两个快照，再合并 [`sources/bytedance-extra-domains.txt`](../sources/bytedance-extra-domains.txt) 中人工核验的新产品根域；更新后仍应检查 diff，不能自动把新增域名视为可信归属。

来源包括[字节跳动中国区产品页](https://www.bytedance.com/zh/products/)、[字节跳动全球官网](https://www.bytedance.com/en/)、[字节跳动服务中心](https://kefu.bytedance.com/)及各产品官网。规则数据参考 [v2fly/domain-list-community 的 ByteDance 数据](https://github.com/v2fly/domain-list-community/blob/master/data/bytedance)，其项目采用 MIT License，完整许可声明见 [`THIRD_PARTY_NOTICES.md`](../THIRD_PARTY_NOTICES.md)；第三方共享 CDN、App Store、支付通道和外部统计服务不作为字节专属根域加入，避免扩大匹配范围。
