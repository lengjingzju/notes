# SIP 协议族 RFC 精译（22 篇）

- **日期**：2026-12-09
- **链接**：https://github.com/lengjingzju/notes
- **说明**：本文由阿里千问4.0和腾讯混元4.0联合翻译校验，版权依据原始英文文档说明而定。

> 本合订本收录 22 篇围绕 SIP（Session Initiation Protocol，会话初始协议）的 IETF RFC，以 RFC 3261 为核心规范，其余 21 篇为其在事件通知、消息体处理、NAT/连接管理、URI 与安全认证、头部字段及事务处理等方面的扩展或修订。

---

## 目录

[TOC]

## 编校说明

1. 章节结构：每篇 RFC 的技术性一级章节编号与标题均予保留，标题采用「中文译名（English Original）」形式。二级及以下小节按内容合并精译，内容并入所属一级章节，不另设标题。行政性章节按本说明第 3 条处理。
2. 规范性条款全译：`MUST / MUST NOT / SHOULD / SHOULD NOT / MAY / OPTIONAL` 等 RFC 2119 规范性用语一律完整译出，不作省略或概括，译法统一为「必须 / 不得 / 应当 / 不应 / 可以 / 可选」。
3. 不保留的内容：原文的分页页眉页脚、`Status of this Memo`、`Copyright Notice`、`Full Copyright Statement`、`Table of Contents`、`References`、`Acknowledgments`、`Authors' Addresses` 等行政性章节与套语一律不保留；IAB/IESG 版权声明不再转述。
4. 原样保留：ABNF（Augmented Backus-Naur Form）语法规则、SIP 报文示例、URI 样例、错误码表、参数名与头部字段名一律保留英文原样，不作翻译。
5. 术语处理：协议方法名（INVITE、ACK、BYE…）、头部字段名（Via、To、From…）、状态概念（dialog、transaction、binding…）、URI 与参数名保留英文原词，首次出现时给出中英对照，并在文末附统一术语表。
6. 图示：原文的示例性 ASCII 图原样保留，仅翻译图题与正文说明；排版性表格可改写为 Markdown 表格。

## 文档总表（22 篇）

| # | RFC | 中文标题 | 英文标题 | 类别 | 发布 | 与 RFC 3261 的关系 | 官方链接 |
|---|-----|---------|---------|------|------|------------------|---------|
| 1 | 3261 | 会话初始协议 | SIP: Session Initiation Protocol | 标准轨 | 2002-06 | 核心规范（废弃 2543） | [info](https://www.rfc-editor.org/info/rfc3261/) |
| 2 | 3265 | SIP 专用事件通知 | SIP-Specific Event Notification | 标准轨 | 2002-06 | 扩展（更新 2543） | [info](https://www.rfc-editor.org/info/rfc3265/) |
| 3 | 3853 | SIP 对 S/MIME AES 的要求 | S/MIME AES Requirement for SIP | 标准轨 | 2004-07 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc3853/) |
| 4 | 4320 | 解决 SIP non-INVITE 事务的已知问题 | Actions Addressing Identified Issues with SIP's Non-INVITE Transaction | 标准轨 | 2006-01 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc4320/) |
| 5 | 4916 | SIP 中的已连接身份 | Connected Identity in SIP | 标准轨 | 2007-06 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc4916/) |
| 6 | 5393 | SIP 分叉代理放大漏洞的处置 | Addressing an Amplification Vulnerability in SIP Forking Proxies | 标准轨 | 2008-12 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc5393/) |
| 7 | 5621 | SIP 中的消息体处理 | Message Body Handling in SIP | 标准轨 | 2009-09 | 更新 3204/3261/3459 | [info](https://www.rfc-editor.org/info/rfc5621/) |
| 8 | 5626 | SIP 中客户端发起连接的管理 | Managing Client-Initiated Connections in SIP | 标准轨 | 2009-10 | 更新 3261/3327 | [info](https://www.rfc-editor.org/info/rfc5626/) |
| 9 | 5630 | SIP 中 SIPS URI 方案的使用 | The Use of the SIPS URI Scheme in SIP | 标准轨 | 2009-10 | 更新 3261/3608 | [info](https://www.rfc-editor.org/info/rfc5630/) |
| 10 | 5922 | SIP 中的域证书 | Domain Certificates in SIP | 标准轨 | 2010-06 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc5922/) |
| 11 | 5954 | RFC 3261 中 IPv6 ABNF 与 URI 比较的必要更正 | Essential Correction for IPv6 ABNF and URI Comparison in RFC 3261 | 标准轨 | 2010-08 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc5954/) |
| 12 | 6026 | 对 INVITE 的 2xx 响应的正确事务处理 | Correct Transaction Handling for 2xx Responses to SIP INVITE Requests | 标准轨 | 2010-09 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc6026/) |
| 13 | 6141 | SIP 中 re-INVITE 与目标刷新请求的处理 | Re-INVITE and Target-Refresh Request Handling in SIP | 标准轨 | 2011-03 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc6141/) |
| 14 | 6665 | SIP 专用事件通知（修订版） | SIP-Specific Event Notification | 标准轨 | 2012-07 | 更新 3261/4660，废弃 3265 | [info](https://www.rfc-editor.org/info/rfc6665/) |
| 15 | 6878 | SIP "Priority" 头部字段的 IANA 注册表 | IANA Registry for the SIP "Priority" Header Field | 标准轨 | 2013-03 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc6878/) |
| 16 | 7462 | SIP Alert-Info 头部字段的 URN | URNs for the Alert-Info Header Field of SIP | 标准轨 | 2015-03 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc7462/) |
| 17 | 7463 | SIP AOR 的共享外观 | Shared Appearances of a SIP Address of Record (AOR) | 标准轨 | 2015-03 | 更新 3261/4235 | [info](https://www.rfc-editor.org/info/rfc7463/) |
| 18 | 8217 | 何时在 SIP 消息中使用 name-addr 产生式 | Clarifications for When to Use the name-addr Production in SIP Messages | 标准轨 | 2017-08 | 更新 3261 等 9 篇 | [info](https://www.rfc-editor.org/info/rfc8217/) |
| 19 | 8591 | 基于 SIP 的 S/MIME 消息通信 | SIP-Based Messaging with S/MIME | 标准轨 | 2019-04 | 更新 3261/3428/4975 | [info](https://www.rfc-editor.org/info/rfc8591/) |
| 20 | 8760 | SIP 摘要访问认证方案 | The SIP Digest Access Authentication Scheme | 标准轨 | 2020-03 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc8760/) |
| 21 | 8898 | SIP 的第三方令牌认证与授权 | Third-Party Token-Based Authentication and Authorization for SIP | 标准轨 | 2020-09 | 更新 3261 | [info](https://www.rfc-editor.org/info/rfc8898/) |
| 22 | 8996 | 弃用 TLS 1.0 与 TLS 1.1 | Deprecating TLS 1.0 and TLS 1.1 | BCP 195 | 2021-03 | 更新 3261 等共 84 篇 | [info](https://www.rfc-editor.org/info/rfc8996/) |

## 规范性用语对照（RFC 2119 / BCP 14）

| 英文 | 中文 | 强度 |
|------|------|------|
| MUST / REQUIRED / SHALL | 必须 / 要求 | 绝对要求 |
| MUST NOT / SHALL NOT | 不得 / 禁止 | 绝对禁止 |
| SHOULD / RECOMMENDED | 应当 / 建议 | 强烈建议，存在合理例外 |
| SHOULD NOT / NOT RECOMMENDED | 不应 / 不建议 | 通常应当避免 |
| MAY / OPTIONAL | 可以 / 可选 | 完全允许，不强制 |

---

# 第一篇 RFC 3261 — SIP：会话初始协议

> SIP: Session Initiation Protocol
> 作者：J. Rosenberg（dynamicsoft）、H. Schulzrinne（Columbia U.）、G. Camarillo（Ericsson）、A. Johnston（WorldCom）、J. Peterson（Neustar）、R. Sparks（dynamicsoft）、M. Handley（ICIR）、E. Schooler（AT&T）
> 类别：Standards Track（标准轨） ｜ 发布时间：2002 年 6 月 ｜ 废弃（Obsoletes）：RFC 2543 ｜ 篇幅：269 页
> 官方链接：<https://www.rfc-editor.org/info/rfc3261/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc3261.txt>

## 摘要（Abstract）

本文档描述会话初始协议（Session Initiation Protocol，SIP），它是一个应用层控制（信令）协议，用于创建、修改和终止与一个或多个参与方之间的会话。这些会话包括互联网电话呼叫、多媒体分发和多媒体会议。

用于创建会话的 SIP 邀请（invitation）携带会话描述（session description），使各参与方能够就一组兼容的媒体类型达成一致。SIP 使用一类称为代理服务器（proxy server）的元素，帮助把请求路由到用户的当前位置、对用户进行认证与授权以便使用各类业务、实现提供商的呼叫路由策略，并向用户提供各类特性。SIP 还提供注册（registration）功能，允许用户上传其当前位置供代理服务器使用。SIP 运行在多种不同的传输协议之上。

## 1 引言（Introduction）

互联网上有大量应用需要创建和管理会话（session），此处会话被定义为参与者集合之间的数据交换。这些应用的实现因参与者的行为习惯而变得复杂：用户可能在不同的端点之间移动，可能拥有多个可被寻址的名称，并且可能使用多种不同的媒体进行通信——有时还是同时使用。已经有许多协议被撰写出来，用于承载各种形式的实时多媒体会话数据，例如语音、视频或文本消息。SIP 与这些协议协同工作：它使互联网端点（称为用户代理，user agent）能够发现彼此，并就它们希望共享的会话的特征描述达成一致。

为了定位潜在的会话参与方以及实现其他功能，SIP 支持构建一种网络主机基础设施（称为代理服务器），用户代理可以向其发送注册、会话邀请及其他请求。SIP 是一个灵活、通用的工具，用于创建、修改和终止会话；它独立于底层传输协议工作，也不依赖于所建立会话的类型。

## 2 SIP 功能总览（Overview of SIP Functionality）

SIP 是一个应用层控制协议，能够建立、修改和终止多媒体会话（会议），例如互联网电话呼叫。SIP 还可以邀请参与方加入已经存在的会话，例如组播会议。可以向已有会话添加（或移除）媒体。SIP 透明地支持名称映射与重定向服务，从而支持个人移动性（personal mobility）[27]——无论处于何种网络位置，用户都可以维持唯一的外部可见标识。

SIP 支持多媒体通信建立与终止的五个方面：

- 用户位置（User location）：确定用于通信的端系统；
- 用户可用性（User availability）：确定被叫方参与通信的意愿；
- 用户能力（User capabilities）：确定所使用的媒体及媒体参数；
- 会话建立（Session setup）：即「振铃」，在被叫方与主叫方两侧建立会话参数；
- 会话管理（Session management）：包括会话的转移与终止、修改会话参数以及调用业务。

SIP 不是一个纵向集成的通信系统。更准确地说，SIP 是可以与其他 IETF 协议组合使用、共同构建完整多媒体架构的一个组件。典型的此类架构会包含：用于传输实时数据并提供 QoS 反馈的实时传输协议 RTP（RFC 1889 [28]）、用于控制流媒体投递的实时流协议 RTSP（RFC 2326 [29]）、用于控制至公共交换电话网 PSTN 网关的媒体网关控制协议 MEGACO（RFC 3015 [30]），以及用于描述多媒体会话的会话描述协议 SDP（RFC 2327 [1]）。因此，若要向用户提供完整业务，SIP 宜与其他协议结合使用。不过，SIP 的基本功能与运作并不依赖于上述任何协议。

SIP 不提供业务（service）。SIP 提供的是可用于实现不同业务的原语（primitive）。举例而言，SIP 能够定位一个用户并把一个不透明对象投递到他当前的位置。如果用这一原语投递一份以 SDP 书写的会话描述，端点就可以就会话参数达成一致；如果用同一个原语同时投递主叫方的照片和会话描述，那么「主叫号码显示（caller ID）」业务就可以很容易地实现。如该例所示，单个原语通常被用来提供若干种不同的业务。

SIP 不提供会议控制服务（如话音权控制 floor control 或表决 voting），也不规定会议如何管理。SIP 可以用来发起一个使用某种其他会议控制协议的会话。由于 SIP 消息与其所建立的会话可能经过完全不同的网络，因此 SIP 不能、也不提供任何形式的网络资源预留能力。

SIP 所提供业务的性质使安全尤为重要。为此 SIP 提供了一整套安全服务，包括拒绝服务防护、认证（用户到用户、代理到用户两种方向）、完整性保护，以及加密与隐私服务。

SIP 同时支持 IPv4 与 IPv6。

## 3 术语（Terminology）

本文档中的关键词 `MUST`、`MUST NOT`、`REQUIRED`、`SHALL`、`SHALL NOT`、`SHOULD`、`SHOULD NOT`、`RECOMMENDED`、`NOT RECOMMENDED`、`MAY` 和 `OPTIONAL` 应按 BCP 14、RFC 2119 [2] 中的描述来解释，用于标示合规 SIP 实现的需求等级。

## 4 操作概览（Overview of Operation）

本节用简单示例介绍 SIP 的基本操作。本节属于教程性质，不包含任何规范性陈述。

第一个示例展示 SIP 的基本功能：定位一个端点、发出通信意愿的信令、协商会话参数以建立会话，以及在会话建立之后拆除会话。

图 1 展示了两个用户 Alice 与 Bob 之间一次典型 SIP 消息交换（每条消息用字母 "F" 加数字标注，便于正文引用）。本例中，Alice 在 PC 上使用一个 SIP 应用（称为软电话，softphone），通过互联网呼叫 Bob 的 SIP 电话。图中还给出了代表 Alice 与 Bob 促成会话建立的两台 SIP 代理服务器。这种典型布局常被称为「SIP 梯形（SIP trapezoid）」，正如图中虚线构成的几何形状所示。

```
                     atlanta.com  . . . biloxi.com
                 .      proxy              proxy     .
               .                                       .
       Alice's  . . . . . . . . . . . . . . . . . . . .  Bob's
      softphone                                        SIP Phone
         |                |                |                |
         |    INVITE F1   |                |                |
         |--------------->|    INVITE F2   |                |
         |  100 Trying F3 |--------------->|    INVITE F4   |
         |<---------------|  100 Trying F5 |--------------->|
         |                |<-------------- | 180 Ringing F6 |
         |                | 180 Ringing F7 |<---------------|
         | 180 Ringing F8 |<---------------|     200 OK F9  |
         |<---------------|    200 OK F10  |<---------------|
         |    200 OK F11  |<---------------|                |
         |<---------------|                |                |
         |                       ACK F12                    |
         |------------------------------------------------->|
         |                   Media Session                  |
         |<================================================>|
         |                       BYE F13                    |
         |<-------------------------------------------------|
         |                     200 OK F14                   |
         |------------------------------------------------->|
         |                                                  |
```

**图 1：带 SIP 梯形的 SIP 会话建立示例**

Alice 使用 Bob 的 SIP 身份「呼叫」Bob。SIP 身份是一类统一资源标识符（Uniform Resource Identifier，URI），称为 SIP URI，其定义见第 19.1 节。它的形式与电子邮件地址类似，通常包含用户名和主机名。本例中它是 `sip:bob@biloxi.com`，其中 biloxi.com 是 Bob 的 SIP 服务提供商的域。Alice 的 SIP URI 为 `sip:alice@atlanta.com`。Alice 可能是手工输入了 Bob 的 URI，也可能是点击了一个超链接或地址簿中的条目。SIP 还提供一个安全 URI，称为 SIPS URI，例如 `sips:bob@biloxi.com`。对 SIPS URI 发起的呼叫保证：从主叫方到被叫方所在域之间，所有 SIP 消息都使用安全的加密传输（即 TLS）承载。此后请求会以安全方式发送给被叫方，但所采用的安全机制取决于被叫方所在域的策略。

SIP 基于一种类 HTTP 的请求/响应事务模型。每个事务由一个请求（调用服务器上的某个特定方法 method 或功能）以及至少一个响应组成。本例中，事务从 Alice 的软电话向 Bob 的 SIP URI 发送一个 INVITE 请求开始。INVITE 是 SIP 方法的一个例子，它指明请求者（Alice）希望服务器（Bob）执行的动作。INVITE 请求包含若干头部字段（header field）。头部字段是提供消息附加信息的具名属性。INVITE 中出现的头部字段包括：本次呼叫的唯一标识、目的地址、Alice 的地址，以及关于 Alice 希望与 Bob 建立的会话类型的信息。INVITE（图 1 中的消息 F1）看起来如下：

```
INVITE sip:bob@biloxi.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.com>
Content-Type: application/sdp
Content-Length: 142

(Alice's SDP not shown)
```

文本编码消息的第一行包含方法名（INVITE），后续各行是头部字段列表。本例只包含最小必需集合。各头部字段简述如下：

- Via：包含 Alice 期望接收本请求响应所使用的地址（pc33.atlanta.com），还包含一个标识本事务的 `branch` 参数。
- To：包含一个显示名（Bob）以及请求最初指向的 SIP 或 SIPS URI（`sip:bob@biloxi.com`）。显示名的描述见 RFC 2822 [3]。
- From：同样包含显示名（Alice）和指示请求发起者的 SIP 或 SIPS URI（`sip:alice@atlanta.com`）。该头部字段还带有一个 `tag` 参数，其值是软电话附加到 URI 上的随机字符串（1928301774），用于标识。
- Call-ID：包含本次呼叫的全局唯一标识，由随机字符串与软电话的主机名或 IP 地址组合生成。To 的 tag、From 的 tag 与 Call-ID 三者共同完整定义了 Alice 与 Bob 之间点对点的 SIP 关系，称为对话（dialog）。
- CSeq（Command Sequence，命令序列）：包含一个整数和一个方法名。CSeq 编号在对话内每发起一个新请求时递增，是传统的序列号。
- Contact：包含一个给出可直接联系到 Alice 的路径的 SIP 或 SIPS URI，通常由全限定域名（FQDN）上的用户名构成。虽然更倾向于使用 FQDN，但许多端系统没有注册的域名，因此也允许使用 IP 地址。Via 头部字段告诉其他元素把响应发往何处，而 Contact 头部字段告诉其他元素把后续请求发往何处。
- Max-Forwards：用于限制请求在到达目的地途中可以经过的跳数，其值是一个整数，每一跳减一。
- Content-Type：包含对消息体的描述（未示出）。
- Content-Length：包含消息体的八位组（字节）计数。

SIP 头部字段的完整集合定义于第 20 章。

会话的细节（例如媒体类型、编解码器或采样率）并不由 SIP 描述。相反，SIP 消息的消息体中包含会话描述，该描述以某种其他协议格式编码。SDP（RFC 2327 [1]）就是这样的格式之一。这条 SDP 消息（示例中未示出）由 SIP 消息承载，其关系类似于电子邮件承载文档附件，或 HTTP 消息承载网页。

由于软电话不知道 Bob 的位置也不知道 biloxi.com 域的 SIP 服务器，软电话把 INVITE 发给服务于 Alice 所在域 atlanta.com 的 SIP 服务器。atlanta.com SIP 服务器的地址可以在 Alice 的软电话中预先配置，例如也可以通过 DHCP 发现。

atlanta.com 的 SIP 服务器是一种称为代理服务器的 SIP 服务器。代理服务器接收 SIP 请求并代表请求者转发它们。本例中，代理服务器收到 INVITE 请求，并向 Alice 的软电话回送一个 100（Trying）响应。100（Trying）表示 INVITE 已被收到，且代理正在代表她把它路由到目的地。SIP 的响应使用三位数字码加一个描述性短语。该响应携带与 INVITE 相同的 To、From、Call-ID、CSeq 以及 Via 中的 branch 参数，使 Alice 的软电话能把该响应与已发出的 INVITE 关联起来。

atlanta.com 代理服务器定位 biloxi.com 的代理服务器，可能是通过执行某种特定类型的 DNS（域名服务）查询来找到服务于 biloxi.com 域的 SIP 服务器，该方法在 [4] 中描述。据此它取得 biloxi.com 代理服务器的 IP 地址，并把 INVITE 请求转发（代理）过去。在转发之前，atlanta.com 代理服务器会追加一个包含自身地址的 Via 头部字段值（INVITE 的第一个 Via 中已包含 Alice 的地址）。biloxi.com 代理服务器收到 INVITE，向 atlanta.com 代理服务器回送 100（Trying），表示自己已收到 INVITE 且正在处理请求。代理服务器接着查询一个通称位置服务（location service）的数据库，其中存有 Bob 当前的 IP 地址（下一节将说明该数据库如何被填充）。biloxi.com 代理服务器再向 INVITE 追加一个带有自身地址的 Via 头部字段值，并把 INVITE 代理到 Bob 的 SIP 电话。

Bob 的 SIP 电话收到 INVITE，并向 Bob 提示有来自 Alice 的来电，以便 Bob 决定是否接听——也就是 Bob 的电话振铃。Bob 的 SIP 电话用一个 180（Ringing）响应表示这一点，该响应沿反方向经两台代理路由回去。每台代理使用 Via 头部字段决定把响应发往何处，并从栈顶移除自身地址。因此，尽管初始 INVITE 的路由需要 DNS 查询和位置服务查询，180（Ringing）响应却无需查询、也无需代理保存任何状态即可返回主叫方。这还带来一个理想的性质：凡是看到该 INVITE 的代理，也会看到该 INVITE 的所有响应。

Alice 的软电话收到 180（Ringing）后，把该信息传递给 Alice，例如通过回铃音或在 Alice 的屏幕上显示一条消息。

本例中 Bob 决定接听。他摘机时，其 SIP 电话发送一个 200（OK）响应表示呼叫已被应答。200（OK）包含一个消息体，其中是 Bob 愿意与 Alice 建立的会话类型的 SDP 媒体描述。于是形成一次 SDP 消息的两阶段交换：Alice 发给 Bob 一份，Bob 回给 Alice 一份。这种两阶段交换提供基本协商能力，基于 SDP 交换的简单 offer/answer（要约/应答）模型。如果 Bob 不愿接听或正忙，则会发送错误响应而非 200（OK），结果是不会建立任何媒体会话。SIP 响应码的完整清单见第 21 章。Bob 发出 200（OK）（图 1 中的消息 F9）时，其内容形如：

```
SIP/2.0 200 OK
Via: SIP/2.0/UDP server10.biloxi.com
     ;branch=z9hG4bKnashds8;received=192.0.2.3
Via: SIP/2.0/UDP bigbox3.site3.atlanta.com
     ;branch=z9hG4bK77ef4c2312983.1;received=192.0.2.2
Via: SIP/2.0/UDP pc33.atlanta.com
     ;branch=z9hG4bK776asdhds ;received=192.0.2.1
To: Bob <sip:bob@biloxi.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 131

(Bob's SDP not shown)
```

响应的第一行包含响应码（200）与原因短语（reason phrase，OK），其余各行是头部字段。Via、To、From、Call-ID 和 CSeq 头部字段从 INVITE 请求复制而来（共有三个 Via 头部字段值——Alice 的 SIP 电话加一个，atlanta.com 代理加一个，biloxi.com 代理加一个）。Bob 的 SIP 电话在 To 头部字段中加入了 tag 参数。双方端点都会把该 tag 纳入对话，且本次呼叫后续所有请求和响应都会携带它。Contact 头部字段包含可以直接联系到 Bob 的 SIP 电话的 URI。Content-Type 与 Content-Length 指向（未示出的、）含 Bob 的 SDP 媒体信息的消息体。

除了本例所示的 DNS 与位置服务查询，代理服务器还能做出灵活的「路由决策」来决定把请求发往何处。例如，如果 Bob 的 SIP 电话返回 486（Busy Here），biloxi.com 代理服务器可以把 INVITE 代理到 Bob 的语音信箱服务器。代理服务器还可以同时向多个位置发送 INVITE，这种并行搜索称为分叉（forking）。在这种情况下，200（OK）经两台代理路由回来，被 Alice 的软电话收到，软电话随即停止回铃音并指示呼叫已被应答。最后，Alice 的软电话向 Bob 的 SIP 电话发送确认消息 ACK，以确认收到最终响应（200（OK））。本例中 ACK 直接从 Alice 的软电话发往 Bob 的 SIP 电话，绕过两台代理。之所以如此，是因为端点已经通过 INVITE/200（OK）交换从 Contact 头部字段中得知了对方的地址——而这在最初发送 INVITE 时是未知的。两台代理所做的查询已不再需要，于是代理退出呼叫流程。至此完成用于建立 SIP 会话的 INVITE/200/ACK 三次握手，会话建立的完整细节见第 13 章。

Alice 与 Bob 的媒体会话由此开始，双方按 SDP 交换中商定的格式发送媒体包。一般而言，端到端的媒体包路径与 SIP 信令消息路径不同。

会话期间，Alice 或 Bob 都可能想改变媒体会话的特征。这通过发送一个携带新媒体描述的 re-INVITE 实现。该 re-INVITE 引用已存在的对话，从而让对端知道这是要修改现有会话而非建立新会话。对方发送 200（OK）接受变更，请求者再以 ACK 响应这个 200（OK）。若对方不接受变更，它会发送诸如 488（Not Acceptable Here）的错误响应，该响应同样会收到一个 ACK。不过 re-INVITE 失败并不会导致既有呼叫失败——会话继续沿用先前协商好的特征。会话修改的完整细节见第 14 章。

呼叫结束时，Bob 先挂机并产生一个 BYE 消息。该 BYE 直接路由到 Alice 的软电话，同样绕过代理。Alice 用 200（OK）响应确认收到 BYE，这会终止会话以及 BYE 事务。此处不发送 ACK——ACK 只用于响应「对 INVITE 请求的响应」。对 INVITE 作此特殊处理的原因将在后文讨论，与 SIP 的可靠机制、电话振铃到被接听可能经历的长时间、以及分叉有关。正因如此，SIP 中的请求处理常被划分为 INVITE 类与 non-INVITE 类（后者指除 INVITE 外的所有方法）。会话终止的完整细节见第 15 章。

第 24.2 节完整地描述了图 1 中所示的消息。

某些情况下，让处于 SIP 信令路径上的代理在整个会话期间看到端点之间的所有消息是有用的。例如，如果 biloxi.com 代理服务器希望在初始 INVITE 之后仍留在 SIP 消息路径中，它会在 INVITE 中加入一个名为 Record-Route 的必需路由头部字段，其值是一个可解析到该代理主机名或 IP 地址的 URI。该信息会同时被 Bob 的 SIP 电话和（由于 Record-Route 会在 200（OK）中被回传）Alice 的软电话收到，并在对话存续期内保存。此后 biloxi.com 代理服务器就会收到并代理 ACK、BYE 以及 BYE 的 200（OK）。每台代理都可以独立决定是否接收后续消息，而这些消息会经过所有选择接收它的代理。该能力常被提供呼叫中段特性（mid-call features）的代理使用。

注册（Registration）是 SIP 中另一个常见操作。注册是 biloxi.com 服务器得知 Bob 当前位置的一种方式。初始化时以及周期性间隔，Bob 的 SIP 电话会向 biloxi.com 域中一台称为 SIP 注册器（registrar）的服务器发送 REGISTER 消息。REGISTER 消息把 Bob 的 SIP 或 SIPS URI（`sip:bob@biloxi.com`）与他当前登录所在的主机关联起来（该主机以 Contact 头部字段中的 SIP 或 SIPS URI 表示）。注册器把这一关联（也称为绑定，binding）写入称为位置服务的数据库中，供 biloxi.com 域的代理使用。通常，某个域的注册器与该域的代理部署在同一处。一个重要的概念是：SIP 服务器类型之间的区分是逻辑的而非物理的。

Bob 并不限于只从单一设备注册。例如他家里的 SIP 电话和办公室的 SIP 电话都可以发送注册。这些信息一起存放在位置服务中，使代理能够执行各种类型的搜索来定位 Bob。类似地，同一台设备上也可以同时注册多个用户。

位置服务只是一个抽象概念。它通常包含这样的信息：代理输入一个 URI，得到零个或多个 URI 的集合，据此知道把请求发往何处。注册是创建这些信息的一种方式，但不是唯一方式。管理员可以按自己的意愿配置任意映射函数。

最后需要强调的是：在 SIP 中，注册用于路由进入的 SIP 请求，对授权出去的请求没有任何作用。授权与认证在 SIP 中要么按请求逐个通过 challenge/response（挑战/响应）机制处理，要么采用底层协议方案，如第 26 章所述。本注册示例完整的 SIP 消息细节见第 24.1 节。

SIP 中的其他操作——例如用 OPTIONS 查询 SIP 服务器或客户端的能力，或用 CANCEL 取消一个挂起的请求——将在后续章节引入。

## 5 协议结构（Structure of the Protocol）

SIP 被组织成分层协议，即其行为由一组相当独立的处理阶段来描述，阶段之间只是松耦合。把协议行为描述为若干层是出于陈述的便利，使得跨元素的公共功能可以在一个章节里描述。这种分层不规定任何实现方式。当我们说某个元素「包含」某一层时，意思是它符合该层定义的一组规则。

并非协议规定的每种元素都包含每一层。而且 SIP 规定的元素是逻辑元素，不是物理元素。一个物理实现可以选择充当不同的逻辑元素，甚至可以按事务逐个决定。

SIP 的最低层是语法与编码层。其编码用扩展的 Backus-Naur Form（BNF）文法描述。完整 BNF 见第 25 章，SIP 消息结构概览见第 7 章。

第二层是传输层（transport layer）。它定义客户端如何在网络上发送请求、接收响应，服务器如何接收请求、发送响应。所有 SIP 元素都包含传输层。传输层描述于第 18 章。

第三层是事务层（transaction layer）。事务是 SIP 的基本构件。一个事务是指：由客户端事务（client transaction，借助传输层）发送给服务器事务（server transaction）的一个请求，加上服务器事务就该请求回送给客户端的所有响应。事务层处理应用层的重传、响应与请求的匹配以及应用层超时。用户代理客户端（UAC）完成的任何任务都是通过一系列事务进行的，相关讨论见第 17 章。用户代理包含事务层，有状态代理亦然；无状态代理不包含事务层。事务层有客户端组件（称客户端事务）与服务器组件（称服务器事务），二者各由一个有限状态机表示，为处理某个特定请求而构造。

事务层之上的一层称为事务用户（Transaction User，TU）。除无状态代理之外的每种 SIP 实体都是事务用户。当 TU 希望发送请求时，它创建一个客户端事务实例，把请求连同目的 IP 地址、端口和所使用的传输一并交给它。创建了客户端事务的 TU 也可以取消它。当客户端取消一个事务时，它要求服务器停止进一步处理、回退到事务发起前的状态，并就该事务生成一个特定的错误响应。这是通过 CANCEL 请求完成的：CANCEL 自身构成一个事务，但引用被取消的那个事务（第 9 章）。

SIP 元素——即用户代理客户端与服务器、无状态与有状态代理、注册器——各自包含一个使其彼此区分的核心（core）。除无状态代理外，各种核心都是事务用户。虽然 UAC 与 UAS 核心的行为依赖于方法，但存在一组对所有方法通用的规则（第 8 章）。对 UAC 而言，这些规则管的是请求的构造；对 UAS 而言，管的是请求的处理与响应的生成。由于注册在 SIP 中作用重大，处理 REGISTER 的 UAS 被赋予专门名称「注册器」。第 10 章描述针对 REGISTER 方法的 UAC 与 UAS 核心行为；第 11 章描述针对 OPTIONS 方法（用于确定 UA 能力）的 UAC 与 UAS 核心行为。

某些其他请求是在对话之内发送的。对话是两个用户代理之间持续一段时间的点对点 SIP 关系，它便于消息排序以及用户代理之间请求的正确路由。本规范中建立对话的唯一方式是 INVITE 方法。当 UAC 发送处于对话上下文中的请求时，既要遵循第 8 章讨论的 UAC 通用规则，也要遵循对话中段请求的规则。第 12 章讨论对话，给出其构造与维护过程，以及对话内请求的构造方法。

SIP 中最重要的是 INVITE 方法，用于在参与方之间建立会话。会话是为通信目的而聚集的参与者集合及其间的媒体流。第 13 章讨论会话如何被发起并产生一个或多个 SIP 对话；第 14 章讨论如何在对话内使用 INVITE 请求来修改该会话的特征；第 15 章讨论会话如何被终止。

第 8、10、11、12、13、14、15 章的程序完全涉及 UA 核心（第 9 章描述取消，它同时适用于 UA 核心与代理核心）。第 16 章讨论代理元素，它帮助用户代理之间的消息路由。

## 6 定义（Definitions）

下列术语对 SIP 具有特殊意义。

- 记录地址（Address-of-Record，AOR）：AOR 是一个 SIP 或 SIPS URI，指向一个拥有位置服务的域；该位置服务能把此 URI 映射到用户可能可达的另一个 URI。位置服务通常通过注册填充。AOR 常被视作用户的「公共地址」。
- 背对背用户代理（Back-to-Back User Agent，B2BUA）：一种逻辑实体，它接收请求并按用户代理服务器（UAS）的方式处理；为决定如何应答该请求，它又充当用户代理客户端（UAC）并生成请求。与代理服务器不同，B2BUA 维护对话状态，且必须参与其所建立对话上发送的全部请求。由于它是 UAC 与 UAS 的串联，无须为其行为给出显式定义。
- 呼叫（Call）：一个非正式术语，指对等体之间的某种通信，通常是为了进行多媒体交谈而建立。
- 呼叫分支（Call Leg）：dialog 的另一个名称 [31]；本规范不再使用该术语。
- 呼叫有状态（Call Stateful）：若一个代理从发起的 INVITE 到终止的 BYE 请求期间一直保留该对话的状态，则称其为呼叫有状态。呼叫有状态代理必定是事务有状态的，但反之不一定成立。
- 客户端（Client）：任何发送 SIP 请求并接收 SIP 响应的网络元素。客户端可能直接与人类用户交互，也可能不。用户代理客户端与代理都是客户端。
- 会议（Conference）：包含多个参与方的多媒体会话（见下文）。
- 核心（Core）：指某种特定类型 SIP 实体所特有的功能，即有状态或无状态代理、用户代理或注册器各自专有的功能。除无状态代理外，所有核心都是事务用户。
- 对话（Dialog）：两个 UA 之间持续一段时间的点对点 SIP 关系。对话由 SIP 消息建立，例如对 INVITE 请求的 2xx 响应。对话由呼叫标识符、本地 tag 和远端 tag 三者标识。在 RFC 2543 中对话曾称为 call leg。
- 下游（Downstream）：事务内消息转发方向之一，指请求从用户代理客户端流向用户代理服务器的方向。
- 最终响应（Final Response）：终止一个 SIP 事务的响应，与不终止事务的临时响应相对。所有 2xx、3xx、4xx、5xx 和 6xx 响应都是最终响应。
- 头部（Header）：SIP 消息中传达该消息信息的组成部分，其结构为一系列头部字段。
- 头部字段（Header Field）：SIP 消息头部的组成部分。一个头部字段可以出现在一行或多行头部字段行上。头部字段行由一个头部字段名和零或多个头部字段值构成；同一行上的多个头部字段值以逗号分隔。某些头部字段只能有一个头部字段值，因此总是以单行出现。
- 头部字段值（Header Field Value）：单个值；一个头部字段由零或多个头部字段值组成。
- 归属域（Home Domain）：为 SIP 用户提供服务的域，通常是注册 AOR 中 URI 所含的域。
- 通知性响应（Informational Response）：与临时响应（provisional response）同义。
- 发起方 / 主叫方 / 主叫（Initiator, Calling Party, Caller）：用 INVITE 请求发起会话（及对话）的一方。主叫方从发出建立该对话的初始 INVITE 起，到该对话终止为止一直保有此角色。
- 邀请（Invitation）：即 INVITE 请求。
- 被邀请方 / 被邀请用户 / 被叫方 / 被叫（Invitee, Invited User, Called Party, Callee）：为建立新会话而接收 INVITE 请求的一方。被叫方从收到 INVITE 起，到该 INVITE 建立的对话终止为止一直保有此角色。
- 位置服务（Location Service）：SIP 重定向服务器或代理服务器用它来获取被叫方可能位置的信息。它包含从 AOR 键到零或多个联系地址的绑定列表。绑定可以以多种方式创建和删除；本规范定义了用于更新绑定的 REGISTER 方法。
- 回路（Loop）：指某个请求到达一个代理、被转发、之后又回到同一个代理。第二次到达时其 Request-URI 与首次完全相同，且影响代理操作的其他头部字段均未改变，因而代理会做出与第一次相同的处理决策。回路请求属于错误，协议描述了检测与处理它们的程序。
- 宽松路由（Loose Routing）：若代理按本规范定义的 Route 头部字段处理程序行事，则称其为宽松路由。这些程序把请求的目的（写在 Request-URI 中）与沿途必须访问的代理集合（写在 Route 头部字段中）分离开来。符合这些机制的代理也称为宽松路由器（loose router）。
- 消息（Message）：作为协议一部分在 SIP 元素之间发送的数据。SIP 消息要么是请求，要么是响应。
- 方法（Method）：请求旨在调用服务器上的主要功能，方法承载于请求消息本身。示例方法有 INVITE 和 BYE。
- 出口代理（Outbound Proxy）：从客户端接收请求的代理，即使它未必是 Request-URI 解析得到的服务器。通常 UA 由人工配置出口代理，也可通过自动配置协议获知。
- 并行搜索（Parallel Search）：代理收到入请求后，向用户的若干可能位置同时发出多个请求。不同于顺序搜索（发一个请求、等其最终响应后再发下一个），并行搜索不等待先前请求的结果。
- 临时响应（Provisional Response）：服务器用来指示进展但不终止 SIP 事务的响应。1xx 响应是临时响应，其余响应视为最终响应。
- 代理 / 代理服务器（Proxy, Proxy Server）：一种中间实体，同时充当服务器和客户端，以代表其他客户端发出请求。代理服务器主要扮演路由角色，即确保请求被发送到离目标用户「更近」的另一实体。代理也用于策略强制（例如确认某用户有权发起呼叫）。代理会解释请求消息，并在必要时重写其特定部分后再转发。
- 递归（Recursion）：当客户端针对 3xx 响应、向该响应 Contact 头部字段中的一个或多个 URI 生成新请求时，称为客户端在该 3xx 响应上递归。
- 重定向服务器（Redirect Server）：一种用户代理服务器，对它收到的请求生成 3xx 响应，指示客户端改去联系另一组 URI。
- 注册器（Registrar）：接受 REGISTER 请求，并把请求中的信息写入其负责域的位置服务的服务器。
- 常规事务（Regular Transaction）：除 INVITE、ACK、CANCEL 之外任何方法的事务。
- 请求（Request）：由客户端发往服务器的 SIP 消息，用于调用某个特定操作。
- 响应（Response）：由服务器发往客户端的 SIP 消息，用于指示客户端所发请求的状态。
- 回铃（Ringback）：主叫方应用产生的信令音，表示被叫方正在被呼叫（振铃）。
- 路由集（Route Set）：有序 SIP 或 SIPS URI 的集合，表示发送某个特定请求时必须依次经过的代理列表。路由集可以通过 Record-Route 这类头部学到，也可以由配置得到。
- 服务器（Server）：接收请求以提供服务、并就这些请求回送响应的网络元素。示例包括代理、用户代理服务器、重定向服务器和注册器。
- 顺序搜索（Sequential Search）：代理依次尝试每个联系地址，只有在前一个产生最终响应后才继续下一个。2xx 或 6xx 类的最终响应总会终止一次顺序搜索。
- 会话（Session）：引自 SDP 规范：「多媒体会话是一组多媒体发送方与接收方，以及从发送方流向接收方的数据流。多媒体会议是多媒体会话的一个实例。」（RFC 2327 [1]）（按 SDP 定义的会话可以包含一个或多个 RTP 会话。）按此定义，同一个被叫方可以被不同呼叫多次邀请到同一个会话。若使用 SDP，会话由 SDP origin 字段中用户名、会话 ID、网络类型、地址类型和地址元素的串联来定义。
- SIP 事务（SIP Transaction）：发生在客户端与服务器之间，包含从客户端向服务器发出的第一个请求起，到服务器向客户端发出的最终（非 1xx）响应为止的所有消息。如果请求是 INVITE 而最终响应是非 2xx，则该事务还包括对该响应的 ACK。对 INVITE 的 2xx 响应的 ACK 是一个独立事务。
- 螺形（Spiral）：指一个 SIP 请求被路由到某代理、继续转发、再次到达同一代理，但这次与原请求存在差异，会导使代理做出不同的处理决策。这通常意味着请求的 Request-URI 与前次到达时不同。与 loop 不同，spiral 不是错误情形。典型成因是呼叫前转：某用户呼叫 joe@example.com，example.com 代理将其转发给 Joe 的 PC，Joe 的 PC 又前转到 bob@example.com，该请求被代理回 example.com 代理——但这不是 loop，因为目标用户不同，属于 spiral，是合法情形。
- 有状态代理（Stateful Proxy）：也称事务有状态代理，指在请求处理期间维护本规范定义的客户端与服务器事务状态机的逻辑实体，其行为在第 16 章进一步定义。（事务）有状态代理与呼叫有状态代理并不相同。
- 无状态代理（Stateless Proxy）：处理请求时不维护本规范定义的客户端或服务器事务状态机的逻辑实体。无状态代理把收到的每个请求向下游转发，把收到的每个响应向上游转发。
- 严格路由（Strict Routing）：若代理遵循 RFC 2543 及本 RFC 多个早期工作版本的 Route 处理规则，则称其为严格路由。该规则会导致代理在存在 Route 头部字段时破坏 Request-URI 的内容。本规范不再使用严格路由，而采用宽松路由。执行严格路由的代理也称严格路由器。
- 目标刷新请求（Target Refresh Request）：在对话内发送、能够修改对话远端目标的请求。
- 事务用户（Transaction User，TU）：位于事务层之上的协议处理层。事务用户包括 UAC 核心、UAS 核心和代理核心。
- 上游（Upstream）：事务内消息转发方向之一，指响应从用户代理服务器流回用户代理客户端的方向。
- URL 编码（URL-encoded）：按 RFC 2396 第 2.4 节 [5] 编码的字符串。
- 用户代理客户端（User Agent Client，UAC）：创建新请求并使用客户端事务状态机将其发出的逻辑实体。UAC 角色仅在该事务存续期间有效。换言之，若某段软件发起一个请求，它就在该事务期间充当 UAC；若它随后收到请求，则在处理该事务时改充当用户代理服务器。
- UAC 核心（UAC Core）：位于事务层与传输层之上、UAC 所必须完成的一组处理功能。
- 用户代理服务器（User Agent Server，UAS）：为 SIP 请求生成响应的逻辑实体，该响应接受、拒绝或重定向请求。此角色仅在该事务存续期间有效。换言之，若某段软件响应一个请求，它就在该事务期间充当 UAS；若它随后发起请求，则在处理该事务时改充当用户代理客户端。
- UAS 核心（UAS Core）：位于事务层与传输层之上、UAS 所必须完成的一组处理功能。
- 用户代理（User Agent，UA）：既能充当 UAC 又能充当 UAS 的逻辑实体。

UAC 与 UAS、以及代理与重定向服务器的角色，都是按事务逐个定义的。例如，发起呼叫的用户代理在发送初始 INVITE 时充当 UAC，在收到被叫发来的 BYE 请求时充当 UAS。同样地，同一份软件对一个请求可以是代理服务器，对下一个请求可以是重定向服务器。

上文定义的代理、位置服务和注册器都是逻辑实体；实现可以把它们合并为单一应用。

## 7 SIP 消息（SIP Messages）

SIP 是基于文本的协议，使用 UTF-8 字符集（RFC 2279 [7]）。

一条 SIP 消息要么是客户端发给服务器的请求，要么是服务器发给客户端的响应。

请求（第 7.1 节）和响应（第 7.2 节）消息都使用 RFC 2822 [3] 的基本格式，尽管字符集与语法细节有所不同（例如 SIP 允许一些按 RFC 2822 并不合法的头部字段）。两类消息均由起始行（start-line）、一个或多个头部字段、指示头部字段结束的空行，以及可选的消息体组成。

```
generic-message  =  start-line
                    *message-header
                    CRLF
                    [ message-body ]

start-line       =  Request-Line / Status-Line
```

起始行、每个 message-header 行以及空行都必须以回车换行序列（CRLF）结尾。注意：即使没有消息体，空行也必须存在。

除上述字符集差异之外，SIP 的消息与头部字段语法与 HTTP/1.1 大量相同。我们不在这里重复其语法和语义，而用 `[HX.Y]` 指代当前 HTTP/1.1 规范（RFC 2616 [8]）的第 X.Y 节。但 SIP 不是 HTTP 的扩展。

### 7.1 请求（Requests）

SIP 请求的特征是起始行为 Request-Line。Request-Line 包含方法名、Request-URI 和协议版本，三者以单个空格（SP）分隔。

Request-Line 以 CRLF 结束。除行末的 CRLF 序列之外，不得出现任何 CR 或 LF。各个元素中均不允许出现线性空白（LWS）。

```
Request-Line  =  Method SP Request-URI SP SIP-Version CRLF
```

- Method（方法）：本规范定义六种方法：用于注册联系信息的 REGISTER，用于建立会话的 INVITE、ACK 和 CANCEL，用于终止会话的 BYE，以及用于查询服务器能力的 OPTIONS。以标准轨 RFC 形式记录的 SIP 扩展可以定义更多方法。
- Request-URI：Request-URI 是第 19.1 节所述 SIP 或 SIPS URI，或一个一般 URI（RFC 2396 [5]），指示本请求所要寻址的用户或业务。Request-URI 不得包含未转义的空格或控制字符，也不得用 `<>` 包围。SIP 元素可以支持 "sip" 和 "sips" 以外的其他方案的 Request-URI，例如 RFC 2806 [9] 的 "tel" URI 方案。SIP 元素可以用任何其可用的机制转换非 SIP URI，转换结果可以是 SIP URI、SIPS URI 或其他方案。
- SIP-Version：请求与响应消息都包含所使用的 SIP 版本，并在版本排序、合规要求与版本号升级方面遵循 [H3.1]（把 HTTP 换成 SIP，把 HTTP/1.1 换成 SIP/2.0）。为符合本规范，发送 SIP 消息的应用必须带上 SIP-Version `SIP/2.0`。SIP-Version 字符串大小写不敏感，但实现必须发送大写形式。与 HTTP/1.1 不同，SIP 把版本号当作字面字符串处理；实践中这不应造成差异。

### 7.2 响应（Responses）

SIP 响应与请求的区别在于其起始行为 Status-Line。Status-Line 由协议版本、数字 Status-Code 及其关联的文本短语组成，各元素以单个 SP 分隔。除最后的 CRLF 序列外不允许出现 CR 或 LF。

```
Status-Line  =  SIP-Version SP Status-Code SP Reason-Phrase CRLF
```

Status-Code 是一个三位整数结果码，表示理解并满足请求这一尝试的结果。Reason-Phrase 用于给出 Status-Code 的简短文字描述。Status-Code 面向自动机使用，Reason-Phrase 面向人类用户；客户端不要求检查或显示 Reason-Phrase。

虽然本规范为原因短语建议了特定措辞，实现可以选用其他文本，例如使用请求中 Accept-Language 头部字段所指示的语言。

Status-Code 的第一位数字定义响应的类别，后两位不承担分类作用。因此状态码在 100–199 之间的响应统称「1xx 响应」，200–299 之间称「2xx 响应」，依此类推。SIP/2.0 允许第一位数字取六个值：

| 类别 | 名称 | 含义 |
|------|------|------|
| 1xx | Provisional（临时） | 请求已收到，正在继续处理 |
| 2xx | Success（成功） | 动作已被成功接收、理解并接受 |
| 3xx | Redirection（重定向） | 需要采取进一步动作才能完成请求 |
| 4xx | Client Error（客户端错误） | 请求包含错误语法，或在本服务器无法完成 |
| 5xx | Server Error（服务器错误） | 服务器未能满足一个看似合法的请求 |
| 6xx | Global Failure（全局失败） | 请求在任何服务器都无法完成 |

第 21 章定义这些类并描述各个具体码。

### 7.3 头部字段（Header Fields）

SIP 头部字段在语法与语义上都与 HTTP 头部字段相似。具体而言，SIP 头部字段遵循 [H4.2] 关于 message-header 语法的定义以及头部字段跨多行伸展的规则。不过 HTTP 中后者是以隐式空白与折叠来规定的，而本规范符合 RFC 2234 [10]，只把显式空白与折叠作为文法的组成部分。

[H4.2] 还规定：取值为逗号分隔列表的同名多个头部字段可以合并为一个头部字段。这对 SIP 同样适用，但由于文法不同，具体规则有所差异。确切地说，任何文法形如下式的 SIP 头部，允许把同名字段合并为逗号分隔列表：

```
header  =  "header-name" HCOLON header-value *(COMMA header-value)
```

Contact 头部字段允许逗号分隔列表，除非该头部字段值为 `*`。

#### 7.3.1 头部字段格式（Header Field Format）

头部字段遵循与 RFC 2822 [3] 第 2.2 节相同的通用头部格式。每个头部字段由字段名、冒号 `:` 和字段值构成：

```
field-name: field-value
```

第 25 章规定的 message-header 正式文法允许冒号两侧存在任意数量的空白；然而实现宜在字段名与冒号之间不加空格，并在冒号与 field-value 之间使用单个空格。

```
Subject:            lunch
Subject      :      lunch
Subject            :lunch
Subject: lunch
```

上述四种写法都合法且等价，但最后一种是推荐形式。

头部字段可以跨多行伸展，方法是在每个续行行首加上至少一个 SP 或水平制表符（HT）。换行符加下一行行首空白会被当作单个 SP 处理。因此下列写法等价：

```
Subject: I know you're there, pick up the phone and talk to me!

Subject: I know you're there,
         pick up the phone
         and talk to me!
```

不同字段名的头部字段之间的相对顺序不重要。但建议把代理处理所需的头部字段（如 Via、Route、Record-Route、Proxy-Require、Max-Forwards、Proxy-Authorization）放在消息较靠前的位置，以便快速解析。

同名字段行之间的相对顺序重要。当且仅当某头部字段的整体字段值被定义为逗号分隔列表（即遵循第 7.3 节规定的文法）时，一条消息中可以出现多行同名字段行，且必须能够把多行合并为一个 "field-name: field-value" 对而不改变消息语义（合并方式为以逗号分隔依次追加）。此规则的例外是 WWW-Authenticate、Authorization、Proxy-Authenticate 和 Proxy-Authorization 四个头部字段：这些名字的多行可以同时出现在消息中，但由于其文法不符合第 7.3 节的通用形式，不得把它们合并成单行。

实现必须能够处理同名字段多行在「每行单值」与「逗号分隔多值」两种形式下的任意组合。

下列各组头部字段行合法且相互等价：

```
Route: <sip:alice@atlanta.com>
Subject: Lunch
Route: <sip:bob@biloxi.com>
Route: <sip:carol@chicago.com>

Route: <sip:alice@atlanta.com>, <sip:bob@biloxi.com>
Route: <sip:carol@chicago.com>
Subject: Lunch

Subject: Lunch
Route: <sip:alice@atlanta.com>, <sip:bob@biloxi.com>,
       <sip:carol@chicago.com>
```

下列每一块各自合法，但彼此不等价：

```
Route: <sip:alice@atlanta.com>
Route: <sip:bob@biloxi.com>
Route: <sip:carol@chicago.com>

Route: <sip:bob@biloxi.com>
Route: <sip:alice@atlanta.com>
Route: <sip:carol@chicago.com>

Route: <sip:alice@atlanta.com>,<sip:carol@chicago.com>,
       <sip:bob@biloxi.com>
```

头部字段值的格式按字段名分别定义。它要么是一段不透明的 TEXT-UTF8 八位组序列，要么是空白、token、分隔符与带引号字符串的组合。许多现有头部字段遵循「一个值 + 由分号分隔的 parameter-name、parameter-value 对序列」的通用形式：

```
field-name: field-value *(;parameter-name=parameter-value)
```

尽管一个头部字段值可以附带任意数量的参数对，但任何给定的 parameter-name 不得出现多次。

比较头部字段时，字段名总是大小写不敏感。除非某个头部字段的定义另有说明，字段值、参数名与参数值都是大小写不敏感的；token 总是大小写不敏感。除非另有规定，以带引号字符串表示的值是大小写敏感的。例如：

```
Contact: <sip:alice@atlanta.com>;expires=3600
```

与

```
CONTACT: <sip:alice@atlanta.com>;ExPiReS=3600
```

等价；`Content-Disposition: session;handling=optional` 与 `content-disposition: Session;HANDLING=OPTIONAL` 等价。而下列两个头部字段不等价：

```
Warning: 370 devnull "Choose a bigger pipe"
Warning: 370 devnull "CHOOSE A BIGGER PIPE"
```

#### 7.3.2 头部字段分类（Header Field Classification）

有些头部字段只在请求或只在响应中才有意义，分别称为请求头部字段与响应头部字段。若某头部字段出现在与其类别不匹配的消息中（例如请求头部字段出现在响应里），必须忽略它。第 20 章定义每个头部字段的归类。

#### 7.3.3 紧凑形式（Compact Form）

SIP 提供了用缩写形式表示常用头部字段名的机制。当消息否则会大到无法用可用传输承载时（例如使用 UDP 时超过最大传输单元 MTU），这会很有用。这些紧凑形式在第 20 章定义。任何时候可以用紧凑形式替换头部字段名的长形式而不改变消息语义。同一个头部字段名在同一条消息中可以同时以长形式和短形式出现。实现必须能接受每个头部名的长、短两种形式。

### 7.4 消息体（Bodies）

请求（包括本规范扩展中定义的新请求）除非另有说明，否则可以包含消息体。消息体的解释取决于请求方法。

对响应消息而言，请求方法与响应状态码共同决定消息体的类型与解释。所有响应可以包含消息体。

#### 7.4.1 消息体类型（Message Body Type）

消息体的互联网媒体类型必须由 Content-Type 头部字段给出。若消息体经过了压缩之类的编码，必须由 Content-Encoding 头部字段指明；否则必须省略 Content-Encoding。如适用，消息体的字符集作为 Content-Type 头部字段值的一部分给出。

RFC 2046 [11] 定义的 "multipart" MIME 类型可以用于消息体内部。发送含 multipart 消息体请求的实现，如果对端通过不含 multipart 的 Accept 头部字段提出了要求，则必须把会话描述作为非 multipart 消息体发送。

SIP 消息可以包含二进制消息体或消息体部分。当发送方未显式提供 charset 参数时，"text" 类型的媒体子类型被定义为默认字符集值 `UTF-8`。

#### 7.4.2 消息体长度（Message Body Length）

以字节计的消息体长度由 Content-Length 头部字段提供，其必需内容在第 20.14 节详述。

HTTP/1.1 的 "chunked" 传输编码不得用于 SIP。（注：chunked 编码会修改消息体，使其作为一系列各带自身大小指示符的块来传输。）

### 7.5 SIP 消息的成帧（Framing SIP Messages）

与 HTTP 不同，SIP 实现可以使用 UDP 或其他不可靠数据报协议。每个这样的数据报承载一个请求或一个响应。关于不可靠传输的使用约束见第 18 章。

在面向流的传输上处理 SIP 消息的实现，必须忽略出现在起始行之前的任何 CRLF [H4.1]。

Content-Length 头部字段值用于在流中定位每条 SIP 消息的结尾。在面向流的传输上发送 SIP 消息时，它总是存在的。

## 8 用户代理通用行为（General User Agent Behavior）

用户代理代表一个端系统。它包含生成请求的用户代理客户端（UAC）与响应该请求的用户代理服务器（UAS）。UAC 能够基于某种外部刺激（用户点击按钮，或 PSTN 线路上的信号）生成请求并处理响应。UAS 能够接收请求，并基于用户输入、外部刺激、程序执行结果或其他机制生成响应。

当 UAC 发送请求时，请求会经过若干台代理服务器，由它们把请求转发向 UAS；当 UAS 生成响应时，响应被转发向 UAC。

UAC 与 UAS 的程序强烈地取决于两个因素：其一，请求或响应是位于对话之内还是之外；其二，请求的方法是什么。对话在第 12 章详细讨论，它代表用户代理之间的点对点关系，由特定 SIP 方法（如 INVITE）建立。

本节讨论在处理对话之外的请求时，UAC 与 UAS 行为中与方法无关的规则——当然也包括自身就会建立对话的那些请求。

对话之外请求与响应的安全程序见第 26 章。具体地说，存在使 UAS 与 UAC 能够相互认证的机制；通过使用 S/MIME 加密消息体，还支持了一小部分隐私特性。

### 8.1 UAC 行为

本节覆盖对话之外的 UAC 行为。

#### 8.1.1 生成请求（Generating the Request）

UAC 形成的有效 SIP 请求至少必须包含下列头部字段：To、From、CSeq、Call-ID、Max-Forwards、Via——它们在所有 SIP 请求中都是强制性的。这六个头部字段是 SIP 消息的基本构件，共同提供了大部分关键的消息路由服务：消息寻址、响应路由、限制消息传播、消息排序以及事务的唯一标识。除这些头部字段之外，还必须有强制的请求行，其中包含方法、Request-URI 与 SIP 版本。

对话之外发送的请求示例包括：建立会话的 INVITE（第 13 章）与查询能力的 OPTIONS（第 11 章）。

##### 8.1.1.1 Request-URI

消息的初始 Request-URI 应当设为 To 字段中 URI 的值。一个显著的例外是 REGISTER 方法，其 Request-URI 的设置行为见第 10 章。出于隐私或便利性考虑，也可能不希望把这两个字段设为相同值（特别是当发起 UA 预期 Request-URI 会在传输途中被改变时）。

在某些特殊情形下，已存在的路由集（pre-existing route set）会影响消息的 Request-URI。已存在的路由集是一个有序 URI 集合，标识一条服务器链，UAC 会把对话之外的出站请求发往该链。通常由用户或服务提供商手工配置在 UA 上，或通过其他非 SIP 机制配置。当提供商希望为 UA 配置出口代理时，建议通过提供一个只含单个 URI（即该出口代理的 URI）的已存在路由集来实现。

当存在已存在的路由集时，必须遵循第 12.2.1.1 节详述的填充 Request-URI 与 Route 头部字段的程序（尽管此时并无对话），并把期望的 Request-URI 作为远端目标 URI。

##### 8.1.1.2 To

To 头部字段首要地指定请求所期望的「逻辑」接收者，即本请求目标用户或资源的 AOR。它可能是也可能不是请求的最终接收者。To 头部字段可以包含 SIP 或 SIPS URI，也可以在合适时使用其他 URI 方案（例如 RFC 2806 [9] 的 tel URL）。所有 SIP 实现必须支持 SIP URI 方案；任何支持 TLS 的实现必须支持 SIPS URI 方案。To 头部字段允许带显示名。

UAC 可以通过多种方式得知如何为某一请求填充 To 头部字段。通常用户会通过人机界面给出 To 的建议值，例如手工输入 URI 或从某种地址簿中选择。用户常常不会输入完整 URI，而只是一串数字或字母（例如 "bob"）。如何解释这一输入由 UA 自行决定。

- 用该字符串构成 SIP URI 的 user 部分，意味着 UA 希望该名称在 SIP URI 中 @ 符号右侧（RHS）的域内被解析（例如 `sip:bob@example.com`）。
- 用该字符串构成 SIPS URI 的 user 部分，意味着 UA 希望安全通信，且该名称在 @ 右侧的域内解析。RHS 常常就是请求者的归属域，从而允许归属域处理该出站请求。这对「快速拨号」这类需要在归属域解释 user 部分的特性很有用。
- 当 UA 不希望指定由哪个域来解释用户输入的电话号码时，可以使用 tel URL。这样一来，请求经过的每个域都有机会解释它。举例：机场里的用户登录并通过机场的出口代理发送请求。若他输入 "411"（美国的本地查号台号码），该号码需要由机场的出口代理而非用户的归属域来解释处理。此时 `tel:411` 才是正确选择。

对话之外的请求不得包含 To tag；请求中 To 字段的 tag 标识的是对话的对等方。既然尚未建立对话，就不应存在 tag。

To 头部字段的更多信息见第 20.39 节。合法的 To 头部字段示例：

```
To: Carol <sip:carol@chicago.com>
```

##### 8.1.1.3 From

From 头部字段指示请求发起者的逻辑身份，可能就是用户的 AOR。与 To 一样，它包含一个 URI 和可选的显示名。SIP 元素用它决定对该请求应用哪些处理规则（例如自动拒接）。因此，From URI 不应包含 IP 地址或 UA 所在主机的 FQDN，因为这些不是逻辑名称，这一点非常重要。

From 头部字段允许带显示名。当客户端身份需要隐藏时，UAC 应当使用显示名 `Anonymous`，并配一个语法正确但否则毫无意义的 URI（如 `sip:thisis@anonymous.invalid`）。

通常，某个特定 UA 生成的请求中填充 From 头部字段的值，是由用户或用户本地域的管理员预先置备的。如果某个 UA 由多个用户使用，它可能具有可切换的配置文件，其中包含与被配置用户身份对应的 URI。请求的接收方可以对请求发起者进行认证，以确认其确实是 From 头部字段所声称的身份（关于认证的更多内容见第 22 章）。

From 字段必须包含一个由 UAC 选定的新的 `tag` 参数。关于 tag 选择细节见第 19.3 节。

From 头部字段的更多信息见第 20.20 节。示例：

```
From: "Bob" <sips:bob@biloxi.com> ;tag=a48s
From: sip:+12125551212@phone2net.com;tag=887s
From: Anonymous <sip:c8oqz84zk7z@privacy.org>;tag=hyh8
```

##### 8.1.1.4 Call-ID

Call-ID 头部字段充当把一系列消息归为一组的唯一标识符。对任一 UA 在对话内发送的所有请求与响应，它必须相同；对同一 UA 的每次注册，它应当相同。

当 UAC 在任何对话之外创建新请求时，除非被方法特定行为覆盖，Call-ID 必须由 UAC 选取为在时空上全局唯一的标识符。所有 SIP UA 都必须有手段保证其产生的 Call-ID 不会被其他 UA 偶然生成。注意：当请求在收到某些要求修改请求的失败响应（例如认证挑战）之后被重试时，这些重试的请求不视为新请求，因此不需要新的 Call-ID；见第 8.1.3.5 节。

建议在生成 Call-ID 时使用密码学随机标识符（RFC 1750 [12]）。实现可以使用 `localid@host` 形式。Call-ID 大小写敏感，直接逐字节比较。使用密码学随机标识符可对会话劫持提供一定防护，并降低无意造成 Call-ID 冲突的可能性。

为请求选取 Call-ID 头部字段值不需要任何置备或人机界面。更多信息见第 20.8 节。示例：

```
Call-ID: f81d4fae-7dec-11d0-a765-00a0c91e6bf6@foo.bar.com
```

##### 8.1.1.5 CSeq

CSeq 头部字段用于标识并排序事务，由一个序列号和一个方法组成。方法必须与请求的方法一致。对对话之外的非 REGISTER 请求，序列号取值是任意的。序列号必须可以表示为 32 位无符号整数，且必须小于 2^31。只要遵循上述准则，客户端可以使用任何机制来选取 CSeq 头部字段值。

第 12.2.1.1 节讨论对话内请求的 CSeq 构造。示例：

```
CSeq: 4711 INVITE
```

##### 8.1.1.6 Max-Forwards

Max-Forwards 头部字段用于限制请求在去往目的地的途中可以经过的跳数。它是一个整数，每经过一跳减一。若在请求到达目的地之前 Max-Forwards 值降到 0，该请求将被以 483（Too Many Hops）错误响应拒绝。

UAC 必须在它发起的每个请求中插入 Max-Forwards 头部字段，其值应当为 70。选这个数是因为它足够大，能保证在无环路的任何 SIP 网络中请求不会被丢弃；又不至于大到在环路出现时耗尽代理资源。更小的取值应当谨慎使用，且只在 UA 知晓网络拓扑的情况下使用。

##### 8.1.1.7 Via

Via 头部字段指示本事务使用的传输，并标识响应应当被发往的位置。只有在选定用于到达下一跳的传输之后，才会添加 Via 头部字段值（这可能涉及使用 [4] 中的程序）。

UAC 创建请求时必须在请求中插入一个 Via。其中的协议名与协议版本必须分别是 `SIP` 与 `2.0`。Via 头部字段值必须包含一个 `branch` 参数，该参数用于标识由该请求创建的事务，客户端与服务器都会使用它。

对 UA 发送的所有请求，branch 参数值必须在时空上唯一。此规则的例外是 CANCEL 与针对非 2xx 响应的 ACK：如后文所述，CANCEL 请求携带与其所取消请求相同的 branch 值；如第 17.1.1.3 节所述，针对非 2xx 响应的 ACK 也与其所确认的那个 INVITE 使用相同的 branch ID。

（注：branch ID 的唯一性——以便把它用作事务 ID——在 RFC 2543 中并不存在。）

符合本规范元素插入的 branch ID 必须始终以字符 `z9hG4bK` 开头。这 7 个字符充当「魔术字（magic cookie）」（7 个字符被认为足以确保旧的 RFC 2543 实现不会自行选出这样的值），以便收到请求的服务器能够判断该 branch ID 是按本规范描述的方式（即全局唯一）构造的。除该要求之外，branch token 的确切格式由实现自定义。

Via 头部的 maddr、ttl 和 sent-by 成分将在请求由传输层处理时设置（第 18 章）。代理的 Via 处理见第 16.6 节第 8 条与第 16.7 节第 3 条。

##### 8.1.1.8 Contact

Contact 头部字段提供一个 SIP 或 SIPS URI，后续请求可用它联系该 UA 的这一具体实例。在任何可能导致建立对话的请求中，Contact 头部字段必须存在且必须恰好包含一个 SIP 或 SIPS URI。就本规范定义的方法而言，只有 INVITE 属于此类。对这类请求，Contact 的作用域是全局的：即 Contact 值包含 UA 希望接收请求的 URI，且即使在任何对话之外的后续请求中使用，该 URI 也必须有效。

若 Request-URI 或最顶端的 Route 头部字段值包含 SIPS URI，则 Contact 头部字段必须也包含 SIPS URI。更多信息见第 20.10 节。

##### 8.1.1.9 Supported 与 Require

如果 UAC 支持某些可由服务器应用到响应上的 SIP 扩展，UAC 应当在请求中包含 Supported 头部字段，列出这些扩展的 option tag（第 19.2 节）。所列 option tag 必须只指向标准轨 RFC 中定义的扩展。这是为了防止服务器强制客户端实现非标准的、厂商自定义的特性才肯提供服务。实验性（experimental）与信息性（informational）RFC 定义的扩展被明确排除在请求的 Supported 头部字段之外，因为它们也常被用于记载厂商自定义扩展。

若 UAC 希望坚持要求 UAS 理解 UAC 将应用到请求上的某个扩展才能处理该请求，它必须在请求中插入 Require 头部字段，列出该扩展的 option tag。若 UAC 希望对请求应用某个扩展并坚持要求沿途经过的任何代理都理解该扩展，它必须插入 Proxy-Require 头部字段列出该扩展的 option tag。

与 Supported 一样，Require 与 Proxy-Require 中的 option tag 必须只指向标准轨 RFC 中定义的扩展。

##### 8.1.1.10 其他消息成分

新请求创建、上述头部字段正确构造之后，再添加任何可选的头部字段以及方法专有的头部字段。

SIP 请求可以包含 MIME 编码的消息体。无论请求包含何种类型的消息体，都必须构造某些头部字段来刻画消息体的内容，这些头部字段详见第 20.11 至 20.15 节。

#### 8.1.2 发送请求（Sending the Request）

接着计算请求的目的地。除非本地策略另有规定，目的地必须通过应用 [4] 描述的 DNS 程序来确定，规则如下：若路由集中的第一个元素指示的是严格路由器（即按第 12.2.1.1 节形成的请求），则这些程序必须应用于请求的 Request-URI；否则，应用于请求中第一个 Route 头部字段值（若存在），或在没有 Route 头部字段时应用于 Request-URI。这些程序产出一个有序的「地址、端口、传输」尝试序列。无论用哪个 URI 作为 [4] 程序的输入，只要 Request-URI 指明的是 SIPS 资源，UAC 必须按输入 URI 为 SIPS URI 的方式执行 [4] 的程序。

本地策略可以指定一组替代目的地。若 Request-URI 含 SIPS URI，则任何替代目的地都必须通过 TLS 联系。除此之外，若请求不含 Route 头部字段，对替代目的地没有限制。这为指定出口代理提供了一个比「已存在路由集」更简单的替代方案；但不建议用这种方式配置出口代理，而应当使用只含单个 URI 的已存在路由集。

若请求包含 Route 头部字段，则应当把请求发往由其最顶端值导出的位置，但可以发往 UA 确信会遵守本文档规定的 Route 与 Request-URI 策略（而非 RFC 2543 策略）的任何服务器。特别地，配置了出口代理的 UAC 应当尝试把请求发往第一个 Route 头部字段值所指的位置，而不采用「把所有消息都发给出口代理」的策略。这样可以保证：不添加 Record-Route 值的出口代理会从后续请求的路径中退出；也使无法解析第一个 Route URI 的端点可以把该任务委托给出口代理。

UAC 应当对「有状态元素」遵循 [4] 定义的程序，逐个尝试每个地址直到联系上服务器。每次尝试构成一个新事务，因此每次携带一个不同的、带新 branch 参数的顶端 Via 头部字段值。此外 Via 中的 transport 值被设置为所确定的目标服务器的传输协议。

#### 8.1.3 处理响应（Processing Responses）

响应先由传输层处理，再交给事务层；事务层处理完后把响应交给 TU。TU 中的响应处理大多是方法特定的，但也存在一些与方法无关的通用行为。

##### 8.1.3.1 事务层错误

某些情况下，事务层返回的不是 SIP 消息，而是事务层错误。当事务层返回超时错误时，必须按收到 408（Request Timeout）处理。若传输层报告致命传输错误（通常由 UDP 中的致命 ICMP 错误或 TCP 连接失败造成），该情形必须按 503（Service Unavailable）处理。

##### 8.1.3.2 无法识别的响应

UAC 必须把任何它无法识别的最终响应视为等同于该类别的 `x00` 响应码，并且必须能够处理所有类别的 `x00` 响应码。例如 UAC 收到未识别的 431 时，可以安全地假定其请求存在问题，并按 400（Bad Request）处理。UAC 必须把任何非 100 且其无法识别的临时响应按 183（Session Progress）处理。UAC 必须能够处理 100 与 183 响应。

##### 8.1.3.3 Vias

若响应中存在多于一个 Via 头部字段值，UAC 应当丢弃该消息。出现在请求发起者之前的额外 Via 值，意味着该消息被误路由或可能已损坏。

##### 8.1.3.4 处理 3xx 响应

收到重定向响应（例如 301）后，客户端应当使用 Contact 头部字段中的 URI，基于被重定向的请求构造一个或多个新请求。此过程类似于代理在 3xx 类响应上递归（详见第 16.5、16.6 节）。客户端从一个恰好只含一个 URI 的初始目标集合开始，即原请求的 Request-URI。若客户端想基于该请求的 3xx 类响应构造新请求，它把要尝试的 URI 放入目标集合。在本规范的限制下，客户端可以自行选择把哪些 Contact URI 放入目标集合。与代理递归一样，处理 3xx 类响应的客户端不得把任何给定 URI 重复加入目标集合。若原请求的 Request-URI 是 SIPS URI，客户端可以选择递归到非 SIPS URI，但应当告知用户被重定向到了不安全的 URI。

（任何新请求本身也可能收到把原 URI 作为 contact 的 3xx 响应——两个位置可能被配置成相互重定向。每个给定 URI 只入集一次即可防止无限重定向环路。）

随着目标集合增大，客户端可以按任意顺序向其中的 URI 生成新请求。一种常见机制是按 Contact 头部字段值的 `q` 参数排序。对这些 URI 的请求可以串行或并行生成。一种做法是按 q 值递减的分组串行处理、组内各 URI 并行处理；另一种是完全按 q 值递减顺序串行处理，q 值相同的 contact 之间任意选择。

若联系列表中某个地址导致失败（失败定义见下一段），元素移到列表中的下一个地址，直到列表耗尽；列表耗尽则请求失败。

失败应当通过失败响应码（大于 399 的码）检测；对于网络错误，客户端事务会把任何传输层失败上报给事务用户。注意某些响应码（详见 8.1.3.5）表示请求可以重试；被重新发起的请求不应视为失败。

当收到针对某一特定联系地址的失败时，客户端应当尝试下一个联系地址，这需要创建一个新的客户端事务来投递新请求。

为基于 3xx 响应中的某个联系地址创建请求，UAC 必须把目标集合中的整个 URI 复制到 Request-URI，但 `method-param` 与 `header` 这两类 URI 参数除外（其定义见第 19.1.1 节）。它使用 `header` 参数为新请求生成头部字段值，并按第 19.1.5 节的指南覆盖被重定向请求的相关头部字段值。

注意：某些情形下，联系地址中携带的头部字段应当追加到原被重定向请求已有的同名字段，而非覆盖。一般规则是：若该头部字段可以接受逗号分隔的值列表，则新值可以追加到原被重定向请求的已有值之后；若该字段不接受多个值，原被重定向请求中的值可以被联系地址中携带的值覆盖。例如，若返回的联系地址值为：

```
sip:user@host?Subject=foo&Call-Info=<http://www.foo.com>
```

那么原被重定向请求中的任何 Subject 头部字段会被覆盖，而该 HTTP URL 只是追加到已有的 Call-Info 头部字段值之后。

建议UAC 复用原被重定向请求所用的 To、From 与 Call-ID，但 UAC 也可以选择为新请求更新 Call-ID 值。

最后，新请求构造完成后要用一个新的客户端事务发送，因此其顶端 Via 字段必须含有新的 branch ID（如第 8.1.1.7 节所述）。除此之外的一切，收到重定向响应后发送的请求应当复用原请求的头部字段与消息体。

在某些情形下，根据收到的状态码以及是否存在过期时间间隔，Contact 头部字段值可以在 UAC 处临时或永久缓存；见第 21.3.2 与 21.3.3 节。

##### 8.1.3.5 处理 4xx 响应

某些 4xx 响应码要求与方法无关的特定 UA 处理：

| 响应码 | 情形 | UAC 的处理 |
|--------|------|-----------|
| 401（Unauthorized）/ 407（Proxy Authentication Required） | 需要凭证 | 应当按第 22.2、22.3 节的授权程序，携带凭证重试请求 |
| 413（Request Entity Too Large，§21.4.11） | 消息体超过 UAS 愿意接受的范围 | 若可能，应当重试，去掉消息体或使用更短的体 |
| 415（Unsupported Media Type，§21.4.13） | 请求含 UAS 不支持的媒体类型 | 应当重试，本次仅使用响应中 Accept 所列类型、Accept-Encoding 所列编码、Accept-Language 所列语言的内容 |
| 416（Unsupported URI Scheme，§21.4.14） | Request-URI 使用了服务器不支持的方案 | 应当重试，本次改用 SIP URI |
| 420（Bad Extension，§21.4.15） | 请求中 Require/Proxy-Require 列出了代理或 UAS 不支持的 option-tag | 应当重试，本次省略响应中 Unsupported 头部字段所列的任何扩展 |

上述所有情形中，重试的方式是创建一个带有相应修改的新请求。该新请求构成一个新事务，应当沿用前一请求相同的 Call-ID、To 和 From，但 CSeq 应包含一个比前次大 1 的新序列号。

对于其他 4xx 响应（包括尚未定义的），是否可以重试取决于方法与使用场景。

### 8.2 UAS 行为

当对话之外的请求由 UAS 处理时，存在一组与方法无关、必须遵循的处理规则。第 12 章给出了 UAS 如何判断请求位于对话之内还是之外的指引。

注意请求处理是原子的：若请求被接受，与其关联的所有状态变更必须全部执行；若被拒绝，所有状态变更不得执行。

UAS 应当按本节后续步骤的顺序处理请求（即从认证开始，然后检查方法、检查头部字段，依此类通）。

#### 8.2.1 方法检查（Method Inspection）

一旦请求通过认证（或跳过认证），UAS 必须检查请求的方法。若 UAS 能识别但不支持该请求的方法，必须生成 405（Method Not Allowed）响应（生成响应的程序见第 8.2.6 节）。UAS 必须还在 405 响应中加入 Allow 头部字段，该字段必须列出产生该消息的 UAS 所支持的方法集合（Allow 见第 20.5 节）。若方法是服务器支持的，处理继续。

#### 8.2.2 头部检查（Header Inspection）

若 UAS 不理解请求中的某个头部字段（即该字段未在本规范或任何受支持扩展中定义），服务器必须忽略该字段并继续处理消息。UAS 应当忽略任何对处理请求并非必需的畸形头部字段。

##### 8.2.2.1 To 与 Request-URI

To 头部字段标识由 From 字段所标识用户指定的原始接收者。由于呼叫前转或其他代理操作，原始接收者可能并非正在处理请求的这个 UAS。当 To 头部字段不是 UAS 自身的身份时，UAS 可以应用任何其希望的策略来决定是否接受请求。然而建议：即使 UAS 不认识 To 头部字段中的 URI 方案（例如 tel: URI），或 To 头部字段并未寻址到该 UAS 的已知用户或当前用户，也应当接受请求。反之，若 UAS 决定拒绝该请求，应当生成 403（Forbidden）响应并交给服务器事务发送。

但 Request-URI 才标识应当处理该请求的那个 UAS。若 Request-URI 使用了 UAS 不支持的方案，应当以 416（Unsupported URI Scheme）拒绝请求。若 Request-URI 并未标识某个 UAS 愿意接收请求的地址，应当以 404（Not Found）拒绝请求。典型地，使用 REGISTER 把自己的 AOR 绑定到特定联系地址的 UA，会看到 Request-URI 等于该联系地址的请求。收到其他 Request-URI 的可能来源还包括：该 UA 发送的、建立或刷新对话的请求与响应中的 Contact 头部字段。

##### 8.2.2.2 合并请求（Merged Requests）

若请求的 To 头部字段没有 tag，UAS 核心必须把该请求与进行中的事务比对。若 From tag、Call-ID 与 CSeq 与某个进行中事务完全相同，但该请求按第 17.2.3 节的匹配规则并不匹配该事务，UAS 核心应当生成 482（Loop Detected）并交给服务器事务。

> 这意味着同一请求经由不同路径多次到达 UAS，最可能是分叉所致。UAS 处理第一个到达的该请求，对其余的回复 482（Loop Detected）。

##### 8.2.2.3 Require

假定 UAS 判定自己正是应当处理该请求的元素，它会检查 Require 头部字段（若存在）。Require 用于 UAC 告知 UAS：UAC 期望 UAS 支持某些 SIP 扩展才能正确处理该请求（格式见第 20.32 节）。

- 若 UAS 不理解 Require 中列出的某个 option-tag，必须生成 420（Bad Extension）响应，且必须加入 Unsupported 头部字段，把请求 Require 中自己不理解的那些选项列入其中。
- Require 与 Proxy-Require 不得用于 CANCEL 请求，也不得用于针对非 2xx 响应的 ACK 请求；若出现在这些请求中，必须忽略。
- 针对 2xx 响应的 ACK 请求必须只包含初始请求中出现过的那些 Require 与 Proxy-Require 值。

```
UAC->UAS:   INVITE sip:watson@bell-telephone.com SIP/2.0
            Require: 100rel

UAS->UAC:   SIP/2.0 420 Bad Extension
            Unsupported: 100rel
```

这种行为确保：当双方都理解所有选项时，客户端-服务器交互无延迟地进行；只有存在不理解的选项时才变慢。对匹配良好的客户端-服务器组合，它省下了协商机制常常需要的一次往返；同时消除了「客户端要求了服务器不理解的特性」时的歧义。某些特性（例如呼叫处理类字段）只有端系统才关心。

#### 8.2.3 内容处理（Content Processing）

假定 UAS 理解客户端要求的所有扩展，UAS 接着检查消息体及描述该消息体的头部字段：

- 若存在类型（Content-Type）、语言（Content-Language）或编码（Content-Encoding）不被理解，且该消息体部分并非可选（由 Content-Disposition 指示）的消息体，UAS 必须以 415（Unsupported Media Type）拒绝请求。
- 若请求包含 UAS 不支持的类型，响应必须含 Accept 头部字段，列出它理解的所有消息体类型。
- 若请求包含 UAS 不理解的内容编码，响应必须含 Accept-Encoding，列出 UAS 理解的编码。
- 若请求包含 UAS 不理解的语言，响应必须含 Accept-Language，标明 UAS 理解的语言。

除这些检查外，消息体处理取决于方法与类型。内容相关头部字段的处理详见第 7.4 节及第 20.11–20.15 节。

#### 8.2.4 应用扩展（Applying Extensions）

- UAS 若在生成响应时希望应用某个扩展，除非请求的 Supported 头部字段表明支持该扩展，否则不得应用。
- 若所需扩展不被支持，服务器应当只依赖基线 SIP 及客户端支持的其他扩展。
- 在少数情形下，服务器没有该扩展就无法处理请求，此时可以发送 421（Extension Required），表示不支持某个特定扩展就无法生成正确响应；所需扩展必须列在响应的 Require 头部字段中。这种行为不建议，因为它通常会破坏互操作性。
- 应用到非 421 响应上的任何扩展，必须列在响应所含的 Require 头部字段中。服务器当然不得应用请求 Supported 中未列出的扩展。因此，响应中的 Require 永远只包含标准轨 RFC 定义的 option tag。

#### 8.2.5 处理请求

通过上述所有检查后，UAS 处理转入方法特定流程：第 10 章讲 REGISTER，第 11 章讲 OPTIONS，第 13 章讲 INVITE，第 15 章讲 BYE。

#### 8.2.6 生成响应（Generating the Response）

UAS 构造响应时遵循以下小节所列的通用程序，可能还需要针对具体响应码的额外行为。所有与创建响应相关的程序完成后，UAS 把响应交还给收到该请求的服务器事务。

##### 8.2.6.1 发送临时响应

一条大体与方法无关的响应生成准则是：UAS 不应对 non-INVITE 请求发出临时响应；相反，UAS 应当尽快对 non-INVITE 请求生成最终响应。

生成 100（Trying）响应时，请求中若存在 Timestamp 头部字段，必须复制到该 100（Trying）中。若响应生成有延迟，UAS 应当在响应的 Timestamp 值中加入延迟值，该值必须为「发送响应的时刻 − 收到请求的时刻」的秒差。

##### 8.2.6.2 头部与 tag

| 字段 | 规则 |
|------|------|
| From | 响应的 From 必须等于请求的 From |
| Call-ID | 响应的 Call-ID 必须等于请求的 Call-ID |
| CSeq | 响应的 CSeq 必须等于请求的 CSeq |
| Via | 响应中的 Via 值必须等于请求中的 Via 值，且必须保持相同顺序 |
| To | 若请求含 To tag，响应的 To 必须等于请求的 To。若请求的 To 无 tag，则响应 To 中的 URI 必须等于请求 To 的 URI，并且 UAS 必须在响应的 To 中加入 tag（100（Trying）例外，它可以带 tag）。同一请求的所有响应（最终与临时，100（Trying）除外）必须使用同一个 tag。 |

加入 To tag 的目的在于标识正在应答的 UAS，它可能成为对话 ID 的一个成分。tag 的生成程序见第 19.3 节。

#### 8.2.7 无状态 UAS 行为

无状态 UAS 是不维护事务状态的 UAS。它照常应答请求，但在响应发出后丢弃 UAS 通常会保留的状态。若收到请求的重传，它会重新生成响应并重发，如同应答请求的第一个实例。只有当某方法的请求处理对相同请求总是产生相同响应时，UAS 才可以是无状态的——这就排除了无状态注册器等可能。无状态 UAS 不使用事务层，它直接从传输层收请求、直接向传输层发响应。

无状态 UAS 角色主要是为处理那些需要发出挑战响应的未认证请求。若这类请求按有状态方式处理，恶意泛洪的未认证请求会制造巨量事务状态，可能拖慢甚至完全阻塞 UAS 的呼叫处理，实质形成拒绝服务（见第 26.1.5 节）。

无状态 UAS 最重要的行为：

- 不得发送临时（1xx）响应；
- 不得重传响应；
- 必须忽略 ACK 请求；
- 必须忽略 CANCEL 请求；
- 响应的 To 头部 tag 必须以无状态方式生成——即对同一请求始终一致地生成同一个 tag（tag 构造见第 19.3 节）。

其余方面无状态 UAS 与有状态 UAS 行为相同。UAS 对每个新请求都可以选择以有状态或无状态模式运行。

### 8.3 重定向服务器（Redirect Servers）

在某些架构中，可能希望依靠重定向来降低负责路由的代理服务器的处理负荷，并提高信令路径的健壮性。重定向允许服务器把请求的路由信息通过响应回推给客户端，从而把自己从该事务的后续消息循环中摘出去，同时仍在协助定位请求目标。请求发起方收到重定向后，会基于收到的 URI 发送新请求。通过把 URI 从网络核心向网络边缘传播，重定向带来可观的网络可扩展性。

重定向服务器在逻辑上由服务器事务层加上一个可访问某种位置服务的事务用户构成（关于注册器与位置服务见第 10 章）。该位置服务实质上是一个数据库，保存「单个 URI → 一个或多个可找到该 URI 目标的替代位置」的映射。

重定向服务器不自己发出任何 SIP 请求。收到除 CANCEL 以外的请求后，服务器要么拒绝该请求，要么从位置服务收集替代地址列表并返回 3xx 类最终响应。对格式良好的 CANCEL 请求，它应当返回 2xx 响应，该响应即结束此次 SIP 事务。重定向服务器为整个 SIP 事务维护事务状态。检测重定向服务器之间的转发环路是客户端的责任。

- 返回 3xx 响应时，把（一个或多个）替代地址列表填入 Contact 头部字段，并可给出 `expires` 参数表示 Contact 数据的生存期。
- Contact 包含的 URI 给出应尝试的新位置或用户名，也可以只是指定额外的传输参数。301（Moved Permanently）或 302（Moved Temporarily）也可能给出与初始请求相同的地址与用户名，但附带额外传输参数——例如改试另一台服务器或组播地址，或把 SIP 传输从 UDP 改为 TCP（或反之）。
- 但重定向服务器不得把请求重定向到与 Request-URI 相等的 URI；作为替代，只要该 URI 并非指向自身，服务器可以把该请求代理到目的 URI，或可以以 404 拒绝它。
  > 若客户端使用出口代理，而该代理确实执行重定向，就可能出现无限重定向环路。
- Contact 值可以指向与被叫原始资源不同的另一资源。例如经由 PSTN 网关的 SIP 呼叫可能需要播放特殊提示音，如「您拨打的号码已变更」。
- Contact 响应头部字段可以包含任何指示可联系到被叫方的合适 URI，不限于 SIP URI。例如可以包含 phone、fax 或 irc 的 URI（若已定义），或 mailto:（RFC 2368 [32]）URL。第 26.4.4 节讨论把 SIPS URI 重定向到非 SIPS URI 的影响与限制。
- Contact 值的 `expires` 参数表示 URI 的有效时长，为以秒计的数字；若未提供，则由 Expires 头部字段的值决定有效期。畸形值应当按 3600 处理——这为 RFC 2543（该字段允许绝对时间）提供适度的向后兼容：收到绝对时间时按畸形处理，然后取默认 3600。
- 重定向服务器必须忽略其不理解的特性（包括未识别的头部字段、Require 中任何未知的 option tag，甚至方法名），并照常完成对该请求的重定向。

## 9 取消请求（Canceling a Request）

上一节讨论了生成请求与处理各方法响应的 UA 通用行为。本节讨论一个通用方法：CANCEL。

CANCEL 请求顾名思义用于取消客户端先前发出的请求，具体地要求 UAS 停止处理该请求并为该请求生成错误响应。CANCEL 对 UAS 已经给出最终响应的请求没有任何效果。因此，取消那些服务器可能需要很长时间才能响应的请求最有意义——也就是 INVITE 请求。在这种用法下，收到某 INVITE 的 CANCEL 但尚未发出最终响应的 UAS 会「停止振铃」，然后以特定错误响应（487）应答该 INVITE。

CANCEL 请求既可以由代理构造发送，也可以由用户代理客户端构造发送。第 15 章讨论 UAC 在什么条件下会 CANCEL 一个 INVITE，第 16.10 节讨论代理对 CANCEL 的使用。

有状态代理会自己应答 CANCEL，而不是简单转发从下游元素收到的响应。正因如此，CANCEL 被称为「逐跳（hop-by-hop）」请求——它在每一个有状态代理跳上都会被应答。

### 9.1 客户端行为

不应发送 CANCEL 去取消 INVITE 以外的请求。

> 因为除 INVITE 外的请求都会被立即响应，对 non-INVITE 请求发 CANCEL 总会造成竞态条件。

构造 CANCEL 请求的程序：

- CANCEL 中的 Request-URI、Call-ID、To、CSeq 的数字部分与 From 必须与被取消的请求完全一致（包括 tag）。客户端构造的 CANCEL 必须只有一个 Via 头部字段值，且与被取消请求的顶端 Via 值相同。使用这些相同取值才能让 CANCEL 与其所取消的请求匹配（匹配方式见第 9.2 节）。
- 但 CSeq 的方法部分必须为 `CANCEL`，以便它作为独立事务被识别与处理（见第 17 章）。
- 若被取消的请求包含 Route 头部字段，CANCEL 请求必须携带该 Route 的各值（无状态代理需要它才能正确路由 CANCEL）。
- CANCEL 请求不得包含任何 Require 或 Proxy-Require 头部字段。

CANCEL 构造完成后，客户端应当检查是否已收到被取消请求（下称「原始请求」）的任何响应（临时或最终）：

- 若尚未收到任何临时响应，不得发送 CANCEL；客户端必须等到临时响应到达后再发。
- 若原始请求已产生最终响应，则不应发送 CANCEL，因为它实际上是空操作（CANCEL 对已产生最终响应的请求无效）。
- 决定发送时，客户端为 CANCEL 创建一个客户端事务，把 CANCEL 请求连同目的地址、端口与传输交给它。CANCEL 的目的地址、端口和传输必须与发送原始请求所用的完全相同。
  > 若允许在未收到前一请求的响应之前就发 CANCEL，服务器可能先收到 CANCEL 再收到原始请求。

注意：原始请求对应的事务与 CANCEL 事务各自独立完成。但取消请求的 UAC 不能依赖收到原始请求的 487（Request Terminated）响应，因为符合 RFC 2543 的 UAS 不会生成这样的响应。若原始请求在 `64*T1` 秒内（T1 定义于第 17.1.1.1 节）没有最终响应，客户端应当认为原始事务已被取消，并应当销毁处理原始请求的客户端事务。

### 9.2 服务器行为

CANCEL 方法要求服务器侧的 TU 取消一个挂起的事务。TU 确定被取消事务的方法是：取该 CANCEL 请求，假设其方法是除 CANCEL 与 ACK 之外的任意方法，然后应用第 17.2.3 节的事务匹配程序；匹配上的那个事务就是要取消的事务。

服务器如何处理 CANCEL 取决于服务器类型：无状态代理会转发它；有状态代理可能应答它并自己生成若干 CANCEL；UAS 会应答它。代理对 CANCEL 的处理见第 16.10 节。

UAS 首先按第 8.2 节的通用 UAS 程序处理 CANCEL 请求。但由于 CANCEL 是逐跳的、无法重新提交，服务器不能对它发起挑战以获取 Authorization 头部字段中的合适凭证。另需注意 CANCEL 请求不含 Require 头部字段。

- 若按上述程序未找到匹配事务，UAS 应当以 481（Call Leg/Transaction Does Not Exist）应答 CANCEL。
- 若原始请求的事务仍然存在，UAS 的行为取决于它是否已就原始请求发出最终响应：
  - 已发出：CANCEL 对原始请求的处理、对任何会话状态、对原始请求已生成的响应均无影响。
  - 未发出：行为取决于原始请求的方法。若原始请求是 INVITE，UAS 应当立即以 487（Request Terminated）应答该 INVITE。CANCEL 对本规范定义的其他任何方法的事务处理没有影响。
- 无论原始请求方法为何，只要 CANCEL 匹配到已存在的事务，UAS 必须以 200（OK）应答 CANCEL 本身。该响应按第 8.2.6 节程序构造，并注意：对 CANCEL 响应的 To tag 与对原始请求响应的 To tag 应当相同。对 CANCEL 的响应交给服务器事务发送。

## 10 注册（Registrations）

### 10.1 概览

SIP 提供了一种发现（discovery）能力。若一个用户想与另一用户发起会话，SIP 必须发现目的用户当前可达的主机。这一发现过程通常由代理服务器、重定向服务器等 SIP 网络元素完成，它们负责接收请求、依据对用户位置的知识判断发往何处并发送。为此，SIP 网络元素咨询一个抽象服务——位置服务（location service），它为特定域提供地址绑定。这些绑定把入站的 SIP/SIPS URI（如 `sip:bob@biloxi.com`）映射到一个或多个「离目标用户更近」的 URI（如 `sip:bob@engineering.biloxi.com`）。最终，代理会咨询这样一个位置服务：把收到的 URI 映射到期望接收方当前所在的用户代理。

注册在特定域的位置服务中创建绑定，把一个 AOR URI 与一个或多个联系地址关联。于是当该域的代理收到 Request-URI 匹配该 AOR 的请求时，就会把请求转发到注册于该 AOR 的联系地址。一般而言，只有当对该 AOR 的请求会被路由到某域时，在该域的位置服务注册该 AOR 才有意义；多数情况下这意味着注册的域必须与 AOR URI 中的域相同。

位置服务内容的建立方式有很多种，其一是管理配置（例如通过企业数据库可知 Bob 属于工程部）。但 SIP 提供了让 UA 显式创建绑定的机制，即注册。注册即向一类特殊 UAS——注册器（registrar）——发送 REGISTER 请求。注册器充当某域位置服务的前端，依据 REGISTER 请求内容读写映射；随后由负责该域请求路由的代理服务器查询该位置服务。

```
                                                 bob
                                               +----+
                                               | UA |
                                               +----+
                                                  |
                                                  |3)INVITE
                                                  |   carol@chicago.com
         chicago.com        +--------+            V
         +---------+ 2)Store|Location|4)Query +-----+
         |Registrar|=======>| Service|<=======|Proxy|sip.chicago.com
         +---------+        +--------+=======>+-----+
               A                      5)Resp      |
               |                                  |
     1)REGISTER|                                  |
               |                                  |
            +----+                                |
            | UA |<-------------------------------+
   cube2214a|    |                            6)INVITE
            +----+                    carol@cube2214a.chicago.com
             carol
```

**图 2：REGISTER 示例**（注册器与代理服务器是同一设备可以扮演的逻辑角色；若二者分离，UA 可经代理服务器到达注册器）

SIP 不强制规定实现位置服务的具体机制。唯一要求是：某域的注册器必须能够读写该位置服务的数据，而该域的代理或重定向服务器必须能够读取相同的数据。注册器可以与同一域的某个 SIP 代理服务器同址部署。

### 10.2 构造 REGISTER 请求

REGISTER 请求可以添加、删除和查询绑定：可以在 AOR 与一个或多个联系地址之间添加新绑定；可以由经过适当授权的第三方代某 AOR 执行注册；客户端也可以删除先前的绑定，或查询某 AOR 当前存在哪些绑定。

除另有说明外，REGISTER 请求的构造与发送方的行为完全等同于第 8.1 节与第 17.1 节所述的 UAC 通用行为。REGISTER 请求不建立对话。 UAC 可以依据第 8.1 节所述的已存在路由集，在 REGISTER 中包含 Route 头部字段。Record-Route 在 REGISTER 请求或响应中没有含义，若出现必须忽略；特别地，UAC 不得依据对 REGISTER 任一响应中 Record-Route 的有或无来创建新的路由集。

REGISTER 请求必须包含下列头部字段（Contact 除外，Contact 可以包含）：

| 字段 | 规则 |
|------|------|
| **Request-URI** | 指明本次注册所属位置服务的域（例如 `sip:chicago.com`）。SIP URI 中的 `userinfo` 与 `@` 成分不得出现。 |
| **To** | 包含要创建、查询或修改注册的 AOR。To 与 Request-URI 通常不同（前者含用户名）。该 AOR 必须是 SIP URI 或 SIPS URI。 |
| **From** | 包含对此次注册负责的人的 AOR。除非是第三方注册，其值与 To 相同。 |
| **Call-ID** | UAC 发往某特定注册器的所有注册，应当使用同一个 Call-ID。若同一客户端使用不同 Call-ID，注册器就无法判断迟到的 REGISTER 是否乱序到达。 |
| **CSeq** | CSeq 保证 REGISTER 请求正确排序。对同一 Call-ID 的每个 REGISTER 请求，UA 必须把 CSeq 加一。 |
| **Contact** | REGISTER 请求可以包含带零或多个地址绑定值的 Contact 头部字段。 |

在收到注册器对前一次注册的最终响应、或前一次 REGISTER 超时之前，UA 不得发送新的注册（指包含新 Contact 值的注册，而非重传）。

REGISTER 请求中下列 Contact 头部参数具有特殊含义：

- `action`：来自 RFC 2543 的 `action` 参数已被弃用（deprecated），UAC 不应使用。
- `expires`：指示 UA 希望该绑定有效的时长，值为以秒计的数字；若未提供，则改用 Expires 头部字段的值。实现可以把大于 2^32−1（4294967295 秒，约 136 年）的值等同于 2^32−1 处理；畸形值应当按 3600 处理。

#### 10.2.1 添加绑定

发往注册器的 REGISTER 请求包含 AOR 的 SIP 请求应被转发到的联系地址；AOR 本身写在 To 头部字段中。

请求的 Contact 值通常是标识特定 SIP 端点的 SIP 或 SIPS URI（例如 `sip:carol@cube2214a.chicago.com`），但也可以使用任何 URI 方案。例如 SIP UA 可以选择把电话号码（tel URL，RFC 2806 [9]）或电子邮件地址（mailto URL，RFC 2368 [32]）注册为某 AOR 的 Contact。

举例：AOR 为 `sip:carol@chicago.com` 的 Carol 会向 chicago.com 域的 SIP 注册器注册。此后 chicago.com 域的代理会用她的注册信息，把寻址其 AOR 的请求路由到她的 SIP 端点。

客户端一旦在注册器建立了绑定，就可以按需发送包含新绑定或修改已有绑定的后续注册。REGISTER 的 2xx 响应会在 Contact 头部字段中包含该 AOR 在本注册器已注册绑定的完整列表。

若 REGISTER 请求 To 中的 AOR 是 SIPS URI，则请求中的 Contact 值应当也是 SIPS URI。只有当联系地址所代表资源的安全性已由其他手段保证时，客户端才应当在 SIPS AOR 下注册非 SIPS URI——这可能适用于调用非 SIP 协议的 URI，或由 TLS 之外协议保护的 SIP 设备。

注册不必更新所有绑定，通常一个 UA 只更新自己的联系地址。

##### 10.2.1.1 设置联系地址的过期时间间隔

客户端发送 REGISTER 时可以建议一个过期时间间隔，表明它希望该注册保持有效多久（如第 10.3 节所述，实际时间间隔由注册器依本地策略选定）。客户端建议绑定过期间隔有两种方式：

- `expires` Contact 参数：当单个 REGISTER 中包含多于一个绑定时，允许逐绑定建议过期间隔；
- Expires 头部字段：为所有不含 `expires` 参数的 Contact 头部字段值建议统一的过期间隔。

若 REGISTER 中两种表达建议过期时间的方式都不存在，表示客户端愿意由服务器选择。

##### 10.2.1.2 联系地址之间的偏好

若 REGISTER 请求发送了多于一个 Contact，注册 UA 即打算把这些 Contact 中的所有 URI 都关联到 To 字段中的 AOR。该列表可以用 Contact 的 `q` 参数排定优先级：`q` 表示该 Contact 值相对于本 AOR 其他绑定的相对偏好。代理服务器如何使用该偏好指示见第 16.6 节。

#### 10.2.2 删除绑定

注册是软状态（soft state），不刷新就会过期，但也可以显式删除。客户端可以按第 10.2.1 节所述影响注册器选择的过期间隔。UA 通过在 REGISTER 中为某联系地址指定过期间隔 `0` 来请求立即删除该绑定。UA 应当支持该机制，以便在过期时间到来之前就移除绑定。

REGISTER 专有的 Contact 值 `*` 适用于所有注册，但除非 Expires 头部字段存在且值为 `0`，否则不得使用。使用 `*` 允许注册 UA 在不知道各绑定精确取值的情况下移除某 AOR 关联的全部绑定。

#### 10.2.3 获取绑定

任何 REGISTER 请求的成功响应都包含现有绑定的完整列表，无论该请求是否包含 Contact 头部字段。若 REGISTER 请求不含 Contact 头部字段，绑定列表保持不变。

#### 10.2.4 刷新绑定

每个 UA 负责刷新自己先前建立的绑定；UA 不应刷新其他 UA 建立的绑定。

注册器的 200（OK）响应包含列举所有当前绑定的 Contact 字段列表。UA 用第 19.1.4 节的比较规则逐个比对联系地址，判断是否为自己创建的；若是，则按 `expires` 参数（若缺失则按 Expires 字段值）更新过期时间间隔，并在过期间隔耗尽之前为它的每个绑定发出 REGISTER 请求。UA 可以把多个更新合并进一个 REGISTER 请求。

在一个启动周期内，UA 应当对所有注册使用同一个 Call-ID。除被重定向的情况外，注册刷新应当发往与原始注册相同的网络地址。

#### 10.2.5 设置内部时钟

若 REGISTER 的响应包含 Date 头部字段，客户端可以用它获知当前时间以设置内部时钟。

#### 10.2.6 发现注册器

UA 可以用三种方式确定注册请求发往的地址：配置、使用 AOR、以及组播。

- 配置：可以以超出本规范范围的方式为 UA 配置注册器地址。
- 使用 AOR：若没有配置的注册器地址，UA 应当把 AOR 的 host 部分作为 Request-URI，并使用正常的 SIP 服务器定位机制 [4] 把请求寻址到那里。例如用户 `sip:carol@chicago.com` 的 UA 把 REGISTER 发往 `sip:chicago.com`。
- 组播：UA 也可以配置为使用组播。组播注册发往众所周知的「所有 SIP 服务器」组播地址 `sip.mcast.net`（IPv4 为 224.0.1.75）。尚未分配众所周知的 IPv6 组播地址，需要时将另行文档化。SIP UA 可以监听该地址并借此了解本地其他用户的位置（见 [33]），但它们不会响应该请求。组播注册在某些环境中可能不合适，例如多个单位共享同一局域网。

#### 10.2.7 传送请求

REGISTER 构造完成、目的地址确定后，UAC 按第 8.1.2 节描述的程序把 REGISTER 交给事务层。

若因 REGISTER 没有收到响应而使事务层返回超时错误，UAC 不应立即向同一家注册器重试注册。

> 立即重试很可能同样超时。等待一段合理时间让导致超时的条件得到修正，可以减少不必要的网络负载。规范不强制具体间隔。

#### 10.2.8 错误响应

若 UA 收到 423（Interval Too Brief），它可以把 REGISTER 中所有联系地址的过期间隔调整为大于或等于该 423 响应中 Min-Expires 头部字段给出的过期间隔之后，重试注册。

### 10.3 处理 REGISTER 请求

注册器是应答 REGISTER 请求、并维护一份可被其管理域内代理与重定向服务器访问的绑定列表的 UAS。注册器按第 8.2 与第 17.2 节处理请求，但只接受 REGISTER。注册器不得生成 6xx 响应。

注册器可以酌情重定向 REGISTER 请求。一种常见用法是：监听组播接口的注册器用 302（Moved Temporarily）把组播 REGISTER 重定向到自己的单播接口。

- 若 REGISTER 请求中带有 Record-Route，注册器必须忽略；注册器不得在任何对 REGISTER 的响应中包含 Record-Route（注册器可能收到经过某个把 REGISTER 当作未知请求、并添加了 Record-Route 的代理而来的请求）。
- 注册器必须知道（例如通过配置）它为其维护绑定的域集合。
- REGISTER 请求必须按接收顺序处理，且必须原子处理——某个 REGISTER 要么完整处理要么完全不处理。每条 REGISTER 消息必须独立于其他注册或绑定变更来处理。

注册器收到 REGISTER 后按下列步骤处理：

1. 检查 Request-URI，判断自己是否可以访问该 URI 所标识域的绑定。若不能且本服务器同时充当代理服务器，则应当按第 16 章代理消息的通用行为把请求转发到被寻址的域。
2. 为保证注册器支持任何必要扩展，注册器必须按第 8.2.2 节针对 UAS 的规定处理 Require 头部字段值。
3. 注册器应当认证 UAC。SIP 用户代理的认证机制见第 22 章；注册行为绝不覆盖 SIP 的通用认证框架。若没有可用的认证机制，注册器可以把 From 地址当作请求发起者的断言身份。
4. 注册器应当判定该已认证用户是否被授权修改此 AOR 的注册（例如查询一张「用户名 → 该用户有权修改绑定的 AOR 列表」的授权数据库）。若未获授权，注册器必须返回 403（Forbidden）并跳过后续步骤。在支持第三方注册的架构中，一个实体可能负责更新多个 AOR 的注册。
5. 注册器从请求的 To 中提取 AOR。若该 AOR 对 Request-URI 中的域不合法，必须发送 404（Not Found）并跳过后续步骤。随后必须把该 URI 转换为规范形式（canonical form）：必须移除所有 URI 参数（包括 user-param），并必须把所有转义字符还原为未转义形式。该结果作为绑定列表的索引。
6. 注册器检查请求是否包含 Contact。若不包含，跳到最后一步。若包含，检查是否存在某个 Contact 值为特殊值 `*` 且带有 Expires。若请求还含有其他 Contact 字段或过期时间不为零，则请求非法，服务器必须返回 400（Invalid Request）并跳过后续步骤。否则，注册器检查 Call-ID 是否与每个绑定所存的值一致：不一致则必须移除该绑定；一致时，仅当请求中的 CSeq 高于该绑定所存值时必须移除；否则必须中止更新，请求失败。
7. 注册器依次处理 Contact 中的每个地址，并按如下规则确定过期间隔（三条按优先级）：
   - 若该字段值有 `expires` 参数，必须以其为请求的过期值；
   - 否则若请求有 Expires 头部字段，必须以其为请求的过期值；
   - 两者皆无时，必须以本地配置的默认值为请求的过期值。

注册器可以选择比请求值更短的过期值。当且仅当请求的过期间隔大于 0、小于一小时、且小于注册器配置的最小值时，注册器可以以 423（Interval Too Brief）拒绝注册；该响应必须包含 Min-Expires 头部字段，声明注册器愿意接受的最小过期间隔，随后跳过剩余步骤。允许注册器设定注册间隔，可保护它免受过于频繁的注册刷新，同时限制其需维护的状态量并降低注册陈旧的可能。由于注册过期间隔常被用于业务创建（例如 follow-me 业务，用户可能只在一台终端上短暂可用），注册器应当接受短暂注册；只有当间隔短到刷新会拖累注册器性能时才应拒绝。

接着，注册器对每个地址用 URI 比较规则在当前绑定列表中查找：绑定不存在则试探性地添加；绑定已存在则检查 Call-ID——若已有绑定中的 Call-ID 与请求中的不同，过期时间为零时必须移除该绑定，否则更新；若相同，则比较 CSeq：高于已有绑定的值时必须按上述方式更新或移除，否则必须中止更新、请求失败。该算法确保同一 UA 乱序到达的请求被忽略。每条绑定记录都会记录请求的 Call-ID 与 CSeq 值。

当且仅当所有绑定更新与添加都成功时，必须提交（即对代理或重定向服务器可见）这些绑定更新。若其中任何一个失败（例如后端数据库提交失败），请求必须以 500（Server Error）失败，且必须移除所有试探性的绑定更新。
8. 注册器返回 200（OK）。响应必须包含列举所有当前绑定的 Contact 头部字段值，每个 Contact 值必须带有 `expires` 参数，标明注册器选定的过期间隔。响应应当包含 Date 头部字段。

## 11 查询能力（Querying for Capabilities）

SIP 方法 OPTIONS 允许一个 UA 查询另一 UA 或代理服务器的能力，使客户端能够在不「振铃」对方的情况下了解其支持的方法、内容类型、扩展、编解码器等信息。例如，客户端在 INVITE 中插入 Require 列出一个不确定目的 UAS 是否支持的选项之前，可以先用 OPTIONS 查询目的 UAS，看该选项是否会出现在响应的 Supported 头部字段中。所有 UA 必须支持 OPTIONS 方法。

OPTIONS 请求的目标由 Request-URI 标识，它可以是另一个 UA 或某台 SIP 服务器。若 OPTIONS 是发给代理服务器的，则 Request-URI 不带 user 部分，设置方式与 REGISTER 类似。

另外，收到 Max-Forwards 为 0 的 OPTIONS 请求的服务器，可以不论 Request-URI 为何都应答该请求。

> 这一行为在 HTTP/1.1 中很常见。它可用作「traceroute」功能：通过发送一系列 Max-Forwards 递增的 OPTIONS 请求，逐跳检查各服务器的能力。

与一般 UA 行为相同，若 OPTIONS 没有得到响应，事务层可以返回超时错误，这可能表示目标不可达因而不可用。OPTIONS 请求可以作为已建立对话的一部分发送，用以查询对端在后续对话中可能用到的能力。

### 11.1 构造 OPTIONS 请求

OPTIONS 请求按第 8.1.1 节的 SIP 请求标准规则构造。OPTIONS 中可以出现 Contact 头部字段。应当包含 Accept 头部字段，指明 UAC 希望在响应中收到的消息体类型——通常设为描述 UA 媒体能力的格式，如 SDP（`application/sdp`）。

OPTIONS 请求的响应被假定其作用域限于原请求中的 Request-URI。不过，只有当 OPTIONS 是作为已建立对话的一部分发送时，才能保证后续请求会由生成该 OPTIONS 响应的那台服务器接收到。

OPTIONS 请求示例：

```
OPTIONS sip:carol@chicago.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKhjhs8ass877
Max-Forwards: 70
To: <sip:carol@chicago.com>
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 63104 OPTIONS
Contact: <sip:alice@pc33.atlanta.com>
Accept: application/sdp
Content-Length: 0
```

### 11.2 处理 OPTIONS 请求

对 OPTIONS 的响应按第 8.2.6 节的 SIP 响应标准规则构造。所选响应码必须与该请求若是 INVITE 时应选的码相同——即 UAS 可以接受呼叫时返回 200（OK），UAS 忙时返回 486（Busy Here），等等。这使得 OPTIONS 可用于判定 UAS 的基本状态，从而预示 UAS 是否会接受 INVITE。

在对话内收到的 OPTIONS 请求会生成一个与对话外构造完全相同的 200（OK）响应，并且对对话没有任何影响。

由于代理处理 OPTIONS 与 INVITE 的方式不同，该用法存在限制：分叉的 INVITE 可以返回多个 200（OK），而分叉的 OPTIONS 只会得到单个 200（OK)，因为代理按 non-INVITE 处理方式对待它（规范性细节见第 16.7 节）。

- 若 OPTIONS 的响应由代理服务器生成，代理返回列出自身能力的 200（OK），且响应不含消息体。
- 对 OPTIONS 的 200（OK）响应中，应当存在 Allow、Accept、Accept-Encoding、Accept-Language 和 Supported 头部字段。若响应由代理生成，应当省略 Allow（因为代理与方法无关，Allow 会有歧义）。
- 200（OK）响应中可以出现 Contact 头部字段，其语义与 3xx 响应中的相同（即列出可联系到该用户的若干替代名称与方式）。可以存在 Warning 头部字段。
- 可以发送消息体，其类型由 OPTIONS 请求中的 Accept 头部字段决定（无 Accept 时默认为 `application/sdp`）。若这些类型中包含可描述媒体能力的类型，UAS 应当为此在响应中包含消息体。`application/sdp` 情形下该消息体的构造细节见 [13]。

UAS 生成的 OPTIONS 响应示例（对应第 11.1 节的请求）：

```
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKhjhs8ass877
     ;received=192.0.2.4
To: <sip:carol@chicago.com>;tag=93810874
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 63104 OPTIONS
Contact: <sip:carol@chicago.com>
Contact: <mailto:carol@chicago.com>
Allow: INVITE, ACK, CANCEL, OPTIONS, BYE
Accept: application/sdp
Accept-Encoding: gzip
Accept-Language: en
Supported: foo
Content-Type: application/sdp
Content-Length: 274

(SDP not shown)
```

## 12 对话（Dialogs）

对话是用户代理的关键概念。它代表两个用户代理之间持续一段时间的点对点 SIP 关系，便于用户代理之间的消息排序与请求的正确路由，也是解释 SIP 消息的上下文。第 8 章讨论了对话之外、与方法无关的 UA 处理；本章讨论如何用那些请求与响应构造对话，以及后续请求与响应如何在对话内发送。

每个 UA 用一个对话 ID（dialog ID）标识对话，它由 Call-ID 取值、一个本地 tag 和一个远端 tag 组成。各 UA 的对话 ID 并不相同：一方 UA 的本地 tag 等于对端 UA 的远端 tag。tag 是便于生成唯一对话 ID 的不透明令牌。

对话 ID 也与所有响应、以及 To 字段带 tag 的任何请求相关联。计算消息对话 ID 的规则取决于该元素是 UAC 还是 UAS：

| 角色 | Call-ID | remote tag | local tag |
|------|---------|-----------|-----------|
| UAC | 消息的 Call-ID | 消息 To 字段中的 tag | 消息 From 字段中的 tag |
| UAS | 消息的 Call-ID | 消息 From 字段中的 tag | 消息 To 字段中的 tag |

（上述规则对请求与响应同样适用。）

对话包含对话内进一步传输消息所需的若干状态：对话 ID、本地序列号（用于对本 UA 发往对端的请求排序）、远端序列号（用于对对端发来的请求排序）、本地 URI、远端 URI、远端目标（remote target）、名为 secure 的布尔标志，以及作为有序 URI 列表的路由集（即向对端发送请求必须经过的服务器列表）。对话还可以处于 early（早期）状态——由临时响应创建时进入；当 2xx 最终响应到达时转入 confirmed（已确认）状态。若收到其他响应或根本没有响应到达，早期对话即终止。

### 12.1 对话的创建

对话通过针对特定方法请求生成非失败响应而创建。本规范中，只有当请求为 INVITE 时，带 To tag 的 2xx 与 101–199 响应会建立对话。由非最终响应建立的对话处于「early」状态，称为早期对话（early dialog）。扩展可以定义其他创建对话的手段。第 13 章给出 INVITE 专有的更多细节；这里描述与方法无关的对话状态创建过程。UA 必须按下文给对话 ID 各成分赋值。

#### 12.1.1 UAS 行为

当 UAS 用能够建立对话的响应（如对 INVITE 的 2xx）应答请求时：

- UAS 必须把请求中所有 Record-Route 头部字段值复制进响应（包括其中的 URI、URI 参数以及任何 Record-Route 头部字段参数，无论 UAS 是否认识它们），并必须保持这些值的顺序。
- UAS 必须在响应中加入 Contact 头部字段，其中是 UAS 希望对话内后续请求联系它的地址（对 INVITE 的 2xx 而言也包括 ACK）。通常该 URI 的 host 部分是主机的 IP 地址或 FQDN。Contact 提供的 URI 必须是 SIP 或 SIPS URI。若发起对话的请求在其 Request-URI 中、或在最顶端 Record-Route 值中（若存在）、或在无 Record-Route 时的 Contact 字段中含 SIPS URI，则响应中的 Contact 必须是 SIPS URI。该 URI 应当具有全局作用域（即同一 URI 可用于本对话之外的消息）。同理，INVITE 的 Contact 中 URI 的作用域也不限于本对话，因此即使在本对话之外发给 UAC 的消息中也可以使用。

随后 UAS 构造对话状态，该状态必须在对话存续期内维护，取值规则如下：

| 状态成分 | 设置规则 |
|---------|---------|
| `secure` 标志 | 请求经 TLS 到达且 Request-URI 含 SIPS URI 时置为 TRUE |
| 路由集 | 必须设为请求中 Record-Route 头部字段的 URI 列表，按序保留全部 URI 参数；请求无 Record-Route 时设为空集。即使为空，该路由集也会覆盖本对话后续请求的任何已存在路由集 |
| 远端目标 | 必须设为请求 Contact 中的 URI |
| 远端序列号 | 必须设为请求 CSeq 中的序列号 |
| 本地序列号 | 必须为空 |
| 对话 ID 的 call identifier | 必须设为请求的 Call-ID |
| 对话 ID 的 local tag | 必须设为 UAS 对该请求响应中 To 字段的 tag（响应总是含 tag） |
| 对话 ID 的 remote tag | 必须设为请求 From 字段的 tag |
| 远端 URI / 本地 URI | 远端 URI 必须设为 From 中的 URI；本地 URI 必须设为 To 中的 URI |

UAS 必须准备好接收 From 字段不带 tag 的请求，此时 tag 视为 null 值（为与不强制 From tag 的 RFC 2543 保持向后兼容）。

#### 12.1.2 UAC 行为

UAC 发送能够建立对话的请求（如 INVITE）时，必须在请求的 Contact 头部字段中提供一个具有全局作用的 SIP 或 SIPS URI。若请求的 Request-URI 或最顶端 Route 头部字段值是 SIPS URI，则 Contact 必须包含 SIPS URI。

UAC 收到建立对话的响应时构造对话状态（该状态必须在对话存续期内维护）：

| 状态成分 | 设置规则 |
|---------|---------|
| `secure` 标志 | 请求经 TLS 发送且 Request-URI 含 SIPS URI 时置为 TRUE |
| 路由集 | 必须设为响应中 Record-Route 的 URI 列表，按逆序保留全部参数；响应无 Record-Route 时设为空集。即使为空也覆盖后续请求的任何已存在路由集 |
| 远端目标 | 必须设为响应 Contact 中的 URI |
| 本地序列号 | 必须设为请求 CSeq 中的序列号 |
| 远端序列号 | 必须为空（当远端 UA 在对话内发请求时才建立） |
| call identifier | 必须设为请求的 Call-ID |
| local tag | 必须设为请求 From 字段的 tag |
| remote tag | 必须设为响应 To 字段的 tag |
| 远端 URI / 本地 URI | 远端 URI 必须设为 To 中的 URI；本地 URI 必须设为 From 中的 URI |

UAC 必须准备好接收 To 字段不带 tag 的响应，此时 tag 视为 null（向后兼容不强制 To tag 的 RFC 2543）。

### 12.2 对话内的请求

两个 UA 建立对话后，任一方都可以在对话内按需发起新事务。发送请求的 UA 在该事务中充当 UAC，接收请求的 UA 充当 UAS——注意这可能与建立对话那次事务中的角色不同。

对话内的请求可以包含 Record-Route 与 Contact 头部字段；但这些请求不会修改对话的路由集，尽管它们可能修改远端目标 URI。确切地说：非目标刷新请求不修改对话的远端目标 URI，目标刷新请求会修改。对以 INVITE 建立的对话，本规范定义的唯一目标刷新请求是 re-INVITE（见第 14 章）；其他扩展可以为以其他方式建立的对话定义不同的目标刷新请求。

> 注意：ACK 不是目标刷新请求。

目标刷新请求只更新对话的远端目标 URI，不更新由 Record-Route 形成的路由集。更新后者会与符合 RFC 2543 的系统产生严重的向后兼容问题。

#### 12.2.1 UAC 行为

##### 12.2.1.1 生成请求

对话内的请求大量使用对话所存状态的各成分来构造：

- 请求 To 字段的 URI 必须设为对话状态中的远端 URI；To 头部字段的 tag 必须设为对话 ID 的远端 tag。
- 请求的 From URI 必须设为对话状态中的本地 URI；From 头部字段的 tag 必须设为对话 ID 的本地 tag。
- 若远端或本地 tag 为 null，则必须分别从 To 或 From 头部字段中省略 tag 参数。

> 在后续请求中回显原请求 To/From 的 URI，是为了与用 URI 标识对话的 RFC 2543 保持向后兼容。本规范只用 tag 标识对话。预计本规范后续版本会废弃「对话中段请求必须回显原始 To 与 From URI」这一要求。

- 请求的 Call-ID 必须设为对话的 Call-ID。
- 对话内的请求必须在每个方向上包含严格单调递增且连续的 CSeq 序列号（每次加一）——ACK 与 CANCEL 除外，它们的号码等于被确认或被取消的那个请求。因此：本地序列号非空时必须加一并放入 CSeq 头部字段；本地序列号为空时，必须按第 8.1.1.5 节的指南选择初值。CSeq 中的方法必须与请求方法一致。
  > 以 32 位长度计，客户端在单次呼叫内每秒生成一个请求，可持续约 136 年才需要回绕。序列号初值应选得使同一呼叫内的后续请求不会回绕。非零初值允许客户端使用基于时间的初始序列号，例如取 32 位秒时钟的最高 31 位。

Request-URI 与 Route 的构造（UAC 使用远端目标与路由集）：

1. 路由集为空：UAC 必须把远端目标 URI 放入 Request-URI，且不得添加 Route 头部字段。
2. 路由集非空且第一个 URI 含 `lr` 参数（见第 19.1.1 节）：UAC 必须把远端目标 URI 放入 Request-URI，并必须包含一个按序列出路由集各值（含所有参数）的 Route 头部字段。
3. 路由集非空且第一个 URI 不含 `lr` 参数：UAC 必须把路由集的第一个 URI 放入 Request-URI（剥离 Request-URI 中不允许的参数）；必须添加一个按序包含其余路由集各值（含所有参数）的 Route 头部字段；然后必须把远端目标 URI 作为最后一个值放入 Route。

例如远端目标为 `sip:user@remoteua`，路由集为 `<sip:proxy1>,<sip:proxy2>,<sip:proxy3;lr>,<sip:proxy4>` 时，请求形如：

```
METHOD sip:proxy1
Route: <sip:proxy2>,<sip:proxy3;lr>,<sip:proxy4>,<sip:user@remoteua>
```

> 若路由集第一个 URI 不含 `lr` 参数，说明该代理不理解本文档描述的路由机制，会按 RFC 2543 行事——转发消息时用收到的第一个 Route 值替换 Request-URI。把 Request-URI 放到 Route 末尾可以使其信息在穿过严格路由器时被保留下来（当请求到达宽松路由器时会被还原回 Request-URI）。

- UAC 应当在对话内的任何目标刷新请求中包含 Contact 头部字段；除非有必要变更，该 URI 应当与对话内先前请求所用的相同。若 `secure` 标志为真，该 URI 必须是 SIPS URI。如第 12.2.2 节所述，目标刷新请求中的 Contact 会更新远端目标 URI，从而允许 UA 在对话期间地址变化时提供新的联系地址。但非目标刷新请求不会影响该对话的远端目标 URI。
- 请求其余部分按第 8.1.1 节构造。构造完成后，按对话外请求相同的程序（第 8.1.2 节）计算服务器地址并发送。
  > 第 8.1.2 节的程序通常会把请求发往最顶端 Route 值所指示的地址（若无 Route 则为 Request-URI）；在一定限制下，它也允许把请求发往替代地址（例如未出现在路由集中的默认出口代理）。

##### 12.2.1.2 处理响应

UAC 从事务层收到该请求的响应。若客户端事务返回超时，按 408（Request Timeout）处理。

UAC 对对话内发送的请求收到 3xx 响应时的行为，与该请求在对话外发送时相同（见第 8.1.3.4 节）。但注意：当 UAC 尝试替代位置时，仍使用该对话的路由集来构造请求的 Route 头部。

- UAC 收到目标刷新请求的 2xx 响应时，必须用该响应 Contact 头部字段中的 URI（若存在）替换对话的远端目标 URI。
- 若对话内请求的响应是 481（Call/Transaction Does Not Exist）或 408（Request Timeout），UAC 应当终止该对话。若该请求完全没收到响应（客户端事务会就超时通知 TU），UAC 也应当终止对话。
  > 对 INVITE 发起的对话，终止对话即发送 BYE。

#### 12.2.2 UAS 行为

对话内发送的请求与其他请求一样是原子的：UAS 接受某请求，则与其关联的所有状态变更全部执行；拒绝则一个都不执行。（注意某些请求，如 INVITE，会影响多份状态。）

UAS 从事务层收到请求后：

- 若请求的 To 头部字段有 tag，UAS 核心计算该请求对应的对话标识并与现有对话比较。若匹配，这是对中段请求：UAS 先应用第 8.2 节所述与对话外请求相同的处理规则。
- 若请求的 To 有 tag，但对话标识与任何现有对话都不匹配：可能是 UAS 曾崩溃并重启；或收到的本是另一个（可能已失效）UAS 的请求（UAS 可以构造 To tag，以便识别该 tag 属于它正在为之提供恢复的某个 UAS）；也可能是请求被单纯误路由。基于 To tag，UAS 可以接受或拒绝该请求。对可接受的 To tag 选择接受可提供健壮性，使对话即使经历崩溃也能延续。希望支持该能力的 UA 必须考虑若干问题，例如即使跨重启也要保证 CSeq 序列号单调递增、重建路由集、接受越界的 RTP 时间戳与序列号。
- 若 UAS 因不愿重建对话而决定拒绝，必须以 481（Call/Transaction Does Not Exist）响应并交给服务器事务。

完全不改变对话状态请求（例如 OPTIONS）可以在对话内收到，它们按在对话外收到一样处理。

远端序列号与顺序检查：

- 远端序列号为空时，必须设为请求 CSeq 中的序列号。
- 远端序列号非空但请求序列号低于它 → 请求乱序，必须以 500（Server Internal Error）拒绝。
- 远端序列号非空且请求序列号高于它 → 请求有序。
- CSeq 序列号可以比远端序列号大于一以上。这不是错误情形，UAS 应当准备好接收并处理 CSeq 比上次收到的请求大于一以上的请求；此时 UAS 必须把远端序列号设为该请求 CSeq 中的序列号。
  > 若代理对 UAC 生成的请求发起挑战，UAC 必须携带凭证重新提交请求，重提交的请求会有新的 CSeq 编号。UAS 永远看不到第一个请求，因此会注意到 CSeq 编号空间中的跳号。这种跳号不代表任何错误。

当 UAS 收到目标刷新请求时，必须用该请求 Contact 头部字段中的 URI（若存在）替换对话的远端目标 URI。

### 12.3 对话的终止

无论方法为何，若对话之外的请求产生了非 2xx 的最终响应，则通过该请求的临时响应创建的所有早期对话都被终止。终止已确认对话的机制是方法特定的：本规范中由 BYE 方法终止会话及其关联的对话，细节见第 15 章。

## 13 发起会话（Initiating a Session）

### 13.1 概览

当 UAC 希望发起会话（音频、视频或游戏等）时，它构造一个 INVITE 请求。INVITE 请求要求服务器建立会话。该请求可能被代理转发，最终到达一个或多个可以接受邀请的 UAS。这些 UAS 常常需要询问用户是否接受邀请。经过一段时间后，UAS 可以通过发送 2xx 响应接受邀请（即建立会话）；若不接受，则视拒绝原因发送 3xx、4xx、5xx 或 6xx。在发出最终响应之前，UAS 还可以发送临时响应（1xx）告知 UAC 联系被叫用户的进展。

UAC 在可能收到一个或多个临时响应之后，会收到一个或多个 2xx，或一个非 2xx 的最终响应。由于 INVITE 的最终响应可能需要很长时间才能收到，INVITE 事务的可靠机制与其他请求（如 OPTIONS）不同。一旦收到最终响应，UAC 需要为每个最终响应发送 ACK。发送 ACK 的程序取决于响应类型：对 300–699 的最终响应，ACK 处理在事务层完成，遵循一套规则（见第 17 章）；对 2xx 响应，ACK 由 UAC 核心生成。

对 INVITE 的 2xx 响应既建立会话，也在发出 INVITE 的 UA 与生成该 2xx 的 UA 之间创建一个对话。因此当（因 INVITE 分叉）收到来自不同远端 UA 的多个 2xx 时，每个 2xx 都建立不同的对话，而这些对话同属一次呼叫。

支持 INVITE 的 UA 必须同时支持 ACK、CANCEL 与 BYE。

### 13.2 UAC 处理

#### 13.2.1 创建初始 INVITE

初始 INVITE 是对话之外的请求，其构造遵循第 8.1.1 节的程序；INVITE 的特殊之处还需额外处理：

- Allow 头部字段（第 20.5 节）应当出现在 INVITE 中，指示发送该 INVITE 的 UA 在对话存续期内、在该对话内可以调用哪些方法。例如能够接收对话内 INFO 请求 [34] 的 UA 应当在 Allow 中列出 INFO。
- Supported（第 20.37 节）应当出现在 INVITE 中，列举 UAC 理解的全部扩展。
- Accept（第 20.1 节）可以出现在 INVITE 中，指示该 UA 可接受哪些 Content-Type——既针对它收到的响应，也针对由该 INVITE 建立的对话内发给它的后续请求。Accept 在表明支持哪些会话描述格式时特别有用。
- UAC 可以添加 Expires（第 20.19 节）以限制邀请的有效期。若 Expires 指示的时间已到仍未收到 INVITE 的最终应答，UAC 核心应当按第 9 节为该 INVITE 生成 CANCEL。
- UAC 还可能希望添加 Subject（§20.36）、Organization（§20.25）、User-Agent（§20.41）等头部字段，它们都携带与 INVITE 相关的信息。
- UAC 可以选择为 INVITE 添加消息体。第 8.1.1.10 节讲述如何构造描述消息体所需的头部字段（Content-Type 等）。

offer/answer（要约/应答）模型：包含会话描述的消息体有特殊规则——其对应的 Content-Disposition 为 `session`。SIP 采用 offer/answer 模型：一个 UA 发送称为 offer 的会话描述，内含对会话的建议描述——期望的通信方式（音频、视频、游戏）、这些方式的参数（如编解码器类型），以及从应答者接收媒体的地址。另一个 UA 以称为 answer 的另一份会话描述回应，指明接受了哪些通信方式、适用于这些方式的参数，以及向要约者提供媒体的接收地址。

一次 offer/answer 交换处于某个对话的上下文中——若一个 SIP INVITE 产生多个对话，则每个对话各是一次独立的 offer/answer 交换。offer/answer 模型对「何时可以提出 offer 与 answer」定义了限制（例如一次 offer 进行中时不能提出新的 offer），这带来 offer 与 answer 可以出现在哪些 SIP 消息中的限制。本规范中，offer 与 answer 只能出现在 INVITE 请求、INVITE 响应和 ACK 中。

对初始 INVITE 事务，offer/answer 的进一步限制如下：

1. 初始 offer 必须在 INVITE 中；若不在，则必须在 UAS 回给 UAC 的第一条可靠非失败消息中（本规范里即最终 2xx 响应）。
2. 若初始 offer 在 INVITE 中，answer 必须在 UAS 回给 UAC 且与该 INVITE 相关联的可靠非失败消息中——本规范下只可能是该 INVITE 的最终 2xx 响应。完全相同的那份 answer 也可以放入 answer 之前发送的任何临时响应中。UAC 必须把它收到的第一份会话描述当作 answer，并必须忽略初始 INVITE 后续响应中的任何会话描述。
3. 若初始 offer 在 UAS 回给 UAC 的第一条可靠非失败消息中，answer 必须在该消息的确认中（本规范下即对 2xx 的 ACK）。
4. 在发送或收到第一个 offer 的 answer 之后，UAC 可以按该方法规定的规则在请求中生成后续 offer，但仅当它已收到此前所有 offer 的 answer，且没有发出过尚未收到 answer 的 offer。
5. UAS 一旦发送或收到了初始 offer 的 answer，就不得在对初始 INVITE 的任何响应中生成后续 offer。也就是说，仅依据本规范的 UAS 在初始事务完成之前永远不会生成后续 offer。

具体地，以上规则为只符合本规范的 UA 规定了两种交换方式：offer 在 INVITE 中、answer 在 2xx 中（也可同时以相同取值出现在 1xx 中）；或者 offer 在 2xx 中、answer 在 ACK 中。所有支持 INVITE 的用户代理必须支持这两种交换。

所有用户代理必须支持会话描述协议 SDP（RFC 2327 [1]）作为描述会话的手段，其用于构造 offer 与 answer 的方式必须遵循 [13] 定义的程序。

刚描述的 offer-answer 模型限制只适用于 Content-Disposition 值为 `session` 的消息体。因此 INVITE 与 ACK 同时含消息体是可能的（例如 INVITE 携带一张照片 `Content-Disposition: render`，ACK 携带会话描述 `Content-Disposition: session`）。若缺少 Content-Disposition 头部字段，`application/sdp` 的消息体隐含 disposition 为 `session`，其他内容类型隐含 `render`。

INVITE 创建完成后，UAC 按对话外请求发送程序（第 8 章）发送，这会构造一个最终负责发送请求并向 UAC 递交响应的客户端事务。

#### 13.2.2 处理 INVITE 响应

INVITE 交给 INVITE 客户端事务后，UAC 等待 INVITE 的响应。若 INVITE 客户端事务返回超时而非响应，TU 按收到 408（Request Timeout）处理（见第 8.1.3 节）。

- 13.2.2.1 1xx 响应：在一个或多个最终响应到达之前，可能到达零个、一个或多个临时响应。INVITE 的临时响应可以创建「早期对话」。若临时响应的 To 字段有 tag，且该响应的对话 ID 不匹配任何现有对话，则按第 12.1.2 节定义的 procedures 构造一个。只有在初始 INVITE 事务完成之前 UAC 需要在对话内向对端发请求时，才需要这个早期对话。临时响应中出现的头部字段，其有效期覆盖对话处于 early 状态的期间（例如临时响应中的 Allow 表示处于早期状态期间该对话内可用的方法）。
- 13.2.2.2 3xx 响应：3xx 可以包含一个或多个 Contact 值，给出被叫可能可达的新地址。视 3xx 的状态码（见第 21.3 节），UAC 可以选择尝试这些新地址。
- 13.2.2.3 4xx/5xx/6xx 响应：INVITE 只会收到单个非 2xx 最终响应。这些响应可以包含一个 Contact 值，指示何处可以找到关于该错误的附加信息。后续的最终响应（仅在错误条件下才会到达）必须忽略。收到非 2xx 最终响应时，所有早期对话视为已终止。UAC 核心在收到非 2xx 最终响应后即认为 INVITE 事务完成；对该响应的 ACK 生成由 INVITE 客户端事务负责（见第 17 章）。
- 13.2.2.4 2xx 响应：由于代理分叉，单个 INVITE 可能在 UAC 处收到多个 2xx。各响应以 To 头部字段中的 tag 参数区分，每个都代表一个独立的、具有不同对话标识的对话。
  - 若 2xx 中的对话标识与现有对话匹配，该对话必须转入 confirmed 状态，且必须基于该 2xx、用第 12.2.1.2 节（原文如此，实指 §12.1.2 的路由集计算规则）重新计算路由集。否则必须按第 12.1.2 节的程序构造一个处于 confirmed 状态的新对话。
  - 注意：唯一被重算的状态是路由集。其他状态（如对话内已发送的最大远端/本地序列号）不重算。只重算路由集是为向后兼容——RFC 2543 不强制在 1xx 中镜像 Record-Route，只要求 2xx。但我们不能更新对话的全部状态，因为早期对话期间可能已发送过对话内请求（例如修改了序列号）。
  - UAC 核心必须为从事务层收到的每个 2xx 生成 ACK。ACK 的头部字段构造方式与对话内任何其他请求相同（见第 12 章），但 CSeq 及认证相关头部除外：CSeq 的序列号必须与被确认的 INVITE 相同，而 CSeq 的方法必须是 ACK。ACK 必须包含与 INVITE 相同的凭证。若 2xx 含 offer（依上述规则判定），ACK 必须在消息体中携带 answer。若 2xx 中的 offer 不可接受，UAC 核心必须在 ACK 中生成一份合法的 answer，然后立即发送 BYE。
  - ACK 构造完成后，用 [4] 的程序确定目的地址、端口与传输。但该请求是直接交给传输层发送，而不是交给客户端事务——因为 ACK 的重传由 UAC 核心处理，而非事务层处理。每当触发该 ACK 的那个 2xx 最终响应的重传到达时，必须把 ACK 再交给客户端传输一次。
  - UAC 核心在收到第一个 2xx 之后 `64*T1` 秒即认为 INVITE 事务完成；此时所有尚未转入已建立对话的早期对话都被终止。一旦 UAC 核心认为 INVITE 事务完成，就不再预期有新的 2xx 到达。
  - 若在对某个 2xx 应答 ACK 之后 UAC 不愿继续该对话，则必须按第 15 章发送 BYE 终止该对话。

### 13.3 UAS 处理

#### 13.3.1 处理 INVITE

UAS 核心从事务层收到 INVITE，首先执行第 8.2 节的请求处理程序（对话内外请求都适用）。假定这些步骤完成后尚未生成响应，UAS 核心再执行以下附加步骤：

1. 若该 INVITE 含 Expires 头部字段，UAS 核心按字段值秒数设一个定时器；定时器触发即认为邀请过期。若在 UAS 生成最终响应之前邀请过期，应当生成 487（Request Terminated）。
2. 若这是对中段请求，先应用第 12.2.2 节所述与方法无关的处理；它还可能修改会话，细节见第 14 章。
3. 若请求的 To 有 tag 但对话标识与任何现有对话都不匹配，UAS 可能曾崩溃重启，或收到的是另一个（可能已失效）UAS 的请求；第 12.2.2 节给出该情形下达成健壮行为的指南。

其后的处理假定该 INVITE 位于对话之外，即用于建立新会话。

INVITE 可以包含会话描述，此时 UAS 收到的是该会话的一份 offer。即便 INVITE 在对话之外，用户也可能已经是该会话的参与者（当多个其他参与方把同一用户邀请进同一个组播会议时会发生）。如有需要，UAS 可以使用会话描述内的标识符检测这种重复，例如 SDP 的 origin（o）字段就包含会话 ID 与版本号。若用户已是该会话成员且会话描述中的会话参数未变化，UAS 可以静默接受该 INVITE（即不提示用户直接发 2xx）。

若 INVITE 不含会话描述，则 UAS 是被要求参与一个会话，且 UAC 已要求由 UAS 提供该会话的 offer。UAS 必须在它回给 UAC 的第一条可靠非失败消息中提供该 offer（本规范下即对 INVITE 的 2xx）。

UAS 可以指示进展、接受、重定向或拒绝该邀请；所有这些情形都按第 8.2.6 节的程序构造响应。

- 13.3.1.1 指示进展（Progress）：若 UAS 无法立即应答邀请，它可以选择向 UAC 指示某种进展（例如电话正在振铃）。这通过 101–199 之间的临时响应实现。这些临时响应会建立早期对话，因此除第 8.2.6 节之外还要遵循第 12.1.1 节的程序。UAS 可以发送任意多个临时响应，但每一个必须指示相同的对话 ID；不过这些临时响应不会被可靠投递。
若 UAS 需要较长时间才能应答 INVITE，它需要「续约」以防止代理取消该事务——当同一事务内两次响应之间出现 3 分钟间隔时，代理有权取消该事务。为防止取消，考虑到临时响应可能丢失，UAS 必须每分钟发送一个非 100 的临时响应。
  > 当用户被保持（hold），或与允许「未接听也能通话」的 PSTN 系统互通时，INVITE 事务可以持续很长时间；后者在交互式语音应答（IVR）系统中很常见。
- 13.3.1.2 INVITE 被重定向：UAS 决定重定向呼叫时发送 3xx。300（Multiple Choices）、301（Moved Permanently）或 302（Moved Temporarily）应当包含一个 Contact 头部字段，内含一个或多个待尝试的新地址 URI。响应交给 INVITE 服务器事务，由其处理重传。
- 13.3.1.3 INVITE 被拒绝：常见情形是被叫当前在其端系统上不愿意或不能够再接听更多呼叫，此时应当返回 486（Busy Here）。若 UAS 知道没有任何其他端系统能接受本次呼叫，则应当改发 600（Busy Everywhere）；不过 UAS 通常难以知晓这一点，因此该响应一般不会被使用。响应交给 INVITE 服务器事务处理重传。
  UAS 拒绝 INVITE 中的 offer 时应当返回 488（Not Acceptable Here），并应当在 Warning 中说明拒绝该 offer 的原因。
- 13.3.1.4 INVITE 被接受：UAS 核心生成 2xx。该响应建立对话，因此除第 8.2.6 节外还要遵循第 12.1.1 节程序。
  对 INVITE 的 2xx 应当包含 Allow 与 Supported，可以包含 Accept。带上这些字段可使 UAC 无需探测即可得知 UAS 在整个呼叫期间支持的特性与扩展。
  若 INVITE 含 offer 且 UAS 尚未发出 answer，则 2xx 必须含 answer；若 INVITE 不含 offer，且 UAS 尚未发出 offer，则 2xx 必须含 offer。
响应构造完成后交给 INVITE 服务器事务。但注意：INVITE 服务器事务在收到并最终响应、交给传输层后即被销毁，因此必须周期性地把该响应直接交给传输层，直到 ACK 到达。2xx 交给传输层的间隔从 T1 秒开始，每次重传加倍，直到 T2 秒（T1、T2 定义见第 17 章）。收到该响应的 ACK 后停止重传，且不论响应用何种传输协议发送都如此。
  > 由于 2xx 是端到端重传的，UAS 与 UAC 之间可能存在 UDP 跳；为确保跨这些跳的可靠投递，即使 UAS 侧的传输本身可靠，响应也要周期重传。
  若服务器在 `64*T1` 秒内重传 2xx 仍未收到 ACK，对话已被确认，但应当终止会话——即按第 15 节所述用 BYE 完成。

## 14 修改已有会话（Modifying an Existing Session）

成功的 INVITE（第 13 章）同时建立两个用户代理之间的对话与一个会话（用 offer-answer 模型）。第 12 章说明如何用目标刷新请求修改已有对话（例如改变远端目标 URI）；本节说明如何修改会话本身——可以改变地址或端口、增加媒体流、删除媒体流等。实现方式是在建立该会话的同一个对话内发送一个新的 INVITE 请求。在已有对话内发送的 INVITE 称为 re-INVITE。

> 注意：一次 re-INVITE 可以同时修改对话和会话参数。主叫方与被叫方都可以修改已有会话。

UA 检测到媒体故障后的行为属于本地政策。然而不建议自动生成 re-INVITE 或 BYE，以免在网络拥塞时进一步淹没网络。无论如何，若确实自动发送这些消息，应当在一段随机化的间隔之后再发。

> 上段指的是自动生成的 BYE 与 re-INVITE。若用户在媒体故障时挂机，UA 就是照常发送 BYE。

### 14.1 UAC 行为

适用于 INVITE 中会话描述的同一 offer-answer 模型（第 13.2.1 节）也适用于 re-INVITE。因此想增加媒体流的 UAC 会创建一份含该媒体流的新 offer，并在 INVITE 请求中发给对端。重要的是：发送的是会话的完整描述而非增量变更。这支持各元素中的无状态会话处理，也支持故障切换与恢复能力。

当然，UAC 可以发送不含会话描述的 re-INVITE，此时对该 re-INVITE 的第一条可靠非失败响应将携带 offer（本规范下即 2xx）。若会话描述格式支持版本号，要约方应当指明会话描述版本已改变。

re-INVITE 的 To、From、Call-ID、CSeq 与 Request-URI 按第 12 章所述、已有对话内常规请求的相同规则设置。

UAC 可以选择不在 re-INVITE 中添加 Alert-Info 头部字段或 Content-Disposition 为 `alert` 的消息体，因为 UAS 收到 re-INVITE 时通常不会提示用户。

与可以分叉的 INVITE 不同，re-INVITE 永不分叉，因此最多只产生一个最终响应。原因在于 re-INVITE 的 Request-URI 标识的是与之建立对话的那个 UA 实例，而不是用户的 AOR。

UAC 不得在对话内、当任一方向上仍有 INVITE 事务进行中时再发起新的 INVITE 事务：

1. 若存在进行中的 INVITE 客户端事务，TU 必须等到该事务进入 completed 或 terminated 状态后才能发起新的 INVITE。
2. 若存在进行中的 INVITE 服务器事务，TU 必须等到该事务进入 confirmed 或 terminated 状态后才能发起新的 INVITE。

不过，UA 在 INVITE 事务进行中可以发起常规事务，也可以在常规事务进行中发起 INVITE 事务。

- 若 UA 收到 re-INVITE 的非 2xx 最终响应，会话参数必须保持不变，如同从未发出该 re-INVITE。如第 12.2.1.2 节所述，若该非 2xx 是 481 或 408，或 re-INVITE 完全未收到响应（即客户端事务返回超时），UAC 将终止对话。
- 若 UAC 收到 re-INVITE 的 491 响应，应当启动一个定时器，其值 T 按如下选取：
  1. 若 UAC 是对话 ID 中 Call-ID 的拥有者（即由它生成的值），T 取 2.1～4 秒之间的随机值（以 10ms 为粒度）；
  2. 若不是，T 取 0～2 秒之间的随机值（以 10ms 为粒度）。
  定时器触发时，若 UAC 仍希望该会话修改生效，应当再次尝试该 re-INVITE（例如若呼叫已被 BYE 挂断，就不再尝试）。
- re-INVITE 的发送规则，以及为 re-INVITE 的 2xx 生成 ACK 的规则，与初始 INVITE（第 13.2.1 节）相同。

### 14.2 UAS 行为

第 13.3.1 节描述了如何区分收到的 re-INVITE 与初始 INVITE，以及如何处理已有对话上的 re-INVITE。

- UAS 若在同一对话上、尚未对 CSeq 较小的第一个 INVITE 发送最终响应之前就收到第二个 INVITE，必须对第二个 INVITE 返回 500（Server Internal Error），且必须包含一个 Retry-After 头部字段，其值为 0～10 秒之间的随机数。
- UAS 若在某对话上收到 INVITE，而它自己在该对话上发出的 INVITE 仍在进行中，必须对收到的 INVITE 返回 491（Request Pending）。
- UA 若收到已有对话上的 re-INVITE，必须检查会话描述中的版本标识符；若无版本标识符，则检查会话描述内容是否变化。若已变化，UAS 必须相应调整会话参数（可能先征询用户确认）。
  > 会话描述的版本化可用于迁就新加入会议的成员的能力、增删媒体、或从单播改为组播会议。
- 若新的会话描述不可接受，UAS 可以通过为 re-INVITE 返回 488（Not Acceptable Here）来拒绝它；该响应应当包含 Warning。
- 若 UAS 生成了 2xx 却始终未收到 ACK，应当生成 BYE 以终止对话。
- UAS 可以选择不为 re-INVITE 生成 180（Ringing），因为 UAC 通常不会把该信息呈现给用户；同理 UAS 可以不在 re-INVITE 的响应中使用 Alert-Info 或 Content-Disposition 为 `alert` 的消息体。
- 当 UAS 因 INVITE 未含 offer 而需在 2xx 中提供 offer 时，应当好像自己在发起一次全新呼叫那样构造该 offer，同时受「更新已有会话的 offer」这一约束（SDP 情形见 [13]）。具体说，应当包含 UA 愿意支持的尽可能多的媒体格式与媒体类型。UAS 必须确保该会话描述与其先前会话描述在媒体格式、传输或其他需要对端支持的参数上有重叠，以避免对端拒绝该描述。然而若该描述确实无法被 UAC 接受，UAC 应当生成带有合法会话描述的 answer，然后发送 BYE 终止会话。

## 15 终止会话（Terminating a Session）

本节描述终止由 SIP 建立的会话的程序。会话状态与对话状态紧密相关。用 INVITE 发起会话时，来自不同 UAS 的每一个 1xx 或 2xx 响应都会创建一个对话；若该响应还完成了 offer/answer 交换，它同时创建一个会话。因此每个会话都「关联」到单个对话——即导致其创建的那个对话。

- 若初始 INVITE 产生非 2xx 最终响应，则终止该请求的响应所创建的所有会话与所有对话；并且由于事务就此完成，它还会阻止该 INVITE 再产生新的会话。
- BYE 用于终止某个特定的会话或尝试中的会话，具体指该对话另一侧与对端 UA 之间的那个会话。当某对话上收到 BYE 时，与该对话关联的任何会话应当终止。UA 不得在对话之外发送 BYE。
- 主叫方的 UA 可以对 confirmed 或 early 对话发送 BYE；被叫方的 UA 可以在 confirmed 对话上发送 BYE，但不得在 early 对话上发送 BYE。
- 然而，被叫方的 UA 在收到自己 2xx 的 ACK 之前、或服务器事务超时之前，不得在已确认对话上发送 BYE。
- 若没有 SIP 扩展为该对话定义其他应用层状态，BYE 也会终止该对话。

非 2xx 最终响应对对话与会话的影响，使 CANCEL 的使用颇具吸引力：CANCEL 试图迫使 INVITE 产生非 2xx 响应（尤其是 487）。因此若 UAC 想彻底放弃本次呼叫尝试，可以发送 CANCEL。若 INVITE 最终仍产生了 2xx（说明 CANCEL 在途时有 UAS 接受了邀请），UAC 可以继续由任何 2xx 建立的会话，也可以用 BYE 终止它们。

> 「挂机（hanging up）」这一概念在 SIP 中并未明确定义，它属于某种特定（虽然很常见）的用户界面。通常用户挂机意味着：希望终止建立会话的尝试，并终止已创建的任何会话。对主叫方 UA 而言，这意味着若初始 INVITE 尚未产生最终响应就发 CANCEL，若已有最终响应则对所有已确认对话发 BYE。对被叫方 UA，通常意味着发 BYE——设想用户接听时已生成了 2xx，因此挂机将在收到 ACK 之后触发 BYE。这并不表示用户不能在收到 ACK 之前挂机，只是说他电话里的软件需要短暂保存状态以便正确清理。若某个 UI 允许用户在接听之前拒接呼叫，403（Forbidden）是合适的表达方式；按上述规则，此时不能发送 BYE。

### 15.1 用 BYE 请求终止会话

#### 15.1.1 UAC 行为

BYE 按第 12 章所述、与其他对话内请求相同的方式构造。构造完成后，UAC 核心创建一个新的 non-INVITE 客户端事务并把 BYE 交给它。

UAC 必须在把 BYE 交给客户端事务的那一刻就认为会话已终止（因而停止发送或监听媒体）。若 BYE 的响应是 481（Call/Transaction Does Not Exist）、408（Request Timeout），或 BYE 完全没有收到响应（客户端事务返回超时），UAC 必须认为会话与对话均已终止。

#### 15.1.2 UAS 行为

UAS 首先按第 8.2 节的通用 UAS 程序处理 BYE。UAS 核心收到 BYE 后检查它是否匹配现有对话：若不匹配，UAS 核心应当生成 481（Call/Transaction Does Not Exist）并交给服务器事务。

> 该规则意味着不带 tag 发送的 BYE 会被拒绝。这是相对 RFC 2543（允许不带 tag 的 BYE）的一处变更。

UAS 核心收到匹配已有对话的 BYE 时，必须按第 12.2.2 节的程序处理请求。完成后，UAS 应当终止该会话（并停止收发媒体）。唯一可以选择继续的情形是组播会话——即使对话另一方的参与方已终止其对会话的参与，本机仍可继续参与。无论是否结束对该会话的参与，UAS 核心必须为 BYE 生成 2xx 响应，并必须把它交给服务器事务发送。

UAS 必须仍然响应该对话上任何挂起的请求；建议对这些挂起请求生成 487（Request Terminated）。

## 16 代理行为（Proxy Behavior）

### 16.1 概览

SIP 代理是把 SIP 请求路由到用户代理服务器、把 SIP 响应路由到用户代理客户端的元素。一个请求在去往 UAS 的途中可能经过多个代理，每个都会做出路由决策、在转发给下一个元素之前修改请求。响应则按相反顺序经过同一组代理。

代理是 SIP 元素的一种逻辑角色。请求到达时，可充当代理的元素首先决定是否需要自己应答该请求——例如请求可能格式有误，或该元素在做代理之前需要向客户端索取凭证。该元素可以以任意合适的错误码应答；当它直接应答请求时，它扮演的是 UAS 角色，必须按第 8.2 节行事。

代理对每个新请求可以运行在有状态或无状态模式：

- 无状态代理是简单的转发元素：把每个请求向下游转发给由目标选择与路由决策确定的单个元素，把收到的每个响应简单地向上游转发；消息一旦转发即丢弃其信息。
- 有状态代理记住每个入请求、以及因处理该入请求而发出的各请求的信息（具体说是事务状态），并用这些状态影响后续相关消息的处理。有状态代理可以选择「分叉」请求，把它路由到多个目的地。任何被转发到一个以上位置的请求必须以有状态方式处理。

某些情形下，代理可以在使用有状态传输（如 TCP）转发请求时不必具备事务状态。例如只要消息中携带足够信息、以便能把响应沿请求到达的那同一连接转发下去，代理就可以在无事务状态下把一个请求从一条 TCP 连接转发到另一条。但在不同传输类型之间转发请求、且代理的 TU 必须在其中一种传输上主动保证可靠投递时，必须以事务有状态方式转发。

有状态代理在处理请求期间的任何时候可以转为无状态运行，只要它此前没有做过「一开始就不允许无状态」的事情（例如分叉、或生成 100 响应）。执行这种转换时，所有状态直接丢弃。代理不应发起 CANCEL 请求。

有状态与无状态处理的许多步骤是相同的。以下各小节以有状态代理视角撰写，最后一节专门指出无状态代理行为不同的地方。

### 16.2 有状态代理

处于有状态模式时，代理纯粹是一台 SIP 事务处理引擎，其行为用第 17 章定义的服务器与客户端事务来建模。有状态代理通过称为代理核心（proxy core）的高层处理组件，把一个服务器事务与一个或多个客户端事务关联起来（见图 3）。

```
            +--------------------+
            |                    | +---+
            |                    | | C |
            |                    | +---+
      +---+ |       Proxy        | +---+   CT = Client Transaction
      | S | |  "Higher" Layer    | | C |
      | T | |                    | | T |   ST = Server Transaction
      +---+ |                    | +---+
            |                    | +---+
            |                    | | C |
            |                    | +---+
            +--------------------+
```

**图 3：有状态代理模型**

入请求由服务器事务处理，交给代理核心；代理核心决定路由到哪里，选定一个或多个下一跳位置；每个下一跳的出站请求由各自关联的客户端事务处理；代理核心收集各客户端事务的响应，并据此向服务器事务发送响应。

有状态代理为每个新请求创建一个服务器事务；该请求的任何重传由该服务器事务按第 17 章处理。代理核心在「就该服务器事务发送立即临时响应（如 100 Trying）」这一点上必须表现得像 UAS（见第 8.2.6 节），因此有状态代理不应对 non-INVITE 请求生成 100（Trying）。

> 这是代理行为的模型，不是软件的模型。实现可以采用任何能复现该模型所定义外部行为的方式。

对所有新请求（包括方法未知的请求），准备代理该请求的元素必须：

1. 验证请求（§16.3）
2. 预处理路由信息（§16.4）
3. 确定请求目标（§16.5）
4. 向每个目标转发请求（§16.6）
5. 处理所有响应（§16.7）

### 16.3 请求验证（Request Validation）

元素在代理请求之前必须先验证消息合法性。合法消息必须通过下列检查：①合理的语法；②URI 方案；③Max-Forwards；④（可选）环路检测；⑤Proxy-Require；⑥Proxy-Authorization。任一检查失败，元素必须表现得像用户代理服务器（见第 8.2 节）并以错误码应答。

注意：代理不要求能检测合并请求（merged request），且不得把合并请求当作错误——接收这些请求的端点会按第 8.2.2.2 节解决合并。

① 合理语法检查：请求必须良构到足以由服务器事务处理；参与后续验证步骤与「请求转发」章节的那些成分必须良构。其他成分无论是否良构，应当被忽略并在转发时保持原样（例如元素不应因 Date 头部字段畸形而拒绝请求，也不应在转发前删除畸形的 Date）。本协议设计为可扩展，未来扩展可随时定义新方法与新头部字段；元素不得因请求含有它不了解的方法或头部字段而拒绝代理。

② URI 方案检查：若 Request-URI 的 URI 方案不被代理理解，代理应当以 416（Unsupported URI Scheme）拒绝请求。

③ Max-Forwards 检查：请求不含 Max-Forwards → 通过；含且值大于 0 → 通过；含且值为 0 → 元素不得转发该请求；若该请求是 OPTIONS，元素可以充当最终接收者并按第 11 章应答；否则必须返回 483（Too Many Hops）。

④ 可选的环路检测：元素可以在转发前检查转发环路。若请求中某个 Via 的 sent-by 值等于本代理在先前请求中填入的值，说明该请求曾被本元素转发过——它要么环路了，要么是在合法地螺形（spiral）穿过本元素。为判断是否环路，元素可以对该消息执行第 16.6 节第 8 步描述的 branch 参数计算，并与该 Via 中收到的 branch 参数比较：相同 → 已环路；不同 → 是螺形，继续处理。检测到环路时，元素可以返回 482（Loop Detected）。

⑤ Proxy-Require 检查：未来的协议扩展可能引入需要代理特殊处理的特性，端点会在用到这些特性的请求中带上 Proxy-Require，告诉代理：除非理解该特性否则不要处理该请求。若请求的 Proxy-Require（§20.29）含本元素不理解的一个或多个 option-tag，元素必须返回 420（Bad Extension），且响应必须包含 Unsupported（§20.40）头部字段，列出其不理解的那些 option-tag。

⑥ Proxy-Authorization 检查：若元素在转发请求前需要凭证，必须按第 22.3 节检查该请求；该节也定义了检查失败时必须做什么。

### 16.4 路由信息预处理（Route Information Preprocessing）

- 代理必须检查请求的 Request-URI。若 Request-URI 的值正是本代理此前放入某个 Record-Route 头部字段的值（见 §16.6 第 4 步），代理必须用 Route 头部字段中的最后一个值替换 Request-URI，并从 Route 中移除该值；然后必须按收到这份被修改后的请求继续处理。
  > 这只在向代理发请求的元素（可能是端点）是严格路由器时发生。收包时的这一重写是实现向后兼容所必需的，也让遵循本规范的元素能够在穿过严格路由代理时保留 Request-URI（见 §12.2.1.1）。该要求并不强制代理为识别自己先前放入 Record-Route 的 URI 而保存状态；代理只需在这些 URI 中放入足够信息，日后出现时能认出是它提供的即可。
- 若 Request-URI 含 `maddr` 参数，代理必须检查其值是否属于自己被配置负责的地址或域集合。若是，且请求是使用 Request-URI 中指示（显式或默认）的端口与传输收到的，代理必须剥离该 maddr 以及任何非默认的端口或传输参数，并仿佛这些值不存在一样继续处理。
  > 请求也可能带着匹配本代理的 maddr 但端口或传输与 URI 中指示的不同而到达；这样的请求需要用 URI 指示的端口与传输转发给本代理。
- 若 Route 头部字段的第一个值指示的是本代理，代理必须从请求中移除该值。

### 16.5 确定请求目标（Determining Request Targets）

接着代理计算请求的目标集合。该集合要么由请求内容预先确定，要么从抽象的位置服务获得。集合中每个目标都用一个 URI 表示。

1. 若 Request-URI 含 `maddr` 参数，必须把 Request-URI 作为唯一目标放入目标集合，并必须转到 §16.6。
2. 若 Request-URI 的域指示的是本元素不负责的域，必须把 Request-URI 作为唯一目标放入目标集合，并必须转到请求转发（§16.6）。
   > 代理收到非自己负责域的请求的情形很多，例如处理出站呼叫的防火墙代理（就像 HTTP 代理处理出站请求）。
3. 若目标集合未如上述被预先确定，说明本元素确实负责 Request-URI 中的域，此时元素可以使用任何其希望的机制决定请求发往何处——任何这类机制都可以建模为访问一个抽象的位置服务。该机制可能包括：从注册器建立的位置服务取信息、读取数据库、咨询 presence 服务器、使用其他协议，或干脆对 Request-URI 做算法替换。当访问注册器建立的位置服务时，必须先按第 10.3 节把 Request-URI 规范化，再用它作索引。这些机制的输出用于构造目标集合。
4. 若 Request-URI 提供的信息不足以让代理确定目标集合，应当返回 485（Ambiguous）响应，其中应当包含列出可尝试新地址 URI 的 Contact（例如对 `sip:John.Smith@company.com` 的 INVITE，当位置服务里有多个 John Smith 时即存在歧义）。细节见第 21.4.23 节。
5. 构造目标集合时，可以使用请求中的或关于请求的任何信息、以及元素的当前环境信息。例如可根据头部字段与消息体的内容或有无、请求到达的时刻、到达所用的接口、先前请求的失败、甚至元素当前的负载水平，构造出不同的集合。
6. 通过这些服务找到潜在目标时，把其 URI 加入目标集合。目标只能入集一次：若某目标 URI 已在集合中（按该 URI 类型的相等定义判断），不得再次加入。
7. 若原始请求的 Request-URI 并未指示本代理负责的资源，代理不得向目标集合添加额外目标。
   > 代理只有在对某 URI 负责时才能在转发过程中改变该请求的 Request-URI；若不负责任，它也就不会如下文所述在 3xx 或 416 响应上递归。
8. 若原始请求的 Request-URI 确实指示本代理负责的资源，代理在开始请求转发之后仍可以继续向集合添加目标，并可以利用转发处理期间获得的任何信息确定新目标（例如把 3xx 重定向响应中得到的 contact 并入目标集合）。若代理在构造目标集合时使用了动态信息源（例如咨询 SIP 注册器），则应当在整个请求处理期间持续监视该信息源，并在新的位置可用时应当将其加入目标集合；同样地，任何给定 URI 不得重复入集。
   > 只允许入集一次既减少不必要的网络流量，也在纳入重定向请求的 contact 时防止无限递归。
9. 例：一个极简位置服务是「空操作（no-op）」——目标 URI 等于入请求 URI，请求被发往某个特定的下一跳代理进一步处理。在 §16.6 第 6 步的请求转发中，该下一跳的身份（以 SIP 或 SIPS URI 表达）被插入为请求中最顶端的 Route 头部字段值。
10. 若 Request-URI 指示本代理上一个不存在的资源，代理必须返回 404（Not Found）。
11. 若执行完上述所有步骤后目标集合仍为空，代理必须返回错误响应，且应当是 480（Temporarily Unavailable）。

### 16.6 请求转发（Request Forwarding）

目标集合一旦非空，代理就可以开始转发请求。有状态代理可以按任意顺序处理该集合：可以串行处理多个目标（等一个客户端事务完成再启下一个），可以并行对所有目标启动客户端事务，也可以把集合任意分组、组间串行、组内并行。一种常用的排序机制是使用来自 Contact 头部字段的目标的 `qvalue` 参数（见 §20.10）：按 q 值从高到低处理，q 值相同的目标可以并行处理。

有状态代理必须具备这样一种机制：在响应陆续到达时维护目标集合，并把每个已转发请求的响应与原请求关联起来。在本模型中该机制称为响应上下文（response context），在转发第一个请求之前由代理层创建。

对每个目标，代理按下列 11 个步骤转发请求：①复制收到的请求 → ②更新 Request-URI → ③更新 Max-Forwards → ④可选添加 Record-Route 值 → ⑤可选添加额外头部字段 → ⑥后处理路由信息 → ⑦确定下一跳地址、端口与传输 → ⑧添加 Via 头部字段值 → ⑨必要时添加 Content-Length → ⑩转发新请求 → ⑪设置 Timer C。

① 复制请求：从所收请求的副本开始。副本初始必须包含入请求的全部头部字段；下文处理未提及的字段不得删除。副本应当保持入请求中的头部字段顺序；代理不得重排同名字段的值（见 §7.3.1）；代理不得添加、修改或删除消息体。
> 实际实现未必真的执行复制；主要要求是每个下一跳的处理都从同一份请求开始。

② Request-URI：副本起始行中的 Request-URI 必须被替换为该目标的 URI；若该 URI 含有 Request-URI 中不允许的参数，必须移除它们。
> 这正是代理角色的本质——代理借此把请求路由向目的地。某些情形下收到的 Request-URI 未加修改就被放入目标集合，对该目标而言上述替换实际上是空操作。

③ Max-Forwards：若副本含 Max-Forwards，代理必须将其值减一；若不含，代理必须添加一个，值应当为 70。（一些现存 UA 不会在请求中提供 Max-Forwards。）

④ Record-Route：若本代理希望留在该请求所建立（假定会建立）对话的后续请求路径上，它必须在副本中、任何已有 Record-Route 值之前插入一个 Record-Route 头部字段值，即使已存在 Route 头部字段。
- 建立对话的请求可能带有预置的 Route 头部字段。
- 若该请求已是对话的一部分，代理若希望留在该对话后续请求的路径上，应当插入 Record-Route 值。按第 12 章端点的正常操作，这些值不会影响端点所使用的路由集。
- 对已属于某对话的请求，代理若选择不插入 Record-Route 值，就能留在该路径上；但当某个曾失效的端点重建对话时，它会被移出路径。
- 代理可以向任何请求插入 Record-Route 值；若请求并不发起对话，端点会忽略该值（端点如何用 Record-Route 构造 Route 见第 12 章）。
- 路径上的每台代理独立决定是否添加 Record-Route——请求中存在 Record-Route 并不强迫本代理也添加值。
- 放入 Record-Route 的 URI 必须是 SIP 或 SIPS URI，且必须含 `lr` 参数（见 §19.1.1）。该 URI 对请求转发到的每个目的地可以不同。不应包含 transport 参数，除非代理确知后续请求路径上的下一个下游元素支持该传输（例如在私有网络中）。
  > 本代理提供的 URI 将由其他元素用于做路由决策，而代理一般无从知晓那个元素的能力，因此只能自我限制在 SIP 实现的强制成分之内：SIP URI 以及 TCP 或 UDP 传输。
- 放入 Record-Route 的 URI，在对其应用 [4] 的服务器定位程序时，必须能解析到插入它的元素（或合适的替代者），以便后续请求能到达同一 SIP 元素。若 Request-URI 含 SIPS URI，或（经第 6 步后处理之后的）最顶端 Route 值含 SIPS URI，则写入 Record-Route 的必须是 SIPS URI。此外，若请求不是经 TLS 收到的，代理必须插入 Record-Route 头部字段。类似地，收到 TLS 请求但生成的请求在 Request-URI 或（后处理后）最顶端 Route 值中不含 SIPS URI 的代理，必须插入一个非 SIPS 的 Record-Route。
  > 位于安全边界的代理必须在整个对话期间留在该边界上。
- 若写入 Record-Route 的 URI 在响应中回流经过时需要被重写，则该 URI 必须足够独特以便当时能够定位（请求可能螺形穿过本代理，导致添加多个 Record-Route 值）。第 16.7 节第 8 条推荐了一种使其足够独特的机制。
- 代理可以在 Record-Route 值中包含参数，这些参数会在某些响应（如对 INVITE 的 200（OK)）中被回显。此类参数可用于把状态保存在消息里而非保存在代理里。
- 若代理需要处于任何类型对话的路径上（例如跨越防火墙的对话），则对它不理解的方法的每个请求都应当添加 Record-Route 值，因为该方法可能具有对话语义。
（续 §16.6）

- 代理放入 Record-Route 的 URI 只在该事务（或其任一回）所创建的对话的生存期内有效。例如对话有状态的代理在对话终止后可以拒收 Request-URI 中带该值的后续请求。非对话有状态的代理自然没有「对话何时终止」的概念，但它可以在值中编码足够信息，以便与未来请求的对话标识比较，并可以拒绝不匹配该信息的请求。端点不得把从 Record-Route 获得的 URI 用于提供它的那次对话之外（端点如何使用 Record-Route 见第 12 章）。
- 某些要求代理观察对话内所有消息的业务可能需要记录路由，但它会拖慢处理并损害可扩展性，因此代理只应在特定业务确实需要时才 record-route。
- Record-Route 机制适用于任何发起对话的 SIP 请求。本规范中这样的请求只有 INVITE，但协议扩展可以定义其他方法。

⑤ 添加额外头部字段：此时代理可以向副本添加任何其他合适的头部字段。

⑥ 后处理路由信息：

- 代理可能有本地政策，要求请求在送达目的地之前必须访问某一组特定代理。代理必须确保这些代理都是宽松路由器（通常只有当它们处于同一管理域时才能确切知晓）。该组代理由一组 URI 表示（每个都含 `lr` 参数）。该集合必须被压入副本 Route 头部字段中、置于任何已有值之前；若 Route 头部字段不存在，则必须新增并携带该 URI 列表。
- 若本地政策只要求请求访问某一台特定代理，除了把 Route 值压入 Route 头部字段，还有一种替代做法：绕过下述第 10 步的转发逻辑，直接把请求发往那台代理的地址、端口与传输。但若请求已带 Route 头部字段，则只有在确知该下一跳代理是宽松路由器时才不得使用该替代方案。其他情形下可以用该方式，但从健壮性、灵活性、通用性与操作一致性考虑，更倾向于上述 Route 插入机制。此外，若 Request-URI 含 SIPS URI，与该代理通信必须使用 TLS。
- 若副本含 Route 头部字段，代理必须检查其第一个值中的 URI。若该 URI 不含 `lr` 参数，代理必须按如下修改副本：①把 Request-URI 作为最后一个值放入 Route；②然后把 Route 的第一个值放入 Request-URI 并从 Route 移除该值。
  > 把 Request-URI 追加到 Route 末尾，是让该 URI 信息穿过严格路由元素机制的一部分；把首个 Route 值「弹出」到 Request-URI，则是按严格路由元素期望的格式来组织消息（它自己的 URI 在 Request-URI，下一站在 Route 首值）。

⑦ 确定下一跳地址、端口与传输：

- 代理可以有本地政策，无论 Route 与 Request-URI 取值如何，都把请求发往某个特定的 IP 地址、端口与传输。除非代理确信该地址/端口/传输对应的服务器是宽松路由器，否则不得使用该政策。而且这种指定下一跳的机制不建议，应当改为按上文使用 Route 头部字段。若 Request-URI 含 SIPS URI，与该代理的通信必须使用 TLS。
- 在没有上述覆盖机制时，代理按如下应用 [4] 的程序决定发往何处：若代理已按第 6 步把请求改写成发给严格路由元素的形式，则必须把程序应用于 Request-URI；否则必须应用于 Route 头部字段的第一个值（若存在），无 Route 时应用于 Request-URI。程序会产出有序的 (address, port, transport) 三元组集合。无论用哪个 URI 作为输入，只要 Request-URI 指明 SIPS 资源，代理必须按输入 URI 为 SIPS URI 的方式执行 [4]。
- 如 [4] 所述，代理必须先尝试投递到集合中第一个三元组，并按序继续直到成功。对每个尝试过的三元组，代理必须按该三元组格式化消息，并按第 8–10 步用新的客户端事务发送请求。
- 由于每次尝试使用新的客户端事务，它代表一个新的 branch。因此第 8 步插入的 Via 中的 branch 参数必须对每次尝试都不同。
- 若客户端事务报告发送失败或其状态机超时，代理继续尝试该有序集合中的下一个地址。若集合耗尽，则该请求无法转发到目标集合中的这个元素：代理无需在响应上下文中放任何东西，但其余处理如同该目标元素返回了 408（Request Timeout）最终响应。

⑧ 添加 Via 头部字段值：代理必须在副本所有既有 Via 之前插入一个 Via 头部字段值，构造方式遵循第 8.1.1.7 节的同一指南。也就是说代理会计算自己的 branch 参数，它对该 branch 全局唯一并含有必需的魔术字。注意这意味着：同一个请求螺形或环路穿过某代理时，其 branch 参数会不同。

选择检测环路的代理在 branch 取值上还有额外约束：应当构造一个可由实现切分为两部分的 branch 参数——第一部分必须满足第 8.1.1.7 节的约束；第二部分用于环路检测、区分 loop 与 spiral。环路检测的做法是：验证请求回到本代理时，那些影响请求处理的字段是否发生了变化。该部分的值应当反映所有这些字段（包括任何 Route、Proxy-Require 与 Proxy-Authorization），以便请求被路由回来时若有字段变化，就被当作 spiral 而不是 loop（见 §16.3）。

> 常用做法是计算一个密码学哈希，输入包括：To tag、From tag、Call-ID、收到的请求的 Request-URI（翻译之前）、最顶端 Via、CSeq 中的序列号，以及可能存在的 Proxy-Require 与 Proxy-Authorization 头部字段。哈希算法由实现决定，但 MD5（RFC 1321 [35]）以十六进制表示是合理选择（token 中不允许使用 Base64）。

若代理希望检测环路，它提供的 "branch" 参数必须依赖于所有影响请求处理的信息，包括入站 Request-URI 以及影响请求准入或路由的任何头部字段——这样才能把环路请求与「路由参数在返回本服务器前已变化」的请求区分开。

请求方法不得被包含在 branch 参数的计算中。特别是 CANCEL 与（针对非 2xx 的）ACK 请求必须与其所取消或确认的对应请求具有相同的 branch 值——branch 参数被用于在服务器侧关联这些请求（见 §17.2.3 与 §9.2）。

⑨ 必要时添加 Content-Length：若请求将通过基于流的传输发往下一跳，而副本中没有 Content-Length，代理必须插入一个值正确的 Content-Length（见 §20.14）。

⑩ 转发请求：有状态代理必须按第 17.1 节为该请求创建新的客户端事务，并指示其用第 7 步确定的地址、端口与传输发送。

⑪ 设置 Timer C：为处理 INVITE 永远不产生最终响应的情形，TU 使用名为 Timer C 的定时器。代理 INVITE 请求时，必须为每个客户端事务设置 Timer C，且必须大于 3 分钟。该定时器如何随临时响应更新见 §16.7 第 2 条，触发后的处理见 §16.8。

### 16.7 响应处理（Response Processing）

元素收到响应时，首先尝试定位与之匹配的客户端事务（§17.1.3）。若未找到，元素必须按无状态代理处理该响应（即便它是通知型响应）；若匹配到，则交给该客户端事务。

> 转发那些找不到客户端事务（或更一般地，找不到曾发出关联请求的任何知识）的响应，可提高健壮性；特别是能保证对 INVITE 的「迟到」2xx 响应被正确转发。

当客户端事务把响应交给代理层时，必须执行下列处理：①找到合适的响应上下文 → ②针对临时响应更新 Timer C → ③移除最顶端 Via → ④把响应加入响应上下文 → ⑤检查该响应是否应当立即转发 → ⑥必要时从上下文中选出最佳最终响应。若在与该响应上下文关联的所有客户端事务都终止之后仍未转发任何最终响应，代理必须从已见过的响应中挑选并转发「最佳」响应。

对被转发的每个响应，必须再执行：⑦必要时聚合认证类头部字段值 → ⑧可选地重写 Record-Route 头部字段值 → ⑨转发响应 → ⑩生成必要的 CANCEL 请求。（注：每个请求很可能有多个响应被转发：至少包括每个临时响应和一个最终响应。）

① 找到上下文：代理用 §16.6 中描述的键，定位它在转发原始请求之前创建的「响应上下文」，后续步骤都在该上下文内进行。

② 针对临时响应更新 Timer C：对 INVITE 事务，若响应是状态码 101–199（即除 100 之外）的临时响应，代理必须重置该客户端事务的 Timer C。重置值可以不同，但必须大于 3 分钟。

③ Via：代理从响应中移除最顶端的 Via 头部字段值。若响应中不再有任何 Via 值，说明该响应本就是给本元素的，不得转发；本节余下的处理不再对该消息执行，而是改按 §8.1.3 的 UAC 处理规则（传输层处理已经完成）。例如元素按 §10 生成 CANCEL 请求时就会遇到此情形。

④ 把响应加入上下文：收到的最终响应会被存储在响应上下文中，直到该上下文关联的服务器事务上生成了某个最终响应。该响应可能成为返回到服务器事务的最佳最终响应的候选；即使未被选中，形成最佳响应时也可能需要用到它携带的信息。

- 若代理选择通过把 3xx 响应中的某些 contact 加入目标集合来对其递归，则必须在把响应加入响应上下文之前把它们从响应中移除。但若原始请求的 Request-URI 是 SIPS URI，代理不应递归到非 SIPS URI。若代理对 3xx 响应的所有 contact 都递归了，则不应把 resulting 的无 contact 响应加入响应上下文。
  > 先移除 contact 再加上下文，可防止上游下一个元素重试本代理已经尝试过的位置。
- 3xx 响应可以同时包含 SIP、SIPS 与非 SIP URI。代理可以只对 SIP 与 SIPS URI 递归，把其余的放入响应上下文，最终可能在最终响应中返回。
- 若代理收到的 Request-URI 方案为非 SIP 的请求返回了 416（Unsupported URI Scheme），而该请求在最初收到时是 SIP 或 SIPS（即代理在转发时把方案从 SIP/SIPS 改成了别的），代理应当向目标集合加入一个新 URI。该 URI 应当是刚才尝试的非 SIP URI 的 SIP 版本；对 tel URL，做法是把 tel URL 的 telephone-subscriber 部分放进 SIP URI 的 user 部分，并把 hostpart 设为上一个请求发往的域。更多细节见 §19.1.6。与 3xx 一样，若代理通过改用 SIP/SIPS URI 而「递归」了 416，则不应把该 416 响应加入响应上下文。

⑤ 检查响应是否转发：

- 在服务器事务上尚未发送最终响应之前，下列响应必须立即转发：除 100（Trying）之外的任何临时响应、任何 2xx 响应。
- 若收到 6xx，不立即转发；有状态代理应当按 §10 取消所有挂起的客户端事务，且不得在该上下文中创建任何新分支。
  > 这相对 RFC 2543 是变更——旧规范强制代理立即转发 6xx。对 INVITE 事务，那会带来一个问题：另一分支上可能随后到达 2xx，此时代理又必须转发 2xx，导致 UAC 先收 6xx 再收 2xx，这种情形绝不应发生。按新规则，代理收到 6xx 后发出 CANCEL，通常使所有未完成的客户端事务返回 487，此时才把 6xx 向上转发。
- 在服务器事务上已发送最终响应之后，下列响应必须立即转发：对 INVITE 请求的任何 2xx 响应。
- 有状态代理不得立即转发任何其他响应，尤其不得转发任何 100（Trying）。那些作为「最佳」响应候选、待稍后转发的响应，已按「把响应加入上下文」一步收集起来。
- 任何被选为立即转发的响应，必须按「聚合认证头部字段值」到「Record-Route」各步处理。
  > 本步与下一步共同保证：有状态代理对 non-INVITE 请求恰好转发一个最终响应；对 INVITE 请求则恰好转发一个非 2xx 响应，或一个或多个 2xx 响应。

⑥ 选择最佳响应：若按上述规则没有立即转发任何最终响应，且该响应上下文中所有客户端事务都已终止，有状态代理必须向其服务器事务发送一个最终响应，且必须在所收到并存储的最终响应中选出「最佳」。

- 若上下文中没有任何最终响应，代理必须向服务器事务发送 408（Request Timeout）。
- 否则代理必须从上下文存储的响应中转发一个：若存在 6xx 类，必须从 6xx 中选；若无 6xx，应当从上下文中存储的最低响应类中选，且可以在该类内任意选择。若选中的是 4xx 类，代理应当优先选择那些提供会影响重新提交请求信息的响应，例如 401、407、415、420 与 484。
- 收到 503（Service Unavailable）的代理，不应把它向上转发，除非能够判定它随后代理的任何请求也都会产生 503。换言之，转发 503 意味着代理知道自己无法服务任何请求，而不只是引发 503 的那个 Request-URI。若收到的唯一响应是 503，代理应当生成 500 并向上转发。
  > 例如：代理把请求转发到 4 个位置，收到 503、407、501、404，则它可以选转发 407（Proxy Authentication Required）。
- 被转发的响应必须按「聚合认证头部字段值」到「Record-Route」各步处理。
- To tag 的相关约束：1xx 与 2xx 响应可能涉及对话建立。当请求不含 To tag 时，响应中的 To tag 被 UAC 用于区分对同一建立对话请求的多个响应。若请求不含 To tag，代理不得在 1xx 或 2xx 响应的 To 头部字段中插入 tag；代理不得修改 1xx 或 2xx 响应 To 中的 tag。
  - 由于代理不能在「请求未含 To tag」时的 1xx 响应中插入 tag，它也就不能自行发出不为 100 的临时响应。不过它可以把请求分叉给与该代理同在一个元素上的 UAS，由该 UAS 返回自己的临时响应并与请求发起方进入早期对话。该 UAS 不必是与代理分离的独立进程，可以是与代理同一代码空间内的「虚拟 UAS」。
  - 3–6xx 响应是逐跳投递的。发出不为 3–6xx 响应时，元素实际上是在充当 UAS，通常基于从下游元素收到的响应生成自己的响应。元素在单纯转发「请求未含 To tag 时的 3–6xx 响应」时应当保留 To tag。
  - 对包含 To tag 的请求，代理不得修改任何被转发响应中的 To tag。虽然对上游元素而言，代理替换被转发 3–6xx 响应中的 To tag 并无区别，但保留原始 tag 有助于调试。
  - 当代理需要聚合多个响应的信息时，从它们之中挑一个 To tag 是任意的，生成一个新的 To tag 反而可能更便于调试。例如合并来自多个 401/407 挑战，或合并未加密未认证的 3xx 响应中的 Contact 值。

⑦ 聚合认证头部字段值：若选中的响应是 401（Unauthorized）或 407（Proxy Authentication Required），代理必须在本响应上下文中已收到的所有其他 401 与 407 响应中，收集任何 WWW-Authenticate 与 Proxy-Authenticate 头部字段值，不加修改地加入该响应后再转发。结果是一个 401/407 可能同时携带多个 WWW-Authenticate 和 Proxy-Authenticate 头部字段值。
> 这是必需的，因为请求转发到的目的地中，任意一个或全部都可能索取凭证；客户端需要收到所有挑战，并在重试请求时为每一个提供凭证。该行为的动机见第 26 章。

⑧ Record-Route（重写）：若选中的响应含有本代理原先提供的 Record-Route 头部字段值，代理可以在转发前重写该值，从而向上下游元素提供不同的自身 URI（例如对多归属主机很有用）。

- 若代理经 TLS 收到请求、却经非 TLS 连接发出，则必须把 Record-Route 中的 URI 重写为 SIPS URI；若经非 TLS 收到、经 TLS 发出，则必须重写为 SIP URI。
- 代理提供的新 URI 必须满足 §16.6 第 4 步对请求中 Record-Route URI 的同一组约束，但有一处修改：不应包含 transport 参数，除非代理确知后续请求路径上的下一个上游（而非下游）元素支持该传输。
- 当代理决定修改响应中的 Record-Route 时，它要做的事情之一是定位自己插入的那个值。若请求螺形穿过、且代理在每一轮都插入了 Record-Route 值，在响应中找对（必须是反方向对应的那一轮）就很棘手。上文因此建议：希望重写 Record-Route 的代理应在插入时就使 URI 足够独特。建议的机制是：代理把自身的唯一实例标识追加到 URI 的 user 部分；响应到达时，修改第一个「标识与本实例匹配」的 Record-Route，修改结果是一个不含该附加数据的 URI；下一轮迭代时，同一算法（查找带该参数的最顶端 Record-Route）就能正确提取该代理插入的下一个值。
- 并非对「代理添加了 Record-Route 的请求」的每个响应都会带 Record-Route 头部字段；若响应中确实带有，那么它一定包含代理加入的那个值。

⑨ 转发响应：完成「聚合认证头部字段值」到「Record-Route」的处理后，代理可以对选中的响应执行业务特有的操作。但代理不得添加、修改或删除消息体；除非另有规定，不得移除任何头部字段值（第 16.7 第 3 条所述的 Via 除外）——特别地，不得移除它在处理关联请求时可能加到下一个 Via 值上的 `received` 参数。代理必须把响应交给与该响应上下文关联的服务器事务（这将使响应被发往现在由最顶端 Via 指示的位置）。若服务器事务已不可用于发送，元素必须通过把它发给服务器传输的方式无状态地转发该响应。服务器事务可能报告发送失败或在状态机中指示超时；这些错误可按需要记录用于诊断，但协议不要求代理采取任何补救动作。代理必须在该上下文所有关联事务都终止之前一直保持该响应上下文——即使在转发最终响应之后。

⑩ 生成 CANCEL：若被转发的响应是最终响应，代理必须为该响应上下文中所有挂起的客户端事务生成 CANCEL 请求；当收到 6xx 时，代理应当也为此生成。所谓「挂起的客户端事务」，指已收到临时响应但尚未收到最终响应（处于 proceeding 状态）且尚未为其生成过 CANCEL 的事务。生成 CANCEL 的程序见 §9.1。
> 转发最终响应时须 CANCEL 挂起客户端事务这一要求，并不能保证端点不会收到对某 INVITE 的多个 200（OK）：在 CANCEL 得以发送并被处理之前，多个分支上可能都已产生 200（OK）；而且可以合理预期未来的扩展会覆盖这一 CANCEL 要求。

### 16.8 处理 Timer C

若 Timer C 应当触发，代理必须二选一：以任意自选值重置该定时器，或终止该客户端事务。

- 若该客户端事务已收到临时响应，代理必须生成与之匹配的 CANCEL 请求；
- 若尚未收到临时响应，代理必须表现得如同该事务收到了 408（Request Timeout）。

> 允许重置定时器，可使代理在定时器触发时基于当前状况（如负载）动态延长事务寿命。

### 16.9 处理传输错误

- 若传输层在代理尝试转发请求时通知错误（见 §18.4），代理必须表现得如同该已转发请求收到了 503（Service Unavailable）。
- 若在转发响应时收到错误通知，代理丢弃该响应，且不应因该通知去取消与该响应上下文关联的任何未决客户端事务。
  > 若代理因此取消未决客户端事务，单个恶意或行为不端的客户端就能通过它的 Via 头部字段使所有事务失败。

### 16.10 CANCEL 处理

有状态代理可以在任何时候对它自己生成过的任何其他请求生成 CANCEL（受 §9.1 所述「须先收到该请求的临时响应」这一条件约束）。代理在收到匹配的 CANCEL 请求时，必须取消与某响应上下文关联的所有挂起客户端事务。

有状态代理可以基于 INVITE 的 Expires 头部字段所定期限届满，为挂起的 INVITE 客户端事务生成 CANCEL；不过通常没有必要，因为相关端点自己会处理该事务结束的信令。

CANCEL 请求在有状态代理中由它自己的服务器事务处理，但不会为它新建响应上下文。相反，代理层会在既有响应上下文中搜索处理「与该 CANCEL 关联的那个请求」的服务器事务。若找到匹配的响应上下文，元素必须立即对 CANCEL 返回 200（OK）——此时它充当的是第 8.2 节定义的用户代理服务器；此外必须按 §16.7 第 10 步，为该上下文中所有挂起的客户端事务生成 CANCEL。

若未找到响应上下文，说明元素对该 CANCEL 应作用于哪个请求毫不知情，此时必须无状态地转发该 CANCEL（它此前也可能就是以无状态方式转发了关联请求）。

### 16.11 无状态代理

无状态运行时，代理只是一个简单的消息转发器。无状态处理的许多步骤与有状态相同，此处只列差异。

- 无状态代理没有事务概念，也没有用于描述有状态代理行为的响应上下文。它直接从传输层取消息（请求与响应都如此，见第 18 章）。因此无状态代理不会自行重传消息；但它会转发它收到的所有重传（它无法区分重传与原始消息）。此外，处理请求时，元素不得生成自己的 100（Trying）或任何其他临时响应。
- 无状态代理必须按 §16.3 验证请求。
- 无状态代理必须遵循 §16.4–§16.5 的请求处理步骤，但有一处例外：必须从目标集合中选取且只选取一个目标，且该选择必须只依赖消息中的字段与服务器中与时间无关的属性。特别地：重传的请求必须每次都被转发到同一目的；CANCEL 与未走 Route 的 ACK 必须对其关联的 INVITE 产生相同的选择。
- 无状态代理必须遵循 §16.6 的请求处理步骤，但有若干例外：
  - branch 必须跨时空唯一这一要求同样适用于无状态代理。但无状态代理不能像 §16.6 第 8 条说的那样简单用随机数发生器计算 branch ID 的第一部分——因为重传必须具有相同取值，而无状态代理分不清重传与原始请求。因此让 branch 唯一的那一部分，必须在每次转发重传时相同。也就是说，对无状态代理，branch 参数必须由「消息参数中在重传时不变的量」的组合函数计算得出。
    无状态代理可以用任何它喜欢的手法保证各事务 branch ID 的唯一性，但建议如下程序：代理检查收到请求最顶端 Via 中的 branch ID——若它以魔术字开头，则出站请求 branch ID 的第一部分计算为「收到的 branch ID 的哈希」；否则第一部分计算为「最顶端 Via、To 头部字段中的 tag、From 头部字段中的 tag、Call-ID、CSeq 数字（不含方法）与请求的 Request-URI」的哈希。这些因素中总有一项会在两个不同事务之间变化。
  - §16.6 中规定的其他所有消息变换，必须对重传请求产生相同的变换。特别地，若代理插入 Record-Route 值或向 Route 压入 URI，则必须在该请求的重传中放入相同的值。与 Via branch 参数的道理一样，这意味着这些变换必须基于与时间无关的配置、或请求中在重传时不变的属性。
  - 无状态代理确定转发目的的方式与 §16.6 第 10 条对代理的描述相同，但请求是直接交给传输层发送，而非经过客户端事务。
    由于无状态代理必须把重传转发到同一目的地、并加入完全相同的 branch 参数，它只能使用消息本身的信息与与时间无关的配置数据来做这些计算。若配置状态并非与时间无关（例如路由表被更新），那么在此变更前后、长度等于事务超时窗口的区间内，所有可能受该变更影响的请求都不得以无状态方式转发。该区间内如何处理受影响请求由实现决定，常见做法是改为事务有状态转发。
（续 §16.11）

- 无状态代理不得对 CANCEL 请求做特殊处理，它按与其他请求相同的上述规则处理；特别地，无状态代理对 CANCEL 应用与其他请求完全相同的 Route 头部字段处理。
- §16.7 描述的响应处理不适用于无状态运行的代理。响应到达无状态代理时，代理必须检查最顶端 Via 头部字段值中的 sent-by：
  - 若该地址匹配本代理（等于它此前插入过请求的某个值），代理必须从响应中移除该头部字段值，并把结果转发到下一个 Via 头部字段值指示的位置；代理不得添加、修改或删除消息体；除另有说明外不得移除任何其他头部字段值。
  - 若地址不匹配本代理，消息必须被静默丢弃。

### 16.12 代理路由处理小结（Summary of Proxy Route Processing）

在没有相反本地政策时，代理对含 Route 头部字段的请求所做的处理可概括为：

1. 代理检查 Request-URI。若它指示本代理拥有的资源，则用运行位置服务的结果替换它；否则不改变 Request-URI。
2. 代理检查最顶端 Route 值中的 URI。若它指示本代理，则把该值从 Route 中移除（说明该路由节点已到达）。
3. 代理把请求转发给最顶端 Route 值（无 Route 时为 Request-URI）指示的资源，并通过对该 URI 应用 [4] 的程序确定转发所用的地址、端口与传输。

> 若请求路径上不遇到严格路由元素，Request-URI 将始终指示请求的目标。

#### 16.12.1 示例

① 基本 SIP 梯形（U1 → P1 → P2 → U2，两个代理都 record-route）

U1 向 P1（出口代理）发送 `INVITE sip:callee@domain.com`，`Contact: sip:caller@u1.example.com`。P1 不负责 domain.com，于是查 DNS 并发往该处，同时加入一个 Record-Route：

```
INVITE sip:callee@domain.com SIP/2.0
Contact: sip:caller@u1.example.com
Record-Route: <sip:p1.example.com;lr>
```

P2 收到。它负责 domain.com，于是运行位置服务并重写 Request-URI，也加入 Record-Route；此时没有 Route 头部字段，故通过解析新的 Request-URI 决定发往何处：

```
INVITE sip:callee@u2.domain.com SIP/2.0
Contact: sip:caller@u1.example.com
Record-Route: <sip:p2.domain.com;lr>
Record-Route: <sip:p1.example.com;lr>
```

u2.domain.com 上的被叫收到并回复 `200 OK`（Contact: `sip:callee@u2.domain.com`，两个 Record-Route 原样回显）。同时 u2 把自己的对话远端目标 URI 设为 `sip:caller@u1.example.com`，路由集设为 `(<sip:p2.domain.com;lr>,<sip:p1.example.com;lr>)`。该 200 经 P2 → P1 → U1 正常转发。U1 则把远端目标 URI 设为 `sip:callee@u2.domain.com`，路由集设为 `(<sip:p1.example.com;lr>,<sip:p2.domain.com;lr>)`。

由于所有路由集元素都含 `lr` 参数，U1 构造的 BYE 为 `BYE sip:callee@u2.domain.com` + `Route: <sip:p1.example.com;lr>,<sip:p2.domain.com;lr>`；它解析最顶端 Route 中的 URI 得到 P1。P1 发现自己并不负责 Request-URI 所指资源，于是不改它；但发现自己就是 Route 首值，遂移除并转发给 P2（此时只剩 `Route: <sip:p2.domain.com;lr>`）。P2 同样不改 Request-URI（它负责 domain.com 而非 u2.domain.com），发现自己是 Route 首值，移除后按 Request-URI 的 DNS 解析结果发往 u2.domain.com，最终消息为不含 Route 的 `BYE sip:callee@u2.domain.com SIP/2.0`。

② 穿过严格路由代理

场景：对话跨越四个代理，各自都加 Record-Route，其中第三个实现 RFC 2543 的严格路由（U1→P1→P2→P3→P4→U2）。到达 U2 的 INVITE 含四条 Record-Route：`<sip:p4.domain.com;lr>`、`<sip:p3.middle.com>`（无 lr）、`<sip:p2.example.com;lr>`、`<sip:p1.example.com;lr>`。U2 回 200 OK，之后据第一个 Route 值向 P4 发送 BYE：

```
BYE sip:caller@u1.example.com SIP/2.0
Route: <sip:p4.domain.com;lr>, <sip:p3.middle.com>,
       <sip:p2.example.com;lr>, <sip:p1.example.com;lr>
```

P4 不负责 Request-URI 所指资源，保持不动；发现自己就是首值，移除；准备按新的首值 `sip:p3.middle.com` 发送时，发现该 URI 不含 `lr`，于是在发送前把请求重整为：

```
BYE sip:p3.middle.com SIP/2.0
Route: <sip:p2.example.com;lr>, <sip:p1.example.com;lr>,
       <sip:caller@u1.example.com>
```

P3 是严格路由器，遂向 P2 转发 `BYE sip:p2.example.com;lr SIP/2.0` + `Route: <sip:p1.example.com;lr>,<sip:caller@u1.example.com>`。P2 发现 Request-URI 正是自己放入 Record-Route 的值，于是在进一步处理前重写为 `BYE sip:caller@u1.example.com SIP/2.0` + `Route: <sip:p1.example.com;lr>`。P2 不负责 u1.example.com，据 Route 解析结果发往 P1。P1 发现自己是最顶端 Route 值，移除后得到不含 Route 的 `BYE sip:caller@u1.example.com SIP/2.0`，并按 Request-URI 转发到 u1.example.com。

③ 重写 Record-Route 头部字段值

场景：U1 与 U2 分处不同私有命名空间，通过充当两个命名空间之间网关的代理 P1 进入对话（U1→P1→U2）。

```
U1 发出:  INVITE sip:callee@gateway.leftprivatespace.com SIP/2.0
          Contact: <sip:caller@u1.leftprivatespace.com>

P1 使用位置服务后发给 U2:
          INVITE sip:callee@rightprivatespace.com SIP/2.0
          Contact: <sip:caller@u1.leftprivatespace.com>
          Record-Route: <sip:gateway.rightprivatespace.com;lr>

U2 回给 P1:  SIP/2.0 200 OK
             Contact: <sip:callee@u2.rightprivatespace.com>
             Record-Route: <sip:gateway.rightprivatespace.com;lr>

P1 重写自己的 Record-Route 值为 U1 会觉得有用的形式，发给 U1:
             SIP/2.0 200 OK
             Contact: <sip:callee@u2.rightprivatespace.com>
             Record-Route: <sip:gateway.leftprivatespace.com;lr>

随后 U1 发给 P1:  BYE sip:callee@u2.rightprivatespace.com SIP/2.0
                  Route: <sip:gateway.leftprivatespace.com;lr>
P1 转发给 U2:     BYE sip:callee@u2.rightprivatespace.com SIP/2.0
```

## 17 事务（Transactions）

SIP 是事务型协议：组件之间的交互由一系列独立的消息交换完成。具体地，一次 SIP 事务由单个请求及对该请求的所有响应组成，其中包括零或多个临时响应与一个或多个最终响应。若请求是 INVITE（称 INVITE 事务），则当最终响应不是 2xx 时事务还包括 ACK；若响应是 2xx，则 ACK 不被视为事务的一部分。

> 这一区分的根源在于「必须把 INVITE 的所有 200（OK）都投递给 UAC」。为做到全部投递，重传由 UAS 独自负责（见 §13.3.1.4），ACK 由 UAC 独自负责（见 §13.2.2.4）。由于这一 ACK 只由 UAC 重传，它实际上被视为自己的事务。

事务有客户端与服务器两侧，分别称客户端事务与服务器事务：客户端事务发送请求，服务器事务发送响应。二者是嵌入在若干元素中的逻辑功能——它们存在于用户代理与有状态代理服务器之中。以第 4 节的例子说明：UAC 执行客户端事务，其出口代理执行对应的服务器事务；该出口代理同时执行一个客户端事务，把请求发往入口代理中的服务器事务；入口代理又执行一个客户端事务，把请求发往 UAS 中的服务器事务。

```
 +---------+        +---------+        +---------+        +---------+
 |      +-+|Request |+-+   +-+|Request |+-+   +-+|Request |+-+      |
 |      |C||------->||S|   |C||------->||S|   |C||------->||S|      |
 |      |l||        ||e|   |l||        ||e|   |l||        ||e|      |
 |      |i||        ||r|   |i||        ||r|   |i||        ||r|      |
 |      |e||        ||v|   |e||        ||v|   |e||        ||v|      |
 |      |n||        ||e|   |n||        ||e|   |n||        ||e|      |
 |      |t||        ||r|   |t||        ||r|   |t||        ||r|      |
 |      |T||        ||T|   |T||        ||T|   |T||        ||T|      |
 |      |r||        ||r|   |r||        ||r|   |r||        ||r|      |
 |      |a||        ||a|   |a||        ||a|   |a||        ||a|      |
 |      |n||        ||n|   |n||        ||n|   |n||        ||n|      |
 |      |s||Response||s|   |s||Response||s|   |s||Response||s|      |
 |      +-+|<-------|+-+   +-+|<-------|+-+   +-+|<-------|+-+      |
 +---------+        +---------+        +---------+        +---------+
    UAC               Outbound           Inbound              UAS
                      Proxy               Proxy
```

**图 4：事务之间的关系**

无状态代理不包含客户端或服务器事务——事务存在于两侧的 UA 或有状态代理之间。就 SIP 事务而言，无状态代理实际上是透明的。

客户端事务的目的：接收其所在元素（称「事务用户」TU，可以是 UA 或有状态代理）交给的请求，并把它可靠投递给服务器事务；还负责接收响应并交付给 TU，过滤掉响应重传与不允许的响应（例如对 ACK 的响应）。此外，对 INVITE 请求，客户端事务负责为任何非 2xx 的最终响应生成 ACK。

服务器事务的目的：从传输层接收请求并交付给 TU，过滤来自网络的请求重传；接收 TU 给出的响应并交给传输层发送。对 INVITE 事务，它吸收除 2xx 之外任何最终响应的 ACK 请求。

2xx 响应及其 ACK 受到特殊对待：该响应只由 UAS 重传，其 ACK 只由 UAC 生成。这种端到端的处理是必要的，以便主叫方能知道接受本次呼叫的全部用户。正因这种特殊处理，2xx 的重传由 UA 核心而非事务层处理，2xx 的 ACK 生成同样由 UA 核心处理；路径上的每台代理只是转发它见到的每个 2xx 及对应的 ACK。

### 17.1 客户端事务

客户端事务通过维护一个状态机来实现功能。TU 通过简单接口与客户端事务通信：当 TU 要发起新事务时，创建一个客户端事务，把要发送的 SIP 请求以及目的 IP 地址、端口与传输交给它；客户端事务开始执行状态机，并把有效响应上交给 TU。

客户端事务状态机有两种，取决于 TU 传入请求的方法：一种处理 INVITE 请求的客户端事务，称 INVITE 客户端事务；另一种处理除 INVITE 与 ACK 之外所有请求，称 non-INVITE 客户端事务。ACK 没有客户端事务——TU 要发 ACK 时，直接把它交给传输层。

INVITE 事务与其他方法不同，因为它持续时间长：响应 INVITE 通常需要人的输入，这种长延迟支持使用三次握手；而其他方法的请求预期很快完成，因而使用两次握手。由于 non-INVITE 事务依赖两次握手，TU 应当立即响应 non-INVITE 请求。

#### 17.1.1 INVITE 客户端事务

##### 17.1.1.1 INVITE 事务概览

INVITE 事务是三次握手：客户端事务发 INVITE，服务器事务发响应，客户端事务发 ACK。

- 对不可靠传输（如 UDP），客户端事务以从 T1 开始、每次重传后翻倍的间隔重传请求。T1 是 RTT 的估计值，默认 500 ms。此处几乎所有事务定时器都随 T1 缩放，改 T1 即调整它们的取值。可靠传输上不重传请求。
- 收到 1xx 之后，所有重传彻底停止，客户端等待后续响应。服务器事务可以再发额外的 1xx，但服务器事务不对其做可靠传输。
- 最终服务器事务决定发送最终响应：不可靠传输上周期性重传，可靠传输上只发一次。客户端事务每收到一个最终响应，就发送一个 ACK，用以抑制（quench）该响应的重传。

##### 17.1.1.2 形式化描述

INVITE 客户端事务状态机如图 5（状态：Calling → Proceeding → Completed → Terminated，另有 2xx 直接进入 Terminated）。

```
                               |INVITE from TU
             Timer A fires     |INVITE sent
             Reset A,          V                      Timer B fires
             INVITE sent +-----------+                or Transport Err.
               +---------|           |---------------+inform TU
               |         |  Calling  |               |
               +-------->|           |-------------->|
                         +-----------+ 2xx           |
                            |  |       2xx to TU     |
                            |  |1xx                  |
    300-699 +---------------+  |1xx to TU            |
   ACK sent |                  |                     |
resp. to TU |  1xx             V                     |
            |  1xx to TU  -----------+               |
            |  +---------|           |               |
            |  |         |Proceeding |-------------->|
            |  +-------->|           | 2xx           |
            |            +-----------+ 2xx to TU     |
            |       300-699    |                     |
            |       ACK sent,  |                     |
            |       resp. to TU|                     |
            |                  |                     |      NOTE:
            |  300-699         V                     |
            |  ACK sent  +-----------+Transport Err. |  transitions
            |  +---------|           |Inform TU      |  labeled with
            |  |         | Completed |-------------->|  the event
            |  +-------->|           |               |  over the action
            |            +-----------+               |  to take
            |              ^   |                     |
            |              |   | Timer D fires       |
            +--------------+   | -                   |
                               |                     |
                               V                     |
                         +-----------+               |
                         |           |               |
                         | Terminated|<--------------+
                         |           |
                         +-----------+
```

**图 5：INVITE 客户端事务**

- 进入 Calling：TU 用 INVITE 发起新客户端事务时必须进入初始状态 Calling。客户端事务必须把请求交给传输层发送（见第 18 章）。若使用不可靠传输，必须启动 Timer A，值为 T1；若使用可靠传输，则不应启动 Timer A（Timer A 控制请求重传）。无论何种传输，必须启动 Timer B，值为 `64*T1` 秒（Timer B 控制事务超时）。
- Timer A 触发：必须把请求再交给传输层重传，并必须以 `2*T1` 重置定时器。（事务层中「重传」的形式化定义：把先前交给传输层的消息再次交给传输层。）如此持续，使重传间隔每次翻倍。这些重传只应当在 Calling 状态下进行。
  > T1 默认 500 ms，是客户端与服务器事务之间 RTT 的估计。在禁止一般互联网连接的封闭私有网络中，元素可以使用更小的 T1（但不建议）。T1 可以取更大值，且若事先知道 RTT 较大（例如高时延接入链路），这是建议的。无论 T1 取何值，本节所述的指数退避必须使用。
- Timer B 触发：若客户端事务仍处于 Calling，应当通知 TU 发生超时，且不得生成 ACK。`64*T1` 等于不可靠传输下发送 7 个请求所需的时间。
- 收到临时响应（Calling 状态）：转入 Proceeding。在 Proceeding 状态下，客户端事务不应再重传请求。此外，该临时响应必须交给 TU；处于 Proceeding 期间收到的任何后续临时响应必须继续上交给 TU。
- 收到 300–699 响应（Calling 或 Proceeding 状态）：必须转入 Completed。必须把收到的响应上交给 TU，并必须生成 ACK 请求（即使传输是可靠的；ACK 构造指南见 §17.1.1.3），然后把 ACK 交给传输层发送。ACK 必须发往与原请求相同的地址、端口与传输。进入 Completed 时，应当启动 Timer D：不可靠传输下至少 32 秒，可靠传输下 0 秒。
  > Timer D 反映不可靠传输下服务器事务可以停留在 Completed 状态的时间，等于 INVITE 服务器事务中的 Timer H（默认 64*T1）。但客户端事务不知道服务器所用 T1 的值，因此改用绝对最小值 32 秒而不是基于 T1。
- Completed 状态下的重传：收到的任何最终响应重传必须导致把 ACK 再次交给传输层重发，但新收到的响应不得上交 TU。「响应重传」的定义：按 §17.1.3 的规则会匹配到同一客户端事务的任何响应。
- Timer D 触发：客户端事务必须进入 Terminated。
- 收到 2xx（Calling 或 Proceeding 状态）：必须进入 Terminated，且必须把响应上交给 TU。响应的后续处理取决于 TU 是代理核心还是 UAC 核心：UAC 核心会处理该响应的 ACK 生成，代理核心则总是把 200（OK）向上转发。正是代理与 UAC 对 200（OK）处理的不同，才使该处理不放在事务层。
客户端事务一旦进入 Terminated 必须立即销毁——这实际上是保证正确运作所必需的。原因是对 INVITE 的 2xx 响应处理不同：每个 2xx 都由代理转发，而 UAC 中的 ACK 处理又不同；因此每个 2xx 都需要同时交给代理核心（以便转发）与 UAC 核心（以便确认），且不做事务层处理。每当传输收到响应，若传输层按 §17.1.3 规则找不到匹配的客户端事务，就把响应直接交给核心。由于匹配的客户端事务在第一个 2xx 时就被销毁，后续 2xx 会找不到匹配，因而被交给核心。

##### 17.1.1.3 构造 ACK 请求

本节规定由客户端事务发出的 ACK。为 2xx 生成 ACK 的 UAC 核心必须改按第 13 章的规则。

客户端事务构造的 ACK：

- Call-ID、From 与 Request-URI 必须等于客户端事务交给传输层的那个请求（称「原始请求」）中的对应值。
- To 必须等于被确认的那个响应中的 To，因此通常会比原始请求的 To 多出一个 tag 参数。
- Via 必须只含一个头部字段，且必须等于原始请求的最顶端 Via。
- CSeq 必须的序列号与原始请求相同，但方法参数必须为 `ACK`。
- 若被确认的那个 INVITE 带有 Route 头部字段，则这些头部字段必须出现在 ACK 中（以确保 ACK 能正确穿过任何下游无状态代理）。
- 尽管任何请求都可以带消息体，但 ACK 中的消息体很特殊——若消息体不被理解，该请求无法被拒绝。因此不建议在非 2xx 的 ACK 中放消息体；若确实要放，则消息体类型被限制为曾出现在该 INVITE 中的类型（前提是对 INVITE 的响应不是 415）；若是 415，则 ACK 中的消息体可以是 415 的 Accept 头部字段所列的任何类型。

示例，考虑如下请求：

```
INVITE sip:bob@biloxi.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKkjshdyff
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=88sja8x
Max-Forwards: 70
Call-ID: 987asjd97y7atg
CSeq: 986759 INVITE
```

针对该请求的非 2xx 最终响应的 ACK 形如：

```
ACK sip:bob@biloxi.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKkjshdyff
To: Bob <sip:bob@biloxi.com>;tag=99sa0xk
From: Alice <sip:alice@atlanta.com>;tag=88sja8x
Max-Forwards: 70
Call-ID: 987asjd97y7atg
CSeq: 986759 ACK
```

#### 17.1.2 non-INVITE 客户端事务

##### 17.1.2.1 non-INVITE 事务概览

non-INVITE 事务不使用 ACK，是简单的请求-响应交互。不可靠传输上，请求以「从 T1 开始、翻倍直到 T2」的间隔重传；若收到临时响应，不可靠传输上的重传继续进行，但间隔固定为 T2。服务器事务只在收到请求重传时，才重传它发出的最后一个响应（该响应可以是临时或最终响应）。

> 这就是为什么收到临时响应之后仍要继续重传请求——是为了保证最终响应的可靠投递。

与 INVITE 事务不同，non-INVITE 事务对 2xx 没有特殊处理。结果是：对 non-INVITE 的 2xx，交付给 UAC 的永远只有一个。

##### 17.1.2.2 形式化描述

non-INVITE 客户端事务状态机如图 6（Trying → Proceeding → Completed → Terminated），与 INVITE 的非常相似：

- Trying：TU 用请求发起新客户端事务时进入。进入该状态时应当设置 Timer F 在 `64*T1` 秒后触发；请求必须交给传输层发送；若使用不可靠传输，必须设置 Timer E 在 T1 秒后触发。若 Timer E 在此状态触发，则重置定时器，取值为 `MIN(2*T1, T2)`；再次触发后重置为 `MIN(4*T1, T2)`，依此类推，使重传间隔指数增长但以 T2 封顶。
  > T2 默认 4 秒，代表 non-INVITE 服务器事务在不立即响应的情况下响应请求所需时间。按默认 T1=500ms、T2=4s，重传间隔为 500ms、1s、2s、4s、4s、4s……
- Timer F 触发（Trying）：应当通知 TU 超时，然后应当进入 Terminated。
- 收到临时响应（Trying）：响应必须交给 TU，客户端事务应当进入 Proceeding。
- 收到最终响应（200–699，Trying）：响应必须交给 TU，客户端事务必须进入 Completed。
- Proceeding 状态：Timer E 触发时，请求必须交给传输层重传，且 Timer E 必须以 T2 重置；Timer F 触发时，必须通知 TU 超时并进入 Terminated；收到最终响应（200–699）时，响应必须交给 TU，并必须进入 Completed。
- Completed 状态：进入后必须设置 Timer K，不可靠传输为 T4 秒，可靠传输为 0 秒。Completed 用于缓冲可能收到的额外响应重传（这也是它只在不可靠传输下停留的原因）。T4 表示网络清除客户端与服务器事务之间消息所需时间，默认 5 秒。响应的「重传」判定同 §17.1.3。Timer K 触发时必须进入 Terminated。
（事务进入 terminated 状态后，必须立即销毁。）

#### 17.1.3 把响应匹配到客户端事务

客户端的传输层收到响应时，必须判定由哪个客户端事务处理该响应，以便执行 §17.1.1 与 §17.1.2 的处理。为此使用顶端 Via 中的 branch 参数。响应在同时满足两个条件时匹配某客户端事务：

1. 响应顶端 Via 中的 branch 参数值，与创建该事务的那个请求顶端 Via 中的 branch 参数值相同；
2. CSeq 头部字段中的方法参数，与创建该事务的请求方法相同（需要方法这一条，是因为 CANCEL 构成另一个事务却共享相同的 branch 值）。

> 若请求经组播发送，可能由不同服务器产生多个响应。这些响应的最顶端 Via 中 branch 相同，但 To tag 不同。按上述规则，第一个收到的响应被采用，其余被视为重传。这不是错误：组播 SIP 只提供一种原始的「单跳发现式」服务，受限于只处理一个响应（见 §18.1.1）。

#### 17.1.4 处理传输错误

客户端事务把请求交给传输层发送后，若传输层指示失败：客户端事务应当通知 TU 发生了传输失败，并应当直接转入 Terminated 状态。（TU 负责处理 [4] 中描述的故障切换机制。）

### 17.2 服务器事务

服务器事务负责把请求交付给 TU、以及响应的可靠传输，它通过状态机实现。服务器事务由核心在收到请求、且希望为该请求做事务处理时创建（并不总是如此）。与客户端事务一样，状态机取决于收到的请求是否为 INVITE。

#### 17.2.1 INVITE 服务器事务

状态机如图 7（Proceeding → Completed → Confirmed → Terminated）。

- 进入 Proceeding：为请求构造服务器事务时进入 Proceeding。服务器事务必须生成 100（Trying）响应，除非它知道 TU 会在 200 ms 内产生临时或最终响应——此时它可以生成 100（Trying）。该临时响应是必需的，以便快速抑制请求重传、避免网络拥塞。100（Trying）按 §8.2.6 构造，但有一处不同：当请求的 To 中没有 tag 时，在响应 To 中插入 tag 的措辞由 `MAY` 降级为 `SHOULD NOT`。请求必须交给 TU。
- 临时响应：TU 可以交给服务器事务任意多个临时响应。只要处于 Proceeding，每一个都必须交给传输层发送；它们不由事务层做可靠传输（即不被其重传），也不改变服务器事务的状态。
- Proceeding 中收到请求重传：必须把从 TU 收到的最新临时响应交给传输层重传。（判定「请求重传」的规则见 §17.2.3。）
- Proceeding 中收到 TU 交给的 2xx：必须把该响应交给传输层发送，但不由服务器事务重传（2xx 的重传由 TU 处理）；随后服务器事务必须转入 Terminated。
- Proceeding 中收到 300–699：响应必须交给传输层发送，状态机必须进入 Completed。不可靠传输下设 Timer G 在 T1 秒后触发；可靠传输上不设 Timer G。
  > 这相对 RFC 2543 是变更——旧规范中响应总是重传，即使在可靠传输上。
- 进入 Completed 时：必须对所有传输设置 Timer H 在 `64*T1` 秒后触发。Timer H 决定服务器事务何时放弃重传响应，其取值刻意等于 Timer B（客户端事务会持续重试发送请求的时间）。若 Timer G 触发，则把响应再交给传输层重传，并把 Timer G 设为 `MIN(2*T1, T2)`；此后每次 Timer G 触发都重传响应并让取值翻倍，超过 T2 时取 T2。这与 non-INVITE 客户端事务 Trying 状态下的请求重传行为完全相同。另外，处于 Completed 时若收到请求重传，服务器应当把响应交给传输层重传。
- Completed 中收到 ACK：服务器事务必须转入 Confirmed。该状态忽略 Timer G，因此响应的任何重传随即停止。
  > Confirmed 状态的目的是吸收因最终响应重传而陆续到达的额外 ACK。进入该状态时，不可靠传输下设 Timer I 在 T4 秒后触发，可靠传输下设 0 秒。Timer I 触发后服务器必须转入 Terminated。
- Timer H 触发（Completed）：意味着从未收到 ACK。此时服务器事务必须转入 Terminated，并必须向 TU 指示发生了事务失败。

```
                               |INVITE
                               |pass INV to TU
            INVITE             V send 100 if TU won't in 200ms
            send response+-----------+
                +--------|           |--------+101-199 from TU
                |        | Proceeding|        |send response
                +------->|           |<-------+
                         |           |          Transport Err.
                         |           |          Inform TU
                         |           |--------------->+
                         +-----------+                |
            300-699 from TU |     |2xx from TU        |
            send response   |     |send response      |
                            |     +------------------>+
                            |                         |
            INVITE          V          Timer G fires  |
            send response+-----------+ send response  |
                +--------|           |--------+       |
                |        | Completed |        |       |
                +------->|           |<-------+       |
                         +-----------+                |
                            |     |                   |
                        ACK |     |                   |
                        -   |     +------------------>+
                            |        Timer H fires    |
                            V        or Transport Err.|
                         +-----------+  Inform TU     |
                         |           |                |
                         | Confirmed |                |
                         |           |                |
                         +-----------+                |
                               |                      |
                               |Timer I fires         |
                               |-                     |
                               V                      |
                         +-----------+                |
                         | Terminated|<---------------+
                         +-----------+
```

**图 7：INVITE 服务器事务**

一旦事务进入 Terminated，必须立即销毁；与客户端事务一样，这是保证对 INVITE 的 2xx 可靠投递所必需的。

#### 17.2.2 non-INVITE 服务器事务

状态机如图 8（Trying → Proceeding → Completed → Terminated）。

- 状态机在 Trying 初始化，并被传入一个非 INVITE、非 ACK 的请求；该请求交给 TU。一旦处于 Trying，任何后续请求重传都被丢弃。
- 处于 Trying 时若 TU 交给它一个临时响应，服务器事务必须进入 Proceeding，且该响应必须交给传输层发送。处于 Proceeding 时从 TU 收到的任何后续临时响应必须交给传输层发送；若收到请求重传，必须把最近发出的那个临时响应交给传输层重传；若 TU 交给它最终响应（200–699），事务必须进入 Completed，且响应必须交给传输层发送。
- 进入 Completed 时，必须设置 Timer J：不可靠传输为 `64*T1` 秒，可靠传输为 0 秒。处于 Completed 时，每当收到请求重传，服务器事务必须把最终响应交给传输层重传；此期间 TU 交给它的任何其他最终响应必须被丢弃。服务器事务保持该状态直到 Timer J 触发，届时必须转入 Terminated。
- 服务器事务一进入 Terminated 必须立即销毁。

#### 17.2.3 把请求匹配到服务器事务

服务器从网络收到请求时，必须把它匹配到已有事务，方法如下。

检查请求最顶端 Via 中的 branch 参数。若它存在且以魔术字 `z9hG4bK` 开头，说明该请求由符合本规范的客户端事务生成，因此其 branch 在该客户端发送的所有事务之间唯一。请求匹配某事务的条件是：

1. 请求中的 branch 参数，等于创建该事务的那个请求顶端 Via 中的 branch 参数；
2. 请求顶端 Via 中的 sent-by 值，等于创建该事务的那个请求中的对应值；
3. 请求的方法与创建该事务的方法一致——ACK 例外：对 ACK，创建该事务的方法是 INVITE。

> 该匹配规则对 INVITE 与 non-INVITE 事务同样适用。把 sent-by 纳入匹配，是因为不同客户端之间可能意外或恶意地重复 branch 参数。

若顶端 Via 中没有 branch 参数、或其中不含魔术字，则改用下述程序（为与符合 RFC 2543 的实现向后兼容）：

- INVITE 匹配某事务的条件：Request-URI、To tag、From tag、Call-ID、CSeq 与顶端 Via 头部字段都匹配创建该事务的那个 INVITE——此时该 INVITE 是创建事务的原请求的重传。
- ACK 匹配某事务的条件：Request-URI、From tag、Call-ID、CSeq 数字（不含方法）与顶端 Via 匹配创建该事务的那个 INVITE，且 ACK 的 To tag 匹配服务器事务发出的响应的 To tag。各字段的匹配按其各自的匹配规则进行。
  > 把 To 的 tag 纳入 ACK 匹配，有助于在代理处区分「对 2xx 的 ACK」与「对其他响应的 ACK」——代理可能两种响应都转发过（这在异常条件下会发生：代理分叉请求后崩溃，响应可能被投递到另一台代理，后者可能向上转发多个响应）。匹配到「已被先前某个 ACK 匹配过的 INVITE 事务」的 ACK 请求，被视为那个先前 ACK 的重传。
- 所有其他方法：匹配条件为 Request-URI、To tag、From tag、Call-ID、CSeq（含方法）与顶端 Via 都匹配创建该事务的请求。此时该 non-INVITE 请求就是创建该事务那个请求的重传。

由于匹配规则包含 Request-URI，服务器无法把响应匹配到事务——TU 交出响应时，必须交给该响应所针对的那个特定服务器事务。

#### 17.2.4 处理传输错误

服务器事务把响应交给传输层发送后，若传输层指示失败：先按 [4] 的程序尝试投递到备份地址；若按 [4] 的失败定义全部失败，服务器事务应当向 TU 通知失败，并应当转入 Terminated 状态。

## 18 传输（Transport）

传输层负责在网络传输之上实际收发请求与响应，包括在面向连接的传输情况下决定某个请求或响应使用哪条连接。

传输层负责管理 TCP、SCTP 或建立其上的 TLS 等协议的持久连接（包括由传输层自身打开的连接）。这包括客户端与服务端传输各自打开的连接，从而客户端与服务端传输功能共享这些连接。这些连接以「远端的地址、端口、传输协议」构成的三元组为索引：传输层主动打开连接时，索引取目的 IP、端口与传输；传输层接受连接时，索引取源 IP、端口号与传输。

> 由于源端口常常是临时的，而又无法预知它是临时选取还是按 [4] 的程序选取的，被传输层接受的连接往往不会被复用。其结果是：处于「对等（peering）」关系、使用面向连接传输的两台代理，常常会用两条连接——每个方向的发起各占一条。

建议在连接上最后一条消息收发之后，仍按实现自定义的时长保持连接打开。该时长应当至少等于该元素把一个事务从实例化推进到终止状态所需的最长时间，以便让事务尽量在发起它的那条连接上完成（例如请求、响应，以及对 INVITE 而言非 2xx 的 ACK）。这通常意味着至少 `64*T1` 秒；但若元素中含有使用较大 Timer C 值的 TU，该时长可以更长。

所有 SIP 元素必须同时实现 UDP 与 TCP；可以实现其他协议。
> 把 TCP 对 UA 变成强制要求，是相对 RFC 2543 的重大变化。这是处理更大消息的需要——如下所述，大消息必须使用 TCP。因此即使某元素从不发送大消息，它也可能收到，并必须能够处理。

### 18.1 客户端

#### 18.1.1 发送请求

传输层的客户端一侧负责发送请求与接收响应。传输层的用户把请求、IP 地址、端口、传输方式，以及（组播目的地时）TTL 交给客户端传输。

- 若请求距路径 MTU 在 200 字节以内，或请求大于 1300 字节且路径 MTU 未知，则该请求必须使用符合 RFC 2914 [43] 的拥塞可控传输协议（如 TCP）发送。若这导致传输协议不同于最顶端 Via 中所指示的，则必须修改最顶端 Via 中的取值。这可防止消息在 UDP 上被分片，并为较大消息提供拥塞控制。然而实现必须能够处理达到最大数据报包长的消息——UDP 下该长度为 65535 字节（含 IP 与 UDP 头部）。
  > 200 字节的「余量」是为了容纳「SIP 响应可能比请求更大」这一事实（例如响应中会追加 Record-Route 值）。有了这份额外余量，即使请求与响应大小有差，在 IPv4 上（IP/UDP 约耗 30 字节，假设无 IPSec）响应比请求大约 170 字节仍不会被分片。当路径 MTU 未知时取 1300，是基于以太网 MTU 为 1500 字节的假设。
- 若元素因上述消息大小约束而改用 TCP 发送（本来会用 UDP），且建立连接的尝试产生了 ICMP「Protocol Not Supported」或导致 TCP reset，则该元素应当改用 UDP 重试该请求。
  > 这纯粹是为了向不支持 TCP 的 RFC 2543 实现提供向后兼容。预计该行为会在本规范的未来修订版本中被废弃。
- 客户端向组播地址发送请求时，必须在其 Via 头部字段值中加入 `maddr` 参数，其值为目的组播地址；对 IPv4，应当加入 `ttl` 参数且值为 1。本规范未定义 IPv6 组播的用法，将来有需要时另行标准化。
  > 这些规则导致 SIP 中组播存在有意为之的限制：其主要功能是提供「单跳发现式」服务，把请求投递给一组同质服务器，且只需处理其中任意一个的响应。这对注册最为有用。事实上按 §17.1.3 的事务处理规则，客户端事务会接受第一个响应，并把其余视为重传——因为它们都含有相同的 Via branch 标识。
- 发送请求之前，客户端传输必须在 Via 头部字段中插入 `sent-by` 的值，其内容是一个 IP 地址或主机名加端口（建议使用 FQDN）。该字段在某些条件下用于发送响应。若端口缺失，默认取值取决于传输：UDP、TCP 与 SCTP 为 5060，TLS 为 5061。
- 可靠传输：响应通常在收到请求的那条连接上发送。因此客户端传输必须准备好在发送请求的同一连接上接收响应。在错误情形下，服务器可能尝试新开一条连接来发响应；为处理该情形，传输层必须还准备好在「请求发出的源 IP 地址 + `sent-by` 中的端口号」上接受入连接，也必须准备好在服务器依据 [4] 第 5 节的程序所可能选定的任何地址与端口上接受入连接。
- 不可靠单播传输：客户端传输必须准备好在「发送请求的源 IP 地址 + `sent-by` 中的端口号」上接收响应（因为响应会发回源地址）；并且与可靠传输一样，某些情况下响应会被发往别处，因此客户端必须准备好接收服务器依 [4] 第 5 节程序所选定的任何地址与端口上的响应。
- 组播：客户端传输必须准备好在「请求发往的同一组播组与端口」上接收响应（即它必须是所发请求那个组播组的成员）。
- 若请求的目的 IP 地址、端口与传输上已有连接存在，建议使用该连接发送请求，但可以新开连接使用。
- 组播发送时，按传输用户提供的组地址、端口与 TTL 发送；单播不可靠传输时，按传输用户提供的 IP 地址与端口发送。

#### 18.1.2 接收响应

收到响应时，客户端传输检查顶端 Via 头部字段值。若其中 `sent-by` 的值与本客户端传输被配置为插入请求的值不对应，该响应必须被静默丢弃。

若存在任何客户端事务，客户端传输用 §17.1.3 的匹配程序尝试把响应匹配到已有事务：匹配到则必须交给该事务；否则必须交给核心（无论无状态代理、有状态代理还是 UA）进一步处理。这些「游离」响应的处理取决于核心类型（例如代理会转发，UA 会丢弃）。

### 18.2 服务器

#### 18.2.1 接收请求

服务器应当准备好在任何「IP 地址、端口、传输」组合上接收请求——只要该组合可能是对用于与该服务器通信的 SIP 或 SIPS URI 做 DNS 查询 [4] 的结果。这里的「对外提供（handing out）」包括：把 URI 放在 REGISTER 请求或重定向响应的 Contact 中、放在请求或响应的 Record-Route 中，也包括把它放在网页或名片上。

同时建议服务器在所有公共接口上监听默认 SIP 端口（TCP/UDP 为 5060，TLS over TCP 为 5061）；典型例外是私有网络，或同一主机上运行多个服务器实例。服务器在任何接口与端口上监听 UDP，就必须在相同端口与接口上监听 TCP——因为消息过大时必须改用 TCP 而非 UDP。反之则不然：服务器不必因为监听了某地址端口的 TCP 就也监听其 UDP（当然可能出于其他原因需要监听 UDP）。

服务器传输在任何传输上收到请求时，必须检查顶端 Via 头部字段值中 `sent-by` 的值。若 `sent-by` 的 host 部分含域名，或其含的 IP 地址与数据包源地址不同，服务器必须在该 Via 头部字段值中加入 `received` 参数，且该参数必须为收到该数据包的源地址。这是为了协助服务器传输层发送响应（响应必须发到请求而来的源 IP 地址）。

例如收到的请求（部分）为：

```
INVITE sip:bob@Biloxi.com SIP/2.0
Via: SIP/2.0/UDP bobspc.biloxi.com:5060
```

该请求的源 IP 地址为 192.0.2.4。在把请求上交之前，传输层加上 received 参数，于是请求（部分）变为：

```
INVITE sip:bob@Biloxi.com SIP/2.0
Via: SIP/2.0/UDP bobspc.biloxi.com:5060;received=192.0.2.4
```

接着，服务器传输用 §17.2.3 的匹配规则尝试把请求匹配到服务器事务：匹配到则交给该事务处理；未匹配到则交给核心，由核心决定是否为其新建服务器事务。

> 注意：当 UAS 核心对 INVITE 发出 2xx 响应时，服务器事务即被销毁。因此当 ACK 到达时不会存在匹配的服务器事务，依据本规则该 ACK 被交给 UAS 核心处理。

#### 18.2.2 发送响应

服务器传输用响应所对应请求的顶端 Via 头部字段决定把响应发往何处，且必须遵循下列流程：

1. 若 sent-protocol 是可靠传输（TCP、SCTP，或建立其上的 TLS）：必须在仍打开的情况下，使用到「创建该事务的原始请求来源」的既有连接发送响应（这要求服务器传输维护「服务器事务 ↔ 传输连接」的关联）。若该连接已关闭，服务器应当对 `received` 参数中的 IP 地址（若存在）发起新连接，端口用 `sent-by` 中的值，未指定时用该传输的默认端口。若连接尝试失败，服务器应当用 [4] 中面向服务器的程序确定打开连接与发送响应所用的 IP 地址与端口。
2. 否则，若 Via 值含 `maddr` 参数：必须把响应转发到该参数所列地址，端口用 `sent-by` 中指示的（若无则用 5060）。若该地址是组播地址，应当用 `ttl` 参数指示的 TTL 发送（无该参数时用 TTL=1）。
3. 否则（不可靠单播传输），若顶端 Via 含 `received` 参数：必须把响应发往 `received` 中的地址，端口用 `sent-by` 的值（未显式指定时用 5060）。若这样失败（例如触发 ICMP「port unreachable」），应当用 [4] 第 5 节的程序确定发往何处。
4. 否则（无 received 标记）：必须把响应发往 `sent-by` 指示的地址，并使用 [4] 第 5 节的程序。

### 18.3 成帧（Framing）

- 面向消息的传输（如 UDP）：若消息带 Content-Length，则假定消息体含那么多字节。传输包中超出体尾的多余字节必须丢弃。若传输包在消息体结束之前就结束，视为错误：若是响应，必须丢弃；若是请求，元素应当生成 400（Bad Request）。若消息没有 Content-Length，则假定消息体在传输包结尾处结束。
- 面向流的传输（如 TCP）：Content-Length 头部字段指示消息体大小。面向流的传输必须使用 Content-Length。

### 18.4 错误处理

错误处理与消息是请求还是响应无关。

- 若传输用户要求经不可靠传输发送消息，而结果是 ICMP 错误，行为取决于 ICMP 类型：主机/网络/端口/协议不可达错误，或参数问题错误，应当使传输层向传输用户通知发送失败；源抑制（source quench）与 TTL 超限错误应当被忽略。
- 若传输用户要求经可靠传输发送请求，而结果是连接失败，传输层应当向传输用户通知发送失败。

## 19 公共消息成分（Common Message Components）

SIP 消息中有些成分出现在多个位置（有时还在消息之外），值得单独讨论。

### 19.1 SIP 与 SIPS 统一资源标识符

SIP 或 SIPS URI 标识一个通信资源。与其他 URI 一样，它们可以被放在网页、电子邮件或印刷资料中；它们包含足以与该资源发起并维持通信会话的信息。

通信资源的例子包括：在线服务的一个用户；多线电话上的一个外观（appearance）；消息系统上的一个邮箱；网关服务处的一个 PSTN 号码；组织内的一个群组（如 "sales" 或 "helpdesk"）。

SIPS URI 指明该资源必须以安全方式联系：特别地，UAC 与拥有该 URI 的域之间必须使用 TLS；此后从该域出发以安全通信到达用户，具体安全机制取决于该域的政策。任何由 SIP URI 描述的资源，只要改变方案名，就可以「升级」为 SIPS URI，以表明希望安全地与该资源通信。

#### 19.1.1 SIP 与 SIPS URI 的成分

`sip:` 与 `sips:` 方案遵循 RFC 2396 [5] 的指南，形式类似 mailto URL，允许指定 SIP 请求头部字段与 SIP 消息体——这使得通过网页或邮件中的 URI 发起会话时，可以指定其主题、媒体类型或紧急程度。正式语法见第 25 章，SIP URI 的一般形式为：

```
sip:user:password@host:port;uri-parameters?headers
```

SIPS URI 的格式相同，只是方案为 `sips`。各成分含义：

- user：被寻址主机上某个特定资源的标识符（这里的「host」常指一个域）。URI 的 `userinfo` 由 user 字段、password 字段与其后的 `@` 组成，是可选的：当目的主机没有「用户」概念，或主机本身就是被标识的资源时可以省略。若 SIP/SIPS URI 中出现了 `@`，则 user 字段不得为空。
  若被寻址主机能够处理电话号码（例如互联网电话网关），可以用 RFC 2806 [9] 定义的 telephone-subscriber 字段填充 user 字段；其在 SIP/SIPS URI 中的转义规则见 §19.1.2。
- password：与用户关联的密码。语法允许出现，但不建议使用，因为在 URI 这类明文中传递认证信息在几乎所有使用过它的场合都被证明是安全风险（例如在该字段中传送 PIN 就是把 PIN 暴露出去）。
  > password 只是 user 部分的一个扩展。不愿赋予其特殊意义的实现，可以简单地把 `user:password` 当作单个字符串处理。
- host：提供该 SIP 资源的主机，可以是全限定域名或数字形式的 IPv4/IPv6 地址；尽可能使用 FQDN 是建议的。
- port：请求要发送到的端口号。
- URI 参数：影响由该 URI 构造的请求的参数，加在 hostport 之后，以分号分隔，形式为 `parameter-name "=" parameter-value`。URI 中可以包含任意数量的参数，但任何给定 parameter-name 不得出现多次。该可扩展机制包含 `transport`、`maddr`、`ttl`、`user`、`method` 与 `lr` 五个参数：
  - transport：决定发送 SIP 消息所用的传输机制（见 [4]）。SIP 可以使用任何网络传输协议；已为 UDP（RFC 768 [14]）、TCP（RFC 761 [15]）与 SCTP（RFC 2960 [16]）定义了参数名。对 SIPS URI，transport 参数必须指示可靠传输。
  - maddr：指示为该用户联系哪个服务器地址，覆盖由 host 字段导出的任何地址。存在 maddr 时，URI 的端口与传输成分适用于 maddr 值所指示的地址。[4] 描述如何结合 transport、maddr 与 hostport 得到发送请求的目的地址、端口与传输。
    > maddr 曾被当作一种简单的宽松源路由手段，用于指定途中必须经过的代理。强烈不鼓励继续这样使用（支撑它的机制已被弃用）；实现应改用本文档的 Route 机制，必要时建立已存在的路由集（见 §8.1.1.1），这样能用完整 URI 描述要经过的节点。
  - ttl：决定 UDP 组播报文的 TTL 值，仅当 maddr 是组播地址且传输协议为 UDP 时才允许使用。例如：`sip:alice@atlanta.com;maddr=239.255.255.1;ttl=15`。
  - user：telephone-subscriber 字符串的有效集合是 user 字符串有效集合的子集；该参数用于把电话号码与「恰好形似电话号码」的用户名区分开。若 user 字符串含有按 telephone-subscriber 格式化的电话号码，应当存在 `user=phone`。即使没有该参数，SIP/SIPS URI 的接收方可以在本地用户名字符集限制允许时，把 @ 之前部分解释为电话号码。
  - method：可以指定由该 URI 构造的 SIP 请求所使用的方法。
  - lr：存在时表明该资源的负责元素实现了本文档规定的路由机制。该参数会出现在代理写入 Record-Route 的 URI 中，也可能出现在已存在路由集的 URI 中。它用于与实现 RFC 2543（及 bis-05 之前草案）严格路由机制的系统保持向后兼容：准备基于不含该参数的 URI 发送请求的元素，可以假定接收元素实现严格路由，并重新格式化消息以保留 Request-URI 中的信息。
  - 由于 uri-parameter 机制可扩展，SIP 元素必须静默忽略其不理解的任何 uri-parameter。
- Headers：要包含在由该 URI 构造的请求中的头部字段。可用 URI 中的 `?` 机制指定头部字段，头部名与值以 `&` 分隔的 `hname = hvalue` 对编码；特殊的 hname `body` 表示相应 hvalue 就是该 SIP 请求的消息体。

表 1：SIP/SIPS URI 各成分在不同上下文中的使用与默认值（`m` 强制，`o` 可选，`-` 不允许；处理 URI 的元素应当忽略出现的、不允许的成分）

| 成分 | 默认值 | Req-URI | To | From | Contact(dialog) | Contact(reg./redir.) | R-R/Route | external |
|------|--------|---------|----|----|----|----|----|----|
| user | -- | o | o | o | o | o | o | o |
| password | -- | o | o | o | o | o | o | o |
| host | -- | m | m | m | m | m | m | m |
| port | (1) | o | - | - | o | o | o | o |
| user-param | ip | o | o | o | o | o | o | o |
| method | INVITE | - | - | - | - | - | - | o |
| maddr-param | -- | o | - | - | o | o | - | o |
| ttl-param | 1 | o | - | - | o | - | - | o |
| transp.-param | (2) | o | - | - | o | o | o | o |
| lr-param | -- | o | - | - | - | o | o | o |
| other-param | -- | o | o | o | o | o | o | o |
| headers | -- | - | - | - | o | - | o | o |

> (1) 默认端口取决于传输与方案：`sip:` 用 UDP/TCP/SCTP 时为 5060；`sip:` 用 TLS over TCP 以及 `sips:` over TCP 时为 5061。
> (2) 默认传输取决于方案：`sip:` 为 UDP；`sips:` 为 TCP。

Contact 头部字段中的 URI 限制随上下文不同：一套适用于建立与维护对话的消息（INVITE 及其 200（OK）响应），另一套适用于注册与重定向消息（REGISTER、其 200（OK）响应，以及对任何方法的 3xx 类响应）。

#### 19.1.2 字符转义要求

SIP 在定义 SIP URI 中必须转义的字符集合时遵循 RFC 2396 [5] 的要求与指南，并使用其 `%"%" HEX HEX` 转义机制。引自 RFC 2396：某字符若被替换为其转义的 US-ASCII 编码后会改变 URI 语义，则该字符是保留字符；被排除的 US-ASCII 字符（如空格与控制字符）以及用作 URI 定界符的字符也必须转义。URI 中不得出现未转义的空格与控制字符。

对每个成分，合法的 BNF 展开精确定义了哪些字符可以不加转义出现，其余所有字符必须转义。例如 `@` 不在 user 成分的字符集合中，所以用户名 `j@s0n` 至少要把 @ 编码为 `j%40s0n`。展开 §25 中的 hname 与 hvalue 可知：头部名与值中所有 URI 保留字符必须转义。

telephone-subscriber 是 user 成分的子集，转义有特别考虑：RFC 2806 中 telephone-subscriber 的非保留字符集里，有若干分布在不同语法元素中的字符在用于 SIP URI 时需要转义——凡是出现在 telephone-subscriber 中、但不在 user 规则 BNF 展开中的字符，都必须转义。

> SIP/SIPS URI 的 host 成分中不允许字符转义（`%` 在其展开中不是合法字符）。随着国际化域名（IDN）要求的最终确定，这一点将来可能改变。当前实现不得出于健壮性考虑，把 host 中收到的转义字符当作与其未转义形式字面等价——满足 IDN 要求所需的行为可能有显著差异。

#### 19.1.3 SIP 与 SIPS URI 示例

```
sip:alice@atlanta.com
sip:alice:secretword@atlanta.com;transport=tcp
sips:alice@atlanta.com?subject=project%20x&priority=urgent
sip:+1-212-555-1212:1234@gateway.com;user=phone
sips:1212@gateway.com
sip:alice@192.0.2.4
sip:atlanta.com;method=REGISTER?to=alice%40atlanta.com
sip:alice;day=tuesday@atlanta.com
```

> 最后一个示例 URI 的 user 字段值为 `alice;day=tuesday`。上述转义规则允许分号在该字段中不加转义出现。就本协议而言该字段是不透明的，其结构只对负责该资源的 SIP 元素有意义。

#### 19.1.4 URI 比较

本规范某些操作需要判定两个 SIP 或 SIPS URI 是否等价（例如注册器比较 REGISTER 请求中 Contact URI 的绑定，见 §10.3）。比较规则：

- SIP URI 与 SIPS URI 永远不等价。
- userinfo 的比较大小写敏感（包括含密码的、或格式为 telephone-subscriber 的 userinfo）；除非另有明确定义，其他所有成分的比较大小写不敏感。
- 参数与头部字段的顺序在比较中不重要。
- 除「reserved」集合（RFC 2396 [5]）中的字符外，其他字符与其 `%"%" HEX HEX` 编码等价。
- 由域名经 DNS 查询得到的 IP 地址，与该域名不匹配。
- user、password、host、port 四个成分必须都匹配才算 URI 相等：
  - 省略 user 的 URI 与包含 user 的 URI 不匹配；省略 password 与包含 password 的 URI 不匹配。
  - 省略了某个有默认值的成分的 URI，与显式包含该默认值的 URI 不匹配。例如省略端口的 URI 不匹配显式声明端口 5060 的 URI；transport 参数、ttl 参数、user 参数与 method 组件同理。
    > 规定 `sip:user@host` 与 `sip:user@host:5060` 不等价，是相对 RFC 2543 的一处变更。之所以如此：从 URI 导出地址时，期望「等价的 URI」得到等价的地址。`sip:user@host:5060` 永远解析到端口 5060，而 `sip:user@host` 可能通过 [4] 中详述的 DNS SRV 机制解析到其他端口。
- uri-parameter 的比较：
  - 两个 URI 中都出现的 uri-parameter 必须匹配；
  - 只在一方出现的 `user`、`ttl` 或 `method` 参数，永不匹配（即使另一方取的是默认值）；
  - 含 maddr 的 URI 不匹配不含 maddr 的 URI；
  - 其他只在一方出现的 uri-parameter 在比较时被忽略。
- URI 的 header 成分永不忽略：任何存在的 header 成分必须在两个 URI 中都出现且匹配，两个 URI 才算匹配；匹配规则在各头部字段的 §20 定义中给出。

等价的 URI 集合示例：`sip:%61lice@atlanta.com;transport=TCP` 与 `sip:alice@AtLanTa.CoM;Transport=tcp`；`sip:carol@chicago.com` 与 `sip:carol@chicago.com;newparam=5`（也与 `;security=on` 等价）；参数顺序不同但集合相同的 method/transport 组合；header 顺序不同的 `?subject=...&priority=...`。

不等价的示例：用户名大小写不同（`ALICE` vs `alice`）；省略端口 vs 显式 `:5060`；省略 transport vs `;transport=udp`；`:6000;transport=tcp`；有无 `?Subject=` 头部成分；`sip:bob@phone21.boxesbybob.com` 与 `sip:bob@192.0.2.4`（即便后者正是前者的解析结果）。

> 注意：等价关系不具有传递性。 `A` 与 `A;security=on` 等价，`A` 与 `A;security=off` 等价，但 `A;security=on` 与 `A;security=off` 不等价。

#### 19.1.5 由 URI 构造请求

直接从 URI 构造请求时实现必须谨慎——名片、网页、乃至协议内部来源（如已注册的 contact）中的 URI，都可能含有不合适的头部字段或消息体部分。

- 实现必须在构造出的请求的 Request-URI 中包含所提供的 transport、maddr、ttl 或 user 参数；若 URI 含 method 参数，则必须以其值作为请求的方法，且不得把 method 参数放进 Request-URI；未知的 URI 参数必须放入消息的 Request-URI。
- 实现应当把 URI 中出现的任何 headers 或 body 部分视为「希望包含在消息中」的意愿，并按成分逐个决定是否遵从。
- 实现不应遵从这些显然危险的头部字段：From、Call-ID、CSeq、Via、Record-Route。
- 实现不应遵从任何被请求的 Route 头部字段值，以免在恶意攻击中被当作无意代理。
- 实现不应遵从会使其虚假宣告自身位置或能力的头部字段：Accept、Accept-Encoding、Accept-Language、Allow、Contact（对话用法）、Organization、Supported、User-Agent。
- 实现应当核验所请求的描述性头部字段的准确性：Content-Disposition、Content-Encoding、Content-Language、Content-Length、Content-Type、Date、Mime-Version、Timestamp。
- 若由给定 URI 构造出的请求不是合法的 SIP 请求，则该 URI 无效；实现不得继续发送，而应按该无效 URI 出现的情境采取相应处理。（构造出的请求可能以多种方式非法：头部字段语法错误、URI 参数非法组合、消息体描述不正确等。）
- 发送由 URI 构造的请求可能需要实现不具备的能力（例如 URI 指示了未实现的传输或扩展）。实现应当拒绝发送这类请求，而不是为迁就自身能力去修改它们；实现不得发送需要其不支持的扩展的请求。
  > 例如，这类请求可能由存在的 Require 头部参数、或取值未知或明确不支持的 method URI 参数而形成。

#### 19.1.6 SIP URI 与 tel URL 的关系

把 tel URL（RFC 2806 [9]）转换为 SIP 或 SIPS URI 时，tel URL 中整个 telephone-subscriber 部分（包括其所有参数）都要放进 SIP/SIPS URI 的 userinfo 部分。因此：

```
tel:+358-555-1234567;postd=pp22
  → 正确：sip:+358-555-1234567;postd=pp22@foo.com;user=phone
  → 正确：sips:+358-555-1234567;postd=pp22@foo.com;user=phone
  → 错误：sip:+358-555-1234567@foo.com;postd=pp22;user=phone
```

一般而言，两个等价的 tel URL 以此方式转换后可能得到不等价的 SIP/SIPS URI：SIP/SIPS URI 的 userinfo 按大小写敏感的字符串比较，而 tel URL 中大小写不敏感部分的差异、以及 tel URL 参数顺序的不同，都不影响 tel URL 的等价性，却会影响由此构造的 SIP URI 的等价性。

为缓解该问题，构造 telephone-subscriber 字段以放入 SIP/SIPS URI 的 userinfo 的元素，应当把 telephone-subscriber 中大小写不敏感的部分统一折叠为小写，并按参数名对 telephone-subscriber 的参数做字典序排序——除 `isdn-subaddress` 与 `post-dial` 必须最先出现且按此顺序。（除 future-extension 参数外，tel URL 的所有成分都定义为大小写不敏感地比较。）

#### 19.2 Option Tags（选项标签）

Option tag 是用来 designation SIP 中新增选项（扩展）的唯一标识符，用于 Require（§20.32）、Proxy-Require（§20.29）、Supported（§20.37）与 Unsupported（§20.40）四个头部字段，在这些字段中以 `option-tag = token` 形式出现（token 定义见第 25 章）。

Option tag 必须在标准轨（standards track）RFC 中定义。这是相对过去实践的一处变更，旨在确保持续的厂商间互操作性（讨论见 §20.32 与 §20.37）。IANA 维护一份 option tag 注册表以便查阅。

#### 19.3 tag

`tag` 参数用于 SIP 消息的 To 与 From 头部字段。它是标识对话的一般机制——对话由 Call-ID 加上两个 tag（对话双方各出一个）组合而成。

UA 在对话之外发送请求时只携带 From tag，即提供对话 ID 的「一半」；对话由响应补齐，每个响应在 To 头部字段中贡献另一半。SIP 请求的分叉意味着单个请求可以建立多个对话，这也解释了对「两侧共同参与」的对话标识的需要：若没有接收方的贡献，发起方就无法区分由单个请求建立的多个对话。

- UA 为插入请求或响应而生成 tag 时，必须全局唯一且密码学随机，至少 32 位的随机性。
- 该选取要求的一个推论是：同一个 UA 放入 INVITE 的 From 的 tag，会与它在对该 INVITE 的响应的 To 中放入的 tag 不同。这是为了让 UA 能够「邀请自己加入会话」——这在 PSTN 网关的「发夹（hairpinning）」呼叫中很常见。同理，两个不同呼叫的 INVITE 会有不同的 From tag，两个不同呼叫的响应会有不同的 To tag。
- 除全局唯一这一要求外，tag 生成算法由实现决定。tag 在容错系统中很有用：对话可以在故障后由备用服务器恢复。UAS 可以选择这样的 tag，使备用服务器能够识别某请求属于故障服务器上某对话的一部分，从而判定应当尝试恢复该对话及其关联状态。

## 20 头部字段（Header Fields）

本节给出头部字段全集及其语法、含义与用法；仍用 `[HX.Y]` 指代 HTTP/1.1（RFC 2616 [8]）的第 X.Y 节。字段与方法、代理处理的关系汇总在表 2 与表 3 中。

表列含义：

- where（该字段可用于哪类消息）：`R` = 只能出现在请求；`r` = 只能出现在响应；`2xx`、`4xx` 等数字或范围 = 只能与这些响应码一起使用；`c` = 从请求复制到响应；空白 = 可出现在所有请求与响应。
- proxy（代理可对该字段执行的操作）：`a` = 可添加或拼接（若不存在）；`m` = 可修改已有值；`d` = 可删除值；`r` = 必须能读取该字段，因而不能被加密。
- 各方法列的存在性要求：`c` = 条件性（取决于消息上下文）；`m` = 强制；`m*` = 应当发送，但收方需能处理缺失的情况；`o` = 可选；`t` = 应当发送且需能处理缺失，但若使用面向流的传输（如 TCP）则必须发送；`*` = 当消息体非空时必需（见 §20.14、§20.15、§7.4）；`-` = 不适用。

「可选」意味着元素可以包含该字段，UA 可以在收到时忽略它（唯一例外是 §20.32 讨论的 Require）。「强制」字段在请求中必须存在且必须被接收的 UAS 理解；强制的响应字段在响应中必须存在且必须被 UAC 理解。「不适用」意味着该字段不得出现在请求中；若被误放入，接收的 UAS 必须忽略。对响应同理：UAS 不得放入，UAC 必须忽略。

- UA 应当忽略其不理解的扩展头部参数。
- 某些常用头部名定义了紧凑形式，供消息整体大小成为瓶颈时使用。
- Contact、From、To 含 URI：若 URI 中含逗号、问号或分号，则必须用尖括号 `< >` 包围，所有 URI 参数都在括号内；若未用尖括号包围，则 URI 之后以分号分隔的参数都是头部参数而非 URI 参数。

### 表 2 / 表 3：头部字段汇总（A–O、P–Z）

```
Header field          where   proxy  ACK BYE CAN INV OPT REG
________________________________________________________________
Accept                  R        -    -   o   -   o   m*  o
Accept                 2xx       -    -   -   -   o   m*  o
Accept                 415       -    c   -   c   c   c
Accept-Encoding         R        -    o   -   o   o   o
Accept-Encoding        2xx       -    -   -   o   m*  o
Accept-Encoding        415       -    c   -   c   c   c
Accept-Language         R        -    o   -   o   o   o
Accept-Language        2xx       -    -   -   o   m*  o
Accept-Language        415       -    c   -   c   c   c
Alert-Info              R      ar    -   -   -   o   -   -
Alert-Info             180     ar    -   -   -   o   -   -
Allow                   R        -    o   -   o   o   o
Allow                  2xx       -    o   -   m*  m*  o
Allow                   r        -    o   -   o   o   o
Allow                  405       -    m   -   m   m   m
Authentication-Info    2xx       -    o   -   o   o   o
Authorization           R       o    o   o   o   o   o
Call-ID                 c      r     m   m   m   m   m   m
Call-Info                     ar    -   -   -   o   o   o
Contact                 R       o    -   -   m   o   o
Contact                1xx      -    -   -   o   -   -
Contact                2xx      -    -   -   m   o   o
Contact                3xx     d     -   o   -   o   o   o
Contact                485      -    o   -   o   o   o
Content-Disposition             o    o   -   o   o   o
Content-Encoding                o    o   -   o   o   o
Content-Language                o    o   -   o   o   o
Content-Length                  ar   t   t   t   t   t   t
Content-Type                    *    *   -   *   *   *
CSeq                    c      r     m   m   m   m   m   m
Date                            a    o   o   o   o   o   o
Error-Info           300-699    a    -   o   o   o   o   o
Expires                          -   -   -   o   -   o
From                    c      r     m   m   m   m   m   m
In-Reply-To             R       -    -   -   -   o   -   -
Max-Forwards            R     amr    m   m   m   m   m   m
Min-Expires            423      -    -   -   -   -   -   m
MIME-Version                     o   o   -   o   o   o
Organization                    ar    -   -   -   o   o   o
Priority                R     ar    -    -   -   o   -   -
Proxy-Authenticate     407     ar    -    m   -   m   m   m
Proxy-Authenticate     401     ar    -    o   o   o   o   o
Proxy-Authorization     R     dr     o    o   -   o   o   o
Proxy-Require           R     ar     -    o   -   o   o   o
Record-Route            R     ar     o    o   o   o   o   -
Record-Route          2xx,18x  mr     -    o   o   o   o   -
Reply-To                         -   -   -   o   -   -
Require                        ar    -    c   -   c   c   c
Retry-After     404,413,480,486      -    o   o   o   o   o
                500,503              -    o   o   o   o   o
                600,603              -    o   o   o   o   o
Route                   R    adr      c    c   c   c   c   c
Server                  r            -    o   o   o   o   o
Subject                 R            -    -   -   o   -   -
Supported               R            -    o   o   m*  o   o
Supported               2xx          -    o   o   m*  m*  o
Timestamp                            o    o   o   o   o   o
To                    c(1)    r      m    m   m   m   m   m
Unsupported             420          -    m   -   m   m   m
User-Agent                           o    o   o   o   o   o
Via                     R    amr     m    m   m   m   m   m
Via                    rc    dr      m    m   m   m   m   m
Warning                 r            -    o   o   o   o   o
WWW-Authenticate        401  ar      -    m   -   m   m   m
WWW-Authenticate        407  ar      -    o   -   o   o   o
```

> 表 3 注 (1)：To 为「复制、但可能附加 tag」。列顺序为 ACK / BYE / CAN / INV / OPT / REG。

### 20.1 Accept

语法遵循 [H14.1]，语义也相同，但有一处例外：若不存在 Accept，服务器应当假定默认值为 `application/sdp`。空的 Accept 表示没有任何格式可接受。示例：`Accept: application/sdp;level=1, application/x-private, text/html`

### 20.2 Accept-Encoding

与 Accept 类似，但限定的是可接受的内容编码（content-codings，[H3.5]）；SIP 中的语义与 [H14.3] 完全相同。空的 Accept-Encoding 是允许的，等价于 `Accept-Encoding: identity`（只允许恒等编码，即不编码）。若不存在，服务器应当假定默认值为 identity——这与 HTTP 略有不同（HTTP 中缺失时表示任何编码都可以用，但优先 identity）。示例：`Accept-Encoding: gzip`

### 20.3 Accept-Language

用于请求中，指示响应中原因短语、会话描述、或以消息体承载的状态响应的偏好语言。若不存在，服务器应当假定所有语言都可接受。 语法遵循 [H14.4]，`q` 参数排序规则同样适用。示例：`Accept-Language: da, en-gb;q=0.8, en;q=0.7`

### 20.4 Alert-Info

出现在 INVITE 中时，为 UAS 指定替代铃声；出现在 180（Ringing）中时，为 UAC 指定替代回铃音。典型用法是由代理插入该字段以提供「区分振铃（distinctive ring）」特性。该字段可能引入安全风险，风险及其处理与 §20.9 的 Call-Info 相同（见该节）。此外，用户应当能够选择性地禁用该特性，以防不受信任元素使用该字段造成干扰。示例：`Alert-Info: <http://www.example.com/sounds/moo.wav>`

### 20.5 Allow

列出生成该消息的 UA 所支持的方法集合。当该字段存在时，UA 理解的所有方法（包括 ACK 与 CANCEL）必须被列在其中。Allow 缺失不得被解释为该 UA 不支持任何方法，而只意味着它没有提供关于所支持方法的任何信息。在 OPTIONS 之外的响应中提供 Allow 可以减少所需的消息数。示例：`Allow: INVITE, ACK, OPTIONS, CANCEL, BYE`

### 20.6 Authentication-Info

用于与 HTTP Digest 的相互认证。UAS 可以在「对使用基于 Authorization 的 digest 成功认证的请求」的 2xx 响应中包含该字段。语法与语义遵循 RFC 2617 [17]。示例：`Authentication-Info: nextnonce="47364c23432d2e131a5fb210812c"`

### 20.7 Authorization

包含 UA 的认证凭证。使用概览见 §22.2，与 HTTP 认证合用时的语法语义见 §22.4。
该字段（连同 Proxy-Authorization）打破了关于多值头部的一般规则：它不是逗号分隔列表，但同一字段名可以出现多次，且不得按 §7.3 的一般规则合并为单行。示例：

```
Authorization: Digest username="Alice", realm="atlanta.com",
  nonce="84a4cc6f3082121f32b42a2187831a9e",
  response="7587245234b3434cc3412213e5f113a5432"
```

### 20.8 Call-ID

唯一标识某次邀请或某客户端的全部注册。单次多媒体会议可能产生多个具有不同 Call-ID 的呼叫（例如用户多次把同一个人邀请进同一个长期会议）。Call-ID 大小写敏感，直接逐字节比较。紧凑形式为 `i`。

### 20.9 Call-Info

提供关于主叫或被叫的附加信息（取决于它出现在请求还是响应中）。`purpose` 参数说明该 URI 的用途：`icon` 指定可作为呼叫方/被叫方图标表示的图像；`info` 一般性地描述呼叫方/被叫方（例如一个网页）；`card` 提供名片（例如 vCard [36] 或 LDIF [37] 格式）。更多 token 可通过 IANA 按 §27 的程序注册。
安全提示：若被叫抓取恶意主叫提供的 URI，可能面临显示不当、冒犯、危险或非法内容的风险。因此建议 UA 只在能够验证该字段 originate 元素的真实性并信任该元素时才渲染其信息（该元素不必是对端 UA——代理也可以插入该字段）。

### 20.10 Contact

Contact 值提供一个 URI，其含义随所在请求/响应类型而变。值中可以包含显示名、带 URI 参数的 URI，以及头部参数。本文档定义 Contact 参数 `q` 与 `expires`，它们只在 Contact 出现在 REGISTER 请求/响应或 3xx 响应中时使用；其他参数可由其他规范定义。

- 含显示名时，URI 及其全部 URI 参数必须置于 `< >` 内；若无尖括号，则 URI 之后的所有参数都是头部参数。显示名可以是 token，或（需要更大字符集时）带引号字符串。
- 即使 display-name 为空，若 addr-spec 含逗号、分号或问号，也必须使用 name-addr 形式。 display-name 与 `<` 之间可以有也可以没有 LWS。
- 这些关于解析显示名 / URI 及 URI 参数 / 头部参数的规则，同样适用于 To 与 From。
- 紧凑形式为 `m`（取自 "moved"）。

> Contact 的角色类似 HTTP 的 Location，但 HTTP 只允许一个不加引号的地址。由于 URI 可含逗号与分号作为保留字符，它们容易被误认为头部或参数定界符。

### 20.11 Content-Disposition

描述 UAC/UAS 应如何解释消息体（multipart 时是某个消息体部分）。该字段扩展了 MIME Content-Type（RFC 2183 [18]）。SIP 定义了若干新的 disposition-type：

| 值 | 含义 |
|----|------|
| `session` | 该体部分描述一个会话（呼叫或早期/pre-call 媒体） |
| `render` | 该体部分应当被显示或以其他方式渲染给用户（用 `render` 而非 `inline`，是为了避免「作为整条消息渲染的一部分显示」的含义——SIP 消息的 MIME 体常常并不展示给用户） |
| `icon` | 该体部分含可作为主叫/被叫图标表示的图像，可在收到消息时信息性地渲染，或在对话期间持续显示 |
| `alert` | 该体部分含用于提示用户有请求到达的信息（如音频片段）；例如可在发出 180 Ringing 之后作为电话铃声渲染 |

- 为向后兼容：若 Content-Disposition 缺失，服务器应当假定 `application/sdp` 的体为 `session`，其他内容类型为 `render`；若该字段缺失且无 MIME 类型决定默认值，则假定 `render`。
- 任何会向用户渲染内容的 disposition-type 的 MIME 体，只应在消息被正确认证之后处理。
- `handling` 参数描述 UAS 收到其不理解的内容类型或处置类型时该如何反应，取值 `optional` 与 `required`；若缺失，应当假定值为 `required`（该参数描述见 RFC 3204 [19]）。

### 20.12 Content-Encoding

作为 media-type 的修饰符。存在时其值指示对实体体施加了哪些额外内容编码，因而必须应用哪些解码机制才能得到 Content-Type 所指媒体类型。主要用于让消息体可压缩而不失去其底层媒体类型标识。

- 若施加了多重编码，内容编码必须按其被施加的顺序列出。
- 所有 content-coding 值大小写不敏感；IANA 充当其注册表（语法见 [H3.5]）。
- 客户端可以对请求体施加内容编码，服务器可以对响应体施加，但必须只使用请求中 Accept-Encoding 所列的编码。
- 紧凑形式为 `e`。

### 20.13 Content-Language

见 [H14.12]。示例：`Content-Language: fr`

### 20.14 Content-Length

指示发给接收方的消息体大小（十进制八位组数）。应用应当用该字段指示要传输的消息体大小，不论其实体媒体类型为何；若使用面向流的传输（如 TCP），则该字段必须使用。

- 消息体大小不含分隔头部与体的 CRLF。任何 ≥ 0 的值都是合法值。若消息中没有体，则 Content-Length 必须设为 0。
- 允许省略 Content-Length 简化了动态生成响应的类 cgi 脚本的编写。
- 紧凑形式为 `l`。

### 20.15 Content-Type

指示发给接收方的消息体的媒体类型（`media-type` 定义见 [H3.7]）。若体非空，Content-Type 必须存在。若体为空而 Content-Type 存在，表示该特定类型的体长度为 0（例如一个空音频文件）。紧凑形式为 `c`。

### 20.16 CSeq

请求中的 CSeq 含单个十进制序列号与请求方法。序列号必须可表示为 32 位无符号整数；方法部分大小写敏感。CSeq 用于对话内事务排序、唯一标识事务，以及区分新请求与请求重传。两个 CSeq 相等当且仅当序列号与请求方法都相同。

### 20.17 Date

含日期与时间。与 HTTP/1.1 不同，SIP 只支持最新的 RFC 1123 [20] 日期格式；如 [H3.3]，SIP 把 SIP-date 的时区限定为 `GMT`（RFC 1123 允许任意时区）。RFC 1123 日期大小写敏感。Date 反映请求或响应首次发出的时间。
> 该字段可被没有电池供电时钟的简单端系统用来获知当前时间；但 GMT 形式要求客户端知道自己与 GMT 的偏移。

### 20.18 Error-Info

提供指向「关于该错误状态响应的附加信息」的指针。
> SIP UAC 的人机界面能力差别很大（PC 软客户端的弹窗与音频、经网关连接的"黑"电话只有音频）。与其迫使产生错误的服务器在「发送带详细原因短语的错误状态码」与「播放录音」之间二选一，Error-Info 允许两者同时发送，由 UAC 选择向主叫呈现哪一种错误指示。

UAC 可以把 Error-Info 中的 SIP/SIPS URI 当作重定向中的 Contact 处理并生成新的 INVITE（从而建立一个录音公告会话）；非 SIP URI 可以渲染给用户。示例：

```
SIP/2.0 404 The number you have dialed is not in service
Error-Info: <sip:not-in-service-recording@atlanta.com>
```

### 20.19 Expires

给出消息（或其内容）过期之后的相对时间，确切含义取决于方法。INVITE 中的过期时间不影响由该邀请产生的实际会话的持续时长（但会话描述协议可能提供表达会话时长上限的能力）。值是从收到请求起算的 0 到 (2^32)−1 之间的十进制整数秒。

### 20.20 From

指示请求的发起者（可能与对话的发起者不同——被叫发给主叫的请求使用的是被叫的地址）。可选的 `display-name` 用于由人机界面渲染；系统应当在需要隐藏客户端身份时使用显示名 `Anonymous`。即使 display-name 为空，若 addr-spec 含逗号、问号或分号，也必须使用 name-addr 形式（语法问题见 §7.3.1）。

两个 From 相等的条件：URI 匹配且参数匹配；一方存在而另一方不存在的扩展参数在比较时被忽略——这意味着显示名以及有无尖括号不影响匹配。紧凑形式为 `f`。

### 20.21 In-Reply-To

枚举本次呼叫所引用或回应的 Call-ID（客户端可以缓存这些 Call-ID，然后在回拨时纳入该字段）。
> 这使得自动呼叫分配系统能够把回拨路由到首次呼叫的发起者；也使被叫能够过滤呼叫，只接受自己发起过的呼叫的回拨。该字段不能替代请求认证。

### 20.22 Max-Forwards

必须（must）用于任何 SIP 方法，限制可以把请求转发给下一个下游服务器的代理或网关数量；也可用于客户端追踪看似在中途失败或环路的请求链。值是 0–255 的整数，表示该消息还被允许转发多少次，每个转发它的服务器都减一。推荐初值 70。
该字段应当由那些无法以其他方式保证环路检测的元素插入，例如 B2BUA 应当（should）插入 Max-Forwards。

### 20.23 Min-Expires

传达该服务器所管理的软状态元素（包括注册器存储的 Contact 头部字段）所支持的最小刷新间隔。值为 0 到 (2^32)−1 的十进制整数秒。在 423（Interval Too Brief）响应中的使用见 §10.2.8、§10.3 与 §21.4.17。

### 20.24 MIME-Version

见 [H19.4.1]。示例：`MIME-Version: 1.0`

### 20.25 Organization

传达发出该请求/响应的 SIP 元素所属组织的名称；客户端软件可以用它过滤呼叫。

### 20.26 Priority

指示客户端感知的请求紧迫程度，描述该 SIP 请求对接收方人类或其代理应有的优先级（例如可纳入呼叫路由与接听的决策）。不含 Priority 的消息应当被当作 `normal` 处理。该字段不影响通信资源的使用（如路由器中的包转发优先级、PSTN 网关的电路接入）。取值可为 `non-urgent`、`normal`、`urgent`、`emergency`，其他地方可以定义更多值。建议`emergency` 只在生命、肢体或财产处于迫在眉睫的危险时使用。除此之外不定义任何语义。
> 这些取值来自 RFC 2076 [38]，外加新增的 `emergency`。

### 20.27 Proxy-Authenticate

值包含一个认证挑战，用法定义见 [H14.33]，进一步细节见 §22.3。

### 20.28 Proxy-Authorization

允许客户端向要求认证的代理标识自己（或其用户）；值包含面向该代理和/或所请求资源 realm 的用户代理论证信息（用法见 §22.3）。该字段（连同 Authorization）打破了关于多值头部名的一般规则：可以出现多次，但不得按 §7.3.1 的一般规则合并为单行。

### 20.29 Proxy-Require

用于指明代理敏感、且代理必须支持的特性。机制细节与用例见 §20.32。

### 20.30 Record-Route

由代理插入请求中，强制该对话内的后续请求经过该代理。与 Route 合用的示例见 §16.12.1。

### 20.31 Reply-To

含一个逻辑回拨 URI，可以不同于 From（例如用于回补未接来电或未建立的会话）。若用户希望保持匿名，应当要么从请求中省略该字段，要么以不泄露私密信息的方式填充。即使 display-name 为空，addr-spec 含逗号、问号或分号时也必须使用 name-addr 形式。

### 20.32 Require

UAC 用它告知 UAS：UAC 期望 UAS 支持某些选项才能处理该请求。虽是可选字段，但一旦出现就不得被忽略。 值含 §19.2 描述的 option tag 列表，每个 option tag 定义一个「必须被理解才能处理请求」的 SIP 扩展（常用于指示一组扩展头部字段必须被理解）。符合本规范的 UAC 必须只包含对应标准轨 RFC 的 option tag。 示例：`Require: 100rel`

### 20.33 Retry-After

可用于 500、503 响应，指示服务预计对请求客户端不可用多久；也可用于 404、413、480、486、600、603 响应，指示被叫预计何时重新可用。值是响应时刻之后的正整数秒（十进制）。可选注释可用于说明回拨时间的附加信息；可选 `duration` 参数指示从可用时刻起可被联系多久，未给 duration 时假定服务无限期可用。示例：`Retry-After: 18000;duration=3600`、`Retry-After: 120 (I'm in a meeting)`

### 20.34 Route

用于强制请求经过所列的一组代理路由。用例见 §16.12.1。

### 20.35 Server

含 UAS 用来处理该请求的软件信息。
> 暴露具体软件版本可能使服务器更容易受到针对已知安全漏洞软件的攻击。实现者应当把 Server 字段做成可配置选项。

### 20.36 Subject

提供摘要或表明呼叫性质，从而无需解析会话描述即可过滤呼叫（会话描述不必使用与邀请相同的主题表述）。紧凑形式为 `s`。

### 20.37 Supported

枚举 UAC 或 UAS 支持的全部扩展，含 §19.2 所述、被该 UA 理解的 option tag 列表。符合本规范的 UA 必须只包含对应标准轨 RFC 的 option tag；为空表示不支持任何扩展。紧凑形式为 `k`。示例：`Supported: 100rel`

### 20.38 Timestamp

描述 UAC 向 UAS 发送请求的时刻。对含该字段请求的响应生成细节见 §8.2.6。虽然本规范未基于该字段定义规范性行为，但它允许扩展或 SIP 应用估计 RTT。

### 20.39 To

指定请求的逻辑接收者。可选 `display-name` 用于人机界面渲染；`tag` 参数是对话标识的通用机制（细节见 §19.3）。To 的相等比较与 From 相同（见 §20.10 的解析规则）。紧凑形式为 `t`。

### 20.40 Unsupported

列出 UAS 不支持的特性；动机见 §20.32。

### 20.41 User-Agent

含发起该请求的 UAC 的软件信息，语义定义见 [H14.43]。
> 同样，暴露具体软件版本会带来风险；实现者应当把 User-Agent 做成可配置选项。

### 20.42 Via

指示请求已经走过的路径，并指示响应应当遵循的路径。Via 值中的 branch ID 参数充当事务标识符，并被代理用于检测环路。

- Via 值含发送所用的传输协议、客户端主机名或网络地址，以及可能希望接收响应的端口；还可以含 `maddr`、`ttl`、`received`、`branch` 等参数（含义与用法在其他章节描述）。符合本规范时，branch 参数的值必须以魔术字 `z9hG4bK` 开头（见 §8.1.1.7）。
- 此处定义的传输协议为 `UDP`、`TCP`、`TLS`、`SCTP`；`TLS` 指 TCP 之上的 TLS。当请求发往 SIPS URI 时，协议仍写 `SIP`，而传输协议写 `TLS`。
- 紧凑形式为 `v`。
- host/网络地址与端口不要求遵循 SIP URI 语法：`:` 与 `/` 两侧允许出现 LWS，例如 `Via: SIP / 2.0 / UDP first.example.com: 4000;ttl=16 ;maddr=224.2.0.1 ;branch=z9hG4bKa7c6a8dlze.1`
- 尽管本规范要求所有请求都带 branch 参数，但该头部字段的 BNF 中它是可选的——这是为了与不必插入 branch 的 RFC 2543 元素互操作。
- 两个 Via 相等的条件：sent-protocol 与 sent-by 相等、参数集合相同，且所有参数的值相等。

示例中消息来自一个具有两个地址（192.0.2.1 与 192.0.2.207）的多归属主机，发送方猜错了将使用的网络接口；erlang.bell-telephone.com 发现不匹配，于是在前一跳的 Via 值中加入了数据包实际来源地址的参数。

### 20.43 Warning

携带关于响应状态的附加信息，随响应发送，含三位数字 warn-code、主机名与 warn-text。`warn-text` 应当使用最可能被接收响应的人类用户理解的自然语言（可基于用户位置、请求中的 Accept-Language、响应中的 Content-Language 等知识决定），默认语言为 i-default [21]。

已定义的 warn-code（首位为 `3` 表示 SIP 专有；1xx 与 2xx 已被 HTTP/1.1 占用）：

| 码 | 名称 | 含义 |
|----|------|------|
| 300 | Incompatible network protocol | 会话描述中一个或多个网络协议不可用 |
| 301 | Incompatible network address formats | 一个或多个网络地址格式不可用 |
| 302 | Incompatible transport protocol | 一个或多个传输协议不可用 |
| 303 | Incompatible bandwidth units | 一个或多个带宽度量单位未被理解 |
| 304 | Media type not available | 一个或多个媒体类型不可用 |
| 305 | Incompatible media format | 一个或多个媒体格式不可用 |
| 306 | Attribute not understood | 一个或多个媒体属性不被支持 |
| 307 | Session description parameter not understood | 未理解上述之外的某个参数 |
| 330 | Multicast not available | 用户所在站点不支持组播 |
| 331 | Unicast not available | 用户所在站点不支持单播（通常因存在防火墙） |
| 370 | Insufficient bandwidth | 会话描述指定或由媒体定义的带宽超出已知可用带宽 |
| 399 | Miscellaneous warning | 文本可含呈现给用户或写入日志的任意信息；收到该警告的系统不得采取任何自动动作 |

> 分段：300–329 保留给会话描述关键字问题；330–339 为基本网络服务；370–379 为定量 QoS 参数；390–399 为其他。更多 warn-code 可通过 IANA 定义（§27.2）。

### 20.44 WWW-Authenticate

值包含一个认证挑战，进一步用法见 §22.2。示例：

```
WWW-Authenticate: Digest realm="atlanta.com",
  domain="sip:boxesbybob.com", qop="auth",
  nonce="f84f1cec41e6cbe5aea9c8e88d359",
  opaque="", stale=FALSE, algorithm=MD5
```

## 21 响应码（Response Codes）

响应码与 HTTP/1.1 一致并有所扩展。并非所有 HTTP/1.1 响应码都适用，本规范只列出适用的那些；其他 HTTP/1.1 响应码不应使用。此外 SIP 定义了新的 6xx 类。

### 21.1 临时（1xx，Provisional）

1xx 表示所联系的服务器正在执行进一步动作、尚无确定答案。若服务器预计取得最终响应需要超过 200 ms，就发送 1xx。注意：1xx 不被可靠传输，也从不导致客户端发送 ACK。临时响应可以包含消息体（含会话描述）。

| 码 | 名称 | 说明 |
|----|------|------|
| **100** | Trying | 请求已被下一跳服务器收到，且正为本次呼叫执行某种未指明的动作（例如正在查询数据库）。与其他临时响应一样，它使 UAC 停止 INVITE 的重传；不同之处在于：100 从不被有状态代理向上转发 |
| **180** | Ringing | 收到 INVITE 的 UA 正在尝试提示用户；可以用于触发本地回铃 |
| **181** | Call Is Being Forwarded | 服务器可以用该码表示呼叫正在被前转到另一组目的地 |
| **182** | Queued | 被叫暂时不可用，但服务器决定排队而非拒绝；被叫可用时会返回适当的最终状态。原因短语可以给出更多细节（如 "5 calls queued; expected waiting time is 15 minutes"）；服务器可以发出多个 182 以更新排队状态 |
| **183** | Session Progress | 用于传达未被其他类别归类的呼叫进展信息；Reason-Phrase、头部字段或消息体都可以用于传达更多细节 |

### 21.2 成功（2xx）

请求成功。

| 码 | 名称 | 说明 |
|----|------|------|
| 200 | OK | 请求已成功；返回的信息取决于请求所使用的方法 |

### 21.3 重定向（3xx）

3xx 给出用户的新位置，或可能满足该呼叫的替代业务的信息。

| 码 | 名称 | 说明 |
|----|------|------|
| **300** | Multiple Choices | 请求中的地址解析到多个选项，各有其具体位置，用户（或 UA）可以选择偏好的通信端点并把请求重定向到那里。响应可以在消息体中列出资源特征与位置供选择（需被 Accept 允许），但尚未为这个消息体定义 MIME 类型。这些选项也应当列为 Contact 字段；与 HTTP 不同，SIP 响应可以包含多个 Contact 字段或一个字段中的地址列表。UA 可以自动用 Contact 值重定向，也可以请用户确认；但本规范不定义任何自动选择的标准 |
| **301** | Moved Permanently | 用户在 Request-URI 处再也找不到，请求客户端应当用 Contact 给出的新地址重试；请求方应当用该新值更新本地目录、地址簿与用户位置缓存，并把未来请求重定向到所列地址 |
| **302** | Moved Temporarily | 客户端应当用 Contact 给出的新地址重试；新请求的 Request-URI 使用响应中 Contact 的值。Contact URI 的有效期可以用 Expires 头部字段或 Contact 的 `expires` 参数指示；代理与 UA 在有效期内可以缓存该 URI。若没有显式过期时间，则该地址只对一次递归有效，且不得为未来事务缓存。 若缓存的 URI 失败，被重定向请求的原 Request-URI 可以再试一次（临时 URI 可能比过期时间更早失效，可能有新的临时 URI 可用） |
| **305** | Use Proxy | 所请求的资源必须经由 Contact 给出的代理访问（Contact 给出代理的 URI）；接收方应通过该代理重复这一次请求。305 只能由 UAS 生成 |
| **380** | Alternative Service | 呼叫未成功，但存在替代业务；替代业务在响应的消息体中描述（其格式本文未定义，可能属于未来标准化对象） |

### 21.4 请求失败（4xx）

4xx 是特定服务器给出的确定性失败响应。客户端不应在未修改（例如补上合适的授权信息）的情况下重试同一请求；但同一请求发给另一服务器可能成功。

| 码 | 名称 | 说明 |
|----|------|------|
| 400 | Bad Request | 因语法畸形而无法理解请求。Reason-Phrase 应当更具体地指出语法问题，如 "Missing Call-ID header field" |
| 401 | Unauthorized | 请求需要用户认证。该响应由 UAS 与注册器发出（代理用 407） |
| 402 | Payment Required | 保留供将来使用 |
| 403 | Forbidden | 服务器理解请求但拒绝执行；授权也无济于事，该请求不应重复 |
| 404 | Not Found | 服务器确定地知道用户在 Request-URI 所指定的域中不存在；当 Request-URI 中的域与接收方所处理的任何域都不匹配时也返回此码 |
| 405 | Method Not Allowed | Request-Line 中的方法可被理解，但对 Request-URI 标识的地址不允许。响应必须包含 Allow，列出该地址的合法方法 |
| 406 | Not Acceptable | 请求所标识的资源只能生成内容特征不符合请求中 Accept 的响应实体 |
| 407 | Proxy Authentication Required | 类似 401，但表示客户端必须首先向代理认证（SIP 接入认证见第 26、22.3 章）。可用于「需要对通信信道（例如电话网关）而非对被叫认证」的应用 |
| 408 | Request Timeout | 服务器未能在合适时间内产生响应（例如未能及时确定用户位置）。客户端可以在之后任何时间不做修改地重复该请求 |
| 410 | Gone | 资源不再在服务器上且不知转发地址，预期该状态是永久的。若服务器无法判定是否永久，应当改用 404 |
| 413 | Request Entity Too Large | 实体过大，服务器拒绝处理；可以关闭连接以阻止客户端继续请求。若为临时状况，应当包含 Retry-After 指明何时可再试 |
| 414 | Request-URI Too Long | Request-URI 过长，超出服务器愿意解释的范围 |
| 415 | Unsupported Media Type | 消息体格式不被服务器支持。服务器必须用 Accept、Accept-Encoding 或 Accept-Language（视具体问题而定）返回可接受的格式列表；UAC 的处理见 §8.1.3.5 |
| 416 | Unsupported URI Scheme | Request-URI 的方案对服务器未知。客户端处理见 §8.1.3.5 |
| 420 | Bad Extension | 服务器不理解 Proxy-Require 或 Require 中指定的协议扩展。服务器必须在响应的 Unsupported 中列出不被支持的扩展；UAC 处理见 §8.1.3.5 |
| 421 | Extension Required | UAS 需要某个扩展才能处理请求，而该扩展未列在请求的 Supported 中。此类响应必须包含 Require 列出所需扩展。UAS 不应使用本响应，除非确实无法向客户端提供任何有用业务；更恰当的做法是使用基线 SIP 加上客户端支持的扩展继续处理 |
| 423 | Interval Too Brief | 因请求所刷新资源的过期时间过短而拒绝；可用于注册器拒绝 Contact 过期时间过小的注册。用法与 Min-Expires 见 §10.2.8、§10.3、§20.23 |
| 480 | Temporarily Unavailable | 被叫端系统联系成功但当前不可用（未登录、登录后处于无法通信的状态、或启用了"请勿打扰"）。可以用 Retry-After 指示更合适的呼叫时间；用户也可能在本服务器不知情的其他位置可用。原因短语应当指出更精确的原因（该值应当可由 UA 设置）。可用 486 更精确地表示特定失败原因。当重定向或代理服务器认出 Request-URI 标识的用户、但当前没有其有效转发地址时也返回本码 |
| 481 | Call/Transaction Does Not Exist | UAS 收到的请求不匹配任何现有对话或事务 |
| 482 | Loop Detected | 服务器检测到环路（§16.3 第 4 项） |
| 483 | Too Many Hops | 收到的请求中 Max-Forwards 值为 0 |
| 484 | Address Incomplete | Request-URI 不完整；应当在原因短语中提供额外信息 |
| 485 | Ambiguous | Request-URI 存在歧义。响应可以在 Contact 中列出可能的无歧义地址；但公开这些选项可能侵犯用户或组织的隐私。必须能够配置服务器使其响应 404 或抑制该列表。 |
| 486 | Busy Here | 被叫端系统联系成功，但当前不愿或不能在该端系统上再接呼叫。可以用 Retry-After 指示更好的呼叫时间；用户也可能通过语音信箱等其他途径可用。若客户端知道没有其他端系统能接受本次呼叫，则应当改用 600 |
| 487 | Request Terminated | 请求被 BYE 或 CANCEL 终止；对 CANCEL 请求本身从不返回本码 |
| 488 | Not Acceptable Here | 含义同 606，但只适用于 Request-URI 所寻址的特定资源，且请求在别处可能成功。响应中可以含描述媒体能力的消息体，格式按 INVITE 的 Accept（缺失时用 `application/sdp`），与对 OPTIONS 的 200 的体相同 |
| 491 | Request Pending | 请求到达时，同一对话内该 UAS 已有挂起请求。「冲突（glare）」情形的解决见 §14.2 |
| 493 | Undecipherable | 请求到达的 UAS 含一个加密的 MIME 体，而接收方不具备或不愿提供相应的解密密钥。响应中可以含单个消息体，内应含应当用于加密发给本 UA 的 MIME 体的公钥。用法细节见 §23.2 |

> 484 补充（重叠拨号）：该码允许 overlapped dialing——客户端不知道拨号串长度，于是逐步发送越来越长的串、不断征询用户输入，直到不再收到 484。
> 485 补充：对 `sip:lee@example.com` 的响应可能形如 `SIP/2.0 485 Ambiguous` + 三个 Contact（Carol Lee / Ping Lee / Lee M. Foote）。之所以用与 3xx 不同的状态码，是因为语义不同：300 假定各选项通向同一个人或服务；对 3xx 可以自动选择或顺序搜索，而对 485 需要用户介入。

### 21.5 服务器失败（5xx）

5xx 是服务器自身出错时给出的失败响应。

| 码 | 名称 | 说明 |
|----|------|------|
| 500 | Server Internal Error | 服务器遇到意外状况而无法完成请求。客户端可以显示具体错误，并在数秒后重试；若为临时状况，服务器可以用 Retry-After 指示何时可重试 |
| 501 | Not Implemented | 服务器不支持完成请求所需的功能。UAS 完全不认识该方法且对任何用户都不支持时使用（代理则不论方法一律转发）。注意：服务器认识该方法但不允许/不支持时，应发 405 |
| 502 | Bad Gateway | 服务器作为网关或代理时，从下游服务器收到了无效响应 |
| 503 | Service Unavailable | 因临时过载或维护而暂时无法处理；可以用 Retry-After 指示重试时间。若未给 Retry-After，客户端必须表现得如同收到 500。 收到 503 的客户端（代理或 UAC）应当尝试把请求转发到另一台服务器，且在 Retry-After 指定的时长内不应把任何其他请求发给那台服务器。服务器可以直接拒绝连接或丢弃请求而不用 503 响应 |
| 504 | Server Time-out | 服务器未及时从其访问的外部服务器获得响应。若是在上游服务器 Expires 所定期限内没有响应，应改用 408 |
| 505 | Version Not Supported | 服务器不支持或拒绝支持请求中所用的 SIP 协议主版本（即它无法或不愿用与客户端相同的主版本完成请求，除本错误消息之外） |
| 513 | Message Too Large | 消息长度超出服务器处理能力 |

### 21.6 全局失败（6xx）

6xx 表示服务器拥有关于特定用户（而不仅是 Request-URI 所指的那个实例）的确定性信息。

| 码 | 名称 | 说明 |
|----|------|------|
| 600 | Busy Everywhere | 被叫端系统联系成功，但被叫正忙且此时不愿接听；可以用 Retry-After 指示更好的时间。若被叫不愿透露拒绝原因，改用 603。只在客户端知道没有任何其他端点（如语音信箱）会应答时才返回本码，否则应返回 486 |
| 603 | Decline | 被叫机器联系成功，但用户明确不愿或无法参与；可以用 Retry-After 指示更好的时间。同样只在没有其他端点会应答时才返回 |
| 604 | Does Not Exist Anywhere | 服务器有权威信息表明 Request-URI 中的用户在任何地方都不存在 |
| 606 | Not Acceptable | 用户的代理联系成功，但会话描述的某些方面（所请求的媒体、带宽或寻址样式）不可接受。它表示用户愿意通信但无法充分支持所描述的会话。响应可以在 Warning 中列出不可支持的原因码（见 §20.43），也可以含描述媒体能力的消息体（格式按 INVITE 的 Accept，缺失时 `application/sdp`，同于对 OPTIONS 的 200 的体）。希望协商并不常需要；把新用户邀请进已存在的会议时可能根本无法协商。是否针对 606 采取行动由邀请发起者决定。 同样只在没有其他端点会应答时才返回本码 |

## 22 HTTP 认证的使用（Usage of HTTP Authentication）

SIP 提供基于 HTTP 认证的、无状态的挑战式认证机制。任何时候代理服务器或 UA 收到请求（§22.1 所列例外除外），它可以挑战请求发起者以确认其身份。一旦发起者被识别，请求的接收方应当再判定该用户是否被授权进行该请求。本文档不推荐也不讨论任何具体的授权系统。

本节描述的 Digest（摘要）认证机制只提供消息认证与重放保护，不提供消息完整性或机密性。要防止主动攻击者修改 SIP 请求与响应，必须采取超出 Digest 之上的额外保护措施。

> 由于安全性薄弱，`Basic` 认证的使用已被弃用：服务器不得接受使用 "Basic" 授权方案的凭证，也不得用 "Basic" 挑战客户端。这是相对 RFC 2543 的变更。

### 22.1 框架（Framework）

SIP 认证框架与 HTTP（RFC 2617 [17]）高度平行。特别是 `auth-scheme`、`auth-param`、`challenge`、`realm`、`realm-value` 与 `credentials` 的 BNF 完全相同（但不允许使用 "Basic" 作为方案）。

- 在 SIP 中，UAS 使用 401（Unauthorized）挑战 UAC 的身份。注册器与重定向服务器可以也用 401 做认证；但代理不得使用 401，而可以改用 407（Proxy Authentication Required）。
- Proxy-Authenticate、Proxy-Authorization、WWW-Authenticate、Authorization 在各消息中的出现要求与 RFC 2617 相同。
- 保护域的解释不同：由于 SIP 没有「规范根 URL（canonical root URL）」的概念，HTTP 的 protection space 概念在 SIP 中被重新解释——仅由 realm 字符串定义保护域（RFC 2543 中曾由 Request-URI 与 realm 共同定义）。
  > 旧定义造成不少困惑：UAC 发出的 Request-URI 与挑战服务器收到的可能不同，且 UAC 可能根本不知道最终形态；旧定义还依赖 Request-URI 中存在 SIP URI，似乎排除了其他 URI 方案（如 tel URL）。
- realm 字符串的创建指南（会认证入请求的 UA 或代理的运营者必须遵守）：
  - realm 字符串必须全局唯一；建议包含主机名或域名（遵循 RFC 2617 §3.2.1 的建议）；
  - realm 字符串应当呈现为可渲染给用户的人类可读标识。
  例如：`Authorization: Digest realm="biloxi.com", <...>`
- SIP 认证通常对特定 realm（保护域）有意义；因此对 Digest 认证，每个保护域都有自己的用户名与口令集合。若服务器对某请求不要求认证，它可以接受无口令的默认用户名 `anonymous`。类似地，代表众多用户的 UAC（如 PSTN 网关）可以为其 realm 使用设备专有的用户名与口令，而不是为具体用户的账户。
- 尽管服务器可以合法地挑战大多数 SIP 请求，本文档定义的两个请求在认证上需要特殊处理：ACK 与 CANCEL。
  - 在使用响应携带计算 nonce 所需值的认证方案（如 Digest）下，任何「不取响应」的请求（包括 ACK）都会有问题。因此：INVITE 中被服务器接受的凭证，该服务器对该 ACK 也必须接受。 UAC 创建 ACK 时，会把与之对应的 INVITE 中出现的所有 Authorization 与 Proxy-Authorization 头部字段值原样复制。服务器不得尝试挑战 ACK。
  - 尽管 CANCEL 确实会取响应（2xx），服务器也不得尝试挑战 CANCEL——因为 CANCEL 无法重新提交。一般而言，若 CANCEL 来自发送被取消请求的同一跳（且已具备 §26.2.1 所述的某种传输或网络层安全关联），服务器应当接受它。
- UAC 收到挑战时，如果设备本身尚不知道该 realm 的凭证，就应当把挑战中 `realm` 参数的内容呈现给用户（挑战出现在 WWW-Authenticate 或 Proxy-Authenticate 中）。预先为 UA 配置了本 realm 凭证的服务提供商应当注意：用户在预配置设备上被挑战时，将没有机会提交自己的凭证。
- 最后，即使 UAC 找到了与正确 realm 关联的凭证，这些凭证也可能已失效，或挑战服务器因任何原因不接受它们（尤其是提交无口令的 `anonymous`）。此时服务器可以重复挑战，或返回 403 Forbidden。UAC 不得用刚刚被拒绝的凭证重新尝试该请求（但若 nonce 是 stale 的，请求仍可重试）。

### 22.2 用户到用户认证（User-to-User）

UAS 收到 UAC 的请求时，可以在处理之前认证发起者。若请求未提供凭证（Authorization），UAS 可以以 401 拒绝，从而挑战发起者提供凭证。

- 401 响应中必须包含 WWW-Authenticate；其值至少含一个挑战，指明适用于该 realm 的认证方案与参数。
- 收到 401 后，源 UAC 如果具备能力就应当带正确凭证重新发起请求（可能需要征询发起用户）。一旦提供了凭证（用户直接给出，或从内部钥匙环中发现），UA 应当按「To 头部字段值 + realm」缓存这些凭证，并在下次向该目的地发请求时复用。UA 可以以任何方式缓存凭证。
- 若找不到某 realm 的凭证，UAC 可以用用户名 `anonymous`、口令空串重试。
- 任何希望向 UAS 或注册器认证自己的 UA（通常在收到 401 之后，但不必然），可以在请求中包含 Authorization。其值含面向所请求资源 realm 的 UA 认证信息，以及支持认证与重放保护所需的参数。
- UAC 在收到 401 或 407 后携带凭证重新提交请求时，必须像发送更新请求那样把 CSeq 递增。

```
WWW-Authenticate: Digest
        realm="biloxi.com", qop="auth,auth-int",
        nonce="dcd98b7102dd2f0e8b11d0f600bfb0c093",
        opaque="5ccc069c403ebaf9f0171e9517f40e41"

Authorization: Digest username="bob", realm="biloxi.com",
        nonce="dcd98b7102dd2f0e8b11d0f600bfb0c093",
        uri="sip:bob@biloxi.com", qop=auth, nc=00000001,
        cnonce="0a4f113b",
        response="6629fae49393a05397450978507c4ef1",
        opaque="5ccc069c403ebaf9f0171e9517f40e41"
```

### 22.3 代理到用户认证（Proxy-to-User）

UAC 向代理发请求时，代理可以在处理前认证发起者。若请求未提供 Proxy-Authorization，代理可以以 407 拒绝以挑战发起者。代理必须在 407 消息中填入适用于「所请求资源对应的那个代理」的 Proxy-Authenticate。

- Proxy-Authenticate/Proxy-Authorization 的使用与 [17] 一致，但有一处不同：代理不得向 Proxy-Authorization 添加值。所有 407 响应必须按其他响应的同一程序向上转发给 UAC；由 UAC 负责添加含该代理 realm 凭证的 Proxy-Authorization 值。
  > 若代理自行重新提交请求并加上 Proxy-Authorization，就需要递增 CSeq；而这会导致提交原始请求的 UAC 因 CSeq 不同而丢弃来自 UAS 的响应。
- 收到 407 的源 UAC 如果具备能力就应当带正确凭证重新发起请求，并遵循上文关于响应 401 时如何显示 realm 参数的同一程序。找不到 realm 凭证时可以用 `anonymous`/空口令重试。UAC 也应当缓存重新发起请求所用的凭证。
- 建议的代理凭证缓存规则：若 UA 在某 Call-ID 的请求的 401/407 响应中收到 Proxy-Authenticate 值，则应当在包含同一 Call-ID 的所有后续请求中携带该 realm 的凭证。这些凭证不得跨对话缓存；不过若 UA 已配置其本地出口代理（若存在）的 realm，则可以跨对话缓存该 realm 的凭证。这确实意味着对话中的未来请求可能包含 Route 路径上任何代理都不需要的凭证。
- 一个 Proxy-Authorization 值只适用于其 realm 所标识的那台代理；链式中多个代理时，realm 与该值中 `realm` 参数不匹配的代理不得消费该 Proxy-Authorization 值。
  若使用了不支持 realm 的认证方案，代理必须尝试解析所有 Proxy-Authorization 值以判定是否有它认为有效的凭证——这在大型网络中可能极其耗时，因此代理应当使用支持 realm 的方案。
- 分叉情形：请求被分叉时，多个代理和/或 UAS 都可能想挑战 UAC。此时分叉代理负责把这些挑战聚合到单个响应中：在分叉请求的各响应中收到的每一个 WWW-Authenticate 与 Proxy-Authenticate 值，必须放入分叉代理发给 UA 的那单个响应中；这些头部字段值之间的顺序不重要。
  > 代理发出挑战后，在 UAC 用有效凭证重试之前不会代理该请求。分叉代理可能同时把请求转发给多个要求认证的代理，每个都不会在其 realm 中 UAC 完成认证前转发。若 UAC 不为每个挑战提供凭证，发出挑战的代理就不会把请求转发到用户所在的 UA，分叉的优势也就基本丧失。
- UAC 针对含多个挑战的 401/407 重新提交请求时，可以为每个 WWW-Authenticate 值包含一个 Authorization 值、为每个 Proxy-Authenticate 值包含一个 Proxy-Authorization 值（只要它愿意提供凭证）。如前所述，请求中的多个凭证应当用 `realm` 参数区分。
- 同一 realm 的多个挑战可能出现在同一个 401/407 中（例如分叉请求到达了同一管理域内使用共同 realm 的多台代理）。因此 UAC 重试时可以在 Authorization/Proxy-Authorization 中提供多个带相同 `realm` 值的凭证；同一 realm 应当使用同一份凭证。

### 22.4 Digest 认证方案

本节给出把 HTTP Digest 应用于 SIP 所需的修改与澄清；SIP 中的用法与 HTTP [17] 几乎完全相同。

由于 RFC 2543 基于 RFC 2069 [39] 定义的 HTTP Digest，支持 RFC 2617 的 SIP 服务器必须确保与 RFC 2069 向后兼容（兼容程序见 RFC 2617）。但注意：SIP 服务器不得接受或请求 Basic 认证。

Digest 规则遵循 [17]，把 "HTTP/1.1" 换为 "SIP/2.0"，另有以下差异：

1. 挑战中包含的 URI 的 BNF 为：`URI = SIP-URI / SIPS-URI`。
2. RFC 2617 的 BNF 有一处错误：HTTP Digest 的 Authorization 中 `uri` 参数未加引号（RFC 2617 §3.5 的示例是正确的）。在 SIP 中，`uri` 必须被引号包围。
3. `digest-uri-value` 的 BNF 为：`digest-uri-value = Request-URI`（按第 25 章定义）。
4. RFC 2617 中「基于 Etag 选择 nonce」的示例程序不适用于 SIP。
5. RFC 2617 中关于缓存操作的文字不适用于 SIP。
6. RFC 2617 要求服务器检查请求行中的 URI 与 Authorization 中的 URI 指向同一资源。在 SIP 上下文中，由于某些代理的前转，这两个 URI 可能指向不同用户。因此 SIP 中服务器可以检查 Authorization 中的 Request-URI 是否对应某个它愿意接受转发或直接请求的用户；但两者不等价并不必然是失败。
7. 关于为 Digest 中消息完整性保证而计算 A2 值的澄清：实现者应当在实体体为空（即 SIP 消息没有体）时，假定实体体的哈希取空串的 MD5 哈希，即 `H(entity-body) = MD5("") = "d41d8cd98f00b204e9800998ecf8427e"`。
8. RFC 2617 规定：若未发送 qop 指令，Authorization（及 Proxy-Authorization）中不得发送 cnonce。因此任何依赖 cnonce 的算法（包括 "MD5-Sess"）都要求发送 qop。出于对 RFC 2069 的向后兼容，RFC 2617 中 `qop` 参数是可选的；由于 RFC 2543 基于 RFC 2069，不幸的是对客户端与服务器而言「接收 qop」必须保持可选。然而：服务器在 WWW-Authenticate 与 Proxy-Authenticate 中必须始终发送 `qop` 参数；若客户端在挑战中收到了 `qop`，则在随后的授权头部字段中必须发送 `qop`。

> RFC 2543 不允许使用 Authentication-Info 头部字段（实质上用的是 RFC 2069）。本规范现在允许使用它，因为它提供消息体的完整性校验并支持相互认证。RFC 2617 定义了利用请求中 qop 属性实现向后兼容的机制；服务器必须使用这些机制来判断客户端是否支持 RFC 2617 中 RFC 2069 未规定的新机制。

## 23 S/MIME

SIP 消息携带 MIME 体，而 MIME 标准包含保护 MIME 内容以保证完整性与机密性的机制（包括 `multipart/signed` 与 `application/pkcs7-mime` 等 MIME 类型，见 RFC 1847 [22]、RFC 2630 [23]、RFC 2633 [24]）。但实现者应注意：可能存在少数网络中间设备（不是典型的代理）依赖查看或修改 SIP 消息体（尤其是 SDP），而安全 MIME 会使这类中间设备无法工作（某些类型的防火墙尤其如此）。

> RFC 2543 中描述的、用于加密 SIP 消息头部字段与消息体的 PGP 机制已被弃用。

### 23.1 S/MIME 证书

用于 S/MIME 场景下标识最终用户的证书，与服务器使用的证书有一个重要区别：这类证书不断言持有者身份对应某个特定主机名，而是断言持有者由一个最终用户地址标识。该地址由 SIP 或 SIPS URI 的 `userinfo` + `@` + `domainname` 部分拼接而成（也就是形如 `bob@biloxi.com` 的电子邮件地址），通常对应用户的 AOR。

这些证书还与用于签署或加密 SIP 消息体的密钥关联：体由发送方的私钥签名（发送方可酌情随消息附上自己的公钥），而体用预期接收方的公钥加密。显然，发送方必须事先知道接收方的公钥才能加密消息体。公钥可以存放在 UA 的虚拟钥匙环（keyring）中。

- 每个支持 S/MIME 的用户代理都必须包含一个专用于最终用户证书的钥匙环，在 AOR 与相应证书之间建立映射。随时间推移，用户应当在为同一 AOR 填充信令源 URI（From 头部字段）时使用同一张证书。
- 依赖最终用户证书存在的任何机制都有严重局限：如今几乎没有为最终用户提供证书的统管权威机构。然而用户应当从知名的公共 CA 获取证书；作为替代，用户可以创建自签名证书（其影响在 §26.4.2 中进一步探讨）。在所有 SIP 实体之间已存在既有信任关系的部署中，实现也可以使用预置证书。
- 除获取证书本身的问题之外，分发最终用户证书的知名集中式目录也很少见。不过证书持有者应当在适当的公共目录中公布自己的证书；同样，UAC 应当支持一种机制，用于导入（手工或自动）在公共目录中发现的、与 SIP 请求目标 URI 对应的证书。

### 23.2 S/MIME 密钥交换

SIP 本身也可以用作分发公钥的手段，方式如下：

- 只要 S/MIME for SIP 中使用 CMS SignedData，它就必须包含携带验证签名所需公钥的那张证书。
- UAC 发送含 S/MIME 体的、发起对话的请求，或在对话上下文之外发送 non-INVITE 请求时，应当把体构造为 S/MIME `multipart/signed` 的 CMS SignedData。若所需的 CMS 服务是 EnvelopedData（且已知目标用户的公钥），UAC 应当把 EnvelopedData 封装在 SignedData 中发送。
- UAS 收到含 S/MIME CMS 体（其中包含证书）的请求时，应当先尽可能用可用的 CA 根证书验证该证书；还应当判定证书的 subject（对 S/MIME 而言 SubjectAltName 含相应身份），并与请求的 From 头部字段比较。
  - 若证书无法验证（自签名、或由未知权威签署），或虽可验证但 subject 与请求 From 不对应，UAS 必须把证书状态（含 subject、签署者以及任何密钥指纹信息）通知其用户，并在继续之前征得其明确许可。
  - 若证书验证成功且 subject 对应于请求的 From，或用户（在被告知后）明确授权使用该证书，UAS 应当把该证书加入本地钥匙环，并按持有者的 AOR 索引。
- UAS 发送含 S/MIME 体的、回答对话中第一个请求的响应，或对话上下文之外 non-INVITE 请求的响应时，应当把体构造为 `multipart/signed` 的 CMS SignedData；若需要 EnvelopedData，应当将其封装在 SignedData 中。
- UAC 收到含证书的 S/MIME CMS 响应时，应当先用合适的根证书验证，并判定证书 subject 与响应的 To 字段比较——两者很可能不同，且这并不必然意味着安全被破坏。
  - 若因自签名或未知权威签署而无法验证，UAC 必须把证书状态通知用户并征得明确许可后再继续。
  - 若验证成功且 subject 对应于响应的 To，或用户明确授权使用，UAC 应当把该证书加入本地钥匙环并按 AOR 索引。
  - 若 UAC 在先前事务中尚未将自己的证书传给 UAS，则应当在其下一个请求或响应中使用 CMS SignedData 体。
- 日后，当 UA 收到的请求或响应中的 From 对应于其钥匙环中的某个值时，应当把消息中呈现的证书与钥匙环中已有证书比较。若有差异，UA 必须就证书变更通知用户（最好用能表明这是潜在安全泄露的措辞），并在继续处理信令之前取得用户许可。若用户授权该证书，应当把它与该 AOR 的既有取值并列加入钥匙环。
- 重要提醒：当使用自签名证书或由不出名权威签署的证书时，该密钥交换机制并不保证密钥的安全交换——它易受若干众所周知的攻击。但作者认为其所提供的安全「胜于无」，实际上与广泛使用的 SSH 应用相当（局限在 §26.4.2 详述）。
- 若 UA 收到的 S/MIME 体是用接收方不知道的公钥加密的，它必须以 493（Undecipherable）拒绝该请求。该响应应当在带 `certs-only` "smime-type" 参数的 MIME 体中包含应答方的有效证书（若可能，对应于被拒绝请求 To 中给出的任一 AOR）。
  > 不携带任何证书的 493 表示：应答方不能或不愿使用 S/MIME 加密消息，但仍可能支持 S/MIME 签名。
- 收到含非可选（Content-Disposition 的 handling 参数为 `required`）S/MIME 体的 UA，若该 MIME 类型不被理解，必须以 415 Unsupported Media Type 拒绝请求。发送 S/MIME 而收到该响应的 UA 应当通知用户远端设备不支持 S/MIME，并在合适时可以随后不带 S/MIME 重发请求——但该 415 可能构成一次降级攻击。
- 若 UA 在请求中发送了 S/MIME 体，却收到一个未受保护的 MIME 体响应，UAC 应当通知用户该会话无法被保护。若支持 S/MIME 的 UA 收到带未保护体的请求，不应用受保护的体应答；但若它预期发送方会使用 S/MIME（例如该发送方的 From 值对应其钥匙串中的某个身份），则 UAS 应当通知用户该会话无法被保护。
- 上述若干情形都要求在出现异常的证书管理事件时通知用户。用户该怎么做？首先，证书意外变化、或预期有安全时却没有安全，是值得警惕的理由，但不必然表示正在发生攻击。用户可以中止连接尝试或拒接收到的连接请求（电信术语：挂机再打）；也可以用其他手段联系对方并确认其密钥确实合法变更了。注意用户有时是被迫更换证书的（例如怀疑私钥保密性被破坏）：私钥不再私有时，用户必须合法地生成新密钥，并与所有持有其旧密钥的用户重新建立信任。
- 最后，若在对话过程中 UA 收到 CMS SignedData 消息中的证书与该对话先前交换的证书不一致，UA 必须把该变化通知用户，最好使用能表明这是潜在安全泄露的措辞。

### 23.3 保护 MIME 体

对 SIP 有两类安全 MIME 体值得关注；使用它们应遵循 S/MIME 规范 [24]，但有以下几处变化：

- `multipart/signed` 必须只与 CMS 分离签名（detached signature）一起使用——以便与不符合 S/MIME 的接收方保持向后兼容。
- S/MIME 体应当带 Content-Disposition 头部字段，且 `handling` 参数的值应当为 `required`。
- 若 UAC 钥匙环中没有与目标 AOR 关联的证书，它就无法发送加密的 `application/pkcs7-mime` MIME 消息。UAC 可以在初始请求（例如 OPTIONS）中带上 CMS 分离签名，以向对端索取其证书（签名应当覆盖一个 §23.4 所述类型的 `message/sip` 体）。
  > 未来的 S/MIME 标准化工作可能定义不基于证书的密钥。
- S/MIME 体的发送方应当使用 `SMIMECapabilities` 属性（见 [24] §2.5.2）表达其后续通信的能力与偏好。尤其可以使用 `preferSignedData` 能力来鼓励接收方以 CMS SignedData 应答（例如上述 OPTIONS 请求）。
- S/MIME 实现至少必须支持 SHA1 作为数字签名算法、3DES 作为加密算法；其他签名与加密算法可以支持。实现可用 `SMIMECapabilities` 属性协商对这些算法的支持。
  > 注：RFC 3853 后续把这里的强制项由 3DES 更新为 AES，见本合订本第三篇（RFC 3853）。
- SIP 消息中的每个 S/MIME 体应当只用一张证书签名。 若 UA 收到带多个签名的消息，最外层签名应被视为该体的单一证书；不应使用并行签名。

加密 S/MIME SDP 体在 SIP 消息中的示例（星号框内为加密内容）：

```
INVITE sip:bob@biloxi.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Max-Forwards: 70
Contact: <sip:alice@pc33.atlanta.com>
Content-Type: application/pkcs7-mime; smime-type=enveloped-data;
     name=smime.p7m
Content-Disposition: attachment; filename=smime.p7m; handling=required
```

### 23.4 使用 S/MIME 实现 SIP 头部的隐私与完整性：SIP 隧道（Tunneling）

作为为 SIP 头部字段提供一定程度的端到端认证、完整性或机密性的手段，S/MIME 可以把整条 SIP 消息封装进类型为 `message/sip` 的 MIME 体，并对这些体施加与普通 SIP 体相同的 MIME 安全处理。这些被封装的 SIP 请求与响应不构成独立的对话或事务，它们是「外层」消息的一份副本，用于验证完整性或提供附加信息。

- 若 UAS 收到含封装的 `message/sip` S/MIME 体的请求，它应当在响应中携带相同 `smime-type` 的封装 `message/sip` 体。
- 任何传统 MIME 体（例如 SDP）应当附着到「内层」消息上，以便同样受益于 S/MIME 保护。若请求中还应传输某些未受保护的 MIME 类型，`message/sip` 体可以作为 MIME `multipart/mixed` 的一部分发送。

#### 23.4.1 SIP 头部的完整性与机密性属性

使用 S/MIME 完整性或机密性机制时，「内层」与「外层」消息的取值可能不一致。本节给出本文档所有头部字段在出现这类差异时的处理规则。（注意：为了做宽松的时间戳，所有封装 `message/sip` 的 SIP 消息应当在内、外层头部中都含 Date。）

① 完整性：执行完整性检查时，应当用第 20 章描述的 SIP 比较规则，把签名体中的头部字段值与「外层」消息中的对应值匹配，以此判定该字段的完整性。

- 可以由代理合法修改的头部字段：Request-URI、Via、Record-Route、Route、Max-Forwards、Proxy-Authorization。若这些字段端到端不完整，实现不应将其视为安全破坏。
- 本文档定义的任何其他头部字段发生变化都构成完整性违规；必须把差异通知用户。

② 机密性：消息被加密时，加密体中可能出现外层消息中不存在的头部字段。

- 必须始终保留明文版本的字段（因为它们是请求/响应的必需字段）：To、From、Call-ID、CSeq、Contact。为 Call-ID、CSeq 或 Contact 提供加密替代方案多半没有意义，但允许为外层的 To 或 From 提供替代值。
  > 加密体中的取值不用于标识事务或对话，仅作信息用途。若加密体中的 From 与外层不同，应当把内层值显示给用户，但不得把它用于未来消息的外层头部。
- UA 主要想加密的是具有端到端语义的字段：Subject、Reply-To、Organization、Accept、Accept-Encoding、Accept-Language、Alert-Info、Error-Info、Authentication-Info、Expires、In-Reply-To、Require、Supported、Unsupported、Retry-After、User-Agent、Server、Warning。若加密体中存在其中任何一个，应当用它们取代任何外层字段（无论是显示给用户还是设置 UA 内部状态）；但不应用于未来消息的外层头部。
- Date 若存在，内层与外层必须完全相同。
- 由于 MIME 体附着在内层消息上，实现通常会加密 MIME 相关字段：MIME-Version、Content-Type、Content-Length、Content-Language、Content-Encoding、Content-Disposition。外层消息则带有面向 S/MIME 体的正确 MIME 头部。这些字段（及其引导的任何 MIME 体）应当按在 SIP 消息中收到的普通 MIME 头部与 MIME 体处理。
- 加密以下字段并不特别有用：Min-Expires、Timestamp、Authorization、Priority、WWW-Authenticate；上一小节所列「可被代理修改」的字段也属于此类。若外层消息中没有这些字段，UA 不应把它们放进内层；在加密体中收到这些字段的 UA 应当忽略其加密值。
- SIP 的扩展可能定义新头部字段；这些扩展的作者应当描述其完整性与机密性属性。若 SIP UA 遇到存在完整性违规的未知头部字段，必须忽略该字段。

#### 23.4.2 隧道的完整性与认证

若发送方希望保护的头部字段被复制进一个用 CMS 分离签名签署的 `message/sip` MIME 体中，则在 S/MIME 体内封装 SIP 消息可以为头部字段提供完整性。

- 只要 `message/sip` 体至少包含基本的对话标识符（To、From、Call-ID、CSeq），签名 MIME 体就能提供有限的认证：至少，即使用于签名的证书为接收方所不知且无法验证，该签名仍可用于确认「对话中较后的请求」与「发起该对话者」由同一证书持有者发出。若接收方有更强的理由信任该证书（能够验证它、从可信库获取、或已频繁使用），则该签名可作为对证书 subject 身份的更强断言。
- 为消除「整体头部字段被增加或删除」造成的混淆，发送方应当在签名体中复制请求中的全部头部字段。任何需要完整性保护的消息体必须附着到内层消息。
- 若带签名体的消息中存在 Date，接收方应当（在适用时）把它与自己的内部时钟比较。若检测到显著的时间偏差（量级在一小时或以上），UA 应当向用户告警该异常，并指出这是一次潜在的安全泄露。
- 若接收方检测到消息的完整性违规，可以以 403（Forbidden）拒绝该请求，或终止现有对话。UA 应当把此情形通知用户并征询明确的处置指示。

（隧道 `message/sip` 体的完整报文示例见原文 §23.4.2：外层 INVITE 带 `multipart/signed`，内层为完整的 `message/sip`（含 SDP），附 `application/pkcs7-signature` base64 签名部分。）

#### 23.4.3 隧道的加密

也可以用该机制在 CMS EnvelopedData 中加密 `message/sip` MIME 体。但实践中，大多数头部字段至少对网络有一些用处；S/MIME 使用加密的一般目的往往是保护 SDP 这类消息体而非头部。某些信息性头部（如 Subject、Organization）或许值得端到端安全；未来 SIP 应用定义的头部也可能需要混淆。

加密头部的另一个可能应用是选择性匿名：可以构造一个 From 不含任何个人信息的请求（例如 `sip:anonymous@anonymizer.invalid`），而把含发起者真实 AOR 的第二个 From 加密进 `message/sip` MIME 体，使其只对对话端点可见。

> 注意：若把该机制用于匿名，接收方就不能再用外层 From 作为其证书钥匙链的索引去取与发送方关联的正确 S/MIME 密钥；必须先解密消息，并用「内层」From 作为索引。

为提供端到端完整性，加密的 `message/sip` MIME 体应当由发送方签名——这会产生一个 `multipart/signed` MIME 体，其中同时含一个加密体与一个签名，二者类型都是 `application/pkcs7-mime`。（完整报文示例见原文 §23.4.3。）

## 24 示例（Examples）

以下示例为简洁起见，常省略消息体及相应的 Content-Length 与 Content-Type。

### 24.1 注册

Bob 在启动时注册（为简洁，未画出注册通常需要的认证）：

```
        biloxi.com         Bob's
         registrar       softphone
            |                |
            |   REGISTER F1  |
            |<---------------|
            |    200 OK F2   |
            |--------------->|
```

F1 REGISTER（Bob → Registrar）：`REGISTER sip:registrar.biloxi.com SIP/2.0`，Via 带 `branch=z9hG4bKnashds7`，`To: Bob <sip:bob@biloxi.com>`，`From: Bob <...>;tag=456248`，`CSeq: 1826 REGISTER`，`Contact: <sip:bob@192.0.2.4>`，`Expires: 7200`（注册两小时后过期）。

F2 200 OK（Registrar → Bob）：回显 Via 并加 `received=192.0.2.4`；`To: Bob <sip:bob@biloxi.com>;tag=2493k59kd`；`Contact: <sip:bob@192.0.2.4>`；`Expires: 7200`；`Content-Length: 0`。

### 24.2 会话建立

本例给出第 4 节会话建立示例的完整细节（消息流见图 1）。注意这些流展示的是最小必需头部集合——实际中通常还会有 Allow、Supported 等字段。

各消息要点速览（完整报文按原文原样收录于下）：

| 消息 | 方向 | 关键内容 |
|------|------|---------|
| F1 INVITE | Alice → atlanta.com 代理 | `INVITE sip:bob@biloxi.com`，单个 Via（`branch=z9hG4bKnashds8`），Max-Forwards: 70，Call-ID `a84b4c76e66710`，CSeq `314159 INVITE`，Contact `<sip:alice@pc33.atlanta.com>`，Content-Type `application/sdp`，Content-Length 142 |
| F2 100 Trying | atlanta.com 代理 → Alice | 回显 Via 并加 `received=192.0.2.1`；无 tag 的 To；Content-Length 0 |
| F3 INVITE | atlanta.com 代理 → biloxi.com 代理 | 新增顶端 Via（`bigbox3.site3.atlanta.com;branch=z9hG4bK77ef4c2312983.1`），Max-Forwards: 69 |
| F4 100 Trying | biloxi.com 代理 → atlanta.com 代理 | 给上一跳 Via 加 `received=192.0.2.2` |
| F5 INVITE | biloxi.com 代理 → Bob | 新增 Via（`server10.biloxi.com;branch=z9hG4bK4b43c2ff8.1`），Request-URI 改写为 `sip:bob@192.0.2.4`，Max-Forwards: 68 |
| F6 180 Ringing | Bob → biloxi.com 代理 | To 加入 `tag=a6c85cf`，并带 `Contact: <sip:bob@192.0.2.4>` |
| F7/F8 180 Ringing | 两级代理逐跳回传 | 依次移除顶端 Via |
| F9/F10/F11 200 OK | Bob → …→ Alice | 携带 Bob 的 SDP（Content-Length 131）；各跳移除自身 Via 并加 received |
| F12 ACK | Alice → Bob（直连） | `ACK sip:bob@192.0.2.4`，新 branch `z9hG4bKnashds9`，`CSeq: 314159 ACK`，To 带 Bob 的 tag |
| F13 BYE | Bob → Alice（直连） | `BYE sip:alice@pc33.atlanta.com`，Via `192.0.2.4;branch=z9hG4bKnashds10`，From/To 及其 tag 互换，`CSeq: 231 BYE` |
| F14 200 OK | Alice → Bob | 回显 F13 的 Via/From/To/Call-ID/CSeq |

> Bob 的 SIP 电话维护自己独立的 CSeq 编号空间，本例从 231 开始。由于此时是 Bob 发起请求，To 与 From 的 URI 与 tag 已互换。
> 更多的 SIP 消息示例见 SIP Call Flows 文档 [40]。

##### 24.2.1 F1–F14 完整报文（原文原样）

F1 INVITE — Alice → atlanta.com 代理

```text
INVITE sip:bob@biloxi.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
Max-Forwards: 70
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.com>
Content-Type: application/sdp
Content-Length: 142

(Alice's SDP not shown)
```

F2 100 Trying — atlanta.com 代理 → Alice

```text
SIP/2.0 100 Trying
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Content-Length: 0
```

F3 INVITE — atlanta.com 代理 → biloxi.com 代理

```text
INVITE sip:bob@biloxi.com SIP/2.0
Via: SIP/2.0/UDP bigbox3.site3.atlanta.com;branch=z9hG4bK77ef4c2312983.1
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
Max-Forwards: 69
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.com>
Content-Type: application/sdp
Content-Length: 142

(Alice's SDP not shown)
```

F4 100 Trying — biloxi.com 代理 → atlanta.com 代理

```text
SIP/2.0 100 Trying
Via: SIP/2.0/UDP bigbox3.site3.atlanta.com;branch=z9hG4bK77ef4c2312983.1
 ;received=192.0.2.2
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Content-Length: 0
```

F5 INVITE — biloxi.com 代理 → Bob

```text
INVITE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP server10.biloxi.com;branch=z9hG4bK4b43c2ff8.1
Via: SIP/2.0/UDP bigbox3.site3.atlanta.com;branch=z9hG4bK77ef4c2312983.1
 ;received=192.0.2.2
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
Max-Forwards: 68
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.com>
Content-Type: application/sdp
Content-Length: 142

(Alice's SDP not shown)
```

F6 180 Ringing — Bob → biloxi.com 代理

```text
SIP/2.0 180 Ringing
Via: SIP/2.0/UDP server10.biloxi.com;branch=z9hG4bK4b43c2ff8.1
 ;received=192.0.2.3
Via: SIP/2.0/UDP bigbox3.site3.atlanta.com;branch=z9hG4bK77ef4c2312983.1
 ;received=192.0.2.2
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
To: Bob <sip:bob@biloxi.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
Contact: <sip:bob@192.0.2.4>
CSeq: 314159 INVITE
Content-Length: 0
```

F7 180 Ringing — biloxi.com 代理 → atlanta.com 代理

```text
SIP/2.0 180 Ringing
Via: SIP/2.0/UDP bigbox3.site3.atlanta.com;branch=z9hG4bK77ef4c2312983.1
 ;received=192.0.2.2
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
To: Bob <sip:bob@biloxi.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
Contact: <sip:bob@192.0.2.4>
CSeq: 314159 INVITE
Content-Length: 0
```

F8 180 Ringing — atlanta.com 代理 → Alice

```text
SIP/2.0 180 Ringing
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
To: Bob <sip:bob@biloxi.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
Contact: <sip:bob@192.0.2.4>
CSeq: 314159 INVITE
Content-Length: 0
```

F9 200 OK — Bob → biloxi.com 代理

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP server10.biloxi.com;branch=z9hG4bK4b43c2ff8.1
 ;received=192.0.2.3
Via: SIP/2.0/UDP bigbox3.site3.atlanta.com;branch=z9hG4bK77ef4c2312983.1
 ;received=192.0.2.2
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
To: Bob <sip:bob@biloxi.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 131

(Bob's SDP not shown)
```

F10 200 OK — biloxi.com 代理 → atlanta.com 代理

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP bigbox3.site3.atlanta.com;branch=z9hG4bK77ef4c2312983.1
 ;received=192.0.2.2
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
To: Bob <sip:bob@biloxi.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 131

(Bob's SDP not shown)
```

F11 200 OK — atlanta.com 代理 → Alice

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
 ;received=192.0.2.1
To: Bob <sip:bob@biloxi.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 131

(Bob's SDP not shown)
```

F12 ACK — Alice → Bob

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds9
Max-Forwards: 70
To: Bob <sip:bob@biloxi.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 ACK
Content-Length: 0

   The media session between Alice and Bob is now established.

   Bob hangs up first.  Note that Bob's SIP phone maintains its own CSeq
   numbering space, which, in this example, begins with 231.  Since Bob
   is making the request, the To and From URIs and tags have been
   swapped.
```

F13 BYE — Bob → Alice

```text
BYE sip:alice@pc33.atlanta.com SIP/2.0
Via: SIP/2.0/UDP 192.0.2.4;branch=z9hG4bKnashds10
Max-Forwards: 70
From: Bob <sip:bob@biloxi.com>;tag=a6c85cf
To: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 231 BYE
Content-Length: 0
```

F14 200 OK — Alice → Bob

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP 192.0.2.4;branch=z9hG4bKnashds10
From: Bob <sip:bob@biloxi.com>;tag=a6c85cf
To: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 231 BYE
Content-Length: 0

   The SIP Call Flows document [40] contains further examples of SIP
   messages.
```

## 25 SIP 协议的扩展 BNF（Augmented BNF for the SIP Protocol）

本文档所有机制都以文字与 RFC 2234 [10] 定义的扩展 Backus-Naur Form（BNF）双重描述。RFC 2234 第 6.1 节定义本规范所用的一组核心规则，此处不再重复；实现者需要熟悉 RFC 2234 的记法与内容才能理解本规范。某些基本规则使用大写，如 `SP`、`LWS`、`HTAB`、`CRLF`、`DIGIT`、`ALPHA` 等；定义中使用尖括号以明确规则名的使用。方括号的使用在语法上是冗余的（用于提高可读性）。

本规范第 25 章的 ABNF 按约定保留英文原样，不作翻译。先按功能分组列出索引，随后把原文 §25.1 的产生式与随附说明全文收录：

| 分组 | 代表产生式 |
|------|-----------|
| 通用与定界 | `generic-message`、`start-line`、`message-header`、`header-name`、`HCOLON`、`TEXT-UTF8`、`LWS` |
| 请求与响应 | `Request-Line`、`Method`、`Status-Line`、`Status-Code`、`Reason-Phrase`、`SIP-Version` |
| 地址与 URI | `SIP-URI`、`SIPS-URI`、`URI-scheme`、`userinfo`、`user`、`password`、`hostport`、`domainname`、`IPv4address`、`IPv6address`、`uri-parameter`、`uri-paramname`、`headers`、`hname`、`hvalue` |
| 地址规格 | `addr-spec`、`name-addr`、`display-name`、`clean-address` |
| 事务与标识 | `Call-ID`、`CSeq`、`seq-number`、`tag`、`branch` |
| Via | `Via`、`via-params`、`via-param`、`sent-protocol`、`protocol-name`、`protocol-version`、`transport`、`sent-by`、`via-extension` |
| 各头部字段 | `To`、`From`、`Max-Forwards`、`Route`、`Record-Route`、`Require`、`Proxy-Require`、`Supported`、`Unsupported`、`Accept`、`Accept-Encoding`、`Accept-Language`、`Alert-Info`、`Authentication-Info`、`Authorization`、`Call-Info`、`Contact`、`Content-*`、`Date`、`Error-Info`、`Expires`、`In-Reply-To`、`Min-Expires`、`MIME-Version`、`Organization`、`Priority`、`Proxy-Authenticate`、`Proxy-Authorization`、`Retry-After`、`Server`、`Subject`、`Timestamp`、`User-Agent`、`Warning`、`WWW-Authenticate` 等 |
| 通用参数与扩展 | `general-param`、`header-param`、`reserved`、`repetitions`、`comment`、`quoted-string`、`token`、`not-special`、`separators`、`NO-WS-CTL`、`ALPHA`、`DIGIT`、`HEX` |

> 阅读建议：以下按原文 §25.1 全文收录，可直接用于实现对照。RFC 5954（第十一篇）对其中 IPv6 字面量的产生式做了必要更正，RFC 8217（第十八篇）澄清了 `name-addr / addr-spec` 的选用约束——两者均已收录在本合订本中，务必一并参考。

##### 25.1 基本规则（Basic Rules）：原文全文

以下为原文 §25.1 的产生式与随附说明，按编校说明第 4 条保留英文原样，不作翻译。

```text
25.1 Basic Rules

   The following rules are used throughout this specification to
   describe basic parsing constructs.  The US-ASCII coded character set
   is defined by ANSI X3.4-1986.

      alphanum  =  ALPHA / DIGIT

   Several rules are incorporated from RFC 2396 [5] but are updated to
   make them compliant with RFC 2234 [10].  These include:

      reserved    =  ";" / "/" / "?" / ":" / "@" / "&" / "=" / "+"
                     / "$" / ","
      unreserved  =  alphanum / mark
      mark        =  "-" / "_" / "." / "!" / "~" / "*" / "'"
                     / "(" / ")"
      escaped     =  "%" HEXDIG HEXDIG

   SIP header field values can be folded onto multiple lines if the
   continuation line begins with a space or horizontal tab.  All linear
   white space, including folding, has the same semantics as SP.  A
   recipient MAY replace any linear white space with a single SP before
   interpreting the field value or forwarding the message downstream.
   This is intended to behave exactly as HTTP/1.1 as described in RFC
   2616 [8].  The SWS construct is used when linear white space is
   optional, generally between tokens and separators.

      LWS  =  [*WSP CRLF] 1*WSP ; linear whitespace
      SWS  =  [LWS] ; sep whitespace

   To separate the header name from the rest of value, a colon is used,
   which, by the above rule, allows whitespace before, but no line
   break, and whitespace after, including a linebreak.  The HCOLON
   defines this construct.

      HCOLON  =  *( SP / HTAB ) ":" SWS

   The TEXT-UTF8 rule is only used for descriptive field contents and
   values that are not intended to be interpreted by the message parser.
   Words of *TEXT-UTF8 contain characters from the UTF-8 charset (RFC
   2279 [7]).  The TEXT-UTF8-TRIM rule is used for descriptive field
   contents that are n t quoted strings, where leading and trailing LWS
   is not meaningful.  In this regard, SIP differs from HTTP, which uses
   the ISO 8859-1 character set.

      TEXT-UTF8-TRIM  =  1*TEXT-UTF8char *(*LWS TEXT-UTF8char)
      TEXT-UTF8char   =  %x21-7E / UTF8-NONASCII
      UTF8-NONASCII   =  %xC0-DF 1UTF8-CONT
                      /  %xE0-EF 2UTF8-CONT
                      /  %xF0-F7 3UTF8-CONT
                      /  %xF8-Fb 4UTF8-CONT
                      /  %xFC-FD 5UTF8-CONT
      UTF8-CONT       =  %x80-BF

   A CRLF is allowed in the definition of TEXT-UTF8-TRIM only as part of
   a header field continuation.  It is expected that the folding LWS
   will be replaced with a single SP before interpretation of the TEXT-
   UTF8-TRIM value.

   Hexadecimal numeric characters are used in several protocol elements.
   Some elements (authentication) force hex alphas to be lower case.

      LHEX  =  DIGIT / %x61-66 ;lowercase a-f

   Many SIP header field values consist of words separated by LWS or
   special characters.  Unless otherwise stated, tokens are case-
   insensitive.  These special characters MUST be in a quoted string to
   be used within a parameter value.  The word construct is used in
   Call-ID to allow most separators to be used.

      token       =  1*(alphanum / "-" / "." / "!" / "%" / "*"
                     / "_" / "+" / "`" / "'" / "~" )
      separators  =  "(" / ")" / "<" / ">" / "@" /
                     "," / ";" / ":" / "\" / DQUOTE /
                     "/" / "[" / "]" / "?" / "=" /
                     "{" / "}" / SP / HTAB
      word        =  1*(alphanum / "-" / "." / "!" / "%" / "*" /
                     "_" / "+" / "`" / "'" / "~" /
                     "(" / ")" / "<" / ">" /
                     ":" / "\" / DQUOTE /
                     "/" / "[" / "]" / "?" /
                     "{" / "}" )

   When tokens are used or separators are used between elements,
   whitespace is often allowed before or after these characters:

      STAR    =  SWS "*" SWS ; asterisk
      SLASH   =  SWS "/" SWS ; slash
      EQUAL   =  SWS "=" SWS ; equal
      LPAREN  =  SWS "(" SWS ; left parenthesis
      RPAREN  =  SWS ")" SWS ; right parenthesis
      RAQUOT  =  ">" SWS ; right angle quote
      LAQUOT  =  SWS "<"; left angle quote
      COMMA   =  SWS "," SWS ; comma
      SEMI    =  SWS ";" SWS ; semicolon
      COLON   =  SWS ":" SWS ; colon
      LDQUOT  =  SWS DQUOTE; open double quotation mark
      RDQUOT  =  DQUOTE SWS ; close double quotation mark

   Comments can be included in some SIP header fields by surrounding the
   comment text with parentheses.  Comments are only allowed in fields
   containing "comment" as part of their field value definition.  In all
   other fields, parentheses are considered part of the field value.

      comment  =  LPAREN *(ctext / quoted-pair / comment) RPAREN
      ctext    =  %x21-27 / %x2A-5B / %x5D-7E / UTF8-NONASCII
                  / LWS

   ctext includes all chars except left and right parens and backslash.
   A string of text is parsed as a single word if it is quoted using
   double-quote marks.  In quoted strings, quotation marks (") and
   backslashes (\) need to be escaped.

      quoted-string  =  SWS DQUOTE *(qdtext / quoted-pair ) DQUOTE
      qdtext         =  LWS / %x21 / %x23-5B / %x5D-7E
                        / UTF8-NONASCII

   The backslash character ("\") MAY be used as a single-character
   quoting mechanism only within quoted-string and comment constructs.
   Unlike HTTP/1.1, the characters CR and LF cannot be escaped by this
   mechanism to avoid conflict with line folding and header separation.

quoted-pair  =  "\" (%x00-09 / %x0B-0C
                / %x0E-7F)

SIP-URI          =  "sip:" [ userinfo ] hostport
                    uri-parameters [ headers ]
SIPS-URI         =  "sips:" [ userinfo ] hostport
                    uri-parameters [ headers ]
userinfo         =  ( user / telephone-subscriber ) [ ":" password ] "@"
user             =  1*( unreserved / escaped / user-unreserved )
user-unreserved  =  "&" / "=" / "+" / "$" / "," / ";" / "?" / "/"
password         =  *( unreserved / escaped /
                    "&" / "=" / "+" / "$" / "," )
hostport         =  host [ ":" port ]
host             =  hostname / IPv4address / IPv6reference
hostname         =  *( domainlabel "." ) toplabel [ "." ]
domainlabel      =  alphanum
                    / alphanum *( alphanum / "-" ) alphanum
toplabel         =  ALPHA / ALPHA *( alphanum / "-" ) alphanum

IPv4address    =  1*3DIGIT "." 1*3DIGIT "." 1*3DIGIT "." 1*3DIGIT
IPv6reference  =  "[" IPv6address "]"
IPv6address    =  hexpart [ ":" IPv4address ]
hexpart        =  hexseq / hexseq "::" [ hexseq ] / "::" [ hexseq ]
hexseq         =  hex4 *( ":" hex4)
hex4           =  1*4HEXDIG
port           =  1*DIGIT

   The BNF for telephone-subscriber can be found in RFC 2806 [9].  Note,
   however, that any characters allowed there that are not allowed in
   the user part of the SIP URI MUST be escaped.

uri-parameters    =  *( ";" uri-parameter)
uri-parameter     =  transport-param / user-param / method-param
                     / ttl-param / maddr-param / lr-param / other-param
transport-param   =  "transport="
                     ( "udp" / "tcp" / "sctp" / "tls"
                     / other-transport)
other-transport   =  token
user-param        =  "user=" ( "phone" / "ip" / other-user)
other-user        =  token
method-param      =  "method=" Method
ttl-param         =  "ttl=" ttl
maddr-param       =  "maddr=" host
lr-param          =  "lr"
other-param       =  pname [ "=" pvalue ]
pname             =  1*paramchar
pvalue            =  1*paramchar
paramchar         =  param-unreserved / unreserved / escaped
param-unreserved  =  "[" / "]" / "/" / ":" / "&" / "+" / "$"

headers         =  "?" header *( "&" header )
header          =  hname "=" hvalue
hname           =  1*( hnv-unreserved / unreserved / escaped )
hvalue          =  *( hnv-unreserved / unreserved / escaped )
hnv-unreserved  =  "[" / "]" / "/" / "?" / ":" / "+" / "$"

SIP-message    =  Request / Response
Request        =  Request-Line
                  *( message-header )
                  CRLF
                  [ message-body ]
Request-Line   =  Method SP Request-URI SP SIP-Version CRLF
Request-URI    =  SIP-URI / SIPS-URI / absoluteURI
absoluteURI    =  scheme ":" ( hier-part / opaque-part )
hier-part      =  ( net-path / abs-path ) [ "?" query ]
net-path       =  "//" authority [ abs-path ]
abs-path       =  "/" path-segments

opaque-part    =  uric-no-slash *uric
uric           =  reserved / unreserved / escaped
uric-no-slash  =  unreserved / escaped / ";" / "?" / ":" / "@"
                  / "&" / "=" / "+" / "$" / ","
path-segments  =  segment *( "/" segment )
segment        =  *pchar *( ";" param )
param          =  *pchar
pchar          =  unreserved / escaped /
                  ":" / "@" / "&" / "=" / "+" / "$" / ","
scheme         =  ALPHA *( ALPHA / DIGIT / "+" / "-" / "." )
authority      =  srvr / reg-name
srvr           =  [ [ userinfo "@" ] hostport ]
reg-name       =  1*( unreserved / escaped / "$" / ","
                  / ";" / ":" / "@" / "&" / "=" / "+" )
query          =  *uric
SIP-Version    =  "SIP" "/" 1*DIGIT "." 1*DIGIT

message-header  =  (Accept
                /  Accept-Encoding
                /  Accept-Language
                /  Alert-Info
                /  Allow
                /  Authentication-Info
                /  Authorization
                /  Call-ID
                /  Call-Info
                /  Contact
                /  Content-Disposition
                /  Content-Encoding
                /  Content-Language
                /  Content-Length
                /  Content-Type
                /  CSeq
                /  Date
                /  Error-Info
                /  Expires
                /  From
                /  In-Reply-To
                /  Max-Forwards
                /  MIME-Version
                /  Min-Expires
                /  Organization
                /  Priority
                /  Proxy-Authenticate
                /  Proxy-Authorization
                /  Proxy-Require
                /  Record-Route
                /  Reply-To

                /  Require
                /  Retry-After
                /  Route
                /  Server
                /  Subject
                /  Supported
                /  Timestamp
                /  To
                /  Unsupported
                /  User-Agent
                /  Via
                /  Warning
                /  WWW-Authenticate
                /  extension-header) CRLF

INVITEm           =  %x49.4E.56.49.54.45 ; INVITE in caps
ACKm              =  %x41.43.4B ; ACK in caps
OPTIONSm          =  %x4F.50.54.49.4F.4E.53 ; OPTIONS in caps
BYEm              =  %x42.59.45 ; BYE in caps
CANCELm           =  %x43.41.4E.43.45.4C ; CANCEL in caps
REGISTERm         =  %x52.45.47.49.53.54.45.52 ; REGISTER in caps
Method            =  INVITEm / ACKm / OPTIONSm / BYEm
                     / CANCELm / REGISTERm
                     / extension-method
extension-method  =  token
Response          =  Status-Line
                     *( message-header )
                     CRLF
                     [ message-body ]

Status-Line     =  SIP-Version SP Status-Code SP Reason-Phrase CRLF
Status-Code     =  Informational
               /   Redirection
               /   Success
               /   Client-Error
               /   Server-Error
               /   Global-Failure
               /   extension-code
extension-code  =  3DIGIT
Reason-Phrase   =  *(reserved / unreserved / escaped
                   / UTF8-NONASCII / UTF8-CONT / SP / HTAB)

Informational  =  "100"  ;  Trying
              /   "180"  ;  Ringing
              /   "181"  ;  Call Is Being Forwarded
              /   "182"  ;  Queued
              /   "183"  ;  Session Progress

Success  =  "200"  ;  OK

Redirection  =  "300"  ;  Multiple Choices
            /   "301"  ;  Moved Permanently
            /   "302"  ;  Moved Temporarily
            /   "305"  ;  Use Proxy
            /   "380"  ;  Alternative Service

Client-Error  =  "400"  ;  Bad Request
             /   "401"  ;  Unauthorized
             /   "402"  ;  Payment Required
             /   "403"  ;  Forbidden
             /   "404"  ;  Not Found
             /   "405"  ;  Method Not Allowed
             /   "406"  ;  Not Acceptable
             /   "407"  ;  Proxy Authentication Required
             /   "408"  ;  Request Timeout
             /   "410"  ;  Gone
             /   "413"  ;  Request Entity Too Large
             /   "414"  ;  Request-URI Too Large
             /   "415"  ;  Unsupported Media Type
             /   "416"  ;  Unsupported URI Scheme
             /   "420"  ;  Bad Extension
             /   "421"  ;  Extension Required
             /   "423"  ;  Interval Too Brief
             /   "480"  ;  Temporarily not available
             /   "481"  ;  Call Leg/Transaction Does Not Exist
             /   "482"  ;  Loop Detected
             /   "483"  ;  Too Many Hops
             /   "484"  ;  Address Incomplete
             /   "485"  ;  Ambiguous
             /   "486"  ;  Busy Here
             /   "487"  ;  Request Terminated
             /   "488"  ;  Not Acceptable Here
             /   "491"  ;  Request Pending
             /   "493"  ;  Undecipherable

Server-Error  =  "500"  ;  Internal Server Error
             /   "501"  ;  Not Implemented
             /   "502"  ;  Bad Gateway
             /   "503"  ;  Service Unavailable
             /   "504"  ;  Server Time-out
             /   "505"  ;  SIP Version not supported
             /   "513"  ;  Message Too Large

Global-Failure  =  "600"  ;  Busy Everywhere
               /   "603"  ;  Decline
               /   "604"  ;  Does not exist anywhere
               /   "606"  ;  Not Acceptable

Accept         =  "Accept" HCOLON
                   [ accept-range *(COMMA accept-range) ]
accept-range   =  media-range *(SEMI accept-param)
media-range    =  ( "*/*"
                  / ( m-type SLASH "*" )
                  / ( m-type SLASH m-subtype )
                  ) *( SEMI m-parameter )
accept-param   =  ("q" EQUAL qvalue) / generic-param
qvalue         =  ( "0" [ "." 0*3DIGIT ] )
                  / ( "1" [ "." 0*3("0") ] )
generic-param  =  token [ EQUAL gen-value ]
gen-value      =  token / host / quoted-string

Accept-Encoding  =  "Accept-Encoding" HCOLON
                     [ encoding *(COMMA encoding) ]
encoding         =  codings *(SEMI accept-param)
codings          =  content-coding / "*"
content-coding   =  token

Accept-Language  =  "Accept-Language" HCOLON
                     [ language *(COMMA language) ]
language         =  language-range *(SEMI accept-param)
language-range   =  ( ( 1*8ALPHA *( "-" 1*8ALPHA ) ) / "*" )

Alert-Info   =  "Alert-Info" HCOLON alert-param *(COMMA alert-param)
alert-param  =  LAQUOT absoluteURI RAQUOT *( SEMI generic-param )

Allow  =  "Allow" HCOLON [Method *(COMMA Method)]

Authorization     =  "Authorization" HCOLON credentials
credentials       =  ("Digest" LWS digest-response)
                     / other-response
digest-response   =  dig-resp *(COMMA dig-resp)
dig-resp          =  username / realm / nonce / digest-uri
                      / dresponse / algorithm / cnonce
                      / opaque / message-qop
                      / nonce-count / auth-param
username          =  "username" EQUAL username-value
username-value    =  quoted-string
digest-uri        =  "uri" EQUAL LDQUOT digest-uri-value RDQUOT
digest-uri-value  =  rquest-uri ; Equal to request-uri as specified
                     by HTTP/1.1
message-qop       =  "qop" EQUAL qop-value

cnonce            =  "cnonce" EQUAL cnonce-value
cnonce-value      =  nonce-value
nonce-count       =  "nc" EQUAL nc-value
nc-value          =  8LHEX
dresponse         =  "response" EQUAL request-digest
request-digest    =  LDQUOT 32LHEX RDQUOT
auth-param        =  auth-param-name EQUAL
                     ( token / quoted-string )
auth-param-name   =  token
other-response    =  auth-scheme LWS auth-param
                     *(COMMA auth-param)
auth-scheme       =  token

Authentication-Info  =  "Authentication-Info" HCOLON ainfo
                        *(COMMA ainfo)
ainfo                =  nextnonce / message-qop
                         / response-auth / cnonce
                         / nonce-count
nextnonce            =  "nextnonce" EQUAL nonce-value
response-auth        =  "rspauth" EQUAL response-digest
response-digest      =  LDQUOT *LHEX RDQUOT

Call-ID  =  ( "Call-ID" / "i" ) HCOLON callid
callid   =  word [ "@" word ]

Call-Info   =  "Call-Info" HCOLON info *(COMMA info)
info        =  LAQUOT absoluteURI RAQUOT *( SEMI info-param)
info-param  =  ( "purpose" EQUAL ( "icon" / "info"
               / "card" / token ) ) / generic-param

Contact        =  ("Contact" / "m" ) HCOLON
                  ( STAR / (contact-param *(COMMA contact-param)))
contact-param  =  (name-addr / addr-spec) *(SEMI contact-params)
name-addr      =  [ display-name ] LAQUOT addr-spec RAQUOT
addr-spec      =  SIP-URI / SIPS-URI / absoluteURI
display-name   =  *(token LWS)/ quoted-string

contact-params     =  c-p-q / c-p-expires
                      / contact-extension
c-p-q              =  "q" EQUAL qvalue
c-p-expires        =  "expires" EQUAL delta-seconds
contact-extension  =  generic-param
delta-seconds      =  1*DIGIT

Content-Disposition   =  "Content-Disposition" HCOLON
                         disp-type *( SEMI disp-param )
disp-type             =  "render" / "session" / "icon" / "alert"
                         / disp-extension-token

disp-param            =  handling-param / generic-param
handling-param        =  "handling" EQUAL
                         ( "optional" / "required"
                         / other-handling )
other-handling        =  token
disp-extension-token  =  token

Content-Encoding  =  ( "Content-Encoding" / "e" ) HCOLON
                     content-coding *(COMMA content-coding)

Content-Language  =  "Content-Language" HCOLON
                     language-tag *(COMMA language-tag)
language-tag      =  primary-tag *( "-" subtag )
primary-tag       =  1*8ALPHA
subtag            =  1*8ALPHA

Content-Length  =  ( "Content-Length" / "l" ) HCOLON 1*DIGIT
Content-Type     =  ( "Content-Type" / "c" ) HCOLON media-type
media-type       =  m-type SLASH m-subtype *(SEMI m-parameter)
m-type           =  discrete-type / composite-type
discrete-type    =  "text" / "image" / "audio" / "video"
                    / "application" / extension-token
composite-type   =  "message" / "multipart" / extension-token
extension-token  =  ietf-token / x-token
ietf-token       =  token
x-token          =  "x-" token
m-subtype        =  extension-token / iana-token
iana-token       =  token
m-parameter      =  m-attribute EQUAL m-value
m-attribute      =  token
m-value          =  token / quoted-string

CSeq  =  "CSeq" HCOLON 1*DIGIT LWS Method

Date          =  "Date" HCOLON SIP-date
SIP-date      =  rfc1123-date
rfc1123-date  =  wkday "," SP date1 SP time SP "GMT"
date1         =  2DIGIT SP month SP 4DIGIT
                 ; day month year (e.g., 02 Jun 1982)
time          =  2DIGIT ":" 2DIGIT ":" 2DIGIT
                 ; 00:00:00 - 23:59:59
wkday         =  "Mon" / "Tue" / "Wed"
                 / "Thu" / "Fri" / "Sat" / "Sun"
month         =  "Jan" / "Feb" / "Mar" / "Apr"
                 / "May" / "Jun" / "Jul" / "Aug"
                 / "Sep" / "Oct" / "Nov" / "Dec"

Error-Info  =  "Error-Info" HCOLON error-uri *(COMMA error-uri)

error-uri   =  LAQUOT absoluteURI RAQUOT *( SEMI generic-param )

Expires     =  "Expires" HCOLON delta-seconds
From        =  ( "From" / "f" ) HCOLON from-spec
from-spec   =  ( name-addr / addr-spec )
               *( SEMI from-param )
from-param  =  tag-param / generic-param
tag-param   =  "tag" EQUAL token

In-Reply-To  =  "In-Reply-To" HCOLON callid *(COMMA callid)

Max-Forwards  =  "Max-Forwards" HCOLON 1*DIGIT

MIME-Version  =  "MIME-Version" HCOLON 1*DIGIT "." 1*DIGIT

Min-Expires  =  "Min-Expires" HCOLON delta-seconds

Organization  =  "Organization" HCOLON [TEXT-UTF8-TRIM]

Priority        =  "Priority" HCOLON priority-value
priority-value  =  "emergency" / "urgent" / "normal"
                   / "non-urgent" / other-priority
other-priority  =  token

Proxy-Authenticate  =  "Proxy-Authenticate" HCOLON challenge
challenge           =  ("Digest" LWS digest-cln *(COMMA digest-cln))
                       / other-challenge
other-challenge     =  auth-scheme LWS auth-param
                       *(COMMA auth-param)
digest-cln          =  realm / domain / nonce
                        / opaque / stale / algorithm
                        / qop-options / auth-param
realm               =  "realm" EQUAL realm-value
realm-value         =  quoted-string
domain              =  "domain" EQUAL LDQUOT URI
                       *( 1*SP URI ) RDQUOT
URI                 =  absoluteURI / abs-path
nonce               =  "nonce" EQUAL nonce-value
nonce-value         =  quoted-string
opaque              =  "opaque" EQUAL quoted-string
stale               =  "stale" EQUAL ( "true" / "false" )
algorithm           =  "algorithm" EQUAL ( "MD5" / "MD5-sess"
                       / token )
qop-options         =  "qop" EQUAL LDQUOT qop-value
                       *("," qop-value) RDQUOT
qop-value           =  "auth" / "auth-int" / token

Proxy-Authorization  =  "Proxy-Authorization" HCOLON credentials

Proxy-Require  =  "Proxy-Require" HCOLON option-tag
                  *(COMMA option-tag)
option-tag     =  token

Record-Route  =  "Record-Route" HCOLON rec-route *(COMMA rec-route)
rec-route     =  name-addr *( SEMI rr-param )
rr-param      =  generic-param

Reply-To      =  "Reply-To" HCOLON rplyto-spec
rplyto-spec   =  ( name-addr / addr-spec )
                 *( SEMI rplyto-param )
rplyto-param  =  generic-param
Require       =  "Require" HCOLON option-tag *(COMMA option-tag)

Retry-After  =  "Retry-After" HCOLON delta-seconds
                [ comment ] *( SEMI retry-param )

retry-param  =  ("duration" EQUAL delta-seconds)
                / generic-param

Route        =  "Route" HCOLON route-param *(COMMA route-param)
route-param  =  name-addr *( SEMI rr-param )

Server           =  "Server" HCOLON server-val *(LWS server-val)
server-val       =  product / comment
product          =  token [SLASH product-version]
product-version  =  token

Subject  =  ( "Subject" / "s" ) HCOLON [TEXT-UTF8-TRIM]

Supported  =  ( "Supported" / "k" ) HCOLON
              [option-tag *(COMMA option-tag)]

Timestamp  =  "Timestamp" HCOLON 1*(DIGIT)
               [ "." *(DIGIT) ] [ LWS delay ]
delay      =  *(DIGIT) [ "." *(DIGIT) ]

To        =  ( "To" / "t" ) HCOLON ( name-addr
             / addr-spec ) *( SEMI to-param )
to-param  =  tag-param / generic-param

Unsupported  =  "Unsupported" HCOLON option-tag *(COMMA option-tag)
User-Agent  =  "User-Agent" HCOLON server-val *(LWS server-val)

Via               =  ( "Via" / "v" ) HCOLON via-parm *(COMMA via-parm)
via-parm          =  sent-protocol LWS sent-by *( SEMI via-params )
via-params        =  via-ttl / via-maddr
                     / via-received / via-branch
                     / via-extension
via-ttl           =  "ttl" EQUAL ttl
via-maddr         =  "maddr" EQUAL host
via-received      =  "received" EQUAL (IPv4address / IPv6address)
via-branch        =  "branch" EQUAL token
via-extension     =  generic-param
sent-protocol     =  protocol-name SLASH protocol-version
                     SLASH transport
protocol-name     =  "SIP" / token
protocol-version  =  token
transport         =  "UDP" / "TCP" / "TLS" / "SCTP"
                     / other-transport
sent-by           =  host [ COLON port ]
ttl               =  1*3DIGIT ; 0 to 255

Warning        =  "Warning" HCOLON warning-value *(COMMA warning-value)
warning-value  =  warn-code SP warn-agent SP warn-text
warn-code      =  3DIGIT
warn-agent     =  hostport / pseudonym
                  ;  the name or pseudonym of the server adding
                  ;  the Warning header, for use in debugging
warn-text      =  quoted-string
pseudonym      =  token

WWW-Authenticate  =  "WWW-Authenticate" HCOLON challenge

extension-header  =  header-name HCOLON header-value
header-name       =  token
header-value      =  *(TEXT-UTF8char / UTF8-CONT / LWS)
message-body  =  *OCTET
```

## 26 安全考虑：威胁模型与安全使用建议

SIP 并不是一种容易保护的协议。它对中间设备的利用、多层面的信任关系、在毫无信任的元素之间使用的预期，以及用户对用户的运作方式，都让安全变得极不平凡。安全方案必须能够在不做大范围协调的情况下、今天在极为多样的环境与用途中部署。为满足这些多样化需求，需要针对 SIP 不同方面与用法的若干不同机制。

> 注意：SIP 信令本身的安全，与配合 SIP 使用的协议（如 RTP）的安全、或与 SIP 可能携带的特定消息体的安全含义无关（尽管 MIME 安全在保护 SIP 方面扮演重要角色）。与会话关联的任何媒体都可以独立于 SIP 信令做端到端加密。媒体加密不在本文档范围内。

本节先考察一组经典威胁模型以宏观地识别 SIP 的安全需求，然后详述应对这些威胁所需的安全服务，接着说明可用于提供这些服务的若干安全机制，再列出对 SIP 实现者的要求以及可改善 SIP 安全的示例部署，最后是关于隐私的一些说明。

### 26.1 攻击与威胁模型

本节详述在多数部署中都会遇到的若干威胁，选它们正是为了例示 SIP 所要求的每一项安全服务。以下例子远非对 SIP 威胁的穷举，而是能说明「某些安全服务可以潜在地阻止整类威胁」的"经典"威胁。

这些攻击假定一个攻击者可以读取网络上任意数据包的环境（预计 SIP 会经常用于公共互联网）。网络上的攻击者可能可以修改数据包（也许在某个被攻破的中间设备上）。攻击者的目的可能是盗用业务、窃听通信或破坏会话。

| 编号 | 威胁 | 说明 | 揭示的安全服务需求 |
|------|------|------|------------------|
| **26.1.1** | 注册劫持 | 注册机制允许 UA 向注册器声明「某 AOR 所对应用户当前位于本设备」。注册器评估 REGISTER 的 From 所断言的身份，判定该请求能否修改 To 中 AOR 关联的联系地址。虽然两个字段常常相同，但确实存在第三方代用户注册 contact 的合法部署。而 SIP 请求的 From 可被 UA 的所有者任意修改，这为恶意注册打开了大门：成功冒充「有权修改某 AOR 联系地址的一方」的攻击者，可以先注销该 URI 的所有现有 contact，再把攻击者自己的设备注册为联系地址，从而把该用户的所有请求引到攻击者设备。此类威胁属于「缺少对请求发起者的密码学保证」这一族。任何作为有价值业务的 SIP UAS（例如把 SIP 与传统电话互通的网关）都可能想通过认证所收到的请求来控制资源访问；即便是最终用户 UA（如 SIP 电话）也有确认请求发起者身份的利益诉求 | 需要能让 SIP 元素认证请求发起者的安全服务 |
| **26.1.2** | 冒充服务器 | 请求的目的域一般在 Request-URI 中指定，UA 通常直接联系该域中的一台服务器投递请求。但攻击者始终有可能冒充远端服务器，使 UA 的请求被第三方截获。例如 chicago.com 上的重定向服务器冒充 biloxi.com 的重定向服务器：UA 把请求发给 biloxi.com，而 chicago.com 用一个带有「看似来自 biloxi.com 的合适头部字段」的伪造响应作答——其中伪造的 contact 地址会把源 UA 引向不当或不安全的资源，或干脆使发往 biloxi.com 的请求失败。该族威胁成员众多，其中许多是关键性的。作为注册劫持的反向例子：发往 biloxi.com 的注册被 chicago.com 截获，后者用一个伪造的 301（Moved Permanently）回应——响应看似来自 biloxi.com，却把 chicago.com 指定为合适的注册器，于是该 UA 之后所有 REGISTER 都会流向 chicago.com | 需要 UA 能够认证其发送请求所面向的服务器 |
| **26.1.3** | 篡改消息体 | SIP UA 习惯上经由受信任的代理路由请求。无论该信任如何建立，UA 可能信任代理去路由请求，却不信任它检查或修改请求中的消息体。设想一个用 SIP 消息体传递媒体会话加密密钥的 UA：它虽然信任所联系域的代理正确投递信令，却可能不希望该域的管理员有能力解密后续媒体会话；更糟的是，若代理主动作恶，它可以中间人方式修改会话密钥，或改掉发起 UA 所要求的安全特征。该族威胁不仅适用于会话密钥，也适用于几乎所有经 SIP 端到端传递的内容（应渲染给用户的 MIME 体、SDP、封装的信令等）。攻击者可能试图修改 SDP 体，把 RTP 媒体流指向窃听设备，以窃听后续语音。另需注意：SIP 中有些头部字段是端到端有意义的（如 Subject），UA 可能同样希望保护它们（恶意中间设备改掉 Subject 会让重要请求看起来像垃圾邮件）；但由于许多头部字段在路由过程中本就被代理合法检查或修改，并非所有头部字段都应做端到端保护 | 消息体需要机密性、完整性与认证；这些端到端服务应独立于保护与代理等中间设备交互的手段 |
| **26.1.4** | 拆除会话 | 初始消息建立对话后，后续请求会修改对话和/或会话状态。关键在于会话主体必须能确认这些请求不是攻击者伪造的。 设想第三方攻击者截取双方对话中的若干初始消息，学会会话参数（To tag、From tag 等），然后向会话中插入一个 BYE——攻击者可以把它伪造成像来自任一方。目标一旦收到该 BYE，会话就被过早拆除。类似的会话中段威胁还包括伪造 re-INVITE 以改变会话（可能用于降低会话安全性，或作为窃听攻击的一部分重定向媒体流）。对此最有效的对策是对 BYE 的发送者做认证：接收方只需知道该 BYE 来自当初建立该对话的同一方（而不必查明发送者的绝对身份）。此外，若攻击者因机密性而无法得知会话参数，也就无法伪造 BYE——但某些中间设备（如代理服务器）在会话建立时确实需要检查这些参数 | 对话中段请求的发送方认证 / 会话参数的机密性 |
| **26.1.5** | 拒绝服务与放大 | DoS 攻击旨在让某一网络元素不可用，通常做法是向其接口倾泻大量网络流量；分布式 DoS 允许一个用户驱使多台主机一起淹没目标。许多架构中 SIP 代理面向公共互联网以接受来自全球 IP 端点的请求，这给 SIP 带来若干 DDoS 机会，必须由实现者与运营者识别和处置。具体途径包括：①伪造源 IP 与相应 Via、把受害主机标识为请求发起者，再把该请求发送给大量 SIP 网络元素，从而利用无辜的 SIP UA 或代理产生涌向目标的 DoS 流量；②在请求中使用伪造的 Route 值指向目标主机，再发给会分叉的代理以放大送往目标的报文；③当攻击者确信该请求发起的对话会产生大量反向事务时，利用 Record-Route 达到类似效果。若 REGISTER 未被注册器正确认证与授权，还会打开更多 DoS 之门：注销域中部分或全部用户（使其无法被邀请进新会话）；为某 AOR 注册大量指向同一主机的 contact，把注册器及相关代理当作放大器；注册海量绑定以耗尽注册器的内存与磁盘。用组播发送 SIP 请求会极大增加 DoS 的可能性 | 需要定义能把 DoS 风险最小化的架构，并在安全机制建议中留意这类攻击 |

### 26.2 安全机制

从上述威胁可知，SIP 协议所需的基本安全服务是：保持信令的机密性与完整性、防止重放攻击与消息伪造、为会话参与者提供认证与隐私、防止拒绝服务攻击。SIP 消息中的消息体则另外需要机密性、完整性与认证。

SIP 不另行为自己定义新的安全机制，而是尽可能复用从 HTTP 与 SMTP 领域得来的既有安全模型。

完全加密消息是保护信令机密性的最佳手段，还能保证消息不被恶意中间设备修改。然而，SIP 请求与响应不能被简单地整体端到端加密，因为在多数网络架构中 Request-URI、Route、Via 等字段必须对代理可见，请求才能被正确路由；而且代理还必须修改消息的某些特征（例如添加 Via 值），SIP 才能工作——因此 SIP UA 必须在一定程度上信任代理服务器。为此推荐使用底层安全机制：它们逐跳加密链路上的整条 SIP 请求或响应，并让端点能够验证其发送请求所面向的代理服务器的身份。

SIP 元素还需要以安全方式相互识别：当 SIP 端点向对端 UA 或代理断言其用户身份时，该身份应当以某种方式可验证。SIP 为此提供了一个密码学认证机制。独立的「消息体安全机制」则提供了端到端相互认证的另一条途径，并限制了 UA 必须信任中间设备的程度。

#### 26.2.1 传输层与网络层安全

传输层或网络层安全加密信令流量，保证消息的机密性与完整性。建立底层安全时常常使用证书，这些证书在许多架构中也可用作认证手段。传输层与网络层的两种流行选择分别是 TLS [25] 与 IPSec [26]。

- IPSec 是一组网络层协议工具，总体上可作为传统 IP 的安全替代。它最常用于一组主机或管理域之间已存在信任关系的架构，通常实现在主机的操作系统层，或实现在为某接口收到的全部流量提供机密性与完整性的安全网关上（如 VPN 架构）；也可以逐跳使用。许多架构中 IPSec 不需要与 SIP 应用集成；它最适合「直接在 SIP 主机上加装安全很费劲」的部署。与第一跳代理服务器有预共享密钥关系的 UA 也是使用 IPSec 的良好候选。任何把 IPSec 用于 SIP 的部署都需要一份描述「保护 SIP 所需协议工具」的 IPSec profile，本文档未给出这样的 profile。
- TLS 在面向连接的协议（就本文档而言即 TCP）之上提供传输层安全；可以在 Via 头部字段值或 SIP-URI 中把 `tls` 指定期望的传输协议。TLS 最适合「在无既有信任关联的主机之间需要逐跳安全」的架构。例如 Alice 信任她的本地代理，该代理经证书交换后决定信任 Bob 的本地代理（Bob 信任它），于是 Alice 与 Bob 可以安全通信。
TLS 必须与 SIP 应用紧密耦合。注意 SIP 中的传输机制是逐跳指定的，因此经 TLS 向代理发请求的 UA，并不能保证 TLS 被端到端使用。
  > 在 SIP 应用中使用 TLS 时，实现者至少必须支持 `TLS_RSA_WITH_AES_128_CBC_SHA` 密码套件 [6]。出于向后兼容，代理服务器、重定向服务器与注册器应当支持 `TLS_RSA_WITH_3DES_EDE_CBC_SHA`；实现者可以支持任何其他密码套件。
  > （注：RFC 8996 已弃用 TLS 1.0/1.1，见本合订本第二十二篇。）

#### 26.2.2 SIPS URI 方案

SIPS 的语法与 SIP URI 相同（见第 19 章），只是方案串为 `sips`，但语义差异很大：SIPS 允许资源声明自己应当被安全地联系。

- SIPS URI 可以作为某用户的 AOR 使用——即该用户在名片上、在其请求的 From 中、在 REGISTER 的 To 中规范地使用的 URI。当用作请求的 Request-URI 时，SIPS 方案意味着：在请求到达「对 Request-URI 的域部分负责的 SIP 实体」之前，它所经过的每一跳都必须（must）以 TLS 保护；到达该域之后，则按该域的本地安全与路由政策处理（很可能在最后跳向 UAS 时也使用 TLS）。当由请求发起者使用（例如他把目标的 SIPS URI 作为 AOR）时，SIPS 要求整条请求路径到目的域都如此受保护。
- SIPS 方案适用于今天 SIP URI 除 Request-URI 之外的许多用法：AOR、contact 地址（Contact 头部字段的内容，包括 REGISTER 方法中的）、Route 头部字段等。在每种情形下，SIPS 都让既有字段能够指称安全资源。在这些上下文中解析（dereference）SIPS URI 的方式各有其安全属性，[4] 中有详述。
- 使用 SIPS 特别意味着应当采用相互的 TLS 认证，也应当采用 `TLS_RSA_WITH_AES_128_CBC_SHA` 密码套件。认证过程中收到的证书应当用客户端持有的根证书验证；验证失败应当导致该请求失败。
  > 注意：在 SIPS 方案中，传输与 TLS 是相互独立的，因此 `sips:alice@atlanta.com;transport=tcp` 与 `...;transport=sctp` 都合法（但 UDP 不是 SIPS 的合法传输）。`transport=tls` 的用法因此已被弃用，部分原因是它只针对请求的单跳。这是相对 RFC 2543 的变更。
- 把 SIPS URI 作为 AOR 对外发布的用户，可以选择让其设备拒绝经不安全传输到达的请求。

#### 26.2.3 HTTP 认证

SIP 提供基于 HTTP 认证的挑战能力，依赖 401 与 407 响应码以及承载挑战与凭证的头部字段。在不做大改动的情况下复用 HTTP Digest 方案，可获得重放保护与单向认证。Digest 在 SIP 中的使用详见第 22 章。

#### 26.2.4 S/MIME

如上所述，出于机密性目的把整条 SIP 消息端到端加密并不合适——因为网络中间设备（如代理）需要查看某些头部字段才能正确路由，而把它们排除在安全关联之外会使 SIP 消息基本无法路由。

但 S/MIME 允许 SIP UA 加密 SIP 内的 MIME 体，在不影响消息头部的前提下端到端保护这些体。S/MIME 可以提供消息体的端到端机密性、完整性与相互认证；还可以通过 SIP 消息隧道为 SIP 头部字段提供某种形式的完整性与机密性。S/MIME 在 SIP 中的使用详见第 23 章。

### 26.3 实施安全机制

#### 26.3.1 对 SIP 实现者的要求

- 代理服务器、重定向服务器与注册器必须实现 TLS，并且必须同时支持相互认证与单向认证。
- 强烈建议 UA 具备发起 TLS 的能力；UA 可以也具备充当 TLS 服务器的能力。
- 代理、重定向服务器与注册器应当持有站点证书，其 subject 对应它们的规范主机名。UA 可以拥有自己的证书用于 TLS 相互认证，但本文档未就其使用作出规定。
- 所有支持 TLS 的 SIP 元素都必须具备验证 TLS 协商期间收到的证书的机制，即需要持有一个或多个由 CA 签发的根证书（最好是与为浏览器签发站点证书的、同样知名的分发机构）。
- 所有支持 TLS 的 SIP 元素也必须支持 SIPS URI 方案。
- 代理、重定向服务器、注册器与 UA 可以也实现 IPSec 或其他底层安全协议。
- 当 UA 尝试联系代理/重定向服务器/注册器时，UAC 应当发起一条用于发送 SIP 消息的 TLS 连接。在某些架构中，UAS 也可以经该 TLS 连接接收请求。
- 代理、重定向服务器、注册器与 UA 必须实现 Digest 授权，涵盖第 22 章要求的全部方面。代理、重定向服务器与注册器应当至少配置一个 Digest realm，且某服务器支持的至少一个 `realm` 字符串应当与该服务器的主机名或域名对应。
- UA 可以支持如第 23 章所述的 MIME 体签名与加密、以及凭证传递。若 UA 为验证 TLS 或 IPSec 证书而持有一个或多个 CA 根证书，则应当能在合适时复用它们验证 S/MIME 证书；UA 可以为验证 S/MIME 证书专门持有根证书。
  > 预计未来的安全扩展会在 S/MIME 实现出现、问题空间更清晰之后，提升 S/MIME 相关条款的规范强度。

#### 26.3.2 安全解决方案

这些安全机制的协同运作可以在一定程度上沿用既有的 Web 与邮件安全模型。宏观上：UA 用 Digest 用户名与口令向服务器（代理、重定向服务器、注册器）认证自己；服务器用 TLS 递送的站点证书，向与其相隔一跳的 UA、或向另一台相隔一跳的服务器（反之亦然）认证自己。

在对等层面上，UA 通常信任网络来完成彼此的认证；但当网络不提供直接认证、或网络本身不可信时，S/MIME 可以用来提供直接认证。

以下示例说明各类 UA 与服务器如何使用这些机制来阻止 §26.1 描述的威胁。实现者与网络管理员可以遵循本节后续的规范性指南，但这些只是示例实现。

##### 26.3.2.1 注册

1. UA 上线并向其本地管理域注册时，应当与其注册器建立 TLS 连接（UA 如何找到注册器见第 10 章）。注册器应当向 UA 提供证书，且证书所标识的站点必须与 UA 打算注册的域对应（例如 UA 要注册 `alice@atlanta.com`，站点证书必须标识 atlanta.com 域内的某主机，如 sip.atlanta.com）。
2. 收到 TLS Certificate 消息后，UA 应当验证该证书并检查其标识的站点。若证书无效、被吊销或未标识合适的主体，UA 不得发送 REGISTER，也不得继续该注册流程。
   > 注册器提供了有效证书后，UA 就知道注册器不是那个可能重定向 UA、窃取口令或实施类似攻击的攻击者。
3. UA 随后创建 REGISTER，其 Request-URI 应当对应于从注册器收到的站点证书所标识的站点。UA 在既有 TLS 连接上发送 REGISTER 后，注册器应当以 401 挑战该响应，其 `realm` 参数应当对应此前由站点证书给出的域。UAC 收到挑战后，应当提示用户输入凭证，或从与 `realm` 对应的钥匙环中取合适的凭证；该凭证的用户名应当对应 REGISTER 请求 To 中 URI 的 `userinfo` 部分。把 Digest 凭证填入 Proxy-Authorization 之后，向注册器重新提交 REGISTER。
   > 由于注册器要求 UA 认证自己，攻击者就很难伪造针对该用户 AOR 的 REGISTER；又因为 REGISTER 经机密 TLS 连接发送，攻击者也无法截获 REGISTER 以记录凭证用于重放。
4. 注册被接受后，UA 应当保持这条 TLS 连接打开——前提是注册器同时充当该管理域用户请求的目标代理。既有的 TLS 连接将被复用来向刚完成注册的 UA 投递入请求。
   > 由于 UA 已经验证过 TLS 连接另一端的服务器，凡是经该连接到达的请求都确实经过了该代理——攻击者无法伪造「看似经该代理发送」的请求。

##### 26.3.2.2 跨域请求

设 Alice 的 UA 想与远程管理域的用户 `bob@biloxi.com` 建立会话，且本地域 atlanta.com 有本地出口代理。

- 处理入请求的代理可以同时充当本地出口代理（为简单起见设 atlanta.com 即如此，否则 UA 此时需另向另一服务器发起新的 TLS 连接）。若已完成上节的注册流程，则 UA 在向另一用户发 INVITE 时应当复用到本地代理的 TLS 连接；也应当复用缓存的凭证，以免不必要地打扰用户。
- 本地出口代理验证 UA 在 INVITE 中提交的凭证后，应当检查 Request-URI 以确定如何路由（见 [4]）。若 `domainname` 部分对应本地域 atlanta.com 而非 biloxi.com，代理就会查询其位置服务以确定如何最好地到达被请求用户。
  > 若 `alice@atlanta.com` 联系的其实是 `alex@atlanta.com`，本地代理会把请求经 Alex 注册时与注册器建立的 TLS 连接代理给 Alex。由于 Alex 经其已认证信道收到该请求，他就确信 Alice 的请求经过了本地管理域代理服务器的授权。
- 本例中 Request-URI 指明的是远程域，因此 atlanta.com 的本地出口代理应当与 biloxi.com 的远程代理建立 TLS 连接。由于双方都是持有站点证书的服务器，应当进行相互的 TLS 认证。连接的每一侧应当验证并检查对方的证书，注意证书中出现的域名以便与 SIP 消息的头部字段比对。例如 atlanta.com 代理应当在此阶段验证远程侧证书对应 biloxi.com 域；确认并完成 TLS 协商、得到两条代理之间的安全信道后，才能把 INVITE 转发给 biloxi.com。
- biloxi.com 的代理应当反过来检查 atlanta.com 代理的证书，并把证书所断言的域与 INVITE 中 From 头部字段的 `domainname` 部分比对。biloxi 代理可以实施严格的安全政策，拒绝那些「与其自称的来源域不一致」的请求。
  > 这类政策可用于防止 SIP 版本的「SMTP open relay」——后者常被利用来产生垃圾。
不过该政策只保证请求确实来自它声称的那个域，并不能让 biloxi.com 得知 atlanta.com 是如何认证 Alice 的。只有当 biloxi.com 以其他方式知晓 atlanta.com 的认证政策时，才可能判断 Alice 如何证明了自己的身份。因此 biloxi.com 可以实施更严格的政策，禁止来自「管理上已知与 biloxi.com 不共享同一认证政策」的域的请求。
- 一旦 INVITE 通过 biloxi 代理的许可，代理应当识别与该请求目标用户（此处 `bob@biloxi.com`）关联的既有 TLS 信道（若有），并经该信道把 INVITE 代理给 Bob。由于请求是在此前已认证为 biloxi 代理的 TLS 连接上收到的，Bob 就知道 From 头部字段没有被篡改，且 atlanta.com 已经验证了 Alice——尽管不一定能判断是否信任 Alice 的身份。
- 在转发请求之前，两台代理都应当向请求添加 Record-Route，使该对话中所有后续请求都经过它们，从而代理能够在该对话的整个存续期内继续提供安全服务。若代理不把自己加入 Record-Route，后续消息就将在 Alice 与 Bob 之间直接端到端传输、不带任何安全服务（除非双方独立约定了 S/MIME 这类端到端安全）。就此而言，SIP 梯形模型提供了良好的结构：站点代理之间的约定可以为 Alice 与 Bob 之间提供一个合理安全的信道。

##### 26.3.2.3 对等（Peer-to-Peer）请求

换一个场景：断言身份为 `carol@chicago.com` 的 UA 没有本地出口代理。当 Carol 想向 `bob@biloxi.com` 发 INVITE 时，她的 UA 应当直接（用 [4] 的机制确定如何到达该 Request-URI）与 biloxi 代理发起 TLS 连接。收到 biloxi 代理的证书后，应当按常规验证，然后才在 TLS 连接上传递 INVITE。

但 Carol 没有办法向 biloxi 代理证明自己的身份，不过她的 INVITE 中确实带有一个针对 `message/sip` 体的 CMS 分离签名。这种情况下 Carol 手里有 biloxi.com realm 的凭证的可能性很低，因为她与 biloxi.com 没有正式关联。biloxi 代理也可以实行严格政策：甚至不去挑战那些 From 的 `domainname` 部分不是 biloxi.com 的请求——它把这些用户当作未认证处理。

biloxi 代理对 Bob 的政策是：所有未认证请求都应被重定向到针对 `bob@biloxi.com` 注册的适当联系地址，即 `<sip:bob@192.0.2.4>`。Carol 在她与 biloxi 代理建立的 TLS 连接上收到该重定向响应，因此她信任该联系地址的真实性。

随后 Carol 应当与指定地址建立 TCP 连接，并发送一个 Request-URI 为所收到联系地址的新 INVITE（在准备请求时重新计算体中的签名）。Bob 在不安全接口上收到该 INVITE，但他的 UA 检查并（本例中）识别出请求的 From 头部字段，随后把本地缓存的证书与 INVITE 体签名中呈现的证书相匹配。Bob 以类似方式回复并向 Carol 认证自己，一个安全的对话由此开始。

> 有时管理域内的防火墙或 NAT 会阻止与 UA 建立直接的 TCP 连接。在这些情形下，按本地政策，代理服务器也可以以「无信任含义」的方式中继请求到 UA（例如放弃既有的 TLS 连接、改用明文 TCP 转发请求）。

##### 26.3.2.4 DoS 防护

为把针对使用这些安全方案架构的 DoS 风险降到最低，实现者应注意以下指南：

- 若运行 SIP 代理的主机可从公共互联网路由到达，它应当部署在具备防御性运营政策（阻断源路由流量、最好还过滤 ping 流量）的管理域中。TLS 与 IPSec 都可以利用管理域边缘、参与安全关联的堡垒主机（bastion host）来汇聚安全隧道与套接字。这些堡垒主机还能承受 DoS 攻击的主要冲击，确保域内 SIP 主机不被多余报文拖累。
- 无论部署何种安全方案，涌向代理服务器的消息泛洪都可能锁死代理资源、阻碍正常流量到达目的地。代理处理 SIP 事务存在计算开销，且有状态代理的开销大于无状态代理，因此有状态代理更易受泛洪影响。
- UA 与代理服务器应当只用单个 401 或 407 挑战可疑请求，放弃正常的响应重传算法，从而对未认证请求表现得像无状态。
  > 重传 401/407 会放大攻击者利用伪造头部字段值（如 Via）把流量导向第三方所造成的问题。
- 总之，通过 TLS 等机制实现代理服务器之间的相互认证，能显著降低作恶中间设备引入伪造请求/响应以拒绝服务的可能，也相应地更难让攻击者把无辜的 SIP 节点变成放大器。

### 26.4 局限性

尽管这些安全机制运用得当时能挫败许多威胁，但其适用范围存在局限，实现者与网络运营者必须了解。

- 26.4.1 HTTP Digest：主要局限之一是 Digest 的完整性机制对 SIP 并不太有效——它保护的是 Request-URI 与方法，而不是 UA 最可能想保护的那些头部字段。RFC 2617 中既有的重放保护机制对 SIP 也有局限：next-nonce 机制不支持流水线（pipelined）请求；重放保护应当使用 nonce-count 机制。另一局限是 realm 的作用范围：Digest 在「用户希望与自己已有既有关联的资源（如作为其客户的服务提供商）认证」时很有价值（这是相当常见的场景，因此 Digest 极为有用）；相比之下，TLS 的范围是跨域或多 realm 的，因为证书往往可全局验证，UA 无需既有关联即可认证服务器。
- 26.4.2 S/MIME：最大的现存缺陷是缺少普及的最终用户公钥基础设施（PKI）。若使用自签名证书（或对话某一方无法验证的证书），§23.2 描述的基于 SIP 的密钥交换机制就容易受到中间人攻击：攻击者只需截取双方第一次密钥交换、移除请求与响应中既有的 CMS 分离签名，再插入一个含攻击者提供的（但看似对应正确 AOR）证书的另一份 CMS 分离签名——双方都会以为已与对方交换了密钥，实际上各自拿到的是攻击者的公钥。
  > 重要的是：该漏洞只能用在第一次密钥交换上——之后密钥被改动会能被 UA 察觉；而且随着时间推移（可能是数天、数周或数年），攻击者很难一直保持在双方所有未来对话的路径上。
SSH 在首次密钥交换上同样易受这种中间人攻击；但业界公认 SSH 虽不完美，确实提升了连接安全性。密钥指纹可以像对 SSH 那样为 SIP 提供一些帮助：例如双方先用 SIP 建立语音会话，各自朗读收到的密钥指纹与原始值比对——对中间人来说，模仿参与者的声音比模仿其信令要难得多（这曾是基于 Clipper 芯片的安全电话采用的做法）。
其他局限：①S/MIME 允许 UA 在钥匙环中持有目的 AOR 证书时直接发加密请求而无需预先交换，但某 AOR 注册的特定设备可能并不持有该用户先前使用的证书，因而无法正确处理加密请求，可能造成一些本可避免的错误信令——加密请求被分叉时尤其如此；②S/MIME 的密钥最好与用户（AOR）而非设备（UA）关联，用户在设备间移动时安全地迁移私钥可能很困难，而这超出本文档范围；③S/MIME 会产生非常大的消息（尤其使用 §23.4 的隧道机制时），因此建议在使用 S/MIME 隧道时把 TCP 作为传输协议。
- 26.4.3 TLS：最常见的顾虑是 TLS 不能运行在 UDP 上——它要求面向连接的底层传输（本文档即 TCP）。本地出口代理和/或注册器维护与众多 UA 之间的许多并发长连接可能很费力，带来真实的可扩展性问题（尤其在密集密码套件下），当长连接主要由 UA 独自建立时还要考虑冗余问题。TLS 只能让 SIP 元素认证与其相邻的服务器，提供的是严格的逐跳安全；TLS 及本文档中的任何其他机制，都无法让客户端认证那些它无法建立直接 TCP 连接的代理。
- 26.4.4 SIPS URI：在请求路径的每一段都真正使用 TLS，意味着终端 UAS 必须可以通过 TLS 到达（也许以 SIPS URI 作为 contact 地址注册），这是 SIPS 的首选用法。但许多合法架构只用 TLS 保护部分路径，而最后一跳依赖其他机制——因此 SIPS 不能保证 TLS 真正端到端。此外许多 UA 不接受入向 TLS 连接，即便支持的 UA 也可能需要像上面 TLS 局限所述那样维护持久 TLS 连接才能作为 UAS 经 TLS 收请求。
  - 位置服务不必须为 SIPS Request-URI 提供 SIPS 绑定。虽然位置服务通常由用户注册填充（见 §10.2.1），但各种其他协议与接口也可以提供 AOR 的联系地址，这些工具可以酌情把 SIPS URI 映射到 SIP URI。查询绑定时，位置服务返回联系地址并不考虑请求是否带 SIPS Request-URI。若是重定向服务器访问位置服务，则由处理重定向 Contact 头部字段的实体判定联系地址是否妥当。
  - 确保到目的域的所有请求段都使用 TLS 是相当复杂的。路径上某些已通过密码学认证的代理若不合规或被攻破，可能无视 SIPS 相关的转发规则（以及 §16.6 的一般转发规则），例如把请求从 SIPS URI 重定向到 SIP URI 以降格安全。反之，中间设备也可能合法地把请求从 SIP 重定向到 SIPS。因此，收到 Request-URI 为 SIPS 的请求的接收方，不能仅凭 Request-URI 就假定 SIPS 覆盖了整条请求路径（从客户端起）。
  - 为应对这些顾虑，建议：Request-URI 含 SIP 或 SIPS URI 的请求的接收方，应检查 To 头部字段值是否包含 SIPS URI（注意：若该 URI 方案相同但与 To 中的 URI 不等价，并不构成安全破坏）。尽管客户端可以选择让 Request-URI 与 To 取值不同，但在使用 SIPS 时，这种差异可能被解读为安全违规，接收方因此可以拒绝该请求。接收方也可以检查 Via 链以复核「直到到达本地管理域之前的整条路径是否都用了 TLS」。发起的 UAC 还可以用 S/MIME 帮助确保 To 头部字段的原始形式被端到端携带。
  - 若 UAS 有理由相信 Request-URI 的方案在传输途中被不当修改，UA 应当把潜在的安全泄露通知用户。作为防止降格攻击的进一步措施，只接受 SIPS 请求的实体也可以拒绝在不安全端口上的连接。
  - 最终用户无疑会分辨出 SIPS 与 SIP URI 的差异并可能据此手工修改，这既可能提升也可能削弱安全。例如攻击者污染 DNS 缓存、插入伪造记录集从而删掉某代理的所有 SIPS 记录，则穿过该代理的 SIPS 请求可能全部失败；而当用户看到对某 SIPS AOR 的反复呼叫都失败时，在某些设备上会手工把方案从 SIPS 改为 SIP 并重试。当然也有一些防护（真正偏执的目的 UA 可以拒绝所有非 SIPS 请求），但这是一个值得注意的局限。好的一面是：即使用户只看到 SIP URI，他们也可能意识到这里用 SIPS 才合适。

### 26.5 隐私

SIP 消息常常包含发送者的敏感信息——不只是他们说了什么，还包括与谁通信、何时通信、持续多久、以及从哪里参与会话。许多应用及其用户要求把这类私密信息对任何不需要知道它的一方隐藏。

泄露私密信息还有一些更间接的途径：若用户或服务选择用一个「能从其姓名与组织归属猜出」的地址可达（绝大多数 AOR 都是如此），那么「靠不列电话簿号码来保障隐私」的传统方法就失效了。用户位置服务也可能在向呼叫者透露被邀请人的具体行踪时侵犯其隐私；因此实现应当能够按用户逐个限制：对哪一类呼叫者可以给出何种位置与可用性信息。这是一整类有待在 SIP 后续工作中进一步研究的问题。

某些情形下用户希望在承载身份的头部字段中隐藏个人信息。这不仅适用于 From 及表示请求发起者的相关头部，也适用于 To——把快速拨号昵称、或一组目的地的未展开标识传给最终目的地可能并不合适；这类内容会在请求被路由时从 Request-URI 中移除，但若 To 与 Request-URI 起初相同，它们在 To 中并不会被改变。因此出于隐私考虑，让 To 头部字段与 Request-URI 不同可能是可取的。

## 27 IANA 考虑

SIP 应用中使用的所有方法名、头部字段名、状态码与 option tag，都通过 RFC 中 IANA Considerations 一节的指示在 IANA 注册。本规范要求 IANA 在 `http://www.iana.org/assignments/sip-parameters` 之下新建四个子注册表：Option Tags、Warning Codes（warn-codes）、Methods、Response Codes，并加入该地址下已有的 Header Fields 子注册表。

- 27.1 Option Tags：建立 Option Tags 子注册表。option tag 用于 Require、Supported、Proxy-Require、Unsupported 等头部字段，支撑 SIP 的扩展兼容机制（§19.2）；它本身是与某个 SIP 选项（扩展）关联的字符串，用于向 SIP 端点标识该选项。option tag 在标准轨 RFC 发布时由 IANA 注册，其 IANA Considerations 一节必须给出：①option tag 名称（可以任意长度，但应当不超过 20 个字符；必须仅由 `alphanum`（§25）字符组成）；②描述该扩展的文字。
- 27.2 Warn-Codes：建立 Warn-codes 子注册表，并以 §20.43 所列内容开始填充；额外 warn-code 通过 RFC 发布注册。描述文字为：警告码在事务因 SDP（RFC 2327 [1]）问题而失败时，提供补充于状态码之外的信息。warn-code 为三位数字，首位 `3` 表示 SIP 专有；在未来规范描述 3xx 之外的用法之前，只能注册 3xx warn-code。分段：300–329 会话描述关键字问题；330–339 基本网络服务；370–379 定量 QoS 参数；390–399 其他。
- 27.3 Header Field Names：本节取代旧有的 header 子注册表 IANA 指示。注册新头部字段名需在 RFC 发布中提供：①注册该头部的 RFC 编号；②所注册的头部字段名；③若定义了紧凑形式，给出该紧凑形式。一些常见且广泛使用的头部字段可以被指派单字母紧凑形式（§7.3.3）；紧凑形式只能在 SIP 工作组评审并通过 RFC 发布之后指派。
- 27.4 Method and Response Codes：建立 Methods 与 Response-Code 子注册表，初始填充如下方法表；响应码表按第 21 章 Informational、Success、Redirection、Client-Error、Server-Error、Global-Failure 各节填充，格式为 `类型 → 编号 + 默认原因短语 [RFC3261]`。注册新方法或响应码需提供：①注册的 RFC 编号；②响应码编号或方法名；③（如适用）该响应码的默认原因短语。

  初始方法表：`INVITE`、`ACK`、`BYE`、`CANCEL`、`REGISTER`、`OPTIONS`（均 [RFC3261]）、`INFO`（[RFC2976]）。

- 27.5 `message/sip` MIME 类型：注册该类型以便把 SIP 消息作为 SIP 内的体进行隧道传输，主要用于端到端安全。Media type: `message`；subtype: `sip`；必需参数：无；可选参数：`version`（封装消息的 SIP-Version 号，如 `2.0`；缺省时默认 `2.0`）。编码方案：SIP 消息由 8 位头部与可选的二进制 MIME 数据对象组成，因此必须按二进制对待；正常情况下 SIP 消息经二进制兼容的传输投递，无需特殊编码。安全考虑见 §23.4。
- 27.6 新的 Content-Disposition 参数注册：注册四个新的 disposition-type：`alert`、`icon`、`session`、`render`。描述（含动机与示例）见 §20.11。适合注册表的简短描述：`alert`——用作用户自定义铃声的体；`icon`——作为图标显示给用户的体；`render`——应当显示给用户的体；`session`——描述一次通信会话（例如 RFC 2327 SDP 体）的体。

## 28 相对 RFC 2543 的变更

本 RFC 修订 RFC 2543，大体向后兼容。以下变更修正了 RFC 2543 中发现的许多错误，并补充了 RFC 2543 未详述场景的信息；协议也被更清晰地以分层模型呈现。差异分为两类：实质性功能变更（在某些情形下影响互操作性或正确运作）与次要功能变更（与 2543 不同但不会造成互操作问题）。此外还有数不清的澄清，未在此记录。

### 28.1 主要功能变更（节选逐条）

1. UAC 想在呼叫未被接听前终止时发送 CANCEL；若原 INVITE 仍返回 2xx，UAC 再发 BYE。BYE 只能在已存在的 call leg（本 RFC 改称 dialog）上发送，而 RFC 2543 允许随时发送 BYE。
2. SIP 的 BNF 转换为符合 RFC 2234 的形式。
3. SIP URL 的 BNF 更通用（user 部分允许更多字符）；比较规则被简化为主要大小写不敏感，并详述了带参数时的比较处理。最重要的变更是：带默认值参数的 URI 与不带该参数的 URI 不匹配。
4. 移除 Via 隐藏——它存在严重的信任问题（依赖下一跳执行混淆）。Via 隐藏改为有状态代理的本地实现选择，因而不再写入规范。
5. RFC 2543 中 CANCEL 与 INVITE 事务相互混杂，现已分离：用户先发 INVITE 再发 CANCEL 时，INVITE 事务仍正常结束；UAS 需要以 487 响应原 INVITE 请求。
6. 类似地 CANCEL 与 BYE 事务也曾混杂；RFC 2543 允许收到 BYE 时 UAS 不响应 INVITE，本规范禁止这种做法——原 INVITE 需要响应。
7. RFC 2543 中 UA 只需支持 UDP；本 RFC 要求 UA 同时支持 UDP 与 TCP。
8. RFC 2543 中分叉代理在存在多个挑战时只向上透传下游的一个；本 RFC 要求代理收集所有挑战并放入转发后的响应。
9. Digest 凭证中 URI 必须加引号（RFC 2617 与 RFC 2069 在此处前后不一致）。
10. SDP 处理被拆分到独立规范 [13]，并作为实质上「通过 SIP 隧道」的形式化 offer/answer 交换过程得到更完整的规定：基线 SIP 允许 SDP 出现在 INVITE/200 或 200/ACK；RFC 2543 曾暗示可在同一事务的 INVITE、200 与 ACK 中使用，但未妥善规定。更复杂的 SDP 用法通过扩展允许。
11. 全面支持 IPv6（URI 与 Via 中）。Via 对 IPv6 的支持要求其实部参数允许方括号与冒号（此前不允许）。理论上可能与旧实现产生互操作问题，但观察到多数实现允许这些参数中的任意非控制 ASCII 字符。
12. DNS SRV 程序被拆分到独立规范 [4]：同时使用 SRV 与 NAPTR 资源记录，且不再像 RFC 2543 那样跨 SRV 记录合并数据。
13. 环路检测改为可选，由强制使用 Max-Forwards 取代。RFC 2543 的环路检测程序有个严重缺陷：会把「螺形（spiral）」误报为错误。本规范对可选的环路检测程序给出了更完整、更正确的规定。
14. tag 的使用成为强制（2543 中可选）——因为 tag 现已是对话标识的基本构件。
15. 新增 Supported 头部字段：允许客户端向服务器表明自己支持哪些扩展，服务器可据此把扩展应用到响应上并用 Require 表明其使用。
16. 若干头部字段的 BNF 原本缺失扩展参数，已补齐。
17. Route 与 Record-Route 的构造在 RFC 2543 中规定得极不充分且思路不对；本规范对其做了大幅重构（并大大简化），可以说这是最大的变更。仍为「不使用预置路由」（初始请求的 Route 值经由 Record-Route 之外的某种途径获得）的部署提供向后兼容；在那种场景下新机制不具互操作性。
18. RFC 2543 允许消息中的行以 CR、LF 或 CRLF 结尾；本规范只允许 CRLF。
19. CANCEL 与 ACK 中 Route 的用法在 2543 中未妥善定义，现已明确规定：若请求带 Route，则其 CANCEL 以及对该请求非 2xx 响应的 ACK 需要携带相同的 Route 值；对 2xx 的 ACK 使用从 2xx 响应的 Record-Route 学到的 Route 值。
20. RFC 2543 允许单个 UDP 包中包含多个请求；该用法已被移除。
21. Expires 头部字段与参数中的绝对时间用法被移除——它会让时间不同步的元素（常见情形）产生互操作问题，改用相对时间。
（§28.1 续）

22. Via 的 branch 参数现在对所有元素强制，并承担唯一事务标识符的角色，从而避开 RFC 2543 那套复杂且满是缺陷的事务识别规则。参数值中的魔术字用于判断上一跳是否已使其全局唯一；不存在时比较退回旧规则，因此保证了互操作性。
23. RFC 2543 把「关闭 TCP 连接」等同于 CANCEL，对代理之间的 TCP 连接几乎不可能实现（而且是错的）。现已取消，SIP 处理与 TCP 连接状态之间不再有耦合。
24. RFC 2543 对「UA 能否在已有事务进行中向对端发起新事务」保持沉默，现已明确：non-INVITE 允许，INVITE 不允许。
25. PGP 被移除（规定不足且与更完整的 PGP MIME 不兼容），由 S/MIME 取代。
26. 新增 `sips` URI 方案用于端到端 TLS，与 RFC 2543 不向后兼容：收到 Request-URI 带 SIPS 方案的既有元素很可能会拒绝该请求——这其实是一个特性：它确保只有当整条路径各跳都能安全时，对 SIPS URI 的呼叫才会被投递。
27. 随 TLS 增加了更多安全特性，并在一个更大更完整的安全考虑章节中描述。
28. RFC 2543 不要求代理向上转发 101–199 的临时响应，本规范改为 MUST——这一点很重要，因为后续许多特性都依赖 101–199 全部临时响应的投递。
29. RFC 2543 对 503 着墨很少，而它在表示代理失败或过载时已被广泛使用，需要某些特殊处理：具体地说，收到 503 应当触发尝试联系 DNS SRV 查询结果中的下一个元素；且只有在某些条件下代理才向上转发 503。
30. RFC 2543 定义了 UA 对服务器的认证机制但规定不足，现已移除；改为允许 RFC 2617 的相互认证程序。
31. UA 在收到初始 INVITE 的 ACK 之前不能发送 BYE——2543 允许这样做，但会导致潜在的竞态条件。
32. UA 或代理在收到该请求的临时响应之前不能发送 CANCEL——2543 允许，但会导致潜在竞态条件。
33. 注册中的 `action` 参数被弃用：它对任何有用业务都不足，且当代理上施加应用处理时会引发冲突。
34. RFC 2543 为组播设置了许多特例（抑制某些响应、调整定时器等）。现在组播的作用更为受限，协议运作不因使用组播（相对于单播）而改变；由此带来的局限已被记录。
35. Basic 认证被完全移除并禁止使用。
36. 代理不再在收到 6xx 时立即转发，而是立即 CANCEL 挂起的分支。这避免了一个可能让 UAC 先收 6xx 再收 2xx 的竞态条件。除这一竞态情形外，结果其实相同——6xx 最终仍被向上转发。
37. RFC 2543 未处理请求合并（merging）问题（请求在代理分叉后又在某元素汇合）。合并的处理只在 UA 上进行，并已定义了拒绝除第一个之外所有请求的程序。

### 28.2 次要功能变更

- 新增 Alert-Info、Error-Info、Call-Info 头部字段，用于向用户呈现可选内容。
- 新增 Content-Language、Content-Disposition、MIME-Version 头部字段。
- 新增 「glare（冲突）处理」机制，应对双方同时向彼此发送 re-INVITE 的情形，使用新的 491（Request Pending）错误码。
- 新增 In-Reply-To 与 Reply-To 头部字段，用于支持稍后回补未接来电或消息。
- 新增 TLS 与 SCTP 作为合法的 SIP 传输。
- 原本对「呼叫任意阶段发生失败」描述了多种处理机制，现已大体统一——用 BYE 终止。
- RFC 2543 强制经 TCP 重传 INVITE 响应，但指出实际上只有 2xx 才需要；这是协议分层不足的产物。有了这里更自洽的事务层定义后，已不再需要——只有对 INVITE 的 2xx 响应才在 TCP 上重传。
- 客户端与服务器状态机现在由超时驱动，而非由重传次数驱动，从而可以为 TCP 与 UDP 正确地规定状态机。
- 在 REGISTER 响应中使用 Date 头部字段，为 UA 的日期自动配置提供简单手段。
- 允许注册器拒绝过期间隔太短的注册，为此定义了 423 响应码与 Min-Expires。

## 附录 A 定时器取值表（Table of Timer Values）

表 4 汇总本规范使用的各定时器的含义与默认值：

| 定时器 | 取值 | 章节 | 含义 |
|--------|------|------|------|
| **T1** | 默认 500 ms | §17.1.1.1 | RTT 估计值 |
| **T2** | 4 s | §17.1.2.2 | non-INVITE 请求与 INVITE 响应的最大重传间隔 |
| **T4** | 5 s | §17.1.2.2 | 消息在网络中滞留的最大时长 |
| **Timer A** | 初始为 T1 | §17.1.1.2 | INVITE 请求重传间隔（仅 UDP） |
| **Timer B** | 64\*T1 | §17.1.1.2 | INVITE 事务超时定时器 |
| **Timer C** | > 3 min | §16.6 第 11 条 | 代理的 INVITE 事务超时 |
| **Timer D** | UDP > 32 s；TCP/SCTP 为 0 | §17.1.1.2 | 等待响应重传的时间 |
| **Timer E** | 初始为 T1 | §17.1.2.2 | non-INVITE 请求重传间隔（仅 UDP） |
| **Timer F** | 64\*T1 | §17.1.2.2 | non-INVITE 事务超时定时器 |
| **Timer G** | 初始为 T1 | §17.2.1 | INVITE 响应重传间隔 |
| **Timer H** | 64\*T1 | §17.2.1 | 等待收到 ACK 的时间 |
| **Timer I** | UDP 为 T4；TCP/SCTP 为 0 | §17.2.1 | 等待 ACK 重传的时间 |
| **Timer J** | UDP 为 64\*T1；TCP/SCTP 为 0 | §17.2.2 | 等待 non-INVITE 请求重传的时间 |
| **Timer K** | UDP 为 T4；TCP/SCTP 为 0 | §17.1.2.2 | 等待响应重传的时间 |

> RFC 3261 小结：本篇确立了 SIP 的消息格式（§7）、UA 通用行为（§8）、五个核心方法的语义（CANCEL/REGISTER/OPTIONS/INVITE/BYE，§9–15）、代理行为（§16）、事务与传输（§17–18）、URI 与公共成分（§19）、头部字段与响应码参考手册（§20–21）、认证与 S/MIME（§22–23）、ABNF（§25）与安全模型（§26）。后续 20 篇 RFC 几乎都是对这些章节某一部分的扩展、澄清或修订——阅读顺序建议先看 §12（dialog）与 §17（transaction），再按本合订本的更新关系去对照各专题 RFC。

---

# 第二篇 RFC 3265 — SIP 专用事件通知（原始版本，已被 RFC 6665 废弃）

> Session Initiation Protocol (SIP)-Specific Event Notification
> 作者：A. B. Roach（dynamicsoft） ｜ 类别：Standards Track ｜ 发布：2002 年 6 月 ｜ Updates: RFC 2543
> 官方链接：<https://www.rfc-editor.org/info/rfc3265/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc3265.txt>
> ⚠️ 本文档已被 [RFC 6665](https://www.rfc-editor.org/info/rfc6665/) 废弃（Obsoleted）。本合订本同时收录 3265 与 6665；工程上请以实现 6665 为准，3265 仅作历史与演进对照。

## 摘要

本文档描述 SIP 的一个扩展，目的是提供一个可扩展框架，使 SIP 节点能够向远端节点请求「某些事件已经发生」的通知。本文档所描述机制的具体用途可在未来被标准化。

> 注意：本文档定义的事件通知机制并非面向所有类别事件订阅与通知的通用基础设施。

## 1 引言

本文档提供的方法给出了一个「让这些事件的通知被有序传递」的框架。文中明确：订阅/通知的一般性问题域过于复杂，不可能由单一协议满足；本文的目标是提供一个特定于 SIP 的事件通知框架——它不至于复杂到无法用于简单特性，又足够灵活以支撑强大的业务。不过，基于该框架的 **事件包（event package）** 可以为所描述的事件或事件类定义任意精细的订阅与通知规则。

本文档描述的不是可直接使用的扩展，而必须由其他文档（称为「事件包」）在其之上扩展。用面向对象术语说，它相当于一个抽象基类，必须通过进一步扩展派生出可实例化的类。创建这些扩展的指南见第 4 节。

### 1.1 操作概览

总体概念是：网络中的实体可以订阅各种资源或呼叫的资源状态/呼叫状态，而这些实体（或代其行事的实体）可以在这些状态变化时发送通知。典型消息流：

```
Subscriber          Notifier
    |-----SUBSCRIBE---->|     请求状态订阅
    |<-------200--------|     确认订阅
    |<------NOTIFY----- |     返回当前状态信息
    |--------200------->|
    |<------NOTIFY----- |     返回当前状态信息
    |--------200------->|
```

订阅会过期，必须通过后续 SUBSCRIBE 消息刷新。

### 1.2 文档约定

文中以缩进块呈现的段落是激励性或澄清性文字，属于非规范性内容。方括号编号（如 [1]）指向第 8、9 节的引用条目。全大写关键词按 RFC 2119 [5] 解释。引号与句逗号的位置遵循美国数学会的排版惯例。

## 2 定义

| 术语 | 定义 |
|------|------|
| **Event Package（事件包）** | 一份附加规范，定义通知者要向订阅者报告的一组状态信息；并基于本框架定义传递该状态所需的进一步语法与语义。 |
| **Event Template-Package（事件模板包）** | 一种特殊的事件包，它定义「可应用于所有可能的事件包（含其自身）」的一组状态。 |
| **Notification（通知）** | 通知者向订阅者发送 NOTIFY 消息、以告知该订阅者资源状态这一行为。 |
| **Notifier（通知者）** | 生成 NOTIFY 请求以向订阅者通知资源状态的 UA；通知者通常也接受用于创建订阅的 SUBSCRIBE 请求。 |
| **State Agent（状态代理）** | 代表某资源发布状态信息的通知者；为此它可能需从多个来源收集状态。状态代理对其产生通知的资源总是掌握完整状态信息。 |
| **Subscriber（订阅者）** | 接收 NOTIFY 请求（其中含其感兴趣资源的状态信息）的 UA；订阅者通常也生成 SUBSCRIBE 请求发给通知者以创建订阅。 |
| **Subscription（订阅）** | 与某个 dialog 关联的一组应用层状态，包括指向该 dialog 的指针、事件包名，以及可选的标识令牌；事件包会定义更多订阅状态。按定义，订阅同时存在于订阅者与通知者两侧。 |
| **Subscription Migration（订阅迁移）** | 把一个订阅从一个通知者移动到另一个通知者的行为。 |

## 3 节点行为

### 3.1 SUBSCRIBE 行为描述

SUBSCRIBE 方法用于向远端节点请求当前状态与状态更新。

#### 3.1.1 订阅时长

- SUBSCRIBE 请求应当包含 `Expires` 头部（在 SIP [1] 中定义），该值指示订阅的时长。为使订阅在 Expires 所定时长之外仍然有效，订阅者必须周期性地在同一 dialog 上用新的 SUBSCRIBE 消息刷新订阅。
- 若 SUBSCRIBE 请求中没有 Expires 头部，其隐含默认值由所使用的事件包定义。
- 当且仅当所请求时长大于零、小于一小时，且小于通知者配置的最小值时，通知者可以返回 423（Interval Too Small）错误响应，并在其中带上 `Min-Expires` 头部字段（其定义见 SIP [1]）。200 类响应中的时长可以比请求值更短，但不得更长；若 SUBSCRIBE 指定时长过短，通知者也可按上述规则回 423。
- 对 SUBSCRIBE 的 200 类响应也必须包含 Expires 头部；响应中的时长可以更短，但不得长于请求中的值。响应中的那个时长才是定义订阅时长的值。
- Contact 头部上的 `expires` 参数对 SUBSCRIBE 没有任何语义，明确不等价于 SUBSCRIBE 请求或响应中的 Expires 头部。
- 该机制的一个自然推论是：Expires 为 0 的 SUBSCRIBE 就是「退订」请求。
  > 除退订之外，Expires 为 0 的 SUBSCRIBE 还会触发一次状态抓取（fetch of state），见 §3.3.6。
- 通知者也可能希望取消对某事件的订阅（例如该订阅所指资源已不再可用），该机制的细节见 §3.2.2。

#### 3.1.2 所订阅事件与事件类的标识

事件的标识由三段信息提供：Request-URI、Event 类型，以及（可选的）消息体。

- SUBSCRIBE 的 Request-URI 首先包含足以按 SIP 路由程序把请求送达合适实体的信息；也包含足以标识「希望获得通知的那个资源」的信息，但不一定足以唯一标识事件的性质（例如 `sip:adam@dynamicsoft.com` 既适合用来订阅我的 presence 状态，也适合用来订阅我语音信箱的状态）。
- 订阅者必须在 SUBSCRIBE 请求中恰好包含一个 `Event` 头部，指明所订阅的是哪个事件或事件类。`Event` 中含一个 token，指示所请求状态的类型；该 token 会在 IANA 注册，并对应一个进一步描述该事件/事件类语义的事件包。
- `Event` 头部可以含一个 `id` 参数：若存在，它是一个不透明令牌，用于标识 dialog 内部的某个具体订阅。`id` 参数只在单个 dialog 的范围内有效。
- 若事件包 token 所对应的事件包为其 SUBSCRIBE 请求的消息体定义了行为，则那些语义适用；事件包也可以为 Event 头部定义参数，此时必须定义这些参数的语义。

#### 3.1.3 其他 SUBSCRIBE 头部取值

由于 SUBSCRIBE 会创建 dialog，它可以包含 `Accept` 头部：若存在，它指示后续 NOTIFY 请求中允许的体格式。事件包必须为「没有 Accept 头部」的 SUBSCRIBE 定义行为——通常意味着单一默认体类型。未在本文档描述的头部取值按 SIP [1] 解释。

#### 3.1.4 订阅者的 SUBSCRIBE 行为

- 3.1.4.1 请求订阅：SUBSCRIBE 是创建 dialog 的方法。200 类响应表示订阅已被接受、且会立即发送一个 NOTIFY（并表明该用户被授权订阅所请求的资源）；202 仅表示订阅已被理解，授权可能有也可能没有。200 类响应中的 Expires 指示订阅在未刷新情况下将保持活动的实际时长。非 200 类最终响应表示既未创建订阅也未创建 dialog，且不会发出后续 NOTIFY；所有非 200 类响应（除本文所述的 489 之外）的含义与处理同 SIP [1]。SUBSCRIBE 可以在 Event 头部含 `id` 参数，以区分同一 dialog 中的多个订阅。
- 3.1.4.2 刷新订阅：订阅到期之前的任何时刻，订阅者都可以「在既有订阅的同一 dialog 上、并带上与初始订阅相同的 Event `id` 参数（若初始有）」再发一个 SUBSCRIBE 来刷新计时器；其处理与创建订阅相同，除下述差异。
  > 若初始 SUBSCRIBE 带了 Event 的 `id` 参数，则刷新也必须带完全相同的 `id` 参数；否则会被视为既有 dialog 中的一个新订阅。
刷新用的 SUBSCRIBE 若收到 481 响应，表示该订阅已被终止而订阅者未获通知；此时订阅者应认为该订阅无效。若要重新订阅，须构造一个不相关的初始 SUBSCRIBE（新的 Call-ID 与新的唯一 From tag）。
  刷新若因非 481 的响应而失败，原订阅在「最近一次已知的 Expires 值」（由 SUBSCRIBE 与其响应协商得到，或由 NOTIFY 的 Subscription-State 的 expires 参数传达）之内仍视为有效。
  > 许多这类错误意味着网络或通知者有问题，以致今后不会再收到任何 NOTIFY。
- 3.1.4.3 退订：退订的处理与刷新相同，只是把 Expires 设为 `0`。成功的退订也会触发一次最终 NOTIFY。
- 3.1.4.4 订阅创建的确认：订阅者会期望从每个处理了成功订阅或刷新的节点收到一条 NOTIFY。在第一封 NOTIFY 到达之前，订阅者应认为被订阅资源处于「中性状态（neutral state）」；定义新事件包的文档必须为其应用定义该中性状态（见 §4.4.7）。由于可能存在乱序与分叉，订阅者必须准备好在 SUBSCRIBE 事务完成之前就收到 NOTIFY。

#### 3.1.5 / 3.1.6 代理与通知者的 SUBSCRIBE 行为

代理按 [RFC3261] 的路由规则转发 SUBSCRIBE，并按 §3.2.3 处理 NOTIFY 的路由；通知者在收到 SUBSCRIBE 时执行准入/授权检查、必要时创建 dialog、维护订阅状态机并调度 NOTIFY（详见原文 §3.1.5、§3.1.6，以及 §3.2 的 NOTIFY 行为与 Subscription-State 各取值 `active`/`pending`/`terminated`）。

### 3.2 NOTIFY 行为描述（要点）

NOTIFY 用于承载资源状态，必须携带 `Event`（含与订阅相同的 `id`，若有）与 `Subscription-State` 头部；`Subscription-State` 取值 `active`、`pending`、`terminated`，可带 `reason`（如 `deactivated`、`probation`、`timeout`、`giveup`、`noresource`、`subscriber-expired`）与 `expires` 参数。订阅者必须对 NOTIFY 回 2xx（或对不可理解的体回 489 Bad Event 等错误）。（完整逐条规则见原文 §3.2。）

### 3.3 一般问题（要点）

§3.3 处理：检测 SUBSCRIBE/NOTIFY 支持（§3.3.1，通过 Allow/Supported/require）、CANCEL 请求（§3.3.2）、分叉（§3.3.3，订阅对话不应分叉）、dialog 的创建与终止（§3.3.4）、状态代理与通知者迁移（§3.3.5）、轮询资源状态（§3.3.6：可用 Expires=0 的 SUBSCRIBE 抓取一次状态）、`Allow-Events` 头部用法（§3.3.7，用于告知所支持的事件包列表）、以及与 PINT 的兼容（§3.3.8）。

## 4 事件包（Event Packages）

第 4 节是本框架作为「抽象基类」的核心：给出事件包的适用性（§4.1）、事件模板包（§4.2）、应承载多少状态（§4.3，含完整状态 §4.1 与状态增量 §4.3.2 两种模式），并列出事件包必须定义的 13 项职责（§4.4）：事件包名、Event 头部参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、通知者生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉请求的处理、通知速率、状态代理、示例、用 URI 获取状态。

## 5 安全考虑

原文分七小节：访问控制（§5.1）、通知者的隐私机制（§5.2）、拒绝服务攻击（§5.3）、重放攻击（§5.4）、中间人攻击（§5.5）、机密性（§5.6）。核心是：订阅泄露了资源状态（例如某人是否在家、是否在讲话），因此必须对 SUBSCRIBE 做访问控制，并注意 NOTIFY 的速率可能被用于观察用户行为。

## 6 IANA 考虑（IANA Considerations）

建立「Event Package 名称」注册表及其注册模板（含负责人、邮件列表、已定义头部、事件特定响应码、可能出现在 Subscription-State 的 reason 取值等），并注册 `Allow-Events`、`Event`、`Subscription-State` 头部字段与 489（Bad Event）响应码。对应原文 §6.1–6.4。

## 7 语法（Syntax）

本节描述 SIP 事件通知所需的语法扩展；语义见第 3 节。形式语法定义采用 SIP [1] 所用的 ABNF 格式，并引用其中定义的元素。

### 7.1 新方法

本文档新增两个 SIP 方法：SUBSCRIBE 与 NOTIFY。二者均加入 SIP 消息文法中 `Method` 元素的定义；与其他 SIP 方法名一样，方法名大小写敏感。SUBSCRIBE 用于请求在稍后时间对某个事件或某组事件作异步通知；NOTIFY 用于通知 SIP 节点「此前 SUBSCRIBE 所请求的事件已发生」，并可携带该事件的进一步细节。下表扩充 SIP [1] 的表 2 与表 3（`SUB` 为 SUBSCRIBE，`NOT` 为 NOTIFY）：

```
Header                    Where    SUB NOT
------                    -----    --- ---
Accept                      R       o   o
Accept                     2xx      -   -
Accept                     415      o   o
Accept-Encoding             R       o   o
Accept-Encoding            2xx      -   -
Accept-Encoding            415      o   o
Accept-Language             R       o   o
Accept-Language            2xx      -   -
Accept-Language            415      o   o
Alert-Info                  R       -   -
Alert-Info                 180      -   -
Allow                       R       o   o

Allow                      2xx      o   o
Allow                       r       o   o
Allow                      405      m   m
Authentication-Info        2xx      o   o
Authorization               R       o   o
Call-ID                     c       m   m
Contact                     R       m   m
Contact                    1xx      o   o
Contact                    2xx      m   o
Contact                    3xx      m   m
Contact                    485      o   o
Content-Disposition                 o   o
Content-Encoding                    o   o
Content-Language                    o   o
Content-Length                      t   t
Content-Type                        *   *
CSeq                        c       m   m
Date                                o   o
Error-Info               300-699    o   o
Expires                             o   -
Expires                    2xx      m   -
From                        c       m   m
In-Reply-To                 R       -   -
Max-Forwards                R       m   m
Min-Expires                423      m   -
MIME-Version                        o   o
Organization                        o   -
Priority                    R       o   -
Proxy-Authenticate         407      m   m
Proxy-Authorization         R       o   o
Proxy-Require               R       o   o
RAck                        R       -   -
Record-Route                R       o   o
Record-Route           2xx,401,484  o   o
Reply-To                            -   -
Require                             o   o
Retry-After        404,413,480,486  o   o
Retry-After              500,503    o   o
Retry-After              600,603    o   o
Route                       R       c   c
RSeq                       1xx      o   o
Server                      r       o   o
Subject                     R       -   -
Supported                   R       o   o
Supported                  2xx      o   o
Timestamp                           o   o
To                         c(1)     m   m
Unsupported                420      o   o

User-Agent                          o   o
Via                         c       m   m
Warning                     R       -   o
Warning                     r       o   o
WWW-Authenticate           401      m   m
```

### 7.2 新头部字段

下表扩充 SIP [1] 的表 2 与表 3，并按 §7.1 的修改调整：

```
Header field      where proxy ACK BYE CAN INV OPT REG PRA SUB NOT
-----------------------------------------------------------------
Allow-Events        R          o   o   -   o   o   o   o   o   o
Allow-Events       2xx         -   o   -   o   o   o   o   o   o
Allow-Events       489         -   -   -   -   -   -   -   m   m
Event               R          -   -   -   -   -   -   -   m   m
Subscription-State  R          -   -   -   -   -   -   -   -   m
```

`Event` 加入 SIP 消息文法中 `message-header` 元素的定义。为把响应与 NOTIFY 消息同 SUBSCRIBE 消息匹配，`Event` 头部的事件类型部分按字节比较，`id` 参数 token（若存在）也按字节比较；带 `id` 参数的 `Event` 绝不匹配不带 `id` 参数的 `Event`；比较时不考虑其他参数。例如 `Event: foo; id=1234` 匹配 `Event: foo; param=abcd; id=1234`，但不匹配 `Event: foo`（`id` 不匹配），也不匹配 `Event: Foo; id=1234`（事件部分不匹配）。本文档不定义 event-type 的取值，取值由各事件包定义，且必须在 IANA 注册。每个 `Event` 头部必须恰好列出一个事件类型，禁止一条消息列出多个事件。`Allow-Events` 加入 `general-header` 元素的定义（用法见 §3.3.7）；`Subscription-State` 加入 `request-header` 元素的定义（用法见 §3.2.4）。

### 7.3 新响应码

- 202（Accepted）：加入 `Success` 头部字段定义，含义与 HTTP/1.1 [3] 中定义相同。
- 489（Bad Event）：加入 `Client-Error` 头部字段定义，用于表示服务器不理解 `Event` 头部字段所指明的事件包。

### 7.4 ABNF 定义（原文原样）

以下为新增与修改语法元素的 ABNF 定义；记法同 SIP [1]，本节未定义的元素按 SIP 及其引用文档中的定义。

```
SUBSCRIBEm        = %x53.55.42.53.43.52.49.42.45 ; SUBSCRIBE in caps
NOTIFYm           = %x4E.4F.54.49.46.59 ; NOTIFY in caps
extension-method  = SUBSCRIBEm / NOTIFYm / token

Event             =  ( "Event" / "o" ) HCOLON event-type
                     *( SEMI event-param )
event-type        =  event-package *( "." event-template )
event-package     =  token-nodot
event-template    =  token-nodot
token-nodot       =  1*( alphanum / "-"  / "!" / "%" / "*"
                         / "_" / "+" / "`" / "'" / "~" )
event-param       =  generic-param / ( "id" EQUAL token )

Allow-Events =  ( "Allow-Events" / "u" ) HCOLON event-type
                *(COMMA event-type)

Subscription-State   = "Subscription-State" HCOLON substate-value
                       *( SEMI subexp-params )
substate-value       = "active" / "pending" / "terminated"
                       / extension-substate
extension-substate   = token
subexp-params        =   ("reason" EQUAL event-reason-value)
                       / ("expires" EQUAL delta-seconds)
                       / ("retry-after" EQUAL delta-seconds)
                       / generic-param
event-reason-value   =   "deactivated"
                       / "probation"
                       / "rejected"
                       / "timeout"
                       / "giveup"
                       / "noresource"
                       / event-reason-extension
event-reason-extension = token
```

> 译注：为什么要读 6665 而不是 3265：6665 在保留同一套 SUBSCRIBE/NOTIFY 框架与事件包模板的同时，做了实质改进（明确订阅对话不刷新会终止、规范 `Subscription-State` 与 `Event` 的 id 处理、统一 refresh/重订阅语义、明确 200/202 与 NOTIFY 的时序、补全事件包注册要求等）。本合订本第十四篇即为 RFC 6665 全文精译。

---

# 第三篇 RFC 3853 — SIP 对 S/MIME 高级加密标准（AES）的要求

> S/MIME Advanced Encryption Standard (AES) Requirement for the Session Initiation Protocol (SIP)
> 作者：J. Peterson（Neustar） ｜ 类别：Standards Track ｜ 发布：2004 年 7 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc3853/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc3853.txt>

## 摘要

RFC 3261 目前把 3DES 规定为 SIP 中 S/MIME 实现的强制实现（mandatory-to-implement）密码套件。本文档更新 RFC 3261 的规范性指南，要求 S/MIME 使用高级加密标准（AES）。

## 1 引言

SIP 规范（RFC 3261 [1]）目前对使用安全 MIME（即 S/MIME，RFC 2633 [8]）给出的是可选支持（规范性用词为 MAY）。自 RFC 3261 发布以来，S/MIME 规范与底层的密码消息语法（CMS，RFC 3369 [3]）都经历了一些修订。正在进行的工作已把 AES 认定为可用于 S/MIME 内容加密的算法。

高级加密标准（AES [6]）被普遍认为比三重 DES（3DES，此前被强制用于 S/MIME）更快，且安全性相当；AES 的内存需求也相对较低，适合用于移动或嵌入式设备——这是 SIP 的一个重要用例。

另一项考虑是：SIP 规范对支持传输层安全（TLS，RFC 2246 [7]）给出了 SHOULD 级别的建议，而 SIP 中的 TLS 支持要求使用 AES。也就是说，当前同时支持 TLS 与 S/MIME 的实现必须同时支持 3DES 和 AES。S/MIME 中作为数字签名算法的 DSS 也存在类似的重复开销（SIP 使用的强制 TLS 密码套件要求的是 RSA）。统一 TLS 与 S/MIME 的密码套件与签名算法要求，可以简化安全实现。

因此，把 SIP 的 S/MIME 要求与 S/MIME 标准的既有工作保持一致、并统一 TLS 与 S/MIME 的算法要求，是可取的。迄今为止 S/MIME 尚未在 SIP 用户代理中广泛部署，因此可以在不使任何成规模的 SIP S/MIME 部署作废的前提下更新 S/MIME 的最小密码套件（事实上这些变更很可能让 S/MIME 的支持变得更容易）。本文档因此更新 RFC 3261 中对 S/MIME 的规范性要求。

> 注意：S/MIME 工作组对这些修订的工作仍在进行。本文档会持续跟踪其演进。通过在 SIP 工作组尽早启动这一流程，我们为拟议变更提供了早期征询意见的机会，并向实现者预先提示 SIP 的 S/MIME 要求可能发生变化。

## 2 术语

本文档中的关键词 `MUST`、`MUST NOT`、`REQUIRED`、`SHALL`、`SHALL NOT`、`SHOULD`、`SHOULD NOT`、`RECOMMENDED`、`NOT RECOMMENDED`、`MAY` 和 `OPTIONAL` 应按 BCP 14、RFC 2119 [2] 的解释使用，标示合规 SIP 实现的需求等级。

## 3 SIP 的 S/MIME 密码套件要求

以下文本更新 RFC 3261 第 23.3 节（具体是第 5 个要点）。原文为：

> o S/MIME implementations MUST at a minimum support SHA1 as a digital signature algorithm, and 3DES as an encryption algorithm. All other signature and encryption algorithms MAY be supported. Implementations can negotiate support for these algorithms with the "SMIMECapabilities" attribute.

更新后的文本为：

- S/MIME 实现必须至少支持 RSA 作为数字签名算法、SHA1 作为摘要算法 [5]，以及 AES 作为加密算法（按 [4] 规定）。
- 对于密钥传输，S/MIME 实现必须支持 [5] 第 4.2.1 节规定的 RSA 密钥传输。
- 支持 AES 的 S/MIME 实现必须支持 128 位 AES 密钥，并应当支持 192 位与 256 位密钥。
- 注意：S/MIME 规范 [8] 本身强制要求支持 3DES 作为加密算法、DH 作为密钥加密、DSS 作为签名算法。在 SIP 的 S/MIME profile 中，对 3DES、DH 与 DSS 的支持是「建议但不强制」的。
- 所有其他签名与加密算法可以支持。实现可以使用 `SMIMECapabilities` 属性协商对各算法的支持。
- 由于 SIP 是 8 位透明的（8-bit clean），所有实现必须对 SIP 中的 S/MIME 使用 8 位二进制 Content-Transfer-Encoding。实现也可以具备接收 base-64 Content-Transfer-Encoding 的能力。

## 4 安全考虑

把 S/MIME 的要求从三重 DES 迁移到 AES，据知不会引入任何新的安全考虑。

> 译注：对 SIP 开发者的实际影响：本规范把 RFC 3261 §23.3 中「至少支持 SHA1 签名 + 3DES 加密」改写为「至少支持 RSA 签名 + SHA1 摘要 + AES 加密（128 位强制、192/256 建议）」，并明确 SIP 中 S/MIME 必须使用 8 位二进制的 Content-Transfer-Encoding。若你的 SIP 栈同时启用 TLS 与 S/MIME，算法集合可以合并，显著降低实现负担。

---

# 第四篇 RFC 4320 — 采取措施解决 SIP non-INVITE 事务的已知问题

> Actions Addressing Identified Issues with the Session Initiation Protocol's (SIP) Non-INVITE Transaction
> 作者：R. Sparks（Estacado Systems） ｜ 类别：Standards Track ｜ 发布：2006 年 1 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc4320/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc4320.txt>

## 摘要

本文档描述对 SIP 的若干修改，以解决已识别出的 non-INVITE 事务（NIT）问题。这些修改降低了消息在与 NIT 固有竞态条件中「落败」的概率，减少了无用网络流量，并在元素停止响应时提升了 SIP 网络的健壮性。这些变更更新 RFC 3261 定义的行为。

## 1 引言

SIP non-INVITE 事务模型的固定时长制造了不少令人不快的边界条件，而临时响应对 NIT 状态机的影响又加剧了其中一些负面影响。这些问题记录在 RFC 4321 [3] 中，概括如下：

- non-INVITE 事务必须立即完成，否则有输掉竞态的风险；
- 输掉竞态会导致请求方停止向响应方发送流量（响应方会被临时「拉黑」）；
- 临时响应会延迟「最终响应丢失」之后的恢复；
- 408 对 non-INVITE 事务毫无用处；
- 当经过 N 个代理的 non-INVITE 事务超时，可能形成 O(N²) 量级的、无用的 408 响应风暴。

本规范指定对 RFC 3261 [1] 的更新，以改善这些边界条件出现时 SIP 元素的行为。

## 2 改善「响应只是被延迟」的情形

把问题限定在「所有元素最终都会响应、网络最终都会投递消息」的情形时，有两个目标：①降低输掉竞态的概率（最好降到可忽略）；②减少或消除无用消息。

### 2.1 行动一：充分利用临时响应

- 对 non-INVITE 请求，禁止非 100 的临时响应；
- 对 non-INVITE 请求，在 Timer E 达到 T2 之前（针对 UDP 跳）禁止 100 Trying；
- 在 Timer E 达到 T2 之后（针对 UDP 跳）允许 100 Trying；
- 对可靠传输上的各跳允许 100 Trying。

理由：由于 non-INVITE 事务必须快速完成 [3]，除「我还在这儿」之外（这可以由 100 Trying 提供）的任何信息，推迟到最终响应里同样有用——发送非 100 的临时响应只是浪费带宽。

如 [3] 所示，在 NIT 内、Timer E 达到 T2 之前发送任何临时响应，都会损害「不可靠传输故障」的恢复能力。

若没有临时响应，一个迟到的最终响应与「完全没有响应」等价，很可能导致迟到响应的元素被拉黑 [3]。因此，若某元素确实在推迟其最终响应，在 Timer E 达到 T2 之后发一个 100 Trying，既能避免拉黑，又不损害不可靠传输故障的恢复。

在可靠传输上同样会发生「迟到响应即拉黑」。因此，若处理「经可靠传输收到的请求」的元素确实在推迟最终响应，那么在超时之前较早地发出 100 Trying 就能避免拉黑。立即发送 100 Trying 不会像在 UDP 上那样损害事务，但「总是发送」的策略会产生不必要的流量。一个合理的折中是：在经过「若为 UDP 跳则 Timer E 达到 T2 所需时长」之后再发送 100 Trying。

### 2.2 行动二：消除无用的迟到响应风暴

- 对 non-INVITE 请求，禁止 408；
- 代理吸收（absorb）游离（stray）的 non-INVITE 响应。

理由：对 non-INVITE 的 408 总是来得太晚而无用 [3]——客户端本来就完全知道超时情况。这条消息唯一能传达的信息是「服务器是否认为事务已超时」，而在 NIT 当前设计下，客户端拿着这个知识什么也做不了。因此 408 只是在浪费网络资源，并加剧 [3] 中展示的响应轰炸。

迟到的 non-INVITE 响应按定义是在客户端事务的 Timer F 已触发、事务已进入 Terminated 之后到达的，因此无法与游离响应区分。把协议行为改为禁止转发 non-INVITE 游离响应，即可止住迟到响应风暴；同时也增强了代理针对「利用 RFC 3261 转发此类游离响应的要求」的恶意用户的防御。

## 3 改善「元素根本不打算响应」的情形

把问题范围扩大到元素故障或网络故障时，目标变为三个：①识别元素何时无响应；②尽量少地把有响应的元素误判为无响应；③在后续请求中避开无响应的元素。

- 行动一帮助实现前两个目标：它显著提升了一个元素区分「下游元素故障」与「下游元素只是延迟响应」的能力。在事务超时之前几乎肯定会收到某种响应（临时或最终），因此元素可以更有把握地认为「完全没有响应」就意味着对端不可用，并按 [1]、[2] 中既有要求处理该情形。
- 实现第三个目标需要对协议做更激进的改动。如 [3] 所述，除非实现采取超出 [1]、[2] 规定的措施、在事务之间记住无响应的目的地，否则未来的 non-INVITE 事务很可能再次失败。把这些额外措施标准化留待未来工作。

## 4 对 RFC 3261 的规范性更新

### 4.1 行动一（规范性条款）

1. SIP 元素不得对 non-INVITE 请求发送任何 Status-Code 不为 100 的临时响应。
2. SIP 元素不得在任何不可靠传输（如 UDP）上、早于「客户端事务的 Timer E 被重置为 T2 所需时长」这一时刻，以 Status-Code 100 响应 non-INVITE 请求。
3. SIP 元素可以在可靠传输上的任何时刻，以 Status-Code 100 响应 non-INVITE 请求。
4. 不论传输类型，若 SIP 元素在「客户端事务的 Timer E 被重置为 T2 所需时长」之后仍未以其他方式响应，则必须以 Status-Code 100 响应 non-INVITE 请求。

### 4.2 行动二（规范性条款）

1. 事务有状态的 SIP 元素不得对 non-INVITE 请求发送 Status-Code 为 408 的响应。其结果是：无法在事务到期前响应的元素将完全不发送最终响应。
2. 事务有状态的 SIP 代理不得对 non-INVITE 请求发送任何响应，除非它存在一个处于非 Terminated 状态的匹配服务器事务。其结果是：该代理不会转发任何「迟到」的 non-INVITE 响应。

## 5 安全考虑

本文档对核心 SIP 规范 [1] 做了若干小改动以提升 non-INVITE 事务的健壮性，其中许多动作同时也能防止泛洪与拒绝服务攻击。

- 禁止对 non-INVITE 事务发 408：若无此变更，如 [3] 所述，代理会自动产生一场无用响应的风暴。攻击者可以利用这一点——通过社会工程或 DNS 投毒诱使用户代理向「黑洞」发送 non-INVITE 请求，或选择性地丢弃响应。
- 禁止代理转发迟到响应：若无此变更，攻击者可以轻易伪造看似「迟到响应」的消息；所有符合 RFC 3261 的代理都被要求转发这些响应，从而浪费带宽与 CPU，并可能压垮目标用户代理（尤其是低速连接上的）。
- 其余变更不影响 SIP 协议的安全性。

> 译注：本规范与 RFC 3261 §8.2.6.1 中「UAS 不应对 non-INVITE 发临时响应」的 SHOULD 级别建议相比，升级为 MUST NOT（且限定为「非 100 的临时响应」），并对 100 Trying 的发送时机给出了明确的 T2/Timer E 判据；同时新增「事务有状态元素不得对 non-INVITE 发 408」「代理不得转发迟到的 non-INVITE 响应」两条硬约束。调试现网「呼叫建立卡顿、随后大量 408」问题时，应优先按本规范核对行为。

---

# 第五篇 RFC 4916 — SIP 中的已连接身份（Connected Identity）

> Connected Identity in the Session Initiation Protocol (SIP)
> 作者：J. Elwell（Siemens Enterprise Communications Limited） ｜ 类别：Standards Track ｜ 发布：2007 年 6 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc4916/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc4916.txt>

## 摘要

本文档提供了一种手段，使收到「建立对话请求」的 SIP 用户代理（UAS）能够通过一个反方向请求把自己的身份告知对端 UA，并使该身份可被认证服务（Authentication Service）签名。由于建立对话的请求可能被重定向（retargeting，即改变 Request-URI），收到该请求的 UAS 的身份可能与 To 头部字段中的身份不同。同一机制也可用于表明对话期间身份发生了变化（例如由于网关后方 PSTN 中的某个动作）。本文档规范性地更新 RFC 3261。

## 1 引言

SIP（RFC 3261 [1]）不仅发起会话，也提供会话两端各方的身份信息。用户需要这些信息来决定如何处置由 SIP 发起的通信。接听呼叫的一方的身份，可能与初始被叫不同（原因如呼叫前转、呼叫分配、呼叫代接）；而且呼叫一旦被接听，某一方还可能因呼叫转移、呼叫保留与取回等原因被另一个不同身份的用户替换。尽管某些情况下确有理由不披露这些身份，但提供一种传递该信息的机制仍然是可取的。

本文档扩展 `From` 头部字段的用法，使其在已有 INVITE 对话上下文内的任一方向上都能承载通常所说的「已连接身份（connected identity，即已接通用户的身份）」，可用于传达：

- 呼叫被接听时，把被叫身份告知主叫；
- 接听之前，传达潜在被叫（potential callee）的身份；
- 在 PSTN 内部或使用第三方呼叫控制（3PCC）技术的 B2BUA 内部完成呼叫转移等呼叫重排之后，传达替换了主叫/被叫的那个用户的身份。

> 注意：使用涉及 REFER 方法的标准 SIP 呼叫转移技术会导致建立一个新对话，因此主叫与被叫身份的正常机制即可适用。
> 在响应中提供应答者的身份（所谓「响应身份」）不在本文档范围内——即便 somehow 能在响应中传达身份，通常也难以认证该 UAS；把身份放在一个独立的请求中，就能使用正常的认证技术。

## 2 术语

规范性关键词按 RFC 2119 [2] 解释。本规范另定义下列术语：

| 术语 | 含义 |
|------|------|
| caller（主叫） | 发出 INVITE 以发起呼叫的 UA 所服务的用户 |
| caller identity（主叫身份） | 主叫的身份（AOR） |
| callee（被叫） | 通过对 INVITE 发送 2xx 应答而接听呼叫的 UA 所服务的用户 |
| callee identity（被叫身份） | 被叫的身份（AOR） |
| potential callee（潜在被叫） | INVITE 所指向、从而形成早期对话的任一 UA 的用户；由于请求的并行或串行分叉，他不一定是最终接听者 |
| connected user（已连接用户） | 参与已建立呼叫的任何用户，包括主叫、被叫，以及呼叫重排（如转移）后替换主叫/被叫的用户 |
| connected identity（已连接身份） | 已连接用户的身份（AOR） |

## 3 方案总览

已连接身份通过一个对话中段（mid-dialog）请求提供：该请求的 UAC 把自己的身份写入请求的 `From` 头部字段。为提供认证，由路径上合适的认证服务插入 `Identity` 头部字段（RFC 4474 [3]）。除非在 UAC 上直接提供，认证服务通常位于一台做了 record-route、且能够认证该 UAC 的代理上。

- 在 INVITE 的反方向上、于接听之前或接听时刻发出的请求，可分别指示潜在被叫或被叫的身份；
- 在 INVITE 的同方向上、接听之前发出的请求，可指示主叫发生了变化；
- 接听之后任一方向的请求，可指示已连接用户的变化。
- 所有情形下，都必须先建立对话（早期或已确认）才能发送这样的请求。

该方案使用 UPDATE 方法（RFC 3311 [4]），某些情形下也用 re-INVITE：

- 发送被叫身份：INVITE 的 UAS 在发出 2xx 并收到 ACK 之后发送 UPDATE；
- 发送潜在被叫身份：预期需支持 RFC 3262 [5]（PRACK），此时 INVITE 的 UAS 在收到并响应 PRACK 之后（即发出可靠 1xx 之后）发送 UPDATE。UPDATE 也可以合并其他用途，例如在早期对话中同时携带潜在被叫身份与早期媒体的 SDP offer。
- 指示已连接身份变化：可用 UPDATE 或 re-INVITE。若因其他原因本来就要用 re-INVITE，则用之（例如 B2BUA 用 3PCC 技术做转移时，必须发一个不含 SDP offer 的 re-INVITE 以向 UA 索取 SDP offer）。

本方案要求改变对话中段请求及其响应中 To/From 头部字段的 URI（而不是 tag），与建立对话那两个消息中的对应值不同。RFC 3261 §12.2.1.1 早已设想过这一点：

> "在后续请求中使用原始请求 To 与 From 字段中的 URI，是为了与用 URI 标识对话的 RFC 2543 [6] 保持向后兼容。本规范只用 tag 标识对话。预计本规范后续版本会废弃「对话中段请求必须回显原始 To 与 From URI」。"

因此本文档废弃了「对话中段请求及其响应必须回显原始 To/From URI」这一要求（构成对 RFC 3261 的变更）。本文档不为「无法容忍 URI 改变的代理」提供任何兼容措施，因为 URI 可变早已被预期。为照顾无法容忍 URI 改变的 UA，本文档引入新的 option tag `from-change`，用于在 Supported 中给出支持的肯定指示。由于只向已表明支持该选项的目标发送「From URI 已改变」的请求，因此无需在 Require 中发送该 option tag。

除了允许 From 的 URI 在对话期间随已连接身份变化，本文档还要求：在对话中段请求的 From URI 中收到已连接身份的 UA，必须把该 URI 用于它随后发出的任何对话中段请求的 To 头部字段。

若对话中段请求的路径上没有合适的认证服务，UAS 将收到未经认证的已连接身份（即没有对应的 Identity 头部字段），其影响见第 7 节。

## 4 行为

### 4.1 在已有对话之外发出 INVITE 的 UA 的行为

发出 INVITE 时，符合本规范的 UA 必须在 `Supported` 中包含 `from-change` option tag。
> 发送 `from-change` 并不保证后续请求中一定能收到已连接身份。

### 4.2 在已有对话之外收到 INVITE 的 UA 的行为

- 收到 INVITE 后，符合本规范的 UA 必须在任何建立对话的响应的 `Supported` 中包含 `from-change`。
- 早期对话形成之后，若已在某个 Supported 中收到 `from-change`，UA 可以在同一对话上发起 UPDATE（RFC 3311 [4]），前提是她已向 INVITE 发出过可靠临时响应，且已收到并响应了 PRACK。
- 完整对话形成之后（即已向 INVITE 发出 2xx 最终响应），若已收到 `from-change` 且尚未在早期对话上发过 UPDATE，UA 必须在同一对话上发起 UPDATE。
- 两种情形下，该 UPDATE 请求必须在 `From` 头部字段的 URI 中携带被叫（或潜在被叫）的身份（若要求匿名，则携带匿名身份）。
  > 即使该 URI 与 INVITE 的 To URI 并无不同，发送一个新请求也能让认证服务对该身份施加认证断言，并向对端 UA 确认「已连接身份与 INVITE 中 To URI 所指示的身份相同」。

### 4.3 身份在已建立对话期间发生变化的 UA 的行为

若在某 INVITE 对话中已在 Supported 收到 `from-change`，且该 UA 关联的身份相对于「它上一次在发出的请求的 From 中表明的身份」发生了变化（例如因转移），则该 UA 必须在同一对话上发起一个请求，其 `From` 头部字段的 URI 携带新身份（或匿名身份）。为此必须使用 UPDATE 方法，除非同一时刻因其他原因正在使用 re-INVITE。

### 4.4 UA 的一般行为

#### 4.4.1 发送对话中段请求

- 发送对话中段请求时，UA 必须遵守 RFC 4474 [3] 关于填充 From URI 的各项要求（包括实现匿名的规定）。
  > 这使得路径上的认证服务能够插入 Identity 头部字段。
- 发送对话中段请求时，UA 必须把 `To` 头部字段的 URI 填充为该对话当前的远端 URI（remote URI）——该值依本文档 §4.4.2 的规则更新，而不是像 RFC 3261 [1] 那样在对话开始时固定。
- 在发出一个「From URI 已修订」（即相对于本对话上一个请求的 From URI、或相对于收到的建立对话的 INVITE 的 To URI 有变化）的请求之后：UA 必须在同一对话的所有未来请求的 From 中发送同一 URI，除非身份再次变化；同时 UA 必须准备好在后续对话中段请求的 To 中接收该修订后的 URI，并且必须至少继续准备好接收旧 URI，直到收到一个 To 中含修订 URI 的请求为止。
- 若 UAS 不接受该已连接身份，可以按 RFC 4474 [3] 拒绝该对话中段请求。若 UAC 对某个对话中段请求收到 428、436、437 或 438 响应：对「会终止对话的请求」，UAC 应当把该对话视为已终止；对其他请求，应当不采取任何动作。
  > 重试该请求或发送任何其他对话中段请求，很可能得到相同响应，因为 UA 无法控制认证服务的行为。

#### 4.4.2 接收对话中段请求

- UA 从对端收到对话中段请求时，可以使用其 From URI 中的身份（例如向用户显示）。UA 可以区分已签名与未签名的身份；对已签名身份，若无法确信路径上存在验证器（Verifier），UA 应当调用验证器（见 §4.6）。
- 若 UA 从对端收到的对话中段请求中，From URI 不同于该对话上一个请求所收到的、或不同于原始 INVITE 的 To 中所发送的，且 UA 发送了 2xx 响应，则该 UA 必须按 RFC 3261 [1] 的定义更新该对话的远端 URI——这将使按 §4.4.1 的规则，后续由该 UA 发出的请求的 To 使用新值。若发送的是任何其他最终响应，UA 不得更新该对话的远端 URI。

### 4.5 认证服务行为

认证服务在处理对话中段请求时必须按 RFC 4474 [3] 行事。
> 注意：RFC 4474 对「From 中的身份并非该 UAC 有权断言的身份时该怎么做」保持沉默，因此是拒绝该请求、还是不加 Identity 头部字段直接前转，属于本地政策。对对话中段请求可以采取与其他请求不同的政策。
> 注意：当 UA 符合本规范时，认证服务（在正常认证规则之下）应当能够认证请求的发送者「就是 From 所标识的那个实体」，因而能够为该身份提供签名。这与不支持本规范的 UA 形成对比——那里，重定向与对话中段身份变化会使 From 不再能准确标识请求发送者。

### 4.6 验证器行为

处理对话中段请求时，认证服务必须按 RFC 4474 [3] 行事并按下述更新。RFC 4474 指出：请求中没有 Identity 头部字段时是否以 428（Use Identity Header）拒绝，属于政策问题。UA 对对话中段请求可以采用与其他请求不同的政策。

### 4.7 代理行为

- 收到对话中段请求的代理，必须准备好 `To` 头部字段 URI 和/或 `From` 头部字段 URI 与建立对话那两个消息中出现的不同。
- 能够为对话中段请求提供认证服务的代理，若它从 UAC 收到的建立对话请求中表明 `Supported: from-change`，则必须record-route。

## 5 示例

原文第 5 节给出三条完整信令流程（接听后发送已连接身份、PSTN 内转移导致的身份变化、以及早期对话中的潜在被叫身份），其中包含 example.com 域所用的 RSA 私钥（PEM 格式，用于认证服务在 Identity 头部字段中生成签名）以及逐条 INVITE / 200 OK / ACK / UPDATE / PRACK 报文与对应的 `Identity`、`Identity-Info` 头部字段。

> 这些示例报文较长且包含加密样例数据，本合订本按约定保留章节而不逐字复制报文；需要时请直接查阅原文 §5：<https://www.rfc-editor.org/rfc/rfc4916.txt>。示例中若干消息包含超过 72 字符的未折行行，被捕获在标签之间，把标签之间的各行直接拼接（丢弃换行/回车）即可还原单行。

## 6 IANA 考虑（IANA Considerations）

本文档定义一个新的 option tag `from-change`（用于 Supported 表明支持对话中段 From URI 变化），并按 RFC 3261 §27.1 的指引在 SIP「Option Tags」注册表中登记该值。本节同时给出该 option tag 所对应的头部字段用法（对话中段请求的 From/To URI 更新规则见 §4）。

## 7 安全考虑（Security considerations）

若路径上没有认证服务，已连接身份是未经认证的；接收方应当把未签名的身份视为仅供参考、不等同于被断言的身份，并可（§4.4.2）区分签名/未签名身份；本机制不改变 RFC 4474 关于 Identity 头部字段验证、匿名（`anonymous@invalid` 形式）与拒绝响应（428/436/437/438）的既有安全考量。

> 译注：本规范的实际效果是「允许并规范 To/From URI 在对话中段变化」，配套三个硬性要求：①双方都要在 Supported 中带 `from-change`；②被叫在收到 2xx+ACK 之后必须发一个 UPDATE，把自己的 AOR 放进 From（潜在被叫身份则靠 PRACK 之后的 UPDATE）；③接收方在回 2xx 时必须更新对话的 remote URI，从而后续请求的 To 使用新值。呼叫中心、彩铃/PKDT 中继、B2BUA 与 3PCC 场景是典型用例；若代理不做 record-route，认证服务就无法插入 Identity，收到的就是未签名身份。

---

# 第六篇 RFC 5393 — 处置 SIP 分叉代理中的放大漏洞

> Addressing an Amplification Vulnerability in Session Initiation Protocol (SIP) Forking Proxies
> 作者/编辑：R. Sparks（Tekelec）、S. Lawrence（Nortel）、A. Hawrylyshen（Ditech Networks）、B. Campen（Tekelec） ｜ 类别：Standards Track ｜ 发布：2008 年 12 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc5393/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc5393.txt>

## 摘要

互操作测试发现，按 [RFC3261] 定义的分叉 SIP 代理行为存在一个漏洞：它可被利用，使少量合法 SIP 请求产生极其大量的代理间消息。某一版本的攻击演示了「不到 10 条报文可激发多达 2^71 条报文」。本文档针对该漏洞规定 SIP 协议的规范性变更：代理把请求分叉到一个以上目的地时，必须确保自己并未参与一个请求环路。仅凭这一条规范性更新，仍不足以抵御涉及多个 AOR 的精心构造变体，因此本文档另外定义 `Max-Breadth` 机制，限制由分叉请求引起的并发分支总数（只限并发，不限制请求一生中可以经过的分支总数）。

## 1 引言

本更新中的机制能抵御「使用少量资源」的该类攻击变体，其中包括因配置失误造成的多数非故意自伤场景。但拥有足够多不同资源的攻击者仍然能够激发大量报文：并发消息数会被 Max-Breadth 限制，因此整个攻击会被摊到很长时间内，给运营者留下检测并在协议之外采取纠正措施的机会。防止这种形态的攻击仍需要未来的协议工作。

## 2 约定与定义

规范性关键词按 RFC 2119 [RFC2119] 解释。

## 3 漏洞：利用分叉泛洪网络

设两个符合 RFC 3261 的代理/注册服务器 P1、P2，以及四个 AOR：`a@P1`、`b@P1`、`a@P2`、`b@P2`（假定两台服务器都不做环路检测；该假定不是必需的，只是便于表达——用单台服务器上的单个账户同样可实现本攻击）。用普通 REGISTER 建立如下绑定：

```
REGISTER sip:P1 SIP/2.0
To: <sip:a@P1>
Contact: <sip:a@P2>, <sip:b@P2>

REGISTER sip:P1 SIP/2.0
To: <sip:b@P1>
Contact: <sip:a@P2>, <sip:b@P2>

REGISTER sip:P2 SIP/2.0
To: <sip:a@P2>
Contact: <sip:a@P1>, <sip:b@P1>

REGISTER sip:P2 SIP/2.0
To: <sip:b@P2>
Contact: <sip:a@P1>, <sip:b@P1>
```

绑定就绪后，向四个 AOR 中任意一个（例如 `a@P1`）引入一个 INVITE：该请求分叉成 2 个由 P2 处理的请求，P2 再分叉成 4 个由 P1 处理的请求，P1 又分叉成 8 个……如此指数增长（见图 1 的请求传播树）。

```
                       |
                     a@P1
                   /      \
                a@P2      b@P2
               /   \      /   \
            a@P1  b@P1  a@P1  b@P1
            /\    /\    /\    /\
          a@P2 b@P2 …            （逐层倍增）
```
**图 1：攻击的请求传播**

请求会沿这棵树一直传播，直到 Max-Forwards 归零。若端点与两台代理都遵循 RFC 3261 的建议，树深将达到 70 层，代表 2^71−1 个请求。若处理整棵树所需时间超过任一代理的 Timer C，实际消息数会大得多——此时还会有 408 响应风暴和/或 CANCEL 风暴沿树传播。注意本场景只涉及两台代理，而每台都必须为它见到的所有事务保持状态（场景后段同时有至少 2^70 个活跃事务）。

单服务器单账户变体：若能说服该服务「属性不同（参数、方案、嵌入头部）的 contact 足够不同」，且这些参数在转发新请求时不参与 AOR 比较，攻击可以简化。由于 RFC 3261 规定「在查位置服务之前必须从 URI 中移除所有 URI 参数」且「Contact 中的 URI 用 URI 等价规则比较」，下面这一条 REGISTER 就足以完成布置：

```
REGISTER sip:P1 SIP/2.0
To: <sip:a@P1>
Contact: <sip:a@P1;unknown-param=whack>,<sip:a@P1;unknown-param=thud>
```

实测：该攻击在某次 SIPit 上被真实复现。场景扩展到两台以上代理，各参与代理都把 Max-Forwards 限制为不超过 20；在构造攻击的几条报文之后，参与代理之间开始互相轰炸。按实验允许的数小时运行时间外推，该场景约需不到 10 天完成。若代理采用 RFC 3261 推荐的 Max-Forwards=70、并假设状态增长时性能线性下降，则处理最初那一条 INVITE 需要 3 万亿年。值得注意的是，有几台代理在场景过程中重启，重启后又重新加入攻击（只要它们跨重启保持了注册状态）——这说明若该攻击在公网发动，可能需要所有受影响元素协同才能停止。

仅有环路检测是否足够：对上述场景，任何一台代理实施本文档的环路检测都会立即阻止攻击（若所有代理都实现，第一个场景被激发的消息总数降到 14；单服务器变体降到 10）。但存在一个使用多个 AOR 的变体，仅靠环路检测不足以防卫：每个参与的 AOR 都分叉到所有其他 AOR。当参与 AOR 数量较小（例如 10）时，树中的路径要先生成极大数量的报文才会成环。在当前可得的网络上取得足够多的 AOR 来发动这种攻击是完全可行的。

此时请求往往要经过很多跳才完成一次环路，且攻击期间会出现数量极多的不同环路。事实上，若 N 为参与 AOR 的数量且 N ≤ Max-Forwards，则即使所有代理都在做环路检测，攻击产生的流量也大于 N!：

```
   N   |  被转发的请求数（全代理环路检测下）
   ----+------------
    1  |           1
    2  |           4
    3  |          15
    4  |          64
    5  |         325
    6  |        1956
    7  |       13699
    8  |      109600
    9  |      986409
   10  |     9864100
```

> 推导：设 N 个 AOR 都配置为分叉到整个集合，从 AOR 1 开始。其余 N−1 个 AOR 的每一个排列都会展开，定义 (N−1)! 条不重复任何 AOR 的不同路径；随后每条路径在末尾还会 N 路分叉一次，并在每个分支上被检测到环路。仅这些最后的分支就合计 N! 个请求。

另外要注意：在所有场景中，每台分叉代理都可以再增加一个指向单个受害者（甚至可能不是 SIP 感知的元素）的分支，从而把巨量流量导向该受害者——来源数量最多可达参与攻击的 AOR 数量。

## 4 对 RFC 3261 的更新

### 4.1 强化「必须做环路检测」的要求

- 当 SIP 代理把某个请求分叉到多于一个位置时，必须确保该请求没有在本代理处形成环路。建议代理通过执行本文档定义的环路检测步骤来满足该要求。
- 之所以把「必须使用本文档细化后的 RFC 3261 环路检测算法」定为 should 强度，是为了给未来的标准轨机制留出空间——那些机制能让代理判定自己并未环路。例如：分叉到用 `sip-outbound` 机制 [OUTBOUND] 建立的目的地的代理，就会知道那些分支不会环路。
- 只把请求转发到单个位置的 SIP 代理可以做环路检测，但不要求。因为转发到单一位置时，被利用的放大风险并不存在，Max-Forwards 机制能在其设计范围内保护网络（但请始终记住：不分叉地耗尽 Max-Forwards 仍会带来一个常量倍数）。即使某请求在网络推进过程中曾被本代理分叉过（并做过环路检测），在把它转发到单一位置时也不要求做环路检测。

### 4.2 更正并澄清 RFC 3261 的环路检测算法

#### 4.2.1 对 RFC 3261 §16.6 第 8 项的替换（新增 Via 头部字段值）

> 代理必须在副本的所有既有 Via 之前插入一个 Via 头部字段值，其构造遵循 §8.1.1.7 的同一组指南。这意味着代理会计算自己的 branch 参数，它对该分支全局唯一并含有必需的魔术字。注意：只遵循 §8.1.1.7 的指南所得到的 branch 参数，对螺形或环路穿过某代理的不同实例而言会不同。

- 被 RFC 5393 要求做环路检测的代理，其写入 Via 的取值有额外约束：这类代理应当创建一个可用任何实现相关方式切分为两部分的 branch 值。（下文假定存在这两部分；若代理改用其他机制，则保证这两部分所要求属性成立是实现者的责任。）
- 第一部分必须满足 §8.1.1.7 的约束。第二部分用于环路检测并区分 loop 与 spiral。
- 第二部分必须随位置服务逻辑在决定重定向或转发该请求时所用到的任何字段而变化——这样才能通过「让代理识别出没有影响请求处理的取值发生变化」来把环路请求与螺形区分开。因此，第二部分必须至少取决于收到的 Request-URI 以及处理该请求时用到的任何 Route 头部字段值。实现者须注意把该特定实现中位置服务逻辑用到的所有字段都纳入。
- 第二部分不得随请求方法变化。CANCEL 与非 200 的 ACK 必须与其所取消/确认的对应请求有相同的 branch 参数值——该值被服务器用于关联这些请求（见 §17.2.3 与 §9.2）。

#### 4.2.2 对 RFC 3261 §16.3 第 4 项的替换（环路检测检查）

> 被 RFC 5393 要求做环路检测的代理，在转发请求之前必须执行下述环路检测测试：检查请求中每一个 sent-by 值与本代理曾写入先前请求的值的 Via 头部字段值，查看其中 §4.2.1 定义的「第二部分」。若加入该 Via 时消息并未分叉，则第二部分不存在。若第二部分存在，代理必须对本请求执行 §4.2.1 描述的第二部分计算，并把结果与 Via 中收到的值比较：两者相等 → 请求已环路，代理必须以 482（Loop Detected）拒绝；两者不同 → 请求是螺形，继续下一步处理。

#### 4.2.3 环路检测对整体网络性能的影响

这些要求与「使用本文档环路检测机制」的建议，做的是一项有利交换：用最多 O(n²) 的工作量，换取避免消息数量指数增长——消息穿过 n 个代理时，工作量至多为 n²；更准确地说为 O(m·n)，其中 m 是路径上把请求分叉到多于一处的代理数量（实践中 m 预期很小）。

本算法要求代理检查收到的请求中每一个 Via 元素。最坏情况下（消息穿过 N 台都做了环路检测的代理），第 k 台代理做 k 次检查，总计为 Σk (k=1..N) = N(N+1)/2。

#### 4.2.4 给实现者的提示

- 分叉时构造 branch 第二部分的常见做法：对「Request-URI ＋ 处理中用到的任何 Route 头部字段值 ＋ 位置服务逻辑用到的其他任何值」的拼接计算哈希。哈希的选择应使两组不同参数相碰的概率很低；由于需要比较的输入数量最多为 70，即便用相对小的哈希值（如 32 位）相碰概率也很低。[RFC4960] 规定的 CRC-32c 是可接受的具体函数，MD5 [RFC1321] 也是（此处选用 MD5 纯粹因为非密码学性质——能控制输入以制造哈希碰撞的攻击者，本就能以多种方式攻击该连接）。
- 用哈希构造第二部分时，实现应当在输入中至少纳入一个「在不同事务试图到达同一目的地时会变化」的字段，以免碰撞时反复失败；Call-ID 与 CSeq 就是合适输入。
- 互操作常见失败点：检查 Via 栈做环路检测时，解析器对其他元素 Via 内容提出抗议。实现者必须避免对「其他元素 Via 头部字段值的格式」作超出 RFC 3261 基本约束的假设——特别是，解析含未知参数名、无值参数、带引号或不带引号参数值的头部字段，不得导致实现失败。
- 在转发前删除、混淆或以其他方式修改收到的请求中 Via 的 branch 参数，会剥夺「写入该 branch 的节点」做环路检测的能力。若环路上的两个元素都这样修改 branch，环路将永远无法被检测到。

## 5 Max-Breadth（最大宽度）

### 5.1 概览

Max-Breadth 机制限制由分叉 SIP 请求引起的并发分支总数。所有可代理的请求被赋予一个正整数 Max-Breadth 值，表示「从其当前位置起，本请求通过并行分叉可以产生的最大并发分支数」。代理转发请求时，把它的 Max-Breadth 值分配给各出站请求；每个被转发的请求随之有了自己可产生的并发分支上限。随着分支完成，其所占的 Max-Breadth 份额会重新可用于后续分支。若剩余的 Max-Breadth 不足以执行期望的并行分叉，代理可以返回本文档定义的 440（Max-Breadth Exceeded）响应。

该机制与 Max-Forwards 彼此独立：Max-Forwards 限制请求可遍历的树的深度，而 Max-Breadth 限制同时活跃（即拥有运行中的事务状态机）的分支数量。正如 §3 所示，通过利用分叉，即使深度有限的树也能变得非常庞大（随深度指数增长）。

> Max-Breadth 并不阻止分叉，只限制并发并行分支的数量。特别地，Max-Breadth = 1 是把请求限制为「纯串行分叉」，而不是禁止分叉。收到 440 的客户端可以推断其请求并未到达所有可能目的地；恢复手段与收到 483（Too Many Hops）时类似——通过合适的机制影响路由决策以获得更窄的搜索，或在提交前细化请求本身以缩小搜索空间。

### 5.2 示例

```
并行分叉：UAC 发 Max-Breadth: 60 → 代理 A 分成两路，各 Max-Breadth: 30（→B、→C）
串行分叉：UAC 发 Max-Breadth: 60 → 代理 A 先以 60 转发到 B，收到错误响应后
         再以 60 转发到 C
不分叉  ：代理 A 以 60 转发到 B，B 再以 60 转发到 C（无分叉）
（MB == Max-Breadth，MF == Max-Forwards；两者协同图示见原文）
```

> 举例：若代理收到 Max-Breadth 为 4 的请求且有 8 个目标，它一开始可以并行分叉到其中 4 个（每个 Max-Breadth 为 1，Outgoing Max-Breadth 合计 4）；若其中一个事务以失败响应完成，Outgoing Max-Breadth 降到 3，代理就可以再向剩余 4 个目标中的一个转发（同样 Max-Breadth 为 1）。对出站 Max-Breadth 的限制只作用于并发分支。

### 5.3 正式机制

- 5.3.1 Max-Breadth 头部字段：取值是单个正整数，不带任何参数。
- 5.3.2 术语：对代理中每个「响应上下文」（见 [RFC3261] 第 16 章），本机制定义两个正整数值：Incoming Max-Breadth = 形成该响应上下文的那个请求的 Max-Breadth 头部字段值；Outgoing Max-Breadth = 该响应上下文中所有尚未收到最终响应的已转发请求的 Max-Breadth 头部字段值之和。
- 5.3.3 代理行为：
  - 若代理收到没有 Max-Breadth 的请求，必须添加一个，取值建议为 60。
  - 代理必须有一个允许的最大 Incoming Max-Breadth（建议 60）；若收到的请求超过该上限，代理必须把它改写为一个不应超过其允许最大值的取值。
  - 所有被代理的请求必须只含一个 Max-Breadth 头部字段值。
  - SIP 代理不得让某一响应上下文中的 Outgoing Max-Breadth 超过 Incoming Max-Breadth。
  - 若代理判定某响应上下文的 Incoming Max-Breadth 不足以执行期望的并行分叉，且该代理不愿/不能通过改为串行分叉或发送重定向来补偿，则该代理必须返回 440（Max-Breadth Exceeded）。
    > 注意这些要求意味着：收到 Max-Breadth 为 1 的请求的代理只能串行分叉，但也并非必须分叉——它可以返回 440。因此本机制不是用户代理用来强制路径上所有代理都串行分叉的工具。
  - 代理可以在活跃分支之间以任意方式分配 Max-Breadth；除「Incoming 超过代理可接受最大值」之外，代理不应使用比原始请求中更小的量；代理不得逐跳递减 Max-Breadth 或以此限制请求传播的「深度」。
  - 5.3.3.1 复用 Max-Breadth：由于已收到最终响应的转发请求不计入 Outgoing Max-Breadth，每当一个最终响应到达，该分支所占的 Max-Breadth 就变为可复用。代理应当准备好在「目标集合中仍有剩余元素」时复用这部分额度。
- 5.3.4 UAC 行为：UAC 可以在出站请求中放入 Max-Breadth，取值建议为 60。
- 5.3.5 UAS 行为：本机制不影响 UAS 行为。收到带 Max-Breadth 请求的 UAS 在处理该请求时会忽略该字段。

### 5.4 实现者提示

- 5.4.1 CANCEL 的处理：CANCEL 从不被代理，因此 Max-Breadth 在 CANCEL 中没有意义。发送 CANCEL 不影响关联 INVITE 响应上下文的 Outgoing Max-Breadth；接收 CANCEL 也不影响其 Incoming Max-Breadth。
- 5.4.2 2xx 响应时 Max-Breadth 的回收：2xx 是否释放 Max-Breadth 基本是伪命题（因为代理被禁止在这种情况下开启新分支）。但有一个注意点：代理可能对同一个转发 INVITE 收到多个 2xx；此外 [RFC2543] 实现可能在同一分支上先回 6xx 再回 2xx。在收到 INVITE 的 2xx 时从 Outgoing Max-Breadth 扣减的实现，必须小心避免对同一分支重复扣减造成的 bug。
- 5.4.3 自动机 UA（Automaton UA）：设计自动 UA（包括 B2BUA、网关、exploder，以及任何因收到 SIP 流量而以程序方式发送请求的元素）的人，应考虑是否要对出站请求施加 Max-Breadth 限制。例如，把入请求中的 Max-Breadth 值携带到由此产生的出站请求中，对 B2BUA 是合理的；对在放大攻击中可能被利用的 exploder 发出的请求集合施加 Max-Breadth 约束也是合理的。

### 5.5 并行与串行分叉

本机制的定义内在要求：代理在串行分叉时能够回收已分配的 Max-Breadth（限制只作用于并发分支，见 §5.2 末尾的例子）。

### 5.6 Max-Breadth 分配权重的选择

控制各分叉支路权重的手法有很多。被分到更多 Max-Breadth 的支路更可能更快完成（因为下游代理被迫改为串行分叉的可能性更小）。同理，若已知某支路后续不会再分叉，分配 Max-Breadth=1 并无副作用——例如当代理知道该支路使用 SIP outbound 扩展 [OUTBOUND] 时。

### 5.7 Max-Breadth 对基于分叉的放大攻击的效果

Max-Breadth 限制单个请求在任一时刻产生的活跃分支总数，而不对请求可以传播的跳数施加约束（收到 Max-Breadth=1 意味着任何分叉必须是串行的，而非禁止分叉）。由于任一时刻处理这些流量所需的状态/带宽被封顶，它限制了所有利用分叉的放大攻击的有效性。

### 5.8 Max-Breadth 头部字段的 ABNF

本规范通过新增一个 extension-header 扩展 SIP 文法，ABNF [RFC5234] 定义为：

```
Max-Breadth  =  "Max-Breadth" HCOLON 1*DIGIT
```

## 6 IANA 考虑

本规范按 [RFC3261] 规定的流程注册一个新的 SIP 头部字段与一个新的 SIP 响应：

- 6.1 头部字段（SIP Parameters 注册表的 Header Fields 子表）：Header Field Name = `Max-Breadth`；Compact Form = none；Reference = RFC 5393。
- 6.2 响应码（Response Codes 子表）：Response Code = 440；Default Reason Phrase = Max-Breadth Exceeded；Reference = RFC 5393。

## 7 安全考虑

本文档通篇都在描述并处置 RFC 3261 定义的 SIP 代理中一个可导致消息交换指数增长攻击的漏洞。

- Max-Breadth 不会减少分叉环路攻击造成的总流量，只是通过限制同时处理的并发分支数，把攻击流量摊到更长时间。攻击者可以向使用 Max-Breadth 的网络灌入多条请求，逐步把流量堆积到不合理的水平。
  > 因此部署应密切监控，并对「与某一资源相关的并发未完成事务数量逐步上升」做出反应；运营者应预期能够临时禁用被识别为参与此类攻击的任何资源。全系统范围内并发事务的快速增长可能是多资源上存在此类攻击的迹象。攻击者有可能取得极多资源的部署尤其面临风险；若逐一检测并干预每次攻击仍不足以降低负载，就可能出现过载。
- 鼓励实现者与运营者遵循正在制定的过载处理建议（见 [REQS] 与 [DESIGN]）。
- 协议网关设计者应仔细考虑该类攻击的影响。例如：若一条消息从 SIP 网络进入 PSTN、随后又回到 SIP 网络，而协议转换两侧的请求历史信息丢失，就可以构造出 Max-Forwards 与环路检测都无法防护的环路；再叠加 SIP 侧的分叉放大，就会产生本文档描述、而这里的机制连并发消息数都无法限制的攻击。这些考虑对 SIP↔SIP 网关（如 B2BUA）的设计者尤为重要：许多现存 B2BUA 实现有「尽量隐藏两侧通信细节」的压力，其实现者可能倾向于删除网络上其他节点供环路检测、Max-Forwards 或 Max-Breadth 使用的数据，并自行接管环路（或该攻击形式）的检测责任——然而，若攻击中涉及两个这样的实现，两者都将无法检测到攻击。

### 7.1 曾考虑但被否决的替代方案

- 什么都不做、靠起诉肇事者：有账户的系统固然有可供挖掘的日志，但这能否构成可信的威慑或防御并不清楚；未能识别并纠正的系统，其故障规模可能大到无法取回记录攻击布置的凭证（某场景中注册与 INVITE 事务可能发生在完全不同的时间段，INVITE 本身可能来自无辜者，甚至该场景可能是无意布置的）。此外对某些现存部署，一个「账户」的成本与可审计性不过是一个电子邮件地址，未必能找到可处罚的人；也有人不受任何法律威胁影响，而该攻击哪怕成功一次，对服务提供商都是毁灭性的。
- 给 Max-Forwards 设更小的上限：攻击效果随初始 Max-Forwards 值呈指数增长，调小该值确实能限制攻击，但代价是严重限制请求在网络中的可达范围，可能使现有架构开始失败。
- 禁止把绑定注册到任意 contact：现有的注册绑定方式是该类攻击得以成功的关键环节之一。曾讨论过把注册绑定限制为「只能绑定到执行注册的那个网络元素」（甚至极端到忽略 Contact 中提供的比特、只用注册请求中观察到的传输层特征），尤其在 SIP outbound 机制 [OUTBOUND] 的语境下。这类机制未来可能重新考虑，但目前发展尚不充分，不足以应对当前威胁。
- 弃用分叉（Deprecate forking）：完全依赖重定向、由原始端点发起新请求的系统不存在该攻击；但在当前阶段把分叉这一大型架构组件从体系中移除，被认为过于极端，故被否决。
- 不回收 Max-Breadth 额度（Don't reclaim breadth）：曾考虑 Max-Breadth 机制的另一种设计，即不允许复用已完成分支释放的额度（见 §5.3.3.1）。在该设计下，一条被引入的请求最多使网络中产生「初始 Max-Breadth 值」个事务，能把本文所述各类放大漏洞限制在常数倍；但它会显著改变请求的潜在可达范围，且普遍认为会破坏既有部署，因此被否决。

> 译注：本规范带来三项落地变更，任何做分叉的代理都必须实现前两项：①把 RFC 3261 §16.6 第 8 步与 §16.3 第 4 步整体替换为本规范的 branch 双段算法——第二段必须覆盖「位置服务用到的全部输入（至少含收到的 Request-URI 与所用 Route）」且必须与请求方法无关（否则 CANCEL/ACK 关联会断裂）；②分叉到多个目的地时必须做环路检测（必须保证不环路，应当使用本文算法），检测到环路回 482；③可选但强烈建议支持 `Max-Breadth`（缺省注入 60，超上限时改写，Outgoing ≤ Incoming，不足时回 440 Max-Breadth Exceeded），并让 2xx/失败响应完成时回收额度。跨 PSTN/B2BUA 的网关尤其要保留 branch/Max-Breadth 信息，否则环路检测失效。

---

# 第七篇 RFC 5621 — SIP 中的消息体处理

> Message Body Handling in the Session Initiation Protocol (SIP)
> 作者：G. Camarillo（Ericsson） ｜ 类别：Standards Track ｜ 发布：2009 年 9 月 ｜ Updates: RFC 3204、RFC 3261、RFC 3459
> 官方链接：<https://www.rfc-editor.org/info/rfc5621/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc5621.txt>

## 摘要

本文档规定 SIP 中如何处理消息体，并规定 SIP 用户代理对消息体中 MIME 的支持。

## 1 引言

SIP 中的消息体处理最初由 [RFC3261] 规定，而它在若干方面依赖更早的规范（例如 MIME）。本文档包含「SIP 如何处理消息体」的背景材料，以及针对此前未规定、或规定需要补全之处的规范性内容——含背景材料的章节已在标题中明确标出。规范性章节的内容基于 [RFC3261] 写成之后获得的经验。

> 实现者除了本文档规定的内容之外，仍必须实现 [RFC3261]（及其引用）所规定的内容。

## 2 术语

规范性关键词按 [RFC2119] 解释。缩写：UA（用户代理）、UAC（用户代理客户端）、UAS（用户代理服务器）、URL（统一资源定位符）。

## 3 消息体编码

### 3.1 消息体编码背景

SIP [RFC3261] 消息由起始行（请求中的请求行、响应中的状态行）、一组头部字段和可选的消息体组成。消息体由 Content-Disposition、Content-Encoding、Content-Type 等头部字段描述。消息体可分为若干体部分（body part），multipart 消息体用 MIME [RFC2045] 格式编码。SIP 使用 S/MIME [RFC3851] 保护消息体；按 [RFC3261]，无法解密某个消息体或体部分的 UAS 可以使用 493（Undecipherable）响应报告该错误。

携带单个体的消息（图 1，节选）：

```
INVITE sip:conf-fact@example.com SIP/2.0
Content-Type: application/sdp
Content-Length: 192

v=0
o=alice 2890844526 2890842807 IN IP4 atlanta.example.com
s=-
c=IN IP4 192.0.2.1
t=0 0
m=audio 20000 RTP/AVP 0
a=rtpmap:0 PCMU/8000
m=video 20002 RTP/AVP 31
a=rtpmap:31 H261/90000
```

携带两个体部分的 `multipart/mixed` 消息（图 2，节选）：

```
INVITE sip:conf-fact@example.com SIP/2.0
Content-Type: multipart/mixed;boundary="boundary1"
Content-Length: 619

--boundary1
Content-Type: application/sdp
(… SDP 内容 …)

--boundary1
Content-Type: application/resource-lists+xml
Content-Disposition: recipient-list

<?xml version="1.0" encoding="UTF-8"?>
<resource-lists xmlns="urn:ietf:params:xml:ns:resource-lists">
  <list>
    <entry uri="sip:bill@example.com"/>
    <entry uri="sip:randy@example.net"/>
    <entry uri="sip:joe@example.org"/>
  </list>
</resource-lists>
--boundary1--
```

### 3.2 UA 编码二进制消息体的行为

SIP 消息可以携带二进制消息体（例如传统信令对象 [RFC3204]）。SIP 代理服务器是 8 位安全的（能处理二进制体），因此没有必要使用 base64 之类的编码来传输 SIP 中的二进制体。

> UAs 应当对 SIP 中的所有载荷（包括二进制载荷）使用 binary 传输编码 [RFC4289]。 唯一可以使用其他编码的情形，是在「只能处理另一种编码（例如 base64）」的应用之间传递应用数据。

## 4 multipart 消息体

### 4.1 背景

[RFC3261] 并未强制要求支持 MIME 格式的 `multipart` 消息体 [RFC2046]，但自其写成之后，许多 SIP 扩展都依赖 multipart。`multipart/mixed` 是构建 SIP 扩展的有用工具（例如在 INVITE 中携带位置信息：一个体会话描述、另一个体位置对象；已存在的例子见 [RFC3204] 用 mixed 同时发送会话描述与传统信令对象）。`multipart/alternative` [RFC2046] 也很有用：其中每个体部分承载同一信息的另一种版本——例如从 SDP 迁移到新会话描述协议可以用 alternative 实现（一个体是 SDP，另一个体是新格式；旧接收方用 SDP，新接收方用新格式）。嵌套 MIME 体是组合扩展的又一工具：同时支持新会话描述格式且需要携带位置对象的 UA，可以发一个 `multipart/mixed`（一个体是位置对象，另一个体是 `multipart/alternative`，后者再含 SDP 与新格式两份会话描述）。

### 4.2 强制支持 multipart

为使所有基于 MIME 的扩展能工作，接收方必须能够解码 multipart 体。

- SIP UA 必须支持解析 `multipart` MIME 体，包括嵌套的体部分。此外 UAs 必须支持 `multipart/mixed` 与 `multipart/alternative` 两种 MIME 类型。对其他 MIME 类型（如 `multipart/related`）的支持是可选的。
  > 未知的 `multipart` 子类型默认按 `multipart/mixed` 处理。SIP 扩展也可以在响应中携带 multipart 体——这就是为什么 UAC 与 UAS 都需要支持 multipart。
- 旧的、不支持 multipart 的 SIP UA 在请求中收到 multipart 体时会生成 415（Unsupported Media Type）响应；发送 multipart 的 UAC 与先于本规范的旧 UA 通信时可能收到该错误。
  > 现网观察到，一批不支持 multipart 的旧 UA 收到 multipart 体时只是静默忽略、不返回任何错误。无法报告这类错误的 SIP UA 过去曾造成严重的互操作问题。

### 4.3 UA 生成 multipart 消息体的行为

- UA 应当避免不必要的体部分嵌套（那只会无谓地加重接收方的处理）。不过 [RFC2046] 指出「只有一个体部分的 multipart」在某些情形（如发送非文本媒体类型）是有用的。
- 无论如何，UAs 不应把一个 `multipart/mixed` 嵌套进另一个 `multipart/mixed`，除非确有需要引用被嵌套的那个（即用其 Content-ID）；也不应把一个 `multipart/alternative` 嵌套进另一个 `multipart/alternative`。
  > 收到不必要嵌套体部分的 UA，会当作未嵌套来处理。

## 5 `multipart/mixed` 消息体

本节不额外规定生成与处理 `multipart/mixed` 的行为，仅为完整性列出。

## 6 `multipart/alternative` 消息体

### 6.1 背景

其中每个体部分承载同一信息的另一种版本，体部分按「最后一个是最丰富的表示」排序；接收方选择它所理解的最后一个体部分。

> 注意：在某一给定格式（内容类型）的体内部，可能还有可选元素可向支持的接收方提供更丰富的信息（例如 SDP [RFC4566] 中的 `a=` 行）。这类可选元素是体部分内部的，在 MIME 层不可见——只要接收方理解某体部分的内容类型，该体部分即被视为「可理解」，无论其可选元素是否被理解。
> 另需注意：alternative 的每一部分表示同一数据，但任意两部分之间的映射未必无损（例如 `text/html` 转 `text/plain` 会丢信息）。[RFC2046] 建议：当两部分的信息内容并不完全相同时，各部分应使用不同的 Content-ID 值。

### 6.2 UA 生成 `multipart/alternative` 的行为

- §8.2 要求 `multipart/alternative` 中所有顶层体部分具有相同的 disposition type。
- `session` 与 `early-session` [RFC3959] disposition type 要求 alternative 体中所有体部分的内容类型互不相同。因此对 `session` 与 `early-session`，UAs 不得在同一个 `multipart/alternative` 中放入多于一个相同内容类型的体部分。

### 6.3 UA 处理 `multipart/alternative` 的行为

本节不额外规定处理行为，仅为完整性列出。

## 7 `multipart/related` 消息体

### 7.1 背景

MIME 中的复合对象（compound object）用 `multipart/related` [RFC2387] 表示，其内所有体部分同属一个复合对象并作为一个整体处理。其中需要最先处理的体部分称为 root（根）体部分，由 Content-Type 头部字段参数 `start`（一个指向根体部分的 Content-ID URL）标识；若没有 start 参数，则默认第一个体部分是根。典型例子是含图片的网页：html 体是根，其余是图片。使用 `multipart/related` 的 SIP 扩展例子见 [RFC4662]。

### 7.2 UA 生成 `multipart/related` 的行为

本节不额外规定，仅为完整性列出。

### 7.3 UA 处理 `multipart/related` 的行为

按 [RFC2387]，处理 `multipart/related` 的 UA 把该体作为复合对象处理，忽略其内部各体部分的 disposition type——这在 `multipart/related` 最初被规定的语境中是合理的（网页例子中图片的隐含 disposition 是 `inline`）。但在 SIP 中，`multipart/related` 内部各体部分的 disposition type 起着重要作用，因此处理该体的 UA 必须考虑它们：使用相同 disposition type 的不同 SIP 扩展，可以靠内部各体部分的 disposition type 加以区分。

> 因此，SIP UA 在处理具有某一 disposition type 的 `multipart/related` 体时，必须按使用该 `multipart/related` disposition type 的那个 SIP 扩展的规定，处理其内部各体部分的 disposition type。
> 注意：不理解 `multipart/related` 的 UA 会把它当作 `multipart/mixed` 处理，从而无法把某个体作为复合对象处理，而是按每个体部分各自的 disposition type、把它们当作互不独立的体来处理。

## 8 disposition type

### 8.1 SIP 中内容与 disposition type 的背景

Content-Disposition 由 [RFC2183] 定义、由 [RFC3261] 扩展，描述如何处理消息体或某个体部分（SIP 中的例子如 `session`、`render`）。[RFC3204] 与 [RFC3459] 为其定义 `handling` 参数：UAS 收到其内容类型或 disposition type 不被理解的体时如何反应——`optional` 则忽略该体，`required` 则返回 415；默认值为 `required`。示例：`Content-Disposition: signal; handling=optional`

[RFC3204] 指出两种「UAS 必须以带 required handling 的体部分为由拒绝请求」的情形：①体部分的 content type 未知；②体部分的 disposition type 未知。若 UAS 不理解某体部分的内容类型，它可以在 415 中加 `Accept` 列出自己理解的内容类型。然而不存在任何机制，让「不理解某体部分的 disposition type」的 UAS 告知 UAC「哪个 disposition type 不被理解」或「本 UAS 理解哪些 disposition type」。

之所以没有该机制，是因为 disposition type 通常是在某个上下文内被支持的——出了该上下文，UA 无须支持它。例如某 UA 可以在 INVITE/UPDATE 及其响应中支持 `session`，但不在 MESSAGE 中支持；又可以在 MESSAGE 中对 `text/plain`、`text/html` 支持 `render`，在 INVITE/UPDATE 及其响应中对 `application/sdp` 支持 `session`，却不必须在 MESSAGE 中对 `application/sdp` 支持 `render`——即便在不同上下文中它分别支持 `render`、`application/sdp` 与 MESSAGE 方法。

> 一个上下文通常（但不必然）由「方法 + disposition type + 内容类型」三者共同定义，对特定上下文的支持一般在某个扩展内定义（例如 SIP 即时消息扩展 [RFC3428] 就强制要求支持 MESSAGE 方法、`render` disposition type 与 `text/plain` 内容类型）。
> 实际上内容类型同样是在上下文内支持的，因此仅在 415 中使用 `Accept` 并不足以描述「某内容类型在哪些上下文中被支持」。

因此，对某上下文中某 disposition type 的支持，通常通过在 Supported 或 Require 中使用某个方法或 option-tag 来表明；当某上下文中的 disposition type 支持被强制时，同时也强制要求支持一个默认内容类型（例如在 INVITE 中支持 `session` 的 UA 必须支持 `application/sdp`）。

### 8.2 UA 设置 `handling` 参数的行为

判断单个体部分需要什么 handling 通常很容易，但为 `multipart` 体设置 `handling` 需要额外考虑。

`multipart/mixed`：

- 若把 mixed 体作为一个整体的处理对其所属体部分或消息的处理是必需的，UA 必须把该 mixed 体的 `handling` 设为 `required`；否则必须设为 `optional`。
- mixed 体内各顶层体部分的 `handling` 独立于 mixed 体自身的 `handling`：某顶层体部分的处理若必需，必须设为 `required`，否则必须设为 `optional`。
  > 由上述规则可知：handling 为 optional 的 mixed 体，内部可以包含 handling 为 required 的体部分——此时接收方「当且仅当」决定处理这个 optional mixed 体时才需要处理其中的 required 体部分。
  > 同理：handling 为 required 的 mixed 体，也可以只包含 handling 为 optional 的体部分——此时接收方必须整体处理该体，但在处理时可以根据本地政策不处理其中任何体部分。
- `handling` 是 Content-Disposition 的参数，因此要设置它就必须给 mixed 体一个 disposition type。按 [RFC3261]，`application/sdp` 的默认 disposition type 是 `session`，其他体是 `render`。UAs 应当为 `multipart/mixed` 体指派 `render` 这一 disposition type。
  > 注意：mixed 体的默认 disposition type 是 `render` 并不意味着它会被渲染给用户——内部各体部分如何处理取决于各体部分自己的 disposition type，mixed 体整体的实际 disposition type 无关紧要。选 `render` 只是因为它正是 SIP 中的默认 disposition type。

`multipart/alternative`：

- 若把 alternative 体作为整体的处理对其所属体或消息是必需的，UA 必须将其 `handling` 设为 `required`，否则必须设为 `optional`。
- UA 应当把 alternative 内所有顶层体部分的 `handling` 也设为 `optional`。
  > 接收方依据 alternative 体自身的 handling 处理各体部分，并忽略各体部分的 handling 参数——正因它们的取值无关紧要，这条才定为 SHOULD 而非 MUST。
- UA 必须对 `multipart/alternative` 体及其所有顶层体部分使用同一个 disposition type。

`multipart/related`：

- 若把 related 体作为整体的处理是必需的，UA 必须将其 `handling` 设为 `required`，否则设为 `optional`；其内各顶层体部分的 `handling` 独立设置（必需则 required，否则 optional）。
- 若 related 体内至少有一个顶层体部分的 `handling` 为 `required`，则 UA 应当把根（root）体部分的 `handling` 设为 `required`。

### 8.3 UA 处理 `multipart/alternative` 的行为

`multipart/alternative` 体的接收方必须依据该体自身的 handling 参数来处理该体，并应当忽略其内部各体部分的 handling 参数。

### 8.4 UAS 报告不支持的消息体的行为

- 若 UAS 在给定上下文中不支持某 handling 为 required 的体部分的内容类型或 disposition type，从而无法处理该请求，则 UAS 应当返回 415（Unsupported Media Type）——即便它在其他上下文中支持该内容类型、该 disposition 类型或两者都支持。
  > 因此可能出现：UAS 返回的 415 中的 `Accept` 包含了请求中使用的所有内容类型（因为问题出在 disposition type 或上下文上）。
- 若 UAS 收到这样一个请求：某体部分的 disposition type 与 SIP 消息其他部分所要求处理方式不兼容（例如一个 `Refer-To` 头部字段中的 Content-ID URL 指向一个 disposition type 为 `session` 的体部分），UAS 应当返回 415。

## 9 消息体处理

### 9.1 引用消息体部分的背景

Content-ID URL [RFC2392] 可以创建对体部分的引用，它可以出现在头部字段中，也可以出现在某个体部分内部（例如 SDP 属性中），指向某个特定体部分。处理该体部分的方式，由该 Content-ID URL 所在的字段决定。例如：引用多个资源的 SIP 扩展 [RFC5368] 把 Content-ID URL 放在 `Refer-To` 中，指向承载 URI 列表的体部分；SDP 的文件传输扩展 [RFC5547] 把 Content-ID URL 放在 `file-icon` SDP 属性中，指向承载（通常较小的）图片的体部分。

### 9.2 UA 生成对消息体的引用的行为

> UAs 必须只在其生成的 SIP 消息中使用前向引用（forward reference）。即 SIP 消息中的某个元素只有在某体部分出现在该元素之后时才能引用它。因此，某体部分只能被出现在它之前的另一个体部分、或被某个头部字段引用。只允许前向引用，可使接收方在解析过程中即可处理体部分，而无需先解析消息的其余部分。
> 曾经考虑过只允许「属于同一个 `multipart/related` [RFC2387] 包装器」的体部分之间互相引用，但最终认为这一额外约束没有必要。

### 9.3 UA 处理消息体的行为

- 要处理某消息体或体部分，UA 需要知道是否有 SIP 头部字段或别的体部分引用了它（例如指向它的 Content-ID URL）。
- 若该体部分完全没有被引用（没有任何头部字段或其他体部分含指向它的 Content-ID URL），UA 按其 disposition type 及收到它的上下文来处理该体部分。
- 若消息中含有一个引用，UA 依该引用处理该体部分。若消息中含有多个引用（例如两个头部字段的 Content-ID URL 都指向该体部分），UA 处理该体部分的次数等于引用的次数。
  > 按 [RFC3204] 的规则，若 UA 不理解某 handling 为 optional 的体部分，它会忽略之。另外 SIP 的内容间接机制 [RFC4483] 允许 UA 指向外部体，因此收到使用内容间接的 SIP 消息的 UA，可能需要先取回（例如用 HTTP [RFC2616]）某个体部分才能处理它。

### 9.4 `by-reference` disposition type

按 §9.3 的规则，若消息中存在对某体部分的引用，UA 就依该引用处理它——由于引用本身提供了处理该体部分所需的上下文，该体部分的 disposition type 变得无关紧要。然而，漏看了某引用的 UA（例如该引用位于一个它不支持的头部字段中）会试图仅按该体部分的 disposition type 处理它。为防止这一点，本文档为 Content-Disposition 定义新的 disposition type：`by-reference`。

- disposition type 为 `by-reference` 的体部分，必须按「与该体部分位于同一条 SIP 消息中的引用」来处理（由于 SIP 只允许前向引用，该引用一定出现在消息中该体部分之前）。
- 若 `by-reference` 体部分的接收方找不到任何指向该体部分的引用（例如引用位于接收方不支持、因而未处理的头部字段中），则该接收方不得处理该体部分。因此若该体部分的处理原本是 required，UA 就需要报告错误。
  > 早于本规范的扩展会使用「disposition type 并非 `by-reference`」的体部分引用；它们通过 option-tag 确保接收方理解整个扩展，从而不会漏掉引用、也不会仅按 disposition type 去处理该体部分。

## 10 给 SIP 扩展作者指南

- 本规范强制要求支持 `multipart/mixed` 与 `multipart/alternative`。目前没有使用其他 `multipart` 子类型（如 `parallel`、`digest` [RFC2046]）的 SIP 扩展；若将来定义，作者必须确保（例如通过 option-tag 或其他手段）接收这些子类型的实体能够处理它们——如前所述，未知的 multipart 子类型会被当作 `multipart/mixed` 处理。
- 使用 `multipart/related` 的扩展作者，必须显式处理其内部各体部分的 disposition type 的处理方式；并应记住：不理解 `multipart/related` 的 UA 会把它当作 `multipart/mixed`。若这种处理对某扩展不可接受，作者必须确保（例如用 option-tag）接收方能够正确处理。
- SIP 扩展也可以在响应中携带 multipart 体，因此响应可能极其复杂，而收到响应的 UAC 可能无法正确处理。由于 UAC 收到响应后无法向生成该响应的 UAS 报告错误（错误响应只能针对请求生成），扩展作者必须确保请求能清晰地表明 UAC 的能力（例如通过 option-tag 或其他手段），以便 UAS 决定在响应中放什么。

## 11 安全考虑

本文档规定 SIP 实体如何处理消息体。[RFC3261] 讨论了 SIP 消息体中编码了哪类信息以及 SIP 实体如何保护这些信息。除 SIP 可提供的逐跳安全之外，SIP 还能端到端地保护信息：可用 S/MIME [RFC3851] 对 SIP 消息体做端到端加密与完整性保护，做法见 [RFC3261]。

## 12 IANA 考虑（两项动作，IANA 均已完成）

- 12.1 注册 `by-reference` disposition type（Mail Content Disposition Values 注册表）：
  > `by-reference` — The body needs to be handled according to a reference to the body that is located in the same SIP message as the body.（该体须依「与该体位于同一条 SIP 消息中的引用」来处理。）
- 12.2 更新 `handling` 参数的注册：在 Content-Disposition 的 `handling` 参数条目中，追加对本规范、[RFC3204] 与 [RFC3459] 的引用。

> 译注：本规范补齐了 RFC 3261 未说清的三块：①必须支持解析嵌套 multipart，并强制支持 mixed 与 alternative（老 UA 回 415，静默忽略是错误行为）；②`session`/`early-session` 的 `multipart/alternative` 内不得出现重复内容类型，且 alternative 及其所有顶层体部分必须用同一 disposition type；③SIP 中的体一律应用 `binary` 传输编码而非 base64。新增的 `by-reference` disposition type 是内容间接类扩展的重要防线——找不到引用就必须不处理该体，避免「按错误的 disposition 渲染敏感内容」。

---

# 第八篇 RFC 5626 — SIP 中客户端发起连接的管理（SIP-outbound）

> Managing Client-Initiated Connections in the Session Initiation Protocol (SIP)
> 编辑：C. Jennings（Cisco）、R. Mahy（Unaffiliated）、F. Audet（Skype Labs） ｜ 类别：Standards Track ｜ 发布：2009 年 10 月 ｜ Updates: RFC 3261、RFC 3327
> 官方链接：<https://www.rfc-editor.org/info/rfc5626/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc5626.txt>

## 摘要

SIP 允许代理服务器主动发起 TCP 连接、或向用户代理发送异步 UDP 数据报来投递请求。然而在众多真实部署中，许多现实因素——例如防火墙与网络地址转换器（NAT）的存在、或使用带服务器证书的 TLS——使服务器无法以这种方式连接到 UA。本规范定义 UA、注册器与代理服务器的行为，使请求可以经由「由 UA 建立的既有连接」被投递；同时定义保持 NAT 绑定所需的保活（keep-alive）行为，并规定 UA 到其注册器的多条连接的用法。

## 1 引言（Introduction）

本规范解决的问题是：让 SIP 在 NAT/防火墙普遍存在的现实网络中可用，同时保持服务器向 UA 发起请求（如来电 INVITE）的能力。

## 2 约定与术语（Conventions and Terminology）

关键词按 RFC 2119 解释。本节定义下列术语：

| 术语 | 含义 |
|------|------|
| connection / datagram flow（连接 / 数据报流） | 一对传输端点（源/目的 IP、端口、传输协议）之间的数据报路径；文中统称 flow |
| reg-id | 一个正整数 Contact 头部字段参数，用于区分同一 UA 实例经由不同 flow 发出的注册 |
| instance-id | 出现在 `+sip.instance` Contact 参数中的 `sip.instance` 媒体特性标签的取值，是一个唯一标识该 UA 实例的 URN，即使 UA 重启或断电也保持不变 |
| `ob` 参数 | 一个 SIP URI 参数，含义随上下文而变：在 Path 值中由第一台边缘代理用来表明「该 URI 中加入了一个 flow token」；在 Contact 或 Route 值中表示「UA 希望同一对话中的后续请求经由同一条 flow 路由」 |
| outbound-proxy-set（出口代理集） | 表示 UA 将尝试与其维持直接 flow 的各出口代理（通常是边缘代理）的一组 SIP URI。集合内各 URI 之间并无差别，主/次也不意味着优先级 |

## 3 总览（本节全部为非规范性）

### 3.1 机制摘要

- 每个 UA 有一个唯一的 instance-id，跨重启/断电保持不变；
- 同一 AOR 可以在不同 flow 上注册多次以获得高可靠性；每次注册都带上 UA 的 instance-id 和一个每条 flow 各不相同的 reg-id。注册器用 instance-id 识别「两次注册其实属于同一个 UA」，用 reg-id 识别「UA 是在新建 flow，还是在刷新/替换一个旧的（例如重启或网络故障之后）」；
- 代理要把消息路由到某 UA 时，可以使用「注册成功」的任意一条 flow；某条 flow 上投递失败，可以改在另一条 flow 上重试。代理通过比较 instance-id 判断哪些 flow 通向同一个 UA，通过 reg-id 判断某条 flow 是否取代了先前弃用的那条；
- 发送建立对话的请求时，UA 还可以请求其第一台边缘代理「把该对话中的后续请求路由到同一条 flow」——无论 UA 是否已注册都可以这样做；
- UA 用简单的周期性消息作为保活机制维持到代理/注册器的 flow：对 TCP 等面向连接的传输用 CRLF，对非面向连接的传输用 STUN 的 SIP 专用 profile [RFC5389]。

§3.2–§3.4 分别图示「单一注册器 + 单个 UA」「UA 到服务器的多条连接」「边缘代理」三种拓扑。

## 4 用户代理程序

### 4.1 创建 Instance ID

- 每个 UA 必须有一个唯一标识该设备的实例标识符 URN [RFC2141]。使用 URN 可提供持久且唯一的 UA 实例名，也便于保证在 AOR 内的唯一性。该 URN 必须跨设备断电周期保持持久；instance ID 不得因设备换网络而改变。
- UA 应当创建一个 UUID URN [RFC4122] 作为其 instance-id（UUID 允许去中心化地基于时间、唯一名称如 MAC 地址、或随机数生成）。
  > 软电话可在首次安装时生成一个 UUID 并存入持久存储；硬电话（只会有一个 SIP UA）可以把 MAC 地址纳入 UUID，并且可在任意时刻生成——因为可以保证该物理设备上不会同时生成另一个 UUID，于是时间分量的值可以任意选取为「早于设备出厂时间」的任何时刻（只要设备知道该时刻没有别的 UUID 在本设备上生成过，取 0 也完全合法）。
- 若使用 UUID 之外的 URN 方案，UA 必须只使用「有 IETF 流的 RFC 明确规定了该 URN 如何构造、以及如何在 `+sip.instance` Contact 参数中用于 outbound 行为」的 URN。
- 为在请求与响应中携带 instance-id，UA 把 `sip.instance` 媒体特性标签作为 UA 特征 [RFC3840]，编码为 Contact 头部字段中的 `+sip.instance` 参数。UA 可能在匿名请求或其他隐私要求下省略该标签。
  > [RFC3840] 定义了被叫能力参数的相等规则，按该规范 `sip.instance` 标签用大小写敏感的字符串比较，因此 URN 放进 `+sip.instance` 的带引号值时会被尖括号 `< >` 包裹。但本规范使用 instance ID 时是把它从 `sip.instance` 标签值中「取出」，随后按该 URN 方案自身的相等规则比较；若比较方不理解该 URN 方案，则退回 [RFC2141] 的词法相等规则（词法相等可能把实际相等的两个 URN 判为不等）。因此同一个 UA 实例在其每次注册中必须提供词法一致的 URN。

### 4.2 注册

#### 4.2.1 初始注册

- 在配置阶段，UA 取得一个或多个代表默认 outbound-proxy-set 的 SIP URI（如何配置超出本规范范围，未来规范可定义用 DNS 发现该集合等机制）。但 UA 必须支持至少含两个出口代理 URI 的集合，并应当支持最多四个。
- 对集合中的每个出口代理 URI，UAC 应当以该 URI 作为默认出口代理发送 REGISTER（也可出于省电等原因限制建立的 flow 数量）。若集合中有多于一个 URI，UAC 必须至少向其中两个默认出口代理发送 REGISTER。支持本规范的 UA 必须在 REGISTER 的 Supported 中包含 `outbound` option tag。每个这样的 REGISTER 都使用唯一的 Call-ID。（构造 route set 超出本文范围，但通常结果是：REGISTER 的最顶端 Route 含指向该出口代理 URI 的 loose route。）
- 除 §4.2.3 所述之外，REGISTER 必须含 §4.1 规定的 instance-id 媒体特性标签。
- 符合本规范的 UAC 必须在 Contact 中包含一个 `reg-id` 参数，它与其他「使用相同 `+sip.instance` 与相同 AOR」的注册所用的 reg-id 互不相同——每一个这样的注册都会从 UA 到代理建立一条新 flow。reg-id 的取值序列不必连续，但必须在每次 UA 实例断电重启后使用完全相同的 reg-id 序列，使其与先前用过的 reg-id 相碰撞，以便注册器能够替换掉旧的注册。
  > UAC 可以视情况通过「带或不带 `reg-id` Contact 参数」来决定是否请求 outbound 行为。例如出口代理集含两个不同域的 EP1、EP2：若经 EP1 的 outbound 注册成功，UA 在向 EP2 注册时可以在 Require 中带上 `outbound` 以保持一致性；反之若 EP1 的注册不支持 outbound，UA 可能干脆不向 EP2 注册。
- UAC 必须支持 Path 头部 [RFC3327] 机制，并通过在 REGISTER 的 Supported 中包含 `path` option tag 表明支持。除「可选地检查响应中的 Path 向量」之外，这就是支持 Path 对 UAC 的全部要求。
- UAC 检查成功注册响应中 Require 是否含 `outbound` option tag：存在即表明注册器符合本规范，且需要参与的任何边缘代理也符合。若注册器不支持 outbound，UA 可能注册了一个无法路由的 contact——清除不合适的 Contact 是 UA 的责任。
- 若 outbound 注册成功（由 Require 中的 `outbound` 判定），UA 按 §4.4 开始发送保活。
  > UA 需要按 [RFC3261]、[RFC3263] 处理注册收到的 503：特别是收到带 Retry-After 的 503 时，UA 应等待指示时长后重试；Retry-After 为 0 是合法值，表示立即重试。重试时务必重新做 DNS 解析，以便可以选择与上次不同的主机。
- 若注册 UA 收到 439（First Hop Lacks Outbound Support），它可以改用不带 outbound 机制的方式重试注册（受客户端本地政策约束）；若有一个或多个替代出口代理可用，也可以改经那些代理重试（见 §11.6）。

#### 4.2.2 后续 REGISTER 请求

刷新绑定与删除绑定的注册，使用「当初添加该绑定的那次初始注册」相同的 instance-id 与 reg-id 值。仅刷新既有绑定的注册，必须经与原注册相同的 flow 发送。

若重注册被一个可恢复的错误响应拒绝（例如带 Retry-After 的 503），则 UAC 不应拆除对应的 flow（当该 flow 使用 TCP 等面向连接的传输时）。只要「ping」能得到「pong」，该 flow 应当保持活动，直到收到不可恢复的错误响应为止——以避免不必要的关闭与重开连接。

#### 4.2.3 第三方注册

- 在初始注册或重注册中，若执行注册的 UA 与目标 Contact 所指的不是同一个 UA 实例，则不得在 Contact 中包含 `reg-id` 参数（这种做法偶尔用于在注册器中安装前转策略）。
- **UAC 也必须在「注销所有 Contact」的请求（即 Contact 值为单个 `*`）中，不包含 instance-id 特性标签或 `reg-id` Contact 参数。**

### 4.3 发送 non-REGISTER 请求

UAC 发请求前先按常规程序选择下一跳 URI（计算 route set 的手法多样，超出本文范围）。支持本规范的 UA 应当在建立对话的请求中考虑用 `ob` 参数请求「同 flow 路由」（详见原文 §4.3：包括在 Contact 中带 `+sip.instance` 与 `ob`、以及如何处理经由 outbound-proxy-set 发送的 non-REGISTER）。

### 4.4 保活与检测 flow 故障

UA 需要在 flow 上发送保活以维持 NAT 绑定并检测 flow 是否仍然可用；实现必须能够在收到 keep-alive 失败时触发 §4.5 的 flow 恢复。

#### 3.5.1 / 4.4.1 CRLF 保活

面向连接的传输（TCP、TLS）上，UA 发送只有一个 CRLF 的空行作为 ping，接收方以 CRLF 回应作为 pong。UA 必须按 §4.4 的规则在超时未收到 pong 时判定 flow 失效。

#### 3.5.2 / 4.4.2 STUN 保活

非面向连接的传输（UDP）上使用 STUN [RFC5389] 的 SIP 专用 profile（RFC 5626 附带定义）：UA 发送 STUN Binding Request 作为 ping，收到 Binding Success Response 作为 pong；该响应中可含映射地址信息，让 UA 得知自身的公网地址端口。STUN 保活的服务器处理见 §8。

### 4.5 Flow 恢复

当某条用于注册的 flow（经 outbound-proxy-set 中某一 URI）失败时，UA 需要建立新 flow 取代旧 flow，并替换此前经该 flow 发出的所有注册。每个新注册的 reg-id 必须与它所取代的那次注册相同。做法大体同 §4.2 建立全新 flow，但若建立该 flow 失败，UA 需要等待一段时间再对该特定下一跳重试。

等待时长取决于「上一次建立 flow 的尝试是否成功」（本文定义：outbound 注册成功、且若使用保活则至少收到过一个后续保活响应，才算成功）。计算方式：

- 若到 outbound-proxy-set 中每个 URI 的 flow 都失败了，base-time 取较小值（默认 30 秒）；否则（至少有一条 flow 未失败）base-time 取较大值（默认 90 秒）。
- 上限等待时间 `W = min(max-time, base-time × 2^(consecutive-failures))`，其中 max-time 默认 1800 秒。
- 这三个时间值可以在 UA 上配置。
  > 例：base-time 为 30 秒、连续失败 3 次，则上限为 min(1800, 30×2³) = 240 秒。实际重试延迟（retry delay time）取「上限的 50%～100% 之间均匀随机」的值；UA 必须至少等待该 retry delay 之后才再试注册。此前失败的 503 带 Retry-After 时，可能让 UA 等得更久。
  > 边界情形：UA 启动时立即注册；若失败且其他 flow 上没有注册成功，第一次重试发生在第一次注册失败之后 30～60 秒之间。若连续失败次数使等待达到 1800 秒上限，UA 将以每次 15～30 分钟之间的随机间隔无限期继续尝试。

## 5 边缘代理程序

- 5.1 处理注册请求：边缘代理收到带 `reg-id` 的注册请求时，若它要支持 outbound，就必须在把请求转发出去之前，在自己的 URI 上加入 flow token 并以 `ob` 参数标记，然后把它加到 Path 头部字段（详见原文）。
- 5.2 生成 flow token：flow token 必须能唯标识该 flow、长度不超过 20 个字符，且由实现选择（推荐用随机数）；它使后续请求能被送回同一条 UDP/TCP flow。
- 5.3 转发 non-REGISTER 请求（5.3.1 处理入请求 / 5.3.2 处理出请求）：核心是识别 Contact/Route 中的 `ob` 与 flow token，把请求投递到对应 flow，并在出方向保持 Request-URI 与 route 的一致性。
- 5.4 边缘代理的保活处理：代理需要能识别并回应 CRLF/STUN 保活，且不得把保活当作 SIP 消息处理。

## 6 注册器程序

注册器必须：识别带 instance-id 与 reg-id 的注册、把同一 instance-id 的多条注册视为同一 UA 的多个绑定、按 reg-id 替换旧绑定、在响应中以 Require 回 `outbound` 以表明成功、并理解/保存 Path 中的 flow token；同时要在收到请求时按 Contact 的 `+sip.instance`+`reg-id` 匹配既有绑定。

## 7 权威代理程序：转发请求

当权威代理（registrar 所在域的最后代理）要把请求投递给某个注册过 outbound 的 UA 时，它必须使用 Path 中记录的 flow token 与 `ob` 信息，经 UA 建立的既有 flow 转发；若某条 flow 失败，可以在同一 instance-id 的其他 flow 上重试（见原文 §7）。（按原文 §5.3.2，若 flow token 被篡改，代理应当回 403（Forbidden）；若该 flow 已不存在，代理应当回 430（Flow Failed））。

## 8 STUN 保活处理（STUN Keep-Alive Processing）

定义服务器侧对 STUN Binding Request 的处理（回 Binding Success Response，并在需要时附带映射地址）。

保活频率（按原文 §4.4）：若使用服务器建议的保活频率，UA 应当让每次保活之间的间隔在服务器所给出时长的 80%–100% 之间随机分布；例如服务器建议 120 秒时，每次保活间隔在 95 至 120 秒之间取不同值。若注册响应中没有 Flow-Timer 头部字段，UA 可自行决定保活频率。UA 必须在一个固定（或可配置）上界与比上界小 20% 的下界之间取随机数作为间隔：在电池续航不成问题时，上界应当为 120 秒（下界 95 秒）；在需要考虑电池续航时，上界应当为 840 秒（下界 672 秒）。每次保活「ping」取的随机数都不同。无论哪种传输，UA 发送保活的间隔都不得超过 Flow-Timer 所指示的秒数。

### 8.1 与 SigComp 合用（Use with SigComp）

与 SigComp 合用时的注意事项见原文 §8.1：按编校说明压缩，要点是保活消息与压缩态的交互不得破坏 flow 的识别。

## 9 示例消息流程

第 9 节给出完整示例：9.1 订阅 configuration 包 → 9.2 注册（含 Path 与 flow token）→ 9.3 入呼叫与代理崩溃（用第二条 flow 恢复）→ 9.4 重注册 → 9.5 出呼叫。这是理解本规范各参数如何配合的最直接材料，建议工程实现时逐条对照原文 §9。

## 10 语法（Grammar）

定义 `reg-id` Contact 参数、`+sip.instance` Contact 参数、`outbound`/`path` 相关用法，以及新的 Flow-Timer 头部字段。

## 11 IANA 考虑（IANA Considerations）

本节注册项（对应原文 §11.1–11.7）：

- 11.1 `Flow-Timer` 头部字段（新增）；
- 11.2 `reg-id` Contact 头部字段参数；
- 11.3 SIP/SIPS URI 参数：注册 `ob` 参数；
- 11.4 SIP option tag：注册 `outbound`；
- 11.5 响应码 430（Flow Failed）；
- 11.6 响应码 439（First Hop Lacks Outbound Support），其语义是「第一跳出站代理不支持本规范定义的 outbound 机制」，UAC 收到后可以改用无 outbound 的方式重试注册；
- 11.7 媒体特性标签：注册 `+sip.instance`（用于标识发起请求的 UA 实例）。

## 12 安全考虑

本规范引入的机制本身不改变 SIP 的安全模型，但需注意：flow token 由边缘代理生成、用于把请求送回特定 UDP flow，不得被外传给无关方，否则可能使攻击者把请求注入到某条已建立的 flow；实例 ID 是一个持久的设备标识符，可能带来跨域的用户追踪/隐私问题，因此在匿名或隐私场景 UA 可以省略 `+sip.instance`；保活报文本身不承载认证信息，服务器不应从中推导任何信任。

## 13 传输的运营注记（Operational Notes on Transports）

讨论 TCP/TLS/UDP 三种传输下保活与连接复用的运营差异。

## 14 需求（Requirements）

把本规范所满足的原始需求列成表，每条给出 RFC 2119 强度（对应原文 §14）。

> 译注：outbound 的本质是把「UA 主动建立的流」变成可路由标识。UA 侧要做四件事：①生成持久不变的 UUID instance-id（写入 `+sip.instance`）；②每条 flow 用唯一 reg-id，且重启后复用同一 reg-id 序列；③Supported 中带 `outbound` + `path`，并向出口代理集中至少两个 URI 注册；④按传输类型做 CRLF 或 STUN 保活 + 按指数退避（30/90s base、2^n、1800s 上限、50–100% 随机抖动）做 flow 恢复。注册器/边缘代理侧必须能生成/识别 flow token、在 Require 中回 `outbound`，并在失败时返回 439。手机、软客户端与所有 NAT 后的 SIP 终端都依赖本规范。

---

# 第九篇 RFC 5630 — SIP 中 SIPS URI 方案的使用

> The Use of the SIPS URI Scheme in the Session Initiation Protocol (SIP)
> 作者：F. Audet（Skype Labs） ｜ 类别：Standards Track ｜ 发布：2009 年 10 月 ｜ Updates: RFC 3261、RFC 3608
> 官方链接：<https://www.rfc-editor.org/info/rfc5630/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc5630.txt>

## 摘要

本文档就 SIP 中 SIPS URI 方案的使用提供澄清与指南，并对 SIP 做规范性修改。

## 1 引言（Introduction）

RFC 3261 引入 SIPS URI 方案，用以表明「由该 URI 指明的资源应当安全地被联系」。但自 RFC 3261 发布以来，实现与部署经验揭示出：该方案的含义（语义）未被完全明确地规定，导致若干部署问题。本文档更新 RFC 3261，明确 SIPS 的语义并调整与之相关的规范行为。

## 2 术语（Terminology）

关键词按 RFC 2119 解释；本文另定义 TLS（Transport Layer Security）、SIPS URI（方案为 `sips` 的 URI）等术语。

## 3 背景

### 3.1 在 SIP 中使用 TLS 的模型

#### 3.1.1 服务器提供证书

SIP 中的 TLS 通常以「TLS 服务器（一般是代理或注册器）提供证书、TLS 客户端验证它」的方式部署。由于 UA（尤其在 NAT 后）通常没有证书，因此双向 TLS 认证在很多场景不可行。

#### 3.1.2 相互认证

相互认证要求两侧都有证书并互相校验。这只在「两侧都是服务器（或至少两侧都持有证书）」的环境中现实可行，例如服务器到服务器的互通环境。

#### 3.1.3 用 TLS 而非 SIPS

一种常见做法是不使用 SIPS，而只对 `sip:` URI 通过 TLS 传输（配合 DNS SRV/NAPTR 选择 TLS 传输）。这提供逐跳安全，但不携带「端到端要求 TLS」的意图信号。

#### 3.1.4 `transport=tls` URI 参数与 TLS Via 传输标签的用法

历史上曾用 `;transport=tls` 与 Via 中的 `TLS` 传输标签表达「使用 TLS」。本文（重申 RFC 3261）弃用这一做法：`transport=tls` 只描述单跳，且与「TLS 是 SIP 之上的一层」的模型冲突。正确做法是用 SIPS URI 表达意图、由 [RFC3263] 的服务器定位机制选出 TLS 传输。

> 本文档在多处强调：UAC、UAS、代理与重定向服务器都不得使用 `transport=tls` 参数。

### 3.2 逐跳安全的检测

SIP 元素可以检查自己参与的这条连接是否是 TLS，但无法检测整条路径每一跳是否都用了 TLS——这正是 SIPS 语义争议的根源之一。

### 3.3 RFC 3261 中 SIPS 语义的问题

RFC 3261 §19.1 描述 SIPS URI：

> SIPS URI 指明该资源应当被安全地联系。这特别意味着在 UAC 与拥有该 URI 的域之间要使用 TLS；此后从该域出发以安全通信到达用户，具体安全机制取决于该域的政策。

§26.2.2 就 Request-URI 重申：

> 当用作请求的 Request-URI 时，SIPS 方案意味着请求被转发的每一跳（直到请求到达对 Request-URI 域部分负责的 SIP 实体）都必须以 TLS 保护；一旦到达该域，则按本地安全与路由政策处理，很可能在最后跳向 UAS 时也使用 TLS。当由请求发起者使用时，SIPS 要求整条请求路径到目的域都如此受保护。

用「SIP 梯形」解释 `sips:b@B` 的含义（用逻辑名 A、B 代替真实域名以便说明）：

```
        ..........................         ...........................
        .              +-------+ .         . +-------+               .
        .              | Proxy |-----TLS---- | Proxy |               .
        .              |   A   | .         . |  B    |               .
        .            / +-------+ .         . +-------+ \             .
        .          TLS            .         .            \           .
        .       /                 .         .        Policy-based    .
        .   +-------+             .         .              \         .
        .   | UAC a |             .         .           +-------+    .
        .             Domain A    .         .  Domain B | UAS b |    .
        ..........................         ...........................
                     （带 last-hop 例外的 SIP 梯形）
```

按 RFC 3261，若 `a@A` 向 `sips:b@B` 发请求：a@A 与 Proxy A 之间要求 TLS；Proxy A 与 Proxy B 之间要求 TLS；而 Proxy B 与 UA b@B 之间是否用 TLS 取决于本地政策。

为什么会这样？主要因为 RFC 3261 成文早于 [RFC5626]。当时人们认识到：很多实际部署中 Proxy B 可能无法与 UA b 建立 TLS 连接——因为只有 Proxy B 有证书而 UA b 没有；而 UA b 会充当 TLS 服务器，因而无法接受入向 TLS 连接。其后果是：符合 RFC 3261 的 UAS b 虽然对入请求可能不必支持 TLS，但仍必须为出请求支持 TLS（因为那时它充当 UAC 角色）。

> 与许多人的错误理解相反：last-hop 例外不是为了让 SIPS URI 可以指向「不支持 TLS 的 UAS」而设的；它是试图允许「使用 SIPS URI 时，入向请求不必经 TLS 传输」，并且不适用于出向请求。这一理由本身有缺陷，此后 [RFC5626] 提供了更令人满意的解法（同时解决了 UA b 在 NAT/防火墙后、Proxy B 连 TCP 会话都无法建立的问题）。

再考虑在对话内使用 SIPS 的问题：若 `a@A` 用 SIPS Request-URI 向 `b@B` 发请求，则按 RFC 3261 §8.1.1.8「Contact 头部字段也必须包含 SIPS URI」。这意味着 `b@B` 在对话内发新请求（如 BYE 或 re-INVITE）时必须使用 SIPS URI。若无 Record-Route 条目，或最后一条 Record-Route 是 SIPS URI，就意味着期望 `b@B` 本来就理解 SIPS 并且必须支持 TLS；若最后一条 Record-Route 是 `sip` URI，则 b 可以不用 TLS 发请求（但仍必须能在解析消息时处理 SIPS 方案）。无论哪种情形，`b@B` 发往 B 的请求的 Request-URI 都会是 SIPS URI。

## 4 操作总览

由于 §3.3 所述的全部问题，本规范废弃转发请求到最后一跳时的 last-hop 例外（见 §5.3），从而确保所有跳（一直到远端目标）都使用 TLS。

```
        ..........................         ...........................
        .              | Proxy A |-----TLS----| Proxy B |             .
        .            / +-------+ .         . +-------+ \             .
        .          TLS            .         .             TLS         .
        .   +-------+             .         .           +-------+     .
        .   | UAC a |             .         .           | UAS b |     .
        ..........................         ...........................
                     （不带 last-hop 例外的 SIP 梯形）
```

- SIPS 方案蕴含传递性信任。当然，没有任何东西能阻止代理作弊（见 [RFC3261] §26.4.4）。SIPS 适合用来请求「安全地联系某资源」，但不适合作为「该资源确实是被安全联系到的」的证据。因此，不能因为入请求的 Request-URI（甚至 To）含 SIPS URI，就推断该请求在每一跳上确实是安全传输的。
  > 有人曾以为 SIPS 等价于 HTTPS（可以像浏览器那样给用户一个锁形图标之类的可视化安全指示）。事实并非如此，SIPS 的含义不应被过度宣传。目前不存在为 SIP 提供端到端安全指示的机制。其他机制可以给出更具体的安全程度指示，例如 SIP Identity [RFC4474] 提供了认证身份机制与域到域的完整性保护机制。
- 为什么在互联网这样开放的全球环境中 SIPS 仍然有用？因为在 Request-URI 中使用 SIPS URI 意味着「你在指示网络对每一跳都使用 TLS；如果无法拒绝该请求，你宁可让请求失败，也不愿它在没有 TLS 的情况下被投递」。而只用 TLS + `sip:` Request-URI 意味着「尽力而为」服务：请求可以在每一跳用 TLS，也可以不用。
- 为什么不用一个 Proxy-Require/Require option tag 来强制 TLS？因为那在功能上只等价于「在 Request-URI 中使用 SIPS」。而 SIPS URI 可以用于许多其他头部字段：注册中的 Contact、建立对话请求中的 Contact、Route、Record-Route、Path、From、To、Refer-To、Referred-By 等等；可以用于人类可读形式（名片、用户界面）；甚至可用于其他允许包含 SIPS URI 的协议或文档格式（如 HTML）。
- 本规范规定：SIPS 意味着「由目的 SIPS URI 指明的 SIP 资源要安全地联系，在 UAC 与远端 UAS 之间的每一跳都使用 TLS」（而不是像 RFC 3261 那样只到「对 Request-URI 目的域负责的代理」为止）。当 SIPS URI 标识的 UAS 资源「映射」到 SIP 网络之外（例如 PSTN）时会发生什么，超出本文档范围。

### 4.1 路由

- 除方案本身外完全相同的 SIP 与 SIPS URI，指的是同一资源（例如 `sip:alice@example.com` 与 `sips:alice@example.com`）。这一要求在 RFC 3261 §19.1 中已是隐含的（「任何由 SIP URI 描述的资源，只要改一下方案名，就可以被升级为 SIPS URI」）。但这不意味着 SIPS URI 一定可达（尤其当代理无法与客户端或另一台代理建立安全连接时）；也不意味着代理在转发时可以随意把 SIP URI「升级」为 SIPS URI（见 §5.3）。它的含义是：当一个资源可以用 SIP 寻址时，它也可以用 SIPS 寻址。
- 示例：某 UA 用 SIPS Contact 注册。之后若 UAC 用 SIP Request-URI 寻址，代理会按 SIP Request-URI 把请求转发给 UAS（见 §6.3、§6.4 中消息 F13 的图示）。代理的做法是：把已注册 Contact 绑定中的 SIPS 方案替换为 SIP 方案，其余 URI 保持不变，并把该新 URI 用作 Request-URI。若代理不这样做而使用 SIPS Request-URI，那么响应（如对 INVITE 的 200）就必须含 SIPS Contact，而那又会迫使另一个 UA 在任何对话中段请求（包括 ACK）中使用 SIPS Contact——若该 UA 不支持 SIPS，这是不可能的。
- 本规范强制：代理转发请求时，不得把由 SIPS Request-URI 描述的资源「降格」为 SIP URI（既不能改方案，也不能经非安全链路发送该请求）。若某请求因否则构成「降格」而必须被拒绝，应以 480（Temporarily Unavailable）拒绝（可以附带 warn-code 为 380 "SIPS Not Allowed" 的 Warning）。
同理，代理转发请求时不得把由 SIP Request-URI 描述的资源「升级」为 SIPS URI（因为那样只是「从该跳起往后」的升级，会误导 UAS）。若某请求因否则构成误导性「升级」而必须被拒绝，应以 480（Temporarily Unavailable）拒绝（可以附带 warn-code 为 381 "SIPS Required" 的 Warning）。细节见 §5.3。
- AOR 示例：`sip:bob@example.com` 与 `sips:bob@example.com` 指称 example.com 域中的同一个用户 Bob（前者是 SIP 版本，后者是 SIPS 版本）。从路由角度看，发往两者的请求被同样处理；因此 Bob 注册时用 SIP 还是 SIPS AOR 其实无关紧要。
  > 乍看之下 RFC 3261 §19.1.4 说「SIP 与 SIPS URI 永远不等价」，似乎与此矛盾。关键在于：那句话适用于比较 REGISTER 请求中 Contact 头部字段的绑定；真正决定用户能否用 SIPS 到达的，是 Contact 与 AOR 的关联关系。
- 若 Bob（AOR `bob@example.com`）用 SIPS Contact（例如 `sips:bob@bobphone.example.com`）注册，则注册器与位置服务就知道 Bob 在 `sips:bob@bobphone.example.com` 以及对应的 `sip:bob@bobphone.example.com` 都可达。发往 AOR `sips:bob@example.com` 的请求会被路由到 Request-URI `sips:bob@bobphone.example.com`；发往 AOR `sip:bob@example.com` 的请求会被路由到 Request-URI `sip:bob@bobphone.example.com`。
  > 若 Bob 希望确保每一个送到他这里的请求都经 TLS 传输，Bob 可以在注册时使用 [RFC5626]。
  > 反之，若 Bob 当初用 SIP Contact 注册，那么发往 `sips:bob@example.com` 的请求就不会被路由到 Bob——因为不存在 Bob 的 SIPS Contact，而从 SIPS 降格到 SIP 是不允许的。

## 5 规范性要求

### 5.1 用户代理通用行为

#### 5.1.1 UAC 行为

- 面对 SIPS URI，UAC 不得把它改写成 SIP URI。 例如：目录项中含 SIPS AOR 时，UAC 不应改用 SIP Request-URI 向该 AOR 发请求；用户在名片上看到 SIPS URI 时，也不能由此推断出一个 SIP URI；若 3XX 响应含 SIPS Contact，UAC 在因重定向发请求时不得把它替换为 SIP Request-URI。
- 按 RFC 3261 §8.1.1.8 的既有强制要求：请求中「若 Request-URI 或最顶端 Route 头部字段值含 SIPS URI，则 Contact 必须也含 SIPS URI」。
- 收到 416 响应，或收到带 warn-code 380 "SIPS Not Allowed" 的 480 响应时，UAC 不得按 RFC 3261 §8.1.3.5 的方式「自动把 SIPS 方案换成 SIP 方案」重试——那将是一个安全漏洞。若 UAC 确实要用 SIP URI 重试呼叫，应当取得用户确认，授权其用 SIP Request-URI 而非 SIPS Request-URI 重新发起会话。
- 当路由集非空（例如注册器返回了 [RFC3608] service route）时，由 UAC 负责在使用 SIPS Request-URI 时构造一个「全部由 SIPS URI 组成」的 Route。具体地，若路由集中包含任何 SIP URI，UAC 必须在发送请求前把这些 SIP URI 改为 SIPS URI（仅把方案由 `sip` 改为 `sips`）。这使得「用全 SIP URI 配置或发现一条 service route」同时适用于发往 SIP 与 SIPS URI 的请求。
- 当 UAC 使用 SIP Request-URI 时：若路由集非空且最顶端 Route 项是带 `lr` 参数的 SIPS URI，UAC 必须经 TLS 发送该请求（Request-URI 仍为 SIP）；若路由集非空且 Route 项是不带 `lr` 参数的 SIPS URI，UAC 必须经 TLS 发送该请求，并使用与路由集最顶端项对应的 SIPS Request-URI。
- 重申 RFC 3261 已有定义：UAs 不得使用 `transport=tls` 参数。

##### 5.1.1.1 注册

- UAC 把 Contact 注册到 SIPS 或 SIP AOR 之一。
- 若 UA 希望用 SIPS URI 被联系，它必须用 SIPS Contact 注册。此后用 SIP 或 SIPS Request-URI 寻址其 AOR 的请求都会被路由到该 UA（包括同时支持 SIP 与 SIPS 的 UA）。本规范不提供任何 SIP 机制让 UA 把自己的代理配置为「只转发使用 SIPS Request-URI 的请求」；这类偏好可以通过 web 界面等非 SIP 机制置备（SIP 机制超出本文范围）。
- 若 UA 不希望用 SIPS URI 被联系，它必须用 SIP Contact 注册。
- 由于用 SIPS Contact 注册就意味着同时把 SIPS Contact 与对应的 SIP Contact 绑定到 AOR，UA 不得在同一个 REGISTER 中同时包含同一 Contact 的 SIPS 与 SIP 两个版本；此时 UA 必须只使用 SIPS 版本。同理，UA 不应在两次独立注册中分别注册 SIP Contact 与 SIPS Contact（SIP Contact 会是多余的）。若确实这样做了，第二次注册会取代第一次（例如先用 SIP Contact 注册=不支持 SIPS，之后用 SIPS Contact 注册=现在支持 SIPS；反之亦然）。
- 若 UA 希望确保「不会有请求不经它注册时使用的那条 TLS 连接被投递」，可以使用 [RFC5626]。
- 若 REGISTER 请求中所有 Contact 都是 SIPS，UAC 必须在 From 与 To 中使用 SIPS AOR；若至少有一个 Contact 不是 SIPS（例如 sip、mailto、tel、http、https），UAC 必须在 From 与 To 中使用 SIP AOR。
- 重申：UAC 不得使用 `transport=tls` 参数。

##### 5.1.1.2 对话内的 SIPS

- 若发起对话的请求其 Request-URI 是 SIP URI，则 UAC 必须谨慎决定 Contact 中放什么（针对未使用 Record-Route 的那一跳）。若 Contact 是 SIPS URI，就表示 UAS 只接受「每一跳都走安全传输」的对话中段请求；而此时 Request-URI 是 SIP，向该 URI 发请求的 UA 很可能无法向 SIPS URI 发送请求。因此若最顶端 Route 头部字段不含 SIPS URI，UAC 必须在 Contact 中使用 SIP URI——即便该请求是在安全传输上发送的（例如按 [RFC5626] 复用了到代理的既有 TLS 连接）。
- 当对话内发生目标刷新（target refresh，例如 re-INVITE、UPDATE）时，若原始请求使用 SIPS Request-URI，UAC 必须在 Contact 中包含 SIPS URI。

##### 5.1.1.3 派生的对话与事务

会话、对话与事务可以由既有者「派生」而来（典型例子是用 REFER [RFC3515] 建立的对话）。

> 一般原则：派生的对话与事务不得（should not）在未经相关实体明确授权的情况下，造成把 SIPS 实际降格为 SIP 的结果。

例如：用 REFER 做呼叫转移时，一个既有对话被终止、另一个基于 Refer-To URI 的对话被创建。若初始对话是用 SIPS 建立的，则 UAC 不得用 SIP 建立新对话——除非收到 REFER 请求的接收方给出明确授权（例如向用户给出警告）。这类警告对「安全目录服务」之类应用很有用（提示用户请求可能被路由到不支持 SIPS 的 UA）。REFER 也可指向不会产生对话的资源，甚至不同类型的非 SIP/SIPS 资源（相关安全考虑见 [RFC3515] §5.2）。其他派生对话/事务的例子包括第三方呼叫控制 [RFC3725]、Replaces [RFC3891] 与 Join [RFC3911]——同样地，这些机制不应在没有适当授权时造成 SIPS 到 SIP 的实际降格。

##### 5.1.1.4 GRUU

当 GRUU [RFC5627] 被指派给一对 instance ID/AOR 时，SIP 与 SIPS 两个 GRUU 都会被指派。通过注册获得 GRUU 时：若 REGISTER 的 Contact 含 SIP URI，返回 GRUU 的 SIP 版本；若含 SIPS URI，返回 GRUU 的 SIPS 版本。若收到的 GRUU 方案不对（这是注册器的错误），UAC 应当把它当作正确方案处理（即使用前先把方案替换为正确的方案）。

#### 5.1.2 UAS 行为

- 面对 SIPS URI，UAS 不得把它改写成 SIP URI。
- 按 RFC 3261 §12.1.1 的强制要求：若发起对话的请求在 Request-URI 中、或在最顶端 Record-Route 值中（若有）、或在无 Record-Route 时的 Contact 中含 SIPS URI，则响应中的 Contact 必须是 SIPS URI。
- 若 UAS 不希望用 SIPS 而只想用 SIP 被联系，它必须以 480（Temporarily Unavailable）响应，且应当包含 warn-code 380 "SIPS Not Allowed" 的 Warning。（RFC 3261 §8.2.2.1 规定完全不理解 SIPS 方案的 UAS「应当以 416（Unsupported URI Scheme）拒绝」。）
- 若 UAS 不希望用 SIP 而被联系、希望改用 SIPS，它必须以 480 拒绝「Request-URI 为 SIP」的请求，且应当包含 warn-code 381 "SIPS Required" 的 Warning。
- 是否接受「寻址到自己与注册所用方案不一致的 URI」的入请求，属于 UAS 本地政策。 三种典型策略：
  - always SIPS：用 SIPS Request-URI over TLS 联系注册器、用 SIPS Contact 注册，UAS 对用 SIP 方案的请求回 480 + warn-code 381；
  - best-effort SIPS：用 SIPS Request-URI over TLS 联系注册器、用 SIPS Contact 注册，但 UAS 接受 SIP 与 SIPS 两种 Request-URI 的请求；
  - No SIPS：用 SIP Request-URI 联系注册器（用不用 TLS 皆可）、用 SIP AOR 与 SIP Contact 注册，UAS 只接受 SIP Request-URI 的请求。
- 若 UAS 需因「URI 使用不一致」拒绝请求（例如 Request-URI 是 SIPS 但 Contact 是 SIP），必须以 400（Bad Request）拒绝。
- 目标刷新（re-INVITE、UPDATE）发生在对话内时，若原始请求使用 SIPS Request-URI，UAS 必须在 Contact 中包含 SIPS URI。
- 重申：UAS 不得使用 `transport=tls` 参数。

### 5.2 注册器行为

- UAC 把 Contact 注册到 SIPS 或 SIP AOR。从路由角度，用哪一个都无关，因为它们标识同一资源。注册器必须把「除方案外完全相同的 SIP AOR 与 SIPS AOR」视为等价。
- 注册器必须只有在所有相应 URI 都是 SIPS 方案时，才接受对 SIPS Contact 的绑定；否则可能把安全资源（SIPS）误绑定到不安全资源（SIP）。这包括 Request-URI、所有 Contact 与所有 Path 头部字段，但不包括 From 与 To。若这些 URI 不是正确的 SIPS 方案，注册器必须以 400（Bad Request）拒绝该 REGISTER。
- 注册器可以返回 service route [RFC3608]，从而对「某些跳是否必须用 TLS」施加约束。例如，若注册器返回的 Path 最顶端项是 SIPS URI，就是在告诉 UAC「即使 Request-URI 是 SIP，第一跳也必须使用 TLS」。
- 若 UA 用 SIPS Contact 注册，返回 service route 的注册器：若意图是「允许该客户端在请求中同时使用 SIP 与 SIPS」，则必须返回由 SIP URI 组成的 service route；若意图是「只允许该 UA 使用 SIPS URI」，则必须返回由 SIPS URI 组成的 service route。

#### 5.2.1 GRUU

通过注册为 instance ID/AOR 对指派 GRUU [RFC5627] 时，注册器必须同时指派 SIP GRUU 与 SIPS GRUU。若 REGISTER 的 Contact 含 SIP URI，必须返回 GRUU 的 SIP 版本；若含 SIPS URI，必须返回 SIPS 版本。

### 5.3 代理行为

- 代理不得使用 RFC 3261 的 last-hop 例外——在把请求转发或重定向到最后一跳时。具体地：当代理收到 Request-URI 为 SIPS 的请求时，只能把它转发或重定向到一个 SIPS Request-URI。若目标 UAS 此前用 SIP Contact 而非 SIPS Contact 注册，代理不得把请求转发到该 Contact 指示的 URI。若代理因此需要拒绝该请求，必须以 480（Temporarily Unavailable）拒绝，且应当包含 warn-code 380 "SIPS Not Allowed" 的 Warning。
- 代理应当在能建立 TLS 连接、或可复用既有连接（例如 [RFC5626] 允许复用既有 TLS 连接）时，用 TLS 传输带 SIP URI 的请求。某些代理可能有「除 TLS 外不允许发送任何请求」的政策。
- 当代理收到 Request-URI 为 SIP 的请求时，不得把它转发到一个 SIPS Request-URI。若目标 UAS 此前用 SIPS Contact 注册且代理决定转发，则代理必须把该 SIPS 方案替换为 SIP 方案（URI 其余部分保持不变），并把结果 URI 作为转发请求的 Request-URI；代理必须使用 TLS 把请求转发给该 UAS。某些代理可能采取「若 UAS 用 SIPS Contact 注册，就完全不转发非 SIPS Request-URI 的请求」的政策。若代理因这类政策、或因无法建立 TLS 连接而选择拒绝，可以以 480 + warn-code 381 "SIPS Required" 拒绝。
- 若代理需因「URI 使用不一致」拒绝请求（例如 Request-URI 是 SIPS 而 Contact 是 SIP），应当使用 400（Bad Request）。
- 建议代理使用 [RFC5626] 定义的 outbound proxy 程序，以支持「无法为建立 TLS 连接提供证书」的 UAC（即使用服务器侧认证时的情形）。
- 代理用 SIPS Request-URI 发请求后，若收到「带 SIP Contact 的 3XX」、「416」或「带 warn-code 380 的 480」响应：代理不得在该响应上递归（recurse）；此时代理应当改为转发最佳响应，以便让 UAC 采取恰当动作。
- 代理用 SIP Request-URI 发请求后，若收到「带 SIPS Contact 的 3XX」或「带 warn-code 381 的 480」响应：代理同样不得递归，而应当转发最佳响应。
- 重申：代理不得使用 `transport=tls` 参数。

### 5.4 重定向服务器行为

用重定向服务器 + TLS 代替代理存在一些限制，必须加以考虑：由于（不像 [RFC5626] 那样）代理与 UAS 之间没有预先建立的连接，该方式只适合「允许入向连接」的场景。例如可用于「服务器到服务器、使用 TLS 相互认证、无 NAT 穿越问题」的环境；重定向服务器无法重定向到一个没有证书的实体；若服务器与 UAS 之间存在 NAT，重定向服务器可能不可用。

- 收到 SIP Request-URI 时：重定向服务器可以用 3XX 重定向到 SIP 或 SIPS Contact。若目标 UAS 此前用 SIPS Contact 注册，且处于 TLS 可用的环境，重定向服务器应当返回 SIPS Contact；若目标 UAS 此前用 SIP Contact 注册，则它在重定向时必须在 3XX 中返回 SIP Contact。
- 收到 SIPS Request-URI 时：重定向服务器可以用 3XX 重定向到 SIP 或 SIPS Contact。若目标用 SIPS Contact 注册且 TLS 可用，应当返回 SIPS Contact；若目标用 SIP Contact 注册，则它若选择重定向就必须返回 SIP Contact，否则可以以 480 + warn-code 380 "SIPS Not Allowed" 拒绝。若重定向到一个自己一无所知的 UAS（例如另一域中的 AOR），Contact 可以是任何方案。
- 若需因「URI 使用不一致」拒绝请求，应当使用 400。
- 重申：重定向服务器不得使用 `transport=tls` 参数。

## 6 呼叫流程

第 6 节给出四组完整呼叫流（含逐条报文）：6.1 Bob 注册其 Contact；6.2 Alice 呼叫 Bob 的 SIPS AOR；6.3 Alice 用 TCP 呼叫 Bob 的 SIP AOR；6.4 Alice 用 TLS 呼叫 Bob 的 SIP AOR。

> 这些流程报文数量多（其中 6.3/6.4 各达数十条消息），按合订本约定不逐条复制；需要时请直接查阅原文 §6：<https://www.rfc-editor.org/rfc/rfc5630.txt>。核心看点是 F13 那一跳——代理如何把 SIPS 注册的 Contact 改写为 SIP Request-URI 并用 TLS 转发。

## 7 进一步考虑（Further Considerations）

讨论了把 SIPS 语义延伸到 SIP 网络之外（PSTN 映射）的问题，以及未来可能需要一种能表达「端到端安全」的独立机制（SIPS 只能表达意图，不能证明事实）。

## 8 安全考虑（Security Considerations）

SIPS 提供的是「要求逐跳 TLS」的意图信号，依赖代理的诚实转发；真正的端到端保证需要 S/MIME、SIP Identity 等其他机制。本规范通过禁止降格（SIPS→SIP）与禁止误导性升级（SIP→SIPS）来防止中间设备静默削弱安全性。

## 9 IANA 考虑（IANA Considerations）

注册两个新的 warn-code：380 "SIPS Not Allowed" 与 381 "SIPS Required"（归入 §3.3 所述的 3xx 警告码分段）。

> 译注：实现要点（一句话版）：SIPS = 从 UAC 到 UAS 的每一跳都必须 TLS，包括最后一跳；任何情况下不得改方案（不降格、不升格），做不到就回 480（配 warn-code 380/381）或 400。三条最容易被违反的规则：①`transport=tls` 一律禁止；②Request-URI 是 SIPS 时 Contact 必须也是 SIPS（含对话内 re-INVITE/UPDATE 与 2xx 响应）；③代理收到 SIPS 请求而目标只有 SIP Contact 时必须不转发（last-hop 例外已废弃）。

---

# 第十篇 RFC 5922 — SIP 中的域证书

> Domain Certificates in the Session Initiation Protocol (SIP)
> 作者：V. Gurbani、S. Lawrence、A. Jeffrey（Bell Laboratories, Alcatel-Lucent） ｜ 类别：Standards Track ｜ 发布：2010 年 6 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc5922/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc5922.txt>

## 摘要

本文档描述如何为 SIP over TLS 连接构造与解释 PKIX 兼容（使用 X.509 的公钥基础设施）证书中的某些信息：具体说明如何在证书中编码 SIP 域的身份，以及如何用该身份进行 SIP 域认证。因此本文档对 SIP 实现者与证书签发者都相关。

## 1 引言

RFC 5246 [5] 定义的 TLS 在越来越多的 SIP（RFC 3261 [2]）实现中可用。要使用 TLS 的认证能力，就需要互联网 X.509 PKI 定义的证书（见 RFC 5280 [6]）。

**既有 SIP 规范对「如何用证书做*域*（而非主机）认证」规定得不够充分。** 本文档提供指南，以确保互操作性与统一约定——用于构造和解释「把持有者标识为对某域具有权威性」的证书。

> 本文的讨论针对用于 TLS 连接的 X.509 PKIX 兼容证书；不定义这类证书用于其他目的（例如 S/MIME）的用法。

## 2 术语

规范性关键词按 RFC 2119 [1] 解释。附加定义：

- SIP 域身份（SIP domain identity）：X.509 证书中包含的一个身份（例如 `sip:example.com`），它与主体绑定，标识该主体是某域的权威 SIP 服务器。

## 3 问题陈述

TLS 使用 RFC 5280 [6] 的 X.509 PKI，把一个或一组身份绑定到证书的主体。RFC 3261 对「S/MIME 如何使用 X.509 证书」给出了足够指南，但对「TLS 如何使用这类证书」基本沉默。就 TLS 证书而言，RFC 3261（§26.3.1）只说：

> 代理服务器、重定向服务器与注册器应当持有一张 subject 与其规范主机名对应的站点证书。

TLS 与 S/MIME 在 SIP 中的安全属性是不同的：用于 S/MIME 的 X.509 证书一般用于端到端认证与加密，因此它把用户身份绑定到证书，RFC 3261 也明确「用于 S/MIME 的证书中，subjectAltName 字段将包含适当身份」。而用于 TLS 的 X.509 证书则用于绑定逐跳（per-hop）域的发送/接收 SIP 消息者的身份。

RFC 3261 缺少关于「身份究竟该放在 subjectAltName 字段、还是作为 Subject 中的 Common Name (CN)」的指南，造成了歧义。按照当时的通行做法，遗留 X.509 证书被允许把身份存放在 CN 字段而非当前规定的 subjectAltName 扩展中。关于如何解释这些身份、证书中存在多个身份时该选哪一个、存在不同方案（scheme）的多个身份时该如何处理等，都缺乏进一步指南，导致在 TLS 用途下无法统一解释证书。

本文档给出：当客户端与服务器都持有合适证书时如何用证书做相互认证；把 DNS 查询串与 X.509 证书中所存身份匹配的规范性行为；由于证书可以在 subjectAltName 扩展中包含主体的多个身份，本文规定了覆盖各种主体身份表示方式的匹配规则；最后还为服务提供商如何为 SIP 服务器分派证书提供指南。

## 4 SIP 域到主机的解析

SIP 的路由由客户端对一个 URI 执行 RFC 3263 [8] 的程序完成，该 URI 称为应用唯一串（Application Unique String，AUS）（参 RFC 3263 §8）。这些程序以 SIP AUS（即 SIP URI）为输入，提取该 URI 的域部分作为查询键，向 DNS 查询，得到「一个或多个 IP 地址 + 每个地址对应的端口号与传输」的有序集合（称期望输出 Expected Output）。若传输指示使用 TLS，则向该特定 IP 地址与端口打开 TLS 连接；服务器在初始 TLS 握手中作为一部分出示 X.509 证书供客户端校验。

客户端从证书的 Subject 与任何 subjectAltName 扩展中提取标识符（见 §7.1），并把它们与从原始 SIP URI（即 AUS）中提取的域部分比较。若任一标识符匹配成功，则认为服务器已认证，后续信令即可在该 TLS 连接上进行。X.509 证书的匹配规则与客户端的规范性行为见 §7.3。

示例：某请求要路由到 `sips:alice@example.com`。该地址要求与 SIP 域 `example.com` 建立安全连接（`sips` 方案强制要求安全连接）。经一系列 DNS 操作，域名被映射到一组主机地址与传输；试图建立连接的实体从该集合中选出适用于 TLS 的地址。连接到该服务器后，服务器出示一张断言身份为 `sip:example.com` 的证书。由于 SIP AUS 的域部分与证书主体匹配，服务器被认证（管辖该比较的规范性规则见 §7.2）。

> SIPS 借用了 HTTPS 的这种服务器证书匹配模式。不过 RFC 2818 [7]（HTTP over TLS）更倾向身份以 `dNSName` 类型的 subjectAltName 扩展表示，而不是当时通行的「放在 Subject 的 CN 字段」的做法。本文同样建议把 SIP 域身份以 `uniformResourceIdentifier` 类型的 subjectAltName 扩展表示（见 §6、§7.1）。
> X.509 证书中的域名只能被正确解释为「与用于到达该主机的 URI 比较的一串八位组」，不能基于 DNS 名称层次做任何推断。例如一张对 `example.com` 有效的证书，并不意味着其所有者与 `subname.example.com` 有任何关系。

## 5 为什么需要跨域相互认证

考虑 SIP 梯形（图 1）：`alice@example.com` 通过 `Proxy-A.example.com` 邀请 `bob@example.net`（经 `Proxy-B.example.net`）进行多媒体会话。Proxy-A 用正常的 RFC 3263 解析规则，在 example.net 域中找到使用 TLS 的 Proxy-B；Proxy-A 主动与 Proxy-B 建立跨域 TLS 连接，双方各自出示证书以认证该连接。

RFC 3261 §26.3.2.2「Interdomain Requests」规定，两台代理之间建立 TLS 连接时：

> 连接的每一侧应当验证并检查对方的证书，注意证书中出现的域名，以便与 SIP 消息的头部字段比较。

但 RFC 3261 对「用 subjectAltName 还是 CN 取得域名」「存在多个标识持有者的名字时谁优先」保持沉默。

- Proxy-A 的问题很简单：它在 Proxy-B 发来的证书中寻找某个 SIP URI 身份（`sip:example.net`）或 DNS 名（`example.net`），以断言 Proxy-B 对 example.net 域的权威性。作为 TLS 客户端的规范行为见 §7.3。
- Proxy-B 的问题稍复杂：它是被动接受 TLS 请求的，因此不掌握一个可作为匹配锚点的等价 AUS。RFC 3261 §26.3.2.2 只是告诉 Proxy-B「把证书断言的域与 INVITE 请求中 From 头部字段的 domainname 部分比较」，其困难在于：From 中的 domainname 并不总是「请求实际来自的那个域」。作为 TLS 服务器（被动接受连接、且需要认证发送方域）的规范行为见 §7.4。

## 6 SIP 服务提供商如何使用证书

服务提供商可以沿用「身份只放在 Subject 字段」的既有证书来支持 SIP，但应仔细考虑把身份放在 subjectAltName 扩展的这些优势：

- subjectAltName 可以容纳多个取值，因此同一张证书可以标识多台服务器或多个 SIP 域；
- Subject 字段没有规定的固定语法，各签发机构填写方式不一，迫使接收方用启发式方法提取身份，从而增加误解的机会。

因此强烈鼓励服务提供商获取「身份放在 subjectAltName 扩展字段」的证书。

> 为权威服务器分派证书时，SIP 服务提供商必须确保用于到达该服务器的 SIP 域出现在证书的 subjectAltName 字段中；或为兼容既有证书，出现在 Subject 字段中。实践中这意味着：服务提供商向用户分发的 SIP URI，其域部分必须对应某个「该提供商已被签发证书」的身份。

## 7 SIP 实体的行为

本节规范性地规定 SIP 实体在使用 X.509 证书确定「已认证的 SIP 域身份」时的行为。§7.1 与 §7.2 适用于所有使用 TLS 认证对端的 SIP 实现（前者说明如何从 TLS 对端证书中提取一组 SIP 身份，后者规定如何比较 SIP 身份）；其余小节为不同角色的实体在何时、如何应用这些规则提供上下文。

### 7.1 在证书中寻找 SIP 身份

- 实现（客户端与服务器都包括）必须按 RFC 5280 [6] 描述的程序判定证书的有效性。
- 按 RFC 5280 §4.2.1.12，实现必须检查证书中任何 `extendedKeyUsage` 扩展所声明的证书使用限制。SIP 的 EKU 文档 [12] 为 SIP 定义了一个 extendedKeyUsage。
- 对通过了上述检查的 X.509 证书，按下列方式确定它含有哪些 SIP 域身份（一张证书可以有多个用途：其中可能含有不被接受为 SIP 域身份的值，也可能含一个或多个可接受的身份）：
  1. 逐一检查 subjectAltName 中的每个取值（该字段及其取值约束定义于 RFC 5280 §4.2.1.6，可以为空或含一个或多个值）。每个取值都有一个类型，可用于编码 SIP 域身份的类型只有：
     - URI：若该 URI 的 scheme 不是 `sip`，实现不得接受该值作为 SIP 域身份。若 scheme 是 `sip` 且该 URI 含 user 部分（存在 `@`），实现不得接受该值（含 user 部分的值标识的是个人用户而非域）。若 scheme 是 `sip` 且没有 userinfo 成分（无 `@`），则实现必须接受其 hostpart 作为 SIP 域身份。（注：URI scheme token 始终大小写不敏感。）
     - DNS：当且仅当未找到任何符合上述 `sip` URI 类型的身份时，实现才必须接受该 DNS 标识符作为 SIP 域身份。
  2. 当且仅当证书中没有 subjectAltName 时，实现可以检查 CN 字段；若在其中找到有效 DNS 名，实现可以接受它作为 SIP 域身份。接受 CN 中的 DNS 名是出于向后兼容；但在构造新证书时，应考虑使用 subjectAltName 的好处（见 §6）。

> 上述程序产出一个含零或多个身份的集合。客户端用它认证服务器（§7.3），服务器用它认证客户端（§7.4）。

### 7.2 比较 SIP 身份

实现（无论客户端还是服务器）比较两个 SIP 域身份取值时：

- 只比较每个 SIP 域标识符中的 DNS 名成分；不得使用任何 scheme 或参数参与比较。
- 必须把取值作为 DNS 名比较，即按 RFC 4343 [3] 的规定大小写不敏感；必须按 RFC 5280 [6] §7.2 处理国际化域名（IDN）。
- 必须整体匹配取值全文：
  - 不得匹配后缀：例如 `foo.example.com` 不匹配 `example.com`。
  - 不得匹配任何形式的通配符（如前导 `.` 或 `*.` 加其它 DNS 标签或标签序列）：例如 `*.example.com` 只匹配 `*.example.com`，不匹配 `foo.example.com`；`.example.com` 同理。
    > RFC 2818 [7] 允许 dNSName 含通配符（如 `DNS:*.example.com`）；RFC 5280 [6] 虽未明文禁止，但把通配符的解释留给各个具体规范；RFC 3261 [2] 对证书中是否存在通配符未给指南。本文通过上述规则在 SIP 域证书中禁止这类通配符。

### 7.3 客户端行为

客户端用 SIP AUS 的域部分查询（可能不受信任的）DNS，得到结果集合（一个或多个 SRV 与 A 记录，标识该域的服务器；概览见 §4）。SIP 服务器建立 TLS 连接时向客户端出示证书用于认证。

- 客户端必须用 §7.1 的程序确定服务器证书中的 SIP 域身份；
- 然后必须把「作为 RFC 3263 [8] 服务器定位程序输入的 SIP AUS 的原始域部分」与从证书取得的 SIP 域身份集合比较：
  - 若服务器证书中未找到任何身份 → 服务器未被认证；
  - 若从 AUS 提取的域按 §7.2 的方式匹配证书中任一 SIP 域身份 → 服务器针对该域已被认证。
- 若服务器未被认证，客户端必须立即关闭连接。

### 7.4 服务器行为

服务器接受 TLS 连接时出示自己的 X.509 证书。希望认证客户端的服务器会向客户端索取证书；若客户端拥有证书则出示之。若客户端未出示证书，则不得认为该客户端已被认证。

> 客户端不出示证书时是否关闭连接，属于本地政策，取决于该连接的认证需求。一些现网服务器使用 Digest 认证来认证连接上的单个请求，并选择在某些用途上把该连接视为「已被那些请求认证」（但见 §8.1）。若本地政策要求客户端认证，则政策的一个要素可以是「只在客户端被认证时允许该连接」。例如一台入向代理若与其他特定域的出口代理有 peering 关系，就可能只允许认证为来自这些域的连接。

- 认证客户端时，服务器必须按 §7.1 从客户端证书中取得 SIP 域身份集合。由于服务器是被动接受 TLS 连接的，与客户端不同，它不掌握用于比较的 AUS。但服务器策略可以使用这组身份来做授权决策。
  - 例如一个非常开放的政策可以是：接受该 X.509 证书并按 RFC 5280 [6] 验证；证书有效则记录（log）其身份集合。
  - 另一种：服务器维护「允许接受连接的 SIP 域全列表」；客户端出示证书后，对客户端证书中的每个身份都在该可接受域列表中查找，据此决定是否接受该连接。也可以实现更细粒度的其他政策。
- 「已认证的连接是否适合用于把新请求路由到该客户端域」这一决策，与连接是否被认证是相互独立的；connect-reuse [10] 文档对此有更详细的讨论。

### 7.5 代理行为

- 代理在认证来自客户端的连接时，必须使用 §7.4 为 UAS 定义的程序；在请求到 UAS 的认证连接时，必须使用 §7.3 为 UAC 定义的程序。
- 若代理在转发请求时添加 Record-Route，并期望该路由使用安全连接，则它必须在 Record-Route 头中插入一个「对应于该代理持有证书的某个身份」的 URI；若不插入这样的 URI，则以该 Record-Route 值作为 AUS 来创建安全连接将不可能。

### 7.6 注册器行为

SIP 注册器作为服务器，遵循 §7.4 的规范行为。接受来自客户端的 TLS 连接时，注册器出示自己的证书；依注册器政策，它可以用 HTTP Digest 挑战客户端。

### 7.7 重定向服务器行为

SIP 重定向服务器遵循 §7.4 中为 UAS 规定的规范行为。

### 7.8 虚拟 SIP 服务器与证书内容

在「多个域由同一应用管理」的虚拟主机场景中，证书可以通过在 subjectAltName 字段中放置不同身份（按 RFC 4474 [9]）来包含多个主体。在此类虚拟主机上寻求认证服务器的客户端，仍可按照 §7.3 找出与「用于查询 DNS 的 SIP AUS」匹配的身份。

> 或者，若支持 RFC 4366 [4] 定义的 TLS client hello 的 `server_name` 扩展，客户端应当使用该扩展去请求「它要建立连接的那个特定域（来自 SIP AUS）」对应的证书。

## 8 安全考虑

本文档的规范行为使实现者能够使用域证书来为域名（而非单个用户）提供逐跳的相互认证；本文不涉及端到端安全，那需要其他手段（例如 [RFC3261] §22–23 中描述的认证机制，如 S/MIME）。

### 8.1 使用 Digest 做连接认证

RFC 3261 为请求定义了基于 HTTP Digest 的认证挑战，这不是基于 TLS 的连接认证。有些实现把「某请求通过了 Digest 认证」外推为「该连接已被认证」，进而认为后续经该连接收到的请求也已认证——这是一条危险的政策：在请求上施加的认证并不证明连接被认证，因而也不证明经该连接到达的其他请求来自同一实体。TLS 认证的是域而不是用户，这是 SIP 中所有认证机制都必须理解的基本区分。

## 附录 A 编辑指南（非规范性）

提供供 RFC Editor 合并进 RFC 3261 的具体新增与修改文本，其中 A.2.1 给出对 RFC 3261 §26.3.1 的改动（把「代理/重定向服务器/注册器应当持有 subject 与规范主机名对应的站点证书」的表述，替换为引用本文档的域身份规则）。

> 译注：做 SIP↔SIP 的 TLS 互信（interconnect / peering）时，本规范给出唯一可行的匹配算法：取 AUS 的域部分 ↔ 证书 subjectAltName 中 `URI` 类型且 scheme=sip、无 userinfo 的 hostpart（无 sip URI 时才回退 `DNS` 类型；完全没有 subjectAltName 时才允许看 CN），比较时大小写不敏感、整名匹配、禁止后缀与通配符。服务器侧因无 AUS，只能把证书身份集合用于授权白名单判断。代理若要保证后续对话能走安全路由，写入 Record-Route 的 URI 必须是它自己有证书的身份。

---

# 第十一篇 RFC 5954 — RFC 3261 中 IPv6 ABNF 与 URI 比较的必要更正

> Essential Correction for IPv6 ABNF and URI Comparison in RFC 3261
> 编辑：V. Gurbani（Bell Labs, Alcatel-Lucent）、B. Carpenter（Univ. of Auckland）、B. Tate（BroadSoft） ｜ 类别：Standards Track ｜ 发布：2010 年 8 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc5954/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc5954.txt>

## 摘要

本文档更正 RFC 3261 中与生成 IPv6 字面量相关的 ABNF 产生式，并澄清当 URI 中含有 IP 地址的文本表示时 URI 的比较规则。

## 1 引言（Introduction）

本文件修正 RFC 3261 [1] 中生成 IPv6 字面量的 ABNF 产生式，并澄清 URI 含 IP 地址文本表示时的比较规则。

## 2 术语（Terminology）

关键词按 RFC 2119 [2] 解释。

## 3 问题陈述

### 3.1 IPv4 映射 IPv6 地址中多出的冒号

RFC 3261 [1] 中用于生成 IPv6 字面量的 ABNF [4] 是错误的。生成 IPv4 映射（IPv4-mapped）IPv6 地址时，该产生式实际可能生成如下结构：

```
[2001:db8:::192.0.2.1]     ← 注意 IPv4 地址前多出的那个冒号
```

正确的写法在 IPv4 地址前只应有两个冒号。

> 从历史上看，RFC 3261 中关于 IPv6 引用的 ABNF 源自 RFC 2373 [7] 的附录 B，而那份附录本身就是有缺陷的（见 RFC 2373 的 errata [8]）。RFC 2373 后来被 RFC 4291 [6] 废弃。

RFC 3261 中的 `IPv6reference` 产生式原文：

```
IPv6reference  =  "[" IPv6address "]"
IPv6address    =  hexpart [ ":" IPv4address ]
IPv4address    =  1*3DIGIT "." 1*3DIGIT "." 1*3DIGIT "." 1*3DIGIT
hexpart        =  hexseq / hexseq "::" [ hexseq ] / "::" [ hexseq ]
hexseq         =  hex4 *( ":" hex4)
hex4           =  1*4HEXDIG
```

歧义出现在 `<IPv6address>` 产生式中——`<IPv4address>` 非终结符前面带有 `":"` 词元。由于 `<hexpart>` 的定义中有两个候选项本身已经包含 `"::"`，展开这些候选项时就可能构造出「多一个冒号」的错误 IPv4 映射地址。

### 3.2 比较含 IP 地址文本表示的 URI

在 SIP 中 URI 因各种原因需要比较（例如注册器收到绑定更新请求时）。RFC 3261 §19.1.4 给出了比较规则，其中一条是：

> 要使两个 URI 相等，user、password、host 和 port 成分必须匹配。

那么上述规则是否意味着下面这些 URI 相等？

```
sip:bob@[::ffff:192.0.2.128]   =?   sip:bob@[::ffff:c000:280]
sip:bob@[2001:db8::9:1]        =?   sip:bob@[2001:db8::9:01]
sip:bob@[0:0:0:0:0:FFFF:129.144.52.38]  =?  sip:bob@[::FFFF:129.144.52.38]
```

上述每个例子中 IPv6 地址的文本表示不同，但它们是二进制等价的地址；同时敦促实现者参阅本文档第 5 节关于 IPv6 地址文本表示的建议。RFC 3261 §19.1.4 没有为「URI 含同一二进制地址的不同 IPv6 文本表示」提供任何规则。

> IPv4 地址也存在同样的歧义（`192.0.2.128` 是否等于 `192.00.02.128`？）。不过 IPv6 由于压缩记法以及需要表示混合地址（如 IPv4 映射 IPv6 地址），使该表示问题更为尖锐。§4.2 的解决方案同时适用于 IPv6 与 IPv4 地址的文本表示。

## 4 解决方案

### 4.1 解决 IPv4 映射 IPv6 地址中多出的冒号

解决办法就是改用 RFC 3986 [3] 附录 A 中正确的 `<IPv6address>` ABNF，完整列出如下：

```
IPv6address   =                             6( h16 ":" ) ls32
               /                       "::" 5( h16 ":" ) ls32
               / [               h16 ] "::" 4( h16 ":" ) ls32
               / [ *1( h16 ":" ) h16 ] "::" 3( h16 ":" ) ls32
               / [ *2( h16 ":" ) h16 ] "::" 2( h16 ":" ) ls32
               / [ *3( h16 ":" ) h16 ] "::"    h16 ":"   ls32
               / [ *4( h16 ":" ) h16 ] "::"              ls32
               / [ *5( h16 ":" ) h16 ] "::"              h16
               / [ *6( h16 ":" ) h16 ] "::"

h16           = 1*4HEXDIG
ls32          = ( h16 ":" h16 ) / IPv4address
IPv4address   = dec-octet "." dec-octet "." dec-octet "." dec-octet
dec-octet     = DIGIT                 ; 0-9
               / %x31-39 DIGIT         ; 10-99
               / "1" 2DIGIT            ; 100-199
               / "2" %x30-34 DIGIT     ; 200-249
               / "25" %x30-35          ; 250-255
```

据此，本文档更新 RFC 3261：RFC 3261 的 `<IPv6address>` 与 `<IPv4address>` 产生式不得使用，必须改用 RFC 3986 中同名的产生式（即上述文本）。这使得 RFC 3261 中的 `<hexpart>`、`<hexseq>`、`<hex4>` 三个产生式作废，因此这三个产生式也不得使用。

> 改用 RFC 3986 的 `<IPv4address>` 后，形如 `sip:bob@444.555.666.777` 这类「语法合法但语义无效」的 SIP URI 不再被语法允许。

### 4.2 澄清含 IP 地址文本表示的 URI 比较

解决办法是一项简单的澄清：承认 IP 地址的文本表示可能不同，而在比较含同一 IP 地址不同文本表示的两个 URI 时，必须考虑的是 IP 地址的二进制等价性。

据此，RFC 3261 §19.1.4 中原有条目必须修改为：

```
OLD:
o  For two URIs to be equal, the user, password, host, and port
   components must match.

NEW:
o  For two URIs to be equal, the user, password, host, and port
   components must match.  If the host component contains a textual
   representation of IP addresses, then the representation of those
   IP addresses may vary.  If so, the host components are considered
   to match if the different textual representations yield the same
   binary IP address.
```

此外，必须在 RFC 3261 §19.1.4 的示例清单中追加下面这段文字与新示例，以说明修改后规则的意图：

> 下列 URI 是等价的，因为尽管 IP 地址的文本表示不同，其底层二进制表示相同：
> `sip:bob@[::ffff:192.0.2.128]` 与 `sip:bob@[::ffff:c000:280]`；
> `sip:bob@[2001:db8::9:1]` 与 `sip:bob@[2001:db8::9:01]`；
> `sip:bob@[0:0:0:0:0:FFFF:129.144.52.38]` 与 `sip:bob@[::FFFF:129.144.52.38]`。

## 5 生成规范化的 IPv6 文本表示

实现者应当按 RFC 5952 [5] 的定义生成 IPv6 文本表示。

## 6 安全考虑（Security Considerations）

本文档除 RFC 3261 [1] 已描述的内容之外，不引入任何新的安全考虑。

> 译注：凡是自己实现 SIP URI 解析/构造的栈，必须替换 RFC 3261 §25.1 中的 `IPv6address` / `IPv4address` / `hexpart` / `hexseq` / `hex4` 五条产生式，改抄 RFC 3986 附录 A；比较 host 中的 IP 字面量时，必须先在二进制层面归一（建议按 RFC 5952 规范化输出），否则会出现「同一设备的两个 Contact 被视为两个不同绑定」的注册与对话匹配 bug。

---

# 第十二篇 RFC 6026 — 对 INVITE 的 2xx 响应的正确事务处理

> Correct Transaction Handling for 2xx Responses to Session Initiation Protocol (SIP) INVITE Requests
> 作者：R. Sparks（Tekelec）、T. Zourzouvillys（Skype） ｜ 类别：Standards Track ｜ 发布：2010 年 9 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc6026/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc6026.txt>

## 摘要

本文档对 RFC 3261 做规范性更新，修正其在处理对 INVITE 的成功（2xx 类）响应时的一处错误。严格按 RFC 3261 实现的元素，会把请求的重传误识别为一个全新的、不相关的请求。修正方式是修改 INVITE 事务状态机；该修正还改变了「无法匹配到已有事务的响应」的处理方式，以消除一处安全风险。

## 1 引言（Introduction）

本文档描述对 SIP [RFC3261] 的一项必要更正：修正对 INVITE 的 2xx 响应处理的错误（该错误导致 INVITE 的重传被当作新请求处理），并禁止转发游离（stray）的 INVITE 响应。

## 2 约定与定义（Conventions and Definitions）

关键词按 RFC 2119 [RFC2119] 解释。

## 3 变更原因

INVITE 的一个用途是建立新会话。这类「初始 INVITE」可能在中间设备处分叉，且可能有多个接收端点选择接受请求。SIP 的设计是让请求方收到所有这些成功响应。

[RFC3261] 中有两组要求共同作用，使请求方能正确处理多个 2xx 响应：

1. 所有元素在转发一个匹配的 2xx 类响应后必须立即销毁相应的 INVITE 客户端事务状态。该要求对 UA 与代理同样适用（代理把响应向上转发；UA 的事务层把响应转给自己的「UA 核心」）。
2. 所有代理必须无状态地向上转发任何不匹配已有事务的 2xx 类响应（即游离响应）。UA 的事务层被要求把这类响应转给 UA 核心，由 UA 核心中的逻辑负责逐一确认它们。

之所以选择这种规定行为的方式（而不是调整 INVITE 客户端事务状态机），是因为它更简单。

然而随着时间推移，实现经验证明现有文本是错误的：一旦某个持有服务器事务的元素（例如 INVITE 路径上的一台代理）删除了该事务状态，任何 INVITE 的重传都会被当作新请求处理，可能被转发到与原请求不同的位置。现网的许多实现都已在自己的事务逻辑中做了专有调整来规避该错误。

「必须无状态转发游离响应」这一要求也被识别为安全风险：通过它，符合 [RFC3261] 的元素被迫去做一些不受请求准入策略保护的工作（转发数据包）。这可被利用，例如把一台 SIP 代理当作 DDoS 攻击中的匿名化转发器。一般互联网端点还可以把非 SIP 内容封装进 SIP 响应信封，从而经由这样的代理形成隧道。

此外，[RFC3261] 要求：若客户端事务在发送响应时遇到不可恢复的传输错误，该事务立即进入 Terminated 状态。这会导致此后收到的任何 INVITE 重传被当作新请求处理，而不是作为重传被吸收。

## 4 变更摘要

本更正文档更新 [RFC3261]：

- 在 INVITE 客户端状态机中新增一个状态并改变其迁移，使 INVITE 客户端事务得以保留以接收多个 2xx 响应；
- 在 INVITE 服务器状态机中新增一个状态，用于在发出 2xx 之后吸收 INVITE 的重传；
- 修改 INVITE 服务器状态机的状态迁移，使「发送响应时遇到不可恢复传输错误」之后的 INVITE 重传也能被吸收；
- 禁止转发对 INVITE 的游离响应（不再局限于 2xx），而 RFC 3261 原本要求转发。

## 5 若不予实现的后果

严格符合 [RFC3261] 的实现会把重传的初始 INVITE 当作新请求处理：代理可能把它们转发到与原请求不同的位置；代理也可能被用作大流量的匿名化转发器；在「尝试发送响应时发生不可恢复错误」之后，任何重传的 INVITE 都会被当作新请求处理。

## 6 变更内容（核心规范性条款）

1. 发送或接收 INVITE 事务 2xx 的元素，不得销毁任何匹配的 INVITE 事务状态。该状态是正确处理的必要条件——处理请求的重传、以及随后的 2xx 与 ACK 的重传。
2. 在尝试向 INVITE 请求发送响应时遇到不可恢复传输错误的元素，不得立即销毁关联的 INVITE 服务器事务状态（该状态对正确处理请求重传是必需的）。
3. 收到任何 SIP 响应时，事务有状态代理必须把该响应中的事务标识与自己现有的事务状态机比对；若无匹配的事务状态机，代理不得转发该响应。
4. 当收到一个匹配已有 INVITE 服务器事务、且其 branch 参数不含 RFC 3261 定义魔术字的 ACK 时，必须检查被匹配的事务是否处于 Accepted 状态；若是，则该 ACK 必须直接交给事务用户，而不是被事务状态机吸收。这是必需的，因为来自 RFC 2543 客户端的请求不会包含唯一的 branch 参数，而由这类请求计算事务 ID 的机制对 INVITE 与 ACK 是相同的。

## 7 变更细节

### 7.1 对服务器事务的影响

为使 SIP 元素能把 INVITE 的重传识别为重传而非新请求，INVITE 服务器事务状态机新增状态 `Accepted`，并新增定时器 Timer L（用于让状态机最终能够终止）。处于 `Proceeding` 的服务器事务在发出 2xx 响应时转入 `Accepted`，并停留刚好足以吸收 INVITE 重传的时间。

- 若该事务的 TU 在 `Proceeding` 状态下发出 2xx 响应，状态机必须转入 `Accepted`，并把 **Timer L 设为 `64*T1`**（T1 为 [RFC3261] §17.1.1.1 定义的往返时间估计）。
- 处于 `Accepted` 时，收到的任何 INVITE 重传都会匹配本状态机并被吸收而不改变状态；这些重传不会交给 TU。
- RFC 3261 要求 TU 周期性重传 2xx 直到收到 ACK；服务器事务不得自行生成 2xx 重传。处于 `Accepted` 时，从 TU 交给事务的 2xx 重传必须交给传输层发送；从网络收到的任何 ACK 必须直接交给 TU，不得吸收。
- 处于 `Accepted` 时 Timer L 触发，则状态机必须转入 `Terminated`；进入 `Terminated` 后必须立即销毁。Timer L 反映的是「服务器事务在等待 ACK 期间，可能从 TU 收到待重传的 2xx」的时间长度。
- 服务器事务不得仅因「发送响应时遇到不可恢复传输错误」就丢弃事务状态。相反，关联的 INVITE 服务器事务状态机必须保持当前状态（定时器最终会使其转入 Terminated）。这使得 INVITE 的重传能被吸收，而不是被当作新请求处理。

```
    BEFORE                                 AFTER
  +-----------+                       +-----------+
  | Proceeding|                       | Proceeding|
  +-----------+                       +-----------+
           |2xx from TU                      |2xx from TU
           |send response                    |send response
           +-------------->+                 +------->+
                           |                          |  Transport
                           |                 INVITE   |  Error
                           |                 -        |  Inform TU
                           |                 +-----+  |  +--+
                           |                 |     |  V  |  v
                           |                 |  +------------+
                           |                 |  |  Accepted  |<--+
                           |                 +->|            |   | ACK
                           |                    +------------+---+ to TU
                           |                     |   ^     |
                           |                  +--+   |     +-----+
                           |                  |      |  2xx from TU
                           |                  |      |  send response
                           |                  |      | Timer L fires
                           |                  V      V
  +-----------+            |                +------------+
  | Terminated|<-----------+                | Terminated |
  +-----------+                             +------------+
```
**图 1：发送 2xx 时 INVITE 服务器事务状态机的变化**

```
     BEFORE                                  AFTER
  +-----------+                          +------------+
  | Proceeding|  Transport Err.          | Proceeding | Transport Err.
  |           |   Inform TU------------->|            |----------+
  +-----------+                          |            |<---------+
       |                                 +------------+
       |
  +-----------+                |         +-----------+
  | Completed |                |         | Completed |  Transport Err.
  |           |<---------------+         |           |<--------+
  +-----------+                          +-----------+
           | Transport Err. Inform TU           | (不再进入 Terminated)
           +------------------>+                |
  +-----------+                          +-----------+
  | Terminated|                          | Terminated|  仅由 Timer H/I 触发
  +-----------+                          +-----------+
```
**图 2：遇到传输错误时 INVITE 服务器事务状态机的变化**

### 7.2 对客户端事务的影响

为正确区分「2xx 的重传」与「游离的 2xx」，INVITE 客户端状态机被改为：收到 2xx 时不再立即转入 Terminated，而是转入新增的 `Accepted` 状态，并凭借新定时器 Timer M 停留刚好足够的时间，以接收并把「2xx 的重传」以及「匹配请求在下游分叉的其他分支上的额外 2xx」交给 TU。

- 若处于 `Calling` 或 `Proceeding` 时收到 2xx，状态机必须转入 `Accepted`、把 2xx 交给 TU，并把 **Timer M 设为 `64*T1`**。
- 处于 `Accepted` 时收到的 2xx 必须交给 TU，且状态机保持 `Accepted`。
- 客户端事务不得自行对任何 2xx 生成 ACK——负责该事务的 TU 会生成 ACK。
- Timer M 触发时，状态机必须转入 `Terminated`；进入后立即销毁。
- 任何不匹配已有客户端事务状态机收到的响应，直接丢弃。（实现当然可以记日志或做其他私有处理，但应考虑大量恶意游离响应的影响。）
- 注意：无需在检测到不可恢复传输错误时保留客户端事务状态——既有要求已确保 TU 被通知，而本文档的新要求确保任何收到的重传响应会被丢弃（因为已无匹配的事务状态）。

```
   +-----------+                        +-----------+
   |  Calling  |                        |  Calling  |-----------+
   |           |----------->+           |           |   2xx     |
   +-----------+ 2xx        |           +-----------+ 2xx to TU |
                 2xx to TU  |                                   |
                            |                                   V
   +-----------+            |           +-----------+     +-----------+
   |Proceeding |----------->|           |Proceeding |---->| Accepted  |
   |           | 2xx        |           |           |2xx  +-----------+
   +-----------+ 2xx to TU  |           +-----------+      ^      |
                            |    2xx    |                  |      |
                            +---------->|------------------+------+
                                        |   Timer M fires  | 2xx  |
                                        V                  V 2xx to TU
   +-----------+                   +-----------+           |
   | Terminated|                   | Terminated|<----------+
   +-----------+                   +-----------+
```
**图 3：INVITE 客户端事务状态机的变化**

### 7.3 代理注意事项

本文档改变事务有状态代理的行为：不再转发游离的 INVITE 响应。收到任何 SIP 响应时，事务有状态代理必须把响应中的事务标识与现有事务状态机比对；若无匹配，不得转发该响应。

## 8 对 RFC 3261 的逐处修改

> 本节给出与上文相同的变更，但指明受影响的 RFC 3261 具体文本。本文档故意不含图 4 与图 6，以使图 5、图 7 的编号与它们所替换的 RFC 3261 图号一致。

- §8.1（第 85 页）：§13.3.1.4 第 4 段整体替换为——响应构造完成后交给 INVITE 服务器事务；为保证端到端的可靠投递，需要周期性地把响应直接交给传输层，直到 ACK 到达；2xx 交给传输层的间隔从 T1 秒开始、每次重传加倍，直到 T2 秒；收到该响应的 ACK 后停止重传；这与所用的传输协议无关。
- §8.2（第 107 页）：§16.7 第 1、2 段整体替换为——元素收到响应时先尝试定位匹配的客户端事务（§17.1.3）；若找到则交给该客户端事务；若找不到，元素不得转发该响应。
- §8.3（第 114 页）：§16.7 第 9 步首段中，把「若服务器事务已不可用于发送，元素必须无状态地把它发给服务器传输来转发响应」替换为「若服务器事务已不可用于发送，该响应直接丢弃」。
- §8.4（第 126–128 页）：§17.1.1.2 自第 7 段（"When in either"）起至本节结束，替换为完整的客户端事务规则（含 `Accepted` 状态、Timer D/M 取值、"客户端事务不得对 2xx 生成 ACK"、"进入 Terminated 立即销毁"等，见上文 §7.2），并把图 5 整体替换为下图：

```
                                    |INVITE from TU
                  Timer A fires     |INVITE sent      Timer B fires
                  Reset A,          V                 or Transport Err.
                  INVITE sent +-----------+           inform TU
                    +---------|           |--------------------------+
                    |         |  Calling  |                          |
                    +-------->|           |-----------+              |
   300-699                    +-----------+ 2xx       |              |
   ACK sent                      |  |       2xx to TU |              |
   resp. to TU                   |  |1xx              |              |
   +-----------------------------+  |1xx to TU        |              |
   |                                |                 |              |
   |                1xx             V                 |              |
   |                1xx to TU +-----------+           |              |
   |                +---------|           |           |              |
   |                |         |Proceeding |           |              |
   |                +-------->|           |           |              |
   |                          +-----------+ 2xx       |              |
   |         300-699             |    |     2xx to TU  |              |
   |         ACK sent,  +--------+    +---------------+              |
   |         resp. to TU|                             |              |
   |                    V                             V              |
   |              +-----------+                   +----------+       |
   +------------->|           |Transport Err.     |          |       |
                  | Completed |Inform TU          | Accepted |       |
               +--|           |-------+           |          |-+     |
       300-699 |  +-----------+       |           +----------+ |     |
       ACK sent|    ^  |              |               |  ^     |     |
               |    |  |              |               |  |     |     |
               +----+  |              |               |  +-----+     |
                       |Timer D fires |  Timer M fires|    2xx       |
                       |-             |             - |    2xx to TU |
                       +--------+     |   +-----------+              |
      NOTE:                     V     V   V                          |
   Transitions                 +------------+                        |
   are labeled                 |            |                        |
   with the event              | Terminated |<-----------------------+
   over the action             |            |
   to take.                    +------------+
```
  图 5：INVITE 客户端事务（更新后）

- §8.5（第 134–135 页）：§17.2.1 第 4 段替换为——处于 `Proceeding` 时若 TU 交给它 2xx，服务器事务必须把该响应交给传输层发送、不由其重传（2xx 重传由 TU 负责），随后必须转入 `Accepted` 状态。
- §8.6（第 136 页）：图 7 整体替换为下图：

```
                                      |INVITE
                                      |pass INV to TU
                   INVITE             V send 100 if TU won't in 200 ms
                   send response+------------+
                       +--------|            |--------+ 101-199 from TU
                       |        |            |        | send response
                       +------->|  Proceeding|<-------+
                                |            |--------+ Transport Err.
                                |            |        | Inform TU
                                |            |<-------+
                                +------------+
                   300-699 from TU |    |2xx from TU
                   send response   |    |send response
                    +--------------+    +------------+
                    |                                |
   INVITE           V          Timer G fires         |
   send response +-----------+ send response         |
        +--------|           |--------+              |
        |        | Completed |        |              |
        +------->|           |<-------+      INVITE  |  Transport Err.
                 |           |    | ACK     -        |  Inform TU
        +--------|           |----+ -       +-----+  |  +---+
        |        +-----------+             |     |   v  |   v
        |          ^   |                   |  +------------+
        |          |   |                   |  |  Accepted  |---+ ACK
        +----------+   |                   +->|            |<--+ to TU
        Transport Err. |                      +------------+
        Inform TU      |                          |  ^     |
                       |      +-----------+       |  |     |
                       |      | Confirmed |       |  +-----+  2xx from TU
         Timer H fires |      +-----------+       |           send response
         -             |          |               |
                       |          | Timer I fires  | Timer L fires
                       |          | -              | -
                       |          V                |
                       |        +------------+     |
                       |        | Terminated |<----+
                       |        +------------+
                       +------->(Terminated)
```
  图 7：INVITE 服务器事务（更新后）

- §8.7（第 137 页）：§17.2.1 最后一段替换为——
  - `Accepted` 状态的目的是吸收已被接受的 INVITE 请求的重传。这些重传完全在服务器事务内部吸收，不交给 TU，因为任何已接受该请求的下游 UAS 核心已接手可靠性责任，必要时自己会重传其 2xx。
  - 处于 `Accepted` 时若 TU 交给它一个 2xx，服务器事务必须把该响应交给传输层发送。
  - INVITE 服务器事务进入 `Accepted` 时，必须对所有传输把 **Timer L 设为 `64*T1`。该取值既等于上一跳客户端状态机中的 Timer B（上一跳在未发出临时响应时会等待响应的时间），也等于本（或任何下游）UAS 核心在等待 ACK 期间可能重传 2xx 的时间。若处于 `Accepted` 时收到 ACK，则 ACK 必须交给 TU** ；若 Timer L 触发，则事务必须转入 `Terminated`。
  - 进入 `Terminated` 后必须立即销毁。
- §8.8（第 141 页）：§17.2.4 第二段替换为——先按 [4] 的程序尝试投递到备份；若按 [4] 的失败定义全部失败，服务器事务应当通知 TU 发生失败，并必须保持在当前状态。
- §8.9（第 144 页）：§18.1.2 第二段替换为——客户端传输用 §17.1.3 的匹配程序尝试匹配响应；匹配到则必须交给该事务；否则，除无状态代理以外的任何元素必须静默丢弃该响应。
- §8.10（第 146 页）：§18.2.1 最后一段替换为——服务器传输按 §17.2.3 的规则尝试把请求匹配到服务器事务；匹配到则交给该事务处理；未匹配到则交给核心，由核心决定是否为其新建服务器事务。
- §8.11（第 265 页）：在 RFC 3261 表 4（定时器表）中新增两行：

```
Timer L  64*T1        Section 17.2.1   Wait time for accepted INVITE
                                       request retransmits
Timer M  64*T1        Section 17.1.1   Wait time for retransmission of
                                       2xx to INVITE or additional 2xx
                                       from other branches of a forked
                                       INVITE
```

## 9 IANA 考虑

IANA 已更新 "SIP Parameters: Method and Response Codes" 注册表：`INVITE` 方法的引用由 `[RFC3261]` 改为 `[RFC3261][RFC6026]`。

## 10 安全考虑

本文档为消除 §3 所述错误对 SIP 做了两处变更：改变客户端与服务器 INVITE 事务状态机的行为；改变事务有状态元素处理「游离响应」的方式。

- 状态保留时间增加：状态机的变更使元素为每个已接受的 INVITE 事务比 RFC 3261 规定的多保留 32 秒状态。这会直接影响利用状态耗尽的攻击者所需付出的工作量；但这些额外状态是实现正确运作所必需的。关于避免状态耗尽与其他 DoS 攻击的讨论见 [RFC3261] §26.3.2.4。
- 反转游离响应的转发要求：RFC 3261 曾要求 SIP 代理无状态地向上转发任何对 INVITE 的游离 2xx 响应。结果，合规代理可能被迫把（看起来足够像 SIP 响应的）包转发到发送者指定的目的地。本文档反转了这一无状态转发要求，使转发游离响应成为违反规范的行为。
- 无状态代理不受影响：RFC 3261 定义的「无状态代理」不创建也不维护任何事务状态地转发请求与响应；本文档引入的要求完全不改变这些元素的行为。无状态代理天然易受 §3 讨论的滥用。运营者可以采取的一种缓解方式是：严格控制哪些对等元素可以向某台无状态代理投递流量。
- 向后兼容：本文档的变更是向后兼容的——即使事务中只有一方实现了这些变更，事务行为也不会比原先更不正确，反而可能更正确。除本节前面提到的考虑之外，在部署有 RFC 3261 实现的环境中引入这些变更，不增加任何额外的安全顾虑。

> 译注：这是所有 SIP 栈都必须落实的一处硬修正。核心是：①发出/收到 2xx 之后不得销毁 INVITE 事务状态，而是进入新的 `Accepted` 状态（服务器侧靠 Timer L、客户端侧靠 Timer M，均为 64*T1 后终止）；②代理不再无状态转发游离响应，改为丢弃（RFC 3261 §16.7 第 1 步、§16.7 第 9 步、§18.1.2 三段文字被逐字替换）；③发送响应遇到不可恢复传输错误时，服务器事务保持当前状态而非立即 Terminated。若不实现，现网典型症状是「重传的 INVITE 在代理上被二次分叉到不同终端」以及「同一被叫返回多个 200 OK 的乱序确认」。

---

# 第十三篇 RFC 6141 — SIP 中 re-INVITE 与目标刷新请求的处理

> Re-INVITE and Target-Refresh Request Handling in the Session Initiation Protocol (SIP)
> 编辑：G. Camarillo（Ericsson） ｜ 作者：C. Holmberg（Ericsson）、Y. Gao（ZTE） ｜ 类别：Standards Track（标准轨） ｜ 发布：2011 年 3 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc6141/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc6141.txt>

## 摘要

RFC 3261 描述了处理 SIP re-INVITE 的流程。实现与部署经验暴露出原始文档中的若干问题，本文档提供补充流程，对原规范作出更新以解决这些问题。具体而言，本文档规定 UAS 在哪些情形下应当对 re-INVITE 生成成功响应、在哪些情形下应当生成错误响应；此外，本文档还进一步细化与目标刷新请求相关的流程。

## 1 引言

如 RFC 3261 [RFC3261] 第 14 节所述，在已有对话（dialog）内发出的 INVITE 请求称为 re-INVITE（对话内重发的 INVITE 请求）。re-INVITE 用于修改会话参数、对话参数，或同时修改两者。也就是说，单个 re-INVITE 既可以改变其关联会话的参数（例如改变接收媒体流的 IP 地址），也可以改变其关联对话的参数（例如改变对话的远端目标）。re-INVITE 之所以能改变对话的远端目标，是因为它属于 RFC 3261 [RFC3261] 第 6 节定义的目标刷新请求（target-refresh request）。

re-INVITE 事务关联一次 offer/answer（要约 / 应答）[RFC3264] 交换。生成某个 re-INVITE 的 UAC（User Agent Client，用户代理客户端）既可以充当 offerer，也可以充当 answerer。希望充当 offerer 的 UAC 在 re-INVITE 中放入 offer；UAS（User Agent Server，用户代理服务器）随后在对 re-INVITE 的响应中给出 answer。希望充当 answerer 的 UAC 不在 re-INVITE 中放 offer；UAS 随后在响应中给出 offer，从而成为 offerer。

re-INVITE 之内的某些事务（例如 UPDATE [RFC3311] 事务）也可以各自关联 offer/answer 交换。UA 在这些事务中充当 offerer 还是 answerer，与其在外层 re-INVITE 事务中的角色无关。

实现者对于 UAS 应如何处理 re-INVITE 一直存在困惑，尤其要求澄清在不同情形下 UAS 应生成哪一类响应。本文档对此予以澄清。

此外，实现者对目标刷新请求（包括但不限于 re-INVITE）也存在困惑。本文档同时澄清远端目标的刷新过程。

> 本文档中类似本段的缩进段落用于提供补充信息与说明性文字，不包含规范性协议行为。

## 2 术语

本文档中的关键词 `MUST`、`MUST NOT`、`REQUIRED`、`SHALL`、`SHALL NOT`、`SHOULD`、`SHOULD NOT`、`RECOMMENDED`、`MAY` 和 `OPTIONAL` 应按 RFC 2119 [RFC2119] 解释。

- UA：User Agent（用户代理）。
- UAC：User Agent Client（用户代理客户端）。
- UAS：User Agent Server（用户代理服务器）。

> 注意 UAC 与 UAS 这两个术语是就某个 INVITE 或 re-INVITE 事务而言的，并不一定反映该 UA 在其他事务（例如 INVITE 事务之内发生的 UPDATE 事务）中的角色。

## 3 在 re-INVITE 期间改变会话状态

以下各小节讨论在 re-INVITE 事务期间如何改变会话的状态。

### 3.1 背景：UAS 对 re-INVITE 的处理

收到 re-INVITE 的 UAS 最终需要生成响应。有些 re-INVITE 可以立即应答，因为其处理不需要用户交互（例如改变接收媒体流的 IP 地址）；另一些 re-INVITE 的处理需要用户交互（例如向纯音频会话添加视频流），因此无法立即应答。

对 re-INVITE 的错误响应具有如下语义：按 RFC 3261 [RFC3261] 第 12.2.2 节，若 re-INVITE 被拒绝，则不执行任何状态变更。这些状态变更包括与 re-INVITE 事务及 re-INVITE 之内所有其他事务相关联的状态变更（本节讨论会话状态的变更；目标刷新在第 4.2 节讨论）。也就是说，会话状态与收到 re-INVITE 之前相同。图 1 示例说明了这一点。

```
                 UAC                                          UAS

                  |                                            |
                  |-------------(1) INVITE SDP1--------------->|
                  |                                            |
                  |<------------(2) 200 OK SDP2----------------|
                  |                                            |
                  |------------------(3) ACK------------------>|
                  |                                            |
                  |                                            |
                  |-------------(4) INVITE SDP3--------------->|
                  |                                            |
                  |<-----------------(5) 4xx-------------------|
                  |                                            |
                  |------------------(6) ACK------------------>|
                  |                                            |
```

**图 1：re-INVITE 被拒绝**

两个 UA 通过一次 offer/answer 交换建立纯音频会话：

```
         SDP1:
            m=audio 30000 RTP/AVP 0

         SDP2:
            m=audio 31000 RTP/AVP 0
```

稍后，UAC 发出 re-INVITE（4），以向会话添加视频流。

```
         SDP3:
            m=audio 30000 RTP/AVP 0
            m=video 30002 RTP/AVP 31
```

UAS 被配置为自动拒绝视频流，于是返回错误响应（5）。此时仍在使用的会话参数仍是最初 offer/answer 交换所得、由 SDP1 与 SDP2 描述的那些参数。也就是说，会话状态与收到 re-INVITE 之前相同。

上例中，UAS 通过返回错误响应拒绝了 re-INVITE 请求的全部变更。但也存在 UAS 只想接受 re-INVITE 中部分变更、不接受其余变更的情形。此时 UAS 生成 200（OK）响应，其中带一份 SDP（Session Description Protocol，会话描述协议），指明哪些变更被接受、哪些未被接受。图 2 示例说明了这一点。

```
                 UAC                                          UAS

                  |                                            |
                  |-------------(1) INVITE SDP1--------------->|
                  |                                            |
                  |<------------(2) 200 OK SDP2----------------|
                  |                                            |
                  |------------------(3) ACK------------------>|
                  |                                            |
                  |                                            |
                  |-------------(4) INVITE SDP3--------------->|
                  |                                            |
                  |<------------(5) 200 OK SDP4----------------|
                  |                                            |
                  |------------------(6) ACK------------------>|
                  |                                            |
```

**图 2：自动拒绝视频流**

两个 UA 通过一次 offer/answer 交换建立纯音频会话：

```
         SDP1:
            m=audio 30000 RTP/AVP 0
            c=IN IP4 192.0.2.1

         SDP2:
            m=audio 31000 RTP/AVP 0
            c=IN IP4 192.0.2.5
```

稍后，UAC 迁移到带宽更高的接入方式，于是发出 re-INVITE（4），把接收音频流的 IP 地址改为新 IP 地址，并向会话添加视频流。

```
         SDP3:
            m=audio 30000 RTP/AVP 0
            c=IN IP4 192.0.2.2
            m=video 30002 RTP/AVP 31
            c=IN IP4 192.0.2.2
```

UAS 被自动配置为拒绝视频流，但它需要接受音频流远端 IP 地址的变更。于是 UAS 返回 200（OK）响应，并在其 SDP 中把视频流的端口置为零。

```
         SDP4:
            m=audio 31000 RTP/AVP 0
            c=IN IP4 192.0.2.5
            m=video 0 RTP/AVP 31
```

上例中 UAS 被配置为自动拒绝添加视频流。图 3 则假设 UAS 需要用户输入才能决定接受或拒绝添加视频流，并使用可靠临时响应 [RFC3262]（为清晰起见，PRACK 事务未画出）。

```
                 UAC                                          UAS

                  |                                            |
                  |-------------(1) INVITE SDP1--------------->|
                  |                                            |
                  |<------------(2) 200 OK SDP2----------------|
                  |                                            |
                  |------------------(3) ACK------------------>|
                  |                                            |
                  |                                            |
                  |-------------(4) INVITE SDP3--------------->|
                  |                                            |
                  |<----(5) 183 Session Progress SDP4----------|
                  |                                            |
                  |                                            |
                  |<------------(6) UPDATE SDP5----------------|
                  |                                            |
                  |-------------(7) 200 OK SDP6--------------->|
                  |                                            |
                  |<---------------(8) 200 OK------------------|
                  |                                            |
                  |------------------(9) ACK------------------>|
                  |                                            |
```

**图 3：用户手工拒绝视频流**

直到（4）为止，一切与上一示例相同。在（5）中，UAS 接受音频流远端 IP 地址的变更，但尚未接受视频流（它给出空 IP 地址，而不是把流设为 `inactive`，因为 `inactive` 流仍需交换 RTCP（RTP Control Protocol）流量）。

```
         SDP4:
            m=audio 31000 RTP/AVP 0
            c=IN IP4 192.0.2.5
            m=video 31002 RTP/AVP 31
            c=IN IP4 0.0.0.0
```

稍后，UAS 的用户拒绝添加视频流。于是 UAS 发出 UPDATE 请求（6），在其 offer 中把视频流的端口置为零。

```
         SDP5:
            m=audio 31000 RTP/AVP 0
            c=IN IP4 192.0.2.5
            m=video 0 RTP/AVP 31
            c=IN IP4 0.0.0.0
```

UAC 对 UPDATE 返回 200（OK）响应（7），带如下 answer：

```
         SDP6:
            m=audio 30000 RTP/AVP 0
            c=IN IP4 192.0.2.2
            m=video 0 RTP/AVP 31
```

随后 UAS 对 re-INVITE 返回 200（OK）响应（8）。

在上述所有示例中，re-INVITE 事务的 UAC 都是 offerer。UAC 充当 answerer 的示例与此类似。

### 3.2 错误响应与已执行变更的问题

第 3.1 节给出的示例展示了：UAS 如何通过返回错误响应拒绝 re-INVITE 请求的全部变更且一项都不执行（图 1），以及 UAS 如何执行 re-INVITE 请求的部分变更、拒绝其余变更并返回 2xx 响应（图 2 与图 3）。UAS 可以同时接受和拒绝不同的变更集合（图 2），也可以在不同时刻分别进行（图 3）。

令实现者困惑的场景是：UAS 收到 re-INVITE，执行了其中部分变更，随后又想拒绝这些已执行的全部变更、回退到 re-INVITE 之前的状态。这样的 UAS 可能考虑对 re-INVITE 返回错误响应（消息流类似图 1），也可能考虑用 UPDATE 请求回退到 re-INVITE 之前的状态，再对 re-INVITE 返回 2xx 响应（消息流类似图 3）。本节解释在这些情形下返回错误响应所带来的问题。为避免这些问题，UAS 应采用后一种方案（UPDATE 请求加 2xx 响应）。第 3.3 与 3.4 节给出避免这些问题所需的规范性条款。

不用错误响应撤销已执行变更的原因在于：对变更已执行（例如因 UPDATE 事务或可靠临时响应而执行）的 re-INVITE 返回错误响应，实际上是在请求改变会话状态；然而 UAC 若无法执行该变更，并没有任何手段拒绝它。也就是说，如果 UAC 无法回退到 re-INVITE 之前的状态，它就无法把这一事实告知 UAS。

### 3.3 UAS 行为

UAS 只应在自收到 re-INVITE 以来未执行任何会话状态变更的情况下，对 re-INVITE 返回错误响应。这样的错误响应表明：没有因该 re-INVITE 或其中任何其他事务而执行变更。

如果 re-INVITE 或其中任何事务请求的变更已有任何一项被执行，UAS 应当返回 2xx 响应。

判定会话状态变更已经执行的条件是：该流的一次不带前置条件（preconditions [RFC4032]）的 offer/answer 已成功完成，或者 UA 已使用新参数发送或接收过媒体。连接建立消息（例如 TCP SYN）、连通性检查（例如使用 ICE（Interactive Connectivity Establishment）[RFC5245] 时）以及为满足某流前置条件的过程中使用的任何其他消息，都不算媒体。

> 通常，接收媒体的一方很容易检测媒体流的新参数何时投入使用（例如媒体到达新端口）。但在某些场景下，UA 需要处理收到的媒体报文，才能判断它们使用的是旧参数还是新参数。

不带前置条件的 offer/answer 交换成功完成，表明该媒体流的新参数已被视为投入使用。带前置条件的 offer/answer 交换成功完成则含义不同：该流的所有强制性前置条件均已满足，只表明新参数已准备好使用，但直到 UAS 决定使用它们才会真正投入使用。在会话建立期间，UAS 可以等到被叫开始振铃、或等到被叫接受会话之后才使用媒体参数；在会话修改期间，UAS 可以等到其用户接受会话变更。对于 UAS 或多或少持续发送媒体的流，UAC 会因为收到使用新参数的媒体而察觉新参数已启用；但这一机制对其他类型的流不起作用。因此，建议当 UAS 决定对某个所有强制前置条件均已满足的流开始使用新参数时，UAS 或者使用新参数发送媒体，或者发送一份新的 offer，其中该流与前置条件相关的属性已被移除。如上所述，不带前置条件的 offer/answer 交换成功完成，即表明媒体流的新参数已被视为投入使用。

### 3.4 UAC 行为

收到「撤销 re-INVITE 内已执行变更」的错误响应的 UAC，面对的可能是一个不支持本规范的遗留 UAS（即不遵循第 3.3 节准则的 UAS）。也存在某些竞态条件会使两个 UA 失去同步。为应对这些竞态，收到此类错误响应（其变更已执行）的 UAC 应当生成一个新的 re-INVITE 或 UPDATE 请求，以确保双方对会话状态有一致视图（UAC 用第 3.3 节的判据判断特定流的变更是否已执行）。这次新的 offer/answer 交换的目的是同步两个 UA，而不是请求 UAS 可以选择拒绝的变更。因此，该 offer/answer 交换中的会话参数应当尽可能接近 re-INVITE 之前的状态。

### 3.5 glare 情形

RFC 3264 [RFC3264] 第 4 节把 glare 条件定义为：某 UA 发出 offer 之后、收到对该 offer 的 answer 之前又收到一个 offer。该节给出的规则在多数情况下可避免 glare 情形。即便遵循了这些规则，仍因竞态出现 glare 条件时，按 RFC 3261 [RFC3261] 第 14.1 与 14.2 节处理：UAS 返回 491（Request Pending）响应，UAC 在随机选取的时间之后重试 offer；该时间取决于哪个 UA 是该对话 Call-ID 的拥有者。RFC 3261 [RFC3261] 的规则不仅覆盖带 offer 的 re-INVITE 之间的冲突，也覆盖两个 re-INVITE 之间的一般冲突，即便两者都不含 offer。RFC 3311 [RFC3311] 第 5.2 与 5.3 节把这些规则进一步扩展到：携带 offer 的 UPDATE 请求与另一条同样携带 offer 的消息（UPDATE、PRACK 或 INVITE）之间的冲突。

RFC 3261 [RFC3261] 的规则没有覆盖 UPDATE 请求与 re-INVITE 的非 2xx 最终响应之间的冲突。由于 UPDATE 请求与可靠响应都可能请求改变会话状态，此时先执行哪些变更并不明确。不过第 3.4 节讨论的流程已覆盖这类情形，因此此处无需再规定额外规则。

### 3.6 UAS 行为示例

本节给出一个 UAS 示例：它按本规范用 UPDATE 请求加对 re-INVITE 的 2xx 响应，回退到 re-INVITE 之前的状态。图 4 假设 UAS 需要用户输入才能决定接受或拒绝添加视频流，并使用可靠临时响应 [RFC3262]（为清晰起见，PRACK 事务未画出）。

```
                 UAC                                          UAS

                  |                                            |
                  |-------------(1) INVITE SDP1--------------->|
                  |                                            |
                  |<------------(2) 200 OK SDP2----------------|
                  |                                            |
                  |------------------(3) ACK------------------>|
                  |                                            |
                  |                                            |
                  |-------------(4) INVITE SDP3--------------->|
                  |                                            |
                  |<----(5) 183 Session Progress SDP4----------|
                  |                                            |
                  |-------------(6) UPDATE SDP5--------------->|
                  |                                            |
                  |<------------(7) 200 OK SDP6----------------|
                  |                                            |
                  |                                            |
                  |<------------(8) UPDATE SDP7----------------|
                  |                                            |
                  |-------------(9) 200 OK SDP8--------------->|
                  |                                            |
                  |<--------------(10) 200 OK------------------|
                  |                                            |
                  |-----------------(11) ACK------------------>|
                  |                                            |
```

**图 4：用户拒绝视频流**

两个 UA 通过一次 offer/answer 交换建立纯音频会话：

```
         SDP1:
            m=audio 30000 RTP/AVP 0
            c=IN IP4 192.0.2.1

         SDP2:
            m=audio 31000 RTP/AVP 0
            c=IN IP4 192.0.2.5
```

稍后，UAC 发出 re-INVITE（4），为音频流增加一个新编解码器，并向会话添加视频流。

```
         SDP3:
            m=audio 30000 RTP/AVP 0 3
            c=IN IP4 192.0.2.1
            m=video 30002 RTP/AVP 31
            c=IN IP4 192.0.2.1
```

在（5）中，UAS 接受音频编解码器的增加，但尚未接受视频流（它给出空 IP 地址，而不是把流设为 `inactive`，因为 `inactive` 流仍需交换 RTCP 流量）。

```
         SDP4:
            m=audio 31000 RTP/AVP 0 3
            c=IN IP4 192.0.2.5
            m=video 31002 RTP/AVP 31
            c=IN IP4 0.0.0.0
```

再稍后，UAC 发出 UPDATE 请求（6），从音频流中移除原来的音频编解码器（UAC 本来也可以用对（5）的 PRACK 来请求这一变更）。

```
         SDP5:
            m=audio 30000 RTP/AVP 3
            c=IN IP4 192.0.2.1
            m=video 30002 RTP/AVP 31
            c=IN IP4 192.0.2.1

         SDP6:
            m=audio 31000 RTP/AVP 3
            c=IN IP4 192.0.2.5
            m=video 31002 RTP/AVP 31
            c=IN IP4 0.0.0.0
```

又过了一段时间，UAS 的用户拒绝添加视频流；此外 UAS 决定回退到原来的音频编解码器。于是 UAS 发出 UPDATE 请求（8），把视频流的端口置为零，并在其 SDP 中提供原来的音频编解码器。

```
         SDP7:
            m=audio 31000 RTP/AVP 0
            c=IN IP4 192.0.2.5
            m=video 0 RTP/AVP 31
            c=IN IP4 0.0.0.0
```

UAC 在对 UPDATE 请求的 200（OK）响应（9）中接受音频编解码器的变更。

```
         SDP8:
            m=audio 30000 RTP/AVP 0
            c=IN IP4 192.0.2.1
            m=video 0 RTP/AVP 31
            c=IN IP4 192.0.2.1
```

随后 UAS 对 re-INVITE 返回 200（OK）响应（10）。注意，此 200（OK）响应之后的媒体状态与 re-INVITE 之前的媒体状态相同。

### 3.7 UAC 行为示例

图 5 给出一个竞态条件示例，其中两个 UA 最终对会话状态持有不同视图。

```
  a:sendrecv                                                  a:sendrecv
  v:inactive                                                  v:inactive

             UA1                   Proxy                   UA2

              |                      |                      |
              |----(1) INVITE SDP1-->|                      |
              |                      |----(2) INVITE SDP1-->|
              |                      |                      |
              |                      |<----(3) 183 SDP2-----| a:sendrecv
  a:sendrecv  |<----(4) 183 SDP2-----|                      | v:recvonly
  v:sendonly  |                      |                      |
              |                      |<------(5) 4xx -------|
              |                      |-------(6) ACK ------>| a:sendrecv
              |           +-(7) 4xx -|                      | v:inactive
              |           |          |<---(8) UPDATE SDP3---|
              |<---(9) UPDATE SDP3---|                      |
              |           |          |                      |
  a:sendonly  |---(10) 200 OK SDP4-->|                      |
  v:inactive  |           |          |---(11) 200 OK SDP4-->| a:recvonly
              |<-(7) 4xx -+          |                      | v:inactive
  a:sendrecv  |------(12) ACK ------>|                      |
  v:inactive  |                      |                      |

                       a: status of the audio stream
                       v: status of the video stream
```

**图 5：带竞态条件的消息流**

`a` 表示音频流状态，`v` 表示视频流状态。

在图 5 的消息流开始之前，两个 UA 所处的会话包含一条 `sendrecv` 音频流和一条 `inactive` 视频流。UA1 发出 re-INVITE（1），请求把视频流改为 `sendrecv`。

```
         SDP1:
            m=audio 20000 RTP/AVP 0
            a=sendrecv
            m=video 20002 RTP/AVP 31
            a=sendrecv
```

UA2 被配置为自动接受入向视频流，但在生成出向视频流之前要询问用户。因此 UAS2 通过返回 183（Session Progress）响应（2）把视频流设为 `recvonly`。

```
         SDP2:
            m=audio 30000 RTP/AVP 0
            a=sendrecv
            m=video 30002 RTP/AVP 31
            a=recvonly
```

被询问时，UA2 的用户选择既不要入向视频也不要出向视频。为使视频流变为 `inactive`，UA2 对 re-INVITE 返回 4xx 错误响应（5）。对该错误响应的 ACK 请求（6）由两个 UA 之间的代理生成。注意，这个错误响应撤销了已经执行的变更，因此 UA2 是一个不支持本规范的遗留 UA。

代理把 4xx 响应（7）向 UA1 转发。然而 4xx 响应（7）要经过一段时间才到达 UA1（例如响应经 UDP 发送，前几次重传丢失了）。在这段时间里，UA2 的用户决定把音频流置为保持（hold），于是 UA2 发出 UPDATE 请求（8），把音频流设为 `recvonly`；已经 `inactive` 的视频流未被修改，因此继续保持 `inactive`。

```
         SDP3:
            m=audio 30000 RTP/AVP 0
            a=recvonly
            m=video 30002 RTP/AVP 31
            a=inactive
```

代理把 UPDATE 请求（9）转发给 UA1。UPDATE 请求（9）先于此前发出的 4xx 响应（7）到达 UA1。UA1 接受 UPDATE 请求中的变更，并对它返回 200（OK）响应（10）。

```
         SDP4:
            m=audio 20000 RTP/AVP 0
            a=sendonly
            m=video 30002 RTP/AVP 31
            a=inactive
```

稍后，4xx 响应（7）终于到达 UA1。该响应使会话回到 re-INVITE 之前的状态。于是对 UA1 而言，音频流是 `sendrecv`、视频流是 `inactive`；而对 UA2 而言，音频流是 `recvonly`（视频流同样是 `inactive`）。

按本节的推荐做法，在图 5 的消息流之后，当 UA1 收到撤销已执行变更的错误响应（7）时，UA1 会生成一份 SDP 反映 re-INVITE 之前状态（即 `sendrecv` 音频与 `inactive` 视频）的 UPDATE 请求；UA2 随后可对该 UPDATE 请求返回 200（OK）响应，把音频流设为 `recvonly`，也就是 UA2 的用户所请求的状态。这样一次 UPDATE 事务即可使两个 UA 重新同步。

### 3.8 关于取消 re-INVITE 的澄清

RFC 3261 [RFC3261] 第 9.2 节规定 UAS 响应 CANCEL 请求的行为：该 UAS 应当以 487（Request Terminated）响应 INVITE 请求。按第 3.3 节的规则，若该 INVITE 请求是 re-INVITE 且其请求的变更已有部分执行，UAS 应改为返回 2xx 响应。

## 4 刷新对话的目标

以下各节讨论如何刷新对话的目标。

### 4.1 对话目标的背景与术语

按 RFC 3261 [RFC3261] 第 12 节所述，参与对话的 UA 会记录一个 SIP 或 SIPS（Session Initiation Protocol Secure）URI，用于与对端的某个特定实例通信；它称为对话的远端目标 URI（dialog's remote target URI），等于该 UA 从对端收到的请求与响应的 Contact 头部字段中所含的 URI。本文档引入与之互补的概念——对话的本地目标 URI（dialog's local target URI），定义为：UA 记录的、对端可用来与它通信的 SIP 或 SIPS URI，等于该 UA 发给对端的请求与响应的 Contact 头部字段中所含的 URI。这两个术语之所以互补，是因为在一个 UA 看来是对话远端目标 URI 的值，在另一个 UA 看来就是对话本地目标 URI，反之亦然。

### 4.2 目标刷新请求的背景

RFC 3261 [RFC3261] 第 6 节对目标刷新请求的定义如下：

> 对话内发出的目标刷新请求，定义为能够修改该对话远端目标的请求。

此外，对目标刷新请求的 2xx 响应也能更新对话的远端目标。如 RFC 3261 [RFC3261] 第 12.2 节所述，re-INVITE 属于目标刷新请求。

RFC 3261 [RFC3261] 规定了 UAS 收到目标刷新请求时的行为，以及 UAC 收到对目标刷新请求的 2xx 响应时的行为。

RFC 3261 [RFC3261] 第 12.2.2 节说：

> 当 UAS 收到目标刷新请求时，若该请求中存在 Contact 头部字段，UAS 必须把对话的远端目标 URI 替换为该字段中的 URI。

RFC 3261 [RFC3261] 第 12.2.1.2 节说：

> 当 UAC 收到对目标刷新请求的 2xx 响应时，若该响应中存在 Contact 头部字段，UAC 必须把对话的远端目标 URI 替换为该字段中的 URI。

由于 re-INVITE 事务可能持续很久，且内部可以包含其他事务，因此有必要修订这些规则。第 4.3 节给出处理目标刷新请求的新规则。注意新规则适用于任何目标刷新请求，不限于 re-INVITE。

### 4.3 目标刷新请求原子性的澄清

对话的本地目标与远端目标是一类特殊的状态信息，因为它们在对话内 UA 之间交换 SIP 消息时起着关键作用。参与对话的 UA 从远端 UA 处获知对话的远端目标，并用收到的远端目标向远端 UA 发送 SIP 请求。

对话的本地目标则是不打算拿来协商的状态信息。当 UA 改变其本地目标时（例如 UA 的 IP 地址变了），UA 只是把新的本地目标告知远端 UA（例如把自己的新 IP 地址告知远端 UA，以便远端 UA 仍能联系到自己）。UA 需要遵循本规范第 4.4、4.5、4.6 与 4.7 节规定的行为，而不是第 4.2 节讨论的 RFC 3261 [RFC3261] 所规定的行为。目标刷新请求的新行为意味着：在某些情况下，即便请求以最终错误响应应答，目标刷新请求仍可更新远端目标。也就是说，目标刷新请求不是原子的。

### 4.4 UA 在请求中更新对话的本地目标

为更新其本地目标，UA 可以发送一个目标刷新请求。若 UA 收到对该目标刷新请求的错误响应，则远端 UA 尚未更新其远端目标。

> 这使得 UAS 能够对目标刷新请求进行认证（见 RFC 3261 [RFC3261] 第 26.2 节）。

若 UA 收到对该目标刷新请求的可靠临时响应或 2xx 响应，或者在新本地目标上收到对话内请求，则远端 UA 已更新其远端目标，UA 可以认为目标刷新操作已完成。

> 即便该目标刷新请求是 re-INVITE，且对 re-INVITE 的最终响应是错误响应，UAS 也不会回退到 re-INVITE 之前的远端目标。

UA 不应使用同一个目标刷新请求既刷新目标又做会话变更，除非这些会话变更能被远端 UA 轻易接受（例如 IP 地址变更）。把目标刷新与更复杂的会话变更搭在同一请求里，会使远端 UA 难以「接受目标刷新、但拒绝会话变更」，徒增不必要的复杂度。只有当该目标刷新请求是 re-INVITE，且 UAS 支持可靠临时响应或 UPDATE 请求时，UAC 才可以在同一个 re-INVITE 中同时搭载会话变更与目标刷新。

### 4.5 UA 在响应中更新对话的本地目标

处理入向目标刷新请求的 UA，可以通过对该请求返回可靠临时响应或 2xx 响应来更新其本地目标。该响应需要在其 Contact 头部字段中包含更新后的本地目标 URI。发出该响应之后，UA 即可认为目标刷新操作已完成。

### 4.6 请求更新对话的远端目标

UA 收到一个更新远端目标的目标刷新请求之后的行为如下。

若 UA 收到的目标刷新请求已被正确认证（见 RFC 3261 [RFC3261] 第 26.2 节），UA 应当对该目标刷新请求生成可靠临时响应或 2xx 响应。若无法生成这类响应（例如 UA 不支持可靠临时响应，且生成最终响应之前需要用户输入），UA 应当使用新的远端目标向远端 UA 发送一个对话内请求（若 UA 并无其他理由需要发送请求，UAS 可以发送 UPDATE 请求）。在发出对该目标刷新请求的可靠临时响应或 2xx 响应、或发出到新远端目标的请求时，UA 必须把对话的远端目标 URI 替换为目标刷新请求中 Contact 头部字段所含的 URI。

> SIP 中的可靠临时响应由 RFC 3262 [RFC3262] 规定。本文档中，可靠临时响应指使用 RFC 3262 [RFC3262] 所定义机制的那些响应。其他规范可能定义用非 SIP 机制可靠发送临时响应的方式（例如用媒体层消息确认收到 SIP 响应）；就本文档而言，使用这类非 SIP 机制的临时响应视为不可靠响应。注意非 100 临时响应只适用于 INVITE 事务 [RFC4320]。

若 UA 没有对该目标刷新请求发出可靠临时响应、2xx 响应或到新目标的请求，而是生成了对该目标刷新请求的错误响应，则 UA 不得更新其对话的远端目标。

### 4.7 响应更新对话的远端目标

若 UA 收到对目标刷新请求的可靠临时响应或 2xx 响应，且该响应中存在 Contact 头部字段，UA 必须把对话的远端目标 URI 替换为该字段中的 URI。

若 UA 收到对目标刷新请求的不可靠临时响应，UA 不得刷新对话的远端目标。

### 4.8 竞态条件与目标刷新

SIP 通过 CSeq 头部字段提供请求之间的顺序，也就是说，几乎同时收到两个请求的 UA 能够判断哪一个更新。但 SIP 不提供响应与请求之间的顺序。例如，UA 几乎同时收到对 UPDATE 请求的 200（OK）响应和一个 UPDATE 请求时，无法知道哪一条消息是最后发出的。由于两条消息都可能刷新远端目标，UA 需要知道哪条消息最后发出，才能确定应当使用哪个远端目标。

为避免上述情形，本文档规定如下规则：若协议允许 UA 在其希望刷新本地目标的时刻使用目标刷新请求，则 UA 必须使用目标刷新请求、而不是用响应来刷新其本地目标。该规则意味着：只有当 UA 在该时刻无法使用目标刷新请求时（例如某个进行中 re-INVITE 的 UAS 不支持 UPDATE），UA 才会使用响应（即对目标刷新请求的可靠临时响应或 2xx 响应）来刷新本地目标。

### 4.9 early dialog

本节关于「哪些消息可以刷新对话目标」的规则，同样适用于由初始 INVITE 事务创建的 early dialog（早期对话）。此外，按 RFC 3261 [RFC3261] 第 13.2.2.4 节，收到对初始 INVITE 的 2xx 响应时，UAC 会重新计算对话的整个路由集，对话随之从 `early` 状态转入 `confirmed` 状态。

RFC 3261 第 12.1 节允许不可靠临时响应创建 early dialog；但按本节给出的规则，不可靠临时响应不能刷新对话的目标。因此，初始 INVITE 事务的 UAC 不会因为在一个（已建立的）early dialog 上收到带更新 Contact 值的不可靠临时响应而执行任何目标刷新。另需注意，某个 UAS 可以通过返回带不同 To tag 的额外不可靠临时响应，建立更多具有不同目标的 early dialog。

## 5 UA 丢失其 Contact

以下各节讨论 UA 在进行中的 re-INVITE 事务期间丢失其传输地址的情形。这样的 UA 会刷新对话的本地目标，使之反映新的传输地址。注意：不涉及 UA 传输地址变化的目标刷新不在本节范围内；在非 re-INVITE 事务期间丢失传输地址的 UA（例如刚发出 UPDATE 请求、尚未收到响应便丢失传输地址）同样不在本节范围内。

本节给出的规则也适用于已建立 early dialog 的初始 INVITE 请求。

### 5.1 re-INVITE 事务路由的背景

re-INVITE 按对话的路由集（route set）路由，该集合包含对话内发出的请求需要经由的全部代理服务器。对 re-INVITE 的响应按 re-INVITE 中的 Via 条目路由。

对 2xx 响应的 ACK 请求与对非 2xx 最终响应的 ACK 请求，生成方式不同。按 RFC 3261 [RFC3261] 第 14.1 与 13.2.1 节，对 2xx 响应的 ACK 请求由 UAC 核心生成，并按对话的路由集路由；按 RFC 3261 [RFC3261] 第 17.1.1.2 节，对非 2xx 最终响应的 ACK 请求由 INVITE 客户端事务生成（即由路径上的代理服务器逐跳生成），并发往与 re-INVITE 相同的传输地址。

### 5.2 UA 丢失其 Contact 的问题

在 re-INVITE 事务期间刷新对话的远端目标（见第 4.3 节）会带来一些问题，因为 re-INVITE 事务可能持续很久。如第 5.1 节所述，对 re-INVITE 的响应以及对非 2xx 最终响应的 ACK 的路由，在 re-INVITE 发出时就已固定；这些消息的路由不依赖对话的路由集，因此进行中 re-INVITE 内的目标刷新不影响它们的路由。改变了位置（即执行目标刷新）但在旧位置仍可达的 UA，仍能收到这些消息（它们会被发往旧位置）；然而旧位置已不可达的 UA 就收不到这些消息了。

以下各节描述 UA 在 re-INVITE 期间丢失传输地址时所遇到的错误。检测到其中某些错误时，遵循 RFC 3261 [RFC3261] 规则的 UA 会终止对话；对话一旦终止，UA 唯一的选择就是建立新对话。以下各节修改了 RFC 3261 [RFC3261] 对 UA 在发生特定错误时的要求，使 UA 能够从这些错误中恢复。简言之，UA 生成一个新的 re-INVITE 事务来同步双方。注意现网已有 UA 实现采用了这一行为。

### 5.3 UAS 丢失其 Contact：UAC 行为

当迁到新 Contact 且丢失旧 Contact 的 UAS 对 re-INVITE 生成非 2xx 最终响应时，它将无法收到 ACK 请求。收到该响应并因而生成 ACK 请求的实体，会遇到传输错误或超时错误；按 RFC 3261 [RFC3261] 第 8.1.3.1 节，二者分别被视为 503（Service Unavailable）响应与 408（Request Timeout）响应。若 ACK 请求的发送方是代理服务器，它通常会忽略该错误；若 ACK 请求的发送方是 UAC，按 RFC 3261 [RFC3261] 第 12.2.1.2 节，它本应（以「应当」级别）通过发送 BYE 请求终止对话。不过，由于对非 2xx 最终响应的 ACK 请求具有特殊性质，多数现有 UAC 在 ACK 请求失败时并不终止对话——这反倒是一件幸事。

接受 re-INVITE 内目标刷新的 UAC，在为最终非 2xx 响应生成 ACK 请求时，必须忽略传输错误与超时错误。此外，UAC 应当生成新的 re-INVITE，以确保双方对会话状态有一致视图。

> UAC 所忽略的这些错误也可能与目标刷新操作无关。若确实如此，第二个 re-INVITE 会失败，UAC 将终止对话——因为按上述规则，UAC 只有在接受 re-INVITE 内的目标刷新时才忽略错误。

### 5.4 UAC 丢失其 Contact：UAS 行为

当迁到新 Contact 且丢失旧 Contact 的 UAC，无法收到对 re-INVITE 的响应，因而永远不会生成 ACK 请求。

按 RFC 3261 [RFC3261] 第 16.9 节，转发响应时遇到错误的代理服务器不采取任何措施；因此转发响应的代理服务器实际上会忽略该错误。

若对话的路由集中没有代理服务器，UAS 发送非 2xx 最终响应时会遇到错误，UAS 核心会按 RFC 3261 [RFC3261] 第 17.2.1 节收到事务失败通知。多数现有 UAS 遇到该失败时并不终止对话——这同样是一件幸事。

无论对话的路由集中有无代理服务器，对 re-INVITE 生成 2xx 响应的 UAS 都永远收不到对应的 ACK 请求。按 RFC 3261 [RFC3261] 第 14.2 节，这样的 UAS 本应（以「应当」级别）通过发送 BYE 请求终止对话。

若 UAS 接受 re-INVITE 内的目标刷新，且在发出对 re-INVITE 的最终响应之后始终未收到 ACK 请求，那么当 UA 已收到 CSeq 序列号高于原 re-INVITE 的新 re-INVITE 时，UAS 不应终止对话。

### 5.5 UAC 丢失其 Contact：UAC 行为

当迁到新 Contact 且丢失旧 Contact 的 UAC，无法收到对 re-INVITE 的响应，因而永远不会生成 ACK 请求。

这样的 UAC 应当生成 CANCEL 请求取消该 re-INVITE，并使与该 re-INVITE 对应的 INVITE 客户端事务进入 `Terminated` 状态。UAC 还应当发送一个新的 re-INVITE，以确保双方对会话状态有一致视图。

> 按 RFC 3261 [RFC3261] 第 14.2 节，UAS 一旦对前一个 CSeq 序列号较低的 INVITE 请求生成了最终响应，就会接受新入向的 re-INVITE。

## 6 安全考虑

本文档不引入任何新的安全问题，只是澄清 SIP 中某些事务应当如何处理。与 re-INVITE 和 UPDATE 请求相关的安全问题在 RFC 3261 [RFC3261] 与 RFC 3311 [RFC3311] 中讨论。

特别地，为不降低某个会话的安全级别，re-INVITE 与 UPDATE 请求应当使用与创建该会话的初始 INVITE 请求相当或更强的安全机制加以保护。例如，若初始 INVITE 请求是端到端完整性保护或加密的，后续 re-INVITE 与 UPDATE 请求也应当如此。

> 译注：本规范解决 re-INVITE 的两类长期困惑。① 会话状态：UAS 只有在尚未执行任何变更时才可对 re-INVITE 回错误响应；一旦已有变更执行（含 UPDATE 事务或可靠临时响应导致的变更），应当回 2xx，并用 UPDATE 把状态改回去，而不是用错误响应「撤销」；UAC 收到撤销已执行变更的错误响应时，应当发新的 re-INVITE 或 UPDATE 同步双方。② 目标刷新：目标刷新请求不是原子的——即便最终响应是错误响应，远端目标也可能已更新；UA 必须用请求（而非响应）刷新本地目标，除非此时无法发请求；收到错误响应时不得更新远端目标，收到不可靠临时响应时不得刷新远端目标。③ UA 在 re-INVITE 期间丢失 Contact 时，通过新的 re-INVITE 事务恢复同步，而不是按 RFC 3261 直接终止对话。

---

# 第十四篇 RFC 6665 — SIP 专用事件通知（现行版本，废弃 RFC 3265）

> SIP-Specific Event Notification
> 作者：A.B. Roach（Tekelec） ｜ 类别：Standards Track ｜ 发布：2012 年 7 月 ｜ Obsoletes: RFC 3265 ｜ Updates: RFC 3261、RFC 4660
> 官方链接：<https://www.rfc-editor.org/info/rfc6665/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc6665.txt>

## 摘要

本文档描述对 RFC 3261 定义的 SIP 的一个扩展，目的是提供一个可扩展框架，使 SIP 节点能够向远端节点请求「某些事件已发生」的通知。本文档所定义的事件通知机制并非面向所有类别订阅/通知的通用基础设施。相对 [RFC3265] 的原始机制，本文档是多年实现经验之后的向后兼容改进，因此废弃 RFC 3265；同时略微更新 RFC 4660 以适配该机制的若干改动。

## 1 引言

SIP 应用常常需要获知网络另一处的事件：即时消息的传递状态、会议参与者的变化、被叫终端当前使用的业务、用户是否愿意通信、被叫正在使用的设备等。本文档的方法提供了一个「让这些事件的通知被有序传递」的框架。

> 与 [RFC3265] 一样，本文档定义的是抽象基类——它必须由其他文档（「事件包」）扩展后才能直接使用，指南见第 5 节。

### 1.1 操作概览

```
Subscriber          Notifier
    |-----SUBSCRIBE---->|     请求订阅
    |<------200---------|     接受订阅
    |<------NOTIFY------|     返回当前状态信息
    |----------200----->|     确认收到通知
    |<------NOTIFY------|     返回新的状态信息
    |----------200----->|     确认收到通知
```

订阅会过期，必须用同一 dialog 上的新 SUBSCRIBE 周期刷新。

### 1.2 文档约定

缩进段落为非规范性的激励/澄清文字；大写关键词按 [RFC2119] 与 [RFC8174] 解释（仅在全大写时）。

## 2 定义

沿用并精化 [RFC3265] 的定义：Event Package、Event Template-Package、Notification、Notifier、State Agent、Subscriber、Subscription、Subscription Migration（含义见第二篇 RFC 3265 §2 的表格，本文档另新增/明确）：

- Notifier 的订阅视图由状态图定义（见 §4.2.2）：`init → resp_wait → pending → active → terminated`；
- Dialog 复用：订阅既可以创建新的「订阅 dialog」，也可以在一个既有 dialog 内建立（"subscription within a dialog"），后者由 §4.5.2 描述。

## 3 用于事件通知的 SIP 方法

### 3.1 SUBSCRIBE

SUBSCRIBE 用于向远端节点请求当前状态与状态更新。

#### 3.1.1 订阅时长

- SUBSCRIBE 应当包含 `Expires`；订阅者需在同一 dialog 上用新的 SUBSCRIBE 周期性刷新。
- 若 SUBSCRIBE 请求中没有 Expires，其隐含默认值必须由所使用的事件包定义（[RFC3265] 原文为 MAY 语义，此处收紧）。
- 对 SUBSCRIBE 的 200 类响应必须包含 Expires；响应中的时长可以更短，但不得长于请求中的值；并明确允许通知者把时长缩短到 0。响应中的那个时长定义订阅的实际时长。
- Contact 上的 `expires` 参数对 SUBSCRIBE 无语义，明确不等价于 Expires 头部。
- 推论：Expires 为 0 的 SUBSCRIBE 即「针对匹配订阅的退订请求」；此外它还会触发一次状态抓取（见 §4.4.3）。
- 通知者也可以取消订阅（例如所订阅的资源已不可用），细节见 §4.2.2。

#### 3.1.2 所订阅事件与事件类的标识

由 Request-URI + Event 头部 +（可选）消息体三者共同标识。订阅者必须在 SUBSCRIBE 中恰好包含一个 `Event`，其中的 token 对应一个已在 IANA 注册的事件包；`Event` 可以带 `id` 参数（不透明令牌，用于标识 dialog 内的具体订阅，只在单个 dialog 范围内有效）。

#### 3.1.3 其他 SUBSCRIBE 头部取值

SUBSCRIBE 可以包含 `Accept`，指示后续 NOTIFY 允许的体格式；事件包必须定义「无 Accept」时的行为（通常为单一默认体类型）。

### 3.2 NOTIFY

NOTIFY 用于承载状态信息。NOTIFY 的 `Event` 必须含单个事件包名，且必须与对应 SUBSCRIBE 的 Event 匹配。若存在消息体，其格式必须是相应 SUBSCRIBE 的 `Accept` 所列之一（无 Accept 时按事件包定义的默认类型）；体内容是「所订阅资源的状态」或「指向该状态的 URI」（见 §5.4.13）。

## 4 节点行为

### 4.1 订阅者行为

#### 4.1.1 检测对 SIP 事件的支持

通过 Allow/Supported/Require/`Allow-Events` 等组合检测（详见原文）。

#### 4.1.2 创建与维护订阅

- 4.1.2.1 请求订阅：SUBSCRIBE 是创建 dialog 的方法。200 类表示订阅被接受、会立即发出 NOTIFY，且表明该用户被授权订阅所请求资源；202 仅表示已理解，授权可能有也可能没有。非 200 类最终响应表示未创建订阅与 dialog，也不会发出后续 NOTIFY；除 489（Bad Event）之外，各非 200 类的含义与处理同 [RFC3261]。
  > 为清晰起见：若 SUBSCRIBE 含 `Accept`，但其中没有任何通知者能在 NOTIFY 中生成的媒体类型，正确的错误响应是 406（Not Acceptable）。
- 4.1.2.2 刷新订阅：到期前任何时刻都可以在同一 dialog 上再发 SUBSCRIBE 刷新。若刷新收到 404、405、410、416、480–485、489、501 或 604，订阅者必须认为订阅已终止（错误码对 dialog 及 dialog 内 usage 的影响另见 [RFC5057]）；若要重新订阅，须构造不相关的初始 SUBSCRIBE（新的 Call-ID 与新的唯一 From tag）。
若刷新因上述之外的其他错误码失败，则原订阅在「最近一次成功 SUBSCRIBE 事务协商出的 Expires」或「NOTIFY 的 Subscription-State 的 expires 参数」之内仍视为有效。
  **刷新时，订阅者发送 SUBSCRIBE 就启动 Timer N（值为 64\*T1）；若 Timer N 在收到 NOTIFY 之前到期，订阅者认为订阅已终止。若收到一个表明「不会生成 NOTIFY」的成功响应（例如 [RFC5839] 定义的 204），则必须取消 Timer N。**
- 4.1.2.3 退订：与刷新相同，只是 Expires 置 0；成功的退订也会触发一次最终 NOTIFY。该最终 NOTIFY 可能含也可能不含资源状态，订阅者必须准备好处理两种情况。
- 4.1.2.4 订阅创建的确认：订阅者会期望从每个处理了成功订阅/刷新的节点收到 NOTIFY。为确保订阅者不会无限等待，订阅者在发送 SUBSCRIBE 时启动 Timer N（64\*T1）；若 Timer N 在收到 NOTIFY 之前到期，订阅者认为订阅失败并清理相关状态。在第一封 NOTIFY 到达之前，订阅者应认为资源处于「中性状态」；定义事件包的文档必须为其应用定义该中性状态（见 §5.4.7）。由于可能乱序与分叉，订阅者必须准备好在 SUBSCRIBE 事务完成之前就收到 NOTIFY。

#### 4.1.3 接收并处理状态信息

- 收到 NOTIFY 时，订阅者应检查它是否匹配自己至少一个未决订阅；若不匹配，必须返回 481（Subscription does not exist）（除非有 More appropriate 的 4xx/5xx 响应）。创建新 dialog usage 的订阅的匹配规则见 §4.4.1；在既有 dialog 内创建的订阅，「同 dialog 且 Event 匹配」即为匹配。
- 若 `Event` 指明的事件包不被支持，订阅者会以 489（Bad Event）应答。
- 为防止事件伪造，NOTIFY 应当使用任何已定义的 SIP 认证机制加以认证（如 [RFC3261] §22.2、§23）。
- NOTIFY 必须包含 `Subscription-State`，取值与含义：

| 取值 | 含义 | expires | retry-after / reason |
|------|------|---------|---------------------|
| `active` | 订阅已被接受且（一般）已授权 | 若有，订阅者应当以其为权威订阅时长并相应调整 | 均无语义 |
| `pending` | 通知者已收到订阅，但当前政策信息不足以授予或拒绝 | 若有，应当作为权威时长 | 均无语义；订阅者无需进一步动作 |
| `terminated` | 订阅已终止 | 无语义——通知者不应带 expires，订阅者若收到必须忽略 | 见下方 reason 码 |

`terminated` 的 reason 码（本规范定义，其他规范可新增）：

| reason | 含义与订阅者动作 |
|--------|-----------------|
| `deactivated` | 订阅已终止，但订阅者应当立即用新订阅重试。主要用途之一是允许订阅在节点间迁移。retry-after 无语义 |
| `probation` | 订阅已终止，客户端应当在稍后某时重试（前提是其时资源状态仍相关）。若有 retry-after，应当至少等待该秒数 |
| `rejected` | 因授权政策变化而终止，客户端不应重新订阅。retry-after 无语义 |
| `timeout` | 因未在到期前刷新而终止，客户端可以立即重新订阅。retry-after 无语义；该码也与「轮询资源状态」相关联（§4.4.3） |
| `giveup` | 通知者无法及时取得授权而终止。若有 retry-after，应当至少等待该秒数；否则可以立即重试（但很可能又被置回 pending） |
| `noresource` | 所监控的资源状态已不存在而终止，客户端不应重新订阅。retry-after 无语义 |
| `invariant` | 资源状态在可预见的未来保证不变而终止（例如订阅固话的位置信息）。建议通知者附带一个很大的 retry-after（例如 31536000，即一年），以防旧 RFC 3265 客户端反复订阅；客户端在收到 `invariant` 后不应尝试重新订阅，无论有无 retry-after 及其取值 |

- 通知被视为可接受后，订阅者应当返回 200。一般预期 NOTIFY 的响应不含消息体，但若 NOTIFY 请求含 `Accept`，响应也可以含体。
- 任何情况下 NOTIFY 事务都不得持续超过自动处理所需的时间；特别是订阅者不得等待用户响应后才对 NOTIFY 回最终响应。

#### 4.1.4 SUBSCRIBE 请求的分叉

按 [RFC3261] 代理 non-INVITE 的规则，成功的 SUBSCRIBE 只会收到一个 200 类响应；但由于分叉，该订阅可能已被多个节点接受。因此订阅者必须准备好接收 `From` tag 与 SUBSCRIBE 200 响应中收到的 `To` tag 不同的 NOTIFY。

### 4.2 通知者行为

#### 4.2.1 订阅的建立与维护

- 4.2.1.1 初始 SUBSCRIBE 事务处理：包括合法性检查、匹配既有 dialog/订阅、创建订阅状态、授权检查、回 200/202/错误码等（详见原文）。
- 4.2.1.2 订阅创建/刷新的确认：当 SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并向订阅者发送一个 NOTIFY。
- 4.2.1.3 SUBSCRIBE 的认证/授权。
- 4.2.1.4 订阅的刷新。

#### 4.2.2 向订阅者发送状态信息

通知者的订阅视图状态图：

```
                         +-------------+
                         |    init     |
                         +-------------+
                                |
                          Receive SUBSCRIBE,
                          Send NOTIFY
                                |
                                V          NOTIFY failure,
                         +-------------+   subscription expires,
            +------------|  resp_wait  |-- or terminated ----+
            |            +-------------+   per local policy  |
      Policy grants                |                          |
      permission                   V                          V
            |            +-------------+             +-------------+
            |            |   pending   |-------------| terminated  |
            |            +-------------+  NOTIFY fail +-------------+
            |                   |                       A |
            |            Policy changed to              | |
            |            grant permission               | |
            |                   V                       | |
            +----------->+-------------+                | |
                         |   active    |----------------+-+
                         +-------------+  NOTIFY fail / expires / terminated
```

规范性要点：

- SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY。被订阅状态发生变化时，通知者应当立即构造并发送 NOTIFY——除非该状态变化是由一次 NOTIFY 事务失败造成的；该 NOTIFY 的发送同样受授权、本地政策与节流（throttling）考虑约束。
- 若 NOTIFY 因 SIP Timer F（事务超时）而失败，通知者应当移除该订阅。
  > 这样可以避免向已崩溃或已离开网络的订阅者继续发送状态。这类报文会按 [RFC3261] 的重传算法被发送多次，若没有客户端来确认，继续服务它们会给网络带来不必要压力。客户端重启或网络恢复后，会发出 SUBSCRIBE 刷新可能已过期的状态，从而在所有相关节点重新安装订阅。
- 若 NOTIFY 事务因收到 404、405、410、416、480–485、489、501 或 604 而失败，通知者必须移除对应订阅（另见 [RFC5057]）。
  > NOTIFY 的错误响应通常意味着订阅者或路上某个代理出了问题。若错在订阅者，最合理的是让它在处理完错误后自行重新订阅；若错在代理，周期性的 SUBSCRIBE 刷新会在网络恢复后重新安装订阅状态。
- NOTIFY 必须含 `Subscription-State`，取值为 `active`、`pending` 或 `terminated`（语义见 §4.1.3 表）。

#### 4.2.3 PINT 兼容性

（原 [RFC3265] §3.3.8 的 PSTN/Internet 互通兼容说明，保留为兼容性注记。）

### 4.3 代理行为

代理按 [RFC3261] 处理 SUBSCRIBE（non-INVITE 事务）与 NOTIFY；订阅 dialog 的处理规则与普通 dialog 相同，代理不需要理解事件包。

### 4.4 共同行为

- 4.4.1 Dialog 的创建与终止：订阅通常创建自己的 dialog usage；同一 dialog 内可以承载多个订阅 usage，其匹配规则与终止规则在本节定义。
- 4.4.2 通知者迁移（Notifier Migration）：迁移通过 `deactivated` 实现——原通知者以 `Subscription-State: terminated; reason=deactivated` 结束旧订阅，订阅者随即向新通知者建立新订阅。
- 4.4.3 轮询资源状态（Polling）：Expires 为 0 的 SUBSCRIBE 可用于一次性抓取状态（服务器回一份 `terminated; reason=timeout` 的 NOTIFY），而不会真正建立长期订阅。
- 4.4.4 `Allow-Events` 头部字段的用法：用于表明该 UA 所支持的事件包列表。

### 4.5 把订阅定向到设备

- 4.5.1 用 GRUU 路由到设备（[RFC5627]）：把 SUBSCRIBE 的 Request-URI 设为某设备的 GRUU，即可订阅该设备实例而非整个 AOR。
- 4.5.2 共享 dialog（Sharing Dialogs）：允许在一个既有 dialog 内建立订阅 usage。

### 4.6 针对 SUBSCRIBE 与 NOTIFY 事务的 CANCEL

（明确 SUBSCRIBE 可以 CANCEL、NOTIFY 一般不 CANCEL 的规则。）

## 5 事件包

§5 是「抽象基类」的核心：5.1 适用性、5.2 事件模板包、5.3 应承载多少状态（5.3.1 完整状态 / 5.3.2 状态增量），以及 §5.4 事件包必须规定的 13 项职责：事件包名、包参数、SUBSCRIBE 请求体、订阅时长、NOTIFY 请求体、通知者对 SUBSCRIBE 的处理、通知者生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉请求的处理、通知速率、状态聚合、示例、用 URI 获取状态。

> 与 [RFC3265] 相比，§5.4.11 由「State Agents」改为更一般的 State Aggregation（状态聚合），并明确事件包必须说明是否允许一个通知者代表多个资源聚合状态。

## 6 安全考虑

分节讨论：6.1 访问控制（订阅会泄露资源状态，必须做授权）、6.2 通知者的隐私机制、6.3 拒绝服务攻击（订阅风暴、NOTIFY 风暴）、6.4 重放攻击、6.5 中间人攻击、6.6 机密性。要点：NOTIFY 应当被认证以防事件伪造；订阅本身是一种隐私泄露渠道，事件包必须说明其隐私模型；通知速率本身可能泄露用户行为。

## 7 IANA 考虑

- 更新 Event Package 注册表的注册流程与模板（保留 [RFC3265] 的结构，并明确必须记录的内容：事件包名、负责人、邮件列表、已定义头部、事件特定响应码、`Subscription-State` 的 reason 取值等）；
- 注册头部字段 `Event`、`Subscription-State`、`Allow-Events`（并沿用 [RFC3265] 中 `Allow-Events` 的紧凑形式 `u`）；
- 注册响应码 489（Bad Event）；
- 为 `Subscription-State` 定义并登记 reason 取值：`deactivated`、`probation`、`rejected`、`timeout`、`giveup`、`noresource`，并新增 `invariant`。

## 8 语法（ABNF）

本节描述 SIP 事件通知所需的语法扩展；语义见第 4 节。形式语法定义采用 [RFC3261] 所用的 ABNF 格式，并引用其中定义的元素。

### 8.1 新方法

本文档新增两个 SIP 方法：SUBSCRIBE 与 NOTIFY，均加入 SIP 消息文法中 `Method` 元素的定义。与其他 SIP 方法名一样，方法名大小写敏感。SUBSCRIBE 用于请求在稍后时间对某个事件或某组事件作异步通知；NOTIFY 用于通知 SIP 节点「此前 SUBSCRIBE 所请求的事件已发生」，并可携带该事件的进一步细节。

### 8.2 新头部字段

`Event` 加入 SIP 消息文法中 `message-header field` 元素的定义。为把 NOTIFY 请求与 SUBSCRIBE 请求匹配，`Event` 头部字段的事件类型部分按字节比较，`id` 参数 token（若存在）也按字节比较；带 `id` 参数的 `Event` 绝不匹配不带 `id` 参数的 `Event`；比较时不考虑其他参数。SUBSCRIBE 响应按 [RFC3261] 的事务处理规则匹配。例如 `Event: foo; id=1234` 匹配 `Event: foo; param=abcd; id=1234`，但不匹配 `Event: foo`（`id` 不匹配），也不匹配 `Event: Foo; id=1234`（事件部分不匹配）。本文档不定义 event-type 的取值，取值由各事件包定义，且必须在 IANA 注册。每个 `Event` 头部字段必须恰好列出一个事件类型，禁止一条消息列出多个事件。`Event` 头部字段只定义为用于 SUBSCRIBE、NOTIFY 请求以及其定义显式要求使用该头部的其他请求；不得出现在任何其他 SIP 请求中，也不得出现在响应中。

`Allow-Events` 加入 `general-header field` 元素的定义（用法见 §4.4.4）。只要其内容符合 §4.4.4 所述行为，UA 可以在任何请求或响应中包含该头部字段。

`Subscription-State` 加入 `request-header` 元素的定义（用法见 §4.1.3），只定义为用于 NOTIFY 请求，不得出现在其他 SIP 请求或响应中。

### 8.3 新响应码

- 202（Accepted）：仅为历史原因加入 `Success` 头部字段定义。本文档不规定 202 与 SUBSCRIBE 或 NOTIFY 方法配合使用；早期版本的 SIP 事件框架曾赋予 202 特定含义。由于分叉情形下的响应处理，对 SUBSCRIBE 的 202 响应可能被代理吸收，UAC 无法保证收到它；而且 202 与 200 在实际处理上并无差别（订阅被处理后都会发送 NOTIFY，并由 NOTIFY 传达正确状态），SIP 互操作测试还发现各实现把 202 与 200 区别对待，导致不兼容。因此 202 响应被弃用，以明确二者没有差别、不应对 202 作不同于 200 的处理。符合本规范的实现必须把收到的 202 响应当作 200 响应处理，且不得对 SUBSCRIBE 或 NOTIFY 请求生成 202 响应码。本文档同时更新 [RFC4660]：符合本文档的实现不得对 SUBSCRIBE 请求发送 202 响应，而应改发其他成功响应（例如 200）。
- 489（Bad Event）：加入 `Client-Error` 头部字段定义，用于表示服务器不理解 `Event` 头部字段所指明的事件包。

### 8.4 ABNF 定义（原文原样）

以下为新增与修改语法元素的 ABNF [RFC5234] 定义；记法同 [RFC3261]，本节未定义的元素按 SIP 及其引用文档中的定义。

```
SUBSCRIBEm        = %x53.55.42.53.43.52.49.42.45 ; SUBSCRIBE in caps
NOTIFYm           = %x4E.4F.54.49.46.59 ; NOTIFY in caps
extension-method  = SUBSCRIBEm / NOTIFYm / token

Event             =  ( "Event" / "o" ) HCOLON event-type
                     *( SEMI event-param )
event-type        =  event-package *( "." event-template )
event-package     =  token-nodot
event-template    =  token-nodot
token-nodot       =  1*( alphanum / "-"  / "!" / "%" / "*"
                         / "_" / "+" / "`" / "'" / "~" )

; The use of the "id" parameter is deprecated; it is included
; for backwards-compatibility purposes only.

event-param       =  generic-param / ( "id" EQUAL token )

Allow-Events      =  ( "Allow-Events" / "u" ) HCOLON event-type
                     *(COMMA event-type)

Subscription-State   = "Subscription-State" HCOLON substate-value
                       *( SEMI subexp-params )
substate-value       = "active" / "pending" / "terminated"
                       / extension-substate
extension-substate   = token
subexp-params        =   ("reason" EQUAL event-reason-value)
                       / ("expires" EQUAL delta-seconds)
                       / ("retry-after" EQUAL delta-seconds)
                       / generic-param
event-reason-value   =   "deactivated"
                       / "probation"
                       / "rejected"
                       / "timeout"
                       / "giveup"
                       / "noresource"
                       / "invariant"
                       / event-reason-extension
event-reason-extension = token
```

## 附录 B 相对 RFC 3265 的变更（Changes from RFC 3265）

本附录列出修订 RFC 3265 时处理的 27 项议题，按编校说明压缩为条目清单：

- Bug 666：澄清 `expires=xxx` 与 `terminated` 状态的合用；Bug 667：澄清取消订阅/轮询的 reason code；Bug 669：澄清订阅时长请求可能被 `expires=0` 的 NOTIFY 应答；Bug 670：澄清对话状态机；Bug 671：澄清基于超时的订阅移除；Bug 672：NOTIFY 必须带 `expires`；Bug 673：澄清 INVITE 481 响应的影响；Bug 677：修正 SUBSCRIBE 响应匹配的文字错误；Bug 695：明确相应情形下的应答；Bug 696：澄清订阅状态机；Bug 697：澄清取消订阅行为；Bug 699：明确 NOTIFY 与 SUBSCRIBE 是目标刷新请求；Bug 722：修正 423 原因短语文字不一致；Bug 741：给出何时不应包含某字段的指导；Bug 744：明确 5xx 响应会终止订阅；Bug 752：修正分叉请求的检测；Bug 773：reason code 需要 IANA 注册表；Bug 774：新增终止订阅的 reason 值。
- 其余结构性变更：澄清 NOTIFY 中 `Route`/`Record-Route` 的处理（B.19）、取消隐式订阅（B.20）、弃用对话复用（B.21）、统一对话创建规则（B.22）、重构行为章节（B.23）、澄清事件包必须具备的章节（B.24）、使 CANCEL 处理更明确（B.25）、移除「State Agent」术语（B.26），以及杂项修订（B.27）。

## 与 RFC 3265 的主要差异（要点归纳）

| 方面 | RFC 3265 | RFC 6665 |
|------|----------|----------|
| 无 Expires 时的默认 | 由事件包定义（表述较弱） | 必须由事件包定义 |
| 通知者缩短时长 | 允许 | 明确允许缩短到 0 |
| 刷新失败的处理 | 481 表示订阅已终止 | 列出完整的错误码集合（404/405/410/416/480–485/489/501/604）→ 必须视为终止，并引入 [RFC5057] |
| Timer N | 无 | **新增 Timer N = 64\*T1**，用于订阅建立/刷新的 NOTIFY 等待；收到「不会有 NOTIFY」的成功响应（如 204）时必须取消 |
| reason 码 | deactivated/probation/rejected/timeout/giveup/noresource | 新增 invariant，并明确各码与 retry-after 的语义关系 |
| 退订的最终 NOTIFY | 会触发 | 明确可能含也可能不含状态，订阅者两者都要能处理 |
| 状态代理 | State Agents 一节 | 改为更一般的 State Aggregation |
| 设备定向订阅 | 无 | 新增 §4.5（GRUU 路由、dialog 共享） |

> 译注：presence、message-summary、dialog-info、conference 等所有事件包都建立在本文档之上。三条最容易做错的地方：① 200 之后必须立刻发 NOTIFY（通知者侧）与发出 SUBSCRIBE 就启动 Timer N=64×T1（订阅者侧）；②`Subscription-State: terminated` 时不得带 expires，且必须按 reason 决定重试行为（尤其 `invariant` 一律不重试）；③刷新失败必须按错误码集合判定订阅终止，而不是只看 481。

---

# 第十五篇 RFC 6878 — SIP "Priority" 头部字段的 IANA 注册表

> IANA Registry for the Session Initiation Protocol (SIP) "Priority" Header Field
> 作者：A. B. Roach（Mozilla） ｜ 类别：Standards Track ｜ 发布：2013 年 3 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc6878/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc6878.txt>

## 摘要

本文档定义一个新的 IANA 注册表，用于登记为 SIP `Priority` 头部字段所定义的各个取值。它更新 RFC 3261。

## 1 引言

`Priority` 头部字段定义于 [RFC3261] 第 20.26 节。该字段的写法本身已经明确允许在最初规定的取值之外创建新取值；然而一直未为其建立注册表。本文档即为这些取值建立 IANA 注册表。

## 2 IANA 考虑

本文档在 "Session Initiation Protocol (SIP) Parameters" 注册页下新增子注册表 "Priority Header Field Values"，其格式与初始取值如下：

| Priority | Reference |
|----------|-----------|
| non-urgent | RFC 3261 |
| normal | RFC 3261 |
| urgent | RFC 3261 |
| emergency | RFC 3261 |

该注册表的取值注册政策为 [RFC5226] 定义的 "IETF Review"（IETF 评审）。之所以选择这一相对更重的政策（而非更轻量的政策），是因为新取值所关联的语义可能带来架构层面的影响。

> 打算新增 Priority 取值的努力，应当先考虑：使用 SIP Resource-Priority [RFC4412]，甚至改用另一个协议，是否更能满足其需求。

## 3 安全考虑

本文档对 SIP 协议的安全性没有任何影响，其目的纯属行政性质。

> 译注：`Priority` 只有四个已注册值，任何新值都需要走 IETF Review，因此在互操作设计中不要私自定义 Priority 取值；若真正的需求是「优先接入网络资源/抢占」，应改用 RFC 4412 的 `Resource-Priority` 头部，而不是 `Priority`。另需注意 RFC 3261 §20.26 已声明：`Priority` 不影响路由器包转发优先级或 PSTN 网关电路接入，且 `emergency` 建议仅在生命财产处于迫在眉睫危险时使用。

---

# 第十六篇 RFC 7462 — SIP Alert-Info 头部字段的 URN

> URNs for the Alert-Info Header Field of the Session Initiation Protocol (SIP)
> 编辑：L. Liess（Deutsche Telekom）、A. Johnston（Avaya）、D. Worley（Ariadne）、P. Kyzivat（Huawei）、R. Jesske（Deutsche Telekom） ｜ 类别：Standards Track ｜ 发布：2015 年 3 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc7462/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc7462.txt>

## 摘要

SIP 支持通过 `Alert-Info` 头部字段为用户在被呼叫时提供一个「某种特定渲染（铃声或回铃音）的引用」。然而该引用（通常是一个 URL）只指向某个具有特定渲染属性的具体网络资源，目前并没有一套标准标识符用来描述「呼叫情形（alerting situation）的语义」或「提示信号的特征」，而不绑定到某个具体渲染。为克服这些限制并支持新业务，本规范定义了一族用于 `Alert-Info`（及具有类似需求的场合）的新 URN。

本规范规范性地更新定义 SIP 的 RFC 3261：它改变了 Alert-Info 的用法——额外允许其出现在对 INVITE 的非 100 临时响应中，并允许代理修改 Alert-Info。

## 1 引言

现状问题：`Alert-Info` 中的 URL 指向的是一个特定资源（某个音频文件），而不是语义。要表达「这是内线呼叫」「这是呼叫等待」「这是高优先级」这类含义，只能为每种情形准备一个 URL 并保证终端能取到它——无法跨域、跨设备复用。本规范引入 `urn:alert:...` 形式的分层命名空间，让信令传达「特征」而非「文件」，终端据此从本地资源库中选择渲染方式。

> 术语与缩写：PBX（用户交换分机）、alertee（被提示的用户）、alerting signal（提示信号，含 ring tone 与 ringback tone）、rendering（渲染，即提示信号的具体表现）等，见原文 §1 定义列表。

## 2 需求语言（Requirements Language）

规范性关键词按 [RFC2141]、[RFC2119] 与 [RFC8174] 解释（仅在全大写时适用）。

## 3 术语（Terminology）

本文定义 alert-identifier、alert-category、alert-indication 等 URN 结构术语（见 §7）。

## 4 对 RFC 3261 的更新

### 4.1 允许 Alert-Info 出现在临时响应中

本规范改变 RFC 3261 中 Alert-Info 的用法：额外允许它出现在对 INVITE 的任何非 100 临时响应中。

此前 Alert-Info 只允许出现在 180（Ringing）中。但电话实践中，由其他 SIP 临时响应表示的情形（例如 181（Call Is Being Forwarded）、182（Call Is Being Queued））常常也用音调提示；扩展 Alert-Info 的适用范围使这种电话实践可以在 SIP 中实现。

为支持该变更，下列段落替换 RFC 3261 §20.4 的第一段：

> 当出现在 INVITE 请求中时，Alert-Info 为用户代理服务器（UAS）指定一个替代铃声；当出现在非 100 的临时响应中时，Alert-Info 为用户代理客户端（UAC）指定一个替代回铃音。典型用法是由代理插入该头部字段以提供「区分振铃（distinctive ring）」特性。

### 4.2 代理可以修改 Alert-Info

SIP 代理可以在 SIP 请求或非 100 临时响应中，添加或删除 Alert-Info 头部字段，也可以添加或删除 Alert-Info 头部字段值。

## 5 需求

本节列出对「alerting indication（提示指示）」机制的需求 REQ-1 ～ REQ-15（原文逐条编号），核心包括：允许 UA 与代理在 Alert-Info 中携带描述呼叫情形或渲染特征的指示；指示可被终端映射到本地资源；能与既有 URL 用法共存；可扩展；能表达服务类型、来源、优先级、时长、延迟与地区等特征；不要求下载资源（避免隐私与延迟问题）等。

## 6 用例

- 6.1 PBX 铃声：6.1.1 普通；6.1.2 外部来电；6.1.3 内部来电；6.1.4 优先级；6.1.5 短铃；6.1.6 延迟振铃。
- 6.2 业务音：6.2.1 呼叫等待；6.2.2 前转；6.2.3 转移取回；6.2.4 自动回拨；6.2.5 保留取回。
- 6.3 面向 PSTN 的国家特定回铃音指示（同一音在不同国家含义不同，故用 locale 类别表达）。

## 7 "alert" NID 的 URN 规范（核心）

按 [RFC2141] 与 [RFC3406] 给出 "alert" URN 命名空间标识符（NID）的注册模板：

- Namespace ID：`alert`
- 注册信息：Registration version 1；Registration date 2014-12-10；注册组织：IETF RAI（Real-time Applications and Infrastructure）区；指定联系人：RAI Area Director（rai-ads@ietf.org）。
- 语法结构声明：`alert` URN 的命名空间特定串（NSS）称为 `<alert-identifier>`，具有分层结构：`alert` 之后第一个冒号分隔部分是 `<alert-category>`，其右侧各部分是 `<alert-ind-part>`，共同构成 `<alert-indication>`。一般形式：

  ```
  urn:alert:<alert-category>:<alert-indication>
  ```

- 本文档定义的 `<alert-category>` 有六个：`service`、`priority`、`source`、`duration`、`delay`、`locale`；该集合未来可通过标准化或私有方式扩展。各 category 描述提示信号的不同特征。
- 本文定义的任何 `alert` URN，语法上都适用于铃声与回铃音，可用于 SIP INVITE 请求，也可用于除 100 之外的临时 1xx 响应。
- ABNF（[RFC5234]，按约定保留原样）：

```
alert-URN         = "urn:alert:" alert-identifier
alert-identifier  = alert-category ":" alert-indication
alert-category    = alert-name
alert-indication  = alert-ind-part *(":" alert-ind-part)
alert-ind-part    = alert-name
alert-name        = alert-label / private-name
private-name      = alert-label "@" provider
provider          = alert-label
alert-label       = let-dig [ *let-dig-hyp let-dig ]
let-dig-hyp       = let-dig / "-"
let-dig           = ALPHA / DIGIT
```

## 8 "alert" URN 取值（"alert" URN Values）

`Alert-Info` 头部字段值可以是 URL（既有）或 URN（本规范新增）。当同时给出多个值时，UA 按 §11 的优先级规则处理；一个 URN 可以与其他 URN 或 URL 并存。

## 9 IANA 考虑

### 9.1 URN 命名空间标识符 "alert"

按上述模板注册 `alert` NID。

### 9.2 "Alert URN Identifiers" 注册表

建立该注册表（Policy：Specification Required），并给出初始注册（六个 alert-category 及其 alert-identifier）：

9.2.1.1 `service`（当通话另一方被启动了某个特定电话业务时，其值不等于 normal）

| `<alert-category>/<alert-identifier>` | Reference | 描述 |
|---|---|---|
| `service` | RFC 7462 | 本次呼叫使用了某个特定电话业务 |
| `service:normal` | RFC 7462 | 普通铃/回铃渲染（默认值） |
| `service:call-waiting` | RFC 7462 | 通话另一方启动了呼叫等待 |
| `service:forward` | RFC 7462 | 呼叫已被前转 |
| `service:recall:callback` | RFC 7462 | 因自动回拨而取回 |
| `service:recall:hold` | RFC 7462 | 因呼叫保留而取回 |
| `service:recall:transfer` | RFC 7462 | 因呼叫转移而取回 |

9.2.1.2 `source`（提供通话另一方用户的分类信息）

| 标识 | Reference | 描述 |
|---|---|---|
| `source` | RFC 7462 | 对端用户的分类 |
| `source:unclassified` | RFC 7462 | 未分类的铃/回铃渲染（默认值） |
| `source:internal` | RFC 7462 | 对端用户属于本企业/PBX 系统内部 |
| `source:external` | RFC 7462 | 对端用户属于企业/PBX 系统外部 |
| `source:friend` | RFC 7462 | 对端用户是朋友 |
| `source:family` | RFC 7462 | 对端用户是家人 |

9.2.1.3 `priority`（被提示用户应给予本次呼叫的优先级）

| 标识 | Reference | 描述 |
|---|---|---|
| `priority` | RFC 7462 | 呼叫优先级 |
| `priority:normal` | RFC 7462 | 普通渲染（默认值） |
| `priority:low` | RFC 7462 | 低优先级呼叫 |
| `priority:high` | RFC 7462 | 高优先级呼叫 |

9.2.1.4 `duration`（提示信号相对默认信号的时长）

| 标识 | Reference | 描述 |
|---|---|---|
| `duration` | RFC 7462 | 提示信号时长 |
| `duration:normal` | RFC 7462 | 普通渲染（默认值） |
| `duration:short` | RFC 7462 | 比正常更短 |
| `duration:long` | RFC 7462 | 比正常更长 |

9.2.1.5 `delay`（提示信号的呈现是否相对默认流程延迟，见 §6.1.6）

| 标识 | Reference | 描述 |
|---|---|---|
| `delay` | RFC 7462 | 渲染延迟 |
| `delay:none` | RFC 7462 | 立即提示（默认值） |
| `delay:yes` | RFC 7462 | 延迟提示 |

9.2.1.6 `locale`：描述与地域相关的渲染惯例（同一音在不同国家含义不同），取值遵循语言/地区标识约定，详见原文该节。

## 10 扩展规则

### 10.1 一般扩展规则

`alert` URN 集合是可扩展的：顶层扩展创建新的 `<alert-category>`（表示一个新的提示特征）；第二层扩展为既有 category 创建新的 `<alert-indication>` 取值；第三层扩展对既有（单层 ind-part 的）indication 再细分；依此类推（原则上可无限细分，但本文的标准 URN 大多只有一层细分、少数两层）。

扩展（无论标准还是私有）必须符合下列原则：

1. 新的 `<alert-category>` 与所有既有 category 相互独立：新 category 中的任一 identifier 与既有任一 category 中的任一 identifier 组合，都必须存在「该组合可被有意义地应用」的呼叫场景。
2. 含多于一个 `<alert-ind-part>` 的新 identifier，是其父 identifier 的语义细化——父即「删去最后一个 ind-part」所得。新 identifier 的父，应是「其含义包含新 identifier 所有可有意义应用的呼叫」之中最具体的那个既有 identifier。
3. 新 identifier 与其兄弟 identifier（仅最后一个 ind-part 不同）不得有语义重叠：即不存在两者都能被有意义地应用同一呼叫。
4. 定义新的标准 `alert` URN 的流程见 §9.2（必须注册一份公开可用的规范）；通过私有扩展机制定义的流程见 §10.2。

### 10.2 私有扩展规则

`<private-name>` 语法用于创建不与 IANA 注册的私有扩展，形式为 `<alert-label> "@" <provider>`，其中 alert-label 与 provider 都使用普通 ASCII DNS 标签语法。把 `<private-name>` 用作 `<alert-category>` 或某个 `<alert-ind-part>` 即可生成私有扩展 URN：

- 用作 `<alert-category>`：该 category 描述的提示特征由该组织定义；
- 用作第一个 `<alert-ind-part>`：该组织为标准化 category 定义一个替代取值；
- 用作第二个或更后的 `<alert-ind-part>`：该组织定义「把该 private-name（及其后的 ind-part）删去后所得较短 URN 的一个子集」的含义。

### 10.3 示例

原文给出四类示例：10.3.1 对既有 URN 取子集；10.3.2 在某 category 内新增取值；10.3.3 新增一个 category；10.3.4 对私有扩展 URN 取子集。

## 11 "alert" URN 的组合

- 11.1 优先级规则：当一条消息同时给出多个 URN（或 URN 与 URL）时，UA 按「更具体的优先于更泛的」「同一 category 内不重叠」「未识别的取值可被忽略并回落到默认渲染」等规则选择实际渲染；给出规范的冲突消解次序。
- 11.2 多模态信号（Multi-mode Signals）：一次提示可能同时包含听觉与视觉（或多种）通道，规则说明如何为不同模态选择/组合 URN。

## 12 处理 URN 组合的非规范算法

§12.1 算法描述 + §12.2 四个示例（Example 1–4）：给出一套可供实现参考的、按 category 逐项匹配并回落到默认渲染的算法流程与推演示例（非规范性）。

## 13 用户代理行为（User Agent Behaviour）

SIP UA 可以在 SIP 请求或非 100 的 1xx 临时响应中，向 Alert-Info 头部字段添加一个或多个 URN，以提供关于呼叫或所提供业务的附加信息。

UA 收到含 Alert-Info URN 组合的 INVITE 请求或临时响应时，尝试把收到的 URN 组合匹配为它可渲染的信号；该匹配过程必须符合 §11 所述规则（§12 给出一个非规范性算法示例）。无论 Alert-Info 中含何种方案的 URI 组合，UA 都必须给出合理的渲染：基于它能理解并据以行动的 URI（若有）、按本地策略解释，并忽略其余 URI。特别地，除非所含消息是请求且被立即拒绝，UA 应当给出某种提示，除非被明确指示不提示（例如被它理解的 Alert-Info URN、Replaces 或 Joins 头部字段、本地策略或用户意图要求不提示）。

同一对话内后续的临时响应可以携带不同的 Alert-Info 值；各临时响应中的取值彼此独立处理。若同一对话内先后收到不同的 Alert-Info 值，UA 应当在任何时刻渲染最后收到的那个值；不同对话中收到不同取值的处理方式由实现决定。

## 14 代理行为（Proxy Behaviour）

SIP 代理可以在 SIP 请求或非 100 临时响应中添加或删除 Alert-Info 头部字段、添加或删除其字段值，以修改关于呼叫或所提供业务的信息。常见理由包括：（1）依据代理可判定的呼叫信息（如来自外部源、INVITE 含 `Priority: urgent`）添加指示；（2）添加「本端正在调用某业务」的指示；（3）移除不可信来源可能具欺骗性的指示；（4）移除出于隐私原因应被抑制的指示。原文给出一个经代理修改的 180（Ringing）示例，代理同时加入了一个 HTTP URI 指向的网络音频资源与 `urn:alert:service:call-waiting`，UAC 可渲染音频、按 URN 选择渲染，或两者组合——按 §10（原文 §13 行为）UAC 必须给出某种合理渲染。

## 15 国际化考虑（Internationalization Considerations）

`<alert-identifier>` 标签是协议元素 [RFC6365]，通常不会被用户看到，因此其字符集受限（见 §7）。已为国际化留出余地：允许这些标签取 A-label 形式；不理解此类标签的处理器必须按 §7 与 §11.1 的规定忽略它们。`urn:alert:locale:country:<ISO 3166-1 国家代码>` 用于选择指定国家惯用的渲染方式。

## 16 安全考虑（Security Considerations）

作为标识符，"alert" URN 本身不引入特别的安全问题，其指示语义本就是公开可知的。URN 不指向可下载资源，因而避免了 URL 用法带来的「终端被诱导去取回恶意内容」的风险；但 UA 仍应仅对可认证来源的 Alert-Info 做渲染（沿用 [RFC3261] §20.4/§20.9 的隐私与安全建议）。但提供特定指示可能带来隐私问题：会泄露源 UA 的信息（性质、对话状态、本端发起的业务等）。例如呼叫等待（§6.2.1）与呼叫前转（§6.2.2）会暴露 UA 的对话状态。因此提供这类指示必须始终取得源 UA 用户的授权（通常通过访问已配置策略）；授权不得在未获得该 SIP 事务具体信息的情况下，想当然地假定指示的潜在接收方范围受限。

UA 可以按本地策略忽略不可信来源可能具欺骗性的指示，也可以出于隐私原因不发送本上下文中本来有效的指示；代表 UA 行事的代理可以出于同样理由增删去往/来自该 UA 的指示。由于提示信息可能敏感，可以使用基于 S/MIME 的 SIP 端到端加密机制加以保护；实现提示指示的 UA 应当同时实现 SIP over TLS [RFC5246] 与 `sips:` 方案 [RFC5630]。

> 译注：本规范的落地主要是两件事。①扩展 Alert-Info 的适用范围：从「仅 180」扩大到「所有非 100 的 1xx 临时响应」（含 181 前转、182 排队），并且代理允许增删 Alert-Info；②支持 `urn:alert:<category>:<indication>` 语法与六个标准类别，对无法识别的 URN 必须回落到默认渲染而不是报错。企业交换机/SBC 若要向终端下发「内部来电、呼叫等待、高优先级」等语义，应使用本规范的 URN 而非各家私有 URL。

---

# 第十七篇 RFC 7463 — SIP AOR 的共享外观（Shared Appearances）

> Shared Appearances of a Session Initiation Protocol (SIP) Address of Record (AOR)
> 编辑：A. Johnston（Avaya）、M. Soroushnejad、V. Venkataramanan（Sylantro Systems） ｜ 类别：Standards Track ｜ 发布：2015 年 3 月 ｜ Updates: RFC 3261、RFC 4235
> 官方链接：<https://www.rfc-editor.org/info/rfc7463/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc7463.txt>

## 摘要

本文档描述并实现一个通常称为 Bridged Line Appearance（BLA）/ Multiple Line Appearance（MLA）/ Shared Call/Line Appearance（SCA）的集团电话特性。用 SIP 实现时，由于 SIP 没有「线路（line）」的概念，它被称为 AOR 的共享外观。该特性常见于 IP Centrex 与 IP-PBX 业务，预计会实现在企业环境的 SIP IP 电话与 SIP 特性服务器上。它允许多个 UA 共享一个公共 AOR、了解组内其他 UA 呼入呼出的状态，并在组内代接（pick up）或加入（join）呼叫。本文档讨论用例、列出需求，并定义实现该特性的扩展，更新 RFC 3261 与 RFC 4235。

> 「外观（appearance）」是一种可选的用户界面隐喻（可用线路号、分机号等替代），只要用户能一眼看出编号即可。每个 AOR 有各自独立的外观编号空间，因此同一 UA 界面上可能出现多个相同的外观号，但它们对应不同的 AOR。

## 1 引言（Introduction）

企业电话中最常见的需求，是让一个用户（群）通过多部话机共享同一电话号码，看到彼此呼叫状态并能接管/加入呼叫。SIP 侧缺乏这样一个「AOR 在任意时刻有哪些呼叫、处于什么状态」的权威视图，本规范即补齐它。

## 2 本文约定（Conventions Used in This Document）

关键词按 [RFC2119] 解释。

## 3 使用场景（资料性用例）

| 编号 | 场景 | 说明 |
|------|------|------|
| 3.1 | 高管/助理模式 | 高管 UA 上的外观同时呈现在助理 UA 上；助理可代接来电并保留给高管取回；助理始终能看到高管 UA 上所有呼叫的状态 |
| 3.2 | 呼叫组（Call Group） | 有相似业务需求的用户共享一个 AOR。例如 IT 部门 5 人共同接听一个热线，IT 工作区每部话机上有 3 个外观；某部话机接起的呼叫可以保留后在另一部话机上取回；一声喊或一条 IM 可让另一位同事在某外观上接管呼叫；另一部话机也可以请求被加入/桥接到既有外观，形成电话会议 |
| 3.3 | 单线分机（Single Line Extension） | 来电同时送到一组 UA，任一部接听后其余被告知；若组内另一部 UA 抢线（摘机），它会被立即桥接/加入该呼叫——模拟家庭电话分机的行为 |
| 3.4 | 更换设备（Changing UAs） | 用户在一部 UA 上通话，想换到另一部继续：先保留呼叫、记下该呼叫的外观号，走到另一部 UA 上找到同一外观号并取回，继续通话 |

## 4 需求与实现

### 4.1 需求

本节列出 REQ-1 ～ REQ-9 之类的需求（呼叫在组成员间可见、任一成员可接听、可代接/加入、外观号一致、无需专用新设备等，详见原文）。

### 4.2 实现（非规范性）

多数需求可由既有标准 SIP 机制满足：

- SIP 分叉代理 + 注册器/位置服务满足 REQ-1；
- SIP Dialog Package（RFC 4235）满足 REQ-2；
- Replaces + Join 头部字段的组合满足 REQ-3；
- 为 Dialog Package 设置一个 State Agent 满足 REQ-4、REQ-5；
- REQ-9 提示需要有一个管理 appearance 资源的实体：正如会议系统有单一控制点（focus），共享外观组也有一个对共享 appearance 资源的控制点，本文称之为该组的 Appearance Agent。它可以是集中式服务器的一部分，也可以驻留在某个承担了该职责的成员 UA 中；Appearance Agent 知道或能够获得组内所有成员的对话状态。

  > 也可以由一组 UA 协作、无中心地管理 appearance 资源，但那超出本文范围。Appearance Agent 的逻辑甚至可以分布到组内所有 UA 中——此时需要定义并实现「为入呼叫分配外观号的规则」（例如取最小可用号）与「争用处理规则」（例如两个 UA 同时申请同一外观号时，对对话标识做哈希并取哈希较小者胜）。

为满足 REQ-9，入 INVITE 的外观号必须既出现在 dialog package 的 NOTIFY 中，也出现在 INVITE 本身里——否则若 NOTIFY 延迟或丢失，组内 UA 收到了 INVITE 却不知道振铃时该渲染哪个外观号。为此本规范为 RFC 3261 的 `Alert-Info` 定义了一个扩展参数（规范性定义见 §7），用来携带外观号：

```
Alert-Info: <urn:alert:service:normal>;appearance=1
```

共享外观特性的运作步骤（原文 1–9 条）：

1. UA 配置某个共享外观组的 AOR；对该 AOR 注册，然后尝试对 AOR 建立 dialog state 订阅。若订阅失败、回到自己、或返回错误，就说明没有 State Agent、因而也没有 Appearance Agent，本特性未实现。
2. 若订阅收到 200 OK，UA 就知道存在 State Agent 且特性已实现，随后按下列步骤运作。
3. 关于组内其他 UA 对话状态的信息被渲染给用户。
4. 来电被分叉到组内所有 UA，任一部都可接听。UA 从 Appearance Agent 的 NOTIFY 以及 INVITE 本身中获得渲染来电时使用的外观号；若呼叫被组内另一 UA 接听，该 UA 也会收到通知，以便把这一事实渲染给用户。
5. 去话：若用户抢占了某个特定外观号，UA 先以「trying」状态发布（PUBLISH）带有该外观号的对话信息，并等到 2xx 响应之后才发送 INVITE。
6. 去话：若用户未抢占或不在意具体外观号，可以立即发送 INVITE，并在呼叫推进过程中从 Appearance Agent 的通知中获知外观号。
7. 去话：若用户不希望被分配外观号（例如咨询呼叫，或 UA 在取「service media」如保持音乐 [RFC7088]），UA 同样在发 INVITE 之前发布，但发布中不包含外观号。
8. 组内既有呼叫可以被另一 UA 加入（桥接）或接管（代接）：用 dialog package 通知中的信息构造 Join 或 Replaces 头部字段；由于这类操作使用同一外观号，相关信息在发送 INVITE（带 Join 或 Replaces）之前发布。
9. Appearance Agent 可能无法直接获得组内部分或全部 UA 的完整对话状态；此时它会订阅各个 UA 的 dialog state 来获取。无论如何，只要 AOR 的聚合对话状态发生变化（呼叫被建立、接听、置入/取出保留、挂断等），Appearance Agent 都会经由（步骤 1 中 UA 建立的订阅）发送常规通知。

## 5 规范性描述

一个完整系统由以下元素构成：

1. 支持共享外观扩展的 UA：支持 SIP dialog 事件包的发布、订阅与通知，并实现本文的共享外观扩展与行为；
2. Appearance Agent：由 dialog 事件包的 State Agent 构成，内含事件状态合成器（Event State Compositor，ESC），实现 §5.2 的扩展与行为；并具备分配/释放外观号、解决外观号争用的逻辑；
3. 能与 State Agent 通信的分叉代理服务器；
4. 支持 registration 事件包 [RFC3680] 的注册器。

### 5.2 共享外观 dialog 包扩展

本规范为 SIP Dialog 事件包 [RFC4235] 定义四个新元素（作为 `<dialog>` 的子元素，schema 见 §6）：

- 5.2.1 `<appearance>`：承载父 `<dialog>` 所述对话的外观号。当 UA 在发给 Appearance Agent 的、`state` 属性为 `trying` 的 PUBLISH 中携带它时，表示请求把该外观号分配给具有给定对话标识的当前或未来对话；当 Appearance Agent 在 NOTIFY 中携带它时，表示该外观号已被分配给指定对话。
  > `<dialog-info>` 元素总是从「`entity` 属性所指 UA 的视角」描述其内的对话，无论该请求由 UA 还是由 Appearance Agent 发出。
- 5.2.2 `<exclusive>`：表明该对话不希望被其他 UA 加入或代接（限制呼叫控制）。
- 5.2.3 `<joined-dialog>`：描述被加入/桥接进来的那个对话。
- 5.2.4 `<replaced-dialog>`：描述被替换（代接）掉的那个对话。

### 5.3 共享外观用户代理

支持本特性的 UA 使用带共享外观扩展的 dialog state 包 [RFC4235]，以及 §13 定义的 `shared` Event 头部字段参数；并配合 SUBSCRIBE/NOTIFY [RFC6665] 与 PUBLISH [RFC3903] 使用——dialog 事件包的 SUBSCRIBE、NOTIFY 与 PUBLISH 请求必须按本规范包含 `shared` 参数。

> `shared` 参数的存在即告诉 Appearance Agent「该 UA 支持本规范」。

规范性要求：

- 初始化时，UA 必须订阅该 AOR 的 dialog 事件包，并按 SIP Events Framework [RFC6665] 刷新订阅。若 SUBSCRIBE 失败，则可能不存在 Appearance Agent，本特性对该 AOR 不生效。UA 可以周期性地重试该订阅以观察条件是否变化，间隔不得短于 4 小时（4 小时的选择是把订阅探测限制为每 UA 每天最多 6 次；加大该间隔会减少失败流量，但会延长新激活的 Appearance Agent 被发现的时间）。
- UA 也可以用 NOTIFY 中 `shared` 参数的存在与否，来发现该 AOR 是否存在 Appearance Agent。
- 实现共享外观、代接、加入与桥接的 UA，必须支持发送带 Replaces [RFC3891] 或 Join [RFC3911] 的 INVITE；UAC 需要在 Replaces/Join 中带上 to-tag 与 from-tag，以便 UAS 按 RFC 3891/3911 的规则匹配到正确的对话。
- 所有实现共享外观特性且支持 INVITE 的 UA，必须支持接收带 Replaces 或 Join 头部字段的 INVITE。
- 在发布或通知 dialog 包信息时，UA 应包含发布时刻可得的最大对话标识集合（本地与远端目标 URI、call-id、to-tag、from-tag）——除非它希望阻止其他 UA 加入或代接该呼叫（此时可以省略信息）。虽然这些标识在 [RFC4235] 中是可选的，但在共享外观特性中它们至关重要（正是它们使呼叫控制操作成为可能）。
  > 置保留时使用 `+sip.rendering=no` 特性标签在 dialog 包通知中表达，而不要塞入完整 SDP 会话描述——后者会强迫端点做大量额外解析，无谓地复杂化代码并招致错误。组成员 idle/active/alerting/hold 状态的准确渲染是本特性的重要部分。
- 不需要抢占特定外观号（或不在意）的 UA，直接按常规发送 INVITE 即可。但若该呼叫是紧急呼叫，UA 绝不得等待抢占被确认后再发 INVITE——紧急呼叫必须在不等 PUBLISH 事务的情况下继续。
- 若 UA 需要某个特定外观号，则必须先发送 dialog 包 PUBLISH 并等到 2xx 响应，然后才能发送 INVITE。（适用的具体情形见原文 §5.3。）

### 5.4 Appearance Agent

- Appearance Agent 必须为注册到该 AOR 的各 UA 实现 dialog 包 State Agent；必须支持 §5.2 的 appearance dialog 包扩展并使用 `shared` Event 参数；必须支持该事件包的发布与订阅。
- Appearance Agent 必须有办法获知与该 AOR 关联的所有对话的状态。若这些信息无法从 call stateful 代理或 B2BUA 处取得，Appearance Agent 可以使用 registration 事件包 [RFC3680] 来发现与 AOR 关联的 UA，并订阅它们的 dialog 事件状态；也可以订阅某个 UA 的 dialog 状态以重建状态。因此注册器必须支持 registration 事件包。
- [RFC4235] 建议 dialog 包通知「只包含状态或参与信息发生了变化的对话」。本规范将其扩展为：Appearance Agent 应当在组内 UA 发生下列事件时发送 dialog 事件状态通知：
  1. 呼叫被接收、发起、接听或终止；
  2. 呼叫被置入或取出保留；
3. 呼叫被加入或替换；
4. 某个外观号被预留或释放。
- Appearance Agent 必须为所有来呼叫分配一个外观号，并立即向订阅了该共享组 AOR 的 UA 发送通知。 除「带 Join 或 Replaces 的入 INVITE」外，都分配新的外观号；对后一种情形，外观号应当与被加入/被替换的那个对话的外观号一致。若该 Replaces/Join INVITE 来自共享外观组之外，Appearance Agent 会在 NOTIFY 中包含 `<joined-dialog>` 或 `<replaced-dialog>` 元素，携带来自 Replaces/Join 头部字段的对话信息。
- Appearance Agent 必须能与分叉代理通信：既要得知来呼叫，也要能把外观号传给代理、或确保 INVITE 中携带了带正确外观号的 Alert-Info 头部字段。
  > UA 必须能够处理没有被分配外观号的入 INVITE（可能由 Appearance Agent 故障或其他错误引起）。虽然此时可能无法正确渲染，但比忽略或失败该 INVITE 要好。
- 若未收到用于选择/抢占外观号的 PUBLISH，Appearance Agent 应当为去话对话分配一个外观号。

## 6 XML Schema 定义

给出 `urn:ietf:params:xml:ns:sa-dialog-info` 的 XSD，定义 §5.2 四个元素如何扩展 RFC 4235 的 dialog-info schema。

## 7 Alert-Info `appearance` 参数定义

本规范扩展 [RFC3261]：为 Alert-Info 增加 `appearance` 参数，并允许代理修改或删除 Alert-Info 头部字段。 对 RFC 3261 的 ABNF [RFC5234] 修改为：

```
alert-param      =  LAQUOT absoluteURI RAQUOT *( SEMI
                      (generic-param / appearance-param) )
appearance-param =  "appearance" EQUAL 1*DIGIT
```

插入 `appearance` 参数的代理遵循常规的 Alert-Info 策略：为指示本对话的外观号，代理把带 `appearance` 参数的 Alert-Info 加入 INVITE；若已有 Alert-Info，则把 `appearance` 参数加到该 Alert-Info 上；若已存在外观号参数（关联到另一个 AOR 或是误加的），则改写其值。

## 8 用户界面考虑

- 8.1 外观号的渲染：8.1.1 单外观 UA；8.1.2 双外观 UA；8.1.3 固定外观号的共享外观 UA；8.1.4 可变外观号的共享外观 UA；8.1.5 UI 问题示例。
- 8.2 呼叫状态的渲染（idle/active/alerting/hold 的 UI 呈现建议）。

## 9 与不支持共享外观的 UA 的互操作

- 9.1 外观分配、9.2 外观释放、9.3 支持 dialog 事件但不支持共享外观的 UA：对后者，Appearance Agent 只按标准 dialog 包运作，不发送 `shared` 扩展元素，UA 仍能显示呼叫状态但无法执行外观级操作。

## 10 置备考虑

讨论 Appearance Agent、分叉代理与 UA 三者的配置要点（外观号空间大小、争用策略、与 PBX 线路号的映射等）。

## 11 示例消息流

原文给出 15 个完整消息流示例（含逐条 SIP 报文与 dialog-info XML），是本规范最实用的部分：11.1 注册与订阅；11.2 来呼叫的外观选择；11.3 不抢占外观的去话；11.4 抢占外观的去话；11.5 不使用外观号去话；11.6 外观释放；11.7 外观代接；11.8 组内两 UA 互通；11.9 带外观的咨询保留；11.10 加入或桥接一个外观；11.11 分配过程中失去外观；11.12 外观抢占争用竞态；11.13 Appearance Agent 订阅各 UA；11.14 代接竞态失败；11.15 抢占的去话/来话争用竞态。

> 报文与 XML 示例过长，按合订本约定不逐条复制，请直接查阅原文 §11：<https://www.rfc-editor.org/rfc/rfc7463.txt>。

## 12 安全考虑

本特性会把组内所有成员的呼叫状态披露给组内每个 UA，因此必须限制订阅授权（只允许组内成员订阅 AOR 的共享 dialog 状态），并注意 Appearance Agent 与代理通道信息的敏感性；Replaces/Join 本身的安全考虑沿用 [RFC3891]、[RFC3911]。

## 13 IANA 考虑

| 类别 | 注册内容 |
|------|---------|
| **13.1 SIP Event 头部字段参数** | `shared`（Predefined Values：No；Reference：RFC 7463），登记于 [RFC3968] 的 "Header Field Parameters and Parameter Values" 注册表 |
| **13.2 SIP Alert-Info 头部字段参数** | `appearance`（Predefined Values：No；Reference：RFC 7463） |
| **13.3 XML URN 子命名空间** | `urn:ietf:params:xml:ns:sa-dialog-info` |
| **13.4 XML Schema 注册** | 上述命名空间对应的 XSD |

> 译注：共享外观 = dialog 包 + `shared` 参数 + 四个新元素 + Appearance Agent。IP PBX/Centrex 侧必须实现 Appearance Agent（ESC + 外观号分配/释放/争用逻辑），并通过 registration 事件包发现组成员；话机侧必须①注册后立刻订阅 AOR 的 dialog 包（失败则特性不生效，重试间隔 ≥4 小时）②在 SUBSCRIBE/NOTIFY/PUBLISH 中带 `shared`③能收带 Replaces/Join 的 INVITE，发出时必须带 to-tag/from-tag④紧急呼叫绝不等待 PUBLISH 确认。Alert-Info 的 `appearance` 参数让 INVITE 自身携带外观号，避免 NOTIFY 丢失导致的渲染错误。

---

# 第十八篇 RFC 8217 — 何时在 SIP 消息中使用 name-addr 产生式的澄清

> Clarifications for When to Use the name-addr Production in SIP Messages
> 作者：R. Sparks（Oracle） ｜ 类别：Standards Track ｜ 发布：2017 年 8 月
> Updates: RFC 3261、3325、3515、3892、4508、5002、5318、5360、5502
> 官方链接：<https://www.rfc-editor.org/info/rfc8217/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc8217.txt>

## 摘要

RFC 3261 对若干文法中含 `name-addr / addr-spec` 二选一的 SIP 头部字段施加了约束：出现某些字符时必须使用 `name-addr`。遗憾的是，该约束是以复制进每个头部字段定义的散文来表达的，而且至少有一个头部字段被遗漏。此外，定义「文法含有该二选一结构」的扩展头部字段的文档中也没有把该约束复制进去。

本文档更新 RFC 3261，以通用方式表述该约束，并澄清它适用于所有可在 `name-addr` 与 `addr-spec` 之间选择的 SIP 头部字段；同时更新定义了使用二选一结构的扩展头部字段的各 RFC（3325、3515、3892、4508、5002、5318、5360、5502），明确该约束同样适用。

## 1 引言

[RFC3261] 定义了若干承载 URI 的头部字段，同时允许「裸 URI（`addr-spec`）」与「带名称的 URI（`name-addr`）」两种形式。取自 [RFC3261] 所定 ABNF [RFC5234] 的相关子集，展示 `From` 的语法定义：

```
From        =  ( "From" / "f" ) HCOLON from-spec
from-spec   =  ( name-addr / addr-spec )
               *( SEMI from-param )
name-addr   =  [ display-name ] LAQUOT addr-spec RAQUOT
addr-spec   =  SIP-URI / SIPS-URI / absoluteURI
```

[RFC3261] §20.20（讨论 `From`）的散文对该产生式的用法加了约束：

> 即使 `display-name` 为空，只要 `addr-spec` 含有逗号、问号或分号，就必须使用 `name-addr` 形式。

而 [RFC3261] §20.39（讨论 `To`）没有这样的约束文字。该约束在 [RFC3261] 第 20 章的开头以略有不同但意图相同的措辞给出：

> Contact、From 与 To 头部字段含有 URI。若 URI 含逗号、问号或分号，则该 URI 必须用尖括号（`<` 与 `>`）包围。

不幸的是，这段话可能被读作只适用于 Contact、From 和 To，于是任何使用 `name-addr / addr-spec` 二选一的头部字段都必须在其散文里重复表述该约束。随着扩展头部字段被标准化，各规范有时漏掉了这一约束，因而产生了大量勘误（errata）；即便写入了，对「必须使用 name-addr 形式」这一要求的表述也不一致。

本备忘录更新 SIP 及其扩展的规范，澄清只要 SIP 头部字段文法中存在 `name-addr` 与 `addr-spec` 两种产生式可选，该约束就适用。

> 重要：未按该约束构造的消息在语法上仍然合法，但极可能被以不同方式解释——逗号、问号或分号之后的字符，多数情况下会被解释为头部字段参数或额外的头部字段值（见 [RFC3261] §7.3.1）。有一个例外是形如 `sip:10.0.0.1,@10.0.0.0` 的退化 URL，此时该逗号可以通过 `user` 产生式被解析掉。

## 2 术语

关键词 `MUST`、`MUST NOT`、`REQUIRED`、`SHALL`、`SHALL NOT`、`SHOULD`、`SHOULD NOT`、`RECOMMENDED`、`NOT RECOMMENDED`、`MAY`、`OPTIONAL` 按 BCP 14 [RFC2119][RFC8174] 解释，且仅当它们以全大写形式出现时适用。

## 3 对 RFC 3261 的更新

把 [RFC3261] 第 20 章开头这段文字：

```
The Contact, From, and To header fields contain a URI.  If the URI
contains a comma, question mark or semicolon, the URI MUST be
enclosed in angle brackets (< and >).  Any URI parameters are
contained within these brackets.  If the URI is not enclosed in
angle brackets, any semicolon-delimited parameters are
header-parameters, not URI parameters.
```

替换为：

> 在构造任何「文法允许在 `name-addr` 与 `addr-spec` 之间选择」的 SIP 头部字段值时（例如采用 `(name-addr / addr-spec)` 形式的字段），若 `addr-spec` 形式的取值将包含逗号、分号或问号，则不得使用 `addr-spec` 形式。
> 当 URI 出现在这样的头部字段中时，任何 URI 参数必须位于尖括号（`<` 与 `>`）之内。若 URI 未被尖括号包围，则以分号分隔的参数都是头部参数，而非 URI 参数。
> 本规范（即被更新的 RFC 3261）中定义的、允许这种二选一的头部字段是：`To`、`From`、`Contact` 与 `Reply-To`。

## 4 对定义 SIP 扩展头部字段的各 RFC 的更新

以下标准轨 RFC：[RFC3515]、[RFC3892]、[RFC4508]、[RFC5360]；以及以下资料性 RFC：[RFC3325]、[RFC5002]、[RFC5318]、[RFC5502]，均被更新为包含如下文字：

> 本 RFC 包含一个或多个 SIP 头部字段的定义，它们在构造头部字段值时允许在 `addr-spec` 与 `name-addr` 之间选择。如 RFC 8217 所规定，若 `addr-spec` 形式的取值将包含逗号、分号或问号，则不得使用 `addr-spec` 形式。

这些 RFC 的状态保持不变——特别是资料性 RFC 仍为资料性。

## 5 IANA 考虑

本文档不需要任何 IANA 动作。

## 6 安全考虑

本文档指定的更新只是澄清了产生 SIP 消息的文法约束，不引入任何新的安全考虑。但有一条既有考虑值得重述：未按该约束产生的消息极可能被接收元素误解。

> 译注：这是一条极易踩坑的互操作性规则。构造 `To / From / Contact / Reply-To`（以及扩展的 `P-Asserted-Identity`、`Referred-By`、`P-Served-User` 等）时，只要 URI 部分可能出现 `,`、`;`、`?`（典型场景：带 URI 参数的 SIP URI、带 `?headers` 的 URI、含逗号的用户名），一律使用 `< ... >` 包裹的 name-addr 形式，否则逗号之后的内容会被解析成头部参数或第二个地址值。

---

# 第十九篇 RFC 8591 — 基于 SIP 的 S/MIME 消息通信

> SIP-Based Messaging with S/MIME
> 作者：B. Campbell（Standard Velocity）、R. Housley（Vigil Security） ｜ 类别：Standards Track ｜ 发布：2019 年 4 月 ｜ Updates: RFC 3261、RFC 3428、RFC 4975
> 官方链接：<https://www.rfc-editor.org/info/rfc8591/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc8591.txt>

## 摘要

与 SIP 配合使用的移动消息应用，常见的组合是某种 SIP MESSAGE 方法与 MSRP（Message Session Relay Protocol）。这两种机制都提供逐跳安全，但都不原生提供端到端保护。本文档给出如何对这两种机制提供端到端安全的指南，使用 S/MIME（Secure/Multipurpose Internet Mail Extensions）。

## 1 引言

基于 SIP 的消息通信存在两类典型用法：

- SIP 寻呼模式（pager-mode）：用单个 SIP MESSAGE 请求把消息体直接投递给接收方（典型场景是短消息，受限于 UDP 的 MTU，长度有限）；
- MSRP：先通过 SIP 建立一条 MSRP 会话（在 SDP offer/answer 中交换 MSRP URI），然后在 MSRP 会话上通过若干 SEND 请求把消息分片投递，可承载长消息与大附件。

这两种机制都不原生提供端到端安全：SIP 消息的端到端保护需要 S/MIME；MSRP 会话可以运行在 TLS 上，但 TLS 只提供逐跳保护，不能保护端到端内容。本文档规范了 SIP MESSAGE 与 MSRP 中如何使用 S/MIME，并补充/澄清/修订了 [RFC3261]、[RFC3428]、[RFC4975] 中的相关条款。

## 2 术语

关键词按 BCP 14 [RFC2119][RFC8174] 解释（仅在全大写时适用）。

## 3 适用性与范围

本文档讨论基于 SIP 的消息通信中使用 S/MIME。虽然还存在 XMPP [RFC6121] 等其他标准化消息协议，也存在 JSON Web Signature [RFC7515] 与 JSON Web Encryption [RFC7516] 等其他端到端保护格式，但：

- 选用 SIP，是因为它在移动环境中的使用越来越普遍；
- 选用 S/MIME，是因为若干移动操作系统已经预装了 S/MIME 库。

> 其他消息协议与安全机制的端到端规范不在本文档范围内。

MSRP 会话通过 SDP [RFC4566] offer/answer [RFC3264] 或类似机制协商；本文档假设使用 SIP 进行 offer/answer 交换（其他信令协议原则上也可用，但不在本文讨论）。

[RFC3261]、[RFC3428]、[RFC4975] 已有对 S/MIME 的描述；[RFC3853] 把 SIP 的 S/MIME 更新为支持 AES。这些既有指南不完整、存在不一致，并且在算法选择上已过时。

> 特别地，[RFC3261] 的指南隐含假设 S/MIME 被用于保护信令应用；该假设对消息应用并不完全合适。例如，它假设「消息解密总是在 SIP 事务完成之前发生」，但对 store-and-forward 的 MESSAGE 应用不成立。

本文档针对 SIP MESSAGE 方法与 MSRP，提供规范性更新与澄清；它不试图定义一个完整的「安全消息系统」——后者需要大量关于用户登记、证书与密钥的生成与管理、多方聊天、设备管理等的工作，都不在本文范围内。

本文档主要覆盖单条消息的发送——例如 pager-mode 的 MESSAGE 与 MSRP 上的「长消息」；在一段会话内共用一个签名或加密密钥的技术不在本文范围内。

本文档的算法要求补充（而非替代）已对 SIP 与 MSRP 规定的算法要求。

## 4 S/MIME 的适用性

S/MIME 基于 CMS（Cryptographic Message Syntax [RFC5652]）；CMS 是用于数字签名、摘要、认证或加密任意消息内容的封装语法，支持多种基于证书的密钥管理架构，特别是 IETF PKIX [RFC5280]。S/MIME Message Specification [RFC8551] 在 MIME 体部分之上定义了基于 CMS 的 MIME body parts——`application/pkcs7-mime` 用于对封装的 body part 做数字签名与加密。

### 4.1 签名消息

SIP 与 MSRP 都强制要求支持 `multipart/signed` 格式，但本文档对大多数签名消息建议使用 `application/pkcs7-mime`。理由：

- 与电子邮件中 S/MIME 的使用经验一致，`multipart/signed` 体更容易被中间设备「出于好意」篡改（常见原因之一导致签名校验失败）；消息应用同样存在此风险（例如中间设备可能向消息中插入 IMDN [RFC5438] 请求）；
- `application/pkcs7-mime` 格式也更紧凑——对消息应用很重要，尤其使用 SIP MESSAGE 时（见 §7.1）。

> 如果消息需要被不支持 S/MIME 的接收方可读，使用 `multipart/signed` 仍有意义。

生成签名消息时，发送 UA 应当遵循 [RFC8551] 中关于 `application/pkcs7-mime` 媒体类型且 `smime-type=signed-data` 的约定。校验签名消息时，接收 UA 必须遵循 [RFC8551] 关于该媒体类型与 smime-type 的约定。

### 4.2 加密消息

发送与接收 UA 必须支持 AES-128 CBC [RFC3565][RFC5649] 作为加密算法。其他加密算法可以支持。

### 4.3 既签名又加密的消息

[RFC3261] §23.2 原文建议：UAC 发送既签名又加密的数据时，应当发送「EnvelopedData 对象封装在 SignedData 消息之内」——即先加密、再签名。

本文档更新 [RFC3261]：当发送既签名又加密的「SIP MESSAGE 请求中的用户内容」时，发送 UA 必须先签名后加密——即把 SignedData 对象封装在 AuthEnvelopedData 对象之内。
> 出于互操作性，接收方应当接受「按任意顺序」既签名又加密的消息。

### 4.4 证书处理

发送与接收 UA 必须遵循 S/MIME 证书处理程序 [RFC8550]，例外如下。

#### 4.4.1 Subject Alternative Name

SIP 与 MSRP 中，消息发送方的身份通常表达为 SIP URI。subjectAltName 扩展是传递证书主体 SIP URI 的首选方式。出现的任何 SIP URI 必须按 [RFC5280] §4.2.1.6 的 GeneralName 类型，使用 uniformResourceIdentifier CHOICE 编码。由于 SubjectAltName 是 SEQUENCE OF GeneralName，可以出现多个 URI。

其他标识证书主体的方式可以使用。

#### 4.4.2 证书校验

校验证书时，接收 UA 必须支持 ECDSA（曲线 NIST P-256）配合 SHA-256 摘要算法 [RFC5480]。
发送与接收 UA 可以支持其他数字签名算法用于证书校验。

## 5 传输编码

SIP 与 MSRP UA 总是能够接收二进制数据，内层 S/MIME 实体不需要 base64 编码 [RFC4648]。

SIP 与 MSRP 都提供 8 位安全的传输通道，因此外层 S/MIME 实体通常也不需要 base64 编码。

> 但若存在「消息可能经过 7 位传输」的可能（例如经网关转为 7 位传输作中间传输），外层实体可能需要 base64 编码。

## 6 用户代理能力

UA 理论上可以通过 OPTIONS 响应或 415（Unsupported Media Type）响应的 `Accept` 头部字段中的媒体类型来指示其对 S/MIME 的支持。不幸的是，这种做法在一般场景下不可靠：

- 下游 SIP 代理如果把 OPTIONS 或其他 non-INVITE 请求分叉到多个 UAS，它只会转发「最佳」响应；
- 若接收方拥有多个设备，发送方可能只得知「被转发的那台设备」的能力；
- 盲目信任该信息可能导致 S/MIME 消息被发给不支持它的 UA，对接收方最多困惑、最少误导。

UA 可以使用 UA capabilities 框架 [RFC3840] 指示支持，但需要在 IANA 注册一个或多个 media feature tag。
UA 也可以使用其他带外方法指示其对 S/MIME 的支持等级。

## 7 在 SIP MESSAGE 方法中使用 S/MIME

[RFC3428] §11.3 与 [RFC3261] §23 描述了 S/MIME 与 SIP MESSAGE 的搭配；本节给出澄清与相关更新。

### 7.1 长度限制

SIP MESSAGE 请求通常限制为 1300 字节（整个消息，包括头部字段与消息体）。该限制源于「较大的请求经 UDP 发送时可能分片」；而现实中难以保证整条路径上没有任何代理或中间设备会把请求经 UDP 转发到某处。因此，通过 SIP MESSAGE 发送的 S/MIME 消息应当尽量短小。无法塞入该限制的消息应当改用 MSRP 发送。

[RFC3261] §23.2 原本要求「SignedData 消息必须包含用于校验签名的证书」。为减小消息尺寸，本文档更新该条文本：在 SIP MESSAGE 请求中发送的 SignedData 消息，应当包含该证书，但若发送方有理由相信接收方（1）已在钥匙链中拥有该证书，或（2）有其他方式可取到该证书，则可以省略该证书。

### 7.2 SIP UA 能力

见 §6——通过 OPTIONS/415 中 `Accept` 指示 S/MIME 支持的做法不可靠，建议改用 UA capabilities [RFC3840] 或带外方法。

### 7.3 失败情形

[RFC3261] §23.2 要求：收到「包含其不支持的媒体类型、且 Content-Disposition `handling=required`」的 SIP 请求时，UAC 必须回 415（Unsupported Media Type）。由于 SIP MESSAGE 存在的唯一目的就是把消息体投递到接收方，把顶层 body part 视为 always required 是合理的；然而 [RFC3428] 并未明确如此。本文档更新 [RFC3428] §11.3，加入：收到含其不支持媒体类型的 SIP MESSAGE 请求的 UAC 必须回 415 响应。

[RFC3261] §23.2 说：收到「用错误证书加密的 S/MIME 体」时，接收方必须回 493（Undecipherable），并应当在该响应中发送一张有效证书。这在 SIP MESSAGE 中并不总是可行：UAS 可能选择在用户准备好阅读时才解密；消息可能被投递到消息存储或经 store-and-forward 服务发送。本文档更新 [RFC3261]：UAS 应当在其立即尝试解密并确定消息是用错误证书加密时返回 493；但若解密被推迟，则可以返回 200 类响应。

## 8 在 MSRP 中使用 S/MIME

MSRP 的若干特性会与 S/MIME 的使用发生相互作用：分块（chunking）、流式未知长度数据、以及用 SDP 指示媒体类型支持，都需要在 S/MIME 中特别考虑。

### 8.1 分块（Chunking）

MSRP 允许把一条消息（message）切分成多个 chunk 传输。本文中「message」指一个用户发送给另一用户的整条消息；chunk 是在一次 MSRP SEND 请求中发送的该消息的片段。组成某条消息的所有 chunk 共享同一个 Message-ID。

发送 UA 可以把消息切分成若干 chunk；接收 UA 把它们重组为完整消息。MSRP 中继 [RFC4976] 等中间设备可以把 chunk 再切小、或把 chunk 重组为大块，因此接收方收到的 chunk 数量可能与发送方不同，顺序也可能不同。

发送方必须把 S/MIME 操作应用到整条 message 上——即先完成 S/MIME 签名/加密得到完整的 S/MIME 体，然后把该体切成 MSRP chunk。不得对单个 chunk 单独应用 S/MIME 操作（否则任何重新分块都会破坏签名/密文）。

### 8.2 流式数据（Streamed Data）

MSRP 支持「流式发送未知长度数据」——发送方可以边生成边发，而不必预知总长度。这种模式与 S/MIME 不兼容，因为 S/MIME 操作要求发送 UA 提前对整条消息完成签名/加密，然后才能切块。

因此，当以 S/MIME 格式发送消息时，发送方必须在每一个 chunk（包括第一个）中都包含 Byte-Range 头部字段，且 Byte-Range 必须包含该 message 的总长度。

> 上层可以选择在施加 S/MIME 操作之前先把流式数据切分成若干条 message，使每个片段在 MSRP 中作为独立的 S/MIME 消息出现。这类机制不在本文范围内。

### 8.3 指示对 S/MIME 的支持

支持本规范的 UA 必须在任何提出 MSRP 的 SDP offer 或 answer 中，明确地在 `accept-types` 属性里包含合适的媒体类型。UA 可以通过在 `accept-types` 中只放 S/MIME 媒体类型、并把其他所支持的媒体类型放到 `accept-wrapped-types` 中，来表明「它要求所有消息都被包在 S/MIME 信封内」。

> 为向后兼容，发送方可以把对端在 `accept-types` 中包含星号（`*`）视为「对端可能支持 S/MIME」。若发送 S/MIME 消息时收到对端的 MSRP 415（MIME type not understood）响应，发送方应当在本会话余下时间内把对端视为不支持 S/MIME（按 [RFC4975] §7.3.1）。

> SDP 的这些属性允许端点表达「只在被某种指定信封类型包裹时才支持某些媒体类型」，但不能表达更复杂的结构——例如可以表达「支持 `text/plain` 与 `text/html`，但仅在 `application/pkcs7` 或 `message/cpim` 容器内」，却不能表达「叶子类型必须始终被包在 `application/pkcs7` 内、且该容器再被包在 `message/cpim` 内」。这对 `message/cpim` 与 S/MIME 的合用有影响（见 §9.1）。

MSRP 允许多种报告模式，提供不同级别的反馈。若发送方在 Failure-Report 头部字段中填 `no`，它将收不到失败报告——这种模式不应随意使用，否则发送方永远不会看到上文描述的 415 响应，从而无从得知接收方不能处理 S/MIME 体。

### 8.4 MSRP URI

MSRP URI 是短暂的。端点不得用 MSRP URI 标识证书，也不得把 MSRP URI 放进证书的 Subject Alternative Name 字段。当 MSRP 会话经 SIP [RFC3261] 协商时，应改用对端的 SIP AoR。

> 注意 MSRP 允许消息在两个对端之间双向发送。一条 MSRP 消息可能从 SIP offerer 发到 SIP answerer，因此在某会话内一条消息与下一条消息之间，发送方与接收方的角色可能互换。

### 8.5 失败情形

成功投递 S/MIME 消息并不表示接收方已成功解密或校验签名。解密/校验可能不会在收到消息时立即发生——接收方可能不会立刻查看，UA 也可能选择在用户请求时才解密或校验。

同样，成功投递 S/MIME 包封数据本身也不表示接收方支持内层的媒体类型。若对端仅通过 SDP `accept-types` 或 `accept-wrapped-types` 中的通配符隐式指示过对内层媒体类型的支持，它可能来不及解密该消息以及时回 415。

## 9 S/MIME 与其他 SIP 消息特性的交互

### 9.1 Common Profile for Instant Messaging（CPIM）

[RFC3860] 的 CPIM 定义了一个抽象消息服务，目标是在不同消息协议之间建立网关、在不改变即时消息的前提下中继。SIP MESSAGE 与 MSRP 最初就是为映射到 CPIM 抽象而设计的。但在本文档写作之时，CPIM 与 S/MIME 的合用细节尚未完全确定，对 SIP 或 MSRP 头部字段做认证的细节不在本文范围内。

### 9.2 Instant Message Disposition Notifications（IMDN）

[RFC5438] 的 IMDN 机制允许端点与中间应用服务器请求并生成投递通知。S/MIME 的使用不影响严格的端到端 IMDN 使用。IMDN 机制建议：能力允许的设备应当对投递通知签名；并且由加密消息产生的投递通知也必须被加密。

然而，IMDN 机制允许中间应用服务器向消息中插入通知请求、向消息中添加路由信息、并基于通知请求行事；它也允许列表服务器聚合投递通知。

这类中间设备将无法读取端到端加密的消息，因而无法解释其中的投递通知请求。向端到端签名的消息中插入信息的中间设备会导致签名校验失败（见 §9.1）。

## 10 示例

原文给出 4 个完整示例（含 hex 标注的 S/MIME 二进制内容）：

- 10.1 SIP 中带发送方证书的签名消息（`application/pkcs7-mime; smime-type=signed-data`）；
- 10.2 SIP 中不带证书的签名消息；
- 10.3 MSRP 中单个 chunk 内既签名又加密的消息；
- 10.4 MSRP 中多个 chunk 发送既签名又加密的消息。

> 每个示例中明文消息都是「Watson, come here - I want to see you.」加一个换行；角色为 Alice（`alice@example.com`）与 Bob（`bob@example.org`）。附录 A 给出每个 S/MIME 体的详细解码。

## 11 IANA 考虑

本文档不请求任何 IANA 动作。

## 12 安全考虑

本文档描述如何为 SIP MESSAGE 与 MSRP 提供端到端安全（机密性 + 完整性 + 源认证）。关键考量：

- 证书信任：S/MIME 的安全性依赖接收方能够信任发送方的证书。移动环境中缺少统一的 PKI 时，常见做法是首次使用信任（TOFU）或用户手动校验指纹；本文档未强制任一做法，但实现必须清楚其所采用策略的安全含义。
- 中间设备：§4.1 已指出 `multipart/signed` 更容易被中间设备「善意篡改」，因此对大多数签名消息建议使用 `application/pkcs7-mime`。
- 算法：本文档把签名算法要求收紧为 ECDSA P-256 + SHA-256 必须支持（证书校验侧），并把加密算法更新为 AES-128 CBC 必须支持；MD5、SHA-1、3DES 等过时算法不再作为必选。
- 先签名后加密：§4.3 把 SIP MESSAGE 中「既签名又加密」的默认顺序改为先签名、后加密（SignedData 包在 AuthEnvelopedData 内），但仍要求接收方兼容另一种顺序。
- 投递 ≠ 解密/校验：§8.5 与 §9.2 提醒：MSRP/SIP 投递成功并不保证接收方实际解密或校验成功；IMDN 通知在端到端加密下对中间设备不可见。

> 译注：本规范是 SIP 消息端到端安全的现行基线。三条最容易踩的坑：① SIP MESSAGE 中既签名又加密必须「先签名后加密」（SignedData ⊂ AuthEnvelopedData），与 RFC 3261 原文建议相反；②MSRP 上 S/MIME 必须先把整条 message 完成 S/MIME 操作，再切 chunk，且每个 chunk（包括第一个）的 Byte-Range 必须含总长度——流式未知长度模式与 S/MIME 不兼容；③签名首选 `application/pkcs7-mime; smime-type=signed-data`，避免 `multipart/signed` 被中间设备（特别是会插入 IMDN 请求的设备）破坏签名。长度方面：MESSAGE 的 1300 字节限制迫使长消息改用 MSRP，且 SignedData 在发送方能合理假定接收方已有证书时可以省略该证书以省字节。

---

# 第二十篇 RFC 8760 — SIP 摘要访问认证方案

> The Session Initiation Protocol (SIP) Digest Access Authentication Scheme
> 作者：R. Shekh-Yusef（Avaya） ｜ 类别：Standards Track ｜ 发布：2020 年 3 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc8760/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc8760.txt>

## 摘要

本文档通过修改 SIP 使用的 Digest Access Authentication（摘要访问认证）方案来更新 RFC 3261，增加对更安全摘要算法（如 SHA-256 与 SHA-512/256）的支持，以替代已过时的 MD5 算法。

## 1 引言

SIP [RFC3261] 使用与 HTTP 相同的用户认证机制，称为 Digest Access Authentication。它是一种简单的挑战-响应机制，允许服务器挑战客户端请求，并允许客户端在响应挑战时提供认证信息。[RFC3261] 所引用的版本由 [RFC2617] 规定。

Digest 认证的默认摘要算法是 MD5。然而已证明 MD5 不具抗碰撞性，现在被认为是糟糕的哈希函数选择（见 [RFC6151]）。HTTP Digest 文档 [RFC7616] 废弃了 [RFC2617]，增加了可与 Digest 方案一起使用的更强算法，并建立了名为 "Hash Algorithms for HTTP Digest Authentication" 的 IANA 注册表，以便未来加入新算法。

本文档更新 SIP 使用的 Digest 方案，以支持 [RFC7616] 定义的该 IANA 注册表中所列的算法。

### 1.1 术语

关键词按 BCP 14 [RFC2119][RFC8174] 解释，且仅在以全大写出现时适用。

## 2 对 SIP Digest 认证方案的更新

本节描述为支持 [RFC7616] 所述注册表中定义的算法，对 [RFC3261] 中 Digest 机制运作所作的修改。它把 [RFC3261] 中引用 Digest 的对象由已过时的 [RFC2617] 替换为 [RFC7616]，并说明该引用变更带来的用法修改，具体包括：

- 增加对 SHA-256 与 SHA-512/256 算法 [SHA2] 的支持；
- 增加对 `qop` 参数的强制支持；
- 增补关于「使用多个 SIP Authorization、WWW-Authenticate、Proxy-Authenticate 头部字段」的 UAC 与 UAS 程序，包括插入与处理它们的顺序；
- 就分叉（forking）给出指南；
- 按上述更新修改 SIP 的 ABNF。

### 2.1 哈希算法

Digest 方案有一个 `algorithm` 参数，指定用于计算响应摘要的算法。"Hash Algorithms for HTTP Digest Authentication" IANA 注册表规定了与 `algorithm` 取值对应的算法。

[RFC3261] 只规定了一种算法（MD5，且为默认）。本文档扩展 [RFC3261]，允许使用该 IANA 注册表中列出的任何算法。 UAS 依据策略决定算法优先级，其策略见 §2.3，与 [RFC7616] 规定的 HTTP 流程平行。

### 2.2 摘要值的表示

摘要的大小取决于所用算法。摘要中的比特从最高有效位到最低有效位、每 4 比特一组转换为 ASCII 表示：每组 4 比特用众所周知的十六进制记法 `0123456789abcdef` 表示（`0000`→`'0'`，`0001`→`'1'`，……`1111`→`'f'`）。若使用 SHA-256 或 SHA-512/256 计算摘要，则摘要表示为 64 个十六进制字符。

### 2.3 UAS 行为

当 UAS 收到 UAC 的请求且未收到可接受的 Authorization 时，UAS 可以通过以 401/407 状态码（分别带 WWW-Authenticate / Proxy-Authenticate）拒绝请求，来挑战发起者提供凭证。

- UAS 可以添加多个 WWW-Authenticate/Proxy-Authenticate 头部字段，以便利用「客户端所支持的最佳算法」。
- 若 UAS 用同一 realm 的多个 WWW-Authenticate/Proxy-Authenticate 头部字段挑战发起者，则这些头部字段每一个都必须使用不同的摘要算法。
- UAS 必须按其期望被使用的优先顺序把这些头部字段加入响应，最偏好的算法放在最上面。
- UAS 不能假定客户端一定会使用最顶端头部字段所指定的算法。

### 2.4 UAC 行为

- 当 UAC 收到含同一 realm 的多个 WWW-Authenticate/Proxy-Authenticate 的响应时，除非本地政策另有规定，应当使用它所支持的最顶端那个头部字段。客户端必须忽略任何它不理解的挑战。
- 当 UAC 收到含不同 realm 的多个 WWW-Authenticate 的 401 响应时，除非本地政策另有规定，应当重试并添加一个 Authorization，其中的凭证匹配任一 realm 中最顶端的头部字段。
- 若 UAC 无法响应响应中的任何一个挑战，则除非本地政策另有规定（例如政策可能指示使用非 Digest 机制），应当放弃发送该请求的尝试。例如，若 UAC 对任一 realm 没有凭证或凭证已 stale，UAC 将放弃该请求。

### 2.5 分叉（Forking）

[RFC3261] §22.3 讨论了代理到用户认证的运作，其中包括代理分叉请求时的行为；本节澄清该运作。

- 若请求被分叉，各代理和/或 UA 都可能想挑战 UAC。此时分叉代理负责把这些挑战聚合到单个响应中：在分叉请求的各响应中收到的每一个 WWW-Authenticate 与 Proxy-Authenticate 值，必须放入分叉代理发给 UAC 的那单个响应。
- 当分叉代理把来自同一下游代理的多个 WWW-Authenticate/Proxy-Authenticate 放入单个响应时，必须保持这些头部字段的顺序；而来自不同下游代理的值之间的顺序则不重要。

### 2.6 HTTP Digest 方案的修改

本节说明把 HTTP Digest 应用于 SIP 所需的修改与澄清；SIP 用法与 HTTP 类似。为完整起见，以下要点大多抄自 [RFC3261] §22.4，语义上有变化的只有第 1、7、8 条。

SIP 客户端与服务器不得接受、也不得请求 Basic 认证。 Digest 规则遵循 HTTP 的定义，把 "HTTP/1.1" 换为 "SIP/2.0"，另有以下差异：

1. 挑战中包含的 URI 的 ABNF [RFC5234] 为：`URI = Request-URI`（按 RFC 3261 第 25 章定义）。
2. Authorization 的 `uri` 参数必须用引号包围。
3. `digest-uri-value` 的 ABNF 为：`digest-uri-value = Request-URI`。
4. 基于 ETag 选择 nonce 的示例程序不适用于 SIP。
5. [RFC7234] 中关于缓存操作的文字不适用于 SIP。
6. [RFC7616] 要求服务器检查请求行中的 URI 与 Authorization 中的 URI 指向同一资源。在 SIP 上下文中，由于某些代理的转发，这两个 URI 可能指向不同用户。因此 SIP 中：UAS 必须检查 Authorization/Proxy-Authorization 值中的 Request-URI 是否对应某个它愿意接受转发或直接请求的用户；不过若两者不等价，UAS 仍可以接受它。
7. 关于为消息完整性保证计算 A2 值的澄清：当实体体为空（即 SIP 消息没有体）时，实现者应假定实体体的摘要解析为空串的哈希：
   ```
   H(entity-body) = <algorithm>("")
   例如选用 SHA-256 时：
   H(entity-body) = SHA-256("") =
   "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
   ```
8. UAS 必须能够正确处理 Authorization/Proxy-Authorization 中收到的 `qop` 参数，UAC 必须能够正确处理 WWW-Authenticate 与 Proxy-Authenticate 中收到的 `qop` 参数。但出于向后兼容，对基于 [RFC3261] 的客户端与服务器而言，「接收 `qop`」仍是可选的。若未指定 `qop`，默认值为 `auth`。UAS 必须始终在 WWW-Authenticate 与 Proxy-Authenticate 中发送 `qop`；UAC 必须在任何产生的授权头部字段中发送 `qop`。

`Authentication-Info` 头部字段的 usage 继续被允许，因为它提供消息体的完整性校验并支持相互认证。

### 2.7 SIP 的 ABNF

本文档按如下方式更新 SIP 的 ABNF [RFC5234]：

```
request-digest = LDQUOT *LHEX RDQUOT
```

十六进制位数的多少由所用算法取值的长度隐含，最小长度为 32。当 UAC 尚未收到挑战时，允许参数取空值（空串）。并把 `algorithm` 参数扩展为允许注册表中的任何算法：

```
algorithm =  "algorithm" EQUAL ( "MD5" / "MD5-sess" / "SHA-256" /
             "SHA-256-sess" / "SHA-512-256" / "SHA-512-256-sess" / token )
```

## 3 安全考虑

本规范为 Digest 用户认证增加了新的安全算法。过时的 MD5 仅为与 [RFC2617] 向后兼容而保留，但不建议使用。

> 这使系统面临路径上攻击者实施降格（downgrade）攻击的可能。应对该类攻击最有效的方式是：要么验证客户端并据此挑战，要么通过不再支持 MD5 来移除这层向后兼容。Digest 方案的详细安全讨论见 [RFC7616] 第 5 节。

## 4 IANA 考虑（IANA Considerations）

[RFC7616] 定义了 "Hash Algorithms for HTTP Digest Authentication" IANA 注册表以简化未来引入新算法；本文档规定该注册表中定义的算法可以用于 SIP 摘要认证。本文档没有 IANA 动作。

> 译注：本规范是 RFC 3261 §22.4 的现代替代。落地时注意三点：①`algorithm` 参数从只能 MD5 变为注册表内任意值，摘要长度从 32 位十六进制变为最多 64 位（`request-digest` 的 ABNF 已相应放宽）；②`qop` 从「可选发送」升级为服务器必须发送、客户端收到就必须回，缺省按 `auth` 处理；③同一 realm 的多挑战必须使用不同算法，且客户端默认取最顶端它所支持的那一个——这决定了服务端下发顺序即策略。

---

# 第二十一篇 RFC 8898 — SIP 的第三方令牌认证与授权

> Third-Party Token-Based Authentication and Authorization for Session Initiation Protocol (SIP)
> 作者：R. Shekh-Yusef（Auth0）、C. Holmberg（Ericsson）、V. Pascual（Nokia） ｜ 类别：Standards Track ｜ 发布：2020 年 9 月 ｜ Updates: RFC 3261
> 官方链接：<https://www.rfc-editor.org/info/rfc8898/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc8898.txt>

## 摘要

本文档为 SIP 定义 "Bearer" 认证方案，以及一种把用户认证与 SIP 注册授权委托给第三方的机制，其基础是 OAuth 2.0 框架与 OpenID Connect Core 1.0。本文档还更新 RFC 3261，给出「UAC 收到包含多个 WWW-Authenticate/Proxy-Authenticate 头部字段的 401/407 响应时」应如何响应的指南。

## 1 引言

SIP [RFC3261] 使用与 HTTP [RFC7230] 相同的用户认证框架：一种简单的挑战-响应机制，允许 SIP UAS、代理或注册器挑战 UAC 的请求，并允许 UAC 在响应挑战时提供认证信息。

- OAuth 2.0 [RFC6749] 定义了基于令牌的授权框架，使 OAuth 客户端可以代表其用户访问资源。
- OpenID Connect Core 1.0 [OPENID] 在 OAuth 2.0 之上定义了简单的身份层，使 OAuth/OpenID 客户端能够基于专用授权服务器（AS，称为 OpenID 提供者 OP）所执行的认证来验证用户身份，并获取用户的基本资料信息。

本文档定义的这种用户认证可以实现单点登录（SSO）——用户认证一次即可访问 SIP 与非 SIP 业务。

### 1.1 术语

关键词按 BCP 14 [RFC2119][RFC8174] 解释，且仅在全大写时适用。

### 1.2 适用范围

本文档覆盖「使用允许 UAC 从 AS 取得 access token 的授权（grant）」的情形；不覆盖 UAC 无法取得 access token 的情形（例如 authorization code grant）。

### 1.3 令牌类型与格式

用于第三方授权的令牌取决于 AS 的类型。OAuth AS 向授权成功的 UAC 提供：Access Token（UAC 用它向 SIP 服务器出示以获得服务）与 Refresh Token（UAC 拿它向 AS 刷新已过期的 access token）。OP 额外返回：ID Token（含与该用户关联的 SIP URI 及其他由 UAC 消费的用户细节）。

令牌有两种表示格式：Structured Token（结构化令牌）——由包含该令牌各声明（claims）的结构化对象构成，例如 [RFC7519] 定义的 JWT；Reference Token（引用令牌）——由一段不透明字符串构成，用于换取令牌及其声明的细节，见 [RFC6749]。

> access token 以两者之一表示；refresh token 通常是引用格式（因为只有签发它的 AS 消费它）；ID token 定义为 JWT 形式的结构化令牌。

### 1.4 示例流程

① 注册（图 1，注册器告知 UAC 该从哪个 AS 取 token）

```
     UAC                         Registrar                         AS/OP
     | [1] REGISTER              |                               |
     |------------------------------>|                           |
     | [2] 401 Unauthorized      |                               |
     |  WWW-Authenticate: Bearer "authz_server"="<authz_server>" |
     |<------------------------------|                           |
     | [3] UAC 通过规范外机制与 AS 交互并取得令牌 ===============>|
     | [4] REGISTER              |                               |
     |  Authorization: Bearer <access_token>                     |
     |------------------------------>|                           |
     |                               | [5] HTTP POST /introspect |
     |                               |     {access_token}(可选)  |
     |                               |------------------------------>|
     |                               | [6] 200 OK {metadata}(可选)|
     | [7] 200 OK                |                               |
     |<------------------------------|                           |
```

步骤说明：[1] UAC 不带凭证发送 REGISTER；[2] 注册器以 401 挑战，并在响应中给出「应联系的 AS」信息；[3] UAC 通过规范外机制（可参考 [RFC8252] 的原生应用机制）与 AS 交互，AS 认证用户并下发访问 SIP 业务所需令牌；[4] UAC 用新取得的 access token 重试 REGISTER；注册器校验该 token——若是引用令牌，注册器可以按 [RFC7662] 执行 introspection（步骤 [5][6]）以获取更多信息与 scope，否则校验通过后直接检查其 claims 并据以行动；[7] 校验接受后返回 200（OK）。

② AS 信息预配置的注册（图 2）：步骤 [1] UAC 先与 AS 交互取令牌；[2] 带 `Authorization: Bearer <access_token>` 发起 REGISTER；[3][4] 注册器可选地做 introspection；[5] 返回 200（OK）。

## 2 SIP 程序

[RFC3261] 第 22 章定义了 Digest 机制的 SIP 程序。同样的程序适用于 "Bearer" 机制，但按本节所述修改。

### 2.1 UAC 行为

#### 2.1.1 获取令牌与响应挑战

UAC 不带凭证（或凭证无效）发送请求时，可能收到带 WWW-Authenticate 的 401，或带 Proxy-Authenticate 的 407。

- 若 WWW-Authenticate 或 Proxy-Authenticate 表明使用 "Bearer" 方案且含有 AS 地址，UAC 依据本地配置联系该 AS 以获取令牌，并带上所请求的 scope（图 1）。
- UAC 必须把 401/407 中收到的 AS URL 与 UAC 上配置的受信任 AS 列表比对，以防止客户端盲目使用任何提供的 AS 所带来的若干类潜在漏洞。
- 认证用户并获取令牌的具体 OAuth2 流程超出本文档范围。AS 地址可能已通过配置为 UAC 所知，此时 UAC 可以在发送 SIP 请求之前就先向 AS 取令牌（图 2）。原生应用的程序见 [RFC8252]：使用该机制时，UAC 的用户会被引导通过 web 浏览器与 AS 交互，从而允许 AS 提示用户做多因素认证、把用户重定向到第三方身份提供者，并支持使用 SSO 会话。
- 返回给 UAC 的令牌取决于 AS 类型：OAuth AS 提供 access token 与可选的 refresh token [RFC6749]。refresh token 只在 UAC 与 AS 之间使用；若 AS 提供了 refresh token，UAC 应在当前 access token 过期前用它向 AS 申请新的 access token（[RFC6749] §1.5）；若未提供，UAC 需要重新认证用户才能取得新的 access token。OP 额外返回 ID token，其中含关于「AS 对用户所作认证」的声明，并可能包含其他可选的用户声明（例如 SIP URI），由 UAC 消费并随后用于向注册器注册。
- 若 UAC 收到含多个 WWW-Authenticate/Proxy-Authenticate、针对同一 realm 使用不同认证方案挑战的 401/407 响应，UAC 依据本地政策为它所支持的其中一种方案提供凭证。
  > 注：本文写作时尚未定义「UAC 收到多种不同认证方案」时的详细程序，未来规范可能会定义。
  > 注：AS 地址可能已为 UAC 所知（如通过配置），此时 UAC 可以在发送不带凭证的 SIP 请求之前就联系 AS 取得 access token。

#### 2.1.2 保护 access token

[RFC6749] 要求 access token 在传输过程中用 TLS 保护。然而 SIP 使用中间代理，而 TLS 在保护 SIP 信令时只提供逐跳保护。因此必须以「只有被授权的 SIP 服务器才能访问」的方式保护 access token：

> 支持本文档的 SIP 端点，在 SIP 请求中携带 access token 时，必须使用加密的 JWT [RFC7519] 来编码与保护 access token——除非使用了其他能保证「只有被授权的 SIP 端点能访问该 access token」的机制。TLS 仍可按 [RFC6749] 用于保护 SIP 端点与 AS 之间的流量。

#### 2.1.3 REGISTER 请求

适用于「UAC 已收到含 Bearer 方案的挑战并按 §2.1.1 取得令牌」的情形：

- UAC 发送 REGISTER，其中 Authorization 头部字段含对该挑战的响应，按 [RFC6750] 在请求中以 "Bearer" 方案携带一个有效的 access token。
- 注意：若存在多种方案的不同挑战，UAC 可能可以用非 Bearer 凭证成功重试该请求。
- 通常 UAC 会为每个新绑定取得一个新的 access token；但依据本地政策，UAC 可以在请求中复用「已用于同一 AOR 的另一绑定」的 access token。
- 若 REGISTER 中所含的 access token 未被接受并收到 401 或 407，UAC 回到 §2.1.1 的程序。

#### 2.1.4 non-REGISTER 请求

- UAC 发送请求时，必须包含一个 Authorization 头部字段，按 [RFC6750] 以 "Bearer" 方案携带从挑战所指 AS 取得的有效 access token。依据本地政策，若新请求的目标相同，UAC 可以复用「已用于另一对话或另一独立请求」的 access token。
- 若请求中的 access token 未被接受并收到 401/407，UAC 回到 §2.1.1 的程序。

### 2.2 UAS 与注册器行为

- 当 UAS/注册器收到的请求中不含它可接受的授权凭证时，应当以 401（Unauthorized）挑战该请求。若它选择挑战且愿意接受 access token 作为凭证，则必须在响应中包含一个 WWW-Authenticate，指明 "Bearer" 方案并以 https URI [RFC7230] 编码的形式包含「UAC 可从中取得 access token 的 AS 地址」。
- 当 UAS/注册器收到含带 access token 的 Authorization 的 SIP 请求时，必须按该 access token 类型（结构化或引用）对应的程序（例如 [RFC7519]）校验该 token：
  - 若提供的是已过期的 access token，UAS/注册器必须按 [RFC6750] 第 3 节回复 401；
  - 校验成功，则可按正常 SIP 程序继续处理该请求；
  - 校验失败，必须回复 401。

### 2.3 代理行为

- 当代理收到的请求不含它可接受的授权凭证时，应当以 407（Proxy Authentication Required）挑战。若它选择挑战且愿意接受 access token，必须在响应中包含一个 Proxy-Authenticate，指明 "Bearer" 方案并以 https URI 形式包含 AS 地址。
- 当代理希望认证收到的请求时，必须在请求中查找 `realm` 参数与其 realm 匹配的 Proxy-Authorization 头部字段，且必须成功验证至少一个属于其 realm 的 Proxy-Authorization 凭证。当方案为 "Bearer" 时，代理必须按该 access token 类型对应的程序（例如 [RFC7519]）校验 access token。

## 3 Access Token 声明（Claims）

判定 access token 授予访问哪些类型服务，可以用不同方法；所采用的方法与令牌提供的访问权限，取决于 AS 与注册器之间约定的本地政策。

- 若 access token 编码为 JWT，它包含一份声明列表 [RFC7519]，同时含注册声明与应用专有声明。注册器可以基于这些声明、某种其他机制、或二者的组合来授予服务访问权。
- 若 access token 是引用令牌，注册器将基于某种其他机制授予访问（例如 introspection [RFC7662] 与用户资料查询）。

## 4 WWW-Authenticate 响应头部字段

本节用 ABNF [RFC5234] 描述 "Bearer" 方案用于挑战 UAC 时 WWW-Authenticate 的语法，方式为扩展 [RFC3261] 定义的 `challenge` 参数：

```
challenge  =/  ("Bearer" LWS bearer-cln *(COMMA bearer-cln))
bearer-cln = realm / scope-param / authz-server-param / error-param /
             auth-param
realm              = <defined in RFC 3261>
scope-param        = "scope" EQUAL DQUOTE scope DQUOTE
scope              = <defined in RFC 6749>
authz-server-param = "authz_server" EQUAL DQUOTE authz-server DQUOTE
authz-server       = https-URI
https-URI          = <defined in RFC 7230>
error-param        = "error" EQUAL DQUOTE error DQUOTE
error              = <defined in RFC 6749>
auth-param         = <defined in RFC 3261>
```
**图 3："Bearer" 方案语法**

- `authz_server`：AS 的 HTTPS URI [RFC7230]。UAC 可以用类似 [RFC8414] 定义的机制发现该 AS 的元数据。
- `realm` 与 `auth-param`：定义于 [RFC3261]。按 [RFC3261]，「realm 字符串单独定义保护域」；realm 必须全局唯一，建议包含主机名或域名，且应当是可渲染给用户的人类可读标识。
- `scope` 与 `error`：定义于 [RFC6749]。注册器/代理可用 `scope` 向 UAC 指示「access token 至少需要具备的 scope」；其值是以空格分隔、大小写敏感的字符串列表，由 AS 定义，具体取值超出本文档范围。UAC 会用注册器提供的 scope 去联系 AS 并取得带有该 scope 的合适令牌。`error` 可用于向 UAC 指示错误原因，可能取值为 `invalid_token` 或 `invalid_scope`。

## 5 安全考虑

- OAuth、Bearer 令牌、JWT 的安全考虑分别见 [RFC6749]、[RFC6750]、[RFC7519]，这些考虑同样适用于本文档定义的 SIP 对 access token 的使用。
- 令牌保护：由于 TLS 在 SIP 信令上只提供逐跳保护，access token 必须被保护到「只有授权 SIP 服务器可访问」的程度；支持本文档的 SIP 端点在 SIP 请求中携带 access token 时必须使用加密 JWT，除非有其他等效保证机制。
- SSO 风险：SSO 让用户用一套凭证认证一次即可访问多个 SIP 与非 SIP 业务。一旦 SSO 登录被攻破，这一单点的危害远大于无 SSO 的情形；攻击者还常能用被攻破的账户为受害者尚未开设的其他业务建立 SSO，甚至把某个专用账户切换为 SSO 模式，造成更大范围的攻击。
  > 因此必须采取额外措施保护用于 SSO 的凭证，例如使用长口令而非普通密码、启用多因素认证、以及尽可能使用原生平台浏览器（见 [RFC8252]）。
- 隐私：虽然超出本文档范围，但必须审慎考虑「用于访问这些服务的令牌中所含的声明」，以确保访问这些服务的用户的隐私（本规范已要求对表示 access token 的 JWT 做加密）。参与 SSO 的双方都应当提供让用户切断 SSO 关系的机制，使得已发生的泄露能够被不费力地缓解。SSO 认证系统的运营者能接触到用户登录了哪些站点与业务、甚至一定程度上的使用模式等私密信息，应当在隐私声明与政策中明确指出，让用户了解选择 SSO 时在便利与隐私之间的取舍。
- scope 建议：若注册器可以选择提供不同等级的服务，则建议它在响应中包含 scope，用以指示「完成注册并访问基本业务所需的最小 scope」。access token 可能包含更大的 scope，使用户获得超出基本业务的更高级特性；在 SIP 中通常由 AS 管理员决定为给定用户提供何种级别的访问。
- AS 信任校验：UAC 必须把 401/407 中收到的 AS URL 与本地配置的受信任 AS 列表比对，以防盲目使用任意 AS 带来的多类漏洞。

## 6 IANA 考虑

在 "Session Initiation Protocol (SIP) Parameters" 注册表的 "Header Field Parameters and Parameter Values" 子注册表（<https://www.iana.org/assignments/sip-parameters>）中，为 Proxy-Authenticate 与 WWW-Authenticate 两个头部字段各新增以下参数（Predefined Values 均为 No，Reference 为 RFC 8898）：

| Parameter Name | Predefined Values | Reference |
|----------------|-------------------|-----------|
| `authz_server` | No | RFC 8898 |
| `error` | No | RFC 8898 |
| `scope` | No | RFC 8898 |

> 译注：本规范是 SIP 走向现代身份体系的关键一篇。落地顺序建议：①在 401/407 的 WWW-Authenticate/Proxy-Authenticate 中用 `Bearer realm=..., authz_server="https://...", scope="..."` 下发 AS 与最小 scope；②客户端必须校验 `authz_server` 是否在本机可信列表内（否则拒绝）；③在 Authorization 中回 `Bearer <token>`，且 access token 必须用加密 JWT 承载——这是本规范新增的硬要求，因为 TLS 只能保护逐跳；④服务器侧必须按 token 类型（JWT 本地验签 / 引用令牌走 introspection）校验，过期或无效一律 401。

---

# 第二十二篇 RFC 8996（BCP 195）— 弃用 TLS 1.0 与 TLS 1.1

> Deprecating TLS 1.0 and TLS 1.1
> 作者：K. Moriarty（CIS）、S. Farrell（Trinity College Dublin） ｜ 类别：Best Current Practice（BCP 195） ｜ 发布：2021 年 3 月 ｜ Obsoletes: RFC 5469、RFC 7507 ｜ Updates: 含 RFC 3261 在内的 84 篇 RFC
> 官方链接：<https://www.rfc-editor.org/info/rfc8996/> ｜ 原文：<https://www.rfc-editor.org/rfc/rfc8996.txt>

## 摘要

本文档正式弃用（deprecate）TLS 1.0（RFC 2246）与 TLS 1.1（RFC 4346），相应地这两份文档已移为 Historic 状态。这两个版本缺乏对当前推荐密码算法与机制的支持，且各类政府与行业的 TLS 应用规范现已要求避免使用这些旧版本。TLS 1.2 早在 2008 年即成为 IETF 协议的推荐版本（随后在 2018 年被 TLS 1.3 废弃），这已为离开旧版本留足时间。从实现中移除对旧版本的支持，可以缩小攻击面、减少误配置的机会，并简化库与产品的维护。

本文档同时弃用 DTLS 1.0（RFC 4347），但不弃用 DTLS 1.2（DTLS 也没有 1.1 版本）。本文档更新了多篇规范性引用 TLS 1.0 或 1.1 的 RFC，并更新 RFC 7525 中的 TLS 使用最佳实践——因此它属于 BCP 195。

## 1 引言

RFC 7525（BCP 195）基于 TLS 1.2，其撰写时 TLS 1.0/1.1 尚未被弃用。弃用的主要理由（原文列举）包括：

- 这两个版本的大多数密码套件已被从注册表中移除（许多 TLS 注册项被 [RFC8447] 更新，表明 IETF 不再推荐这些条目）；
- 握手完整性依赖 SHA-1 哈希；
- 对等体认证依赖 SHA-1 签名；
- 支持四个 TLS 协议版本会增加误配置的可能性；
- 至少一个广泛使用的库已计划在后续版本中放弃 TLS 1.1 与 TLS 1.0 支持；使用这类库的产品若还要支持 TLS 1.0/1.1，就只能停留在旧版本库上，这显然是不可取的。

弃用这些版本，意在为开发者提供「不再支持旧 (D)TLS 版本、迁移到最低 (D)TLS 1.2」的额外依据，也帮助产品团队逐步淘汰旧版本支持，以降低攻击面与维护范围。

### 1.1 被本文更新的 RFC

本文更新下列规范性引用 TLS 1.0 / TLS 1.1 / DTLS 1.0 的 RFC，更新内容是使这些旧版本的使用作废（obsolete）、禁止回退（fallback）到这些版本：把「最低协议版本为 TLS 1.0 或 TLS 1.1」的表述替换为 TLS 1.2，把「最低版本为 DTLS 1.0」替换为 DTLS 1.2；把「TLS 1.0 是部署最广泛、互操作性最好的版本」这类陈述直接删除且不作替换。

被更新清单（84 篇，含本合订本收录的 RFC 3261）：RFC 3261、3329、3436、3470、3501、3552、3568、3656、3749、3767、3856、3871、3887、3903、3943、3983、4097、4111、4162、4168、4217、4235、4261、4279、4497、4513、4531、4540、4582、4616、4642、4680、4681、4712、4732、4743、4744、4785、4791、4823、4851、4964、4975、4976、4992、5018、5019、5023、5024、5049、5054、5091、5158、5216、5238、5263、5281、5364、5415、5422、5456、5734、5878、5953、6012、6042、6083、6084、6176、6347、6353、6367、6460、6614、6739、6749、6750、7030、7465、7525、7562、7568、8261、8422。

> 其中 [RFC7562]、[RFC6042]、[RFC5456]、[RFC5024]、[RFC4540]、[RFC3656] 的状态变更经独立提交编辑（ISE）许可。另有 [RFC3316]、[RFC3489]、[RFC3546]、[RFC3588]、[RFC3734]、[RFC3920]、[RFC4132]、[RFC4244]、[RFC4347]、[RFC4366]、[RFC4492]、[RFC4507]、[RFC4572]、[RFC4582]、[RFC4934]、[RFC5077]、[RFC5081]、[RFC5101]、[RFC5953] 等已废弃但仍在此列出并标记为被本文更新，以重申「凡使用废弃协议之处都应改用现代 TLS」。[RFC6460]、[RFC4744]、[RFC4743] 已是 Historic，同样列出以重申这一点。[RFC6462]… 另注：[RFC4642] 已被 [RFC8143] 更新（其改动与本文重叠但不完全相同）；[RFC6614] 对「TLS 1.1 或更高」的要求被更新为「TLS 1.2 或更高」。
> [RFC5469] 规定的 DES 与 IDEA 密码套件早已被 [RFC5246] 从 TLS 1.2 中移除，由于其使用被定义的那些 TLS 版本现已全部 Historic，[RFC5469] 也移为 Historic。
> [RFC7507] 定义的 version-fallback SCsv（Signaling Cipher Suite Value）用于检测客户端与服务器协商了低于其最高共享版本的 (D)TLS；TLS 1.3 [RFC8446] 已通过 ServerHello.Random 中的哨兵值实现了该目的。既然 (D)TLS 1.2 之前的版本已全部弃用，实现要协商到低于最高共享版本就只能「支持 1.3 但协商到 1.2」，而支持 1.3 就意味着支持 ServerHello.Random 机制——因此 [RFC7507] 的功能已被取代，本文将其标记为 Obsolete。

### 1.2 术语

关键词按 BCP 14 [RFC2119][RFC8174] 解释，且仅在全大写时适用。

## 2 弃用的支持依据

针对 TLS 1.0/1.1 的具体攻击及其缓解措施详见 [NIST800-52r2]、[RFC7457] 及其引用的其他 RFC。尽管针对当前已知漏洞已发展出缓解措施，但旧协议版本将来发现的任何问题，在不支持这些旧协议的较新库版本中可能得不到缓解。

NIST 的理由（引自 [NIST800-52r2] §1.1「TLS 历史」，经许可转载）要点：

- TLS 1.1（RFC 4346）为解决 TLS 1.0 中发现的弱点而开发，主要在「初始化向量（IV）选择」与「填充错误处理」两方面：IV 改为显式以阻止针对 CBC 模式的某类攻击；填充错误被当作「消息认证码错误」而非「解密失败」处理。RFC 4346 还承认存在依赖 MAC 计算时间的 CBC 攻击，防御要求实现「无论是否存在填充错误都以相同方式处理记录」。
- TLS 1.2（RFC 5246）在哈希函数方面做了多项密码学增强，可使用或指定 SHA-2 族算法用于哈希、MAC 与 PRF 计算，并增加了 AEAD 密码套件。
- TLS 1.3（RFC 8446）代表 TLS 的重大变化：全新握手协议、基于 HKDF 的新密钥派生过程，并移除了使用 RSA 密钥传输、静态 DH 密钥交换、CBC 模式或 SHA-1 的密码套件。许多为 TLS 1.2 及更早版本定义的扩展不能用于 TLS 1.3。

## 3 TLS 1.0/1.1 中的 SHA-1 使用问题

TLS 1.0 与 TLS 1.1 的完整性都依赖对所交换消息的 SHA-1 累计哈希。这使得能够执行 2^77 次运算的攻击者就能对握手实施降格（downgrade）攻击——远低于可接受的现代安全裕度。

同理，握手的认证依赖用 SHA-1 哈希、或 MD5+SHA-1 拼接（并不比单用 SHA-1 强多少）做出的签名，使攻击者在能够攻破已被严重削弱的 SHA-1 时即可冒充服务器。TLS 1.0 与 1.1 都不允许对端在 ServerKeyExchange 或 CertificateVerify 消息中选择更强的哈希，因此唯一的升级路径就是使用更新的协议版本。（细节见 [Bhargavan2016]。）

## 4 不得使用 TLS 1.0

> TLS 1.0 不得被使用。从任何 TLS 版本协商到 TLS 1.0 都不得被允许。

任何别的 TLS 版本都比 TLS 1.0 更安全；虽然 TLS 1.0 可配置为阻止某些类型的截获，但应优先使用可用的最高版本。

实操上：

- 客户端不得发送 `ClientHello.client_version = {03,01}` 的 ClientHello；
- 服务器不得发送 `ServerHello.server_version = {03,01}` 的 ServerHello；
- 任何一方收到协议版本为 {03,01} 的 Hello 消息，必须回应 `protocol_version` 告警并关闭连接。
- 历史上 TLS 规范对「发送 ClientHello 时记录层版本号（TLSPlaintext.version）可以取什么」并不明确。[RFC5246] 附录 E 指出 TLSPlaintext.version 可以为最大化互操作性而选取（但未指明理想值）。该指南仍然适用，因此：TLS 服务器必须接受 ClientHello 记录层版本号为任意 {03,XX}（含 {03,00}），但不得协商 TLS 1.0。

## 5 不得使用 TLS 1.1

> TLS 1.1 不得被使用。从任何 TLS 版本协商到 TLS 1.1 都不得被允许。

规则与 §4 完全对称，只是版本号为 `{03,02}`：客户端不得发送 `client_version={03,02}`；服务器不得发送 `server_version={03,02}`；收到版本为 {03,02} 的 Hello 必须回 `protocol_version` 告警并关闭连接；服务器必须接受任意 {03,XX}（含 {03,00}）的记录层版本号，但不得协商 TLS 1.1。 任何更新版本都比 TLS 1.1 更安全；TLS 1.1 在库中的支持正在减少，若旧库无法便捷地修复攻击缓解，将继续影响安全。

## 6 对 RFC 7525 的更新

[RFC7525]「Recommendations for Secure Use of TLS and DTLS」即 BCP 195，是基于 TLS 1.2 的现行最佳实践；它成文时 TLS 1.0/1.1 尚未弃用，故被本文专门点名更新：

- 对 [RFC7525] §3.1.1，把 SHOULD NOT 改为 MUST NOT：
  - 实现不得协商 TLS 1.0 [RFC2246]。理由：TLS 1.0（1999 年发布）不支持许多现代强密码套件；对 CBC 套件缺少每记录 IV，且不告警常见填充错误。
  - 实现不得协商 TLS 1.1 [RFC4346]。理由：TLS 1.1（2006 年）相比 1.0 是安全改进，但仍不支持某些更强的密码套件。
- 对 [RFC7525] §3.1.2，把 SHOULD NOT 改为 MUST NOT 并增补对 RFC 6347 的引用：
  - 实现不得协商 DTLS 1.0 [RFC4347][RFC6347]。（DTLS 1.0 对应 TLS 1.1，理由同上。）

## 7 运营考虑

本文档是 BCP 195 的组成部分，反映 IETF 在该时点对 TLS/DTLS 最佳实践的理解。尽管 TLS 1.1 自 [RFC5246]（2008）出版后即已废弃、DTLS 1.0 自 [RFC6347]（2012）出版后即已废弃，但仍可能存在不支持 (D)TLS 1.2 或更高版本的在运系统。对需要与这类系统通信的系统采用本文件的实践，会导致无法互操作；反之，为继续与它们互操作而无视本文件的建议，则会承担一定风险。风险的性质见 §2 与 §3——在决定多快采纳本文件的建议时，应把这些风险与可能的缓解因素、以及升级相关系统本身固有风险一并权衡。

## 8 安全考虑（Security Considerations）

本文档弃用两个旧 TLS 版本与一个旧 DTLS 版本，理由已在前述章节说明。支持的协议数量越少、且移除回退选项时，攻击面就越小。

## 9 IANA 考虑（IANA Considerations）

本文无 IANA 动作。

> 译注：对 SIP 的直接影响：RFC 3261 §26.2.1/§26.3.1 中「代理/重定向服务器/注册器必须实现 TLS、至少支持 `TLS_RSA_WITH_AES_128_CBC_SHA`」的表述，经本 BCP 更新后应理解为：SIP 的 TLS 连接最低必须协商 TLS 1.2（推荐 1.3），禁止回退到 TLS 1.0/1.1；SBC、互通网关、软交换与 SIP 电话的 TLS 握手必须对 {03,01}/{03,02} 直接回 `protocol_version` 告警并断链。但注意 §4/§5 的互操作细节：握手阶段的记录层版本号仍要接受任意 `{03,XX}`（含 `{03,00}`），否则某些客户端会连不上。

---

# 附录 A 术语与规范性用语中英对照表

> 译文中协议方法名、头部字段名、URI、参数名、ABNF 规则与报文示例均保留英文原样。下列术语按首次出现顺序给出中英对照与含义速查，便于在长文中快速定位。

| 英文（原词保留） | 中文首次出现时的对照 | 含义 / 备注 |
|------------------|---------------------|-------------|
| **SIP** | 会话初始协议（Session Initiation Protocol） | 应用层信令协议，核心规范为 RFC 3261 |
| **SIPS** | 安全的 SIP URI 方案（`sips:`） | 用于请求「每一跳均用 TLS」的 URI 方案 |
| **SDP** | 会话描述协议（Session Description Protocol） | 描述媒体会话参数的协议（RFC 2327 → 4566） |
| **UA / UAC / UAS** | 用户代理 / 用户代理客户端 / 用户代理服务器 | 端点设备；UAC 发请求、UAS 回响应 |
| **B2BUA** | 背对背用户代理（Back-to-Back User Agent） | 同时充当 UAS 与 UAC 的逻辑实体，维护对话状态 |
| **proxy / proxy server** | 代理 / 代理服务器 | 转发请求/响应的中间元素，可分叉、记录路由 |
| **registrar** | 注册器 | 接受 REGISTER、维护位置服务的 UAS |
| **redirect server** | 重定向服务器 | 用 3xx 把请求指向替代 URI 的 UAS |
| **location service** | 位置服务 | 保存 AOR → contact 绑定的抽象数据库 |
| **AOR** | 记录地址（Address-of-Record） | 用户的「公共地址」，例如 `sip:alice@example.com` |
| **contact (address)** | 联系地址 | 可直达 UA 的 URI（可含 IP 或 FQDN） |
| **binding** | 绑定 | AOR 与某个 contact 的对应关系 |
| **register / registration** | 注册 | 用 REGISTER 在注册器中建立/更新绑定 |
| **dialog** | 对话 | 由 Call-ID + From tag + To tag 唯一标识的点对点 SIP 关系 |
| **early dialog** | 早期对话 | 由 1xx 响应建立的 dialog，2xx 后转为 confirmed |
| **transaction** | 事务 | 一个请求与该请求的最终响应（及 INVITE 非 2xx 时的 ACK） |
| **INVITE / non-INVITE transaction** | INVITE 事务 / non-INVITE 事务 | INVITE 事务使用三次握手，其他方法使用两次握手 |
| **method** | 方法 | SIP 请求动作：INVITE、ACK、BYE、CANCEL、REGISTER、OPTIONS 等 |
| **forking** | 分叉 | 代理把同一请求发往多个目的地 |
| **parallel / sequential forking** | 并行 / 串行分叉 | 分叉时各分支同时发起或依序发起 |
| **Record-Route / Route** | 路由记录 / 路由 | 前者由代理写入，指示后续请求沿此路径；后者由 UAC 使用 |
| **Via** | 经由 | 指示响应回送路径与事务 ID（branch 参数） |
| **branch** | 分支 | Via 参数，本规范中必须以 `z9hG4bK` 开头 |
| **tag** | 标签 | From/To 中用于标识对话的不透明令牌 |
| **CSeq** | 命令序列 | 头部字段，含序列号与方法名 |
| **offer/answer** | 要约/应答 | SDP 协商模型 |
| **re-INVITE** | 对话内 INVITE | 用于修改既有会话参数 |
| **target refresh request** | 目标刷新请求 | 能更新对话远端目标 URI 的请求（如 re-INVITE，不含 ACK） |
| **TU** | 事务用户（Transaction User） | 位于事务层之上的逻辑层（UAC/UAS/Proxy Core） |
| **loose / strict routing** | 宽松 / 严格路由 | 严格路由是 RFC 2543 的旧机制，本文档已废弃 |
| **Digest / Basic authentication** | 摘要 / 基本认证 | SIP 强制使用 Digest，禁止 Basic |
| **realm / nonce / qop** | 域 / 一次性数 / 保护质量 | Digest 挑战的关键参数 |
| **TLS / IPSec** | 传输层安全 / IP 安全协议 | SIP 推荐的逐跳安全机制；本合订本中 TLS 1.0/1.1 已被 RFC 8996 弃用 |
| **S/MIME** | 安全 MIME | 端到端保护消息体（签名/加密） |
| **CMS / JWT / JWS / JWE** | 加密消息语法 / JSON Web Token / 签名 / 加密 | 用于现代 S/MIME 与第三方令牌认证 |
| **SUBSCRIBE / NOTIFY** | 订阅 / 通知 | RFC 6665 事件通知框架的方法 |
| **Event Package** | 事件包 | 在 SUBSCRIBE/NOTIFY 框架上定义具体状态语义的扩展 |
| **Presence / dialog-info / message-summary** | 在线状态 / 对话信息 / 消息摘要 | 常见事件包示例 |
| **Subscription-State** | 订阅状态 | NOTIFY 必备头部，取值 active/pending/terminated |
| **outbound / flow token** | outbound 机制 / 流令牌 | RFC 5626 让 UA 主动建立的 flow 可被代理复用 |
| **instance-id / reg-id** | 实例 ID / 注册 ID | UA 的唯一标识 + 每个 flow 的序号 |
| **connected identity** | 已连接身份 | RFC 4916 在对话中段通过 From URI 传达的真实通话方身份 |
| **shared appearance / BLA/MLA/SCA** | 共享外观 / 桥接/多线/共享呼叫外观 | RFC 7463 的集团电话特性 |
| **Appearance Agent / State Agent** | 外观代理 / 状态代理 | 维护组内共享对话状态的中心实体 |
| **Alert-Info / alert URN** | 提醒信息 / 提醒 URN | RFC 7462 用 `urn:alert:...` 表达呼叫场景语义 |
| **name-addr / addr-spec** | 命名地址 / 裸地址 | RFC 8217 澄清：含 `,`、`;`、`?` 时必须使用 name-addr |
| **GRUU** | 全局可路由 UA URI | RFC 5627，可直达特定 UA 实例的 URI |
| **PRACK / UPDATE** | 临时响应确认 / 对话内状态更新 | 与 SUBSCRIBE/NOTIFY 共同构成对话内控制工具 |
| **re-INVITE** | 对话内重发的 INVITE 请求 | RFC 6141 澄清其会话状态变更与错误响应语义 |
| **target-refresh request** | 目标刷新请求 | 可修改对话远端目标的请求；RFC 6141 澄清其并非原子操作 |
| **dialog's local / remote target URI** | 对话的本地 / 远端目标 URI | 前者是 UA 放入所发 Contact 的 URI，后者是从对端收到的 URI |
| **glare** | 同时发出 offer 的冲突 | RFC 3264 §4 定义，按 RFC 3261 §14.1/14.2 处理 |

## 规范性关键词（RFC 2119 / 8174）

| 英文 | 中文 | 强度 |
|------|------|------|
| MUST / REQUIRED / SHALL | 必须 / 要求 | 绝对要求 |
| MUST NOT / SHALL NOT | 不得 / 禁止 | 绝对禁止 |
| SHOULD / RECOMMENDED | 应当 / 建议 | 强烈建议，存在合理例外 |
| SHOULD NOT / NOT RECOMMENDED | 不应 / 不建议 | 通常应当避免 |
| MAY / OPTIONAL | 可以 / 可选 | 完全允许，不强制 |

> 译文中仅当这些词以全大写出现时才按上述强度解释（RFC 8174 的澄清）。

# 附录 B 22 篇 RFC 的更新与被更新关系图

> 本附录给出 22 篇 RFC 之间、以及它们与 RFC 3261 之间的「Updates / Obsoletes」关系。读图说明：
> - 实线箭头 "X → Y" 表示 X updates Y（X 对 Y 做规范性修订但 Y 仍生效）；
> - 双实线箭头 "X ⇛ Y" 表示 X obsoletes Y（X 取代 Y，Y 进入 Historic 或不再作为现行规范）；
> - 虚线表示「间接依赖/参考」（例如 S/MIME 与 Digest 的依赖）。

```
                               +-----------------------+
                               |       RFC 3261        |
                               |  (SIP Core, 2002-06)  |
                               +----------+------------+
                                          |
      +------------------+----------------+----------------+-------------------+
      |                  |                |                |                   |
      |                  |                |                |                   |
+-----v------+ +---------v-------+ +------v------+  +------v------+   +-------v--------+
| RFC 3265   | | RFC 3853        | | RFC 4320    |  | RFC 4916    |   | RFC 5621       |
| (Events    | | (AES for        | | (non-INVITE |  | (Connected  |   | (Message Body  |
|  2002)     | |  S/MIME)        | |  txn)       |  |  Identity)  |   |  Handling)     |
+-----+------+ +-----------------+ +-------------+  +-------------+   +----------------+
      |
      ⇛ obsoletes
      |
+-----v------+   updates
| RFC 6665   |<--------------------+ RFC 4660 (未收录)
| (Events    |
|  2012)     |
+------------+

                 +--------------------+       +-----------------------+
                 | RFC 5393           |       | RFC 6026              |
                 | (fork amplification|       | (2xx to INVITE txn    |
                 |  + Max-Breadth)    |       |  correct handling)    |
                 +--------------------+       +-----------------------+
                           |                           |
                           +--------- updates ---------+
                                       |
                                       v
                               +-------+--------+
                               |   RFC 3261     |
                               +-------+--------+

+-------------------+  +-------------------+  +-------------------+  +------------------+
| RFC 5626 (outbound|  | RFC 5630 (SIPS)   |  | RFC 5922 (Domain  |  | RFC 5954 (IPv6   |
|  client flows)    |  |                   |  |  Certs)           |  |  ABNF + URI cmp) |
+-------------------+  +-------------------+  +-------------------+  +------------------+
         \                      |                      |                      |
          \                     |                      |                      |
           +----- updates ------+----------------------+----------------------+
                                 |
                                 v
                         +-------+--------+
                         |   RFC 3261     |
                         +----------------+

+---------------------+  +-----------------------+  +--------------------+
| RFC 6878 (Priority  |  | RFC 8217 (name-addr   |  | RFC 8760 (Digest   |
|  IANA registry)     |  |  clarifications)      |  |  SHA-256/512-256)  |
+---------------------+  +-----------------------+  +--------------------+
           \                      |                         |
            \                     |                         |
             +---- updates -------+----------- updates -----+
                                  |
                                  v
                          +-------+--------+
                          |   RFC 3261     |
                          +----------------+

+-----------------------+  +-----------------------+  +-------------------------+
| RFC 7462 (Alert-Info  |  | RFC 7463 (Shared      |  | RFC 8591 (SIP messaging |
|  URNs)                |  |  Appearances)         |  |  with S/MIME)           |
+-----------------------+  +-----------------------+  +-------------------------+
           \                      |                          |
            \                     |                          |
             +---- updates -------+---------- updates -------+
                                  |
                                  v
                          +-------+--------+
                          |   RFC 3261     |
                          +----------------+

+-----------------------+  +----------------------------------------+
| RFC 8898 (3rd-party   |  | RFC 8996 (BCP 195) — Deprecating       |
|  OAuth/Bearer for SIP)|  | TLS 1.0 / TLS 1.1 — Updates 74 RFCs,   |
+-----------------------+  | including RFC 3261                     |
         \                 +----------------------------------------+
          \                              |
           +----------- updates ---------+
                                        |
                                        v
                                +-------+--------+
                                |   RFC 3261     |
                                +----------------+

+-----------------------+
| RFC 6141 (re-INVITE   |
|  + target refresh)    |
+-----------------------+
           |
           +----------- updates ---------+
                                        |
                                        v
                                +-------+--------+
                                |   RFC 3261     |
                                +----------------+
```

> 阅读顺序建议（从核心到外围）：
> 1. RFC 3261（SIP 核心）；
> 2. 事务与 re-INVITE 补丁：4320 → 6026 → 6141 → 5393 → 5626；
> 3. 消息体与安全：5621 → 3853 → 5922 → 8760 → 8591；
> 4. 事件与身份：3265 → 6665 → 4916；
> 5. 路由与 URI：5954 → 5630 → 8217 → 7462；
> 6. 业务特性与认证：7463 → 6878 → 8898；
> 7. 全局安全基线：8996（所有 TLS 实现必读）。

