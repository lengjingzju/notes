# SIP协议详解

- **日期**：2026-12-10
- **版本**：v0.0.1
- **链接**：https://github.com/lengjingzju/notes
- **说明**：本文由腾讯混元4.0生成校验。

> 本书依据 SIP 基础规范及其后续修订编写，按知识点关系组织为 16 章，第01章是绪论；第 02、03 章按同类讲语法与要素；第 04 至 06 章按呼叫阶段讲上线、建立、存续、修改与终止；第 07 至 09 章按网络层次讲代理路由、事务状态机与承载传输；第 10、11 章按同类讲安全与扩展；第 12 至 14 章讲报文、综合与实现；第 15、16 章为索引与规范演进。

---

## 目录

[TOC]

---

## 第01章 绪论

**本章提要**：本章界定会话初始协议（SIP）的研究对象、分层模型与核心抽象，并说明全书的组织方式。

**学习目标**：能够说明信令与媒体、身份与位置、路径与终点三组分离关系；能够区分事务、对话与会话三张时间表；掌握按呼叫阶段与按知识同类两条研读线索。

**组织方式**：第 1 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 1.1 | 协议的定位 | 1 |
| 1.2 | 三张时间表 | 1 |
| 1.3 | 全书的组织方式 | — |
| 1.4 | 形式化描述与状态图 | — |
| 1.5 | 本章术语精解 | — |
| 1.6 | 本章小结 | — |

> 分层模型与三张时间表是全书的状态基线

```mermaid
flowchart LR
    A["语法与编码层"] --> B["传输层"]
    B --> C["事务层"]
    C --> D["事务用户层"]
    D --> E["业务逻辑"]
    T["事务：一次请求与全部响应"] -.-> C
    G["对话：端到端对等关系"] -.-> D
    S["会话：媒体描述"] -.-> E
```

本章还有几处规范性细节值得先行交代：SIP 不提供会议控制服务，也不规定会议如何管理；由于信令与媒体可能走完全不同的网络，它也不提供任何形式的网络资源预留；SIP 被组织成分层协议：语法与编码、传输、事务、事务用户四层只是陈述便利，不规定任何实现方式；元素「包含」某层的意思是它符合该层的一组规则；SIP 规定的元素是逻辑元素而非物理元素，一个物理实现可以充当不同逻辑元素，甚至按事务逐个决定；代理、位置服务与注册器可以合并为单一应用；规范性用语的强度须分清：必须/不得是绝对要求与绝对禁止，应当/不应是存在合理例外的强烈建议，可以/可选是完全允许而不强制；且仅在这些词以全大写出现时才按该强度解释；本规范定义的六种方法是 REGISTER、INVITE、ACK、CANCEL、BYE 与 OPTIONS；以标准轨 RFC 记录的扩展可以定义更多方法。这些细节与后面各节的判定互为补充，实现时须与状态机、响应码和定时器一起核对。

与此相连，还有一组容易在实现里被跳过的约束：事务是 SIP 的基本构件：一个请求加上服务器事务就该请求回送的所有响应；用户代理与有状态代理包含事务层，无状态代理不包含。把这些约束与本节的状态迁移对照着读，比单独记忆结论更不容易漏。

### 1.1 协议的定位

SIP 是应用层的信令协议，用于创建、修改和终止一方或多方参与的会话。它不传送媒体，也不定义媒体编码、服务质量、计费与资源预留；媒体参数由会话描述在消息体中协商，媒体流由独立通道承载。
协议回答四类问题：用户当前在何处可达、对端支持哪些能力、对端是否接受会话、会话参数如何变更。其余问题交由其它协议或业务层处理。

```mermaid
flowchart LR
    A["应用层信令"] --> B["创建 修改 终止会话"]
    B --> C["会话描述协商媒体"]
    C --> D["RTP 等独立通道承载"]
    A --> E["不传送媒体 不定义编码"]
```

#### 1.1.1 协议结构的构造与处理

讨论协议结构、操作概述时，MESSAGE 的原理在于：它提供「一次请求带一段内容」的短消息模型，不建立对话。对话是两个用户代理之间持续一段时间的点对点 SIP 关系，便于消息排序与请求的正确路由；本规范中建立对话的唯一方式是 INVITE 方法。

再往下看，MESSAGE 的实现要求是：端到端保护需 S/MIME；尺寸、失败处理与 MSRP 场景由后出规范细化；把逐跳 TLS 当成端到端加密，会误判 MESSAGE 内容的机密性边界。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

协议结构、操作概述映射到代码里，SIP 同时支持 IPv4 与 IPv6，并且独立于底层传输协议工作，也不依赖于所建立会话的类型；SIP 提供拒绝服务防护、认证、完整性保护以及加密与隐私服务；但信令安全与配合使用的 RTP 媒体安全是两件事，媒体加密不在本规范范围内。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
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
```

- 协议结构、操作概述的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合协议结构、操作概述核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在协议结构、操作概述上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

### 1.2 三张时间表

事务是逐跳的，由分支参数、发送方地址与方法名匹配，生命周期由定时器控制，通常为数秒至数十秒。
对话是端到端的对等关系，由 Call-ID 与本地、远端两个 tag 标识，持续到终止请求或订阅超时；其中保存路由集、远端目标、本地与远端序号。
会话是媒体层概念，由会话描述定义，与对话不必同步：可先出现早期媒体，可在同一对话内修改媒体参数，也可在对话存续期间暂时没有可用媒体。
一次基本呼叫依次产生初始 INVITE 事务、对话与会话；分叉会产生多个事务及多个成功对话，会话修改则在既有对话内产生新事务。订阅建立对话用法而不建立媒体会话，注册、能力查询与即时消息不建立对话。

| 概念 | 标识 | 由谁建立 | 何时结束 |
| --- | --- | --- | --- |
| 事务 transaction | branch 加 CSeq 方法 | 每一跳的事务层 | 定时器到期或收到最终响应与 ACK |
| 对话 dialog | Call-ID 加本地 tag 加远端 tag | INVITE 的 1xx 与 2xx | BYE 终止或有效期届满 |
| 会话 session | 会话描述中的媒体流 | offer 与 answer 交换 | 会话描述变更或会话终止 |

```mermaid
flowchart LR
    T["事务：秒级 定时器驱动"] --> D["对话：呼叫级 双 tag 维系"]
    D --> S["会话：媒体级 描述驱动"]
```

#### 1.2.1 定义的流程与条件

在绪论中，From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由。UAC 与 UAS 的角色按事务逐个定义：发起呼叫的 UA 在发送初始 INVITE 时是 UAC，收到被叫发来的 BYE 时改充当 UAS，这也是定义要处理的。

放在绪论里，From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断；把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。这两处都不能靠对端容错来兜底。

到了实际流程中，Server 由应答方或服务器生成，用于质询、能力报告或重试指示；解析定义的报文时须先展开续折行，避免引号内逗号被误拆。

就定义而言，实现上要记住两点。SIP 是应用层控制协议，支持多媒体通信建立与终止的五个方面：用户位置、用户可用性、用户能力、会话建立与会话管理；SIP 不提供业务，只提供可用于实现不同业务的原语；把同一原语用于投递会话描述或投递主叫照片，就能派生出不同业务。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看定义的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合定义核对字段归属：Server 由应答方或服务器生成，用于质询、能力报告或重试指示。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 1.3 全书的组织方式

第 02 章至第 03 章按同类集中讲解消息语法与协议要素；第 04 章至第 06 章按呼叫阶段讲解上线、建立、存续、修改与终止；第 07 章至第 09 章按网络层次讲解代理路由、事务状态机与承载传输；第 10 章至第 11 章按同类讲解安全与扩展；第 12 章至第 14 章给出报文序列、状态综合与实现互通；第 15 章至第 16 章为索引与规范演进。

| 章段 | 组织线索 | 主题 |
| --- | --- | --- |
| 第 02 至 03 章 | 按知识同类 | 语法、编码与协议要素 |
| 第 04 至 06 章 | 按呼叫阶段 | 上线、建立、存续、修改与终止 |
| 第 07 至 09 章 | 按网络层次 | 代理路由、事务状态机与承载传输 |
| 第 10 至 11 章 | 按知识同类 | 安全与扩展 |
| 第 12 至 14 章 | 按综合应用 | 报文、状态辨析与实现互通 |
| 第 15 至 16 章 | 按检索与演进 | 索引、习题与新旧规则对照 |

```mermaid
flowchart TD
    A["语法与要素"] --> B["呼叫阶段"]
    B --> C["网络层次"]
    C --> D["安全与扩展"]
    D --> E["报文 综合 实现"]
    E --> F["索引与规范演进"]
```

### 1.4 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

| 图与表 | 回答的问题 |
| --- | --- |
| 四层架构图 | 请求依次经过哪些处理层 |
| 三张时间表 | 事务、对话、会话各自何时建立与释放 |
| 一次呼叫梯形图 | 信令路径与媒体路径为何可以不同 |

**如何阅读一份 SIP ：规范关键词与优先级**

```text
# 研读检查项（实现说明，非规范条文）
1. 识别本节所有规范约束关键词
2. 标出主语：UAC / UAS / proxy / registrar / transaction layer
3. 找出状态名、定时器、响应码
4. 对照第 16 章，确认现行规则是否已适用
5. 写一条反例：若不遵守，报文序列会在哪一跳产生偏差
```

**SIP的设计哲学：把「控制」与「传输」彻底分开**

```text
主叫 UA ──INVITE──> 代理 A ──INVITE──> 代理 B ──INVITE──> 被叫 UA
<──180────── <──180────── <──180──────
<──200 OK──── <──200 OK──── <──200 OK───
──ACK────────────────────────────────────────────>
<════════════════════ RTP 媒体（可不经过代理）═══════════════════>
```

**四层架构：语法、传输、事务、事务用户**

```text
[socket 字节] -> 分帧 -> 起始行/头字段/体 -> 事务匹配(branch) -> TU -> 业务逻辑
^ |
| v
重传/定时器新请求 -> 新事务
```

**事务、对话、会话：三张完全不同的时间表**

```text
UAC ── INVITE(事务 T1) ──> 代理 ── INVITE(事务 T2) ──> UAS
<── 200 OK ─────────────────────────────────────
── ACK(新事务) ────────────────────────────────>
[对话 D 建立] [会话 S 开始] [T1/T2 逐步清理]
```

```mermaid
flowchart TD
    A["收到请求"] --> B["识别方法与约束关键词"]
    B --> C["标出责任主体"]
    C --> D["定位状态名 定时器 响应码"]
    D --> E["对照现行规则"]
    E --> F["给出可验证结论"]
```

### 1.5 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

| 术语 | 释义 |
| --- | --- |
| **Session** | 会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话） |
| **To** | To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。 |
| **Require** | Require 头字段，列出本端要求对端必须支持的 option tag。 |
| **SIP** | 会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol）） |
| **Proxy** | 代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器） |
| **SDP** | 会话描述协议，通常在 SIP 消息体里描述媒体流。 （中文：会话描述协议） |
| **INVITE** | INVITE 方法，用于发起会话（也可在对话内用于修改会话）。 |
| **offer** | offer，会话发起方提出的媒体能力集合。 |
| **MESSAGE** | MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。 |
| **Transaction** | 事务，一个请求加所有响应（及相应 ACK）的可靠交付单元，跳-by-跳存在。 （中文：事务） |
| **Dialog** | 对话，由 Call-ID + 本地 tag + 远端 tag 标识的、持续一段时间的对等关系。 （中文：对话） |
| **UAC** | User Agent Client，发起请求并接收响应的逻辑角色。 （中文：用户代理客户端） |
| **From** | From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。 |

### 1.6 本章小结

SIP 以分层与分离为设计主线：事务层负责可靠交付，事务用户层负责业务语义，对话保存端到端关系，会话描述媒体。后续各章按阶段与同类两条线索展开同一套状态机。
绪论各节共享同一条层间契约：先归一化、再判定、后释放；掌握这条顺序比单独记忆字段清单更有用。

**本章知识结构**

```mermaid
flowchart TD
    A["分层模型"] --> B["三张时间表"]
    B --> C["核心抽象"]
    C --> D["组织方式"]
```

**本章习题**

1. 说明信令路径与媒体路径为何可以不同，并指出梯形拓扑中三个路由类头字段各自的职责。
2. 事务、对话、会话的结束条件分别是什么？举出一个「有对话而无媒体会话」的例子。
3. 若事务用户自行重发请求并自行生成 100 响应，会破坏哪些层间契约？

---

## 第02章 消息语法与编码

**本章提要**：本章按同类讲解消息的组成、头字段规则、URI、消息体与解析分帧，建立读报文与写解析器的共同基础。

**学习目标**：能够逐行拆解一条请求与一条响应；掌握头字段的生成方、修改方、逐跳性与多值规则；理解 URI 比较、IPv6 字面量规范化与消息体处置的边界条件。

**组织方式**：第 2 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 2.1 | 消息结构 | 5 |
| 2.2 | 头字段规则 | 5 |
| 2.3 | URI 与地址 | 7 |
| 2.4 | 消息体与 MIME | 5 |
| 2.5 | 解析与分帧 | 1 |
| 2.6 | 形式化描述与状态图 | — |
| 2.7 | 本章术语精解 | — |
| 2.8 | 本章小结 | — |

> 从字节流到可判定字段的解析顺序

```mermaid
flowchart TD
    A["字节流"] --> B["按 Content-Length 分帧"]
    B --> C["起始行：方法 URI 版本 或 版本 状态码 原因短语"]
    C --> D["头字段块：逐行解析并展开续折行"]
    D --> E["空行 CRLF"]
    E --> F["消息体：类型 编码 长度 处置语义"]
    F --> G["归一化比较"]
    G --> H["按 branch 匹配事务"]
```

本章还有几处规范性细节值得先行交代：RFC 3261 中 IPv6address、IPv4address、hexpart、hexseq、hex4 五条产生式已被更正作废，须改用 RFC 3986 附录 A 的同名产生式。这些细节与后面各节的判定互为补充，实现时须与状态机、响应码和定时器一起核对。

### 2.1 消息结构

消息由起始行、头字段块、空行与可选消息体组成。请求起始行为「方法请求URI 版本」，响应起始行为「版本状态码原因短语」；原因短语供人阅读，机器只识别三位状态码。
空行以 CRLF 分隔头字段与体。体长度由 Content-Length 按字节计，体类型由 Content-Type 给出，体的处置语义由 Content-Disposition 给出。

| 组成 | 内容 | 关键约束 |
| --- | --- | --- |
| 起始行 | 请求写方法 Request-URI 版本；响应写版本 状态码 原因短语 | 版本为 SIP/2.0 且大写；机器只识别三位状态码 |
| 头字段块 | 若干字段名冒号字段值 | 同名字段可合并，四个认证头不得合并 |
| 空行 | 单独一个 CRLF | 即使没有消息体也必须存在 |
| 消息体 | 可选，由 Content-Type 说明类型 | 长度按字节计，面向流上必须给出 Content-Length |

```mermaid
flowchart LR
    A["起始行"] --> B["头字段块"]
    B --> C["空行 CRLF"]
    C --> D["消息体"]
    D --> E["Content-Length 定边界"]
```

#### 2.1.1 SIP 与 SIPS URI 示例的流程与条件

在消息语法与编码中，URI 里的 user=phone 与 tel URL 的转换属于地址语义，不是简单的字符串替换。tag 必须全局唯一且密码学随机，至少具备 32 位随机性；同一 UA 放入 INVITE 的 From tag 与它在对该 INVITE 的响应的 To 中放入的 tag 必须不同，这也是 SIP 与 SIPS URI 示例、URI 比较要处理的。

这里要注意两点。比较规则逐项进行：scheme、userinfo、host、port、参数集合；缺省端口与显式端口的等价关系要处理；含 IP 地址文本表示时， 要求先规范化再比较，否则同一地址的多种写法会被判为不同。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在SIP 与 SIPS URI 示例、URI 比较上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。Call-ID 大小写敏感、逐字节比较；对话内所有请求与响应必须相同，同一 UA 发往某注册器的所有注册也应当使用同一个 Call-ID；CSeq 的序列号必须可表示为 32 位无符号整数且小于 2 的 31 次方；方法部分必须与请求方法一致，两个 CSeq 相等当且仅当序列号与方法都相同。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 看SIP 与 SIPS URI 示例、URI 比较的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合SIP 与 SIPS URI 示例、URI 比较核对：SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。
- URI 里的 user=phone 与 tel URL 的转换属于地址语义，不是简单的字符串替换。

---

#### 2.1.2 SIP 消息的状态与约束

在消息语法与编码中，SIP/SIPS URI 组成：scheme、userinfo、hostport、uri-parameters、headers。SIP 是基于文本的协议，使用 UTF-8 字符集；请求与响应都由起始行、若干头部字段、指示头部结束的空行以及可选的消息体组成，这也是 SIP 消息、分帧 SIP 消息要处理的。

放在消息语法与编码里，hostport 可以是域名、IPv4 或带方括号的 IPv6 字面量；后者由修正 ABNF；URI 参数与 URI 头字段不同：参数属于地址本身，头字段会被放进请求的头字段区。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；解析SIP 消息、分帧 SIP 消息的报文时须先展开续折行，避免引号内逗号被误拆。

就SIP 消息、分帧 SIP 消息而言，实现上要记住两点。起始行、每个头部字段行以及空行都必须以 CRLF 结尾；即使没有消息体，那个空行也必须存在；SIP 的消息与头部字段语法与 HTTP/1.1 大量相同，但 SIP 不是 HTTP 的扩展； 用 [HX.Y] 指代 HTTP 规范相应小节而不重复其语法。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就SIP 消息、分帧 SIP 消息而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合SIP 消息、分帧 SIP 消息核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在SIP 消息、分帧 SIP 消息上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 2.1.3 请求的状态与约束

请求、响应放在消息语法与编码里看，请求行的三要素是方法、Request-URI、协议版本；方法名大小写敏感，Request-URI 不能被代理随意改写（除重定向与路由规则允许的情形）。UAC 形成的有效 SIP 请求至少必须包含 To、From、CSeq、Call-ID、Max-Forwards 与 Via 六个头部字段，外加含方法、Request-URI 与 SIP 版本的请求行。

在请求、响应这一节，Request-URI 在对话外通常是 AOR，在对话内通常是远端目标 Contact；把它一律填成 AOR 是常见实现错误；SIP/2.0 版本字段必须出现在起始行末尾；解析器不应接受无版本号的请求行。两处指向的是同一个层间约定。

一次典型的流程里，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

映射到解析器或状态机上，有两点要记住。为符合本规范，发送 SIP 消息的应用必须带上 SIP/2.0；版本字符串大小写不敏感，但实现必须发送大写形式，且 SIP 把版本号当作字面字符串处理；Request-URI 不得包含未转义的空格或控制字符，也不得用尖括号包围；SIP 元素可以支持 sip 与 sips 之外的方案（如 tel），并可用任何可用机制转换非 SIP URI。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就请求、响应而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合请求、响应核对字段归属：Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在请求、响应上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 2.1.4 头字段分类的状态与约束

在消息语法与编码中，紧凑形式（v/f/t/i/m/l/c/e 等）用于减小消息体积，在 UDP 分片与低带宽链路中有实际价值。Status-Code 是三位整数结果码，面向自动机使用；Reason-Phrase 面向人类用户，客户端不得求检查或显示它，实现可以按 Accept-Language 选用其他措辞，这也是头字段分类、紧凑形式要处理的。

放在消息语法与编码里，解析器必须同时接受两种形式并归一化；只在输出时使用紧凑形式、输入时忘记支持，是典型互通缺陷；紧凑形式不改变语义与 ABNF 等价性，也不允许借它绕过头字段校验。这两处都不能靠对端容错来兜底。

到了实际流程中，在头字段分类、紧凑形式上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就头字段分类、紧凑形式而言，实现上要记住两点。状态码第一位数字定义类别，后两位不承担分类作用：1xx 临时、2xx 成功、3xx 重定向、4xx 客户端错误、5xx 服务器错误、6xx 全局失败；取值为逗号分隔列表的同名多个头部字段可以合并为一个字段；但 WWW-Authenticate、Authorization、Proxy-Authenticate 与 Proxy-Authorization 四个名字不得合并成单行。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就头字段分类、紧凑形式而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合头字段分类、紧凑形式核对：MESSAGE 的语义是：它提供「一次请求带一段内容」的短消息模型，不建立对话。
- 规定二进制体按 8 位二进制直接传送而不作 base64 编码，且 UA 必须支持 multipart；本节的通用规则要与该修订叠加阅读。

---

#### 2.1.5 消息体长度的流程与条件

消息体长度、通用消息组件放在消息语法与编码里看，长度与实际体不符时，实现应保守处理：宁可报错，也不得把残余字节悄悄丢弃。比较头部字段时字段名总是大小写不敏感，字段值、参数名与参数值一般也不敏感，token 总是不敏感；唯独以带引号字符串表示的值是大小写敏感的。

在消息体长度、通用消息组件这一节，Content-Length 给出体的字节数，不是字符数；UTF-8 或多字节编码下数错长度会导致分帧错位；无体时可以是 0 或省略（按传输规则处理），但流式传输下必须明确，否则连接上的下一条消息会被并进上一条。两处指向的是同一个层间约定。

一次典型的流程里，在消息体长度、通用消息组件上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。任何给定的 parameter-name 在一个头部字段值中不得出现多次；同一字段名多行时，只有整体值定义为逗号分隔列表的字段才允许合并而不改变语义；请求头部字段出现在响应里、或响应头部字段出现在请求里，都必须忽略；实现必须能接受每个常用头部名的长形式与紧凑形式。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 看消息体长度、通用消息组件的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合消息体长度、通用消息组件核对：MESSAGE 的语义是：它提供「一次请求带一段内容」的短消息模型，不建立对话。
- 长度与实际体不符时，实现应保守处理：宁可报错，也不得把残余字节悄悄丢弃。

---

### 2.2 头字段规则

头字段名为「名称: 值」，名称不区分大小写；下一行以空格或 Tab 起始表示续折，多个同名行可按逗号合并，解析时须先展开续折再合并。
紧凑形式（v、f、t、i、m 等）与完整形式等价；仅在输出时使用紧凑形式而输入时不支持，是常见互通缺陷。

| 类别 | 头字段 | 要点 |
| --- | --- | --- |
| 请求必备 | To、From、Call-ID、CSeq、Max-Forwards、Via | 六个强制头字段缺一不可 |
| 逐跳生成 | Via、Max-Forwards、Record-Route、Route | 每跳可改写，响应沿 Via 栈返回 |
| 端到端保持 | To、From、Call-ID、CSeq、Contact | 重传时不得重新生成 |
| 不得合并 | WWW-Authenticate、Authorization、Proxy-Authenticate、Proxy-Authorization | 同名字段可合并的规则的例外 |

```mermaid
flowchart TD
    A["读取头字段"] --> B{"是否四个认证头之一"}
    B -->|是| C["不得合并为单行"]
    B -->|否| D["同名字段可合并"]
    D --> E["紧凑形式归一化"]
    E --> F["区分逐跳与端到端"]
```

#### 2.2.1 基本产生式的语义与实现

顺着消息语法与编码往下，基本产生式、协议的形式化语法这一段要讲清楚的是：未登记的私有标签无法保证互操作；实现应能安全忽略 Supported 中的未知标签。HTTP/1.1 的 chunked 传输编码不得用于 SIP；面向流的传输必须使用 Content-Length，并且必须忽略出现在起始行之前的任何 CRLF。

换个角度看，Require 中的未知标签必须拒绝（420），这是「能力协商」与「能力声明」的分界；ABNF 是解析器的验收标准，散文与 ABNF 冲突时以语法与后续修正为准。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在基本产生式、协议的形式化语法上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把基本产生式、协议的形式化语法的约束写成代码时，消息体的互联网媒体类型必须由 Content-Type 给出；若施加了压缩之类的编码必须由 Content-Encoding 指明，否则必须省略该字段；text 类型未显式给 charset 时默认 UTF-8；两个 URI 相等要求 user、password、host 与 port 四个成分都匹配；省略有默认值的成分与显式写出该默认值并不等价，例如省略端口不匹配显式声明 5060 的 URI。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 基本产生式、协议的形式化语法这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合基本产生式、协议的形式化语法核对：SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。
- Require 中的未知标签必须拒绝（420），这是「能力协商」与「能力声明」的分界。

---

#### 2.2.2 消息体编码的状态与约束

在消息语法与编码中，Content-Disposition 的原理在于：告诉接收方「这个体是会话描述、渲染内容，还是可忽略的附加信息」。SIP URI 与 SIPS URI 永远不等价；userinfo 的比较大小写敏感，其余成分一般大小写不敏感；参数与头部的顺序在比较中不重要，但 header 成分永不忽略，这也是消息体编码、术语要处理的。

放在消息语法与编码里，Content-Disposition 的实现要求是：细化 handling=optional/required 的处理与不支持体的报告；把 required 体当 optional 忽略，会静默丢失关键业务数据。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 493 表示端到端加密体无法解密；Content-Disposition 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

就消息体编码、术语而言，实现上要记住两点。URI 等价关系不具有传递性：同一 URI 各自附加不同未知参数后彼此等价，但两个附加了不同参数的 URI 之间并不等价；比较 host 中含 IP 地址文本表示的 URI 时，须按底层二进制地址是否相同来判定；同一地址的不同 IPv6 压缩记法应视为匹配，宜按规范化文本生成。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就消息体编码、术语而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合消息体编码、术语核对字段归属：Content-Disposition 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在消息体编码、术语上，收到 493 表示端到端加密体无法解密。

---

#### 2.2.3 multipart 消息体的规则与判定

顺着消息语法与编码往下，multipart 消息体、强制支持 multipart 消息体这一段要讲清楚的是：MIME 的原理在于：让 SIP 能承载 SDP、XML、二进制、多部分内容，而不改协议语法。 中 IPv6address、IPv4address、hexpart、hexseq、hex4 五条产生式已被更正作废，须改用附录 A 的同名产生式。

换个角度看，MIME 的实现要求是：SIP 头字段与 MIME 头是两套命名空间；UA 的 MIME 支持由规定；把 SIP 头字段规则套进 MIME 体内部，会写出无法互通的解析器。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 415 表示体类型不支持；解析multipart 消息体、强制支持 multipart 消息体的报文时须先展开续折行，避免引号内逗号被误拆。

把multipart 消息体、强制支持 multipart 消息体的约束写成代码时，构造 To、From、Contact 与 Reply-To 等允许在 name-addr 与 addr-spec 之间二选一的字段时，只要 addr-spec 会含逗号、分号或问号，就不得使用 addr-spec 形式，URI 参数必须置于尖括号内；tag 必须全局唯一且密码学随机，至少具备 32 位随机性；同一 UA 放入 INVITE 的 From tag 与它在对该 INVITE 的响应的 To 中放入的 tag 必须不同。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在multipart 消息体、强制支持 multipart 消息体的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合multipart 消息体、强制支持 multipart 消息体核对：收到 415 表示体类型不支持。
- 在multipart 消息体、强制支持 multipart 消息体上，收到 415 表示体类型不支持。

---

#### 2.2.4 multipart/mixed 消息体的状态与约束

在消息语法与编码中，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。Call-ID 大小写敏感、逐字节比较；对话内所有请求与响应必须相同，同一 UA 发往某注册器的所有注册也应当使用同一个 Call-ID，这也是 multipart/mixed 消息体、multipart/related 消息体要处理的。

这里要注意两点。SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在multipart/mixed 消息体、multipart/related 消息体上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。CSeq 的序列号必须可表示为 32 位无符号整数且小于 2 的 31 次方；方法部分必须与请求方法一致，两个 CSeq 相等当且仅当序列号与方法都相同；SIP 是基于文本的协议，使用 UTF-8 字符集；请求与响应都由起始行、若干头部字段、指示头部结束的空行以及可选的消息体组成。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就multipart/mixed 消息体、multipart/related 消息体而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合multipart/mixed 消息体、multipart/related 消息体核对：multipart 的语义是：用于同时携带会话描述、附加数据、备选表示等。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 2.2.5 multipart/alternative 消息体的规则与判定

顺着消息语法与编码往下，multipart/alternative 消息体、multipart/alternative 消息体的生成行为这一段要讲清楚的是：UAS 不得在未完成本条校验的情况下进入下一处理阶段。起始行、每个头部字段行以及空行都必须以 CRLF 结尾；即使没有消息体，那个空行也必须存在。

换个角度看，MESSAGE 的原理在于：它提供「一次请求带一段内容」的短消息模型，不建立对话；MESSAGE 的实现要求是：端到端保护需 S/MIME；尺寸、失败处理与 MSRP 场景由后出规范细化。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在multipart/alternative 消息体、multipart/alternative 消息体的生成行为上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把multipart/alternative 消息体、multipart/alternative 消息体的生成行为的约束写成代码时，SIP 的消息与头部字段语法与 HTTP/1.1 大量相同，但 SIP 不是 HTTP 的扩展； 用 [HX.Y] 指代 HTTP 规范相应小节而不重复其语法；UAC 形成的有效 SIP 请求至少必须包含 To、From、CSeq、Call-ID、Max-Forwards 与 Via 六个头部字段，外加含方法、Request-URI 与 SIP 版本的请求行。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在multipart/alternative 消息体、multipart/alternative 消息体的生成行为的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合multipart/alternative 消息体、multipart/alternative 消息体的生成行为核对：multipart/alternative 的语义是：让接收方按能力挑选能处理的那一份体。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 2.3 URI 与地址

SIP URI 由方案、用户信息、主机端口、URI 参数与头部组成；sips: 表示请求路径上每一跳均使用 TLS，sip: 加 transport=tls 只指定该跳传输，二者语义不同。tel URL 通过号码与参数映射为 SIP URI。
保留字符须转义，百分号编码按字节解释；生成请求时，URI 参数决定传输、方法、目标与用户语义。

| 比较项 | 是否区分大小写 | 是否可忽略 |
| --- | --- | --- |
| scheme 与 host | 否 | 否 |
| userinfo | 是 | 否 |
| URI 参数 | 按参数规则比较 | 带默认值参数与不带该参数不匹配 |
| header 成分 | 否 | 永不忽略 |
| 参数与头部顺序 | 否 | 顺序不重要，集合须一致 |

```mermaid
flowchart TD
    A["URI"] --> B["拆分 scheme userinfo host port 参数 headers"]
    B --> C["缺省端口归一"]
    C --> D["IP 字面量按二进制归一"]
    D --> E["逐项比较"]
    E --> F["SIP 与 SIPS 永不相等"]
```

SIP URI 与 SIPS URI 永远不等价；含 IP 地址文本表示时须先按二进制地址归一化再比较。

#### 2.3.1 注册项 考量的状态与约束

在消息语法与编码这一章里，规范性文献一类节次不定义新的协议行为，却决定如何正确阅读协议：规范性引用给出基础语法、认证框架与传输规则，资料性引用说明设计取舍。为符合本规范，发送 SIP 消息的应用必须带上 SIP/2.0；版本字符串大小写不敏感，但实现必须发送大写形式，且 SIP 把版本号当作字面字符串处理。

在注册项考量、致谢这一节，就注册项考量、致谢而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；注册项考量、致谢的判定结果只由语法与编码层产生一次，业务层不再重复补偿。两处指向的是同一个层间约定。

一次典型的流程里，读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

映射到解析器或状态机上，有两点要记住。Request-URI 不得包含未转义的空格或控制字符，也不得用尖括号包围；SIP 元素可以支持 sip 与 sips 之外的方案（如 tel），并可用任何可用机制转换非 SIP URI；Status-Code 是三位整数结果码，面向自动机使用；Reason-Phrase 面向人类用户，客户端不得求检查或显示它，实现可以按 Accept-Language 选用其他措辞。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就注册项考量、致谢而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合注册项考量、致谢核对：注册项考量的判定由语法与编码层执行，结果只产生一次。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 2.3.2 multipart/related 消息体的规则与判定

讨论multipart/related 消息体、multipart/related 消息体的生成行为时，multipart/alternative 的原理在于：让接收方按能力挑选能处理的那一份体。状态码第一位数字定义类别，后两位不承担分类作用：1xx 临时、2xx 成功、3xx 重定向、4xx 客户端错误、5xx 服务器错误、6xx 全局失败。

真正容易出错的有两处。multipart/alternative 的实现要求是：规定了生成与处理行为，以及 handling 参数的配合；把所有部分都当成必须处理的独立体，会因不支持其中一份而误回错误。两处都得按同一套判定来实现。

顺着报文走一遍：在multipart/related 消息体、multipart/related 消息体的生成行为上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

取值为逗号分隔列表的同名多个头部字段可以合并为一个字段；但 WWW-Authenticate、Authorization、Proxy-Authenticate 与 Proxy-Authorization 四个名字不得合并成单行。把这些映射到代码里，还要记得比较头部字段时字段名总是大小写不敏感，字段值、参数名与参数值一般也不敏感，token 总是不敏感；唯独以带引号字符串表示的值是大小写敏感的。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 在multipart/related 消息体、multipart/related 消息体的生成行为的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合multipart/related 消息体、multipart/related 消息体的生成行为核对：multipart 的语义是：用于同时携带会话描述、附加数据、备选表示等。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 2.3.3 处置类型的状态与约束

在消息语法与编码中，实现方不得在未完成本条校验的情况下进入下一处理阶段。任何给定的 parameter-name 在一个头部字段值中不得出现多次；同一字段名多行时，只有整体值定义为逗号分隔列表的字段才允许合并而不改变语义，这也是处置类型、by-reference 处置类型要处理的。

放在消息语法与编码里，handling 的原理在于：告诉接收方「看不懂这个体时能不能安全忽略」；handling 的实现要求是：required 且不支持时应按规范报告；optional 可跳过该部分继续处理其它部分。这两处都不能靠对端容错来兜底。

到了实际流程中，在处置类型、by-reference 处置类型上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就处置类型、by-reference 处置类型而言，实现上要记住两点。请求头部字段出现在响应里、或响应头部字段出现在请求里，都必须忽略；实现必须能接受每个常用头部名的长形式与紧凑形式；HTTP/1.1 的 chunked 传输编码不得用于 SIP；面向流的传输必须使用 Content-Length，并且必须忽略出现在起始行之前的任何 CRLF。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 就处置类型、by-reference 处置类型而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合处置类型、by-reference 处置类型核对：MESSAGE 的语义是：它提供「一次请求带一段内容」的短消息模型，不建立对话。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 2.3.4 内容与处置类型 SIP的状态与约束

内容与处置类型 SIP、指南 Authors的 SIP Extensions放在消息语法与编码里看，multipart/related 的原理在于：适合「主体引用了另一个部分」的复合内容。消息体的互联网媒体类型必须由 Content-Type 给出；若施加了压缩之类的编码必须由 Content-Encoding 指明，否则必须省略该字段；text 类型未显式给 charset 时默认 UTF-8。

在内容与处置类型 SIP、指南 Authors的 SIP Extensions这一节，multipart/related 的实现要求是：按的规则生成与解析，注意边界与引用标识；忽略关联关系、只取第一个部分，会丢失被引用数据。两处指向的是同一个层间约定。

一次典型的流程里，收到 415 表示体类型不支持；Content-Disposition 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

映射到解析器或状态机上，有两点要记住。两个 URI 相等要求 user、password、host 与 port 四个成分都匹配；省略有默认值的成分与显式写出该默认值并不等价，例如省略端口不匹配显式声明 5060 的 URI；SIP URI 与 SIPS URI 永远不等价；userinfo 的比较大小写敏感，其余成分一般大小写不敏感；参数与头部的顺序在比较中不重要，但 header 成分永不忽略。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就内容与处置类型 SIP、指南 Authors的 SIP Extensions而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合内容与处置类型 SIP、指南 Authors的 SIP Extensions核对字段归属：Content-Disposition 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在内容与处置类型 SIP、指南 Authors的 SIP Extensions上，收到 415 表示体类型不支持。

---

#### 2.3.5 handling Parameter的设置行为的机制与边界

在消息语法与编码中，UA 的原理在于：UAC/UAS 是一次事务中的角色，不是设备类型；同一台 UA 在不同事务里角色相反。URI 等价关系不具有传递性：同一 URI 各自附加不同未知参数后彼此等价，但两个附加了不同参数的 URI 之间并不等价，这也是 handling Parameter的设置行为、更新的 handling Parameter 注册要处理的。

放在消息语法与编码里，UA 的实现要求是：代码里把「客户端逻辑」和「服务端逻辑」都实现，用事务角色分派而不是用设备型号分派；把 UAC 写死成「主叫」会导致被叫侧发起 BYE/re-INVITE 时状态错乱。这两处都不能靠对端容错来兜底。

到了实际流程中，在handling Parameter的设置行为、更新的 handling Parameter 注册上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就handling Parameter的设置行为、更新的 handling Parameter 注册而言，实现上要记住两点。比较 host 中含 IP 地址文本表示的 URI 时，须按底层二进制地址是否相同来判定；同一地址的不同 IPv6 压缩记法应视为匹配，宜按规范化文本生成； 中 IPv6address、IPv4address、hexpart、hexseq、hex4 五条产生式已被更正作废，须改用附录 A 的同名产生式。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读handling Parameter的设置行为、更新的 handling Parameter 注册的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合handling Parameter的设置行为、更新的 handling Parameter 注册核对：handling 的语义是：告诉接收方「看不懂这个体时能不能安全忽略」。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 2.3.6 用户代理服务端报告不支持的消息体的构造与处理

顺着消息语法与编码往下，用户代理服务端报告不支持的消息体、消息体处理这一段要讲清楚的是：handling 的原理在于：告诉接收方「看不懂这个体时能不能安全忽略」。构造 To、From、Contact 与 Reply-To 等允许在 name-addr 与 addr-spec 之间二选一的字段时，只要 addr-spec 会含逗号、分号或问号，就不得使用 addr-spec 形式，URI 参数必须置于尖括号内。

顺着用户代理服务端报告不支持的消息体、消息体处理往下，handling 的实现要求是：required 且不支持时应按规范报告；optional 可跳过该部分继续处理其它部分；把 required 当 optional 忽略，会静默丢失关键业务数据。

把这条放到一次呼叫里看：收到 415 表示体类型不支持；解析用户代理服务端报告不支持的消息体、消息体处理的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，tag 必须全局唯一且密码学随机，至少具备 32 位随机性；同一 UA 放入 INVITE 的 From tag 与它在对该 INVITE 的响应的 To 中放入的 tag 必须不同；Call-ID 大小写敏感、逐字节比较；对话内所有请求与响应必须相同，同一 UA 发往某注册器的所有注册也应当使用同一个 Call-ID。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 用户代理服务端报告不支持的消息体、消息体处理的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合用户代理服务端报告不支持的消息体、消息体处理核对：收到 415 表示体类型不支持。
- 在用户代理服务端报告不支持的消息体、消息体处理上，收到 415 表示体类型不支持。

---

#### 2.3.7 参考文献消息体 Parts的流程与条件

在消息语法与编码中，UAS 须按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。CSeq 的序列号必须可表示为 32 位无符号整数且小于 2 的 31 次方；方法部分必须与请求方法一致，两个 CSeq 相等当且仅当序列号与方法都相同，这也是参考文献消息体 Parts、参考文献消息体的生成行为要处理的。

这里要注意两点。SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载；SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在参考文献消息体 Parts、参考文献消息体的生成行为上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。SIP 是基于文本的协议，使用 UTF-8 字符集；请求与响应都由起始行、若干头部字段、指示头部结束的空行以及可选的消息体组成；起始行、每个头部字段行以及空行都必须以 CRLF 结尾；即使没有消息体，那个空行也必须存在。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看参考文献消息体 Parts、参考文献消息体的生成行为的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合参考文献消息体 Parts、参考文献消息体的生成行为核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 2.4 消息体与 MIME

消息体沿用 MIME 体系，但 SIP 不是邮件系统：二进制体可直接按 8 位二进制放入消息，不必先做 base64 编码；用户代理必须支持 multipart 体。
multipart/mixed 用于并列分部，multipart/alternative 表达同一信息的多种表示，multipart/related 表达分部之间的引用关系；引用式处置允许消息体按 URI 取回。
Content-Disposition 的 handling 参数决定该分部能否被忽略：optional 可跳过，required 不可跳过。遇到不支持的体类型或会话描述时，分别以 415 与 488 一类响应区分「类型不支持」与「此处不可接受」。

| 头字段 | 作用 | 判定要点 |
| --- | --- | --- |
| Content-Type | 体的媒体类型 | 不支持的类型回 415 并带 Accept 系列 |
| Content-Length | 体的字节数 | 面向流的传输上总是存在，按字节而非读事件分帧 |
| Content-Disposition | 体的处置语义 | handling 决定分部可否忽略 |
| Content-Encoding | 体上的内容编码 | 与传输编码不是一回事 |

```mermaid
flowchart TD
    A["消息体"] --> B{"类型是否支持"}
    B -->|否| C["415 带 Accept 系列"]
    B -->|是| D{"handling 为 required 且不支持"}
    D -->|是| C
    D -->|否| E["按分部语义处理"]
```

#### 2.4.1 规范性参考文献的规则与判定

在消息语法与编码这一章里，规范性文献一类节次不定义新的协议行为，却决定如何正确阅读协议：规范性引用给出基础语法、认证框架与传输规则，资料性引用说明设计取舍。SIP 的消息与头部字段语法与 HTTP/1.1 大量相同，但 SIP 不是 HTTP 的扩展； 用 [HX.Y] 指代 HTTP 规范相应小节而不重复其语法。

顺着规范性参考文献、资料性参考文献往下，的原理在于：统一二进制体编码、multipart 支持、处置类型与不支持体的报告规则；的实现要求是：UA 必须支持 multipart；二进制体无需 base64 编码；handling 参数决定可否忽略。

把这条放到一次呼叫里看：读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

实现上，UAC 形成的有效 SIP 请求至少必须包含 To、From、CSeq、Call-ID、Max-Forwards 与 Via 六个头部字段，外加含方法、Request-URI 与 SIP 版本的请求行；为符合本规范，发送 SIP 消息的应用必须带上 SIP/2.0；版本字符串大小写不敏感，但实现必须发送大写形式，且 SIP 把版本号当作字面字符串处理。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 在规范性参考文献、资料性参考文献的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合规范性参考文献、资料性参考文献核对：MIME 的语义是：让 SIP 能承载 SDP、XML、二进制、多部分内容，而不改协议语法。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 2.4.2 问题声明的规则与判定

讨论问题声明、术语时，To 的原理在于：To tag 是区分分叉分支与建立对话的关键。Request-URI 不得包含未转义的空格或控制字符，也不得用尖括号包围；SIP 元素可以支持 sip 与 sips 之外的方案（如 tel），并可用任何可用机制转换非 SIP URI。

真正容易出错的有两处。To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。两处都得按同一套判定来实现。

顺着报文走一遍：在问题声明、术语上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

Status-Code 是三位整数结果码，面向自动机使用；Reason-Phrase 面向人类用户，客户端不得求检查或显示它，实现可以按 Accept-Language 选用其他措辞。把这些映射到代码里，还要记得状态码第一位数字定义类别，后两位不承担分类作用：1xx 临时、2xx 成功、3xx 重定向、4xx 客户端错误、5xx 服务器错误、6xx 全局失败。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 在问题声明、术语的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合问题声明、术语核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 2.4.3 Extra Colon IPv4-Mapped的状态与约束

在消息语法与编码中，实现方不得在未完成本条校验的情况下进入下一处理阶段。取值为逗号分隔列表的同名多个头部字段可以合并为一个字段；但 WWW-Authenticate、Authorization、Proxy-Authenticate 与 Proxy-Authorization 四个名字不得合并成单行，这也是 Extra Colon IPv4-Mapped IPv6 地址、比较 URI 文本表示的 IP 地址要处理的。

这里要注意两点。UPDATE 的原理在于：它比 re-INVITE 更轻量，不改变已确认的会话状态时机；UPDATE 的实现要求是：作为 target refresh 时，Contact 变化在 2xx/ACK 生效；失败回滚。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

容易忽略的是下面两点。比较头部字段时字段名总是大小写不敏感，字段值、参数名与参数值一般也不敏感，token 总是不敏感；唯独以带引号字符串表示的值是大小写敏感的；任何给定的 parameter-name 在一个头部字段值中不得出现多次；同一字段名多行时，只有整体值定义为逗号分隔列表的字段才允许合并而不改变语义。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 就Extra Colon IPv4-Mapped IPv6 地址、比较 URI 文本表示的 IP 地址而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合Extra Colon IPv4-Mapped IPv6 地址、比较 URI 文本表示的 IP 地址核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在Extra Colon IPv4-Mapped IPv6 地址、比较 URI 文本表示的 IP 地址上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 2.4.4 生成规范化 IPv6 文本表示的机制与边界

生成规范化 IPv6 文本表示、安全考量放在消息语法与编码里看，实现方宜先完成编码或解析归一化，再按字段语义判定。请求头部字段出现在响应里、或响应头部字段出现在请求里，都必须忽略；实现必须能接受每个常用头部名的长形式与紧凑形式。

在生成规范化 IPv6 文本表示、安全考量这一节，canonical 的原理在于：消除「同一个地址多种写法」带来的比较歧义；canonical 的实现要求是：给出生成规范化 IPv6 文本表示的要求。两处指向的是同一个层间约定。

一次典型的流程里，在生成规范化 IPv6 文本表示、安全考量上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。HTTP/1.1 的 chunked 传输编码不得用于 SIP；面向流的传输必须使用 Content-Length，并且必须忽略出现在起始行之前的任何 CRLF；消息体的互联网媒体类型必须由 Content-Type 给出；若施加了压缩之类的编码必须由 Content-Encoding 指明，否则必须省略该字段；text 类型未显式给 charset 时默认 UTF-8。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 读生成规范化 IPv6 文本表示、安全考量的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合生成规范化 IPv6 文本表示、安全考量核对：IPv6 的语义是：早期基础规则的IPv6 字面量 ABNF 在 IPv4 映射地址上多了一个冒号， 做了修正。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 2.4.5 资料性参考文献的流程与条件

资料性参考文献、术语放在消息语法与编码里看，实现方须在相应报文中携带该字段并保持请求与响应一致。两个 URI 相等要求 user、password、host 与 port 四个成分都匹配；省略有默认值的成分与显式写出该默认值并不等价，例如省略端口不匹配显式声明 5060 的 URI。

在资料性参考文献、术语这一节，IPv6 的原理在于：早期基础规则的IPv6 字面量 ABNF 在 IPv4 映射地址上多了一个冒号， 做了修正；IPv6 的实现要求是：生成与比较前都要按修正语法与规范化文本表示处理。两处指向的是同一个层间约定。

一次典型的流程里，在资料性参考文献、术语上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。SIP URI 与 SIPS URI 永远不等价；userinfo 的比较大小写敏感，其余成分一般大小写不敏感；参数与头部的顺序在比较中不重要，但 header 成分永不忽略；URI 等价关系不具有传递性：同一 URI 各自附加不同未知参数后彼此等价，但两个附加了不同参数的 URI 之间并不等价。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看资料性参考文献、术语的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合资料性参考文献、术语核对： 的语义是：修掉 IPv4 映射 IPv6 地址多一个冒号的语法错误，并消除地址文本写法带来的比较歧义。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 2.5 解析与分帧

流式传输下，Content-Length 是唯一分帧依据；不得按连接关闭、超时或换行位置推测消息边界，长连接上一条消息可跨多次读事件，也可与下一条消息粘在一起。
解析器归一化顺序为：展开续折行、展开紧凑形式、按字段语义拆分多值、按形式化语法校验。校验失败应给出明确的语法错误响应，不得静默丢弃。
散文描述、形式化语法与示例报文出现分歧时，以形式化语法及其后续澄清为准。

```mermaid
flowchart TD
    A["字节流"] --> B["忽略起始行之前的 CRLF"]
    B --> C["按 Content-Length 取完整消息"]
    C --> D["展开续折行 避免引号内逗号被误拆"]
    D --> E["字段值归一化与比较"]
    E --> F["按 branch 匹配事务"]
    F --> G["超出体尾的字节丢弃"]
```

#### 2.5.1 规范性参考文献致谢 Authors 地址的构造与处理

顺着消息语法与编码往下，规范性参考文献致谢 Authors 地址、安全考量这一段要讲清楚的是：To 的原理在于：To tag 是区分分叉分支与建立对话的关键。比较 host 中含 IP 地址文本表示的 URI 时，须按底层二进制地址是否相同来判定；同一地址的不同 IPv6 压缩记法应视为匹配，宜按规范化文本生成。

换个角度看，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在规范性参考文献致谢 Authors 地址、安全考量上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把规范性参考文献致谢 Authors 地址、安全考量的约束写成代码时， 中 IPv6address、IPv4address、hexpart、hexseq、hex4 五条产生式已被更正作废，须改用附录 A 的同名产生式；构造 To、From、Contact 与 Reply-To 等允许在 name-addr 与 addr-spec 之间二选一的字段时，只要 addr-spec 会含逗号、分号或问号，就不得使用 addr-spec 形式，URI 参数必须置于尖括号内。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 规范性参考文献致谢 Authors 地址、安全考量的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合规范性参考文献致谢 Authors 地址、安全考量核对：Session 的语义是：SIP 只负责协商与生命周期，媒体本身走独立通道。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 2.6 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**一条 SIP 消息逐行拆解**

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 142

（此处为省略的会话描述体，字节数必须与 Content-Length 一致）
```

**头字段五维分析法：谁生成、谁修改、是否逐跳、可否多值、紧凑形式**

```text
# 解析归一化顺序（工程宜）
1. 展开续折行
2. 紧凑名 -> 全名
3. 头字段名统一小写做索引，值保留原样
4. 按逗号拆分多值（注意引号内的逗号不能拆）
5. 再按各头字段的 ABNF 做语义校验
```

**消息体与 MIME： 统一了哪些规则**

```text
Content-Type: multipart/mixed; boundary=abc123
Content-Length: <按字节计算>

--abc123
Content-Type: application/sdp
...
--abc123
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
...
--abc123--
```

**name-addr 与解析器：的一条通用规则**

```text
# 解析回归用例
To: "Alice, A" <sip:a@example.com>, Bob <sip:b@example.com>
-> 不能按逗号未经判定地切成 3 个值
-> 引号内的逗号属于显示名，尖括号内是 addr-spec
```

**URI 比较与 IPv6： 修掉的隐蔽错误**

```text
sip:alice@[2001:db8::1]:5060
sip:alice@[2001:0db8:0:0:0:0:0:1]
-> 文本不同，地址相同；比较前必须规范化（现行规则）
```

```mermaid
flowchart TD
    A["读取起始行"] --> B["按 CRLF 切分头字段"]
    B --> C{"是否存在空行"}
    C -->|否| D["消息不完整 继续接收"]
    C -->|是| E["按 Content-Length 取体"]
    E --> F["展开续折行 合并同名字段"]
    F --> G["按 ABNF 归一化"]
    G --> H["交给事务层"]
```

### 2.7 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **Session**：会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话）
- **REFER**：REFER 方法，请求对端向第三方发起请求，常用于呼叫转移类业务。
- **Request-URI**：请求行里的目标 URI，是请求要送达的逻辑地址。
- **sips**：sips: URI 方案，表达请求路径上每一跳使用 TLS。 （中文：安全的 SIP URI 方案）
- **REGISTER**：REGISTER 方法，把 AOR 与 Contact 绑定写入位置服务。 （中文：注册）
- **received**：Via 的 received 参数，记录请求实际来源 IP。
- **6xx**：6xx 全局失败类响应（600/603/604/606）。
- **Contact**：Contact 头字段给出 UA 直接可达的 URI。 （中文：联系地址）
- **Route**：Route 头字段列出请求必须经由的代理，顺序即经过顺序。 （中文：路由）
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **compact form**：头字段的紧凑形式（v/f/t/i/m 等）。
- **UDP**：无连接传输，SIP 默认支持的承载之一。
- **multipart**：multipart 体类型，把多个体部分打包在一条消息里。
- **Content-Type**：Content-Type 头字段，指示消息体的媒体类型。
- **Content-Encoding**：Content-Encoding 头字段，说明体上的内容编码（如压缩）。
- **MIME**：MIME 体系，SIP 消息体借用的类型/编码框架。
- **Content-Length**：Content-Length 头字段，给出消息体的字节数。
- **SIPS**：sips: URI 方案，表达请求路径上每一跳都应使用 TLS。 （中文：安全的 SIP URI 方案）
- **TCP**：面向流的传输，SIP 可在其上承载多条消息。
- **subscriber**：订阅者，发出 SUBSCRIBE、接收 NOTIFY 的实体。

### 2.8 本章小结

消息语法的核心不是记住字段清单，而是掌握「谁生成、谁修改、是否逐跳、如何归一化」。URI 比较与消息体处置是两类最易被字符串思维带偏的边界条件。
习题用于检验能否把结论迁移到异常分支。

**本章知识结构**

```mermaid
flowchart TD
    A["消息结构"] --> B["头字段规则"]
    B --> C["URI 与地址"]
    C --> D["消息体与 MIME"]
    D --> E["解析与分帧"]
```

**本章习题**

1. 一条 INVITE 重传时，哪些字段必须逐字节不变？说明 branch 与 CSeq 各自的作用。
2. 为何 Content-Length 必须按字节计算？长连接上按连接关闭分帧会产生什么后果？
3. 比较 sip: 与 sips: 的安全性含义，并说明 transport=tls 不能替代前者的原因。

---

## 第03章 协议要素总览

**本章提要**：本章按同类把方法、头字段、响应码、定时器与参数集中列表，作为后续各章的检索基准。

**学习目标**：能够按功能类别定位头字段与响应码；掌握六类响应码的判定层级；理解定时器体系与基本时间单位的派生关系。

**组织方式**：第 3 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 3.1 | 方法 | 4 |
| 3.2 | 头字段 | 4 |
| 3.3 | 响应码 | 4 |
| 3.4 | 定时器与基准参数 | 4 |
| 3.5 | 参数与扩展治理 | 1 |
| 3.6 | 形式化描述与状态图 | — |
| 3.7 | 本章术语精解 | — |
| 3.8 | 本章小结 | — |

> 方法、头字段、响应码与定时器构成要素字典

```mermaid
flowchart TD
    A["方法"] --> E["请求或响应"]
    B["头字段"] --> E
    C["响应码"] --> F["处理层级"]
    D["定时器"] --> G["状态保留时长"]
    E --> H["事务"]
    F --> H
    G --> H
    H --> I["对话与会话"]
```

### 3.1 方法

方法定义请求的处理语义。下表按功能给出全部核心方法及其与对话的关系；表后对易混淆者作集中说明。

| 方法 | 建立对话 | 需 ACK | 主要用途 |
| --- | --- | --- | --- |
| REGISTER | 否 | 否 | 写入 AOR 与 Contact 的绑定 |
| INVITE | 是 | 是 | 发起或修改会话 |
| ACK | 依附 INVITE 事务 | 自身不确认 | 确认 INVITE 最终响应 |
| CANCEL | 依附 INVITE 事务 | 否 | 取消尚未产生最终响应的请求 |
| BYE | 对话内请求 | 否 | 终止对话与会话 |
| OPTIONS | 否 | 否 | 查询能力 |

```mermaid
flowchart TD
    A["请求方法"] --> B{"是否 INVITE"}
    B -->|是| C["建立对话 两次确认"]
    B -->|否| D["REGISTER OPTIONS 等不建对话"]
    A --> E["扩展方法由标准轨规范定义"]
```

扩展方法由标准轨规范定义，例如 SUBSCRIBE、NOTIFY、MESSAGE、REFER、UPDATE、INFO、PRACK、PUBLISH。

#### 3.1.1 Content-Disposition的流程与条件

Content-Disposition、Contact放在协议要素总览里看，不得把它当会话 ID 用于计费或媒体关联，语义并不等价。Timer D 在不可靠传输下至少 32 秒、可靠传输下为 0；Timer L 与 Timer M 均为 64*T1，分别用于 Accepted 状态吸收 INVITE 重传与等待额外 2xx；Timer N 为 64*T1，用于等待订阅建立后的 NOTIFY。

在Content-Disposition、Contact这一节，Contact 给出直接可达 URI，注册绑定与对话远端目标都依赖它；可带 expires/q 等参数； 的实例 ID、reg-id、ob 也在此体系内。两处指向的是同一个层间约定。

一次典型的流程里，收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应；Content-Disposition 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

映射到解析器或状态机上，有两点要记住。AOR 是 SIP 或 SIPS URI，指向一个拥有位置服务的域，该服务能把此 URI 映射到用户可能可达的另一个 URI；它常被视作用户的公共地址；B2BUA 是 UAS 与 UAC 的串联，维护对话状态且必须参与其所建立对话上发送的全部请求；由于是两个 UA 的串联，无须为它另给显式行为定义。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 看Content-Disposition、Contact的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Content-Disposition、Contact核对字段归属：Content-Disposition 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Content-Disposition、Contact上，收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

---

#### 3.1.2 Content-Type的机制与边界

在协议要素总览中，值为 0 或缺失时按规范处理；与实际体不符应报错而非截断。loop 是请求回到同一代理且 Request-URI 与影响处理的字段均未改变、代理会做出相同决策，属于错误；spiral 是请求再次到达但目标已变、代理会做出不同决策，属于合法情形，呼叫前转就是典型 spiral，这也是 Content-Type、Content-Length 要处理的。

这里要注意两点。多字节内容按字节计数，不能按字符计数；Content-Length 是体字节数，流式传输分帧的唯一依据。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，Content-Type 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析Content-Type、Content-Length的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。宽松路由把 Request-URI 中的目的与 Route 中列出必经代理分离开来；本规范不再使用的严格路由，含 lr 参数即表明该元素实现了宽松路由机制；最终响应是终止 SIP 事务的响应，所有 2xx、3xx、4xx、5xx 与 6xx 都是最终响应；1xx 是临时响应，与「通知性响应」同义。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读Content-Type、Content-Length的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合Content-Type、Content-Length核对字段归属：Content-Type 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 多字节内容按字节计数，不能按字符计数。

---

#### 3.1.3 Accept-Language的规则与判定

顺着协议要素总览往下，Accept-Language、Accept-Encoding这一段要讲清楚的是：WWW-Authenticate 的原理在于：给出 realm、nonce、algorithm、qop 等参数，指导 UAC 计算凭据。常规事务指除 INVITE、ACK、CANCEL 之外任何方法的事务；ACK 没有客户端事务，CANCEL 自身构成一个事务但引用被取消的那个事务。

换个角度看，WWW-Authenticate 的实现要求是：可出现多个挑战； 规定了多挑战下的 UAC 选择行为；只解析第一个挑战会错过更强的算法或 Bearer 方案。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 415 表示体类型不支持；Accept-Language 的语义是：声明可接受的语言，生成方与可修改方须按逐跳／端到端分别判定。

把Accept-Language、Accept-Encoding的约束写成代码时，SIP 事务包含从第一个请求到最终非 1xx 响应的所有消息；若请求是 INVITE 而最终响应是非 2xx，事务还包括对该响应的 ACK，而对 INVITE 的 2xx 的 ACK 是独立事务；位置服务只是抽象概念：输入一个 URI，得到零个或多个 URI 的集合；注册是创建这些信息的一种方式，但不是唯一方式，管理员可以配置任意映射函数。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在Accept-Language、Accept-Encoding的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Accept-Language、Accept-Encoding核对字段归属：Accept-Language 的语义是：声明可接受的语言，生成方与可修改方须按逐跳／端到端分别判定。
- 在Accept-Language、Accept-Encoding上，收到 415 表示体类型不支持。

---

#### 3.1.4 授权的规则与判定

讨论授权、Authentication-Info时，实现方不得在未完成本条校验的情况下进入下一处理阶段。无状态代理不维护客户端或服务器事务状态机，把收到的每个请求向下游转发、每个响应向上游转发；事务有状态代理与呼叫有状态代理并不是同一概念。

真正容易出错的有两处。Allow 的原理在于：501/405 等响应里用它告知对端「我能做什么」；Allow 的实现要求是：UAS 方法检查时参考；OPTIONS 的 200 OK 也常携带。两处都得按同一套判定来实现。

顺着报文走一遍：收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应；Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

紧凑形式用于消息大到无法用可用传输承载时（例如 UDP 超过 MTU）；任何时候可用紧凑形式替换长形式而不改变语义，实现必须能接受两者。把这些映射到代码里，还要记得常用紧凑形式包括 Call-ID 的 i、Contact 的 m、Content-Encoding 的 e、Content-Length 的 l、Content-Type 的 c、From 的 f、Subject 的 s、Supported 的 k、To 的 t 与 Via 的 v。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 在授权、Authentication-Info的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合授权、Authentication-Info核对字段归属：Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在授权、Authentication-Info上，收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

---

### 3.2 头字段

头字段按功能分为身份与对话、路由与逐跳、事务与能力、认证与安全、消息体、事件与扩展六类。

| 维度 | 分类 | 代表字段 |
| --- | --- | --- |
| 方向 | 请求与响应通用 | Via、From、To、Call-ID、CSeq |
| 方向 | 仅请求 | Request-URI 相关的 Route、Max-Forwards、Proxy-Require |
| 方向 | 仅响应 | WWW-Authenticate、Proxy-Authenticate、Allow、Unsupported |
| 范围 | 端到端 | To、From、Call-ID、CSeq、Contact |
| 范围 | 逐跳 | Via、Record-Route、Route、Max-Forwards |

```mermaid
flowchart TD
    A["头字段"] --> B{"方向"}
    B --> C["请求与响应通用"]
    B --> D["仅请求或仅响应"]
    A --> E{"范围"}
    E --> F["端到端保持不变"]
    E --> G["逐跳可改写"]
```

#### 3.2.1 Expires的规则与判定

讨论Expires、Error-Info时，CSeq 由序号与方法名组成，是事务匹配与对话内排序的关键。定时器默认值是 T1 为 500 毫秒的 RTT 估计、T2 为 4 秒的最大重传间隔、T4 为 5 秒的网络滞留时长；几乎所有事务定时器都随 T1 缩放。

再往下看，重传保持完全一致；ACK for 2xx 使用相同序号但方法改为 ACK；对话内序号单调递增，UAS 要能识别回退或重复。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 404 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Expires 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

Expires、Error-Info映射到代码里，Timer A 与 Timer E 是请求重传间隔（从 T1 起指数退避，non-INVITE 以 T2 封顶），Timer B 与 Timer F 是 64*T1 的事务超时，Timer C 是代理的 INVITE 超时且必须大于三分钟；Timer G 是 INVITE 响应重传间隔，Timer H 是等待 ACK 的 64*T1，Timer I 与 Timer K 在不可靠传输上取 T4、可靠传输上取 0，Timer J 在不可靠传输上取 64*T1。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在Expires、Error-Info的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Expires、Error-Info核对字段归属：Expires 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Expires、Error-Info上，收到 404 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 3.2.2 Min-Expires的状态与约束

Min-Expires、Max-Forwards放在协议要素总览里看，Max-Forwards 逐跳递减，为 0 时回 483；UAC 默认常取 70。它限制链长，但不替代环路检测； 对此有强制补充。

规范在这一条上用的是推荐级措辞。代理转发前必须递减，忘记递减会让环路检测失效；换句话说，MESSAGE 的原理在于：它提供「一次请求带一段内容」的短消息模型，不建立对话。

一次典型的流程里，收到 423 表示有效期低于注册器下限，按 Min-Expires 重发；Min-Expires 由应答方或服务器生成，用于质询、能力报告或重试指示。

在协议要素总览的实现里，MESSAGE 的实现要求是：端到端保护需 S/MIME；尺寸、失败处理与 MSRP 场景由后出规范细化；把逐跳 TLS 当成端到端加密，会误判 MESSAGE 内容的机密性边界。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 就Min-Expires、Max-Forwards而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合Min-Expires、Max-Forwards核对字段归属：Min-Expires 由应答方或服务器生成，用于质询、能力报告或重试指示。
- 在Min-Expires、Max-Forwards上，收到 423 表示有效期低于注册器下限，按 Min-Expires 重发。

---

#### 3.2.3 Proxy-Authenticate的语义与实现

顺着协议要素总览往下，Proxy-Authenticate、Priority这一段要讲清楚的是：它不自动改变协议行为，也不是「一定会被优先转发」的保证；取值注册表。解析器遇到未登记的 Priority 值应能安全处理，不应把它当致命语法错误。

顺着Proxy-Authenticate、Priority往下，Priority 表达请求的优先级/业务紧急程度，供 UA 与代理做排队、提示或路由策略参考；实现方宜在相应报文中携带该字段并保持请求与响应一致。

把这条放到一次呼叫里看：Proxy-Authenticate 由应答方或服务器生成，用于质询、能力报告或重试指示；解析Proxy-Authenticate、Priority的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，nonce 的原理在于：防止重放：结合 nc、cnonce、qop 可约束凭据的重复使用；nonce 的实现要求是：服务端要管理有效期与重放检测；客户端按挑战原样带回。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- Proxy-Authenticate、Priority这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Proxy-Authenticate、Priority核对字段归属：Proxy-Authenticate 由应答方或服务器生成，用于质询、能力报告或重试指示。
- 解析器遇到未登记的 Priority 值应能安全处理，不应把它当致命语法错误。

---

#### 3.2.4 Reply-To的流程与条件

在协议要素总览中，实现方须原子执行会话状态变更，而远端目标与序号按目标刷新规则独立判定。Dialog 的原理在于：它保存路由集、远端目标、序列号等上下文，使后续请求不必重新查位置服务，这也是 Reply-To、Record-Route 要处理的。

这里要注意两点。Dialog 的实现要求是：对话内 Request-URI 取远端目标；CSeq 单调递增；From/To tag 固定；把对话等同于「通话」是错的：SUBSCRIBE 也能建对话，而 REGISTER/OPTIONS/MESSAGE 不建对话。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，Record-Route 由路径上每一跳按规则生成或补写，属于逐跳字段，不得端到端缓存；解析Reply-To、Record-Route的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。Proxy-Require 的语义是：与 Require 区分：终端不必承担代理才需要的能力；就Reply-To、Record-Route而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 看Reply-To、Record-Route的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Reply-To、Record-Route核对字段归属：Record-Route 由路径上每一跳按规则生成或补写，属于逐跳字段，不得端到端缓存。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 3.3 响应码

状态码首位决定处理层级：1xx 为进展，2xx 为成功，3xx 为重定向，4xx 为请求失败，5xx 为服务器失败，6xx 为全局失败。
1xx 由逐跳或 UAS 生成，不代表最终结果；收到 180 后主叫停止请求重传但仍等待最终响应；183 可携带会话描述用于早期媒体，不等于应答。
3xx 由主叫依据 Contact 列表重新发起请求；4xx 指向本请求的语法、认证或策略问题；5xx 指向本服务器或下游；6xx 表示全局结论，代理应停止分叉。

| 类别 | 含义 | 处理层级 | 典型码 |
| --- | --- | --- | --- |
| 1xx | 进展 | 事务层可生成 100；其余交事务用户 | 100 / 180 / 183 |
| 2xx | 成功 | 结束 INVITE 客户端事务，等待业务层 ACK | 200 |
| 3xx | 重定向 | 交回 UAC 重新发起 | 300 / 302 |
| 4xx | 请求失败 | 针对本请求回送，可改请求后重试 | 401 / 407 / 415 / 481 / 487 / 491 |
| 5xx | 服务器失败 | 可在其他节点重试 | 500 / 503 |
| 6xx | 全局失败 | 终止整个搜索 | 600 / 603 / 606 |

```mermaid
flowchart LR
    A["三位状态码"] --> B{"首位"}
    B -->|1| C["进展"]
    B -->|2| D["成功"]
    B -->|3| E["重定向"]
    B -->|4| F["请求失败"]
    B -->|5| G["服务器失败"]
    B -->|6| H["全局失败"]
```

无法识别的最终响应按该类别的 x00 处理；未识别的非 100 临时响应按 183 处理。

#### 3.3.1 服务端的流程与条件

在协议要素总览中，486 的原理在于：属于 4xx 的明确用户状态，代理可据此尝试其它分支或语音信箱。486 的实现要求是：UAC 可把 486 转成听忙音，不应无限重拨，这也是服务端、路由要处理的。

放在协议要素总览里，与 600 Busy Everywhere 混淆，会让代理错误地停止全部分叉；SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 500 属服务器失败，按 Retry-After 退避或切换节点；Server 由应答方或服务器生成，用于质询、能力报告或重试指示。

就服务端、路由而言，实现上要记住两点。就服务端、路由而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；服务端、路由的判定结果只由事务用户层产生一次，传输层不再重复补偿。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 看服务端、路由的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合服务端、路由核对字段归属：Server 由应答方或服务器生成，用于质询、能力报告或重试指示。
- 在服务端、路由上，收到 500 属服务器失败，按 Retry-After 退避或切换节点。

---

#### 3.3.2 To的构造与处理

顺着协议要素总览往下，To、Timestamp这一段要讲清楚的是：UA 须按事务匹配键完成匹配后再进入后续处理。tag 的原理在于：它让同一 AOR 下的多个对话、以及分叉产生的多个 2xx 可区分。

换个角度看，tag 的实现要求是：与 Call-ID 组成 dialog ID；生成需不可预测，且在同一对话内保持不变；分叉时所有分支共用同一个 To tag，会让 UAC 把多个 2xx 误判为同一对话。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：To 头字段由 UAC 构造请求时生成且不带 tag；To tag 由 UAS 在 1xx／2xx 中补齐并保持不变；解析To、Timestamp的报文时须先展开续折行，避免引号内逗号被误拆。

把To、Timestamp的约束写成代码时，Supported 的语义是：让对端知道可以安全使用哪些扩展，但不强制；就To、Timestamp而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- To、Timestamp的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合To、Timestamp核对字段归属：To 头字段由 UAC 构造请求时生成且不带 tag；To tag 由 UAS 在 1xx／2xx 中补齐并保持不变。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 3.3.3 Warning的机制与边界

在协议要素总览中，最外层 Via 由发起方生成，代理转发时在顶部追加自己的 Via。branch 以 z9hG4bK 开头，且同一事务重传保持一致，这也是 Warning、Via 要处理的。

放在协议要素总览里，Via 记录路径与事务 branch，响应按它逐跳返回；实现方不得在未完成本条校验的情况下进入下一处理阶段。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 300 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发；Warning 的语义是：附加警告信息，生成方与可修改方须按逐跳／端到端分别判定。

就Warning、Via而言，实现上要记住两点。UDP 的原理在于：延迟低、无连接开销，但丢包与消息大小限制要求事务层做重传；UDP 的实现要求是：消息过大时避免分片；事务重传、received/rport 都要实现完整。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读Warning、Via的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合Warning、Via核对字段归属：Warning 的语义是：附加警告信息，生成方与可修改方须按逐跳／端到端分别判定。
- 在Warning、Via上，收到 300 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。

---

#### 3.3.4 Successful 2xx的机制与边界

Successful 2xx、临时 1xx放在协议要素总览里看，实现方可在相应报文中携带该字段并保持请求与响应一致。Digest 的原理在于：在不明文传口令的前提下证明「知道凭据」，并支持 qop/nonce 防重放。

规范在这一条上用的是可选级措辞。Digest 的实现要求是：401/407 两套头字段； 增加 SHA-256 / SHA-512/256 取代 MD5； 增加多挑战规则；换句话说，把 Digest 当成授权：认证成功不等于允许拨打任意号码。

一次典型的流程里，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；WWW-Authenticate 由应答方或服务器生成，用于质询、能力报告或重试指示。

在协议要素总览的实现里，INVITE 的语义是：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK；就Successful 2xx、临时 1xx而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读Successful 2xx、临时 1xx的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合Successful 2xx、临时 1xx核对字段归属：WWW-Authenticate 由应答方或服务器生成，用于质询、能力报告或重试指示。
- 在Successful 2xx、临时 1xx上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

### 3.4 定时器与基准参数

全部定时器由基本时间单位 T1 派生，重传间隔上限为 T2，状态保留常用时长为 T4。INVITE 与非 INVITE 事务各有一组客户端与服务端定时器；代理另有分叉等待定时器。
连接保活定时器由接入侧与边缘代理协商，用于维持地址映射与检测连接失效。

| 参数 | 取值 | 作用 |
| --- | --- | --- |
| T1 | 500 毫秒 | 基本时间单位，重传初值 |
| T2 | 4 秒 | 重传间隔上限 |
| T4 | 5 秒 | 消息在网络中滞留的上限 |
| 64*T1 | 32 秒 | 事务超时与状态保留的基准 |
| Timer C | 大于三分钟 | 代理侧分叉等待，收到 1xx 时重置 |
| Max-Forwards | 推荐 70 | 每跳递减的跳数上限 |
| Max-Breadth | 缺省 60 | 分叉扇出宽度，不足回 440 |

```mermaid
flowchart LR
    A["T1 500 毫秒"] --> B["重传初值"]
    A --> C["64*T1 事务超时"]
    D["T2 4 秒"] --> E["重传间隔封顶"]
    F["T4 5 秒"] --> G["状态保留常用时长"]
```

#### 3.4.1 请求失败 4xx的流程与条件

在协议要素总览中，客户端不宜把不同挑战方的凭据字段混合拼接。3xx 的原理在于：把路由决策交回 UAC，服务器不代为转发，这也是请求失败 4xx、Redirection 3xx 要处理的。

放在协议要素总览里，3xx 的实现要求是：Contact 列出候选；UAC 重新构造请求，并限制递归次数与环路；无限跟随 3xx 或忽略 Contact 只用原 AOR 重试，都会导致呼叫失败或环路。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

就请求失败 4xx、Redirection 3xx而言，实现上要记住两点。MIME 的语义是：让 SIP 能承载 SDP、XML、二进制、多部分内容，而不改协议语法；就请求失败 4xx、Redirection 3xx而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
SIP/2.0 485 Ambiguous
Contact: Carol Lee <sip:carol.lee@example.com>
Contact: Ping Lee <sip:p.lee@example.com>
Contact: Lee M. Foote <sips:lee.foote@example.com>
```

- 看请求失败 4xx、Redirection 3xx的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合请求失败 4xx、Redirection 3xx核对字段归属：Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在请求失败 4xx、Redirection 3xx上，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 3.4.2 注册项 考量的流程与条件

注册项考量、Global Failures 6xx放在协议要素总览里看，是「取值注册表」模式的一个实例。方法、头字段、响应码、option tag、URI 参数、事件包等通过 IANA 登记。

在注册项考量、Global Failures 6xx这一节，未登记私值有互操作风险；解析器遇未知值要保守处理；实现方可生成对应类别的响应并携带规定伴随字段。两处指向的是同一个层间约定。

一次典型的流程里，收到 600 是全局结论，代理应停止分叉并向上游返回；收到 603 是全局结论，代理应停止分叉并向上游返回。

映射到解析器或状态机上，有两点要记住。To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看注册项考量、Global Failures 6xx的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合注册项考量、Global Failures 6xx核对：收到 600 是全局结论，代理应停止分叉并向上游返回。
- 在注册项考量、Global Failures 6xx上，收到 600 是全局结论，代理应停止分叉并向上游返回。

---

#### 3.4.3 头字段 Names的语义与实现

讨论头字段 Names、Method 与响应码时，实现方可按形式化语法构造相应字段并补齐本层参数。To 的原理在于：To tag 是区分分叉分支与建立对话的关键。

真正容易出错的有两处。To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。两处都得按同一套判定来实现。

顺着报文走一遍：在头字段 Names、Method 与响应码上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

MIME 的语义是：让 SIP 能承载 SDP、XML、二进制、多部分内容，而不改协议语法。把这些映射到代码里，还要记得就头字段 Names、Method 与响应码而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 头字段 Names、Method 与响应码这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合头字段 Names、Method 与响应码核对：compact form 的语义是：减小消息体积，在 UDP 分片与低带宽链路有实际价值。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 3.4.4 规范性参考文献的机制与边界

规范性参考文献、参考文献放在协议要素总览里看，Session 的原理在于：SIP 只负责协商与生命周期，媒体本身走独立通道。Session 的实现要求是：offer/answer 放在 INVITE/2xx（或相应扩展）消息体里；本书不展开 SDP 完整规范。

在规范性参考文献、参考文献这一节，把「会话建立成功」等同于「媒体已连通」是诊断中最常见的误判；SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。两处指向的是同一个层间约定。

一次典型的流程里，在规范性参考文献、参考文献上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。就规范性参考文献、参考文献而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；规范性参考文献、参考文献的判定结果只由事务用户层产生一次，传输层不再重复补偿。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读规范性参考文献、参考文献的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合规范性参考文献、参考文献核对：Session 的语义是：SIP 只负责协商与生命周期，媒体本身走独立通道。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 3.5 参数与扩展治理

常用参数按位置归类：事务匹配类（branch）、对话标识类（tag）、路由类（lr）、地址转换类（received、rport）、有效期类（expires、q、flow-timer）、接入标识类（ob、reg-id、+sip.instance）、认证类（realm、nonce、qop、nc、cnonce、algorithm）、处置类（handling）、事件类（reason、id）。
option tag 是能力协商的命名空间：Supported 声明可选支持，Require 要求对端必须支持，Proxy-Require 对代理提出强制要求。对端不支持时以 420 响应并携带 Unsupported；请求需要特定扩展时以 421 指示。
方法、头字段、响应码、option tag 与事件包均通过注册表治理；新取值须登记语义。优先级头字段与提示音语义标识均按此模式扩展。

| 头字段 | 生成方 | 语义 | 不满足时 |
| --- | --- | --- | --- |
| Supported | UA | 声明本端支持的 option tag | 仅作声明，不改变处理 |
| Require | UAC | 要求对端必须支持的 option tag | 回 420 并带 Unsupported |
| Proxy-Require | UAC | 对代理提出的强制要求 | 回 420 并带 Unsupported |
| Unsupported | UAS | 列出不支持的 option tag | 随 420 回送 |
| Allow / Allow-Events | UAS | 声明支持的方法与事件包 | 405 与 489 等响应中回送 |

```mermaid
flowchart TD
    A["Supported 声明能力"] --> B{"Require 是否含未知标签"}
    B -->|是| C["420 带 Unsupported"]
    B -->|否| D["按扩展规则处理"]
    C --> E["发起方去掉该要求后重试"]
```

#### 3.5.1 资料性参考文献的流程与条件

协议要素总览涉及的规范文档由范围与术语、规范性引用、机制定义、安全考量、注册项考量、致谢与参考文献构成，机制性规则已并入本书对应知识点。SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。

放在协议要素总览里，SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。这两处都不能靠对端容错来兜底。

到了实际流程中，读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

就资料性参考文献而言，实现上要记住两点。就资料性参考文献而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；资料性参考文献的判定结果只由事务用户层产生一次，语法与编码层不再重复补偿。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看资料性参考文献的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合资料性参考文献核对：Priority 的语义是：供 UA 与代理做排队、提示或路由策略参考，不自动改变协议行为。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 3.6 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**响应码决策树：从三位数字定位问题在哪一跳**

```text
收到响应 -> 看第一位数字
1 -> 进展，别当结果
2 -> INVITE 需要 ACK 吗？
3 -> 有 Contact 吗？递归次数还够吗？
4 -> 是 401/407 挑战吗？是 487 正常取消吗？
5 -> 有 Retry-After 吗？
6 -> 代理停止其它分支
```

**共享呈现：SIP 没有「线」， 怎么造一条**

```text
AOR: sip:sales@example.com
UA1(appearance=1) UA2(appearance=1) UA3(appearance=2)
INVITE 到达 -> 各 UA 通过 dialog 事件包看到同一呼叫状态
UA1 应答 -> 状态变更发布 -> UA2/UA3 同步显示「通话中」
```

```mermaid
flowchart TD
    A["状态码首位"] -->|1| B["进展 交事务用户"]
    A -->|2| C["成功 等业务层 ACK"]
    A -->|3| D["重定向 UAC 重发"]
    A -->|4| E["请求失败 改请求"]
    A -->|5| F["服务器失败 换节点重试"]
    A -->|6| G["全局失败 终止搜索"]
```

### 3.7 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **UAS**：User Agent Server，接收请求、校验并生成响应的逻辑角色。 （中文：用户代理服务器）
- **Session**：会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话）
- **compact form**：头字段的紧凑形式（v/f/t/i/m 等）。
- **Contact**：Contact 头字段给出 UA 直接可达的 URI。 （中文：联系地址）
- **Allow**：Allow 头字段，列出本端支持的方法。
- **Proxy-Authenticate**：407 响应中的代理挑战头字段。
- **WWW-Authenticate**：401 响应中的挑战头字段，由 UAS/registrar 发出。
- **Authorization**：UAC 对 401 挑战的应答头字段。
- **Identity**：用于携带可验证身份断言的机制。
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **Alert-Info**：Alert-Info 头字段，指示 UA 在提醒用户时使用何种提示信号。 （中文：提醒信息）
- **INVITE**：INVITE 方法，用于发起会话（也可在对话内用于修改会话）。
- **OPTIONS**：OPTIONS 方法，查询对端能力。
- **CANCEL**：CANCEL 方法，取消一个尚未产生最终响应的请求事务。
- **ACK**：ACK 方法，确认收到 INVITE 的最终响应。
- **Digest**：HTTP Digest 挑战—响应认证框架，早期基础规则沿用。 （中文：摘要认证）
- **Proxy-Authorization**：UAC 对 407 挑战的应答头字段。
- **realm**：Digest 挑战中的保护域字符串，界定凭据适用范围。 （中文：域（保护域））
- **nonce**：服务器生成的一次性/限时挑战值，参与 response 计算。 （中文：一次性数）
- **Call-ID**：Call-ID 头字段，唯一标识一次呼叫或一组相关请求的不透明字符串。 （中文：呼叫标识符）

### 3.8 本章小结

本章各表是全书检索基准。响应码的首位数字决定「在哪一跳处理」，定时器体系决定「状态保留到何时」，两者共同约束状态机的边界。
协议要素总览宜按规则、流程与报文三层推进：先弄清规则怎么运转、注意点在哪，再看触发条件与状态释放时机，最后用报文核对字段归属。

**本章知识结构**

```mermaid
flowchart TD
    A["方法"] --> E["要素字典"]
    B["头字段"] --> E
    C["响应码"] --> E
    D["定时器"] --> E
    E --> F["一次呼叫的判定依据"]
```

**本章习题**

1. 401 与 407、415 与 488、481 与 482 分别在哪一处理层级上不同？
2. 说明 T1、T2、T4 与 Timer A、B、F、K 的派生关系。
3. 对端在 Require 中声明了本端不支持的 option tag，应返回何种响应并携带哪个头字段？

---

## 第04章 注册与位置服务

**本章提要**：本章按呼叫第一阶段（用户上线）讲解地址绑定、注册操作、有效期管理，以及防火墙与地址转换环境下的连接复用机制。

**学习目标**：能够说明 AOR、绑定与位置服务三者的关系；掌握注册请求的四类操作与错误响应处理；理解实例标识、流与保活如何把「服务器回连」改为「客户端维持连接」。

**组织方式**：第 4 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 4.1 | 绑定模型 | 6 |
| 4.2 | 注册请求的四类操作 | 5 |
| 4.3 | 注册器处理 | 7 |
| 4.4 | 客户端发起的连接与流 | 2 |
| 4.5 | 形式化描述与状态图 | — |
| 4.6 | 本章术语精解 | — |
| 4.7 | 本章小结 | — |

> 绑定如何把 AOR 映射到可达 Contact

```mermaid
sequenceDiagram
    participant U as 用户代理
    participant R as 注册器
    U->>R: REGISTER 写入 AOR 与 Contact
    R-->>U: 401 带 WWW-Authenticate 挑战
    U->>R: REGISTER 带 Authorization 与递增的 CSeq
    R-->>U: 200 OK 带 Contact 绑定与有效期
    Note over U,R: 位置服务形成 AOR 到 Contact 的映射
```

### 4.1 绑定模型

记录地址是用户的公开身份，Contact 是该身份当前可达的一个或多个设备地址。位置服务保存 AOR 到 Contact 列表的映射，每条绑定带有效期与偏好值。
注册请求的作用域是域：Request-URI 指向注册器所在域，To 头字段给出待注册的 AOR。代理依据位置服务把发往 AOR 的请求解析为具体 Contact。

| 概念 | 含义 | 关系 |
| --- | --- | --- |
| AOR | 记录地址，标识用户的公开地址 | 位置服务的查询键 |
| Contact | UA 直接可达的 URI | 绑定的值，可有多个 |
| binding | AOR 与 Contact 的关联 | 带有效期，按接收顺序原子提交 |
| 位置服务 | 抽象的 URI 到零或多个 URI 的映射 | 注册只是写入方式之一 |

```mermaid
flowchart LR
    A["AOR"] --> B["位置服务"]
    B --> C["Contact 一"]
    B --> D["Contact 二"]
    C --> E["入向请求路由"]
    D --> E
```

#### 4.1.1 构造 REGISTER 请求的机制与边界

构造 REGISTER 请求、处理 REGISTER 请求放在注册与位置服务里看，200 OK 里的 Contact 列表带剩余有效期，是查询注册状态的依据。UA 通过为某联系地址指定过期间隔 0 请求立即删除绑定；Contact 特殊值星号适用于所有注册，但除非 Expires 头部存在且值为 0，否则不得使用。

规范在这一条上用的是可选级措辞。绑定表是位置服务的输入，不是会话状态；UA 掉线后绑定靠过期自然清理；换句话说，registrar 处理 REGISTER 时要做鉴权、校验 AOR 权限、绑定更新、生成 200 OK 并列出当前绑定。

一次典型的流程里，收到 302 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

在注册与位置服务的实现里，任何 REGISTER 请求的成功响应都包含现有绑定的完整列表，无论该请求是否含 Contact；不含 Contact 的 REGISTER 只查询、绑定列表保持不变；注册器必须按接收顺序原子处理 REGISTER：某个 REGISTER 要么完整处理要么完全不处理，每条消息独立于其他注册或绑定变更。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读构造 REGISTER 请求、处理 REGISTER 请求的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合构造 REGISTER 请求、处理 REGISTER 请求核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在构造 REGISTER 请求、处理 REGISTER 请求上，收到 302 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。

---

#### 4.1.2 添加绑定的机制与边界

在注册与位置服务中，删除单个绑定用对应 Contact 且 expires=0；不得误用通配符。注册器必须把 To 中提取的 AOR 转为规范形式：移除所有 URI 参数（包括 user-param），并把所有转义字符还原为未转义形式，再作为绑定列表的索引，这也是添加绑定、移除绑定要处理的。

这里要注意两点。第三方注册与授权规则不同，实现要区分「谁有权删谁的绑定」；刷新 = 在有效期内重新 REGISTER 并带相同 Contact；绑定表按 AOR+Contact 更新。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；解析添加绑定、移除绑定的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。过期值按三级优先级确定：Contact 的 expires 参数、请求中的 Expires 头部、本地配置的默认值；注册器可以选择比请求值更短的过期值；仅当请求间隔大于 0、小于一小时且小于配置的最小值时，注册器才可以 423 拒绝，并必须带 Min-Expires 声明可接受的最小间隔。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 读添加绑定、移除绑定的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合添加绑定、移除绑定核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在添加绑定、移除绑定上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 4.1.3 设置过期间隔的 Contact 地址的状态与约束

设置过期间隔的 Contact 地址、偏好之间 Contact 地址放在注册与位置服务里看，有效期可由 Expires 头字段统一指定，也可由每个 Contact 的 expires 参数分别指定。只有当所有绑定更新与添加都成功时才提交；任一失败（例如后端数据库提交失败）必须以 500 失败并移除所有试探性更新。

规范在这一条上用的是可选级措辞。registrar 可以缩短有效期但不应随意延长；过短时用 423 + Min-Expires 告知下限；换句话说，参数与头字段同时出现时的优先级要按规范处理，否则会出现「绑上了却立刻过期」。

一次典型的流程里，在设置过期间隔的 Contact 地址、偏好之间 Contact 地址上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在注册与位置服务的实现里，注册器不得生成 6xx 响应，也不得在任何对 REGISTER 的响应中包含 Record-Route；200 响应必须列举全部当前绑定且每个 Contact 带 expires，并应包含 Date；注册是软状态，不刷新就会过期；每个 UA 只负责刷新自己先前建立的绑定，不应刷新其他 UA 建立的绑定。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就设置过期间隔的 Contact 地址、偏好之间 Contact 地址而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合设置过期间隔的 Contact 地址、偏好之间 Contact 地址核对：REGISTER 的语义是：它是 SIP 移动性与多设备的基础，不是登录会话。
- 参数与头字段同时出现时的优先级要按规范处理，否则会出现「绑上了却立刻过期」。

---

#### 4.1.4 设置内部时钟的语义与实现

顺着注册与位置服务往下，设置内部时钟、发现注册器这一段要讲清楚的是：客户端可在相应报文中携带该字段并保持请求与响应一致。发现注册器有三种方式：配置、把 AOR 的 host 部分作为 Request-URI 并按服务器定位机制寻址、以及发往众所周知的组播地址 sip.mcast.net。

换个角度看，423 的原理在于：配合 Min-Expires 告知下限，避免高频刷新把位置服务压垮；423 的实现要求是：UAC 收到后提高 Expires 再重试，而不是反复用原值重发。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 423 表示有效期低于注册器下限，按 Min-Expires 重发；解析设置内部时钟、发现注册器的报文时须先展开续折行，避免引号内逗号被误拆。

把设置内部时钟、发现注册器的约束写成代码时，一个重要的边界是：注册只用于路由进入的 SIP 请求，对授权出去的请求没有任何作用；授权与认证按请求逐个通过挑战响应或底层协议方案处理；注册在特定域的位置服务中创建绑定，把一个 AOR 与一个或多个联系地址关联；只有当对该 AOR 的请求会被路由到某域时，在该域注册才有意义，多数情况下注册的域必须与 AOR 中的域相同。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 设置内部时钟、发现注册器这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合设置内部时钟、发现注册器核对：收到 423 表示有效期低于注册器下限，按 Min-Expires 重发。
- 在设置内部时钟、发现注册器上，收到 423 表示有效期低于注册器下限，按 Min-Expires 重发。

---

#### 4.1.5 约定与术语的流程与条件

在注册与位置服务中，REGISTER 的原理在于：它是 SIP 移动性与多设备的基础，不是登录会话。REGISTER 不建立对话；Record-Route 在 REGISTER 请求或响应中没有含义，出现必须忽略，UAC 不得依据对 REGISTER 响应的 Record-Route 创建新的路由集，这也是约定与术语、引言要处理的。

这里要注意两点。REGISTER 的实现要求是：To 为 AOR，Contact 为设备地址，Expires 指定有效期；不带 Contact 时用于查询绑定；Contact: * + Expires: 0 是清空所有绑定，误用会「注销」全部设备。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在约定与术语、引言上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。REGISTER 的 Request-URI 指明本次注册所属位置服务的域，其中不得出现 userinfo 与 @；To 含要创建、查询或修改注册的 AOR，二者通常不同；UAC 发往某特定注册器的所有注册应当使用同一个 Call-ID，否则注册器无法判断迟到的 REGISTER 是否乱序到达；同一 Call-ID 的每个 REGISTER 必须把 CSeq 加一。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 看约定与术语、引言的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合约定与术语、引言核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 4.1.6 单注册器与 UA的构造与处理

讨论单注册器与 UA、小结的机制时，Proxy 的原理在于：它把「用户在哪」「运营商怎么路由」与终端解耦，是 SIP 网络规模化的关键。在收到注册器对前一次注册的最终响应、或前一次 REGISTER 超时之前，UA 不得发送含新 Contact 值的新注册；重传不在此限。

真正容易出错的有两处。Proxy 的实现要求是：有状态代理要同时维护服务端事务与客户端事务；无状态代理只做转发；代理擅自改写端到端头字段（如 From/To/Call-ID）会破坏事务与对话匹配。两处都得按同一套判定来实现。

顺着报文走一遍：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析单注册器与 UA、小结的机制的报文时须先展开续折行，避免引号内逗号被误拆。

Contact 的 expires 参数指示绑定有效秒数，缺失时改用 Expires 头部；畸形值应当按 3600 处理，大于 2 的 32 次方减一的值可等同该上限处理。把这些映射到代码里，还要记得Contact 值中的 action 参数来自且已弃用，UAC 不应使用；Contact 的 q 参数给出该联系地址相对于同一 AOR 其他绑定的相对偏好。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
REGISTER sip:example.com SIP/2.0
Via: SIP/2.0/TCP 192.0.2.2;branch=z9hG4bK-bad0ce-11-1036
Max-Forwards: 70
From: Bob <sip:bob@example.com>;tag=d879h76
To: Bob <sip:bob@example.com>
Call-ID: 8921348ju72je840.204
CSeq: 1 REGISTER
Supported: path, outbound
Contact: <sip:line1@192.0.2.2;transport=tcp>; reg-id=1;
;+sip.instance="<urn:uuid:00000000-0000-1000-8000-000A95A0E128>"
Content-Length: 0
```

- 单注册器与 UA、小结的机制的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合单注册器与 UA、小结的机制核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 4.2 注册请求的四类操作

添加绑定：在 Contact 中给出地址与有效期，注册器写入或更新映射。同一 AOR 可有多条绑定，各自独立计时。
删除绑定：把对应 Contact 的有效期置零；若请求不含 Contact 且 Expires 为零，则清空该 AOR 的全部绑定。
查询绑定：发送不含 Contact 的 REGISTER，注册器在成功响应的 Contact 列表中返回当前绑定及剩余有效期，不改动映射。
刷新绑定：在有效期届满前重发注册；刷新不改变已建立的对话，只延长绑定的生存期。客户端须以成功响应回写的时间校准本地时钟。

| 操作 | Contact | Expires | 结果 |
| --- | --- | --- | --- |
| 查询绑定 | 不带 | 任意 | 返回当前绑定列表 |
| 新增或更新绑定 | 带具体 URI | 大于零 | 写入或刷新有效期 |
| 删除单个绑定 | 带具体 URI | 零 | 移除该绑定 |
| 清除全部绑定 | 星号 | 零 | 移除该 AOR 的全部绑定 |

```mermaid
flowchart TD
    A["REGISTER"] --> B{"是否带 Contact"}
    B -->|否| C["查询绑定"]
    B -->|星号 且 Expires 为零| D["清除全部绑定"]
    B -->|具体 URI| E{"Expires 是否为零"}
    E -->|是| F["删除单个绑定"]
    E -->|否| G["新增或更新绑定"]
```

同一注册器上的所有注册应当使用同一个 Call-ID，CSeq 逐次递增；Contact 的 `action` 参数已弃用，畸形的 expires 按 3600 处理。

#### 4.2.1 边缘代理的构造与处理

讨论边缘代理、边缘代理流程时，Registrar 的原理在于：它让「一个逻辑身份」对应「当前可达的一个或多个设备地址」。Registrar 的实现要求是：处理前必须鉴权；成功后在 200 OK 里列出当前绑定及剩余有效期。

真正容易出错的有两处。把注册当成「登录会话」会带来错误的心跳与超时设计；绑定是靠有效期自然过期的；Registrar 的语义是：它让「一个逻辑身份」对应「当前可达的一个或多个设备地址」。两处都得按同一套判定来实现。

顺着报文走一遍：在边缘代理、边缘代理流程上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就边缘代理、边缘代理流程而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。把这些映射到代码里，还要记得边缘代理、边缘代理流程的判定结果只由注册器与事务用户层产生一次，相邻协议层不再重复补偿。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 边缘代理、边缘代理流程的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合边缘代理、边缘代理流程核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 4.2.2 Keep-Alive 技术的构造与处理

顺着注册与位置服务往下，Keep-Alive 技术、CRLF Keep-Alive 技术这一段要讲清楚的是：UA 的原理在于：UAC/UAS 是一次事务中的角色，不是设备类型；同一台 UA 在不同事务里角色相反。UA 的实现要求是：代码里把「客户端逻辑」和「服务端逻辑」都实现，用事务角色分派而不是用设备型号分派。

顺着Keep-Alive 技术、CRLF Keep-Alive 技术往下，把 UAC 写死成「主叫」会导致被叫侧发起 BYE/re-INVITE 时状态错乱；UDP 的语义是：延迟低、无连接开销，但丢包与消息大小限制要求事务层做重传。

把这条放到一次呼叫里看：在Keep-Alive 技术、CRLF Keep-Alive 技术上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，就Keep-Alive 技术、CRLF Keep-Alive 技术而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；Keep-Alive 技术、CRLF Keep-Alive 技术的判定结果只由注册器与事务用户层产生一次，相邻协议层不再重复补偿。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- Keep-Alive 技术、CRLF Keep-Alive 技术的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合Keep-Alive 技术、CRLF Keep-Alive 技术核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 4.2.3 实例 ID 创建的规则与判定

讨论实例 ID 创建、注册时，UA 须按形式化语法构造相应字段并补齐本层参数。REGISTER 的原理在于：它是 SIP 移动性与多设备的基础，不是登录会话。

真正容易出错的有两处。REGISTER 的实现要求是：To 为 AOR，Contact 为设备地址，Expires 指定有效期；不带 Contact 时用于查询绑定；Contact: * + Expires: 0 是清空所有绑定，误用会「注销」全部设备。两处都得按同一套判定来实现。

顺着报文走一遍：收到 503 属服务器失败，按 Retry-After 退避或切换节点；收到 439 表示首跳不支持所需接入能力，须重注册或恢复流。

AOR 的语义是：它是「找人」用的地址，不指向具体设备；设备地址是 Contact。把这些映射到代码里，还要记得就实例 ID 创建、注册而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在实例 ID 创建、注册的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合实例 ID 创建、注册核对：收到 503 属服务器失败，按 Retry-After 退避或切换节点。
- 在实例 ID 创建、注册上，收到 503 属服务器失败，按 Retry-After 退避或切换节点。

---

#### 4.2.4 后续 REGISTER 请求的构造与处理

讨论后续 REGISTER 请求、发送非 REGISTER 请求时，UAC 不宜在未完成本条校验的情况下进入下一处理阶段。Retry-After 的原理在于：把「暂时不行」与「永远不行」区分开，保护过载节点。

再往下看，Retry-After 的实现要求是：UAC 应退避并尊重该值； 在 flow 失败恢复中也用到相关语义；忽略它立刻高频重试，会把局部过载放大成雪崩。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 503 属服务器失败，按 Retry-After 退避或切换节点；解析后续 REGISTER 请求、发送非 REGISTER 请求的报文时须先展开续折行，避免引号内逗号被误拆。

后续 REGISTER 请求、发送非 REGISTER 请求映射到代码里，UAC 的语义是：所有请求都由某个 UAC 生成；它负责构造必备头字段、发送请求、处理响应与 3xx 重定向；就后续 REGISTER 请求、发送非 REGISTER 请求而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 后续 REGISTER 请求、发送非 REGISTER 请求的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合后续 REGISTER 请求、发送非 REGISTER 请求核对：收到 503 属服务器失败，按 Retry-After 退避或切换节点。
- 在后续 REGISTER 请求、发送非 REGISTER 请求上，收到 503 属服务器失败，按 Retry-After 退避或切换节点。

---

#### 4.2.5 保活与检测 flow 失败的规则与判定

讨论保活与检测 flow 失败、flow 恢复时，flow 的原理在于：把「请求送达 UA」绑定到具体 flow，而不是绑定到一个 IP:端口。flow 的实现要求是：注册器通过 Path/Contact 参数记住 flow；失败时触发恢复与重新注册。

真正容易出错的有两处。NAT 映射超时后沿用已失效的 flow，会出现「注册在线但来电不通」；UAC 的语义是：所有请求都由某个 UAC 生成；它负责构造必备头字段、发送请求、处理响应与 3xx 重定向。两处都得按同一套判定来实现。

顺着报文走一遍：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；收到 503 属服务器失败，按 Retry-After 退避或切换节点。

就保活与检测 flow 失败、flow 恢复而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。把这些映射到代码里，还要记得保活与检测 flow 失败、flow 恢复的判定结果只由注册器与事务用户层产生一次，事务用户层不再重复补偿。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在保活与检测 flow 失败、flow 恢复的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合保活与检测 flow 失败、flow 恢复核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在保活与检测 flow 失败、flow 恢复上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

### 4.3 注册器处理

注册器先校验请求域与身份、执行认证与授权，再逐条处理 Contact 绑定，最后生成 200 响应并列出当前绑定。处理须具备原子性：部分绑定校验失败不得留下半更新状态。
绑定老化由注册器独立计时；客户端离线、连接失效或地址变化而未及时刷新时，过期绑定应被清除，否则将产生「显示在线而来电不可达」。

```mermaid
flowchart TD
    A["收到 REGISTER"] --> B["规范化 AOR 移除全部 URI 参数并还原转义"]
    B --> C["按接收顺序原子处理绑定"]
    C --> D{"有效期是否短于 Min-Expires"}
    D -->|是| E["423 带 Min-Expires"]
    D -->|否| F["200 OK 回送全部当前绑定"]
```

#### 4.3.1 注册项 考量的规则与判定

讨论注册项考量、Media Feature Tag时，tag 的原理在于：它让同一 AOR 下的多个对话、以及分叉产生的多个 2xx 可区分。tag 的实现要求是：与 Call-ID 组成 dialog ID；生成需不可预测，且在同一对话内保持不变。

真正容易出错的有两处。分叉时所有分支共用同一个 To tag，会让 UAC 把多个 2xx 误判为同一对话；Contact 的语义是：注册时它建立绑定；会话建立时它成为对话远端目标，供对端绕过代理发后续请求。两处都得按同一套判定来实现。

顺着报文走一遍：在注册项考量、Media Feature Tag上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就注册项考量、Media Feature Tag而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。把这些映射到代码里，还要记得注册项考量、Media Feature Tag的判定结果只由注册器与事务用户层产生一次，业务层不再重复补偿。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在注册项考量、Media Feature Tag的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合注册项考量、Media Feature Tag核对：tag 的语义是：它让同一 AOR 下的多个对话、以及分叉产生的多个 2xx 可区分。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 4.3.2 Flow-Timer 头字段的语义与实现

顺着注册与位置服务往下，Flow-Timer 头字段、reg-id Contact 头字段 Parameter这一段要讲清楚的是：的原理在于：把「服务器回连 UA」的假定替换为「UA 建连接、UA 保活、注册器记 flow」。的实现要求是：instance-id、reg-id、ob、Path、CRLF/STUN 保活、flow 失败恢复、439/503 处理。

顺着Flow-Timer 头字段、reg-id Contact 头字段 Parameter往下，不做保活与 flow 恢复，移动终端会在 NAT 映射老化后「在线却收不到来电」；SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。

把这条放到一次呼叫里看：在Flow-Timer 头字段、reg-id Contact 头字段 Parameter上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，就Flow-Timer 头字段、reg-id Contact 头字段 Parameter而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；Flow-Timer 头字段、reg-id Contact 头字段 Parameter的判定结果只由注册器与事务用户层产生一次，业务层不再重复补偿。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- Flow-Timer 头字段、reg-id Contact 头字段 Parameter这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Flow-Timer 头字段、reg-id Contact 头字段 Parameter核对：flow 的语义是：把「请求送达 UA」绑定到具体 flow，而不是绑定到一个 IP:端口。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 4.3.3 SIP/SIPS URI 参数的机制与边界

在注册与位置服务中，代理宜按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。flow 的原理在于：把「请求送达 UA」绑定到具体 flow，而不是绑定到一个 IP:端口，这也是 SIP/SIPS URI 参数、SIP 选项 Tag 要处理的。

放在注册与位置服务里，flow 的实现要求是：注册器通过 Path/Contact 参数记住 flow；失败时触发恢复与重新注册；NAT 映射超时后沿用已失效的 flow，会出现「注册在线但来电不通」。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 439 表示首跳不支持所需接入能力，须重注册或恢复流。

就SIP/SIPS URI 参数、SIP 选项 Tag而言，实现上要记住两点。Require 的语义是：把「能力声明」升级为「能力强制」，失败时对方必须明确拒绝；就SIP/SIPS URI 参数、SIP 选项 Tag而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读SIP/SIPS URI 参数、SIP 选项 Tag的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合SIP/SIPS URI 参数、SIP 选项 Tag核对：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在SIP/SIPS URI 参数、SIP 选项 Tag上，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 4.3.4 处理 Incoming 请求的规则与判定

讨论处理 Incoming 请求、处理 Outgoing 请求时，代理宜按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。received 的原理在于：让响应能回到 NAT/多地址环境下真正的源地址，而不是 Via 里写的地址。

再往下看，received 的实现要求是：代理发现源地址与 sent-by 不一致时添加；响应回送时优先使用它；忽略 received 是「请求出得去、响应回不来」的经典原因。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发；解析处理 Incoming 请求、处理 Outgoing 请求的报文时须先展开续折行，避免引号内逗号被误拆。

处理 Incoming 请求、处理 Outgoing 请求映射到代码里，Route 的语义是：它让对话双方把「信令路径」固定下来，而不必每次重新查位置服务；就处理 Incoming 请求、处理 Outgoing 请求而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在处理 Incoming 请求、处理 Outgoing 请求的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合处理 Incoming 请求、处理 Outgoing 请求核对：收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在处理 Incoming 请求、处理 Outgoing 请求上，收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 4.3.5 注册器流程的语义与实现

顺着注册与位置服务往下，注册器流程、Authoritative 代理 Procedures: 转发请求这一段要讲清楚的是：Content-Length 的原理在于：流式传输（TCP/TLS/SCTP）下是分帧的唯一依据。Content-Length 的实现要求是：按字节计数；值为 0 或缺失按规范处理；与实际体不符应报错。

顺着注册器流程、Authoritative 代理 Procedures: 转发请求往下，多字节内容按字符计数、或读完连接就丢，都会造成下一条消息被并进体里；AOR 的语义是：它是「找人」用的地址，不指向具体设备；设备地址是 Contact。

把这条放到一次呼叫里看：收到 439 表示首跳不支持所需接入能力，须重注册或恢复流；收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

实现上，就注册器流程、Authoritative 代理 Procedures: 转发请求而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；注册器流程、Authoritative 代理 Procedures: 转发请求的判定结果只由注册器与事务用户层产生一次，相邻协议层不再重复补偿。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 注册器流程、Authoritative 代理 Procedures: 转发请求这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合注册器流程、Authoritative 代理 Procedures: 转发请求核对：收到 439 表示首跳不支持所需接入能力，须重注册或恢复流。
- 在注册器流程、Authoritative 代理 Procedures: 转发请求上，收到 439 表示首跳不支持所需接入能力，须重注册或恢复流。

---

#### 4.3.6 订阅 Configuration 包的机制与边界

在注册与位置服务中，实现方不得在未完成本条校验的情况下进入下一处理阶段。To 的原理在于：To tag 是区分分叉分支与建立对话的关键，这也是订阅 Configuration 包、注册要处理的。

放在注册与位置服务里，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Accept 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

就订阅 Configuration 包、注册而言，实现上要记住两点。Contact 的语义是：注册时它建立绑定；会话建立时它成为对话远端目标，供对端绕过代理发后续请求；就订阅 Configuration 包、注册而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
SUBSCRIBE sip:00000000-0000-1000-8000-AABBCCDDEEFF@example.com
SIP/2.0
Via: SIP/2.0/TCP 192.0.2.2;branch=z9hG4bKnlsdkdj2
Max-Forwards: 70
From: <anonymous@example.com>;tag=23324
To: <sip:00000000-0000-1000-8000-AABBCCDDEEFF@example.com>
Call-ID: nSz1TWN54x7My0GvpEBj
CSeq: 1 SUBSCRIBE
Event: ua-profile ;profile-type=device
;vendor="example.com";model="uPhone";version="1.1"
Expires: 0
Supported: path, outbound
```

- 读订阅 Configuration 包、注册的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合订阅 Configuration 包、注册核对字段归属：Accept 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在订阅 Configuration 包、注册上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 4.3.7 Incoming Call 与代理 Crash的语义与实现

讨论Incoming Call 与代理 Crash、Outgoing Call时，To 的原理在于：To tag 是区分分叉分支与建立对话的关键。To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。

再往下看，UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型；Route 的语义是：它让对话双方把「信令路径」固定下来，而不必每次重新查位置服务。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

Incoming Call 与代理 Crash、Outgoing Call映射到代码里，就Incoming Call 与代理 Crash、Outgoing Call而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；Incoming Call 与代理 Crash、Outgoing Call的判定结果只由注册器与事务用户层产生一次，业务层不再重复补偿。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
INVITE sip:bob@example.com SIP/2.0
To: Bob <sip:bob@example.com>
From: Alice <sip:alice@a.example>;tag=02935
Call-ID: klmvCxVWGp6MxJp2T2mb
CSeq: 1 INVITE
```

- Incoming Call 与代理 Crash、Outgoing Call这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Incoming Call 与代理 Crash、Outgoing Call核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Incoming Call 与代理 Crash、Outgoing Call上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

### 4.4 客户端发起的连接与流

基础模型假定服务器可主动连接用户代理或异步送达数据报；防火墙、地址转换与服务器提供证书的 TLS 场景常使该假定不成立。现行机制改为：连接由用户代理发起并维持，后续请求沿已有连接（称为流）送达。

| 机制 | 作用 | 关键约束 |
| --- | --- | --- |
| Path | 记录注册路径上的中间代理 | 入向请求沿该路径回到 UA |
| +sip.instance | 持久实例标识 | 必须为 URN |
| reg-id 与 ob | 区分同一实例的多个绑定与流 | 注册器按 instance-id 合并、按 reg-id 替换 |
| 流令牌 | 边缘代理插入 Path 的连接标识 | 长度不超过 20 字符 |

```mermaid
flowchart LR
    A["UA"] -->|REGISTER 带 instance 与 ob| B["边缘代理"]
    B -->|Path 加流令牌| C["注册器"]
    C -->|按 instance-id 合并 按 reg-id 替换| D["绑定表"]
    D -->|入向请求沿 Path 回送| A
```

#### 4.4.1 要求的语义与实现

顺着注册与位置服务往下，要求、运营 Notes Transports这一段要讲清楚的是：的原理在于：把「服务器回连 UA」的假定替换为「UA 建连接、UA 保活、注册器记 flow」。的实现要求是：instance-id、reg-id、ob、Path、CRLF/STUN 保活、flow 失败恢复、439/503 处理。

换个角度看，不做保活与 flow 恢复，移动终端会在 NAT 映射老化后「在线却收不到来电」；UDP 的语义是：延迟低、无连接开销，但丢包与消息大小限制要求事务层做重传。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在要求、运营 Notes Transports上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把要求、运营 Notes Transports的约束写成代码时，就要求、运营 Notes Transports而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；要求、运营 Notes Transports的判定结果只由注册器与事务用户层产生一次，事务用户层不再重复补偿。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 要求、运营 Notes Transports这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合要求、运营 Notes Transports核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 4.4.2 规范性参考文献的语义与实现

读注册与位置服务的规范文档时，要分清「本规范规定了什么」与「本规范引用了什么」，前者可落成代码分支，后者须回到被引用的规范核对。的原理在于：把「服务器回连 UA」的假定替换为「UA 建连接、UA 保活、注册器记 flow」。

真正容易出错的有两处。的实现要求是：instance-id、reg-id、ob、Path、CRLF/STUN 保活、flow 失败恢复、439/503 处理；不做保活与 flow 恢复，移动终端会在 NAT 映射老化后「在线却收不到来电」。两处都得按同一套判定来实现。

顺着报文走一遍：读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

Session 的语义是：SIP 只负责协商与生命周期，媒体本身走独立通道。把这些映射到代码里，还要记得就规范性参考文献、资料性参考文献而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 规范性参考文献、资料性参考文献这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合规范性参考文献、资料性参考文献核对：收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。
- 在规范性参考文献、资料性参考文献上，收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

---

### 4.5 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**注册与位置服务：绑定不是登录**

```text
REGISTER sip:registrar.example.com SIP/2.0
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=456248
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Call-ID: 843817637684230@998sdasdh09
CSeq: 1826 REGISTER
```

```mermaid
flowchart TD
    A["REGISTER"] --> B{"Contact 是否为星号"}
    B -->|是 且 Expires 为零| C["清除全部绑定"]
    B -->|否| D{"是否带 Contact"}
    D -->|否| E["查询现有绑定"]
    D -->|是| F["新增 更新或按 Expires 删除"]
    F --> G{"有效期是否短于下限"}
    G -->|是| H["423 带 Min-Expires"]
    G -->|否| I["原子提交并回 200 OK"]
```

### 4.6 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **Location Service**：位置服务，registrar 写入、代理查询的绑定数据库。 （中文：位置服务）
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **Registrar**：注册器，接收 REGISTER 并把 AOR 与 Contact 的绑定写入位置服务。 （中文：注册器）
- **REGISTER**：REGISTER 方法，把 AOR 与 Contact 绑定写入位置服务。 （中文：注册）
- **Contact**：Contact 头字段给出 UA 直接可达的 URI。 （中文：联系地址）
- **Route**：Route 头字段列出请求必须经由的代理，顺序即经过顺序。 （中文：路由）
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **sips**：sips: URI 方案，表达请求路径上每一跳使用 TLS。 （中文：安全的 SIP URI 方案）
- **Expires**：Expires 头字段，给出有效期（秒），常见于 REGISTER、SUBSCRIBE、Contact 参数。
- **Session**：会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话）
- **UA**：User Agent，SIP 端点，既能发起请求也能接收请求。 （中文：用户代理）
- **UAS**：User Agent Server，接收请求、校验并生成响应的逻辑角色。 （中文：用户代理服务器）
- **Request-URI**：请求行里的目标 URI，是请求要送达的逻辑地址。
- **Transaction**：事务，一个请求加所有响应（及相应 ACK）的可靠交付单元，跳-by-跳存在。 （中文：事务）
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **Min-Expires**：Min-Expires 头字段，注册器在 423 响应中告知允许的最短有效期。
- **423**：423 Interval Too Brief，注册有效期短于注册器允许的最小值。
- **Call-ID**：Call-ID 头字段，唯一标识一次呼叫或一组相关请求的不透明字符串。 （中文：呼叫标识符）
- **flow**：flow，UA 与代理之间一条由 UA 发起的传输连接（TCP/TLS/UDP 关联）。
- **Outbound**：由 UA 发起并维持到代理或注册器的连接，供后续请求复用。 （中文：客户端发起连接机制）
- **reg-id**：注册标识参数，区分同一 UA 实例建立的多个注册与流。 （中文：注册 ID）
- **Path**：注册时记录 REGISTER 经过的中间代理，供后续请求沿原路返回。

### 4.7 本章小结

注册维护的是带有效期的地址映射，而非会话状态。位置服务回答「往哪送」，流与保活回答「沿哪条连接送」，二者分属不同层次。
注册与位置服务各节共享同一条层间契约：先归一化、再判定、后释放；掌握这条顺序比单独记忆字段清单更有用。

**本章知识结构**

```mermaid
flowchart TD
    A["绑定模型"] --> B["四类注册操作"]
    B --> C["注册器处理"]
    C --> D["位置服务"]
    D --> E["入向请求路由"]
```

**本章习题**

1. 查询绑定与清空绑定在报文形式上有何区别？
2. 423 与 439 分别由哪一方产生、要求客户端如何响应？
3. 说明实例 ID、reg-id、ob 参数、Path 与流令牌在入向呼叫定位中的作用。

---

## 第05章 会话建立

**本章提要**：本章按呼叫第二阶段讲解初始 INVITE 的构造、服务端处理、进展响应、最终响应与两种确认方式。

**学习目标**：能够独立构造一条合规的初始 INVITE；掌握 UAS 的校验顺序与响应生成规则；理解两种 ACK 的生成层次及成功响应后的状态保留。

**组织方式**：第 5 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 5.1 | 构造初始请求 | 4 |
| 5.2 | 服务端处理顺序 | 5 |
| 5.3 | 进展响应 | 4 |
| 5.4 | 最终响应与确认 | 5 |
| 5.5 | 重定向与失败处理 | 1 |
| 5.6 | 形式化描述与状态图 | — |
| 5.7 | 本章术语精解 | — |
| 5.8 | 本章小结 | — |

> INVITE 三次握手与两种 ACK

```mermaid
sequenceDiagram
    participant A as 主叫 UAC
    participant P as 代理
    participant B as 被叫 UAS
    A->>P: INVITE
    P->>B: INVITE
    P-->>A: 100 Trying
    B-->>P: 180 Ringing
    P-->>A: 180 Ringing
    B-->>P: 200 OK 带 To tag 与 Contact
    P-->>A: 200 OK
    A->>B: ACK 端到端直达
    Note over A,B: 媒体沿独立通道建立
```

### 5.1 构造初始请求

UAC 依次确定请求 URI、To、From、Call-ID、CSeq、Max-Forwards、Via、Contact、Supported 与 Require，再附加消息体。请求 URI 为初始目标，To 为逻辑被叫，二者可以不同；From 必须带本地生成的 tag。
Via 的 branch 在同一事务内保持不变；Max-Forwards 取充足初值；Contact 给出本端直接可达地址，供对端构造对话内请求与响应回送。
Supported 声明可选能力，Require 声明必备能力；把可选能力误写入 Require 会导致 420 响应与呼叫失败。

| 头字段 | 构造要求 |
| --- | --- |
| Request-URI | 初值应等于 To 的 URI；不含未转义空格，不用尖括号包围；REGISTER 例外 |
| To | 由 UAC 构造，不带 tag；对话外请求不得含 To tag |
| From | 必须带 UAC 生成的 tag，全局唯一且至少 32 位随机性 |
| Call-ID | 大小写敏感，逐字节比较；对话内保持不变 |
| CSeq | 序列号小于 2 的 31 次方，方法部分与请求方法一致 |
| Max-Forwards | 初值推荐 70 |
| Via | branch 必须以 z9hG4bK 开头；CANCEL 与非 2xx 的 ACK 复用原 branch |
| Contact | 建立对话的请求中恰好一个 |

```mermaid
flowchart TD
    A["生成 Request-URI"] --> B["填六个强制头字段"]
    B --> C["From tag 与 Call-ID 随机且唯一"]
    C --> D["Via branch 以 z9hG4bK 开头"]
    D --> E["CSeq 方法一致 序列号合规"]
    E --> F["Max-Forwards 初值 70"]
```

#### 5.1.1 附加消息组件的规则与判定

讨论附加消息组件、Supported 与 Require时，附加组件包括 Subject、Organization、User-Agent、Date、Alert-Info、Priority 等可选头字段。2xx 的 ACK 由 UAC 核心生成并直接交给传输层，而不是交给客户端事务；其 CSeq 序列号必须与被确认的 INVITE 相同、方法为 ACK，并必须包含与 INVITE 相同的凭证。

真正容易出错的有两处。可选不等于可随意：例如 Alert-Info 的使用受更新，Priority 取值受注册表约束；可选头字段不应影响事务匹配与路由决策，解析器要能安全忽略未知扩展头。两处都得按同一套判定来实现。

顺着报文走一遍：在附加消息组件、Supported 与 Require上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

UAC 核心在收到第一个 2xx 之后 64*T1 秒即认为 INVITE 事务完成；此时所有尚未转入已建立对话的早期对话都被终止，之后不再预期有新的 2xx 到达。把这些映射到代码里，还要记得初始 INVITE 应当带 Allow、Supported，可以带 Accept 与 Expires；Expires 指示的时间已到仍未收到最终应答时，UAC 核心应当为该 INVITE 生成 CANCEL。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在附加消息组件、Supported 与 Require的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合附加消息组件、Supported 与 Require核对：MESSAGE 的语义是：它提供「一次请求带一段内容」的短消息模型，不建立对话。
- received 与 rport 参数帮助 NAT 后的响应回到正确地址；忽略它们会出现「请求出得去、响应回不来」。

---

#### 5.1.2 To的构造与处理

顺着会话建立往下，To、Request-URI这一段要讲清楚的是：把 To 当成「一定会送达的物理地址」是错的：真正决定下一跳的是 Request-URI、Route 与位置服务。若 2xx 中的 offer 不可接受，UAC 核心必须在 ACK 中生成一份合法的 answer，然后立即发送 BYE；若 ACK 之后不愿继续该对话，也必须以 BYE 终止。

顺着To、Request-URI往下，Request-URI 是请求要送达的逻辑目标；初始 INVITE 一般来自用户输入的 AOR，对话内请求改用远端目标；代理可基于位置服务改写 Request-URI 的目标，但重定向上游看到的是 3xx 里的 Contact，而不是被静默替换。

把这条放到一次呼叫里看：收到 411 属请求失败，修正本请求后重试，不得沿用原报文直接重发；To 头字段由 UAC 构造请求时生成且不带 tag；To tag 由 UAS 在 1xx／2xx 中补齐并保持不变。

实现上，INVITE 被拒绝时，常见情形是 486 Busy Here；若 UAS 知道没有任何其他端系统能接受本次呼叫，才应当改发 600 Busy Everywhere；拒绝 INVITE 中的 offer 应当返回 488 Not Acceptable Here，并应当在 Warning 中说明拒绝该 offer 的原因。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- To、Request-URI的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合To、Request-URI核对字段归属：To 头字段由 UAC 构造请求时生成且不带 tag；To tag 由 UAS 在 1xx／2xx 中补齐并保持不变。
- 在To、Request-URI上，收到 411 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 5.1.3 Max-Forwards的语义与实现

顺着会话建立往下，Max-Forwards、CSeq这一段要讲清楚的是：From 可以带显示名，但显示名不参与任何协议判断；隐私显示由其它机制处理。对 INVITE 的 2xx 应当包含 Allow 与 Supported，可以包含 Accept，使 UAC 无需探测即可得知 UAS 在整个呼叫期间支持的特性与扩展。

换个角度看，重传请求时 From tag 必须保持不变，否则会被当成不同事务甚至不同对话；Max-Forwards 每经一跳减一，到 0 时回 483 Too Many Hops，用于限制转发链长度。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 483 表示跳数耗尽；CSeq 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

把Max-Forwards、CSeq的约束写成代码时，若服务器在 64*T1 秒内重传 2xx 仍未收到 ACK，对话已被确认，但应当按 BYE 终止会话；支持 INVITE 的 UA 必须同时支持 ACK、CANCEL 与 BYE；对 INVITE 的 2xx 既建立会话，也在发出 INVITE 的 UA 与生成该 2xx 的 UA 之间创建一个对话。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- Max-Forwards、CSeq这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Max-Forwards、CSeq核对字段归属：CSeq 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Max-Forwards、CSeq上，收到 483 表示跳数耗尽。

---

#### 5.1.4 无法识别响应的构造与处理

讨论无法识别响应、事务 Layer 错误时，实现应保留足够的日志上下文（branch、下一跳、传输类型）以便定位。由于分叉，单个 INVITE 可能在 UAC 处收到多个 2xx；各响应以 To 的 tag 区分，每个都代表一个独立的、具有不同对话标识的对话，而这些对话同属一次呼叫。

再往下看，发送请求前要确定下一跳：Route 顶部 URI 优先，否则用 Request-URI 按传输规则解析；请求一旦交给事务层，重传与超时由事务层负责；UAC 核心不应自己再补发一遍。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

无法识别响应、事务 Layer 错误映射到代码里，offer 与 answer 只能出现在 INVITE 请求、INVITE 响应和 ACK 中；一次 offer/answer 交换处于某个对话的上下文，若 INVITE 产生多个对话则每个对话各有一次独立交换；只符合本规范的 UA 必须支持两种交换：offer 在 INVITE 中而 answer 在 2xx 中（同一份 answer 也可提前放在 1xx 中），或者 offer 在 2xx 中而 answer 在 ACK 中。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 无法识别响应、事务 Layer 错误的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合无法识别响应、事务 Layer 错误核对：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在无法识别响应、事务 Layer 错误上，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

### 5.2 服务端处理顺序

UAS 依次执行方法检查、头字段检查、内容处理、扩展应用、业务处理与响应生成。方法不支持时返回 501 并携带 Allow；请求 URI 与 To 不匹配、合并请求等情形须按既定规则判定。
头字段检查包含 To 与 Request-URI 的合法性、Require 中是否含不支持的 option tag、内容长度与类型是否可处理。遇到不支持的扩展，返回 420 并携带 Unsupported。
UAS 在生成响应时补齐 To tag；1xx 与 2xx 中的 tag 必须一致，因为同一 UAS 建立的是同一个对话。无状态 UAS 不保存事务状态，因而只能按请求独立应答，无法吸收重传。

```mermaid
flowchart TD
    A["接收请求"] --> B["方法与头字段校验"]
    B --> C["内容类型 编码 语言校验"]
    C --> D["扩展与 option tag 校验"]
    D --> E["业务处理"]
    E --> F["生成响应并复制 Via From Call-ID CSeq"]
    F --> G["按需补 To tag Contact 与 Record-Route"]
```

UAS 的请求处理是原子的：接受则全部状态变更生效，拒绝则一个都不执行；405 必须带 Allow，420 必须带 Unsupported，合并请求回 482。

#### 5.2.1 处理 3xx 响应的机制与边界

在会话建立中，408/481/482/483 等各有诊断含义：超时、对话/事务不存在、环路、跳数耗尽。UAC 必须把它收到的第一份会话描述当作 answer，并忽略初始 INVITE 后续响应中的任何会话描述；所有支持 INVITE 的用户代理必须支持 SDP 作为描述会话的手段，这也是处理 3xx 响应、处理 4xx 响应要处理的。

放在会话建立里，UAC 不应未经判定地对所有 4xx 重试；重试只会放大问题；响应必须按 Via 列表逐跳校验与剥离；最外层 Via 必须是本端发出的那一层。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 301 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发；收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

就处理 3xx 响应、处理 4xx 响应而言，实现上要记住两点。Content-Disposition 缺失时，application/sdp 的消息体隐含 disposition 为 session，其他内容类型隐含 render；因此 INVITE 与 ACK 同时含消息体是可能的；UAS 若长时间无法应答 INVITE，必须每分钟发送一个非 100 的临时响应，以防同一事务内两次响应间隔达到三分钟而被代理取消。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读处理 3xx 响应、处理 4xx 响应的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合处理 3xx 响应、处理 4xx 响应核对：收到 301 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。
- 在处理 3xx 响应、处理 4xx 响应上，收到 301 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。

---

#### 5.2.2 用户代理服务端的流程与条件

在会话建立中，实现方须按形式化语法构造相应字段并补齐本层参数。对 INVITE 的 2xx 交给传输层的间隔从 T1 开始、每次重传加倍直到 T2；收到该响应的 ACK 后停止重传，且不论响应用何种传输协议发送都如此，这也是用户代理服务端、无状态用户代理服务端要处理的。

这里要注意两点。CANCEL 的原理在于：它与被取消请求存在竞态：2xx 一旦发出，取消就失去意义；CANCEL 的实现要求是：自身是独立事务，回 200 OK；被取消的 INVITE 回 487；代理向待响应分支转发。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在用户代理服务端、无状态用户代理服务端上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。把 CANCEL 当成「挂断」或给 CANCEL 带消息体，都不符合规范；UAS 的语义是：它按「方法→头字段→内容→扩展→业务→响应」的固定顺序处理，保证错误响应码可预期。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看用户代理服务端、无状态用户代理服务端的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合用户代理服务端、无状态用户代理服务端核对：UAS 的语义是：它按「方法→头字段→内容→扩展→业务→响应」的固定顺序处理，保证错误响应码可预期。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 5.2.3 Method Inspection的构造与处理

讨论Method Inspection、头 Inspection时，ACK 与 CANCEL 是特殊方法，UAS 的处理路径与普通请求不同。头字段检查包括 To/Request-URI 是否属于本域、merged request 检测、Require 扩展检查。

再往下看，To 与 Request-URI 不一致不一定是错误（重定向、路由场景常见），但 UAS 要能识别自己是否是最终目标；UAS 须先完成该项校验，再进入下一处理阶段。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 405 属请求失败，修正本请求后重试，不得沿用原报文直接重发；解析Method Inspection、头 Inspection的报文时须先展开续折行，避免引号内逗号被误拆。

Method Inspection、头 Inspection映射到代码里，Supported 的原理在于：让对端知道可以安全使用哪些扩展，但不强制；Supported 的实现要求是：未知标签应能安全忽略；出现 Require 时才需要强制检查。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- Method Inspection、头 Inspection的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合Method Inspection、头 Inspection核对：收到 405 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在Method Inspection、头 Inspection上，收到 405 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 5.2.4 与 Request-URI的规则与判定

顺着会话建立往下，与 Request-URI、Merged 请求这一段要讲清楚的是：Require 中出现不支持的 option tag → 420 Bad Extension + Unsupported。检查必须发生在业务处理之前，因为对端可能依赖该扩展的语义。

顺着与 Request-URI、Merged 请求往下，Supported 里没列的扩展不代表一定不支持，但 Require 里的必须明确表态；UAS 须原子执行会话状态变更，而远端目标与序号按目标刷新规则独立判定。

把这条放到一次呼叫里看：收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Require 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

实现上，Supported 的原理在于：让对端知道可以安全使用哪些扩展，但不强制；Supported 的实现要求是：未知标签应能安全忽略；出现 Require 时才需要强制检查。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在与 Request-URI、Merged 请求的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合与 Request-URI、Merged 请求核对字段归属：Require 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在与 Request-URI、Merged 请求上，收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 5.2.5 Applying Extensions的机制与边界

Applying Extensions、处理请求放在会话建立里看，只有 100 可作为 non-INVITE 的临时响应，且须待 Timer E 达到 T2 之后再发；对非 INVITE 事务的临时响应时机做了收紧。最终响应由事务层负责重传，UAS 核心不得自己循环重发。

规范在这一条上用的是禁止级措辞。生成响应要复制请求的 Via/From/To/Call-ID/CSeq，并按需添加 To tag、Record-Route、Contact；换句话说，UAS 不得在未完成本条校验的情况下进入下一处理阶段。

一次典型的流程里，收到 421 表示请求需要特定扩展才能处理；收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

在会话建立的实现里，REGISTER 的原理在于：它是 SIP 移动性与多设备的基础，不是登录会话；REGISTER 的实现要求是：To 为 AOR，Contact 为设备地址，Expires 指定有效期；不带 Contact 时用于查询绑定。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读Applying Extensions、处理请求的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合Applying Extensions、处理请求核对：收到 421 表示请求需要特定扩展才能处理。
- 在Applying Extensions、处理请求上，收到 421 表示请求需要特定扩展才能处理。

---

### 5.3 进展响应

100 由下一跳逐跳生成，表示已收到并正在处理，不代表业务进展；事务用户不得自行生成 100。
180 表示振铃，181 表示前转，182 表示排队，183 表示会话进展并可携带会话描述用于早期媒体。1xx 均非最终结果，主叫收到后停止请求重传，但仍须等待最终响应。
现行规则禁止对 non-INVITE 请求发送状态码非 100 的临时响应；100 的发送时机受 Timer E 与 T2 约束，事务有状态元素不得对 non-INVITE 生成 408，也不得转发迟到响应。不可靠 1xx 不作要求确认，其可靠递送与确认机制属另一套扩展，不在本书展开。

| 响应 | 生成方 | 对 UAC 重传的影响 | To tag |
| --- | --- | --- | --- |
| 100 Trying | 逐跳生成 | 抑制上游 INVITE 重传 | 除 100 外所有响应使用同一 tag |
| 180 Ringing | UAS 业务层 | 停止请求重传，仍等待最终响应 | 必须补齐 |
| 183 Session Progress | UAS 业务层 | 同上，可携带会话描述 | 必须补齐 |

```mermaid
flowchart TD
    A["UAS 收到 INVITE"] --> B["逐跳生成 100 抑制重传"]
    B --> C["业务层生成 180 或 183"]
    C --> D["补 To tag 形成早期对话"]
    D --> E["每分钟至少一封非 100 临时响应"]
```

UAS 必须每分钟发送一个非 100 临时响应；事务用户不得自行生成 100。

#### 5.3.1 发起会话的流程与条件

发起会话、进展放在会话建立里看，进展响应不改变会话的最终结果，UAS 仍需给出最终响应。UAS 可用 1xx 报告进展；是否发 100 Trying 由逐跳策略决定。

在发起会话、进展这一节，183 让主叫在接通前收到媒体描述，常用于回铃音/早期媒体；UAS 可生成对应类别的响应并携带规定伴随字段。两处指向的是同一个层间约定。

一次典型的流程里，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；解析发起会话、进展的报文时须先展开续折行，避免引号内逗号被误拆。

映射到解析器或状态机上，有两点要记住。ACK 的原理在于：2xx 的 ACK 由 TU 生成、是新的事务、Request-URI 取 2xx 的 Contact；非 2xx 的 ACK 由事务层生成、复用原 branch；ACK 的实现要求是：收到 2xx 必须立即 ACK；CSeq 序号同 INVITE，方法改为 ACK。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 看发起会话、进展的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合发起会话、进展核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在发起会话、进展上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 5.3.2 UAC 处理的机制与边界

UAC 处理、处理 INVITE 响应放在会话建立里看，UAC 可在相应报文中携带该字段并保持请求与响应一致。ACK 的原理在于：2xx 的 ACK 由 TU 生成、是新的事务、Request-URI 取 2xx 的 Contact；非 2xx 的 ACK 由事务层生成、复用原 branch。

在UAC 处理、处理 INVITE 响应这一节，ACK 的实现要求是：收到 2xx 必须立即 ACK；CSeq 序号同 INVITE，方法改为 ACK；两种 ACK 混用会让 UAS 一直重传 200 OK，直到 Timer H 超时。两处指向的是同一个层间约定。

一次典型的流程里，收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

映射到解析器或状态机上，有两点要记住。UAS 的语义是：它按「方法→头字段→内容→扩展→业务→响应」的固定顺序处理，保证错误响应码可预期；就UAC 处理、处理 INVITE 响应而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 读UAC 处理、处理 INVITE 响应的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合UAC 处理、处理 INVITE 响应核对：收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在UAC 处理、处理 INVITE 响应上，收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 5.3.3 Creating 初始 INVITE的规则与判定

讨论Creating 初始 INVITE、处理的 INVITE时，初始 INVITE 要带 offer、Contact、Supported，且必须准备处理 1xx/2xx/3xx/4xx/5xx/6xx。UAC 创建的对话状态在收到第一个带 To tag 的响应时才完整。

再往下看，INVITE 事务与对话生命周期不同：2xx 之后事务结束（现行规则修正），对话继续；INVITE 的原理在于：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 487 表示原请求已被取消，属正常收尾；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

Creating 初始 INVITE、处理的 INVITE映射到代码里，INVITE 的实现要求是：初始 INVITE 携带 offer、Contact；UAC 需处理 1xx/2xx/3xx/4xx/5xx/6xx；把 re-INVITE 当「新呼叫」会重置 dialog ID，导致原有对话状态丢失。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 在Creating 初始 INVITE、处理的 INVITE的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Creating 初始 INVITE、处理的 INVITE核对：收到 487 表示原请求已被取消，属正常收尾。
- 在Creating 初始 INVITE、处理的 INVITE上，收到 487 表示原请求已被取消，属正常收尾。

---

#### 5.3.4 小结的变更的规则与判定

讨论小结的变更、原因变更时，INVITE 的原理在于：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK。INVITE 的实现要求是：初始 INVITE 携带 offer、Contact；UAC 需处理 1xx/2xx/3xx/4xx/5xx/6xx。

真正容易出错的有两处。把 re-INVITE 当「新呼叫」会重置 dialog ID，导致原有对话状态丢失；INVITE 的语义是：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK。两处都得按同一套判定来实现。

顺着报文走一遍：在小结的变更、原因变更上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就小结的变更、原因变更而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。把这些映射到代码里，还要记得小结的变更、原因变更的判定结果只由用户代理服务端核心产生一次，相邻协议层不再重复补偿。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在小结的变更、原因变更的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合小结的变更、原因变更核对：INVITE 的语义是：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 5.4 最终响应与确认

非 2xx 最终响应由事务层处理：UAC 在同一事务内生成 ACK，其 branch 与原 INVITE 相同，属于事务内确认。
2xx 响应由事务用户处理：UAC 生成新的 ACK 请求，带新的 branch，沿对话路由集直接送达 UAS。ACK 可携带应答侧的会话描述，完成会话描述的交换。
服务端在发出 2xx 后必须保留事务状态一段时间，以吸收重传的 2xx 并等待对应 ACK；状态按定时器上限释放。若过早释放，重传的成功响应将无法匹配，表现为 200 持续重发直至超时。
分叉时主叫可能收到多个 2xx，每个都建立独立对话并各自发送 ACK；主叫须为每个成功分支维护对话状态，或以 BYE 结束不保留的分支。

| 对比项 | 2xx 的 ACK | 非 2xx 的 ACK |
| --- | --- | --- |
| 生成层次 | 事务用户即业务层 | 事务层 |
| branch | 新 branch，构成新事务 | 复用原 INVITE 的 branch |
| 目标 | 端到端直达 UAS 的 Contact | 与 INVITE 同路径逐跳转发 |
| 服务端状态 | 进入 Accepted，由 Timer L 等待 ACK | 进入 Completed，由 Timer H 等待 ACK |

```mermaid
flowchart TD
    A["最终响应"] --> B{"是否 2xx"}
    B -->|是| C["业务层生成 ACK 用新 branch"]
    B -->|否| D["事务层生成 ACK 复用原 branch"]
    C --> E["服务端 Timer L 等待 ACK"]
    D --> F["服务端 Timer H 等待 ACK"]
```

2xx 重传从 T1 起翻倍至 T2；BYE 不发 ACK，因为 ACK 只用于确认 INVITE 的响应。

#### 5.4.1 服务端事务影响的构造与处理

讨论服务端事务影响、客户端事务影响时，实现方须生成对应类别的响应并携带规定伴随字段。To 的原理在于：To tag 是区分分叉分支与建立对话的关键。

真正容易出错的有两处。To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。两处都得按同一套判定来实现。

顺着报文走一遍：T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源；解析服务端事务影响、客户端事务影响的报文时须先展开续折行，避免引号内逗号被误拆。

就服务端事务影响、客户端事务影响而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。把这些映射到代码里，还要记得服务端事务影响、客户端事务影响的判定结果只由用户代理服务端核心产生一次，相邻协议层不再重复补偿。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 服务端事务影响、客户端事务影响的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合服务端事务影响、客户端事务影响核对：T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。
- 在服务端事务影响、客户端事务影响上，T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

---

#### 5.4.2 本节机制的构造与处理

顺着会话建立往下，本节机制、本节机制这一段要讲清楚的是：实现方不得在缺少匹配事务时继续转发。T2 的原理在于：防止指数退避无限增长，控制最坏情况下的重传频率。

换个角度看，T2 的实现要求是：Timer A/E/G 的退避上限都取 T2；把 T2 设得过小会让高延迟链路持续重传；过大则故障发现太慢。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

把本节机制、本节机制的约束写成代码时，T1 的语义是：所有定时器（A/B/E/F/G/H 等）都由它派生，保证不同实现节奏一致；就本节机制、本节机制而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 本节机制、本节机制的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合本节机制、本节机制核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在本节机制、本节机制上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 5.4.3 Pages 126 through 128的机制与边界

Pages 126 through 128、Pages 134 135放在会话建立里看，客户端须按形式化语法构造相应字段并补齐本层参数。Transaction 的原理在于：它把丢包、重传、超时收敛在一层，上层 TU 只看到「最终响应」。

在Pages 126 through 128、Pages 134 135这一节，Transaction 的实现要求是：由 Via 的 branch + sent-by + CSeq 方法匹配；每个代理跳各有自己的事务；把事务与对话混用会出现「BYE 之后状态全丢但 200 OK 还在重传」这类疑难问题。两处指向的是同一个层间约定。

一次典型的流程里，收到 300 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发；Timer D 的取值决定状态保留到何时（INVITE 客户端 Completed 后保留状态吸收重传响应）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

映射到解析器或状态机上，有两点要记住。ACK 的语义是：2xx 的 ACK 由 TU 生成、是新的事务、Request-URI 取 2xx 的 Contact；非 2xx 的 ACK 由事务层生成、复用原 branch；就Pages 126 through 128、Pages 134 135而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读Pages 126 through 128、Pages 134 135的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合Pages 126 through 128、Pages 134 135核对：收到 300 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。
- 在Pages 126 through 128、Pages 134 135上，收到 300 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。

---

#### 5.4.4 本节机制的机制与边界

在会话建立中，服务端须生成对应类别的响应并携带规定伴随字段。的原理在于：严格按早期基础规则实现会把 2xx 之后的 INVITE 重传误认成新请求，现行规则修正了它，这也是本节机制、本节机制要处理的。

这里要注意两点。的实现要求是：服务端事务在 2xx 后保留状态吸收重传；客户端事务正确匹配 2xx；无法匹配的响应按新规则处理；讲事务状态机时不叠加现行规则，就会把已废止的行为当成现行规则。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，Timer B 的取值决定状态保留到何时（INVITE 客户端总超时，64*T1）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源；解析本节机制、本节机制的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。就本节机制、本节机制而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；本节机制、本节机制的判定结果只由用户代理服务端核心产生一次，事务用户层不再重复补偿。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读本节机制、本节机制的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合本节机制、本节机制核对：Timer B 的取值决定状态保留到何时（INVITE 客户端总超时，64*T1）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。
- 在本节机制、本节机制上，Timer B 的取值决定状态保留到何时（INVITE 客户端总超时，64*T1）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

---

#### 5.4.5 注册项 考量的流程与条件

在会话建立中，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通，这也是注册项考量、安全考量要处理的。

放在会话建立里，典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」；SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。这两处都不能靠对端容错来兜底。

到了实际流程中，在注册项考量、安全考量上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就注册项考量、安全考量而言，实现上要记住两点。就注册项考量、安全考量而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；注册项考量、安全考量的判定结果只由用户代理服务端核心产生一次，事务用户层不再重复补偿。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 看注册项考量、安全考量的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合注册项考量、安全考量核对：INVITE 的语义是：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 5.5 重定向与失败处理

3xx 响应在 Contact 中给出新目标：301 为永久移动，应更新后续目标；302 为临时移动，本次改投而原地址仍有效；305 要求经指定代理发送；300 给出多个可选目标由主叫决定。
4xx、5xx、6xx 由主叫按层级判定：4xx 修正本请求后重试，5xx 退避或换节点，6xx 终止全部分叉。487 表示原请求已被取消，属正常收尾而非故障。

| 类别 | 处理方式 | 典型判据 |
| --- | --- | --- |
| 3xx | UAC 按 Contact 重新构造请求 | 顺序搜索中 2xx 与 6xx 都会终止搜索 |
| 4xx | 修正请求后重试或结束 | 401 与 407 是挑战而非最终失败，重发时 CSeq 递增 |
| 5xx | 可换节点重试 | 503 可带 Retry-After |
| 6xx | 终止整个搜索 | 全局失败，不再尝试其他目标 |

```mermaid
flowchart TD
    A["收到响应"] --> B{"类别"}
    B -->|3xx| C["UAC 按新目标重发"]
    B -->|401 或 407| D["带凭据重发 CSeq 递增"]
    B -->|5xx| E["换节点重试"]
    B -->|6xx| F["终止整个搜索"]
```

OPTIONS 的响应码必须与该请求若是 INVITE 时应选的码相同。

#### 5.5.1 规范性参考文献的规则与判定

在会话建立这一章里，规范性文献一类节次不定义新的协议行为，却决定如何正确阅读协议：规范性引用给出基础语法、认证框架与传输规则，资料性引用说明设计取舍。INVITE 的原理在于：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK。

换个角度看，INVITE 的实现要求是：初始 INVITE 携带 offer、Contact；UAC 需处理 1xx/2xx/3xx/4xx/5xx/6xx；把 re-INVITE 当「新呼叫」会重置 dialog ID，导致原有对话状态丢失。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

把规范性参考文献、致谢的约束写成代码时，就规范性参考文献、致谢而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；规范性参考文献、致谢的判定结果只由用户代理服务端核心产生一次，事务用户层不再重复补偿。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 在规范性参考文献、致谢的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合规范性参考文献、致谢核对：Session 的语义是：SIP 只负责协商与生命周期，媒体本身走独立通道。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 5.6 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**INVITE 三次握手与两种 ACK**

```text
# 诊断要点
200 OK 重传不停 -> 查 ACK 是否发出
ACK 发出仍重传 -> 查 ACK 的 Request-URI 与 branch
多个 200 OK 只 ACK 一路 -> 查分叉与 To tag
```

```mermaid
stateDiagram-v2
    [*] --> Trying: 收到 INVITE
    Trying --> Proceeding: 生成 1xx 并补 To tag
    Proceeding --> Completed: 生成 300 至 699 启动 Timer G 与 H
    Completed --> Confirmed: 收到 ACK 启动 Timer I
    Proceeding --> Accepted: 生成 2xx 启动 Timer L
    Accepted --> Terminated: Timer L 到期 或 收到业务层 ACK
    Confirmed --> Terminated: Timer I 到期
    Terminated --> [*]
```

### 5.7 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **UAS**：User Agent Server，接收请求、校验并生成响应的逻辑角色。 （中文：用户代理服务器）
- **UAC**：User Agent Client，发起请求并接收响应的逻辑角色。 （中文：用户代理客户端）
- **Dialog**：对话，由 Call-ID + 本地 tag + 远端 tag 标识的、持续一段时间的对等关系。 （中文：对话）
- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **Supported**：Supported 头字段，声明本端支持的扩展 option tag。
- **Session**：会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话）
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **Max-Forwards**：Max-Forwards 头字段，每经一跳减一，到 0 时回 483 Too Many Hops。
- **Request-URI**：请求行里的目标 URI，是请求要送达的逻辑地址。
- **OPTIONS**：OPTIONS 方法，查询对端能力。
- **Route**：Route 头字段列出请求必须经由的代理，顺序即经过顺序。 （中文：路由）
- **REGISTER**：REGISTER 方法，把 AOR 与 Contact 绑定写入位置服务。 （中文：注册）
- **Outbound**：由 UA 发起并维持到代理或注册器的连接，供后续请求复用。 （中文：客户端发起连接机制）
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **sips**：sips: URI 方案，表达请求路径上每一跳使用 TLS。 （中文：安全的 SIP URI 方案）
- **tag**：tag 是 UA 生成的随机片段，From tag 由 UAC 生成，To tag 由 UAS 生成。 （中文：标签）
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **Identity**：用于携带可验证身份断言的机制。
- **Call-ID**：Call-ID 头字段，唯一标识一次呼叫或一组相关请求的不透明字符串。 （中文：呼叫标识符）
- **CSeq**：CSeq 头字段 = 序号 + 方法名，用于排序与事务匹配。 （中文：命令序列）
- **INVITE**：INVITE 方法，用于发起会话（也可在对话内用于修改会话）。
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **loop**：环路：同一请求在代理间无变化地循环。 （中文：环路）
- **483**：483 Too Many Hops，Max-Forwards 耗尽。

### 5.8 本章小结

INVITE 是唯一需要三次握手的请求。两种 ACK 的分界在于：失败响应由事务层确认，成功响应由业务层确认；成功响应之后事务状态仍需保留，这是把事务与对话区分开的关键证据。
习题用于检验能否把结论迁移到异常分支。

**本章知识结构**

```mermaid
flowchart TD
    A["构造初始请求"] --> B["服务端处理顺序"]
    B --> C["进展响应"]
    C --> D["最终响应与 ACK"]
    D --> E["重定向与失败"]
```

**本章习题**

1. 为什么 2xx 的 ACK 必须使用新的 branch，而非 2xx 的 ACK 可以沿用原 branch？
2. 服务端在 2xx 后过早释放事务状态会导致什么现象？
3. 183 与 200 携带会话描述时，语义有何不同？

---

## 第06章 对话、会话修改与终止

**本章提要**：本章按呼叫第三阶段讲解对话的存续规则、会话参数修改、目标刷新与终止流程。

**学习目标**：掌握对话标识、路由集与序号的维护；理解会话修改请求的成功／失败判定与竞态处理；能够区分 BYE 与 CANCEL 的适用时机。

**组织方式**：第 6 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 6.1 | 对话的创建与状态 | 4 |
| 6.2 | 对话内请求 | 5 |
| 6.3 | 会话与会话描述 | 5 |
| 6.4 | 修改既有会话 | 4 |
| 6.5 | 目标刷新 | 3 |
| 6.6 | 终止与取消 | — |
| 6.7 | 形式化描述与状态图 | — |
| 6.8 | 本章术语精解 | — |
| 6.9 | 本章小结 | — |

> 对话状态、目标刷新与终止分支

```mermaid
flowchart TD
    A["无对话"] -->|收到 1xx 且带 To tag| B["早期对话"]
    B -->|收到 2xx| C["确立对话"]
    C -->|re-INVITE 或 UPDATE 修改| C
    C -->|BYE| D["已终止"]
    B -->|CANCEL 后 487| D
```

### 6.1 对话的创建与状态

对话由 Call-ID、本地 tag 与远端 tag 共同标识。创建于收到临时响应时形成早期对话，收到 2xx 后确立；1xx 与 2xx 的 To tag 必须一致，否则会被判为不同对话。
对话状态包含：本地与远端 URI、本地与远端目标、路由集、远端 CSeq 序号、本地序号、安全标记与对话用法类型。路由集来自 Record-Route，方向在请求与响应两侧相反。
订阅建立的对话用法没有媒体会话；同一对话上可承载多种用法，判断「是否在通话」不能只看对话是否存在。

| 要素 | UAC 视角 | UAS 视角 |
| --- | --- | --- |
| Call-ID | 本端生成 | 复制请求 |
| 本地 tag | From tag | To tag |
| 远端 tag | To tag | From tag |
| 路由集 | 按 Record-Route 顺序 | 按 Record-Route 逆序 |
| 远端目标 | 2xx 或可靠临时响应中的 Contact | 请求中的 Contact |

```mermaid
flowchart LR
    A["Call-ID"] --> D["dialog ID"]
    B["本地 tag"] --> D
    C["远端 tag"] --> D
    D --> E["路由集"]
    D --> F["远端目标"]
    D --> G["本地与远端序号"]
```

建立对话的唯一方式是 INVITE；ACK 不是目标刷新请求；CSeq 跳号不是错误，可能由代理挑战造成。

#### 6.1.1 创建的 Dialog的语义与实现

顺着对话、会话修改与终止往下，创建的 Dialog、请求之内 Dialog这一段要讲清楚的是：对话终止与事务清理是两个时间表，事务层可能仍需保留状态直到定时器到期。UAS 构造对话状态时，路由集必须按请求中 Record-Route 的顺序保留全部 URI 参数；UAC 构造时则必须按响应中 Record-Route 的逆序保留，即使为空也覆盖后续请求的任何已存在路由集。

顺着创建的 Dialog、请求之内 Dialog往下，修正了 2xx 后的事务保留行为，终止对话时不能提前丢弃事务状态；BYE 终止对话；此后该对话内不应再接受新请求。

把这条放到一次呼叫里看：在创建的 Dialog、请求之内 Dialog上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，对话内的请求在每个方向上必须包含严格单调递增且连续的 CSeq 序列号，但 ACK 与 CANCEL 例外，它们的号码等于被确认或被取消的那个请求；ACK 不是目标刷新请求；本规范中唯一的目标刷新请求是 re-INVITE，目标刷新只更新对话的远端目标 URI，不更新由 Record-Route 形成的路由集。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 创建的 Dialog、请求之内 Dialog这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合创建的 Dialog、请求之内 Dialog核对：Dialog 的语义是：它保存路由集、远端目标、序列号等上下文，使后续请求不必重新查位置服务。
- 修正了 2xx 后的事务保留行为，终止对话时不能提前丢弃事务状态。

---

#### 6.1.2 用户代理客户端的构造与处理

讨论用户代理客户端、用户代理服务端时，明确了 UAS 在何种情形必须回成功、何种情形回错误，避免「状态已改却回错」。re-INVITE 永不分叉，因此最多只产生一个最终响应，因为它的 Request-URI 标识的是与之建立对话的那个 UA 实例，而不是用户的 AOR。

再往下看，UAS 收到 re-INVITE 要检查是否与现有会话状态冲突；若已执行会话变更，则不应回会导致状态不一致的错误响应；详。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 500 属服务器失败，按 Retry-After 退避或切换节点。

用户代理客户端、用户代理服务端映射到代码里，发送 re-INVITE 时必须携带会话的完整描述而非增量变更，这支持各元素中的无状态会话处理，也支持故障切换与恢复能力；UA 不得在对话内、当任一方向上仍有 INVITE 事务进行中时再发起新的 INVITE 事务；但在 INVITE 事务进行中可以发起常规事务，反之亦然。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 用户代理客户端、用户代理服务端的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合用户代理客户端、用户代理服务端核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在用户代理客户端、用户代理服务端上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 6.1.3 生成请求的语义与实现

讨论生成请求、处理响应时，From/To 在对话内角色固定：本地与远端 tag 不变，不得重新生成。若 UA 收到 re-INVITE 的非 2xx 最终响应，会话参数必须保持不变，如同从未发出该 re-INVITE；若该响应是 481 或 408，或完全未收到响应，UAC 将终止对话。

真正容易出错的有两处。target refresh 会改变远端目标，失败回滚规则；对话内请求的 CSeq 序号递增、Request-URI 取远端目标、Route 按路由集构造。两处都得按同一套判定来实现。

顺着报文走一遍：收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Route 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

收到 491 后应启动随机退避定时器：若 UAC 是 Call-ID 的拥有者，取 2.1 至 4 秒之间的随机值；否则取 0 至 2 秒之间的随机值，粒度为 10 毫秒。把这些映射到代码里，还要记得UAS 在同一对话上尚未对 CSeq 较小的第一个 INVITE 发出最终响应之前收到第二个 INVITE，必须回 500 并带 0 至 10 秒随机的 Retry-After；若自己发出的 INVITE 仍在进行中，则回 491。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 生成请求、处理响应这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合生成请求、处理响应核对字段归属：Route 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在生成请求、处理响应上，收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 6.1.4 服务端行为的状态与约束

在对话、会话修改与终止中，CANCEL 必须由 UAC 在收到最终响应前发出，且与待取消请求共享 Call-ID、CSeq 数值、From tag、Request-URI 与顶层 Via 关联信息。目标刷新请求并非原子操作：即便请求最终以错误响应应答，远端目标也可能已经更新；收到错误响应时不得更新远端目标，收到不可靠临时响应时也不得刷新远端目标，这也是服务端行为、客户端行为要处理的。

这里要注意两点。CANCEL 自身是独立事务，回 200 OK；被取消的 INVITE 回 487；若 2xx 已到达，取消失败，应 ACK 后 BYE，这是诊断时最常遇到的竞态。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

容易忽略的是下面两点。对话的本地目标 URI 是 UA 放入所发请求与响应 Contact 的 URI，远端目标 URI 是从对端收到的 Contact 中的 URI；两者互为对方视角的镜像；UA 在希望刷新本地目标时必须使用目标刷新请求，而不是用响应来刷新；只有在该时刻无法发出请求时才改用可靠临时响应或 2xx 响应。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就服务端行为、客户端行为而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合服务端行为、客户端行为核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在服务端行为、客户端行为上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

### 6.2 对话内请求

对话内请求的请求 URI 为远端目标，Route 依路由集顺序构造；CSeq 序号单调递增，方法名与序号共同用于排序。
远端序号用于检测乱序与重复；收到序号回退的请求应判为失序。同一对话内存在未决的会话修改请求时，新的修改请求以 491 响应，发起方随机退避后重试，这一情形称为 glare。

```mermaid
flowchart TD
    A["对话内请求"] --> B["Request-URI 取远端目标"]
    B --> C["按路由集构造 Route"]
    C --> D["CSeq 递增 方法名一致"]
    D --> E["端到端字段保持不变"]
    E --> F["新事务 独立于原 INVITE 事务"]
```

#### 6.2.1 用户代理客户端的语义与实现

顺着对话、会话修改与终止往下，用户代理客户端、用户代理服务端这一段要讲清楚的是：若同时存在未完成事务，按事务层规则清理，不得「一刀切」清空所有状态。处理入向目标刷新请求且已正确认证时，UA 应当生成可靠临时响应或 2xx 响应；若无法生成，可用新的远端目标发一个对话内请求（例如 UPDATE），并在发出时替换远端目标 URI。

换个角度看，BYE 与 CANCEL 语义不同，诊断时先看被叫是否已经发了 2xx；BYE 由任一方在对话内发出，Request-URI 为远端目标，不带消息体。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

把用户代理客户端、用户代理服务端的约束写成代码时，re-INVITE 期间若已有任何会话状态变更被执行，UAS 应当返回 2xx 而不是用错误响应撤销；需要回退时应另发 UPDATE 把状态改回去，而不是让 UAC 无从拒绝；UAC 收到「撤销已执行变更」的错误响应时，应当生成新的 re-INVITE 或 UPDATE 以同步双方视图，且该次交换中的会话参数应尽可能接近 re-INVITE 之前的状态。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 用户代理客户端、用户代理服务端这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合用户代理客户端、用户代理服务端核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在用户代理客户端、用户代理服务端上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 6.2.2 术语的语义与实现

顺着对话、会话修改与终止往下，术语、引言这一段要讲清楚的是：Supported 的原理在于：让对端知道可以安全使用哪些扩展，但不强制。UA 在 re-INVITE 期间丢失 Contact 时，应通过新的 re-INVITE 事务恢复同步，而不是直接终止对话；UAC 对非 2xx 响应的 ACK 应忽略传输错误与超时错误。

顺着术语、引言往下，Supported 的实现要求是：未知标签应能安全忽略；出现 Require 时才需要强制检查；把 Supported 里的未知标签当成致命错误，会降低互通性。

把这条放到一次呼叫里看：Identity 的语义是：可验证的身份断言，生成方与可修改方须按逐跳／端到端分别判定；解析术语、引言的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，BYE 不得在对话之外发送；主叫方 UA 可以对 confirmed 或 early 对话发 BYE，被叫方 UA 只能在 confirmed 对话上发，且须在收到自己 2xx 的 ACK 之后；不带 tag 发送的 BYE 会被 481 拒绝，这是相对的一处变更；UAC 在把 BYE 交给客户端事务的那一刻就应认为会话已终止并停止收发媒体。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 术语、引言这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合术语、引言核对字段归属：Identity 的语义是：可验证的身份断言，生成方与可修改方须按逐跳／端到端分别判定。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 6.2.3 行为的机制与边界

在对话、会话修改与终止中，实现方须按对应挑战方与凭据字段完成认证。UAS 收到匹配已有对话的 BYE 后必须仍响应该对话上任何挂起的请求，宜对这些挂起请求生成 487 Request Terminated，这也是行为、认证服务行为要处理的。

放在对话、会话修改与终止里，UAS 的原理在于：它按「方法→头字段→内容→扩展→业务→响应」的固定顺序处理，保证错误响应码可预期；UAS 的实现要求是：生成响应时复制请求的 Via/From/To/Call-ID/CSeq，并按需补 To tag、Contact、Record-Route。这两处都不能靠对端容错来兜底。

到了实际流程中，在行为、认证服务行为上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就行为、认证服务行为而言，实现上要记住两点。re-INVITE 与 UPDATE 请求应当使用与创建该会话的初始 INVITE 相当或更强的安全机制加以保护，以免降低会话的安全级别；对话 ID 由 Call-ID、本地 tag 与远端 tag 组成；各 UA 的对话 ID 并不相同，一方 UA 的本地 tag 等于对端 UA 的远端 tag。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 读行为、认证服务行为的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合行为、认证服务行为核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 6.2.4 行为的 UA that 问题 INVITE 请求的流程与条件

在对话、会话修改与终止中，UA 须在相应报文中携带该字段并保持请求与响应一致。对话状态包含对话 ID、本地与远端序列号、本地与远端 URI、远端目标、secure 布尔标志以及作为有序 URI 列表的路由集；由临时响应创建的对话处于 early 状态，2xx 到达时转入 confirmed，这也是行为的 UA that 问题 INVITE 请求 Outside Context的既有 Dialog、行为的 UA that 接收 INVITE 请求 outside Context的既有 Dialog 要处理的。

这里要注意两点。Identity 的原理在于：把「主叫宣称的身份」升级为「可被认证服务签名的身份」；Identity 的实现要求是：与认证服务、证书校验配合；对话内身份变化需重新确认。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在行为的 UA that 问题 INVITE 请求 Outside Context的既有 Dialog、行为的 UA that 接收 INVITE 请求 outside Context的既有 Dialog上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。UAS 构造对话状态时，路由集必须按请求中 Record-Route 的顺序保留全部 URI 参数；UAC 构造时则必须按响应中 Record-Route 的逆序保留，即使为空也覆盖后续请求的任何已存在路由集；对话内的请求在每个方向上必须包含严格单调递增且连续的 CSeq 序列号，但 ACK 与 CANCEL 例外，它们的号码等于被确认或被取消的那个请求。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 看行为的 UA that 问题 INVITE 请求 Outside Context的既有 Dialog、行为的 UA that 接收 INVITE 请求 outside Context的既有 Dialog的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合行为的 UA that 问题 INVITE 请求 Outside Context的既有 Dialog、行为的 UA that 接收 INVITE 请求 outside Context的既有 Dialog核对：INVITE 的语义是：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 6.2.5 发送对话内请求的机制与边界

发送对话内请求、接收对话内请求放在对话、会话修改与终止里看，UA 须原子执行会话状态变更，而远端目标与序号按目标刷新规则独立判定。ACK 不是目标刷新请求；本规范中唯一的目标刷新请求是 re-INVITE，目标刷新只更新对话的远端目标 URI，不更新由 Record-Route 形成的路由集。

在发送对话内请求、接收对话内请求这一节，From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由；From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断。两处指向的是同一个层间约定。

一次典型的流程里，在发送对话内请求、接收对话内请求上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。re-INVITE 永不分叉，因此最多只产生一个最终响应，因为它的 Request-URI 标识的是与之建立对话的那个 UA 实例，而不是用户的 AOR；发送 re-INVITE 时必须携带会话的完整描述而非增量变更，这支持各元素中的无状态会话处理，也支持故障切换与恢复能力。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读发送对话内请求、接收对话内请求的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合发送对话内请求、接收对话内请求核对：Dialog 的语义是：它保存路由集、远端目标、序列号等上下文，使后续请求不必重新查位置服务。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 6.3 会话与会话描述

会话由会话描述定义，描述媒体类型、地址端口与编码参数。SIP 只负责搬运描述并规定其放置位置与响应语义，协商的完整规则由会话描述协议规定。
信令成功不等于媒体连通：媒体路径、地址转换与编解码不匹配都可能造成「信令全成功而无声音」，该现象不属于 SIP 事务失败。

| 交换位置 | 说明 |
| --- | --- |
| INVITE 请求 | 携带 offer |
| INVITE 的 2xx 响应 | 携带 answer |
| 2xx 对应的 ACK | 可携带 answer，且直交传输层 |
| 可靠临时响应与 PRACK | 按扩展规则完成交换 |

```mermaid
sequenceDiagram
    participant A as UAC
    participant B as UAS
    A->>B: INVITE 带 offer
    B-->>A: 2xx 带 answer
    A->>B: ACK
    Note over A,B: 媒体按会话描述建立
```

UAC 必须把收到的第一份会话描述当作 answer；实现必须同时支持「offer 在请求」与「offer 在响应」两种交换。

#### 6.3.1 发送连接身份 after Answering C的构造与处理

顺着对话、会话修改与终止往下，发送连接身份 after Answering Call、发送 Revised 连接身份期间 Call这一段要讲清楚的是：From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由。UA 不得在对话内、当任一方向上仍有 INVITE 事务进行中时再发起新的 INVITE 事务；但在 INVITE 事务进行中可以发起常规事务，反之亦然。

换个角度看，From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断；把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Allow 由应答方或服务器生成，用于质询、能力报告或重试指示。

把发送连接身份 after Answering Call、发送 Revised 连接身份期间 Call的约束写成代码时，若 UA 收到 re-INVITE 的非 2xx 最终响应，会话参数必须保持不变，如同从未发出该 re-INVITE；若该响应是 481 或 408，或完全未收到响应，UAC 将终止对话；收到 491 后应启动随机退避定时器：若 UAC 是 Call-ID 的拥有者，取 2.1 至 4 秒之间的随机值；否则取 0 至 2 秒之间的随机值，粒度为 10 毫秒。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
INVITE sip:Bob@example.com SIP/2.0
Via: SIP/2.0/TLS ua1.example.com;branch=z9hG4bKnashds8
To: Bob <sip:bob@example.com>
From: Alice <sip:alice@example.com>;tag=13adc987
Call-ID: 12345600@ua1.example.com
CSeq: 1 INVITE
Max-Forwards: 70
Date: Thu, 21 Feb 2002 13:02:03 GMT
Allow: INVITE, ACK, CANCEL, OPTIONS, BYE, UPDATE
Supported: from-change
Contact: <sip:alice@ua1.example.com>
Content-Type: application/sdp
```

- 发送连接身份 after Answering Call、发送 Revised 连接身份期间 Call的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合发送连接身份 after Answering Call、发送 Revised 连接身份期间 Call核对字段归属：Allow 由应答方或服务器生成，用于质询、能力报告或重试指示。
- 在发送连接身份 after Answering Call、发送 Revised 连接身份期间 Call上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 6.3.2 安全 considerations的状态与约束

在对话、会话修改与终止中，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。UAS 在同一对话上尚未对 CSeq 较小的第一个 INVITE 发出最终响应之前收到第二个 INVITE，必须回 500 并带 0 至 10 秒随机的 Retry-After；若自己发出的 INVITE 仍在进行中，则回 491，这也是安全 considerations、致谢要处理的。

这里要注意两点。SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在安全 considerations、致谢上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。目标刷新请求并非原子操作：即便请求最终以错误响应应答，远端目标也可能已经更新；收到错误响应时不得更新远端目标，收到不可靠临时响应时也不得刷新远端目标；对话的本地目标 URI 是 UA 放入所发请求与响应 Contact 的 URI，远端目标 URI 是从对端收到的 Contact 中的 URI；两者互为对方视角的镜像。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 就安全 considerations、致谢而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合安全 considerations、致谢核对：Identity 的语义是：把「主叫宣称的身份」升级为「可被认证服务签名的身份」。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 6.3.3 规范性参考文献的构造与处理

对话、会话修改与终止涉及的规范文档由范围与术语、规范性引用、机制定义、安全考量、注册项考量、致谢与参考文献构成，机制性规则已并入本书对应知识点。UA 在希望刷新本地目标时必须使用目标刷新请求，而不是用响应来刷新；只有在该时刻无法发出请求时才改用可靠临时响应或 2xx 响应。

再往下看，From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由；From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

规范性参考文献、资料性参考文献映射到代码里，处理入向目标刷新请求且已正确认证时，UA 应当生成可靠临时响应或 2xx 响应；若无法生成，可用新的远端目标发一个对话内请求（例如 UPDATE），并在发出时替换远端目标 URI；re-INVITE 期间若已有任何会话状态变更被执行，UAS 应当返回 2xx 而不是用错误响应撤销；需要回退时应另发 UPDATE 把状态改回去，而不是让 UAC 无从拒绝。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 规范性参考文献、资料性参考文献的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合规范性参考文献、资料性参考文献核对：Session 的语义是：SIP 只负责协商与生命周期，媒体本身走独立通道。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 6.3.4 更换会话状态期间 re-INVITE的流程与条件

更换会话状态期间 re-INVITE、re-INVITE 处理 UAS放在对话、会话修改与终止里看，UAC 的原理在于：所有请求都由某个 UAC 生成；它负责构造必备头字段、发送请求、处理响应与 3xx 重定向。UAC 收到「撤销已执行变更」的错误响应时，应当生成新的 re-INVITE 或 UPDATE 以同步双方视图，且该次交换中的会话参数应尽可能接近 re-INVITE 之前的状态。

这一节以界定概念为主。UAC 的实现要求是：必备骨架：Request-URI、To、From（带 tag）、Call-ID、CSeq、Max-Forwards、Via；换句话说，重传时重新生成 Call-ID/From tag/CSeq 是严重错误，会被当成另一通呼叫。

一次典型的流程里，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；收到 183 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

在对话、会话修改与终止的实现里，UA 在 re-INVITE 期间丢失 Contact 时，应通过新的 re-INVITE 事务恢复同步，而不是直接终止对话；UAC 对非 2xx 响应的 ACK 应忽略传输错误与超时错误；BYE 不得在对话之外发送；主叫方 UA 可以对 confirmed 或 early 对话发 BYE，被叫方 UA 只能在 confirmed 对话上发，且须在收到自己 2xx 的 ACK 之后。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 看更换会话状态期间 re-INVITE、re-INVITE 处理 UAS的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合更换会话状态期间 re-INVITE、re-INVITE 处理 UAS核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在更换会话状态期间 re-INVITE、re-INVITE 处理 UAS上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 6.3.5 用户代理服务端的机制与边界

用户代理服务端、用户代理客户端放在对话、会话修改与终止里看，UAS 宜生成对应类别的响应并携带规定伴随字段。不带 tag 发送的 BYE 会被 481 拒绝，这是相对的一处变更；UAC 在把 BYE 交给客户端事务的那一刻就应认为会话已终止并停止收发媒体。

在用户代理服务端、用户代理客户端这一节，UAS 的原理在于：它按「方法→头字段→内容→扩展→业务→响应」的固定顺序处理，保证错误响应码可预期；UAS 的实现要求是：生成响应时复制请求的 Via/From/To/Call-ID/CSeq，并按需补 To tag、Contact、Record-Route。两处指向的是同一个层间约定。

一次典型的流程里，在用户代理服务端、用户代理客户端上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。UAS 收到匹配已有对话的 BYE 后必须仍响应该对话上任何挂起的请求，宜对这些挂起请求生成 487 Request Terminated；re-INVITE 与 UPDATE 请求应当使用与创建该会话的初始 INVITE 相当或更强的安全机制加以保护，以免降低会话的安全级别。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 读用户代理服务端、用户代理客户端的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合用户代理服务端、用户代理客户端核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 6.4 修改既有会话

re-INVITE 与 UPDATE 均可在对话内修改会话参数。UAS 在处理失败时必须保证「已执行的变更」与「返回的响应」一致：若变更已在本地生效，则不得返回错误响应让对端以为修改未发生；反之，尚未生效的变更不得随成功响应被误认为已完成。
glare 情形按双方角色与请求方向处理：同向并发修改以 491 退避，UAS 侧按既定优先级判定保留哪一个请求；取消会话修改请求须与被修改事务的当前状态一致，不得在最终响应已产生后仍尝试取消。
连接身份信息可随对话内请求传递：当请求被重定向导致实际应答方与 To 头字段所宣称的身份不一致时，应答方通过反向请求回传自身身份，并由认证服务签名；会话中身份变更同样按此机制更新。

```mermaid
flowchart TD
    A["对话内 re-INVITE 或 UPDATE"] --> B["产生新事务 携带完整会话描述"]
    B --> C{"是否并发修改 glare"}
    C -->|是| D["491 或 500 带 0 至 10 秒 Retry-After"]
    C -->|否| E["2xx 完成 offer 与 answer"]
    D --> F["按 Call-ID 拥有者随机退避 2.1 至 4 秒或 0 至 2 秒"]
    F --> A
```

re-INVITE 永不分叉；目标刷新并非原子，错误响应下远端目标也可能已更新。

#### 6.4.1 示例的 用户代理服务端的语义与实现

顺着对话、会话修改与终止往下，示例的用户代理服务端、示例的用户代理客户端这一段要讲清楚的是：实现方不宜在未完成本条校验的情况下进入下一处理阶段。对话 ID 由 Call-ID、本地 tag 与远端 tag 组成；各 UA 的对话 ID 并不相同，一方 UA 的本地 tag 等于对端 UA 的远端 tag。

顺着示例的用户代理服务端、示例的用户代理客户端往下，INVITE 的原理在于：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK；INVITE 的实现要求是：初始 INVITE 携带 offer、Contact；UAC 需处理 1xx/2xx/3xx/4xx/5xx/6xx。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；收到 183 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

实现上，对话状态包含对话 ID、本地与远端序列号、本地与远端 URI、远端目标、secure 布尔标志以及作为有序 URI 列表的路由集；由临时响应创建的对话处于 early 状态，2xx 到达时转入 confirmed；UAS 构造对话状态时，路由集必须按请求中 Record-Route 的顺序保留全部 URI 参数；UAC 构造时则必须按响应中 Record-Route 的逆序保留，即使为空也覆盖后续请求的任何已存在路由集。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 示例的用户代理服务端、示例的用户代理客户端这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合示例的用户代理服务端、示例的用户代理客户端核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在示例的用户代理服务端、示例的用户代理客户端上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 6.4.2 澄清取消 Re-INVITEs的规则与判定

讨论澄清取消 Re-INVITEs、刷新对话目标时，UAS 宜按定时器释放状态并停止后续重传。对话内的请求在每个方向上必须包含严格单调递增且连续的 CSeq 序列号，但 ACK 与 CANCEL 例外，它们的号码等于被确认或被取消的那个请求。

真正容易出错的有两处。Session 的原理在于：SIP 只负责协商与生命周期，媒体本身走独立通道；Session 的实现要求是：offer/answer 放在 INVITE/2xx（或相应扩展）消息体里；本书不展开 SDP 完整规范。两处都得按同一套判定来实现。

顺着报文走一遍：收到 487 表示原请求已被取消，属正常收尾；解析澄清取消 Re-INVITEs、刷新对话目标的报文时须先展开续折行，避免引号内逗号被误拆。

ACK 不是目标刷新请求；本规范中唯一的目标刷新请求是 re-INVITE，目标刷新只更新对话的远端目标 URI，不更新由 Record-Route 形成的路由集。把这些映射到代码里，还要记得re-INVITE 永不分叉，因此最多只产生一个最终响应，因为它的 Request-URI 标识的是与之建立对话的那个 UA 实例，而不是用户的 AOR。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 在澄清取消 Re-INVITEs、刷新对话目标的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合澄清取消 Re-INVITEs、刷新对话目标核对：收到 487 表示原请求已被取消，属正常收尾。
- 在澄清取消 Re-INVITEs、刷新对话目标上，收到 487 表示原请求已被取消，属正常收尾。

---

#### 6.4.3 目标刷新请求的语义与实现

顺着对话、会话修改与终止往下，目标刷新请求、UA Updating 对话 Local Target 请求这一段要讲清楚的是：UA 不宜在未完成本条校验的情况下进入下一处理阶段。发送 re-INVITE 时必须携带会话的完整描述而非增量变更，这支持各元素中的无状态会话处理，也支持故障切换与恢复能力。

换个角度看，Contact 的原理在于：注册时它建立绑定；会话建立时它成为对话远端目标，供对端绕过代理发后续请求；Contact 的实现要求是：可带 expires、q、+sip.instance、reg-id、ob 等参数；2xx 里的 Contact 决定 ACK/BYE 的 Request-URI。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在目标刷新请求、UA Updating 对话 Local Target 请求上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把目标刷新请求、UA Updating 对话 Local Target 请求的约束写成代码时，UA 不得在对话内、当任一方向上仍有 INVITE 事务进行中时再发起新的 INVITE 事务；但在 INVITE 事务进行中可以发起常规事务，反之亦然；若 UA 收到 re-INVITE 的非 2xx 最终响应，会话参数必须保持不变，如同从未发出该 re-INVITE；若该响应是 481 或 408，或完全未收到响应，UAC 将终止对话。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 目标刷新请求、UA Updating 对话 Local Target 请求这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合目标刷新请求、UA Updating 对话 Local Target 请求核对：Dialog 的语义是：它保存路由集、远端目标、序列号等上下文，使后续请求不必重新查位置服务。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 6.4.4 UA Updating 对话 Local Tar的构造与处理

讨论UA Updating 对话 Local Target 响应、请求 Updating 对话 Remote Target时，UA 宜生成对应类别的响应并携带规定伴随字段。收到 491 后应启动随机退避定时器：若 UAC 是 Call-ID 的拥有者，取 2.1 至 4 秒之间的随机值；否则取 0 至 2 秒之间的随机值，粒度为 10 毫秒。

真正容易出错的有两处。INVITE 的原理在于：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK；INVITE 的实现要求是：初始 INVITE 携带 offer、Contact；UAC 需处理 1xx/2xx/3xx/4xx/5xx/6xx。两处都得按同一套判定来实现。

顺着报文走一遍：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

UAS 在同一对话上尚未对 CSeq 较小的第一个 INVITE 发出最终响应之前收到第二个 INVITE，必须回 500 并带 0 至 10 秒随机的 Retry-After；若自己发出的 INVITE 仍在进行中，则回 491。把这些映射到代码里，还要记得目标刷新请求并非原子操作：即便请求最终以错误响应应答，远端目标也可能已经更新；收到错误响应时不得更新远端目标，收到不可靠临时响应时也不得刷新远端目标。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- UA Updating 对话 Local Target 响应、请求 Updating 对话 Remote Target的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合UA Updating 对话 Local Target 响应、请求 Updating 对话 Remote Target核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在UA Updating 对话 Local Target 响应、请求 Updating 对话 Remote Target上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

### 6.5 目标刷新

目标刷新请求（re-INVITE、UPDATE、REFER 等）可在请求或响应中更新对话的本地目标或远端目标。目标刷新并不具备原子性：即便请求最终以错误响应应答，远端目标也可能已经更新；收到错误响应时不得更新远端目标，收到不可靠临时响应时也不得刷新远端目标。
本地目标在请求的 Contact 中更新，远端目标在响应的 Contact 中更新；两侧的路由集与目标刷新存在竞态，须按事务完成顺序判定最终值。早期对话中的目标刷新另有约束。
用户代理丢失自身 Contact（地址变化或连接失效）时，须按角色分别处理：作为 UAS 时通过新请求告知对端，作为 UAC 时重新注册并刷新目标；否则对端将沿失效目标发送后续请求，产生 481 或不可达。

| 触发 | 是否刷新远端目标 |
| --- | --- |
| 2xx 中的 Contact | 是 |
| 可靠临时响应中的 Contact | 是 |
| 不可靠临时响应中的 Contact | 否 |
| ACK 中的 Contact | 否，ACK 不是目标刷新请求 |

```mermaid
flowchart TD
    A["收到 Contact"] --> B{"载体是否可靠"}
    B -->|2xx| C["刷新远端目标"]
    B -->|可靠临时响应| C
    B -->|不可靠临时响应| D["不刷新"]
    B -->|ACK| D
```

re-INVITE 中任何一项变更已执行时，UAS 应回 2xx，避免双方状态视图不一致。

#### 6.5.1 re-INVITE 事务路由的构造与处理

讨论re-INVITE 事务路由、安全考量时，实现方宜按形式化语法构造相应字段并补齐本层参数。对话的本地目标 URI 是 UA 放入所发请求与响应 Contact 的 URI，远端目标 URI 是从对端收到的 Contact 中的 URI；两者互为对方视角的镜像。

再往下看，handling 的原理在于：告诉接收方「看不懂这个体时能不能安全忽略」；handling 的实现要求是：required 且不支持时应按规范报告；optional 可跳过该部分继续处理其它部分。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：在re-INVITE 事务路由、安全考量上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

re-INVITE 事务路由、安全考量映射到代码里，UA 在希望刷新本地目标时必须使用目标刷新请求，而不是用响应来刷新；只有在该时刻无法发出请求时才改用可靠临时响应或 2xx 响应；处理入向目标刷新请求且已正确认证时，UA 应当生成可靠临时响应或 2xx 响应；若无法生成，可用新的远端目标发一个对话内请求（例如 UPDATE），并在发出时替换远端目标 URI。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- re-INVITE 事务路由、安全考量的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合re-INVITE 事务路由、安全考量核对：INVITE 的语义是：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 6.5.2 Problems UA Losing Their的语义与实现

顺着对话、会话修改与终止往下，Problems UA Losing Their Contact、UAS Losing Its Contact: 用户代理客户端这一段要讲清楚的是：UAC 宜按定时器释放状态并停止后续重传。re-INVITE 期间若已有任何会话状态变更被执行，UAS 应当返回 2xx 而不是用错误响应撤销；需要回退时应另发 UPDATE 把状态改回去，而不是让 UAC 无从拒绝。

顺着Problems UA Losing Their Contact、UAS Losing Its Contact: 用户代理客户端往下，UAC 的原理在于：所有请求都由某个 UAC 生成；它负责构造必备头字段、发送请求、处理响应与 3xx 重定向；UAC 的实现要求是：必备骨架：Request-URI、To、From（带 tag）、Call-ID、CSeq、Max-Forwards、Via。

把这条放到一次呼叫里看：收到 503 属服务器失败，按 Retry-After 退避或切换节点；Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

实现上，UAC 收到「撤销已执行变更」的错误响应时，应当生成新的 re-INVITE 或 UPDATE 以同步双方视图，且该次交换中的会话参数应尽可能接近 re-INVITE 之前的状态；UA 在 re-INVITE 期间丢失 Contact 时，应通过新的 re-INVITE 事务恢复同步，而不是直接终止对话；UAC 对非 2xx 响应的 ACK 应忽略传输错误与超时错误。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- Problems UA Losing Their Contact、UAS Losing Its Contact: 用户代理客户端这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Problems UA Losing Their Contact、UAS Losing Its Contact: 用户代理客户端核对字段归属：Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Problems UA Losing Their Contact、UAS Losing Its Contact: 用户代理客户端上，收到 503 属服务器失败，按 Retry-After 退避或切换节点。

---

#### 6.5.3 规范性参考文献的状态与约束

在对话、会话修改与终止这一章里，规范性文献一类节次不定义新的协议行为，却决定如何正确阅读协议：规范性引用给出基础语法、认证框架与传输规则，资料性引用说明设计取舍。BYE 不得在对话之外发送；主叫方 UA 可以对 confirmed 或 early 对话发 BYE，被叫方 UA 只能在 confirmed 对话上发，且须在收到自己 2xx 的 ACK 之后。

这一节以界定概念为主。To 的原理在于：To tag 是区分分叉分支与建立对话的关键；换句话说，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。

一次典型的流程里，读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

在对话、会话修改与终止的实现里，不带 tag 发送的 BYE 会被 481 拒绝，这是相对的一处变更；UAC 在把 BYE 交给客户端事务的那一刻就应认为会话已终止并停止收发媒体；UAS 收到匹配已有对话的 BYE 后必须仍响应该对话上任何挂起的请求，宜对这些挂起请求生成 487 Request Terminated。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 就规范性参考文献、资料性参考文献而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合规范性参考文献、资料性参考文献核对：Session 的语义是：SIP 只负责协商与生命周期，媒体本身走独立通道。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 6.6 终止与取消

BYE 终止已确立的对话与会话，按对话内请求构造，对端以 200 确认；BYE 不产生新对话，也不影响同一对话上其它尚存用法的清理顺序。
CANCEL 取消尚未产生最终响应的请求事务，对已产生 2xx 的请求无效。取消请求与被取消请求共享 branch 与 CSeq 序号（方法名改为 CANCEL），由逐跳代理逐段生成；被取消事务以 487 收尾，同时原 CANCEL 事务以 200 响应。
判定树：请求尚无最终响应且希望放弃等待，用 CANCEL；对话已确立且希望结束通话，用 BYE。代理在分叉时向各未决分支分别发出 CANCEL，已返回 2xx 的分支不取消，由主叫以 BYE 结束。

| 对比项 | CANCEL | BYE |
| --- | --- | --- |
| 适用阶段 | 尚未产生最终响应的 INVITE | 已确立的对话 |
| 构造 | 逐跳请求，复用被取消请求的 branch | 对话内请求，CSeq 递增 |
| 响应 | 481 未找到事务；原请求为 INVITE 时回 487 | 200 OK，不发 ACK |
| 效果 | 结束该事务，不终止对话 | 结束对话与会话 |

```mermaid
sequenceDiagram
    participant A as UAC
    participant P as 代理
    participant B as UAS
    A->>P: INVITE
    P->>B: INVITE
    A->>P: CANCEL 复用原 branch
    P-->>A: 200 OK 对 CANCEL
    P->>B: CANCEL
    B-->>P: 487 Request Terminated
    P-->>A: 487
    A->>P: ACK
```

### 6.7 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**CANCEL 竞态全景：什么时候取消会失败**

```text
UAC Proxy UAS
|--- INVITE ---->|--- INVITE ---->|
|<-- 180 --------|<-- 180 --------|
|--- CANCEL ---->|--- CANCEL ---->|
|<-- 200(C)------|<-- 200(C)------|
|<-- 487 --------|<-- 487 --------|
|--- ACK ------->|--- ACK ------->|
```

**对话内请求与目标刷新： 补上了什么**

```text
[对话建立] remote-target = Contact from 200 OK
[re-INVITE] 新 Contact 出现在 2xx/ACK -> remote-target 更新
[re-INVITE 失败] 旧 remote-target 保持不变
[BYE] 始终发往当前 remote-target
```

**glare 与 491：为什么要随机退避**

```text
A: re-INVITE ──────────────> B
B: re-INVITE ──────────> A
A: 491 (B 的请求挂起) ; B: 491
A: 退避 t1 后重试 -> 成功
B: 退避 t2 后重试 -> 491/成功（取决于 t1/t2 抖动）
```

**BYE 与 CANCEL的选择树**

```text
if received_2xx:
send_ack; send_bye
else:
send_cancel # 等待 487（或竞态下的 2xx）
```

```mermaid
flowchart TD
    A["对话内请求"] --> B{"是否为目标刷新请求"}
    B -->|是| C["按远端目标与路由集构造 Request-URI"]
    B -->|否| D["沿用现有远端目标"]
    C --> E["CSeq 递增 方法名一致"]
    D --> E
    E --> F{"是否并发修改"}
    F -->|是| G["491 或 500 带 Retry-After 随机退避"]
    F -->|否| H["2xx 完成交换"]
```

### 6.8 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **CANCEL**：CANCEL 方法，取消一个尚未产生最终响应的请求事务。
- **INVITE**：INVITE 方法，用于发起会话（也可在对话内用于修改会话）。
- **Stateful Proxy**：有状态代理，为每个请求/分支保存事务状态。
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **UAS**：User Agent Server，接收请求、校验并生成响应的逻辑角色。 （中文：用户代理服务器）
- **Transaction**：事务，一个请求加所有响应（及相应 ACK）的可靠交付单元，跳-by-跳存在。 （中文：事务）
- **provisional response**：1xx 临时响应，表示请求已被接收/正在处理，但不是最终结果。 （中文：临时响应）
- **Route**：Route 头字段列出请求必须经由的代理，顺序即经过顺序。 （中文：路由）
- **Stateless Proxy**：无状态代理，转发后不保留事务状态。
- **Dialog**：对话，由 Call-ID + 本地 tag + 远端 tag 标识的、持续一段时间的对等关系。 （中文：对话）
- **tag**：tag 是 UA 生成的随机片段，From tag 由 UAC 生成，To tag 由 UAS 生成。 （中文：标签）
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **Call-ID**：Call-ID 头字段，唯一标识一次呼叫或一组相关请求的不透明字符串。 （中文：呼叫标识符）
- **UA**：User Agent，SIP 端点，既能发起请求也能接收请求。 （中文：用户代理）
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **Contact**：Contact 头字段给出 UA 直接可达的 URI。 （中文：联系地址）
- **sips**：sips: URI 方案，表达请求路径上每一跳使用 TLS。 （中文：安全的 SIP URI 方案）
- **target refresh**：目标刷新：会改变对话远端目标（Contact）或路由集的请求，如对话内 INVITE/UPDATE。
- **Record-Route**：Record-Route 由希望留在后续请求路径上的代理插入，最终成为对话的路由集。 （中文：路由记录）
- **UAC**：User Agent Client，发起请求并接收响应的逻辑角色。 （中文：用户代理客户端）
- **Request-URI**：请求行里的目标 URI，是请求要送达的逻辑地址。
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **CSeq**：CSeq 头字段 = 序号 + 方法名，用于排序与事务匹配。 （中文：命令序列）

### 6.9 本章小结

对话保存端到端关系，会话保存媒体描述。修改类请求的难点集中在原子性与竞态：变更是否生效、目标何时刷新、并发请求谁退避，三者必须按事务完成顺序判定。
对话、会话修改与终止宜按规则、流程与报文三层推进：先弄清规则怎么运转、注意点在哪，再看触发条件与状态释放时机，最后用报文核对字段归属。

**本章知识结构**

```mermaid
flowchart TD
    A["对话创建"] --> B["对话内请求"]
    B --> C["会话描述"]
    C --> D["修改既有会话"]
    D --> E["目标刷新"]
    E --> F["终止与取消"]
```

**本章习题**

1. 为什么 1xx 与 2xx 的 To tag 必须一致？若不一致会产生几个对话？
2. re-INVITE 已生效却返回错误响应，会造成怎样的状态不一致？
3. 分叉场景中某分支已返回 2xx、另一分支仍在振铃，主叫应如何分别处理？

---

## 第07章 代理与路由

**本章提要**：本章按网络侧同类讲解代理类型、转发流程、路由推演、分叉与放大防护。

**学习目标**：能够按五步法推演有状态代理的转发过程；掌握松散路由与严格路由的差异；理解环路、螺旋、分叉放大与流量限制的关系。

**组织方式**：第 7 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 7.1 | 代理类型 | 3 |
| 7.2 | 有状态代理五步法 | 3 |
| 7.3 | 路由推演 | 4 |
| 7.4 | 分叉与响应聚合 | 3 |
| 7.5 | 环路、螺旋与放大防护 | 1 |
| 7.6 | 传输错误与无状态代理限制 | 1 |
| 7.7 | 形式化描述与状态图 | — |
| 7.8 | 本章术语精解 | — |
| 7.9 | 本章小结 | — |

> 宽松路由、分叉聚合与放大防护

```mermaid
flowchart LR
    A["主叫 UA"] --> P1["主叫域代理"]
    P1 --> P2["被叫域代理"]
    P2 --> B["被叫 UA"]
    A -.->|媒体直连| B
    P1 -.->|响应沿 Via 栈返回| A
    P2 -.->|Record-Route 留在后续请求路径| P1
```

### 7.1 代理类型

有状态代理为每个入向请求创建服务端事务、为每个出向分支创建客户端事务，因而可吸收重传、聚合响应、发起取消。无状态代理只做校验与转发，不具备上述能力。
重定向服务器不转发请求，以 3xx 把目标交回主叫；代理服务器则代为继续转发。二者在计费、路由控制与故障定位上职责不同。

| 类型 | 是否保存事务状态 | 是否改写请求 | 典型用途 |
| --- | --- | --- | --- |
| 无状态代理 | 否 | 仅转发必需字段 | 高速转发 |
| 有状态代理 | 是，同时维护服务端与客户端事务 | 可插入 Via 与 Record-Route | 分叉、鉴权与业务策略 |
| 透明代理 | 按配置而定 | 不改变语义 | 观察与计费 |
| 改写代理 | 按配置而定 | 改写 Request-URI 等 | 重定向类业务 |

```mermaid
flowchart TD
    A["代理"] --> B{"是否保存事务状态"}
    B -->|否| C["无状态代理 仅转发"]
    B -->|是| D["有状态代理"]
    D --> E["可改写请求"]
    D --> F["可分叉与聚合"]
```

B2BUA 维护对话状态，且必须参与其所建立对话上的全部请求；SIP 元素是逻辑元素而非物理元素。

#### 7.1.1 示例的构造与处理

讨论示例、小结的代理路由处理时，选择有状态/无状态是部署决策，不改变消息语法。代理收到没有 Max-Breadth 的请求必须添加一个，取值宜为 60；不得让某响应上下文的 Outgoing Max-Breadth 超过 Incoming Max-Breadth，额度不足时必须回 440。

真正容易出错的有两处。CANCEL 到达代理时，对仍无最终响应的分支转发 CANCEL，对已完成的分支不再转发；代理自己回 200 OK 给 CANCEL 的上游，与被取消 INVITE 的 487 是两条线。两处都得按同一套判定来实现。

顺着报文走一遍：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

已收到最终响应的分支所占的 Max-Breadth 额度应当被回收复用；收到 INVITE 的 2xx 时须避免对同一分支重复扣减。把这些映射到代码里，还要记得无状态代理必须从目标集合中选取且只选取一个目标，且该选择只依赖消息中的字段与与时间无关的配置，使重传每次都被转发到同一目的并带完全相同的 branch。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 示例、小结的代理路由处理的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合示例、小结的代理路由处理核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在示例、小结的代理路由处理上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 7.1.2 路由信息预处理的构造与处理

顺着代理与路由往下，路由信息预处理、请求校验这一段要讲清楚的是：路由集顺序、Record-Route 方向、Route 剥离三者要一起理解。无状态代理不得生成 100 Trying；响应到达时若顶端 Via 的 sent-by 不匹配本代理，必须静默丢弃该消息。

顺着路由信息预处理、请求校验往下，请求校验包括语法、Max-Forwards、Route、Proxy-Require、环路检测、合并请求；强化了环路检测要求并修正算法，本节必须与之叠加阅读。

把这条放到一次呼叫里看：收到 416 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 483 表示跳数耗尽。

实现上，代理对每个新请求可以运行在有状态或无状态模式；任何被转发到一个以上位置的请求必须以有状态方式处理，因为有状态代理才能分叉并维护响应上下文；请求验证包含六项：合理的语法、URI 方案、Max-Forwards、可选的环路检测、Proxy-Require 与 Proxy-Authorization；任一失败，元素必须表现得像 UAS 并以错误码应答。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 路由信息预处理、请求校验的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合路由信息预处理、请求校验核对：收到 416 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在路由信息预处理、请求校验上，收到 416 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 7.1.3 处理定时器 C的流程与条件

处理定时器 C、响应处理放在代理与路由里看，分叉下多个 2xx 都会转发给 UAC，由 UAC 决定保留哪个对话。元素不得因请求含有它不了解的方法或头部字段而拒绝代理，也不得把合并请求当作错误；请求中其他成分无论是否良构都应被忽略并在转发时保持原样。

在处理定时器 C、响应处理这一节，转发时加 Via、减 Max-Forwards、按需插 Record-Route、按策略改写头字段；分叉扇出必须受控： 的 Max-Breadth 与环路检测是硬性补充。两处指向的是同一个层间约定。

一次典型的流程里，收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Timer C 的取值决定状态保留到何时（代理侧分叉等待，必须大于 3 分钟）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

映射到解析器或状态机上，有两点要记住。Max-Forwards 值为 0 时元素不得转发请求；若该请求是 OPTIONS，元素可以充当最终接收者，否则必须返回 483 Too Many Hops；请求不含该字段时检查通过；确定目标集合时，目标只能入集一次；这既减少不必要的网络流量，也在纳入重定向响应中的 contact 时防止无限递归。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 看处理定时器 C、响应处理的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合处理定时器 C、响应处理核对：收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在处理定时器 C、响应处理上，收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

### 7.2 有状态代理五步法

第一步校验：检查请求 URI、Max-Forwards、Via、Require、路由合法性与循环痕迹；不合规即生成相应错误响应。
第二步路由预处理：判断 Route 顶部是否指向自身并移除，检查松散路由标记，确定请求目标。
第三步确定目标：查询位置服务或按路由规则得到一个或多个目标，每个目标对应一个分支。
第四步转发：为每个分支复制请求、追加自身 Via、递减 Max-Forwards、按分支生成 branch 并发送。
第五步响应处理：把各分支响应按规则聚合后向上游返回；1xx 可即时转发，最终响应须选定唯一结果；代理等待定时器到期后向仍未决分支发起取消。

| 步骤 | 动作 | 关键判据 |
| --- | --- | --- |
| 一 | 校验请求 | Max-Forwards 与语法，检测到环路回 482 |
| 二 | 查询位置服务 | 得到零个或多个目标 URI |
| 三 | 确定路由并转发 | 宽松路由，插入 Via 与 Record-Route |
| 四 | 聚合响应 | 2xx 与 6xx 可终止搜索，Timer C 大于三分钟 |
| 五 | 清理状态 | 事务按定时器释放 |

```mermaid
flowchart LR
    A["校验请求"] --> B["查询位置服务"]
    B --> C["确定路由并转发"]
    C --> D["聚合响应"]
    D --> E["清理状态"]
```

#### 7.2.1 Traversing Strict-Routin的流程与条件

在代理与路由中，混合组网时要按每个 Route 的 lr 参数逐跳判断，不能全局一种模式。若 Request-URI 提供的信息不足以确定目标集合，应当返回 485 Ambiguous 并在 Contact 中列出可能的无歧义地址；但必须能够配置服务器改回 404 或抑制该列表以保护隐私，这也是 Traversing Strict-Routing 代理、Basic SIP Trapezoid 要处理的。

这里要注意两点。基本 SIP 梯形示例：两个 UA、两个代理，请求经代理、响应沿 Via 返回、媒体直连；梯形图说明「信令路径」与「媒体路径」可以不同，这是 SIP 的重要设计取舍。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

容易忽略的是下面两点。若 Request-URI 指示本代理上一个不存在的资源，代理必须返回 404；若所有步骤执行完目标集合仍为空，代理必须返回错误响应且应当是 480；代理转发请求的十一步里，副本必须保留入请求的全部头部字段与顺序，不得重排同名字段的值，也不得添加、修改或删除消息体。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
INVITE sip:callee@u2.domain.com SIP/2.0
Contact: sip:caller@u1.example.com
Record-Route: <sip:p4.domain.com;lr>
Record-Route: <sip:p3.middle.com>
Record-Route: <sip:p2.example.com;lr>
Record-Route: <sip:p1.example.com;lr>
```

- 看Traversing Strict-Routing 代理、Basic SIP Trapezoid的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Traversing Strict-Routing 代理、Basic SIP Trapezoid核对字段归属：Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Traversing Strict-Routing 代理、Basic SIP Trapezoid上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 7.2.2 Vulnerability: Leveragin的流程与条件

Vulnerability: Leveraging 分叉 Flood 网络、约定与定义放在代理与路由里看，这是「同一代理多地址/多接口」部署里的高频问题。代理必须对 Max-Forwards 减一；若副本不含该字段则必须添加一个，值应当为 70，因为一些现存 UA 不会在请求中提供它。

规范在这一条上用的是强制级措辞。代理在双向转发时可能改写自己插入的 Record-Route URI（例如区分面向 UAC/UAS 的接口）；换句话说，改写必须保持对话双方能正确还原路由集，否则后续请求会绕错路。

一次典型的流程里，收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Timer C 的取值决定状态保留到何时（代理侧分叉等待，必须大于 3 分钟）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

在代理与路由的实现里，代理写入 Record-Route 的 URI 必须是 SIP 或 SIPS URI 且必须含 lr 参数；位于安全边界的代理必须在整个对话期间留在该边界上；代理必须在副本所有既有 Via 之前插入自己的 Via 值，其 branch 对该分支全局唯一并含魔术字；同一请求螺形或环路穿过某代理时，其 branch 参数会不同。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 看Vulnerability: Leveraging 分叉 Flood 网络、约定与定义的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Vulnerability: Leveraging 分叉 Flood 网络、约定与定义核对字段归属：Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Vulnerability: Leveraging 分叉 Flood 网络、约定与定义上，收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 7.2.3 更新节 16.6的语义与实现

讨论更新节 16.6、更新节 16.3时，代理须按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。CANCEL 与针对非 2xx 响应的 ACK 必须与其所取消或确认的对应请求具有相同的 branch 值，因此请求方法不得被包含在 branch 参数的计算中。

真正容易出错的有两处。loop detection 的原理在于：强化其强制程度并修正早期基础规则的算法，是防放大攻击的协议层补丁；loop detection 的实现要求是：要能区分环路与螺旋；分叉场景下每个分支独立判断。两处都得按同一套判定来实现。

顺着报文走一遍：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；收到 482 表示检测到环路。

希望做环路检测的代理应把 branch 构造成两段：第一段满足全局唯一，第二段至少取决于收到的 Request-URI 与处理时用到的任何 Route 值，并纳入位置服务逻辑用到的全部字段。把这些映射到代码里，还要记得代理对每个客户端事务必须设置 Timer C 且必须大于三分钟；对 INVITE 事务，每收到一个 101 至 199 的临时响应都必须重置该定时器，重置值仍须大于三分钟。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 更新节 16.6、更新节 16.3这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合更新节 16.6、更新节 16.3核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在更新节 16.6、更新节 16.3上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

### 7.3 路由推演

Via 管响应返回，Route 管本次请求必须经由的代理，Record-Route 管后续请求仍须经由的代理。响应中的 Record-Route 顺序须反转后写入对话路由集。
松散路由（lr 参数）下，代理只把请求发往 Route 顶部所指的下一跳，不改写请求 URI；严格路由下，代理把请求 URI 替换为目标并把原请求 URI 压入 Route 末尾。混合路径中逐跳按各自标记处理，误改请求 URI 会破坏目标寻址。
代理转发时只能修改被允许修改的头字段：Via、Max-Forwards、Route、Record-Route 与逐跳认证类字段；把逐跳字段当作端到端字段缓存，或把端到端字段按跳改写，都会破坏路由与身份语义。

| 头字段 | 写入方 | 作用方向 | 语义 |
| --- | --- | --- | --- |
| Via | 每一跳 | 响应返回 | 记录路径并承载 branch |
| Route | UAC 或上游代理 | 请求前进 | 请求必须经由的代理列表 |
| Record-Route | 希望留在路径上的代理 | 后续请求 | 形成对话的路由集 |
| Contact | UA | 后续请求目标 | 给出直接可达地址 |

```mermaid
flowchart TD
    A["请求"] --> B["按 Route 取下一跳"]
    B --> C["插入 Via 与 Record-Route"]
    C --> D["Max-Forwards 递减"]
    D --> E["响应沿 Via 栈反向返回"]
```

本规范不再使用严格路由，采用宽松路由；loop 是错误而 spiral 合法。

#### 7.3.1 Max-Breadth的语义与实现

讨论Max-Breadth、Max-Breadth 头字段时，实现方须原子执行会话状态变更，而远端目标与序号按目标刷新规则独立判定。有状态代理不得立即转发 6xx，而应当取消所有挂起的客户端事务且不得新建分支；这避免 UAC 先收 6xx 再收 2xx，是相对早期规范的变更。

真正容易出错的有两处。Location Service 的原理在于：它是移动性与多设备可达的支点：代理按 AOR 查到零到多个 Contact；Location Service 的实现要求是：绑定以 AOR+Contact 为键，带有效期；查询结果是分叉的输入。两处都得按同一套判定来实现。

顺着报文走一遍：在Max-Breadth、Max-Breadth 头字段上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

选择最佳最终响应时，若上下文中存在 6xx 必须从 6xx 中选；否则从最低响应类中选，4xx 中应优先选择 401、407、415、420 与 484 这类能影响重试的响应。把这些映射到代码里，还要记得收到 503 的代理不应把它向上转发，除非能判定随后代理的任何请求也都会产生 503；若唯一响应是 503，代理应当生成 500 并向上转发。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- Max-Breadth、Max-Breadth 头字段这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Max-Breadth、Max-Breadth 头字段核对：Max-Breadth 的语义是：把「少量请求被分叉放大成海量代理间流量」的攻击面收窄。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 7.3.2 概述的机制与边界

概述、示例放在代理与路由里看，From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由。若选中的响应是 401 或 407，代理必须把上下文中其他 401/407 响应里的 WWW-Authenticate 与 Proxy-Authenticate 值不加修改地全部聚合进该响应。

在概述、示例这一节，From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断；把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。两处指向的是同一个层间约定。

一次典型的流程里，收到 440 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Max-Forwards 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

映射到解析器或状态机上，有两点要记住。若请求不含 To tag，代理不得在 1xx 或 2xx 响应的 To 中插入或修改 tag；对包含 To tag 的请求，代理不得修改任何被转发响应中的 To tag；请求不含 To tag 时，代理也不得自行发出不为 100 的临时响应，因为它无法在 1xx 中插入 tag。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读概述、示例的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合概述、示例核对字段归属：Max-Forwards 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在概述、示例上，收到 440 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 7.3.3 代理行为的语义与实现

讨论代理行为、Implementer Notes时，代理须按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。转发最终响应时，代理必须为所有处于 proceeding 状态、已收到临时响应但尚未收到最终响应的挂起客户端事务生成 CANCEL。

真正容易出错的有两处。SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载；SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通。两处都得按同一套判定来实现。

顺着报文走一遍：收到 440 属请求失败，修正本请求后重试，不得沿用原报文直接重发；解析代理行为、Implementer Notes的报文时须先展开续折行，避免引号内逗号被误拆。

代理经 TLS 收到请求却经非 TLS 发出时，必须把响应中的 Record-Route URI 重写为 SIPS URI；反向则必须重写为 SIP URI。把这些映射到代码里，还要记得分叉到多于一个位置时，代理必须确保该请求没有在本代理处形成环路；检测到环路必须回 482，而 branch 第二段取值不同则说明是合法的 spiral。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 代理行为、Implementer Notes这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合代理行为、Implementer Notes核对：收到 440 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在代理行为、Implementer Notes上，收到 440 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 7.3.4 用户代理客户端的状态与约束

用户代理客户端、用户代理服务端放在代理与路由里看，UAC 的原理在于：所有请求都由某个 UAC 生成；它负责构造必备头字段、发送请求、处理响应与 3xx 重定向。Max-Breadth 限制分叉请求引起的并发分支总数，与限制深度的 Max-Forwards 相互独立；Max-Breadth 等于 1 意味着只能串行分叉，而不是禁止分叉。

在用户代理客户端、用户代理服务端这一节，UAC 的实现要求是：必备骨架：Request-URI、To、From（带 tag）、Call-ID、CSeq、Max-Forwards、Via；重传时重新生成 Call-ID/From tag/CSeq 是严重错误，会被当成另一通呼叫。两处指向的是同一个层间约定。

一次典型的流程里，在用户代理客户端、用户代理服务端上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。代理收到没有 Max-Breadth 的请求必须添加一个，取值宜为 60；不得让某响应上下文的 Outgoing Max-Breadth 超过 Incoming Max-Breadth，额度不足时必须回 440；已收到最终响应的分支所占的 Max-Breadth 额度应当被回收复用；收到 INVITE 的 2xx 时须避免对同一分支重复扣减。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 就用户代理客户端、用户代理服务端而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合用户代理客户端、用户代理服务端核对：Max-Breadth 的语义是：把「少量请求被分叉放大成海量代理间流量」的攻击面收窄。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 7.4 分叉与响应聚合

并行分叉同时向多个目标发送，串行分叉按前一组失败结果依次尝试。每个分支有独立 branch 与独立客户端事务；代理须记录分支集合以匹配响应。
聚合规则：任一支收到 2xx 即可向上游返回并确立对话，其余分支由代理取消；6xx 为全局失败，代理应停止分叉并向上游返回；其余最终响应在全部分支结束后按优先级选择最合适者。
分叉等待由代理侧定时器控制，其值须显著大于事务层超时；定时器到期前向未决分支发送 CANCEL，避免上游已超时而下游仍在占用资源。

```mermaid
flowchart TD
    A["INVITE 到达代理"] --> B["并行分叉到目标一"]
    A --> C["并行分叉到目标二"]
    A --> D["并行分叉到目标三"]
    B --> E["聚合响应"]
    C --> E
    D --> E
    E --> F{"收到 2xx 或 6xx"}
    F -->|是| G["终止其余分支的搜索"]
    F -->|否| H["继续等待或回送最佳响应"]
```

Max-Breadth 缺省 60，额度不足回 440；串行分叉可回收额度；顺序搜索中 2xx 与 6xx 总会终止。

#### 7.4.1 Treatment的 CANCEL的流程与条件

Treatment的 CANCEL、Parallel 与 Sequential 分叉放在代理与路由里看，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。无状态代理必须从目标集合中选取且只选取一个目标，且该选择只依赖消息中的字段与与时间无关的配置，使重传每次都被转发到同一目的并带完全相同的 branch。

这一节以界定概念为主。SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；换句话说，典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。

一次典型的流程里，在Treatment的 CANCEL、Parallel 与 Sequential 分叉上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在代理与路由的实现里，无状态代理不得生成 100 Trying；响应到达时若顶端 Via 的 sent-by 不匹配本代理，必须静默丢弃该消息；代理对每个新请求可以运行在有状态或无状态模式；任何被转发到一个以上位置的请求必须以有状态方式处理，因为有状态代理才能分叉并维护响应上下文。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 看Treatment的 CANCEL、Parallel 与 Sequential 分叉的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Treatment的 CANCEL、Parallel 与 Sequential 分叉核对：CANCEL 的语义是：它与被取消请求存在竞态：2xx 一旦发出，取消就失去意义。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 7.4.2 Reclamation的 Max-Breadth的规则与判定

顺着代理与路由往下，Reclamation的 Max-Breadth 2xx 响应、Max-Breadth 与 Automaton UA这一段要讲清楚的是：Proxy 的原理在于：它把「用户在哪」「运营商怎么路由」与终端解耦，是 SIP 网络规模化的关键。请求验证包含六项：合理的语法、URI 方案、Max-Forwards、可选的环路检测、Proxy-Require 与 Proxy-Authorization；任一失败，元素必须表现得像 UAS 并以错误码应答。

顺着Reclamation的 Max-Breadth 2xx 响应、Max-Breadth 与 Automaton UA往下，Proxy 的实现要求是：有状态代理要同时维护服务端事务与客户端事务；无状态代理只做转发；代理擅自改写端到端头字段（如 From/To/Call-ID）会破坏事务与对话匹配。

把这条放到一次呼叫里看：在Reclamation的 Max-Breadth 2xx 响应、Max-Breadth 与 Automaton UA上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，元素不得因请求含有它不了解的方法或头部字段而拒绝代理，也不得把合并请求当作错误；请求中其他成分无论是否良构都应被忽略并在转发时保持原样；Max-Forwards 值为 0 时元素不得转发请求；若该请求是 OPTIONS，元素可以充当最终接收者，否则必须返回 483 Too Many Hops；请求不含该字段时检查通过。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在Reclamation的 Max-Breadth 2xx 响应、Max-Breadth 与 Automaton UA的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Reclamation的 Max-Breadth 2xx 响应、Max-Breadth 与 Automaton UA核对：Max-Breadth 的语义是：把「少量请求被分叉放大成海量代理间流量」的攻击面收窄。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 7.4.3 Max-Breadth 头字段的语义与实现

顺着代理与路由往下，Max-Breadth 头字段、安全考量这一段要讲清楚的是：amplification 的原理在于：指出的漏洞本质是「分支数 × 环路深度」的组合爆炸。确定目标集合时，目标只能入集一次；这既减少不必要的网络流量，也在纳入重定向响应中的 contact 时防止无限递归。

顺着Max-Breadth 头字段、安全考量往下，amplification 的实现要求是：防护组合：环路检测 + Max-Breadth + 合理的分叉策略 + 速率限制；只在出口做限速而代理内部仍无限分叉，无法真正缓解。

把这条放到一次呼叫里看：收到 440 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Max-Forwards 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

实现上，若 Request-URI 提供的信息不足以确定目标集合，应当返回 485 Ambiguous 并在 Contact 中列出可能的无歧义地址；但必须能够配置服务器改回 404 或抑制该列表以保护隐私；若 Request-URI 指示本代理上一个不存在的资源，代理必须返回 404；若所有步骤执行完目标集合仍为空，代理必须返回错误响应且应当是 480。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- Max-Breadth 头字段、安全考量这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Max-Breadth 头字段、安全考量核对字段归属：Max-Forwards 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Max-Breadth 头字段、安全考量上，收到 440 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

### 7.5 环路、螺旋与放大防护

环路指同一请求经不同路径回到同一代理，螺旋指请求合法地再次经过同一代理但 branch 已变更。基于 branch 的环路检测用于区分二者，仅靠 Max-Forwards 递减不足以判定。
分叉会把一份请求复制为多份；若路由中存在环或螺旋，放大效应呈指数增长，少量合法请求即可制造代理间流量洪泛。现行规则要求代理必须执行环路检测，并限制并发分叉宽度。
Max-Breadth 机制把可分叉额度在各分支间分配：代理按权重拆分额度、在取消与成功响应时回收额度，从而把放大倍数约束在可控范围。它与 Max-Forwards 互补：前者限制扇出宽度，后者限制跳数深度。

| 现象 | 判定 | 处理 |
| --- | --- | --- |
| loop 环路 | 同一请求重复经过同一代理且 branch 相同 | 482 Loop Detected |
| spiral 螺形 | 请求再次经过但目标集合已变化 | 合法，继续路由 |
| 分叉放大 | 并发分支数超出限额 | Max-Breadth 与 440 |
| 跳数耗尽 | Max-Forwards 递减到零 | 483 Too Many Hops |

```mermaid
flowchart TD
    A["分叉到多目标"] --> B{"是否检测到环路"}
    B -->|是| C["482 Loop Detected"]
    B -->|否| D{"是否超出 Max-Breadth"}
    D -->|是| E["440 或串行回收额度"]
    D -->|否| F["继续转发"]
```

#### 7.5.1 规范性参考文献的机制与边界

读代理与路由的规范文档时，要分清「本规范规定了什么」与「本规范引用了什么」，前者可落成代码分支，后者须回到被引用的规范核对。代理转发请求的十一步里，副本必须保留入请求的全部头部字段与顺序，不得重排同名字段的值，也不得添加、修改或删除消息体。

这一节以界定概念为主。MESSAGE 的原理在于：它提供「一次请求带一段内容」的短消息模型，不建立对话；换句话说，MESSAGE 的实现要求是：端到端保护需 S/MIME；尺寸、失败处理与 MSRP 场景由后出规范细化。

一次典型的流程里，读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

在代理与路由的实现里，代理必须对 Max-Forwards 减一；若副本不含该字段则必须添加一个，值应当为 70，因为一些现存 UA 不会在请求中提供它；代理写入 Record-Route 的 URI 必须是 SIP 或 SIPS URI 且必须含 lr 参数；位于安全边界的代理必须在整个对话期间留在该边界上。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 读规范性参考文献、资料性参考文献的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合规范性参考文献、资料性参考文献核对：收到 600 是全局结论，代理应停止分叉并向上游返回。
- 在规范性参考文献、资料性参考文献上，收到 600 是全局结论，代理应停止分叉并向上游返回。

---

### 7.6 传输错误与无状态代理限制

传输层错误上报给事务层，由其转化为超时或 503 一类响应；代理不得在事务层之外自行补发请求。
无状态代理不能聚合分叉响应、不能发起取消、不能吸收重传，也不应改写需要事务状态支撑的头字段；其适用场景限于简单转发与高吞吐的确定性路径。

```mermaid
flowchart TD
    A["传输错误"] --> B{"是否有匹配事务"}
    B -->|无| C["不得生成响应 不得转发迟到响应"]
    B -->|有| D["按事务状态处理"]
    D --> E["无状态代理不参与状态判定"]
```

#### 7.6.1 处理传输错误的机制与边界

在代理与路由中，代理须按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。代理必须在副本所有既有 Via 之前插入自己的 Via 值，其 branch 对该分支全局唯一并含魔术字；同一请求螺形或环路穿过某代理时，其 branch 参数会不同，这也是处理传输错误要处理的。

这里要注意两点。To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 503 属服务器失败，按 Retry-After 退避或切换节点；解析处理传输错误的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。CANCEL 与针对非 2xx 响应的 ACK 必须与其所取消或确认的对应请求具有相同的 branch 值，因此请求方法不得被包含在 branch 参数的计算中；希望做环路检测的代理应把 branch 构造成两段：第一段满足全局唯一，第二段至少取决于收到的 Request-URI 与处理时用到的任何 Route 值，并纳入位置服务逻辑用到的全部字段。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读处理传输错误的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合处理传输错误核对：收到 503 属服务器失败，按 Retry-After 退避或切换节点。
- 在处理传输错误上，收到 503 属服务器失败，按 Retry-After 退避或切换节点。

---

### 7.7 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**路由三件套：Via / Route / Record-Route 各管一段路**

```text
请求方向： UAC -> P1 -> P2 -> UAS
Via 顺序： [P2][P1][UAC] （最外层是最近一跳）
响应方向： 按 Via 自外向内逐层剥离
后续请求： Request-URI = 远端 Contact，Route = 路由集
```

**松散路由与严格路由逐跳推演**

```text
# 混合链路推演
Route: <sip:p1.example.net;lr>, <sip:p2.example.net>
P1(lr): 发往 p2，Request-URI 不动
P2(无lr): 改写 Request-URI，继续前移
最终：按恢复后的 Request-URI 送达 UAS
```

**分叉、响应聚合与 6xx的全局含义**

```text
+--> 分支 A (手机) -- 180 --
INVITE -> Proxy +--> 分支 B (桌面) -- 486 -- --> 聚合后回送
+--> 分支 C (语音信箱) -- 200 OK --> 立即转发，UAC 分别 ACK
```

**环路、螺旋与的放大防护**

```text
# 代理防护清单
[ ] 基于 branch 的环路检测
[ ] 区分环路与螺旋
[ ] 限制分叉扇出(Max-Breadth)
[ ] Max-Forwards 每跳递减
[ ] 分支级速率与超时控制
```

**代理状态机五步法：校验 → 路由预处理 → 定目标 → 转发 → 处理响应**

```text
def handle(request):
validate(request) # 1
route = preprocess_route(request) # 2
targets = determine_targets(route)# 3
for t in limited(targets): # 4 (Max-Breadth)
fork(t, add_via(request))
return aggregate(responses) # 5
```

```mermaid
flowchart TD
    A["收到请求"] --> B["校验 Max-Forwards 与语法"]
    B --> C["查询位置服务 确定目标集"]
    C --> D["检查 Route 并做宽松路由"]
    D --> E["插入 Via 与 Record-Route"]
    E --> F["转发到各分支"]
    F --> G["聚合响应 2xx 与 6xx 可终止搜索"]
    G --> H["沿 Via 栈回送响应"]
```

### 7.8 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **Stateful Proxy**：有状态代理，为每个请求/分支保存事务状态。
- **Transaction**：事务，一个请求加所有响应（及相应 ACK）的可靠交付单元，跳-by-跳存在。 （中文：事务）
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **Stateless Proxy**：无状态代理，转发后不保留事务状态。
- **Session**：会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话）
- **Max-Forwards**：Max-Forwards 头字段，每经一跳减一，到 0 时回 483 Too Many Hops。
- **Require**：Require 头字段，列出本端要求对端必须支持的 option tag。
- **Proxy-Require**：Proxy-Require 头字段，对代理提出的扩展强制要求。
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **Request-URI**：请求行里的目标 URI，是请求要送达的逻辑地址。
- **Route**：Route 头字段列出请求必须经由的代理，顺序即经过顺序。 （中文：路由）
- **Record-Route**：Record-Route 由希望留在后续请求路径上的代理插入，最终成为对话的路由集。 （中文：路由记录）
- **Location Service**：位置服务，registrar 写入、代理查询的绑定数据库。 （中文：位置服务）
- **Registrar**：注册器，接收 REGISTER 并把 AOR 与 Contact 的绑定写入位置服务。 （中文：注册器）
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **Dialog**：对话，由 Call-ID + 本地 tag + 远端 tag 标识的、持续一段时间的对等关系。 （中文：对话）
- **tag**：tag 是 UA 生成的随机片段，From tag 由 UAC 生成，To tag 由 UAS 生成。 （中文：标签）
- **provisional response**：1xx 临时响应，表示请求已被接收/正在处理，但不是最终结果。 （中文：临时响应）
- **received**：Via 的 received 参数，记录请求实际来源 IP。
- **Timer C**：代理侧 INVITE 事务的「继续等待」定时器，必须大于 3 分钟。
- **handling**：Content-Disposition 的参数，取值 optional 或 required，决定分部可否忽略。
- **CANCEL**：CANCEL 方法，取消一个尚未产生最终响应的请求事务。

### 7.9 本章小结

代理的难点在于「同一请求被复制成多份之后，如何保持身份一致、响应唯一、流量可控」。五步法给出顺序，环路检测与分叉宽度限制给出安全边界。
代理与路由各节共享同一条层间契约：先归一化、再判定、后释放；掌握这条顺序比单独记忆字段清单更有用。

**本章知识结构**

```mermaid
flowchart TD
    A["代理类型"] --> B["五步法"]
    B --> C["路由推演"]
    C --> D["分叉与聚合"]
    D --> E["环路与放大防护"]
```

**本章习题**

1. 严格路由代理为何要改写请求 URI？在混合路径中误改会造成什么后果？
2. 说明环路与螺旋的区别，以及为何 Max-Forwards 不能替代 branch 检测。
3. 代理在收到一个分支的 2xx 后，对其余分支应如何处理？

---

## 第08章 事务层与可靠交付

**本章提要**：本章按状态机同类集中讲解事务匹配、两类客户端与服务端事务、定时器体系与层间职责边界。

**学习目标**：掌握事务匹配的三要素与两类事务的状态迁移；能够说明各定时器负责的阶段；理解成功响应后的状态保留与迟到响应处理。

**组织方式**：第 8 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 8.1 | 事务的定义与匹配 | 3 |
| 8.2 | INVITE 事务 | 2 |
| 8.3 | 非 INVITE 事务 | 2 |
| 8.4 | 定时器体系 | — |
| 8.5 | 层间职责边界 | — |
| 8.6 | 形式化描述与状态图 | — |
| 8.7 | 本章术语精解 | — |
| 8.8 | 本章小结 | — |

> 状态机、定时器与重传的分工

```mermaid
stateDiagram-v2
    [*] --> Calling: 发送 INVITE 启动 Timer A 与 B
    Calling --> Proceeding: 收到 1xx
    Calling --> Completed: 收到 300 至 699
    Proceeding --> Completed: 收到最终响应
    Completed --> Confirmed: 收到 ACK 启动 Timer D
    Calling --> Accepted: 收到 2xx 启动 Timer M
    Accepted --> Accepted: 继续上交额外 2xx
    Accepted --> Terminated: Timer M 到期
    Confirmed --> Terminated: Timer D 到期
    Terminated --> [*]
```

本章还有几处规范性细节值得先行交代：RFC 6026 在 INVITE 客户端与服务器状态机中各新增 Accepted 状态：客户端设 Timer M、服务器设 Timer L，均为 64*T1，用于接收额外 2xx 与吸收 INVITE 重传。这些细节与后面各节的判定互为补充，实现时须与状态机、响应码和定时器一起核对。

### 8.1 事务的定义与匹配

事务是一次请求及其全部响应的可靠交付单元，逐跳存在。客户端事务由 UAC 或代理的出向侧创建，服务端事务由 UAS 或代理的入向侧创建；代理在转发时同时持有两者。
响应与客户端事务的匹配依据最上层 Via 的 branch、sent-by 与 CSeq 方法名；请求与服务端事务的匹配同样依赖 branch 与发送方信息。branch 以固定魔数前缀起始，用于与早期版本的事务标识区分。
同一事务的重传必须复用同一 branch；代理分叉时为每个分支生成新的 branch，但保留原请求的身份类字段。

| 要素 | 说明 |
| --- | --- |
| 客户端事务 | 发送请求、吸收重传、把响应交给事务用户 |
| 服务端事务 | 接收请求、回送响应、必要时重传最终响应 |
| 匹配主键 | 最上层 Via 的 branch，必须以 z9hG4bK 开头 |
| 辅助键 | Call-ID、CSeq、To tag、From tag 与 Request-URI |
| CANCEL | 与被取消请求复用同一 branch，匹配同一服务端事务 |
| 非 2xx 的 ACK | 属事务层，复用原 branch |

```mermaid
flowchart TD
    A["收到报文"] --> B["取最上层 Via 的 branch"]
    B --> C{"是否匹配已有事务"}
    C -->|是| D["交该事务吸收重传"]
    C -->|否| E["新建事务"]
```

事务是 SIP 的基本构件：一个请求加上服务器事务就该请求回送的所有响应。

#### 8.1.1 事务的规则与判定

顺着事务层与可靠交付往下，事务、概述的 INVITE 事务这一段要讲清楚的是：INVITE 客户端事务负责三次握手的发起侧：重传 INVITE、接收 1xx/最终响应、生成非 2xx 的 ACK。请求匹配服务器事务须满足 branch 相同、顶端 Via 的 sent-by 相同、方法相同；ACK 例外，它以 INVITE 的方法去匹配创建该事务的请求。

顺着事务、概述的 INVITE 事务往下，2xx 不由事务层构造 ACK，而是交给 TU 生成新的 ACK 事务；这是与非 INVITE 事务最大的差别；后出规范修正了 2xx 与事务匹配的行为，本节必须与该修订叠加。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

实现上，INVITE 服务器事务进入 Proceeding 时必须生成 100 Trying，除非它知道 TU 会在 200 毫秒内产生临时或最终响应；100 的 To tag 由 MAY 降级为 SHOULD NOT；INVITE 服务器事务发出 300 至 699 后进入 Completed，不可靠传输设 Timer G（T1 起翻倍至 T2）与 Timer H（64*T1）；收到 ACK 转入 Confirmed 并设 Timer I。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKkjshdyff
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=88sja8x
Max-Forwards: 70
Call-ID: 987asjd97y7atg
CSeq: 986759 INVITE
```

- 在事务、概述的 INVITE 事务的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合事务、概述的 INVITE 事务核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在事务、概述的 INVITE 事务上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 8.1.2 客户端事务的构造与处理

顺着事务层与可靠交付往下，客户端事务、INVITE 客户端事务这一段要讲清楚的是：优化了临时响应使用与迟到响应处理，减少无用重传风暴。non-INVITE 服务器事务进入 Completed 后设 Timer J（不可靠 64*T1，可靠 0）；该状态下每收到请求重传就重发最终响应，TU 交给的其他最终响应必须丢弃。

换个角度看，非 INVITE 客户端事务没有 ACK，靠 Timer E/F/K 管理重传与超时；Timer E 控制请求重传，Timer F 控制事务总体超时，Timer K 控制最终响应后的状态保留。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在客户端事务、INVITE 客户端事务上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把客户端事务、INVITE 客户端事务的约束写成代码时， 在 INVITE 客户端与服务器状态机中各新增 Accepted 状态：客户端设 Timer M、服务器设 Timer L，均为 64*T1，用于接收额外 2xx 与吸收 INVITE 重传；发送或接收 INVITE 事务 2xx 的元素不得销毁任何匹配的 INVITE 事务状态；客户端事务不得自行对任何 2xx 生成 ACK，该 ACK 由负责该事务的 TU 生成。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 客户端事务、INVITE 客户端事务的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合客户端事务、INVITE 客户端事务核对：Transaction 的语义是：它把丢包、重传、超时收敛在一层，上层 TU 只看到「最终响应」。
- 优化了临时响应使用与迟到响应处理，减少无用重传风暴。

---

#### 8.1.3 形式化描述的构造与处理

顺着事务层与可靠交付往下，形式化描述这一段要讲清楚的是：Timer D 决定 Completed 状态保留多久以吸收重传的最终响应，UDP 下不能过早释放。事务有状态代理收到任何 SIP 响应时，必须把响应中的事务标识与现有事务状态机比对；若无匹配，不得转发该响应，这一要求反转了早期规范对游离 2xx 的转发规定。

换个角度看，状态机状态：Calling / Trying / Proceeding / Completed / Terminated，定时器 A、B、D 控制重传与超时；Timer A 初始为 T1（通常 500ms）并指数退避，上限 T2；Timer B = 64*T1。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 500 属服务器失败，按 Retry-After 退避或切换节点；Timer A 的取值决定状态保留到何时（INVITE 客户端请求重传，T1 起指数退避至 T2）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

把形式化描述的约束写成代码时，服务器事务不得仅因发送响应时遇到不可恢复传输错误就丢弃事务状态；保持当前状态才能让随后到达的 INVITE 重传被吸收而不是被当作新请求；对 non-INVITE 请求，SIP 元素不得发送任何状态码不为 100 的临时响应；不可靠传输上不得早于 Timer E 重置为 T2 所需时刻发送 100，可靠传输上的任何时刻都可以。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 形式化描述的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合形式化描述核对：收到 500 属服务器失败，按 Retry-After 退避或切换节点。
- 在形式化描述上，收到 500 属服务器失败，按 Retry-After 退避或切换节点。

---

### 8.2 INVITE 事务

客户端事务在 Calling 状态按指数退避重传请求，收到 1xx 转入 Proceeding 并停止重传，收到非 2xx 最终响应转入 Completed 并发送事务内 ACK，收到 2xx 则把响应上交事务用户并结束事务层职责。
服务端事务在 Proceeding 状态可发送进展响应；发出非 2xx 最终响应后进入 Completed 并重传该响应直至收到 ACK 或超时，随后进入 Confirmed 保留状态后释放。
发出 2xx 后，服务端须在 Accepted 状态保留事务状态，等待业务层 ACK 并吸收重传的成功响应，直至专门的等待定时器到期。这是现行规则：成功响应的确认属于业务层，但成功响应的重传吸收仍属事务层。

| 状态 | 客户端事务 | 服务端事务 |
| --- | --- | --- |
| 起始 | Calling，启动 Timer A 与 B | Proceeding |
| 收到 1xx | Proceeding | 继续 Proceeding，补 To tag |
| 收到 2xx | Accepted，启动 Timer M | Accepted，启动 Timer L 等待业务层 ACK |
| 收到非 2xx 最终响应 | Completed | Completed，启动 Timer G 与 H |
| 收到 ACK | 不适用 | Confirmed，启动 Timer I |
| 释放 | Timer D 或 Timer M 到期 | Timer I 或 Timer L 到期 |

```mermaid
stateDiagram-v2
    [*] --> Proceeding: 收到 INVITE
    Proceeding --> Proceeding: 生成 1xx
    Proceeding --> Accepted: 生成 2xx 启动 Timer L
    Proceeding --> Completed: 生成非 2xx 启动 Timer G 与 H
    Completed --> Confirmed: 收到 ACK 启动 Timer I
    Accepted --> Terminated: 收到业务层 ACK
    Confirmed --> Terminated: Timer I 到期
    Terminated --> [*]
```

收到 2xx 的元素不得销毁匹配的 INVITE 事务状态；服务器事务不得自行重传 2xx。

#### 8.2.1 处理传输错误的状态与约束

处理传输错误、匹配响应客户端事务放在事务层与可靠交付里看，响应匹配到客户端事务：先看顶层 Via 的 branch 与 sent-by，再看 CSeq 方法。不论传输类型，若 SIP 元素在 Timer E 达到 T2 所需时长之后仍未以其他方式响应，则必须以 100 响应 non-INVITE 请求。

规范在这一条上用的是推荐级措辞。CANCEL 与 ACK 有专门的匹配规则；2xx 匹配在现行规则中已有修正；换句话说，匹配不上时应按规范处理，不能简单把响应交给任意上层逻辑。

一次典型的流程里，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Timer E 的取值决定状态保留到何时（非 INVITE 客户端请求重传）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

在事务层与可靠交付的实现里，事务有状态的 SIP 元素不得对 non-INVITE 请求发送 408；事务有状态代理不得对 non-INVITE 请求发送任何响应，除非存在处于非 Terminated 状态的匹配服务器事务；事务层返回超时错误时必须按收到 408 处理；传输层报告致命传输错误（UDP 致命 ICMP 或 TCP 连接失败）时必须按 503 处理。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 就处理传输错误、匹配响应客户端事务而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合处理传输错误、匹配响应客户端事务核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在处理传输错误、匹配响应客户端事务上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 8.2.2 服务端事务的构造与处理

讨论服务端事务、INVITE 服务端事务时，Timer G/H/I 控制最终响应重传与状态保留，2xx 与非 2xx 的处理路径不同。SIP 是事务型协议：一次事务由单个请求及对该请求的所有响应组成，包括零或多个临时响应与一个或多个最终响应。

再往下看，非 INVITE 服务端事务：Trying → Proceeding → Completed → Terminated，靠 Timer J 清理；请求重传必须被识别并重新发送已缓存的最终响应，而不是重复执行业务逻辑。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Timer H 的取值决定状态保留到何时（INVITE 服务端等待 ACK 的总时限，64*T1）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

服务端事务、INVITE 服务端事务映射到代码里，2xx 响应及其 ACK 受到端到端的特殊对待：2xx 只由 UAS 重传、ACK 只由 UAC 生成，二者都在 UA 核心而非事务层处理，路径上的代理只转发它见到的每个 2xx 与 ACK；客户端事务状态机有两种：INVITE 客户端事务与「除 INVITE 与 ACK 之外所有请求」的 non-INVITE 客户端事务；ACK 没有客户端事务，TU 直接把它交给传输层。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 服务端事务、INVITE 服务端事务的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合服务端事务、INVITE 服务端事务核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在服务端事务、INVITE 服务端事务上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

### 8.3 非 INVITE 事务

非 INVITE 客户端事务在 Trying 状态按间隔重传请求直至收到最终响应或总超时；没有三次握手，也没有业务层 ACK。
下游处理较慢时，持续重传会放大为无用流量。现行规则只允许用 100 Trying 告知上游「正在处理」以抑制重传，不得发送其他 1xx；100 不得在不可靠传输上早于 Timer E 重置为 T2 所需时刻发出。
事务已结束后到达的迟到响应必须丢弃，不得触发新的重传或向上层报告错误；早期实现中由此产生的迟到响应风暴，是重复请求类故障的主要来源。
当某个网元彻底不响应时，客户端依靠总超时结束事务；代理侧等待定时器则用于避免上游无限等待下游。

```mermaid
stateDiagram-v2
    [*] --> Trying: 发送请求 启动 Timer E 与 F
    Trying --> Proceeding: 收到 100
    Trying --> Completed: 收到最终响应
    Proceeding --> Completed: 收到最终响应
    Completed --> Terminated: Timer K 到期
    Terminated --> [*]
```

只允许 100 作为临时响应；事务结束后的迟到响应丢弃；事务有状态元素不得生成 408。

#### 8.3.1 Action 1: Make best use的状态与约束

Action 1: Make best use的 provisional responses、Action 2: Remove useless late-response storm放在事务层与可靠交付里看，实现方不得在未完成本条校验的情况下进入下一处理阶段。INVITE 客户端事务是三次握手；进入 Calling 时不可靠传输须启动 Timer A（初值 T1，每次触发后翻倍）与 Timer B（64*T1），可靠传输不启动 Timer A。

规范在这一条上用的是禁止级措辞。Expires 的原理在于：把「状态保留多久」显式化，避免位置服务与订阅状态永不过期；换句话说，Expires 的实现要求是：注册器可缩短但不应随意延长；423 + Min-Expires 给出下限。

一次典型的流程里，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Timer E 的取值决定状态保留到何时（非 INVITE 客户端请求重传）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

在事务层与可靠交付的实现里，INVITE 客户端事务收到 1xx 后转入 Proceeding 并彻底停止请求重传；收到 300 至 699 转入 Completed、生成 ACK 并发往与原请求相同的地址、端口与传输；Completed 状态下收到的最终响应重传只导致再次把 ACK 交给传输层，不得再把响应上交 TU；Timer D 触发后进入 Terminated 并立即销毁。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 就Action 1: Make best use的 provisional responses、Action 2: Remove useless late-response storm而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合Action 1: Make best use的 provisional responses、Action 2: Remove useless late-response storm核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在Action 1: Make best use的 provisional responses、Action 2: Remove useless late-response storm上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 8.3.2 Improving Situation 何时网元的流程与条件

Improving Situation 何时网元不将响应、安全考量放在事务层与可靠交付里看，Session 的原理在于：SIP 只负责协商与生命周期，媒体本身走独立通道。non-INVITE 事务收到临时响应后仍须继续以 T2 为间隔重传请求，这是为了保证最终响应的可靠投递；对 non-INVITE 的 2xx 永远只交付给 UAC 一个。

这一节以界定概念为主。Session 的实现要求是：offer/answer 放在 INVITE/2xx（或相应扩展）消息体里；本书不展开 SDP 完整规范；换句话说，把「会话建立成功」等同于「媒体已连通」是诊断中最常见的误判。

一次典型的流程里，收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发；解析Improving Situation 何时网元不将响应、安全考量的报文时须先展开续折行，避免引号内逗号被误拆。

在事务层与可靠交付的实现里，non-INVITE 客户端事务的 Timer E 从 T1 起指数增长并以 T2 封顶，Timer F 为 64*T1，进入 Completed 后设 Timer K（不可靠为 T4，可靠为 0）；响应匹配客户端事务须同时满足两个条件：顶端 Via 的 branch 与创建事务的请求相同，且 CSeq 的方法与创建事务的请求方法相同；后者用于区分共享 branch 的 CANCEL。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看Improving Situation 何时网元不将响应、安全考量的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Improving Situation 何时网元不将响应、安全考量核对：收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在Improving Situation 何时网元不将响应、安全考量上，收到 408 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

### 8.4 定时器体系

客户端侧重传与总超时由 A、B、E、F 承担；服务端侧最终响应重传与等待确认由 G、H、I、J 承担；客户端与服务端在最终响应后的状态保留分别由 K、D、L 承担；代理分叉等待由 Timer C 承担。
所有定时器由 T1 派生，重传间隔以 T2 封顶，状态保留常用 T4。定时器取值决定「状态保留到何时」，是判断 481、重复响应与连接释放时机的依据。

| 定时器 | 取值 | 作用 |
| --- | --- | --- |
| Timer A | T1 起指数退避至 T2 | 不可靠传输上 INVITE 请求重传 |
| Timer B | 64*T1 | INVITE 客户端事务超时 |
| Timer C | 大于三分钟 | 代理分叉等待，每收到 1xx 重置 |
| Timer D | 不可靠传输至少 32 秒，可靠传输为零 | 等待响应重传 |
| Timer E | T1 起指数退避至 T2 | non-INVITE 请求重传 |
| Timer F | 64*T1 | non-INVITE 事务超时 |
| Timer G | T1 起翻倍至 T2 | INVITE 最终响应重传 |
| Timer H | 64*T1 | INVITE 服务端等待 ACK |
| Timer I | 不可靠传输取 T4，可靠传输为零 | 等待 ACK 重传 |
| Timer J | 不可靠传输取 64*T1，可靠传输为零 | 等待 non-INVITE 请求重传 |
| Timer K | 不可靠传输取 T4，可靠传输为零 | 客户端等待响应重传 |
| Timer L | 64*T1 | 服务端 2xx 后吸收重传并等待 ACK |
| Timer M | 64*T1 | 客户端 2xx 后接收额外 2xx |
| Timer N | 64*T1 | 订阅者等待第一封 NOTIFY |

```mermaid
flowchart LR
    A["T1"] --> B["Timer A E G 初值"]
    A --> C["64*T1 得 B F H L M N"]
    D["T2"] --> E["重传间隔封顶"]
    F["T4"] --> G["状态保留常用时长"]
```

### 8.5 层间职责边界

传输错误由传输层上报事务层，事务层转化为超时或等价错误再上交事务用户；事务用户不直接读取连接错误，也不自行重发请求。
事务用户接收最终响应并决定新的请求；1xx 不作为最终结果上交业务判定。把 1xx 当作成功、把认证挑战当作失败，是两类典型的业务逻辑误判。
无状态代理跳过事务层，因此不受上述契约约束，但也失去重传吸收与响应聚合能力。

| 层 | 负责 | 不负责 |
| --- | --- | --- |
| 传输层 | 收发字节、分帧、连接管理 | 重传判定与业务语义 |
| 事务层 | 请求与响应匹配、重传、定时器、状态机 | 生成 100 之外的业务响应 |
| 事务用户 | 业务语义、对话与会话、生成最终响应 | 自行重发请求或自行生成 100 |
| 无状态代理 | 仅转发 | 事务状态与定时器 |

```mermaid
flowchart TD
    A["传输层 收发与分帧"] --> B["事务层 匹配 重传 状态机"]
    B --> C["事务用户 业务语义"]
    C --> D["对话与会话"]
    E["无状态代理"] -.-> A
```

### 8.6 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**2xx 之后的状态机差异**

```text
[UAS] send 200 OK ──> 启动 2xx 重传(Timer G/H 相关)
^ |
| INVITE 重传 | 收到 ACK
|（现行规则后由事务吸收） v
重新触发 200 OK 停止重传、清理事务
```

**定时器全景：A 到 K 各管什么**

```text
# 定时器调参原则（工程经验）
- 不得单独调 T1；先算 B/F/H 是否仍合理
- UDP 与 TCP 的状态保留时间不能共用一个常量
- 高延迟链路优先排查 408/487 激增，再考虑调参
```

**非 INVITE 事务与的两项动作**

```text
UAC ── REGISTER ──> 下游（处理较慢）
<── 100 Trying ── （抑制后续重传）
<── 200 OK ────── （最终响应，由事务层重传兜底）
```

```mermaid
flowchart LR
    A["请求"] --> B["branch 匹配事务"]
    B -->|命中| C["交已有事务吸收重传"]
    B -->|未命中| D{"方法为 ACK 或 CANCEL"}
    D -->|CANCEL| E["匹配同 branch 的 INVITE 事务"]
    D -->|其他| F["新建事务"]
    E --> G["未匹配回 481"]
    F --> H["定时器驱动重传与释放"]
```

### 8.7 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **Transaction**：事务，一个请求加所有响应（及相应 ACK）的可靠交付单元，跳-by-跳存在。 （中文：事务）
- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **ACK**：ACK 方法，确认收到 INVITE 的最终响应。
- **UAC**：User Agent Client，发起请求并接收响应的逻辑角色。 （中文：用户代理客户端）
- **INVITE**：INVITE 方法，用于发起会话（也可在对话内用于修改会话）。
- **TU**：Transaction User，事务用户，使用事务层服务的上层逻辑（UAC/UAS/代理/注册器核心）。 （中文：事务用户（Transaction User））
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **received**：Via 的 received 参数，记录请求实际来源 IP。
- **T1**：SIP 事务的基本时间单位，通常 500ms，用作 RTT 估计。
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **provisional response**：1xx 临时响应，表示请求已被接收/正在处理，但不是最终结果。 （中文：临时响应）
- **handling**：Content-Disposition 的参数，取值 optional 或 required，决定分部可否忽略。
- **Timer F**：非 INVITE 客户端事务总超时，64*T1。
- **Timer E**：非 INVITE 客户端事务的请求重传定时器。
- **branch**：Via 的 branch 参数，早期基础规则事务匹配的主键，必须以 z9hG4bK 开头。 （中文：分支）
- **Via**：Via 记录请求经过的路径，并承载事务 branch 参数。 （中文：经由）
- **Session**：会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话）
- **Timer G**：INVITE 服务端事务最终响应重传定时器（非 2xx）。
- **tag**：tag 是 UA 生成的随机片段，From tag 由 UAC 生成，To tag 由 UAS 生成。 （中文：标签）
- **408**：408 Request Timeout，规定时间内没有产生最终响应。
- **100 Trying**：100 Trying，逐跳生成的 1xx 响应，表示「下一跳已收到、正在处理」。
- **UDP**：无连接传输，SIP 默认支持的承载之一。
- **非 INVITE 事务行为修正**：修正非 INVITE 事务已知问题的规范，更新早期基础规则事务与临时响应行为。

### 8.8 本章小结

事务层只负责「一个请求与它的响应」的可靠交付。理解它的关键是两条边界：成功响应的确认交给业务层，而成功响应的重传吸收仍留在事务层；迟到响应在事务结束后一律丢弃。
习题用于检验能否把结论迁移到异常分支。

**本章知识结构**

```mermaid
flowchart TD
    A["事务定义与匹配"] --> B["INVITE 事务"]
    A --> C["非 INVITE 事务"]
    B --> D["定时器体系"]
    C --> D
    D --> E["层间职责边界"]
```

**本章习题**

1. 客户端事务匹配响应时使用哪三个要素？分叉时 branch 如何变化？
2. 为何现行规则禁止对 non-INVITE 请求发送非 100 的 1xx，又为何禁止生成 408 与转发迟到响应？
3. 说明 Timer L 与 Timer D 各自保留的是哪一段状态，释放过早会出现什么现象。

---

## 第09章 传输、连接与网络环境

**本章提要**：本章按承载同类讲解发送与接收规则、分帧、传输协议选择、地址转换与逐跳安全语义。

**学习目标**：掌握客户端与服务端的发送／接收判定顺序；理解 received、rport 与流在地址转换中的作用；能够区分 sips: 与逐跳 TLS 参数的安全含义。

**组织方式**：第 9 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 9.1 | 发送与接收 | 3 |
| 9.2 | 分帧与长连接 | 3 |
| 9.3 | 传输协议与 Via 参数 | 4 |
| 9.4 | 地址转换与连接复用 | 3 |
| 9.5 | 逐跳安全的语义 | 1 |
| 9.6 | 形式化描述与状态图 | — |
| 9.7 | 本章术语精解 | — |
| 9.8 | 本章小结 | — |

> 承载选择、分帧与连接复用

```mermaid
flowchart TD
    A["待发消息"] --> B{"接近路径 MTU 或大于 1300 字节"}
    B -->|是| C["改用拥塞可控传输"]
    B -->|否| D["UDP"]
    C --> E["TCP 或 TLS 或 SCTP"]
    D --> F["事务层负责重传"]
    E --> G["按 Content-Length 分帧"]
```

### 9.1 发送与接收

客户端发送请求时先按目标解析传输协议与端口，再构造 Via 的 sent-by；接收响应时按最上层 Via 匹配事务，并校验该层是否属于自身。
服务端接收请求时校验最上层 Via 并据此确定响应返回路径；发送响应时沿 Via 栈逐跳回送，不得绕过中间代理直连主叫。
无连接传输下响应返回地址取 Via 的 sent-by；连接型传输优先复用原连接，连接已关闭时按 Via 参数重新解析。

| 规则 | 说明 |
| --- | --- |
| 版本与端口 | SIP/2.0 大写；UDP 与 TCP 必须在同一端口与接口监听 |
| 大消息 | 距路径 MTU 200 字节以内，或大于 1300 字节且 MTU 未知时改用拥塞可控传输 |
| 面向流 | 必须使用 Content-Length，按字节计数 |
| 忽略与丢弃 | 起始行之前的 CRLF 忽略，超出体尾的字节丢弃 |

```mermaid
flowchart TD
    A["待发消息"] --> B{"是否大于 1300 字节或接近 MTU"}
    B -->|是| C["改用拥塞可控传输"]
    B -->|否| D["UDP 发送"]
    C --> E["事务层仍按定时器负责重传"]
    D --> E
```

#### 9.1.1 接收响应的构造与处理

顺着传输、连接与网络环境往下，接收响应、发送请求这一段要讲清楚的是：不匹配的响应要丢弃并记日志，避免状态污染。服务器在任何接口与端口上监听 UDP，就必须在相同端口与接口上监听 TCP，因为消息过大时必须改用 TCP；反之则不必。

换个角度看，客户端按下一跳与 transport 参数选择协议与端口；无连接时按规则建立连接；UDP 下要考虑消息大小与分片风险；TCP/TLS 下要考虑连接复用。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

把接收响应、发送请求的约束写成代码时，TLS 在 SIP 中逐跳指定，经 TLS 向代理发请求的 UA 并不能保证 TLS 被端到端使用；实现者至少必须支持 AES 128 位 CBC 与 SHA 的密码套件；TLS 1.0 与 TLS 1.1 不得被使用，从任何 TLS 版本协商到这两个版本也不得允许；收到协议版本 {03,01} 或 {03,02} 的 Hello 必须回 protocol_version 告警并关闭连接。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 接收响应、发送请求的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合接收响应、发送请求核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在接收响应、发送请求上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 9.1.2 分帧的语义与实现

顺着传输、连接与网络环境往下，分帧、发送响应这一段要讲清楚的是：TCP/SCTP 上必须按 Content-Length 分帧；一条连接可承载多条独立事务。服务器仍必须接受 ClientHello 记录层版本号为任意 {03,XX}（含 {03,00}），但不得协商 TLS 1.0 或 1.1；DTLS 1.0 同样被弃用，最低应协商 (D)TLS 1.2。

换个角度看，消息过大或语法错误时按规范回 400/413/513 等，不得静默断连；分帧 = 头字段块 + CRLF + Content-Length 字节的体；流式传输不得依赖连接关闭判断消息结束。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Via 由路径上每一跳按规则生成或补写，属于逐跳字段，不得端到端缓存。

把分帧、发送响应的约束写成代码时，所有 SIP 元素必须同时实现 UDP 与 TCP；把 TCP 对 UA 变成强制要求是相对的重大变化，因为大消息必须使用 TCP，即使某元素从不发送大消息也可能收到；若请求距路径 MTU 在 200 字节以内，或大于 1300 字节且路径 MTU 未知，必须使用拥塞可控的传输协议（如 TCP）发送，并相应修改最顶端 Via 的取值。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
INVITE sip:bob@Biloxi.com SIP/2.0
Via: SIP/2.0/UDP bobspc.biloxi.com:5060
The request is received with a source IP address of 192.0.2.4.
Before passing the request up, the transport adds a "received"
parameter, so that the request would look like, in part:
```

- 分帧、发送响应这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合分帧、发送响应核对字段归属：Via 由路径上每一跳按规则生成或补写，属于逐跳字段，不得端到端缓存。
- 在分帧、发送响应上，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 9.1.3 的构造与处理

顺着传输、连接与网络环境往下，背景、术语这一段要讲清楚的是：实现方宜按形式化语法构造相应字段并补齐本层参数。实现仍必须能够处理达到最大数据报包长的消息，UDP 下该长度为 65535 字节（含 IP 与 UDP 头部）；200 字节余量是为容纳响应可能比请求更大。

顺着背景、术语往下，handling 的原理在于：告诉接收方「看不懂这个体时能不能安全忽略」；handling 的实现要求是：required 且不支持时应按规范报告；optional 可跳过该部分继续处理其它部分。

把这条放到一次呼叫里看：在背景、术语上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，若因消息大小改用 TCP 后收到 ICMP Protocol Not Supported 或 TCP reset，该元素应当改用 UDP 重试，这纯粹是为兼容不支持 TCP 的旧实现；发送请求之前，客户端传输必须在 Via 中插入 sent-by 值，内容是 IP 地址或宜用 FQDN 的主机名加端口；端口缺失时 UDP/TCP/SCTP 默认 5060、TLS 默认 5061。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 背景、术语的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合背景、术语核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 9.2 分帧与长连接

消息边界由 Content-Length 决定；一条长连接可连续承载多条消息，解析器须按字节累计并在读完声明长度后才交付上层。
超时、连接关闭与读事件次数均不得作为分帧依据。粘包与拆包处理错误，表现为头字段被截断或下一条消息被并入前一条。

```mermaid
flowchart TD
    A["连接上收到字节"] --> B["读取起始行"]
    B --> C["逐行读取头字段至空行"]
    C --> D["按 Content-Length 读取消息体"]
    D --> E{"本条消息是否完整"}
    E -->|否| F["继续接收 不交给上层"]
    E -->|是| G["交给事务层 并保留后续字节"]
    G --> A
```

长连接上的粘包与拆包都按同一套分帧规则处理，不能以读事件边界当作消息边界。

#### 9.2.1 Models Using TLS SIP的规则与判定

讨论Models Using TLS SIP、Using TLS SIP Instead的 SIPS时，注册器宜按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。服务器传输收到请求时，若 sent-by 的 host 是域名、或其 IP 与数据包源地址不同，必须在该 Via 值中加入 received 参数，值为收到数据包的源地址。

再往下看，TLS 的原理在于：它是 sips: 与 transport=tls 的基础，但只保护链路，不保护端到端消息体；TLS 的实现要求是：证书校验；版本基线（不得使用 TLS 1.0/1.1）。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：在Models Using TLS SIP、Using TLS SIP Instead的 SIPS上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

Models Using TLS SIP、Using TLS SIP Instead的 SIPS映射到代码里，响应发送流程有四条：可靠传输优先用原连接，其次按 Via 的 maddr 发往组播地址，再次按 received 参数发往源地址，最后按 sent-by 并配合服务器定位程序；面向消息的传输上，超出消息体尾的多余字节必须丢弃；消息体未结束而传输包已结束视为错误，响应必须丢弃、请求应生成 400。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在Models Using TLS SIP、Using TLS SIP Instead的 SIPS的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Models Using TLS SIP、Using TLS SIP Instead的 SIPS核对：TLS 的语义是：它是 sips: 与 transport=tls 的基础，但只保护链路，不保护端到端消息体。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 9.2.2 Mutual 认证的规则与判定

讨论Mutual 认证、Problems 含义的 SIPS时，实现方须在相应报文中携带该字段并保持请求与响应一致。面向流的传输必须使用 Content-Length 指示消息体大小；UDP 数据报中若没有 Content-Length，则假定消息体在传输包结尾处结束。

真正容易出错的有两处。UA 的原理在于：UAC/UAS 是一次事务中的角色，不是设备类型；同一台 UA 在不同事务里角色相反；UA 的实现要求是：代码里把「客户端逻辑」和「服务端逻辑」都实现，用事务角色分派而不是用设备型号分派。两处都得按同一套判定来实现。

顺着报文走一遍：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；收到 480 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

ICMP 错误中，主机、网络、端口、协议不可达与参数问题应通知发送失败；源抑制与 TTL 超限错误应当被忽略。把这些映射到代码里，还要记得把 UAC 写死成「主叫」会导致被叫侧发起 BYE/re-INVITE 时状态错乱。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在Mutual 认证、Problems 含义的 SIPS的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Mutual 认证、Problems 含义的 SIPS核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在Mutual 认证、Problems 含义的 SIPS上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 9.2.3 规范性要求的规则与判定

讨论规范性要求、通用用户代理行为时，UAC 不得以字符串相等替代结构化比较。sips 的原理在于：代理不得使用最后一跳例外，任何情况下不得降格或升格方案；它不等同端到端加密，也不等同身份可信。

真正容易出错的有两处。sips 的实现要求是：注册、对话内 URI、派生对话与 GRUU 的传播规则按现行规则处理；把它理解成端到端加密，是 SIP 安全部署里最顽固的误解。两处都得按同一套判定来实现。

顺着报文走一遍：收到 416 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 480 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

UAC 的语义是：所有请求都由某个 UAC 生成；它负责构造必备头字段、发送请求、处理响应与 3xx 重定向。把这些映射到代码里，还要记得就规范性要求、通用用户代理行为而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在规范性要求、通用用户代理行为的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合规范性要求、通用用户代理行为核对：收到 416 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在规范性要求、通用用户代理行为上，收到 416 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

### 9.3 传输协议与 Via 参数

UDP 适用于小报文与低时延，但大报文需考虑分片与重传语义；TCP／TLS 提供有序字节流，SCTP 提供多流与消息边界。Via 中的传输参数须与实际使用的协议一致。
请求经过地址转换后，源地址与端口与 Via 中声明的不一致：接收方补写 received 参数记录实际源地址，并按 rport 机制把响应送回实际源端口，而非 sent-by 端口。

| 参数或字段 | 含义 |
| --- | --- |
| transport | Via 中记录实际承载，UDP、TCP、TLS、SCTP |
| received | 请求实际来源 IP，与发送地址不一致时由下一跳补入 |
| rport | 请求方要求把响应发回实际源端口 |
| branch | 事务匹配主键，以 z9hG4bK 开头 |
| maddr 与 ttl | 多播相关参数，按现行规则处理 |

```mermaid
flowchart LR
    A["Via"] --> B["transport 记录承载"]
    A --> C["branch 事务主键"]
    A --> D["received 记录实际来源 IP"]
    A --> E["rport 记录实际源端口"]
```

#### 9.3.1 SIPS Dialog的语义与实现

顺着传输、连接与网络环境往下，SIPS Dialog、Alice Calls Bobs SIPS AOR这一段要讲清楚的是：UAC 须按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。To 的原理在于：To tag 是区分分叉分支与建立对话的关键。

顺着SIPS Dialog、Alice Calls Bobs SIPS AOR往下，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。

把这条放到一次呼叫里看：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

实现上，Request-URI 的语义是：初始请求常为 AOR；对话内请求改为远端目标 Contact；Route 存在时下一跳由 Route 决定；就SIPS Dialog、Alice Calls Bobs SIPS AOR而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
INVITE sips:bob@example.com SIP/2.0
Via: SIP/2.0/TLS alice-1.example.net:5061;branch=z9hG4bKprout
Max-Forwards: 70
To: Bob <sips:bob@example.com>
From: Alice <sips:alice@example.net>;tag=8675309
Call-ID: lzksjf8723k@sodk6587
CSeq: 1 INVITE
Route: <sips:proxya.example.net;lr>
Contact: <sips:alice@alice-1.example.net>
Content-Type: application/sdp
Content-Length: {as per SDP}
{SDP not shown}
```

- SIPS Dialog、Alice Calls Bobs SIPS AOR这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合SIPS Dialog、Alice Calls Bobs SIPS AOR核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在SIPS Dialog、Alice Calls Bobs SIPS AOR上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 9.3.2 GRUU的语义与实现

讨论GRUU时，注册器须按逐跳或端到端保护边界处理该字段。AOR 的原理在于：它是「找人」用的地址，不指向具体设备；设备地址是 Contact。

真正容易出错的有两处。AOR 的实现要求是：REGISTER 的 To 就是待注册的 AOR，Request-URI 指向 registrar 所在域；把 AOR 直接当设备地址发请求，在注册/移动/多设备场景必然失败。两处都得按同一套判定来实现。

顺着报文走一遍：在GRUU上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

GRUU 的语义是：让「找某个设备实例」不必依赖会变化的 Contact 地址。把这些映射到代码里，还要记得就GRUU而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- GRUU这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合GRUU核对：GRUU 的语义是：让「找某个设备实例」不必依赖会变化的 Contact 地址。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 9.3.3 注册器行为的构造与处理

讨论注册器行为、代理行为时，Redirect Server 的原理在于：把路由决策交回主叫，服务器侧更轻，也便于做号码变换类业务。Redirect Server 的实现要求是：3xx 的 Contact 列出候选目标；UAC 重新构造请求并递归限制。

真正容易出错的有两处。把 3xx 当 4xx 直接失败，或无限跟随重定向，都会造成呼叫不通或环路；SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。两处都得按同一套判定来实现。

顺着报文走一遍：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 480 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

就注册器行为、代理行为而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。把这些映射到代码里，还要记得注册器行为、代理行为的判定结果只由传输层产生一次，传输层不再重复补偿。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 注册器行为、代理行为的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合注册器行为、代理行为核对：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在注册器行为、代理行为上，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 9.3.4 Bob Registers His Contacts的语义与实现

顺着传输、连接与网络环境往下，Bob Registers His Contacts、Alice Calls Bobs SIP AOR Using TCP这一段要讲清楚的是：SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通。

顺着Bob Registers His Contacts、Alice Calls Bobs SIP AOR Using TCP往下，典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」；SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

实现上，就Bob Registers His Contacts、Alice Calls Bobs SIP AOR Using TCP而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；Bob Registers His Contacts、Alice Calls Bobs SIP AOR Using TCP的判定结果只由传输层产生一次，事务用户层不再重复补偿。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
REGISTER sip:pb.example.com SIP/2.0
Via: SIP/2.0/TCP bobpc.example.com:5060;branch=z9hG4bKnashds
Max-Forwards: 70
To: Bob <sip:bob@example.com>
From: Bob <sip:bob@example.com>;tag=456248
Call-ID: 843817637684230@998sdasdh09
CSeq: 1826 REGISTER
Supported: path, outbound
Route: <sip:eb.example.com;lr>
Contact: <sip:bob@bobpc.example.com>
;+sip.instance="<urn:uuid:0C67446E-F1A1-11D9-94D3-000A95A0E128>"
;reg-id=1
```

- Bob Registers His Contacts、Alice Calls Bobs SIP AOR Using TCP这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Bob Registers His Contacts、Alice Calls Bobs SIP AOR Using TCP核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Bob Registers His Contacts、Alice Calls Bobs SIP AOR Using TCP上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

### 9.4 地址转换与连接复用

服务器主动回连用户代理在多数部署中不可行。现行方案由用户代理建立并保活到边缘代理的连接，注册器把绑定关联到具体流，入向请求沿流投递。
CRLF 保活用于维持 TCP／TLS 连接与地址映射，STUN 保活用于维持 UDP 映射；间隔须小于映射老化时间。流失效后重新注册与重连，边缘代理不得继续向失效流投递。
该机制与常规注册并存：位置服务仍以 AOR→Contact 为核心，流只解决「绑定映射到哪条连接」的问题。

| 机制 | 作用 |
| --- | --- |
| received 与 rport | 让响应回到 NAT 后的实际地址与端口 |
| 连接复用 | 同一连接承载多个事务，靠 branch 区分 |
| 保活 | 双 CRLF 与 CRLF 两类保活，维持流与 NAT 映射 |
| outbound 与 Path | 注册路径上记录流，入向请求沿流回到 UA |

```mermaid
flowchart TD
    A["NAT 后 UA"] --> B["边缘代理补 received 与 rport"]
    B --> C["响应回到实际地址与端口"]
    C --> D["同一连接承载多事务"]
    D --> E["按 branch 区分"]
```

#### 9.4.1 致谢的机制与边界

读传输、连接与网络环境的规范文档时，要分清「本规范规定了什么」与「本规范引用了什么」，前者可落成代码分支，后者须回到被引用的规范核对。SIPS 的原理在于：它给出的是逐跳安全意图，而不是「从主叫到被叫全程端到端加密」的保证。

放在传输、连接与网络环境里，SIPS 的实现要求是：澄清了语义、注册/对话内传播与逐跳检测； 约束 TLS 版本；把 sips: 写成 sip: 却以为仍然全程加密，是部署中最常见的误解。这两处都不能靠对端容错来兜底。

到了实际流程中，读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

就致谢、参考文献而言，实现上要记住两点。就致谢、参考文献而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；致谢、参考文献的判定结果只由传输层产生一次，事务用户层不再重复补偿。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读致谢、参考文献的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合致谢、参考文献核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 9.4.2 规范性参考文献的构造与处理

传输、连接与网络环境涉及的规范文档由范围与术语、规范性引用、机制定义、安全考量、注册项考量、致谢与参考文献构成，机制性规则已并入本书对应知识点。To 的原理在于：To tag 是区分分叉分支与建立对话的关键。

再往下看，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

规范性参考文献、资料性参考文献映射到代码里，Record-Route 的语义是：它解决「初始 INVITE 经过代理，但 BYE/re-INVITE 不该再走一次位置服务」的问题；就规范性参考文献、资料性参考文献而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 规范性参考文献、资料性参考文献的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合规范性参考文献、资料性参考文献核对：收到 380 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。
- 在规范性参考文献、资料性参考文献上，收到 380 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。

---

#### 9.4.3 Further 考量的状态与约束

在传输、连接与网络环境中，SIPS 的原理在于：它给出的是逐跳安全意图，而不是「从主叫到被叫全程端到端加密」的保证。SIPS 的实现要求是：澄清了语义、注册/对话内传播与逐跳检测； 约束 TLS 版本，这也是 Further 考量、注册项考量要处理的。

放在传输、连接与网络环境里，把 sips: 写成 sip: 却以为仍然全程加密，是部署中最常见的误解；TLS 的语义是：它是 sips: 与 transport=tls 的基础，但只保护链路，不保护端到端消息体。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 380 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发；解析Further 考量、注册项考量的报文时须先展开续折行，避免引号内逗号被误拆。

就Further 考量、注册项考量而言，实现上要记住两点。就Further 考量、注册项考量而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；Further 考量、注册项考量的判定结果只由传输层产生一次，传输层不再重复补偿。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 就Further 考量、注册项考量而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合Further 考量、注册项考量核对：收到 380 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。
- 在Further 考量、注册项考量上，收到 380 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。

---

### 9.5 逐跳安全的语义

sips: 表示请求路径上每一跳都使用 TLS，按现行规则包括最后一跳；代理不得使用最后一跳例外，任何情况下不得把 sips: 降格为 sip: 或反向升格。它不等同于端到端加密，也不等同于身份可信。
sip: 加 transport=tls 只指定该跳使用 TLS，不对后续跳作任何承诺；TLS 型 Via 参数同理。注册、对话内请求、派生对话与全局可路由 URI 的传播各有规则，安全标记不得在中途丢失或被凭空添加。
逐跳安全性检测须结合证书身份校验：握手只证明对端持有私钥，还需证明该证书能代表目标 SIP 域。

| 机制 | 保护范围 | 局限 |
| --- | --- | --- |
| SIPS URI | 从 UAC 到被叫域的每一跳均使用 TLS | 不等同端到端加密，也不等同身份可信 |
| TLS | 相邻两跳之间的链路 | 中间代理仍可读取明文 |
| S/MIME | 端到端的消息体 | 头字段仍以明文传递 |

```mermaid
flowchart LR
    A["sips: URI"] --> B["每一跳 TLS"]
    B --> C["最后一跳也须 TLS"]
    C --> D["不等同端到端加密"]
    D --> E["不等同身份可信"]
```

任何情况下不得把 sips: 降格为 sip:，也不得使用 transport=tls 参数；做不到逐跳 TLS 时回 480 或 400。

#### 9.5.1 检测的逐跳安全的机制与边界

检测的逐跳安全放在传输、连接与网络环境里看，sips 的原理在于：代理不得使用最后一跳例外，任何情况下不得降格或升格方案；它不等同端到端加密，也不等同身份可信。sips 的实现要求是：注册、对话内 URI、派生对话与 GRUU 的传播规则按现行规则处理。

在检测的逐跳安全这一节，把它理解成端到端加密，是 SIP 安全部署里最顽固的误解；UAS 的语义是：它按「方法→头字段→内容→扩展→业务→响应」的固定顺序处理，保证错误响应码可预期。两处指向的是同一个层间约定。

一次典型的流程里，在检测的逐跳安全上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。就检测的逐跳安全而言，标识字段（From/To tag、Call-ID、CSeq、branch）在请求与响应中保持一致，重传时复用同一组值；检测的逐跳安全的判定结果只由传输层产生一次，业务层不再重复补偿。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读检测的逐跳安全的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合检测的逐跳安全核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 9.6 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**传输层与分帧：长连接上最容易写错的一行代码**

```text
buf += recv
while True:
if b'\r\n\r\n' not in buf: break
head, rest = split_header(buf)
n = content_length(head) # 字节数
if len(rest) < n: break # 等更多数据
body, buf = rest[:n], rest[n:] # 余字节留给下一条
dispatch(build_message(head, body))
```

**NAT 与 Outbound： 把「回连」改成「保活」**

```text
UA --(TLS flow, 由 UA 发起)--> 边缘代理 --> 注册器
^ CRLF / STUN keep-alive ^
注册器绑定: AOR -> Contact + instance-id + reg-id + ob + Path(flow)
来电: 注册器按 Path 沿原 flow 回送，不反向新建连接
```

```mermaid
flowchart TD
    A["字节到达"] --> B{"是否面向流"}
    B -->|是| C["按 Content-Length 切出完整消息"]
    B -->|否| D["单个数据报即一条消息"]
    C --> E["忽略起始行前的 CRLF"]
    E --> F["超出体尾的字节丢弃"]
    F --> G["未收满即断包视为错误"]
    D --> G
```

### 9.7 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **TCP**：面向流的传输，SIP 可在其上承载多条消息。
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **Transaction**：事务，一个请求加所有响应（及相应 ACK）的可靠交付单元，跳-by-跳存在。 （中文：事务）
- **received**：Via 的 received 参数，记录请求实际来源 IP。
- **Timer C**：代理侧 INVITE 事务的「继续等待」定时器，必须大于 3 分钟。
- **UDP**：无连接传输，SIP 默认支持的承载之一。
- **Via**：Via 记录请求经过的路径，并承载事务 branch 参数。 （中文：经由）
- **Path**：注册时记录 REGISTER 经过的中间代理，供后续请求沿原路返回。
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **Stateful Proxy**：有状态代理，为每个请求/分支保存事务状态。
- **handling**：Content-Disposition 的参数，取值 optional 或 required，决定分部可否忽略。
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **Session**：会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话）
- **SCTP**：SCTP，消息边界保留的传输协议，SIP 可承载其上。
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **Content-Length**：Content-Length 头字段，给出消息体的字节数。
- **sips**：sips: URI 方案，表达请求路径上每一跳使用 TLS。 （中文：安全的 SIP URI 方案）
- **SIPS**：sips: URI 方案，表达请求路径上每一跳都应使用 TLS。 （中文：安全的 SIP URI 方案）
- **TLS**：TLS 为 SIP 提供逐跳机密性与服务器/域认证。 （中文：传输层安全）
- **UA**：User Agent，SIP 端点，既能发起请求也能接收请求。 （中文：用户代理）
- **SIPS URI 语义**：澄清 sips: URI 方案的使用并做规范性修改。
- **Outbound**：由 UA 发起并维持到代理或注册器的连接，供后续请求复用。 （中文：客户端发起连接机制）
- **UAS**：User Agent Server，接收请求、校验并生成响应的逻辑角色。 （中文：用户代理服务器）

### 9.8 本章小结

传输层解决「消息怎么送、响应怎么回」，但不解释消息的业务含义。地址转换环境下，逐跳参数与流保活共同保证响应可达；sips: 与 transport=tls 的差异则决定了安全承诺的范围。
传输、连接与网络环境宜按规则、流程与报文三层推进：先弄清规则怎么运转、注意点在哪，再看触发条件与状态释放时机，最后用报文核对字段归属。

**本章知识结构**

```mermaid
flowchart TD
    A["发送与接收"] --> B["分帧与长连接"]
    B --> C["传输协议与 Via"]
    C --> D["地址转换与连接复用"]
    D --> E["逐跳安全语义"]
```

**本章习题**

1. received 与 rport 分别解决什么问题？为何响应不能只按 sent-by 回送？
2. 长连接上按读事件分帧会产生哪两类错误？
3. sips: 是否等价于「端到端加密」？说明其与 transport=tls 的差别。

---

## 第10章 安全与认证

**本章提要**：本章按同类讲解威胁模型、摘要认证、令牌授权、逐跳传输安全与端到端保护。

**学习目标**：掌握 401 与 407 两条认证线及其参数语义；理解算法升级、多挑战与第三方令牌的处理；能够说明逐跳保护与端到端保护的能力边界。

**组织方式**：第 10 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 10.1 | 威胁模型 | 8 |
| 10.2 | 摘要认证 | 8 |
| 10.3 | 多挑战与第三方令牌 | 8 |
| 10.4 | 逐跳传输安全 | 10 |
| 10.5 | 端到端保护 | 9 |
| 10.6 | 隐私与局限 | 3 |
| 10.7 | 形式化描述与状态图 | — |
| 10.8 | 本章术语精解 | — |
| 10.9 | 本章小结 | — |

> 挑战应答、逐跳 TLS 与端到端保护

```mermaid
sequenceDiagram
    participant U as UAC
    participant S as UAS 或代理
    U->>S: 请求
    S-->>U: 401 带 WWW-Authenticate 或 407 带 Proxy-Authenticate
    U->>U: 选最强共同算法并计算响应值
    U->>S: 重发请求 带 Authorization 或 Proxy-Authorization 且 CSeq 递增
    S-->>U: 200 OK
```

### 10.1 威胁模型

典型威胁包括：注册劫持（篡改绑定把来电引向攻击者）、假冒服务器（诱导用户代理向伪注册器或伪代理注册）、篡改消息体（改动会话描述中的媒体地址）、拆会话（伪造 BYE 或 CANCEL）、拒绝服务与放大攻击（利用分叉制造代理间洪泛）。
防护按层次配置：绑定更新须认证，服务器身份须校验，消息体可端到端保护，会话终止请求须校验来源，分叉扇出须限制。

| 威胁 | 防护机制 | 落点 |
| --- | --- | --- |
| 注册劫持 | 摘要认证与绑定校验 | 10.2 / 第 04 章 |
| 冒充与篡改 | 逐跳 TLS 与域证书校验 | 10.4 |
| 消息体泄露与伪造 | S/MIME 签名与加密 | 10.5 |
| 重放 | nonce、qop、nc 与 cnonce | 10.2 |
| 隐私泄露 | Privacy 与身份断言头字段 | 10.6 |

```mermaid
flowchart TD
    A["威胁"] --> B["注册劫持 摘要认证"]
    A --> C["窃听与篡改 TLS"]
    A --> D["消息体伪造 S/MIME"]
    A --> E["重放 nonce 与 qop"]
    A --> F["隐私泄露 Privacy"]
```

#### 10.1.1 使用的 HTTP 认证的构造与处理

顺着安全与认证往下，使用的 HTTP 认证、User-to-User 认证这一段要讲清楚的是：realm 界定凭据适用范围；按 realm 缓存凭据，不得只按域名缓存。SIP 没有规范根 URL 的概念，保护域仅由 realm 字符串定义；realm 必须全局唯一，宜包含主机名或域名，并应呈现为可渲染给用户的人类可读标识。

顺着使用的 HTTP 认证、User-to-User 认证往下，Proxy-to-User 认证对应 407：代理发 Proxy-Authenticate，UAC 用 Proxy-Authorization 应答，作用范围是逐跳；它可与 401 挑战同时出现，UAC 要分别处理，不能用 Authorization 去应答 407。

把这条放到一次呼叫里看：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

实现上，ACK 与 CANCEL 都不得被挑战：ACK 必须复制对应 INVITE 中出现的所有 Authorization 与 Proxy-Authorization 值，CANCEL 则因为无法重新提交而不能被挑战；UAC 在收到 401 或 407 后携带凭证重新提交请求时，必须像发送更新请求那样把 CSeq 递增；不得用刚被拒绝的凭证重试，但 nonce 为 stale 时仍可重试。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 使用的 HTTP 认证、User-to-User 认证的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合使用的 HTTP 认证、User-to-User 认证核对字段归属：Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在使用的 HTTP 认证、User-to-User 认证上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 10.1.2 框架的规则与判定

讨论框架、Digest 认证方案时，本节给出认证框架总览：服务器用挑战（challenge）要求凭据，UAC 在重发的请求里携带凭据（credentials）。代理不得向 Proxy-Authorization 添加值，否则它自行重新提交请求就要递增 CSeq，会导致提交原始请求的 UAC 因 CSeq 不同而丢弃来自 UAS 的响应。

真正容易出错的有两处。401 与 407 是两类挑战，分别对应 WWW-Authenticate / Proxy-Authenticate；挑战不是失败响应，而是「请带凭据重来」；认证只证明「你是谁」，授权策略由服务器侧决定；两者不得混为一谈。两处都得按同一套判定来实现。

顺着报文走一遍：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

分叉代理必须把各分支响应中收到的每一个 WWW-Authenticate 与 Proxy-Authenticate 值放入发给 UA 的单个响应中；来自同一下游代理的多个值须保持顺序。把这些映射到代码里，还要记得Digest 的 uri 参数必须用引号包围；当实体体为空时，A2 计算中的实体体哈希取空串的哈希，算法为 SHA-256 时取该算法对空串的摘要值。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.com SIP/2.0
Authorization: Digest realm="biloxi.com", <...>
Generally, SIP authentication is meaningful for a specific realm, a
protection domain. Thus, for Digest authentication, each such
protection domain has its own set of usernames and passwords. If a
server does not require authentication for a particular request, it
MAY accept a default username, "anonymous", which has no password
(password of ""). Similarly, UACs representing many users, such as
PSTN gateways, MAY have their own device-specific username and
password, rather than accounts for particular users, for their realm.
```

- 在框架、Digest 认证方案的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合框架、Digest 认证方案核对字段归属：Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在框架、Digest 认证方案上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 10.1.3 S/MIME的构造与处理

顺着安全与认证往下，S/MIME、S/MIME 证书这一段要讲清楚的是：更新 S/MIME 加密套件为 AES， 细化 MESSAGE/MSRP 场景的证书处理， 处理的是 TLS 域证书而非本节的用户证书。UAS 必须始终在 WWW-Authenticate 与 Proxy-Authenticate 中发送 qop；客户端在挑战中收到 qop 就必须在随后的授权头部字段中发送 qop，未指定 qop 时默认按 auth 处理。

顺着S/MIME、S/MIME 证书往下，本节讨论 S/MIME 证书：端到端签名/加密依赖终端证书，与 TLS 链路证书、域证书是不同用途；证书需要能把 SIP 身份与公钥绑定；校验失败时不应「降级为明文继续处理」。

把这条放到一次呼叫里看：收到 493 表示端到端加密体无法解密；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

实现上，algorithm 参数允许使用 IANA 注册表中的任何算法，包括 SHA-256 与 SHA-512-256；SHA-256 的摘要表示为 64 个十六进制字符，MD5 仅为向后兼容保留但不宜使用；UAS 可用同一 realm 的多个 WWW-Authenticate 挑战，但每一个都必须使用不同的摘要算法，并须按期望被使用的优先顺序加入响应；客户端默认取它所支持的最顶端那个。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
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
Content-Disposition: attachment; filename=smime.p7m
handling=required
```

- S/MIME、S/MIME 证书的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合S/MIME、S/MIME 证书核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在S/MIME、S/MIME 证书上，收到 493 表示端到端加密体无法解密。

---

#### 10.1.4 SIP 头 Privacy 与 Integrit的构造与处理

讨论SIP 头 Privacy 与 Integrity using S/MIME: Tunneling SIP、Integrity 与 Confidentiality Properties的 SIP Headers时，它解决特定隐私需求，不是 SIP 安全的默认方案。第三方令牌认证用 Bearer 方案：401/407 中以 https URI 给出 authz_server，并可用 scope 指示最小权限；UAC 必须把该 AS 与本机配置的受信任 AS 列表比对。

真正容易出错的有两处。tunneling SIP：把整条 SIP 消息封装进消息体，以在有限范围内保护头字段；代价是中间代理无法读被封装的头字段，路由与策略能力受限。两处都得按同一套判定来实现。

顺着报文走一遍：收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

由于 TLS 在 SIP 信令上只提供逐跳保护，SIP 请求中携带 access token 时必须使用加密 JWT 来编码与保护，除非有其他能保证只有授权 SIP 服务器可访问该令牌的机制。把这些映射到代码里，还要记得域证书匹配取 SIP AUS 的域部分，与证书 subjectAltName 中 URI 类型、scheme 为 sip 且无 userinfo 的 hostpart 比较；无此类身份时才回退 DNS 类型，完全没有 subjectAltName 才允许看 CN。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
To: Bob <sip:bob@biloxi.com>
From: Alice <sip:alice@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Max-Forwards: 70
Date: Thu, 21 Feb 2002 13:02:03 GMT
Contact: <sip:alice@pc33.atlanta.com>
Content-Type: multipart/signed;
protocol="application/pkcs7-signature";
micalg=sha1; boundary=boundary42
```

- SIP 头 Privacy 与 Integrity using S/MIME: Tunneling SIP、Integrity 与 Confidentiality Properties的 SIP Headers的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合SIP 头 Privacy 与 Integrity using S/MIME: Tunneling SIP、Integrity 与 Confidentiality Properties的 SIP Headers核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在SIP 头 Privacy 与 Integrity using S/MIME: Tunneling SIP、Integrity 与 Confidentiality Properties的 SIP Headers上，收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 10.1.5 Tunneling Encryption的构造与处理

顺着安全与认证往下，Tunneling Encryption、要求实现者的 SIP这一段要讲清楚的是：TLS 的原理在于：它是 sips: 与 transport=tls 的基础，但只保护链路，不保护端到端消息体。域身份比较只比较 DNS 名成分，大小写不敏感且必须整体匹配；不得匹配后缀，也不得匹配任何形式的通配符。

顺着Tunneling Encryption、要求实现者的 SIP往下，TLS 的实现要求是：证书校验；版本基线（不得使用 TLS 1.0/1.1）；把 TLS 当成「端到端加密」，会误判经过代理时头字段与体的暴露范围。

把这条放到一次呼叫里看：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析Tunneling Encryption、要求实现者的 SIP的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，Digest 认证的是请求而不是连接：把「某请求通过 Digest 认证」外推为「该连接已被认证」是一条危险政策，TLS 认证的是域而不是用户；安全威胁包括注册劫持、冒充服务器、篡改消息体、拆除会话与拒绝服务放大；注册劫持源于 From 可被任意修改，而拆除会话的对策是确认 BYE 来自建立对话的同一方。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.com;branch=z9hG4bKnashds8
To: Bob <sip:bob@biloxi.com>
From: Anonymous <sip:anonymous@atlanta.com>;tag=1928301774
Call-ID: a84b4c76e66710
CSeq: 314159 INVITE
Max-Forwards: 70
Date: Thu, 21 Feb 2002 13:02:03 GMT
Contact: <sip:pc33.atlanta.com>
Content-Type: multipart/signed;
protocol="application/pkcs7-signature";
micalg=sha1; boundary=boundary42
```

- Tunneling Encryption、要求实现者的 SIP的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合Tunneling Encryption、要求实现者的 SIP核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.1.6 安全 考量: 威胁模型与安全使用宜的机制与边界

在安全与认证中，防护要分层：TLS、认证、S/MIME、环路/扇出限制、速率限制。UA 与代理服务器应当只用单个 401 或 407 挑战可疑请求并放弃正常的响应重传算法，对未认证请求表现得像无状态，以免重传挑战被利用来放大流量，这也是安全考量: 威胁模型与安全使用宜、安全机制要处理的。

这里要注意两点。/ 现行规则分别补强了不同环节；威胁模型覆盖注册劫持、伪造请求、响应注入、放大攻击、窃听与拒绝服务。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在安全考量: 威胁模型与安全使用宜、安全机制上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。S/MIME 用 CMS 分离签名与 multipart/signed 保护消息体，也可用 message/sip 隧道为头部字段提供完整性；可端到端保护信息，但无法保护代理必须查看的路由字段；使用 S/MIME 隧道时可被代理合法修改的字段包括 Request-URI、Via、Record-Route、Route、Max-Forwards 与 Proxy-Authorization；To、From、Call-ID、CSeq 与 Contact 必须保留明文。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读安全考量: 威胁模型与安全使用宜、安全机制的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合安全考量: 威胁模型与安全使用宜、安全机制核对：SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。
- / 现行规则分别补强了不同环节。

---

#### 10.1.7 注册 Hijacking的机制与边界

在安全与认证中，tag 的原理在于：它让同一 AOR 下的多个对话、以及分叉产生的多个 2xx 可区分。S/MIME 实现必须至少支持 RSA 签名、SHA1 摘要与 AES 加密（128 位强制、192 与 256 位宜），并必须使用 8 位二进制 Content-Transfer-Encoding；3DES、DH 与 DSS 在 SIP profile 中仅宜不强制，这也是注册 Hijacking、Impersonating 服务端要处理的。

这里要注意两点。tag 的实现要求是：与 Call-ID 组成 dialog ID；生成需不可预测，且在同一对话内保持不变；分叉时所有分支共用同一个 To tag，会让 UAC 把多个 2xx 误判为同一对话。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 301 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发；解析注册 Hijacking、Impersonating 服务端的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。收到用接收方不知道的公钥加密的 S/MIME 体时，必须以 493 Undecipherable 拒绝，并在 certs-only 的 MIME 体中带上应答方的有效证书；Digest 认证只提供消息认证与重放保护，不提供消息完整性或机密性；要防主动攻击者修改 SIP 请求与响应，必须采取超出 Digest 之上的额外保护措施。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读注册 Hijacking、Impersonating 服务端的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合注册 Hijacking、Impersonating 服务端核对：收到 301 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。
- 在注册 Hijacking、Impersonating 服务端上，收到 301 属重定向，Contact 给出新目标，由主叫重新发起请求，重定向服务器不代为转发。

---

#### 10.1.8 Denial的服务与放大的流程与条件

在安全与认证中，实现方宜按对应挑战方与凭据字段完成认证。Basic 认证已被弃用：服务器不得接受使用 Basic 授权方案的凭证，也不得用 Basic 挑战客户端，这是相对早期规范的变更，这也是 Denial的服务与放大、SIPS URI 方案要处理的。

放在安全与认证里，Registrar 的原理在于：它让「一个逻辑身份」对应「当前可达的一个或多个设备地址」；Registrar 的实现要求是：处理前必须鉴权；成功后在 200 OK 里列出当前绑定及剩余有效期。这两处都不能靠对端容错来兜底。

到了实际流程中，在Denial的服务与放大、SIPS URI 方案上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就Denial的服务与放大、SIPS URI 方案而言，实现上要记住两点。UAS 与注册器用 401 挑战 UAC 身份，代理不得使用 401 而必须改用 407；401 响应必须包含 WWW-Authenticate，407 必须包含 Proxy-Authenticate；SIP 没有规范根 URL 的概念，保护域仅由 realm 字符串定义；realm 必须全局唯一，宜包含主机名或域名，并应呈现为可渲染给用户的人类可读标识。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 看Denial的服务与放大、SIPS URI 方案的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Denial的服务与放大、SIPS URI 方案核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 10.2 摘要认证

认证沿用 HTTP 质询—应答框架，但分为两条不能串台的线：用户代理或注册器以 401 挑战，凭据放入 Authorization；代理以 407 挑战，凭据放入 Proxy-Authorization。响应码与头字段错配会导致循环挑战。
质询参数包括 realm、nonce、qop、opaque 与 algorithm；应答参数包括 username、realm、nonce、uri、response、nc、cnonce、qop 与 algorithm。nonce 防重放，nc 与 cnonce 支持一次性计数，qop 决定摘要计算范围。
算法已由早期单一摘要算法升级为可协商的强哈希算法族：实现须支持 SHA-256 与 SHA-512-256 一类算法，并在质询中按优先级列出；对端选择双方均支持的最强算法。以固定算法字符串硬编码的实现无法完成算法升级。
认证成功后可由 Authentication-Info 携带 nextnonce 与 rspauth，用于后续请求的预认证与双向确认。

| 对比项 | 401 | 407 |
| --- | --- | --- |
| 挑战方 | UAS 或注册器 | 代理 |
| 挑战头字段 | WWW-Authenticate | Proxy-Authenticate |
| 应答头字段 | Authorization | Proxy-Authorization |
| 是否最终失败 | 否 | 否 |

```mermaid
flowchart TD
    A["收到挑战"] --> B["按 realm 与 algorithm 选择最强共同算法"]
    B --> C["计算 nonce qop nc cnonce 与 response"]
    C --> D["写入凭据并重发请求 CSeq 递增"]
    D --> E["可携带 Authentication-Info 完成双向确认"]
```

Basic 不得接受或请求；qop 服务器必须发送、客户端收到必须回；ACK 与 CANCEL 不得挑战。

#### 10.2.1 Interdomain 请求的流程与条件

在安全与认证中，代理可按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。ACK 与 CANCEL 都不得被挑战：ACK 必须复制对应 INVITE 中出现的所有 Authorization 与 Proxy-Authorization 值，CANCEL 则因为无法重新提交而不能被挑战，这也是 Interdomain 请求、Peer-to-Peer 请求要处理的。

这里要注意两点。Outbound 的原理在于：解决 NAT/防火墙下服务器无法主动回连 UA 的现实问题；Outbound 的实现要求是：依赖 instance-id、reg-id、ob 参数、Path 与 flow 保活。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；解析Interdomain 请求、Peer-to-Peer 请求的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。UAC 在收到 401 或 407 后携带凭证重新提交请求时，必须像发送更新请求那样把 CSeq 递增；不得用刚被拒绝的凭证重试，但 nonce 为 stale 时仍可重试；代理不得向 Proxy-Authorization 添加值，否则它自行重新提交请求就要递增 CSeq，会导致提交原始请求的 UAC 因 CSeq 不同而丢弃来自 UAS 的响应。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 看Interdomain 请求、Peer-to-Peer 请求的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Interdomain 请求、Peer-to-Peer 请求核对：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。
- 在Interdomain 请求、Peer-to-Peer 请求上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 10.2.2 DoS Protection的状态与约束

DoS Protection、Limitations放在安全与认证里看，代理宜按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。分叉代理必须把各分支响应中收到的每一个 WWW-Authenticate 与 Proxy-Authenticate 值放入发给 UA 的单个响应中；来自同一下游代理的多个值须保持顺序。

在DoS Protection、Limitations这一节，Session 的原理在于：SIP 只负责协商与生命周期，媒体本身走独立通道；Session 的实现要求是：offer/answer 放在 INVITE/2xx（或相应扩展）消息体里；本书不展开 SDP 完整规范。两处指向的是同一个层间约定。

一次典型的流程里，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；收到 407 是代理的挑战，凭据写入 Proxy-Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

映射到解析器或状态机上，有两点要记住。Digest 的 uri 参数必须用引号包围；当实体体为空时，A2 计算中的实体体哈希取空串的哈希，算法为 SHA-256 时取该算法对空串的摘要值；UAS 必须始终在 WWW-Authenticate 与 Proxy-Authenticate 中发送 qop；客户端在挑战中收到 qop 就必须在随后的授权头部字段中发送 qop，未指定 qop 时默认按 auth 处理。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就DoS Protection、Limitations而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合DoS Protection、Limitations核对：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。
- 在DoS Protection、Limitations上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 10.2.3 TLS的语义与实现

讨论TLS、SIPS URI时，实现方可先完成该项校验，再进入下一处理阶段。algorithm 参数允许使用 IANA 注册表中的任何算法，包括 SHA-256 与 SHA-512-256；SHA-256 的摘要表示为 64 个十六进制字符，MD5 仅为向后兼容保留但不宜使用。

再往下看，To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：在TLS、SIPS URI上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

TLS、SIPS URI映射到代码里，UAS 可用同一 realm 的多个 WWW-Authenticate 挑战，但每一个都必须使用不同的摘要算法，并须按期望被使用的优先顺序加入响应；客户端默认取它所支持的最顶端那个；第三方令牌认证用 Bearer 方案：401/407 中以 https URI 给出 authz_server，并可用 scope 指示最小权限；UAC 必须把该 AS 与本机配置的受信任 AS 列表比对。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- TLS、SIPS URI这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合TLS、SIPS URI核对：TLS 的语义是：它是 sips: 与 transport=tls 的基础，但只保护链路，不保护端到端消息体。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.2.4 S/MIME 加密套件要求 SIP的状态与约束

S/MIME 加密套件要求 SIP、术语放在安全与认证里看，实现方须按逐跳或端到端保护边界处理该字段。由于 TLS 在 SIP 信令上只提供逐跳保护，SIP 请求中携带 access token 时必须使用加密 JWT 来编码与保护，除非有其他能保证只有授权 SIP 服务器可访问该令牌的机制。

在S/MIME 加密套件要求 SIP、术语这一节，的原理在于：算法强度是端到端保护是否有效的前提，过时的算法等于没保护；的实现要求是：改的是密码套件要求，不改 SIP 消息语法与事务行为。两处指向的是同一个层间约定。

一次典型的流程里，在S/MIME 加密套件要求 SIP、术语上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。域证书匹配取 SIP AUS 的域部分，与证书 subjectAltName 中 URI 类型、scheme 为 sip 且无 userinfo 的 hostpart 比较；无此类身份时才回退 DNS 类型，完全没有 subjectAltName 才允许看 CN；域身份比较只比较 DNS 名成分，大小写不敏感且必须整体匹配；不得匹配后缀，也不得匹配任何形式的通配符。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就S/MIME 加密套件要求 SIP、术语而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合S/MIME 加密套件要求 SIP、术语核对：S/MIME 的语义是：提供逐跳 TLS 之外的端到端认证、完整性与机密性。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.2.5 规范性参考文献的流程与条件

在安全与认证中，CMS 的原理在于：把签名、加密、证书信息结构化地装进消息体。Digest 认证的是请求而不是连接：把「某请求通过 Digest 认证」外推为「该连接已被认证」是一条危险政策，TLS 认证的是域而不是用户，这也是规范性参考文献、资料性参考文献要处理的。

这里要注意两点。CMS 的实现要求是：体类型与处置由 Content-Type / Content-Disposition 指示；把 CMS 结构与 SIP 头字段混在一层解析，会得到无法验证的签名。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在规范性参考文献、资料性参考文献上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。安全威胁包括注册劫持、冒充服务器、篡改消息体、拆除会话与拒绝服务放大；注册劫持源于 From 可被任意修改，而拆除会话的对策是确认 BYE 来自建立对话的同一方；UA 与代理服务器应当只用单个 401 或 407 挑战可疑请求并放弃正常的响应重传算法，对未认证请求表现得像无状态，以免重传挑战被利用来放大流量。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 看规范性参考文献、资料性参考文献的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合规范性参考文献、资料性参考文献核对：MESSAGE 的语义是：它提供「一次请求带一段内容」的短消息模型，不建立对话。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.2.6 Authors 地址的机制与边界

Authors 地址、完整版权声明放在安全与认证里看，MIME 的原理在于：让 SIP 能承载 SDP、XML、二进制、多部分内容，而不改协议语法。S/MIME 用 CMS 分离签名与 multipart/signed 保护消息体，也可用 message/sip 隧道为头部字段提供完整性；可端到端保护信息，但无法保护代理必须查看的路由字段。

这一节以界定概念为主。MIME 的实现要求是：SIP 头字段与 MIME 头是两套命名空间；UA 的 MIME 支持由规定；换句话说，把 SIP 头字段规则套进 MIME 体内部，会写出无法互通的解析器。

一次典型的流程里，在Authors 地址、完整版权声明上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在安全与认证的实现里，使用 S/MIME 隧道时可被代理合法修改的字段包括 Request-URI、Via、Record-Route、Route、Max-Forwards 与 Proxy-Authorization；To、From、Call-ID、CSeq 与 Contact 必须保留明文；S/MIME 实现必须至少支持 RSA 签名、SHA1 摘要与 AES 加密（128 位强制、192 与 256 位宜），并必须使用 8 位二进制 Content-Transfer-Encoding；3DES、DH 与 DSS 在 SIP profile 中仅宜不强制。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读Authors 地址、完整版权声明的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合Authors 地址、完整版权声明核对： 的语义是：算法强度是端到端保护是否有效的前提，过时的算法等于没保护。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.2.7 Key Words的规则与判定

讨论Key Words、术语时，S/MIME 的原理在于：提供逐跳 TLS 之外的端到端认证、完整性与机密性。收到用接收方不知道的公钥加密的 S/MIME 体时，必须以 493 Undecipherable 拒绝，并在 certs-only 的 MIME 体中带上应答方的有效证书。

再往下看，S/MIME 的实现要求是：更新加密套件为 AES； 细化 MESSAGE/MSRP 场景；认为 S/MIME 能保护所有 SIP 头字段是错的，代理必须读写路由相关头字段。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：Identity 的语义是：可验证的身份断言，生成方与可修改方须按逐跳／端到端分别判定；解析Key Words、术语的报文时须先展开续折行，避免引号内逗号被误拆。

Key Words、术语映射到代码里，Digest 认证只提供消息认证与重放保护，不提供消息完整性或机密性；要防主动攻击者修改 SIP 请求与响应，必须采取超出 Digest 之上的额外保护措施；Basic 认证已被弃用：服务器不得接受使用 Basic 授权方案的凭证，也不得用 Basic 挑战客户端，这是相对早期规范的变更。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在Key Words、术语的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Key Words、术语核对字段归属：Identity 的语义是：可验证的身份断言，生成方与可修改方须按逐跳／端到端分别判定。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.2.8 SIP 域 Host 解析的构造与处理

讨论SIP 域 Host 解析、证书使用 SIP 服务 Provider时，服务端须按对应挑战方与凭据字段完成认证。UAS 与注册器用 401 挑战 UAC 身份，代理不得使用 401 而必须改用 407；401 响应必须包含 WWW-Authenticate，407 必须包含 Proxy-Authenticate。

再往下看，To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：在SIP 域 Host 解析、证书使用 SIP 服务 Provider上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

SIP 域 Host 解析、证书使用 SIP 服务 Provider映射到代码里，SIP 没有规范根 URL 的概念，保护域仅由 realm 字符串定义；realm 必须全局唯一，宜包含主机名或域名，并应呈现为可渲染给用户的人类可读标识；ACK 与 CANCEL 都不得被挑战：ACK 必须复制对应 INVITE 中出现的所有 Authorization 与 Proxy-Authorization 值，CANCEL 则因为无法重新提交而不能被挑战。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- SIP 域 Host 解析、证书使用 SIP 服务 Provider的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合SIP 域 Host 解析、证书使用 SIP 服务 Provider核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 10.3 多挑战与第三方令牌

同一响应可携带多个质询（不同 realm、不同算法、不同认证方案）。客户端须按本地凭据与策略选择一个可满足的质询，不得把多个质询的字段混合拼接；无法匹配时应明确失败，而非反复重试。
第三方令牌机制把授权凭据改为由授权服务签发的令牌：用户代理在请求中携带令牌，代理或注册器验证签名、受众与有效期后放行。该机制适用于跨域与第三方授权场景，与摘要认证可并存于同一部署。

| 规则 | 要点 |
| --- | --- |
| 多个挑战 | UAS 可发多个 WWW-Authenticate，UAC 选最顶端支持的那个 |
| 分叉聚合 | 代理须把各下游挑战全部放入单个响应，保持同一下游的顺序 |
| Bearer 方案 | 挑战以 https URI 给出授权服务器地址，凭据写 Bearer 令牌 |
| access token | 必须用加密 JWT 承载，realm 全局唯一 |

```mermaid
flowchart TD
    A["收到多个挑战"] --> B["保持同一下游挑战顺序"]
    B --> C["UAC 选最顶端支持的方案"]
    C --> D["Bearer 令牌写 Authorization"]
    D --> E["核对授权服务器在可信列表"]
```

#### 10.3.1 Finding SIP 身份证书的规则与判定

顺着安全与认证往下，Finding SIP 身份证书、比较 SIP 身份这一段要讲清楚的是：服务端须按逐跳或端到端保护边界处理该字段。UAC 在收到 401 或 407 后携带凭证重新提交请求时，必须像发送更新请求那样把 CSeq 递增；不得用刚被拒绝的凭证重试，但 nonce 为 stale 时仍可重试。

顺着Finding SIP 身份证书、比较 SIP 身份往下，TLS 的原理在于：它是 sips: 与 transport=tls 的基础，但只保护链路，不保护端到端消息体；TLS 的实现要求是：证书校验；版本基线（不得使用 TLS 1.0/1.1）。

把这条放到一次呼叫里看：在Finding SIP 身份证书、比较 SIP 身份上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，代理不得向 Proxy-Authorization 添加值，否则它自行重新提交请求就要递增 CSeq，会导致提交原始请求的 UAC 因 CSeq 不同而丢弃来自 UAS 的响应；分叉代理必须把各分支响应中收到的每一个 WWW-Authenticate 与 Proxy-Authenticate 值放入发给 UA 的单个响应中；来自同一下游代理的多个值须保持顺序。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 在Finding SIP 身份证书、比较 SIP 身份的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Finding SIP 身份证书、比较 SIP 身份核对：SIP 的语义是：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.3.2 服务端行为的机制与边界

服务端行为、代理行为放在安全与认证里看，客户端不得把不同挑战方的凭据字段混合拼接。Digest 的 uri 参数必须用引号包围；当实体体为空时，A2 计算中的实体体哈希取空串的哈希，算法为 SHA-256 时取该算法对空串的摘要值。

规范在这一条上用的是禁止级措辞。TLS 的原理在于：它是 sips: 与 transport=tls 的基础，但只保护链路，不保护端到端消息体；换句话说，TLS 的实现要求是：证书校验；版本基线（不得使用 TLS 1.0/1.1）。

一次典型的流程里，在服务端行为、代理行为上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在安全与认证的实现里，UAS 必须始终在 WWW-Authenticate 与 Proxy-Authenticate 中发送 qop；客户端在挑战中收到 qop 就必须在随后的授权头部字段中发送 qop，未指定 qop 时默认按 auth 处理；algorithm 参数允许使用 IANA 注册表中的任何算法，包括 SHA-256 与 SHA-512-256；SHA-256 的摘要表示为 64 个十六进制字符，MD5 仅为向后兼容保留但不宜使用。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 读服务端行为、代理行为的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合服务端行为、代理行为核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.3.3 安全考量的流程与条件

在安全与认证中，实现方不宜把不同挑战方的凭据字段混合拼接。UAS 可用同一 realm 的多个 WWW-Authenticate 挑战，但每一个都必须使用不同的摘要算法，并须按期望被使用的优先顺序加入响应；客户端默认取它所支持的最顶端那个，这也是安全考量、Connection 认证 Using Digest 要处理的。

放在安全与认证里，的原理在于：回答「连上的对端是否代表目标 SIP 域」这个 TLS 本身不回答的问题；的实现要求是：证书 subjectAltName 中携带 SIP 身份；实体按规则查找、比较。这两处都不能靠对端容错来兜底。

到了实际流程中，在安全考量、Connection 认证 Using Digest上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就安全考量、Connection 认证 Using Digest而言，实现上要记住两点。第三方令牌认证用 Bearer 方案：401/407 中以 https URI 给出 authz_server，并可用 scope 指示最小权限；UAC 必须把该 AS 与本机配置的受信任 AS 列表比对；由于 TLS 在 SIP 信令上只提供逐跳保护，SIP 请求中携带 access token 时必须使用加密 JWT 来编码与保护，除非有其他能保证只有授权 SIP 服务器可访问该令牌的机制。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 看安全考量、Connection 认证 Using Digest的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合安全考量、Connection 认证 Using Digest核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.3.4 引言的规则与判定

讨论引言、已签名消息时，实现方宜按形式化语法构造相应字段并补齐本层参数。域证书匹配取 SIP AUS 的域部分，与证书 subjectAltName 中 URI 类型、scheme 为 sip 且无 userinfo 的 hostpart 比较；无此类身份时才回退 DNS 类型，完全没有 subjectAltName 才允许看 CN。

真正容易出错的有两处。To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。两处都得按同一套判定来实现。

顺着报文走一遍：在引言、已签名消息上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

域身份比较只比较 DNS 名成分，大小写不敏感且必须整体匹配；不得匹配后缀，也不得匹配任何形式的通配符。把这些映射到代码里，还要记得Digest 认证的是请求而不是连接：把「某请求通过 Digest 认证」外推为「该连接已被认证」是一条危险政策，TLS 认证的是域而不是用户。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在引言、已签名消息的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合引言、已签名消息核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.3.5 适用性的 S/MIME的状态与约束

适用性的 S/MIME、Using S/MIME SIP MESSAGE Method放在安全与认证里看，Digest 的原理在于：在不明文传口令的前提下证明「知道凭据」，并支持 qop/nonce 防重放。安全威胁包括注册劫持、冒充服务器、篡改消息体、拆除会话与拒绝服务放大；注册劫持源于 From 可被任意修改，而拆除会话的对策是确认 BYE 来自建立对话的同一方。

这一节以界定概念为主。Digest 的实现要求是：401/407 两套头字段； 增加 SHA-256 / SHA-512/256 取代 MD5； 增加多挑战规则；换句话说，把 Digest 当成授权：认证成功不等于允许拨打任意号码。

一次典型的流程里，在适用性的 S/MIME、Using S/MIME SIP MESSAGE Method上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在安全与认证的实现里，UA 与代理服务器应当只用单个 401 或 407 挑战可疑请求并放弃正常的响应重传算法，对未认证请求表现得像无状态，以免重传挑战被利用来放大流量；S/MIME 用 CMS 分离签名与 multipart/signed 保护消息体，也可用 message/sip 隧道为头部字段提供完整性；可端到端保护信息，但无法保护代理必须查看的路由字段。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就适用性的 S/MIME、Using S/MIME SIP MESSAGE Method而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合适用性的 S/MIME、Using S/MIME SIP MESSAGE Method核对：MIME 的语义是：让 SIP 能承载 SDP、XML、二进制、多部分内容，而不改协议语法。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.3.6 已加密消息的构造与处理

顺着安全与认证往下，已加密消息、已签名与已加密消息这一段要讲清楚的是：UAS 须按对应挑战方与凭据字段完成认证。使用 S/MIME 隧道时可被代理合法修改的字段包括 Request-URI、Via、Record-Route、Route、Max-Forwards 与 Proxy-Authorization；To、From、Call-ID、CSeq 与 Contact 必须保留明文。

顺着已加密消息、已签名与已加密消息往下，MIME 的原理在于：让 SIP 能承载 SDP、XML、二进制、多部分内容，而不改协议语法；MIME 的实现要求是：SIP 头字段与 MIME 头是两套命名空间；UA 的 MIME 支持由规定。

把这条放到一次呼叫里看：在已加密消息、已签名与已加密消息上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，S/MIME 实现必须至少支持 RSA 签名、SHA1 摘要与 AES 加密（128 位强制、192 与 256 位宜），并必须使用 8 位二进制 Content-Transfer-Encoding；3DES、DH 与 DSS 在 SIP profile 中仅宜不强制；收到用接收方不知道的公钥加密的 S/MIME 体时，必须以 493 Undecipherable 拒绝，并在 certs-only 的 MIME 体中带上应答方的有效证书。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 已加密消息、已签名与已加密消息的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合已加密消息、已签名与已加密消息核对：UAS 的语义是：它按「方法→头字段→内容→扩展→业务→响应」的固定顺序处理，保证错误响应码可预期。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.3.7 证书校验的机制与边界

证书校验、传输编码放在安全与认证里看，UAS 须按逐跳或端到端保护边界处理该字段。Digest 认证只提供消息认证与重放保护，不提供消息完整性或机密性；要防主动攻击者修改 SIP 请求与响应，必须采取超出 Digest 之上的额外保护措施。

在证书校验、传输编码这一节，的原理在于：给逐跳 TLS 之外补上端到端认证、完整性与机密性；的实现要求是：分别处理签名、加密、先签后加密、证书校验、传输编码、分块与失败场景。两处指向的是同一个层间约定。

一次典型的流程里，收到 415 表示体类型不支持；收到 493 表示端到端加密体无法解密。

映射到解析器或状态机上，有两点要记住。Basic 认证已被弃用：服务器不得接受使用 Basic 授权方案的凭证，也不得用 Basic 挑战客户端，这是相对早期规范的变更；UAS 与注册器用 401 挑战 UAC 身份，代理不得使用 401 而必须改用 407；401 响应必须包含 WWW-Authenticate，407 必须包含 Proxy-Authenticate。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 读证书校验、传输编码的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合证书校验、传输编码核对：收到 415 表示体类型不支持。
- 在证书校验、传输编码上，收到 415 表示体类型不支持。

---

#### 10.3.8 用户代理能力的规则与判定

讨论用户代理能力、SIP 用户代理能力时，UA 须先完成该项校验，再进入下一处理阶段。SIP 没有规范根 URL 的概念，保护域仅由 realm 字符串定义；realm 必须全局唯一，宜包含主机名或域名，并应呈现为可渲染给用户的人类可读标识。

再往下看，UA 的原理在于：UAC/UAS 是一次事务中的角色，不是设备类型；同一台 UA 在不同事务里角色相反；UA 的实现要求是：代码里把「客户端逻辑」和「服务端逻辑」都实现，用事务角色分派而不是用设备型号分派。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 415 表示体类型不支持；解析用户代理能力、SIP 用户代理能力的报文时须先展开续折行，避免引号内逗号被误拆。

用户代理能力、SIP 用户代理能力映射到代码里，ACK 与 CANCEL 都不得被挑战：ACK 必须复制对应 INVITE 中出现的所有 Authorization 与 Proxy-Authorization 值，CANCEL 则因为无法重新提交而不能被挑战；UAC 在收到 401 或 407 后携带凭证重新提交请求时，必须像发送更新请求那样把 CSeq 递增；不得用刚被拒绝的凭证重试，但 nonce 为 stale 时仍可重试。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 在用户代理能力、SIP 用户代理能力的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合用户代理能力、SIP 用户代理能力核对：收到 415 表示体类型不支持。
- 在用户代理能力、SIP 用户代理能力上，收到 415 表示体类型不支持。

---

### 10.4 逐跳传输安全

TLS 版本基线要求使用 TLS 1.2 及以上；旧版本已弃用，实现不得为兼容老设备而默认启用。
证书须能承载 SIP 域身份：在主体替代名中以 SIP URI 形式编码域名，客户端按域身份而非仅按主机名比较，服务器按证书证明自身域身份。域间互认证解决的是「连上了，但连错域」的问题。
服务器提供证书、双向 TLS 与 sip: 加 transport=tls 是三种不同模型：前者建立加密通道但不证明客户端身份，中者双向认证，后者只加密指定跳。现行规则下 UAC、UAS、代理与重定向服务器都不得使用 transport=tls 参数；选择须与 sips: 的传播规则一致。

| 检查项 | 要求 |
| --- | --- |
| 版本基线 | TLS 1.2 及以上，TLS 1.0 与 1.1 不得使用且禁止协商回退 |
| 域证书 | 身份出现在 subjectAltName，scheme 为 sip 且无 userinfo |
| 名称比较 | DNS 名大小写不敏感，整名匹配且禁止通配符 |
| 密钥用途 | 须检查 extendedKeyUsage |

```mermaid
flowchart TD
    A["建立 TLS"] --> B{"版本是否低于 1.2"}
    B -->|是| C["禁止协商回退"]
    B -->|否| D["校验证书 subjectAltName"]
    D --> E["整名匹配 禁止通配符"]
    E --> F["检查 extendedKeyUsage"]
```

#### 10.4.1 已签名消息 SIP including Send的构造与处理

顺着安全与认证往下，已签名消息 SIP including Senders 证书、已签名消息 SIP No 证书这一段要讲清楚的是：Content-Length 的原理在于：流式传输（TCP/TLS/SCTP）下是分帧的唯一依据。代理不得向 Proxy-Authorization 添加值，否则它自行重新提交请求就要递增 CSeq，会导致提交原始请求的 UAC 因 CSeq 不同而丢弃来自 UAS 的响应。

顺着已签名消息 SIP including Senders 证书、已签名消息 SIP No 证书往下，Content-Length 的实现要求是：按字节计数；值为 0 或缺失按规范处理；与实际体不符应报错；多字节内容按字符计数、或读完连接就丢，都会造成下一条消息被并进体里。

把这条放到一次呼叫里看：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析已签名消息 SIP including Senders 证书、已签名消息 SIP No 证书的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，分叉代理必须把各分支响应中收到的每一个 WWW-Authenticate 与 Proxy-Authenticate 值放入发给 UA 的单个响应中；来自同一下游代理的多个值须保持顺序；Digest 的 uri 参数必须用引号包围；当实体体为空时，A2 计算中的实体体哈希取空串的哈希，算法为 SHA-256 时取该算法对空串的摘要值。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
MESSAGE sip:bob@example.org SIP/2.0
Via: SIP/2.0/TCP alice-pc.example.com;branch=z9hG4bK776sgdkfie
Max-Forwards: 70
From: sip:alice@example.com;tag=49597
To: sip:bob@example.org
Call-ID: asd88asd66b@1.2.3.4
CSeq: 1 MESSAGE
Content-Transfer-Encoding: binary
Content-Type: application/pkcs7-mime; smime-type=signed-data;
name="smime.p7m"
Content-Disposition: attachment; filename="smime.p7m"
Content-Length: 762
```

- 已签名消息 SIP including Senders 证书、已签名消息 SIP No 证书的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合已签名消息 SIP including Senders 证书、已签名消息 SIP No 证书核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.4.2 MSRP 已签名与已加密消息单 Chunk的机制与边界

MSRP 已签名与已加密消息单 Chunk、MSRP 已签名与已加密消息 Sent 多条 Chunks放在安全与认证里看，Content-Disposition 的原理在于：告诉接收方「这个体是会话描述、渲染内容，还是可忽略的附加信息」。UAS 必须始终在 WWW-Authenticate 与 Proxy-Authenticate 中发送 qop；客户端在挑战中收到 qop 就必须在随后的授权头部字段中发送 qop，未指定 qop 时默认按 auth 处理。

在MSRP 已签名与已加密消息单 Chunk、MSRP 已签名与已加密消息 Sent 多条 Chunks这一节，Content-Disposition 的实现要求是：细化 handling=optional/required 的处理与不支持体的报告；把 required 体当 optional 忽略，会静默丢失关键业务数据。两处指向的是同一个层间约定。

一次典型的流程里，Content-Disposition 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析MSRP 已签名与已加密消息单 Chunk、MSRP 已签名与已加密消息 Sent 多条 Chunks的报文时须先展开续折行，避免引号内逗号被误拆。

映射到解析器或状态机上，有两点要记住。algorithm 参数允许使用 IANA 注册表中的任何算法，包括 SHA-256 与 SHA-512-256；SHA-256 的摘要表示为 64 个十六进制字符，MD5 仅为向后兼容保留但不宜使用；UAS 可用同一 realm 的多个 WWW-Authenticate 挑战，但每一个都必须使用不同的摘要算法，并须按期望被使用的优先顺序加入响应；客户端默认取它所支持的最顶端那个。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读MSRP 已签名与已加密消息单 Chunk、MSRP 已签名与已加密消息 Sent 多条 Chunks的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合MSRP 已签名与已加密消息单 Chunk、MSRP 已签名与已加密消息 Sent 多条 Chunks核对字段归属：Content-Disposition 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.4.3 注册项 考量的语义与实现

顺着安全与认证往下，注册项考量、安全考量这一段要讲清楚的是：SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。第三方令牌认证用 Bearer 方案：401/407 中以 https URI 给出 authz_server，并可用 scope 指示最小权限；UAC 必须把该 AS 与本机配置的受信任 AS 列表比对。

换个角度看，SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在注册项考量、安全考量上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把注册项考量、安全考量的约束写成代码时，由于 TLS 在 SIP 信令上只提供逐跳保护，SIP 请求中携带 access token 时必须使用加密 JWT 来编码与保护，除非有其他能保证只有授权 SIP 服务器可访问该令牌的机制；域证书匹配取 SIP AUS 的域部分，与证书 subjectAltName 中 URI 类型、scheme 为 sip 且无 userinfo 的 hostpart 比较；无此类身份时才回退 DNS 类型，完全没有 subjectAltName 才允许看 CN。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 注册项考量、安全考量这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合注册项考量、安全考量核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.4.4 规范性参考文献的构造与处理

安全与认证涉及的规范文档由范围与术语、规范性引用、机制定义、安全考量、注册项考量、致谢与参考文献构成，机制性规则已并入本书对应知识点。域身份比较只比较 DNS 名成分，大小写不敏感且必须整体匹配；不得匹配后缀，也不得匹配任何形式的通配符。

再往下看，CMS 的原理在于：把签名、加密、证书信息结构化地装进消息体；CMS 的实现要求是：体类型与处置由 Content-Type / Content-Disposition 指示。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

规范性参考文献、资料性参考文献映射到代码里，Digest 认证的是请求而不是连接：把「某请求通过 Digest 认证」外推为「该连接已被认证」是一条危险政策，TLS 认证的是域而不是用户；安全威胁包括注册劫持、冒充服务器、篡改消息体、拆除会话与拒绝服务放大；注册劫持源于 From 可被任意修改，而拆除会话的对策是确认 BYE 来自建立对话的同一方。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 规范性参考文献、资料性参考文献的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合规范性参考文献、资料性参考文献核对字段归属：Content-Type 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.4.5 Using S/MIME MSRP的状态与约束

Using S/MIME MSRP、指示支持 S/MIME放在安全与认证里看，UA 须在相应报文中携带该字段并保持请求与响应一致。UA 与代理服务器应当只用单个 401 或 407 挑战可疑请求并放弃正常的响应重传算法，对未认证请求表现得像无状态，以免重传挑战被利用来放大流量。

规范在这一条上用的是强制级措辞。SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载；换句话说，SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通。

一次典型的流程里，收到 415 表示体类型不支持；解析Using S/MIME MSRP、指示支持 S/MIME的报文时须先展开续折行，避免引号内逗号被误拆。

在安全与认证的实现里，S/MIME 用 CMS 分离签名与 multipart/signed 保护消息体，也可用 message/sip 隧道为头部字段提供完整性；可端到端保护信息，但无法保护代理必须查看的路由字段；使用 S/MIME 隧道时可被代理合法修改的字段包括 Request-URI、Via、Record-Route、Route、Max-Forwards 与 Proxy-Authorization；To、From、Call-ID、CSeq 与 Contact 必须保留明文。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 就Using S/MIME MSRP、指示支持 S/MIME而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合Using S/MIME MSRP、指示支持 S/MIME核对：收到 415 表示体类型不支持。
- 在Using S/MIME MSRP、指示支持 S/MIME上，收到 415 表示体类型不支持。

---

#### 10.4.6 分块的语义与实现

顺着安全与认证往下，分块、流式数据这一段要讲清楚的是：S/MIME 的原理在于：提供逐跳 TLS 之外的端到端认证、完整性与机密性。S/MIME 实现必须至少支持 RSA 签名、SHA1 摘要与 AES 加密（128 位强制、192 与 256 位宜），并必须使用 8 位二进制 Content-Transfer-Encoding；3DES、DH 与 DSS 在 SIP profile 中仅宜不强制。

换个角度看，S/MIME 的实现要求是：更新加密套件为 AES； 细化 MESSAGE/MSRP 场景；认为 S/MIME 能保护所有 SIP 头字段是错的，代理必须读写路由相关头字段。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 415 表示体类型不支持；解析分块、流式数据的报文时须先展开续折行，避免引号内逗号被误拆。

把分块、流式数据的约束写成代码时，收到用接收方不知道的公钥加密的 S/MIME 体时，必须以 493 Undecipherable 拒绝，并在 certs-only 的 MIME 体中带上应答方的有效证书；Digest 认证只提供消息认证与重放保护，不提供消息完整性或机密性；要防主动攻击者修改 SIP 请求与响应，必须采取超出 Digest 之上的额外保护措施。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 分块、流式数据这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合分块、流式数据核对：收到 415 表示体类型不支持。
- 在分块、流式数据上，收到 415 表示体类型不支持。

---

#### 10.4.7 通用 Profile Instant Messa的状态与约束

在安全与认证中，实现方可先完成该项校验，再进入下一处理阶段。Basic 认证已被弃用：服务器不得接受使用 Basic 授权方案的凭证，也不得用 Basic 挑战客户端，这是相对早期规范的变更，这也是通用 Profile Instant Messaging、Instant 消息处置 Notifications 要处理的。

放在安全与认证里，S/MIME 的原理在于：提供逐跳 TLS 之外的端到端认证、完整性与机密性；S/MIME 的实现要求是：更新加密套件为 AES； 细化 MESSAGE/MSRP 场景。这两处都不能靠对端容错来兜底。

到了实际流程中，在通用 Profile Instant Messaging、Instant 消息处置 Notifications上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就通用 Profile Instant Messaging、Instant 消息处置 Notifications而言，实现上要记住两点。UAS 与注册器用 401 挑战 UAC 身份，代理不得使用 401 而必须改用 407；401 响应必须包含 WWW-Authenticate，407 必须包含 Proxy-Authenticate；SIP 没有规范根 URL 的概念，保护域仅由 realm 字符串定义；realm 必须全局唯一，宜包含主机名或域名，并应呈现为可渲染给用户的人类可读标识。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 就通用 Profile Instant Messaging、Instant 消息处置 Notifications而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合通用 Profile Instant Messaging、Instant 消息处置 Notifications核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.4.8 引言的机制与边界

在安全与认证中，UAC 须按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。ACK 与 CANCEL 都不得被挑战：ACK 必须复制对应 INVITE 中出现的所有 Authorization 与 Proxy-Authorization 值，CANCEL 则因为无法重新提交而不能被挑战，这也是引言、分叉要处理的。

放在安全与认证里，Path 的原理在于：它让注册器知道「到这个 UA 要经过哪些边缘代理」；Path 的实现要求是：与 Record-Route 类似但作用于注册路径；Outbound 依赖它携带 flow 信息。这两处都不能靠对端容错来兜底。

到了实际流程中，在引言、分叉上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就引言、分叉而言，实现上要记住两点。UAC 在收到 401 或 407 后携带凭证重新提交请求时，必须像发送更新请求那样把 CSeq 递增；不得用刚被拒绝的凭证重试，但 nonce 为 stale 时仍可重试；代理不得向 Proxy-Authorization 添加值，否则它自行重新提交请求就要递增 CSeq，会导致提交原始请求的 UAC 因 CSeq 不同而丢弃来自 UAS 的响应。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读引言、分叉的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合引言、分叉核对：Digest 的语义是：在不明文传口令的前提下证明「知道凭据」，并支持 qop/nonce 防重放。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.4.9 表示的 Digest 取值的机制与边界

在安全与认证中，实现方不得把不同挑战方的凭据字段混合拼接。分叉代理必须把各分支响应中收到的每一个 WWW-Authenticate 与 Proxy-Authenticate 值放入发给 UA 的单个响应中；来自同一下游代理的多个值须保持顺序，这也是表示的 Digest 取值、HTTP Digest 认证方案修改要处理的。

放在安全与认证里，qop 的原理在于：决定是否对消息体做完整性保护，并启用 nc/cnonce；qop 的实现要求是：算法更新不改变 qop 的基本角色。这两处都不能靠对端容错来兜底。

到了实际流程中，在表示的 Digest 取值、HTTP Digest 认证方案修改上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就表示的 Digest 取值、HTTP Digest 认证方案修改而言，实现上要记住两点。Digest 的 uri 参数必须用引号包围；当实体体为空时，A2 计算中的实体体哈希取空串的哈希，算法为 SHA-256 时取该算法对空串的摘要值；UAS 必须始终在 WWW-Authenticate 与 Proxy-Authenticate 中发送 qop；客户端在挑战中收到 qop 就必须在随后的授权头部字段中发送 qop，未指定 qop 时默认按 auth 处理。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读表示的 Digest 取值、HTTP Digest 认证方案修改的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合表示的 Digest 取值、HTTP Digest 认证方案修改核对：Digest 的语义是：在不明文传口令的前提下证明「知道凭据」，并支持 qop/nonce 防重放。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.4.10 用户代理服务端的构造与处理

顺着安全与认证往下，用户代理服务端、用户代理客户端这一段要讲清楚的是：UAS 可按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。algorithm 参数允许使用 IANA 注册表中的任何算法，包括 SHA-256 与 SHA-512-256；SHA-256 的摘要表示为 64 个十六进制字符，MD5 仅为向后兼容保留但不宜使用。

换个角度看，To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；收到 407 是代理的挑战，凭据写入 Proxy-Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

把用户代理服务端、用户代理客户端的约束写成代码时，UAS 可用同一 realm 的多个 WWW-Authenticate 挑战，但每一个都必须使用不同的摘要算法，并须按期望被使用的优先顺序加入响应；客户端默认取它所支持的最顶端那个；第三方令牌认证用 Bearer 方案：401/407 中以 https URI 给出 authz_server，并可用 scope 指示最小权限；UAC 必须把该 AS 与本机配置的受信任 AS 列表比对。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 用户代理服务端、用户代理客户端的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合用户代理服务端、用户代理客户端核对：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。
- 在用户代理服务端、用户代理客户端上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

### 10.5 端到端保护

S/MIME 对消息体签名与加密，可提供端到端完整性与机密性；对称算法要求支持 AES。隧道化机制把整条 SIP 消息封装为受保护体，从而保护部分头字段。
保护边界必须明确：代理为完成路由必须读取与改写的逐跳头字段（Via、Route、Max-Forwards 等）无法端到端保护；能保护的只有端到端头字段与消息体。把「已启用 S/MIME」理解为「整条消息都不可篡改」是错误推论。
即时消息与消息会话中继场景对端到端保护有专门约束：消息体可加密，但用于投递与会话建立的控制信息仍须可见；解密失败以 493 一类响应报告。

| 项目 | 要求 |
| --- | --- |
| 加密套件 | 必须支持 RSA 密钥传输与 128 位 AES，应当支持 192 与 256 位 AES |
| 签名 | RSA 与 SHA1，分离签名只与 CMS 的 multipart/signed 合用 |
| 顺序 | 既签名又加密时先签名后加密 |
| 失败处理 | 解密失败或被推迟时可回 200 类响应；端到端加密体无法解密回 493 |

```mermaid
flowchart TD
    A["待发消息体"] --> B["先签名"]
    B --> C["再加密"]
    C --> D["SignedData 封装进 AuthEnvelopedData"]
    D --> E["不支持的媒体类型回 415"]
    E --> F["解密失败可回 493 或推迟处理"]
```

#### 10.5.1 注册项 考量的构造与处理

顺着安全与认证往下，注册项考量、参考文献这一段要讲清楚的是：TLS 1.1 的原理在于：与 1.0 一起退出历史状态。由于 TLS 在 SIP 信令上只提供逐跳保护，SIP 请求中携带 access token 时必须使用加密 JWT 来编码与保护，除非有其他能保证只有授权 SIP 服务器可访问该令牌的机制。

换个角度看，TLS 1.1 的实现要求是：TLS 1.2 及以上为推荐基线；把 1.1 当「比 1.0 新所以安全」放行，仍然违反现行基线。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在注册项考量、参考文献上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把注册项考量、参考文献的约束写成代码时，域证书匹配取 SIP AUS 的域部分，与证书 subjectAltName 中 URI 类型、scheme 为 sip 且无 userinfo 的 hostpart 比较；无此类身份时才回退 DNS 类型，完全没有 subjectAltName 才允许看 CN；域身份比较只比较 DNS 名成分，大小写不敏感且必须整体匹配；不得匹配后缀，也不得匹配任何形式的通配符。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 注册项考量、参考文献的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合注册项考量、参考文献核对：Digest 的语义是：在不明文传口令的前提下证明「知道凭据」，并支持 qop/nonce 防重放。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.5.2 规范性参考文献的状态与约束

在安全与认证这一章里，规范性文献一类节次不定义新的协议行为，却决定如何正确阅读协议：规范性引用给出基础语法、认证框架与传输规则，资料性引用说明设计取舍。Digest 认证的是请求而不是连接：把「某请求通过 Digest 认证」外推为「该连接已被认证」是一条危险政策，TLS 认证的是域而不是用户。

这里要注意两点。MESSAGE 的原理在于：它提供「一次请求带一段内容」的短消息模型，不建立对话；MESSAGE 的实现要求是：端到端保护需 S/MIME；尺寸、失败处理与 MSRP 场景由后出规范细化。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

容易忽略的是下面两点。安全威胁包括注册劫持、冒充服务器、篡改消息体、拆除会话与拒绝服务放大；注册劫持源于 From 可被任意修改，而拆除会话的对策是确认 BYE 来自建立对话的同一方；UA 与代理服务器应当只用单个 401 或 407 挑战可疑请求并放弃正常的响应重传算法，对未认证请求表现得像无状态，以免重传挑战被利用来放大流量。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 就规范性参考文献而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合规范性参考文献核对：收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。
- 在规范性参考文献上，收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

---

#### 10.5.3 资料性参考文献致谢 Authors 地址的机制与边界

在安全与认证中，From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由。S/MIME 用 CMS 分离签名与 multipart/signed 保护消息体，也可用 message/sip 隧道为头部字段提供完整性；可端到端保护信息，但无法保护代理必须查看的路由字段，这也是资料性参考文献致谢 Authors 地址、资料性参考文献致谢要处理的。

这里要注意两点。From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断；把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，在资料性参考文献致谢 Authors 地址、资料性参考文献致谢上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

容易忽略的是下面两点。使用 S/MIME 隧道时可被代理合法修改的字段包括 Request-URI、Via、Record-Route、Route、Max-Forwards 与 Proxy-Authorization；To、From、Call-ID、CSeq 与 Contact 必须保留明文；S/MIME 实现必须至少支持 RSA 签名、SHA1 摘要与 AES 加密（128 位强制、192 与 256 位宜），并必须使用 8 位二进制 Content-Transfer-Encoding；3DES、DH 与 DSS 在 SIP profile 中仅宜不强制。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读资料性参考文献致谢 Authors 地址、资料性参考文献致谢的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合资料性参考文献致谢 Authors 地址、资料性参考文献致谢核对：Digest 的语义是：在不明文传口令的前提下证明「知道凭据」，并支持 qop/nonce 防重放。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.5.4 术语的状态与约束

术语、引言放在安全与认证里看，UAC 须先完成该项校验，再进入下一处理阶段。收到用接收方不知道的公钥加密的 S/MIME 体时，必须以 493 Undecipherable 拒绝，并在 certs-only 的 MIME 体中带上应答方的有效证书。

规范在这一条上用的是强制级措辞。Proxy-Authenticate 的原理在于：与 WWW-Authenticate 平行，但凭据作用于逐跳代理；换句话说，Proxy-Authenticate 的实现要求是：UAC 用 Proxy-Authorization 应答；可与 401 挑战同时出现。

一次典型的流程里，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；收到 407 是代理的挑战，凭据写入 Proxy-Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

在安全与认证的实现里，Digest 认证只提供消息认证与重放保护，不提供消息完整性或机密性；要防主动攻击者修改 SIP 请求与响应，必须采取超出 Digest 之上的额外保护措施；Basic 认证已被弃用：服务器不得接受使用 Basic 授权方案的凭证，也不得用 Basic 挑战客户端，这是相对早期规范的变更。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就术语、引言而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合术语、引言核对：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。
- 在术语、引言上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 10.5.5 注册的机制与边界

在安全与认证中，注册器可按形式化语法构造相应字段并补齐本层参数。UAS 与注册器用 401 挑战 UAC 身份，代理不得使用 401 而必须改用 407；401 响应必须包含 WWW-Authenticate，407 必须包含 Proxy-Authenticate，这也是注册、示例流程要处理的。

这里要注意两点。WWW-Authenticate 的原理在于：给出 realm、nonce、algorithm、qop 等参数，指导 UAC 计算凭据；WWW-Authenticate 的实现要求是：可出现多个挑战； 规定了多挑战下的 UAC 选择行为。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

容易忽略的是下面两点。SIP 没有规范根 URL 的概念，保护域仅由 realm 字符串定义；realm 必须全局唯一，宜包含主机名或域名，并应呈现为可渲染给用户的人类可读标识；ACK 与 CANCEL 都不得被挑战：ACK 必须复制对应 INVITE 中出现的所有 Authorization 与 Proxy-Authorization 值，CANCEL 则因为无法重新提交而不能被挑战。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读注册、示例流程的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合注册、示例流程核对字段归属：Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在注册、示例流程上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 10.5.6 用户代理客户端的状态与约束

在安全与认证中，UAS 宜在相应报文中携带该字段并保持请求与响应一致。UAC 在收到 401 或 407 后携带凭证重新提交请求时，必须像发送更新请求那样把 CSeq 递增；不得用刚被拒绝的凭证重试，但 nonce 为 stale 时仍可重试，这也是用户代理客户端、用户代理服务端 UAS 与注册器行为要处理的。

放在安全与认证里，UAC 的原理在于：所有请求都由某个 UAC 生成；它负责构造必备头字段、发送请求、处理响应与 3xx 重定向；UAC 的实现要求是：必备骨架：Request-URI、To、From（带 tag）、Call-ID、CSeq、Max-Forwards、Via。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

就用户代理客户端、用户代理服务端 UAS 与注册器行为而言，实现上要记住两点。代理不得向 Proxy-Authorization 添加值，否则它自行重新提交请求就要递增 CSeq，会导致提交原始请求的 UAC 因 CSeq 不同而丢弃来自 UAS 的响应；分叉代理必须把各分支响应中收到的每一个 WWW-Authenticate 与 Proxy-Authenticate 值放入发给 UA 的单个响应中；来自同一下游代理的多个值须保持顺序。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 就用户代理客户端、用户代理服务端 UAS 与注册器行为而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合用户代理客户端、用户代理服务端 UAS 与注册器行为核对字段归属：Authorization 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在用户代理客户端、用户代理服务端 UAS 与注册器行为上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 10.5.7 REGISTER 请求的机制与边界

在安全与认证中，UAC 可在相应报文中携带该字段并保持请求与响应一致。Digest 的 uri 参数必须用引号包围；当实体体为空时，A2 计算中的实体体哈希取空串的哈希，算法为 SHA-256 时取该算法对空串的摘要值，这也是 REGISTER 请求、非 REGISTER 请求要处理的。

这里要注意两点。received 的原理在于：让响应能回到 NAT/多地址环境下真正的源地址，而不是 Via 里写的地址；received 的实现要求是：代理发现源地址与 sent-by 不一致时添加；响应回送时优先使用它。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；收到 407 是代理的挑战，凭据写入 Proxy-Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

容易忽略的是下面两点。UAS 必须始终在 WWW-Authenticate 与 Proxy-Authenticate 中发送 qop；客户端在挑战中收到 qop 就必须在随后的授权头部字段中发送 qop，未指定 qop 时默认按 auth 处理；algorithm 参数允许使用 IANA 注册表中的任何算法，包括 SHA-256 与 SHA-512-256；SHA-256 的摘要表示为 64 个十六进制字符，MD5 仅为向后兼容保留但不宜使用。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读REGISTER 请求、非 REGISTER 请求的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合REGISTER 请求、非 REGISTER 请求核对：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。
- 在REGISTER 请求、非 REGISTER 请求上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 10.5.8 代理行为的机制与边界

在安全与认证中，代理宜按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。UAS 可用同一 realm 的多个 WWW-Authenticate 挑战，但每一个都必须使用不同的摘要算法，并须按期望被使用的优先顺序加入响应；客户端默认取它所支持的最顶端那个，这也是代理行为、接入令牌声明要处理的。

这里要注意两点。Bearer 的原理在于：把认证从「算哈希」变成「出示第三方签发的令牌」；Bearer 的实现要求是：必须依赖 TLS 保护传输，令牌应有短有效期与受众限制。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 407 是代理的挑战，凭据写入 Proxy-Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

容易忽略的是下面两点。第三方令牌认证用 Bearer 方案：401/407 中以 https URI 给出 authz_server，并可用 scope 指示最小权限；UAC 必须把该 AS 与本机配置的受信任 AS 列表比对；由于 TLS 在 SIP 信令上只提供逐跳保护，SIP 请求中携带 access token 时必须使用加密 JWT 来编码与保护，除非有其他能保证只有授权 SIP 服务器可访问该令牌的机制。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 读代理行为、接入令牌声明的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合代理行为、接入令牌声明核对：收到 407 是代理的挑战，凭据写入 Proxy-Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。
- 在代理行为、接入令牌声明上，收到 407 是代理的挑战，凭据写入 Proxy-Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 10.5.9 New Proxy-Authenticate 头的规则与判定

顺着安全与认证往下，New Proxy-Authenticate 头字段参数、New WWW-Authenticate 头字段参数这一段要讲清楚的是：Proxy-Authenticate 的原理在于：与 WWW-Authenticate 平行，但凭据作用于逐跳代理。域证书匹配取 SIP AUS 的域部分，与证书 subjectAltName 中 URI 类型、scheme 为 sip 且无 userinfo 的 hostpart 比较；无此类身份时才回退 DNS 类型，完全没有 subjectAltName 才允许看 CN。

换个角度看，Proxy-Authenticate 的实现要求是：UAC 用 Proxy-Authorization 应答；可与 401 挑战同时出现；代理误发 401 会让 UAC 用错头字段，形成无限挑战循环。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在New Proxy-Authenticate 头字段参数、New WWW-Authenticate 头字段参数上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把New Proxy-Authenticate 头字段参数、New WWW-Authenticate 头字段参数的约束写成代码时，域身份比较只比较 DNS 名成分，大小写不敏感且必须整体匹配；不得匹配后缀，也不得匹配任何形式的通配符；Digest 认证的是请求而不是连接：把「某请求通过 Digest 认证」外推为「该连接已被认证」是一条危险政策，TLS 认证的是域而不是用户。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在New Proxy-Authenticate 头字段参数、New WWW-Authenticate 头字段参数的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合New Proxy-Authenticate 头字段参数、New WWW-Authenticate 头字段参数核对：Proxy-Authenticate 的语义是：与 WWW-Authenticate 平行，但凭据作用于逐跳代理。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 10.6 隐私与局限

摘要认证不提供消息完整性，也不防中间人篡改路由；TLS 只保护逐跳；S/MIME 依赖证书分发与密钥管理。三者互补而非替代。
运行日志须记录 Call-ID、双 tag、CSeq、branch 与下一跳用于诊断，但不得长期明文留存凭据与令牌；隐私头字段的处理须与认证方案一致。

| 头字段 | 作用 |
| --- | --- |
| Privacy | 声明希望隐藏的身份信息类别 |
| P-Asserted-Identity | 可信网络内断言的身份 |
| P-Preferred-Identity | 用户偏好的身份指示 |
| Identity 与 Identity-Info | 可验证的身份断言及其验证信息 |

```mermaid
flowchart LR
    A["Privacy"] --> B["声明隐藏类别"]
    C["P-Asserted-Identity"] --> D["可信网络内断言"]
    E["Identity"] --> F["可验证身份断言"]
    B --> G["信令成功不等于解密成功"]
```

消息投递成功并不表示接收方已成功解密或校验签名；SIP 不提供会议控制，也不提供网络资源预留。

#### 10.6.1 术语的构造与处理

顺着安全与认证往下，术语、运营考量这一段要讲清楚的是：TLS 1.1 的原理在于：与 1.0 一起退出历史状态。安全威胁包括注册劫持、冒充服务器、篡改消息体、拆除会话与拒绝服务放大；注册劫持源于 From 可被任意修改，而拆除会话的对策是确认 BYE 来自建立对话的同一方。

换个角度看，TLS 1.1 的实现要求是：TLS 1.2 及以上为推荐基线；把 1.1 当「比 1.0 新所以安全」放行，仍然违反现行基线。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在术语、运营考量上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把术语、运营考量的约束写成代码时，UA 与代理服务器应当只用单个 401 或 407 挑战可疑请求并放弃正常的响应重传算法，对未认证请求表现得像无状态，以免重传挑战被利用来放大流量；S/MIME 用 CMS 分离签名与 multipart/signed 保护消息体，也可用 message/sip 隧道为头部字段提供完整性；可端到端保护信息，但无法保护代理必须查看的路由字段。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 术语、运营考量的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合术语、运营考量核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.6.2 规范性参考文献的构造与处理

安全与认证涉及的规范文档由范围与术语、规范性引用、机制定义、安全考量、注册项考量、致谢与参考文献构成，机制性规则已并入本书对应知识点。使用 S/MIME 隧道时可被代理合法修改的字段包括 Request-URI、Via、Record-Route、Route、Max-Forwards 与 Proxy-Authorization；To、From、Call-ID、CSeq 与 Contact 必须保留明文。

真正容易出错的有两处。To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。两处都得按同一套判定来实现。

顺着报文走一遍：读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

S/MIME 实现必须至少支持 RSA 签名、SHA1 摘要与 AES 加密（128 位强制、192 与 256 位宜），并必须使用 8 位二进制 Content-Transfer-Encoding；3DES、DH 与 DSS 在 SIP profile 中仅宜不强制。把这些映射到代码里，还要记得收到用接收方不知道的公钥加密的 S/MIME 体时，必须以 493 Undecipherable 拒绝，并在 certs-only 的 MIME 体中带上应答方的有效证书。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 规范性参考文献、资料性参考文献的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合规范性参考文献、资料性参考文献核对：Session 的语义是：SIP 只负责协商与生命周期，媒体本身走独立通道。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 10.6.3 SHA-1 使用有问题 TLS 1.0 与 TL的构造与处理

讨论SHA-1 使用有问题 TLS 1.0 与 TLS 1.1、不使用 TLS 1.0时，实现方不得在未完成本条校验的情况下进入下一处理阶段。Digest 认证只提供消息认证与重放保护，不提供消息完整性或机密性；要防主动攻击者修改 SIP 请求与响应，必须采取超出 Digest 之上的额外保护措施。

真正容易出错的有两处。MESSAGE 的原理在于：它提供「一次请求带一段内容」的短消息模型，不建立对话；MESSAGE 的实现要求是：端到端保护需 S/MIME；尺寸、失败处理与 MSRP 场景由后出规范细化。两处都得按同一套判定来实现。

顺着报文走一遍：在SHA-1 使用有问题 TLS 1.0 与 TLS 1.1、不使用 TLS 1.0上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

Basic 认证已被弃用：服务器不得接受使用 Basic 授权方案的凭证，也不得用 Basic 挑战客户端，这是相对早期规范的变更。把这些映射到代码里，还要记得UAS 与注册器用 401 挑战 UAC 身份，代理不得使用 401 而必须改用 407；401 响应必须包含 WWW-Authenticate，407 必须包含 Proxy-Authenticate。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- SHA-1 使用有问题 TLS 1.0 与 TLS 1.1、不使用 TLS 1.0的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合SHA-1 使用有问题 TLS 1.0 与 TLS 1.1、不使用 TLS 1.0核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 10.7 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**认证两条线：401 与 407 不能串台**

```text
REGISTER -> 401 WWW-Authenticate: Digest realm="example.com", nonce="..."
REGISTER(CSeq+1, Authorization: Digest ...) -> 200 OK
INVITE 经代理 -> 407 Proxy-Authenticate
INVITE(CSeq+1, Proxy-Authorization) -> 继续路由
```

**Digest 参数与的算法升级**

```text
# 算法升级检查单
[ ] ABNF 支持新 algorithm 取值
[ ] UAS 能宣告多个挑战
[ ] UAC 能选择最强可支持算法
[ ] 明确是否允许 MD5 降级
[ ] 分叉下每个分支独立计算 response
```

**多挑战与 Bearer / OAuth： 改变了什么**

```text
UAC -> AS: 获取 access token（带受众、有效期、声明）
UAC -> SIP: REGISTER
SIP -> UAC: 401 (多个 WWW-Authenticate：Digest / Bearer)
UAC: 按现行规则规则选择 Bearer
UAC -> SIP: REGISTER + Authorization: Bearer <token>
SIP: 校验 token 签名、受众、有效期后写入绑定
```

**四层安全：TLS、SIPS、域证书与版本基线**

```text
# 部署核查项
[ ] 协商版本 >= TLS 1.2（现行规则）
[ ] 证书链 + SIP 域身份双重校验（现行规则）
[ ] sips: 与 transport=tls 语义未混用（现行规则）
[ ] 需要端到端机密的体使用 S/MIME（现行规则）
[ ] Authorization / Bearer token 不进长期明文日志
```

**S/MIME 与端到端边界：代理必须读的头字段保护不了**

```text
SIP 头字段（代理必读） -> 逐跳 TLS 保护
消息体（SDP / 文本 / 二进制） -> S/MIME 可提供端到端保护
两者叠加 = 链路安全 + 内容安全
```

```mermaid
flowchart TD
    A["收到挑战"] --> B{"401 还是 407"}
    B -->|401| C["UAS 或注册器 凭据写 Authorization"]
    B -->|407| D["代理 凭据写 Proxy-Authorization"]
    C --> E["选择双方共同支持的最强算法"]
    D --> E
    E --> F["拒绝 Basic 强制 qop"]
    F --> G["重发请求 CSeq 递增"]
```

### 10.8 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **Authorization**：UAC 对 401 挑战的应答头字段。
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **Digest**：HTTP Digest 挑战—响应认证框架，早期基础规则沿用。 （中文：摘要认证）
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **Identity**：用于携带可验证身份断言的机制。
- **realm**：Digest 挑战中的保护域字符串，界定凭据适用范围。 （中文：域（保护域））
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **UAC**：User Agent Client，发起请求并接收响应的逻辑角色。 （中文：用户代理客户端）
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **UAS**：User Agent Server，接收请求、校验并生成响应的逻辑角色。 （中文：用户代理服务器）
- **401**：401 Unauthorized，UAS/registrar 发起的认证挑战。
- **WWW-Authenticate**：401 响应中的挑战头字段，由 UAS/registrar 发出。
- **Proxy-Authorization**：UAC 对 407 挑战的应答头字段。
- **qop**：quality of protection，Digest 中指示保护级别（如 auth、auth-int）。 （中文：保护质量）
- **MIME**：MIME 体系，SIP 消息体借用的类型/编码框架。
- **multipart**：multipart 体类型，把多个体部分打包在一条消息里。
- **S/MIME**：基于 CMS 的签名/加密机制，用于保护 SIP 消息体。 （中文：安全 MIME）
- **CMS**：Cryptographic Message Syntax，S/MIME 底层的数据封装格式。 （中文：加密消息语法（Cryptographic Message Syntax））
- **Content-Disposition**：Content-Disposition 头字段，说明体的处置语义与 handling 参数。
- **Transaction**：事务，一个请求加所有响应（及相应 ACK）的可靠交付单元，跳-by-跳存在。 （中文：事务）
- **handling**：Content-Disposition 的参数，取值 optional 或 required，决定分部可否忽略。
- **Route**：Route 头字段列出请求必须经由的代理，顺序即经过顺序。 （中文：路由）
- **Record-Route**：Record-Route 由希望留在后续请求路径上的代理插入，最终成为对话的路由集。 （中文：路由记录）

### 10.9 本章小结

安全机制按层次分工：摘要认证解决「你是谁」，令牌解决「谁授权你」，TLS 与域证书解决「连的是不是正确的域」，S/MIME 解决「端到端内容是否被改动」。混用层次是多数安全缺陷的根源。
安全与认证各节共享同一条层间契约：先归一化、再判定、后释放；掌握这条顺序比单独记忆字段清单更有用。

**本章知识结构**

```mermaid
flowchart TD
    A["威胁模型"] --> B["摘要认证"]
    B --> C["多挑战与令牌"]
    A --> D["逐跳传输安全"]
    D --> E["端到端保护"]
    E --> F["隐私与局限"]
```

**本章习题**

1. 401 与 407 的凭据头字段分别是什么？错配时会出现什么现象？
2. 多个质询并存时应如何选择？把字段混合拼接为何不合规？
3. 为何代理必须读取的头字段无法用 S/MIME 端到端保护？

---

## 第11章 扩展机制

**本章提要**：本章按同类讲解能力协商、能力查询、事件通知、即时消息、呈现类扩展与连接身份。

**学习目标**：掌握扩展的声明、强制与拒绝规则；理解订阅—通知状态机的生命周期与边界条件；能够说明各扩展在基础状态机上的叠加位置。

**组织方式**：第 11 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 11.1 | 扩展通用模式 | 15 |
| 11.2 | 能力查询 | 14 |
| 11.3 | 事件通知 | 15 |
| 11.4 | 即时消息与消息会话 | 14 |
| 11.5 | 会话内与转介类方法 | 15 |
| 11.6 | 呈现类扩展 | 13 |
| 11.7 | 连接身份 | 6 |
| 11.8 | 形式化描述与状态图 | — |
| 11.9 | 本章术语精解 | — |
| 11.10 | 本章小结 | — |

> option tag、能力协商与事件框架

```mermaid
flowchart TD
    A["发起方声明 Supported"] --> B{"Require 中有未知 option tag"}
    B -->|是| C["回 420 并带 Unsupported"]
    B -->|否| D["按扩展规则处理"]
    C --> E["发起方去掉不支持的要求后重试"]
    D --> F["Allow 与 Allow-Events 显式声明能力"]
```

### 11.1 扩展通用模式

扩展通过 option tag 声明：Supported 表示本端可选支持，Require 表示对端必须理解，Proxy-Require 表示路径上代理必须理解。对端不支持时返回 420 并携带 Unsupported；请求需要某扩展才能处理时返回 421。
Allow 与 Allow-Events 分别报告支持的方法与事件包；405、501 与 489 响应中应携带相应能力列表。新方法与新头字段须通过注册表登记语义。
扩展不得改写基础状态机的层间契约：任何新增请求仍须由事务层交付，任何新增能力不得以破坏向后兼容的方式隐含启用。

| 环节 | 规则 |
| --- | --- |
| 能力声明 | Supported、Allow、Allow-Events 显式列出 |
| 强制要求 | Require 与 Proxy-Require 列出必须支持的 option tag |
| 拒绝 | 420 带 Unsupported；421 带 Require；489 用于事件包不匹配 |
| 登记 | option tag、事件包与取值由 IANA 注册表管理 |

```mermaid
flowchart TD
    A["UAC 声明 Supported"] --> B["UAS 回 Allow 与 Allow-Events"]
    B --> C{"Require 是否含未知标签"}
    C -->|是| D["420 带 Unsupported"]
    C -->|否| E["按扩展规则处理"]
```

#### 11.1.1 构造的 OPTIONS 请求的语义与实现

顺着扩展机制往下，构造的 OPTIONS 请求、处理的 OPTIONS 请求这一段要讲清楚的是：实现方可按有效期维护绑定，查询与刷新互不混淆。SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event。

换个角度看，Supported 的原理在于：让对端知道可以安全使用哪些扩展，但不强制；Supported 的实现要求是：未知标签应能安全忽略；出现 Require 时才需要强制检查。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Accept 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

把构造的 OPTIONS 请求、处理的 OPTIONS 请求的约束写成代码时，对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长；Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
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

- 构造的 OPTIONS 请求、处理的 OPTIONS 请求这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合构造的 OPTIONS 请求、处理的 OPTIONS 请求核对字段归属：Accept 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在构造的 OPTIONS 请求、处理的 OPTIONS 请求上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.1.2 引言的规则与判定

讨论引言、订阅时长时，实现方宜在相应报文中携带该字段并保持请求与响应一致。SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。

真正容易出错的有两处。Expires 的原理在于：把「状态保留多久」显式化，避免位置服务与订阅状态永不过期；Expires 的实现要求是：注册器可缩短但不应随意延长；423 + Min-Expires 给出下限。两处都得按同一套判定来实现。

顺着报文走一遍：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达。

NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为。把这些映射到代码里，还要记得terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在引言、订阅时长的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合引言、订阅时长核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在引言、订阅时长上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.1.3 节点行为的机制与边界

在扩展机制中，From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由。刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag，这也是节点行为、定义要处理的。

这里要注意两点。From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断；把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；解析节点行为、定义的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489；202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读节点行为、定义的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合节点行为、定义核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在节点行为、定义上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.1.4 描述的 SUBSCRIBE 行为的构造与处理

顺着扩展机制往下，描述的 SUBSCRIBE 行为、附加 SUBSCRIBE 头取值这一段要讲清楚的是：实现方可按形式化语法构造相应字段并补齐本层参数。事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态。

顺着描述的 SUBSCRIBE 行为、附加 SUBSCRIBE 头取值往下，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载；SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通。

把这条放到一次呼叫里看：在描述的 SUBSCRIBE 行为、附加 SUBSCRIBE 头取值上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale；UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 描述的 SUBSCRIBE 行为、附加 SUBSCRIBE 头取值的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合描述的 SUBSCRIBE 行为、附加 SUBSCRIBE 头取值核对：SUBSCRIBE 的语义是：它把「状态变化时通知我」变成可刷新、可终止的显式关系。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.1.5 刷新的订阅的状态与约束

刷新的订阅放在扩展机制里看，服务端可按事件包语义维护订阅状态。已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From。

规范在这一条上用的是可选级措辞。To 的原理在于：To tag 是区分分叉分支与建立对话的关键；换句话说，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。

一次典型的流程里，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 423 表示有效期低于注册器下限，按 Min-Expires 重发。

在扩展机制的实现里，接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份；共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 就刷新的订阅而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合刷新的订阅核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在刷新的订阅上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.1.6 退订的状态与约束

退订、初始 SUBSCRIBE 事务处理放在扩展机制里看，实现方不得在未完成本条校验的情况下进入下一处理阶段。共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE。

在退订、初始 SUBSCRIBE 事务处理这一节，event package 的原理在于：让 SUBSCRIBE/NOTIFY 框架保持通用，具体业务由事件包补充；event package 的实现要求是：包名通过 Event 头字段携带，并在 IANA 登记。两处指向的是同一个层间约定。

一次典型的流程里，收到 489 表示事件包不支持，以 Allow-Events 报告；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

映射到解析器或状态机上，有两点要记住。Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观；Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就退订、初始 SUBSCRIBE 事务处理而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合退订、初始 SUBSCRIBE 事务处理核对：收到 489 表示事件包不支持，以 Allow-Events 报告。
- 在退订、初始 SUBSCRIBE 事务处理上，收到 489 表示事件包不支持，以 Allow-Events 报告。

---

#### 11.1.7 确认的订阅创建的规则与判定

顺着扩展机制往下，确认的订阅创建、确认的订阅创建/刷新这一段要讲清楚的是：实现方须按事件包语义维护订阅状态。Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除。

顺着确认的订阅创建、确认的订阅创建/刷新往下，subscriber 的原理在于：负责维护订阅状态、刷新定时器、处理分叉带来的多个 NOTIFY；subscriber 的实现要求是：收到 481 时通常应重新订阅；收到 489 说明事件包不被支持。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；解析确认的订阅创建、确认的订阅创建/刷新的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性；CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在确认的订阅创建、确认的订阅创建/刷新的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合确认的订阅创建、确认的订阅创建/刷新核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在确认的订阅创建、确认的订阅创建/刷新上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.1.8 通知者 SUBSCRIBE 行为的流程与条件

通知者 SUBSCRIBE 行为、通知者 NOTIFY 行为放在扩展机制里看，通知者须按形式化语法构造相应字段并补齐本层参数。事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感。

规范在这一条上用的是强制级措辞。subscriber 的原理在于：负责维护订阅状态、刷新定时器、处理分叉带来的多个 NOTIFY；换句话说，subscriber 的实现要求是：收到 481 时通常应重新订阅；收到 489 说明事件包不被支持。

一次典型的流程里，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

在扩展机制的实现里，SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event；对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 看通知者 SUBSCRIBE 行为、通知者 NOTIFY 行为的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合通知者 SUBSCRIBE 行为、通知者 NOTIFY 行为核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在通知者 SUBSCRIBE 行为、通知者 NOTIFY 行为上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.1.9 Authentication/Authoriza的构造与处理

讨论Authentication/Authorization的 SUBSCRIBE requests、CANCEL requests时，To 的原理在于：To tag 是区分分叉分支与建立对话的关键。Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义。

真正容易出错的有两处。To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。两处都得按同一套判定来实现。

顺着报文走一遍：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变；收到 407 是代理的挑战，凭据写入 Proxy-Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。把这些映射到代码里，还要记得NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- Authentication/Authorization的 SUBSCRIBE requests、CANCEL requests的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合Authentication/Authorization的 SUBSCRIBE requests、CANCEL requests核对：收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。
- 在Authentication/Authorization的 SUBSCRIBE requests、CANCEL requests上，收到 401 是用户代理或注册器的挑战，凭据写入 Authorization；它不是最终失败，重发时 CSeq 递增而 Call-ID 与 From tag 不变。

---

#### 11.1.10 描述的 NOTIFY 行为的机制与边界

在扩展机制中，实现方须生成对应类别的响应并携带规定伴随字段。terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试，这也是描述的 NOTIFY 行为、代理 NOTIFY 行为要处理的。

这里要注意两点。NOTIFY 的原理在于：它是订阅关系里真正承载状态信息的请求，可在订阅被 200 确认之前就到达；NOTIFY 的实现要求是：带 Event 与 Subscription-State；订阅者需按 active/pending/terminated 与 reason 处理。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

容易忽略的是下面两点。刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag；NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读描述的 NOTIFY 行为、代理 NOTIFY 行为的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合描述的 NOTIFY 行为、代理 NOTIFY 行为核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在描述的 NOTIFY 行为、代理 NOTIFY 行为上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.1.11 检测 support SUBSCRIBE 与 N的流程与条件

在扩展机制中，订阅者须生成对应类别的响应并携带规定伴随字段。202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别，这也是检测 support SUBSCRIBE 与 NOTIFY、分叉要处理的。

放在扩展机制里，forking 的原理在于：支持「一个号码多设备同时响」与串行找人，但也带来响应聚合与放大风险；forking 的实现要求是：每个分支建独立客户端事务；按 6xx/2xx/最优响应的规则聚合。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；From 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

就检测 support SUBSCRIBE 与 NOTIFY、分叉而言，实现上要记住两点。事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态；Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 看检测 support SUBSCRIBE 与 NOTIFY、分叉的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合检测 support SUBSCRIBE 与 NOTIFY、分叉核对字段归属：From 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在检测 support SUBSCRIBE 与 NOTIFY、分叉上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.1.12 状态 Agents 与通知者 Migration的机制与边界

状态 Agents 与通知者 Migration、Polling Resource 状态放在扩展机制里看，订阅者宜按事件包语义维护订阅状态。UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值。

规范在这一条上用的是推荐级措辞。MESSAGE 的原理在于：它提供「一次请求带一段内容」的短消息模型，不建立对话；换句话说，MESSAGE 的实现要求是：端到端保护需 S/MIME；尺寸、失败处理与 MSRP 场景由后出规范细化。

一次典型的流程里，在状态 Agents 与通知者 Migration、Polling Resource 状态上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在扩展机制的实现里，已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From；接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读状态 Agents 与通知者 Migration、Polling Resource 状态的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合状态 Agents 与通知者 Migration、Polling Resource 状态核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.1.13 PINT Compatibility的流程与条件

PINT Compatibility、Appropriateness的使用放在扩展机制里看，实现方可按事件包语义维护订阅状态。共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时。

在PINT Compatibility、Appropriateness的使用这一节，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载；SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通。两处指向的是同一个层间约定。

一次典型的流程里，收到 489 表示事件包不支持，以 Allow-Events 报告；解析PINT Compatibility、Appropriateness的使用的报文时须先展开续折行，避免引号内逗号被误拆。

映射到解析器或状态机上，有两点要记住。共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE；Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 看PINT Compatibility、Appropriateness的使用的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合PINT Compatibility、Appropriateness的使用核对：收到 489 表示事件包不支持，以 Allow-Events 报告。
- 在PINT Compatibility、Appropriateness的使用上，收到 489 表示事件包不支持，以 Allow-Events 报告。

---

#### 11.1.14 事件包的状态与约束

在扩展机制中，实现方宜按逐跳或端到端保护边界处理该字段。Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入，这也是事件包、事件包 Responsibilities 要处理的。

放在扩展机制里，To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。这两处都不能靠对端容错来兜底。

到了实际流程中，在事件包、事件包 Responsibilities上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就事件包、事件包 Responsibilities而言，实现上要记住两点。Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除；若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就事件包、事件包 Responsibilities而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合事件包、事件包 Responsibilities核对：Event 的语义是：让同一对话内可以并行存在多个不同事件或同一事件的不同实例。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.1.15 Complete 状态信息的规则与判定

顺着扩展机制往下，Complete 状态信息、事件包名称这一段要讲清楚的是：实现方须按事件包语义维护订阅状态。CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值。

换个角度看，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载；SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在Complete 状态信息、事件包名称上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把Complete 状态信息、事件包名称的约束写成代码时，事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感；SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 在Complete 状态信息、事件包名称的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Complete 状态信息、事件包名称核对：Event 的语义是：让同一对话内可以并行存在多个不同事件或同一事件的不同实例。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 11.2 能力查询

OPTIONS 用于查询对端能力而不建立对话：请求可不含消息体，成功响应中以 Accept、Allow、Supported 等头字段报告可接受体类型、方法与扩展。
能力查询不得被当作心跳或注册使用；代理可自行应答本域能力，也可转发至目标 UA。

```mermaid
sequenceDiagram
    participant A as UAC
    participant B as UAS
    A->>B: OPTIONS
    B-->>A: 200 OK 带 Allow Accept Accept-Encoding Accept-Language
    Note over A,B: OPTIONS 不建立对话 响应码与若是 INVITE 时相同
```

#### 11.2.1 致谢的状态与约束

致谢、Notice Regarding Intellectual Property Rights放在扩展机制里看，Event 的原理在于：让同一对话内可以并行存在多个不同事件或同一事件的不同实例。对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。

在致谢、Notice Regarding Intellectual Property Rights这一节，Event 的实现要求是：SUBSCRIBE 与对应 NOTIFY 的 Event 必须匹配；未知事件包按 489 等处理；Event 值相同但 id 不同却当成同一订阅，会覆盖状态。两处指向的是同一个层间约定。

一次典型的流程里，在致谢、Notice Regarding Intellectual Property Rights上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义；SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就致谢、Notice Regarding Intellectual Property Rights而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合致谢、Notice Regarding Intellectual Property Rights核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.2.2 状态 Agents的机制与边界

在扩展机制中，实现方须按形式化语法构造相应字段并补齐本层参数。NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为，这也是状态 Agents、使用的 URI Retrieve 状态要处理的。

放在扩展机制里，notifier 的原理在于：负责鉴权、授权、生成状态信息，并在状态变化时主动推送；notifier 的实现要求是：SUBSCRIBE 的 200 OK 与第一条 NOTIFY 的顺序有明确规则；终止时要发 terminated 通知。这两处都不能靠对端容错来兜底。

到了实际流程中，在状态 Agents、使用的 URI Retrieve 状态上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就状态 Agents、使用的 URI Retrieve 状态而言，实现上要记住两点。terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试；刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读状态 Agents、使用的 URI Retrieve 状态的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合状态 Agents、使用的 URI Retrieve 状态核对：Authorization 的语义是：携带 username、realm、nonce、uri、response、qop 等计算结果。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.2.3 SUBSCRIBE 消息体的规则与判定

讨论SUBSCRIBE 消息体、NOTIFY 消息体时，实现方须按事件包语义维护订阅状态。NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489。

真正容易出错的有两处。Event 的原理在于：让同一对话内可以并行存在多个不同事件或同一事件的不同实例；Event 的实现要求是：SUBSCRIBE 与对应 NOTIFY 的 Event 必须匹配；未知事件包按 489 等处理。两处都得按同一套判定来实现。

顺着报文走一遍：收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达；解析SUBSCRIBE 消息体、NOTIFY 消息体的报文时须先展开续折行，避免引号内逗号被误拆。

202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别。把这些映射到代码里，还要记得事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 在SUBSCRIBE 消息体、NOTIFY 消息体的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合SUBSCRIBE 消息体、NOTIFY 消息体核对：收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达。
- 在SUBSCRIBE 消息体、NOTIFY 消息体上，收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达。

---

#### 11.2.4 订阅时长的状态与约束

在扩展机制中，实现方宜按事件包语义维护订阅状态。Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale，这也是订阅时长、Rate的 notifications 要处理的。

放在扩展机制里，事件通知早期框架的原理在于：阅读价值在于理解老设备行为与差异；事件通知早期框架的实现要求是：新项目不应以它为实现依据。这两处都不能靠对端容错来兜底。

到了实际流程中，在订阅时长、Rate的 notifications上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就订阅时长、Rate的 notifications而言，实现上要记住两点。UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值；已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就订阅时长、Rate的 notifications而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合订阅时长、Rate的 notifications核对：subscription 的语义是：它借用 SIP 对话作为上下文，但生命周期由 Expires 与 Subscription-State 控制。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.2.5 通知者 generation的 NOTIFY r的构造与处理

讨论通知者 generation的 NOTIFY requests、订阅者 processing的 NOTIFY requests时，实现方须按事件包语义维护订阅状态。接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份。

再往下看，SUBSCRIBE 的原理在于：它把「状态变化时通知我」变成可刷新、可终止的显式关系；SUBSCRIBE 的实现要求是：带 Event、Expires；刷新即重发；Expires: 0 退订；可创建对话用法。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

通知者 generation的 NOTIFY requests、订阅者 processing的 NOTIFY requests映射到代码里，共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时；共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 通知者 generation的 NOTIFY requests、订阅者 processing的 NOTIFY requests的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合通知者 generation的 NOTIFY requests、订阅者 processing的 NOTIFY requests核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在通知者 generation的 NOTIFY requests、订阅者 processing的 NOTIFY requests上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.2.6 接入 Control的机制与边界

接入 Control、Replay Attacks放在扩展机制里看，实现方宜按对应挑战方与凭据字段完成认证。Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观。

规范在这一条上用的是推荐级措辞。Contact 的原理在于：注册时它建立绑定；会话建立时它成为对话远端目标，供对端绕过代理发后续请求；换句话说，Contact 的实现要求是：可带 expires、q、+sip.instance、reg-id、ob 等参数；2xx 里的 Contact 决定 ACK/BYE 的 Request-URI。

一次典型的流程里，在接入 Control、Replay Attacks上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在扩展机制的实现里，Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入；Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 读接入 Control、Replay Attacks的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合接入 Control、Replay Attacks核对：notifier 的语义是：负责鉴权、授权、生成状态信息，并在状态变化时主动推送。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.2.7 Denial-of-Service attacks的状态与约束

在扩展机制中，实现方宜按对应挑战方与凭据字段完成认证。若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性，这也是 Denial-of-Service attacks、Man-in-the middle attacks 要处理的。

放在扩展机制里，Require 的原理在于：把「能力声明」升级为「能力强制」，失败时对方必须明确拒绝；Require 的实现要求是：对方不支持时回 420 Bad Extension + Unsupported；检查在业务处理之前。这两处都不能靠对端容错来兜底。

到了实际流程中，在Denial-of-Service attacks、Man-in-the middle attacks上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就Denial-of-Service attacks、Man-in-the middle attacks而言，实现上要记住两点。CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值；事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 就Denial-of-Service attacks、Man-in-the middle attacks而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合Denial-of-Service attacks、Man-in-the middle attacks核对：SUBSCRIBE 的语义是：它把「状态变化时通知我」变成可刷新、可终止的显式关系。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.2.8 注册信息的规则与判定

顺着扩展机制往下，注册信息、注册 Template这一段要讲清楚的是：Require 的原理在于：把「能力声明」升级为「能力强制」，失败时对方必须明确拒绝。SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event。

换个角度看，Require 的实现要求是：对方不支持时回 420 Bad Extension + Unsupported；检查在业务处理之前；把 Require 当 Supported 用，或静默忽略，会破坏扩展语义。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：Subject 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析注册信息、注册 Template的报文时须先展开续折行，避免引号内逗号被误拆。

把注册信息、注册 Template的约束写成代码时，对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长；Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在注册信息、注册 Template的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合注册信息、注册 Template核对字段归属：Subject 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.2.9 响应码的规则与判定

讨论响应码、New 响应码时，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。

再往下看，SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达；收到 489 表示事件包不支持，以 Allow-Events 报告。

响应码、New 响应码映射到代码里，NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为；terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在响应码、New 响应码的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合响应码、New 响应码核对：收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达。
- 在响应码、New 响应码上，收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达。

---

#### 11.2.10 New 方法的规则与判定

顺着扩展机制往下，New 方法、New Headers这一段要讲清楚的是：Contact 的原理在于：注册时它建立绑定；会话建立时它成为对话远端目标，供对端绕过代理发后续请求。刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag。

顺着New 方法、New Headers往下，Contact 的实现要求是：可带 expires、q、+sip.instance、reg-id、ob 等参数；2xx 里的 Contact 决定 ACK/BYE 的 Request-URI；代理为了「留在路径里」而删掉 Contact 是错的，正确做法是插 Record-Route。

把这条放到一次呼叫里看：收到 415 表示体类型不支持；收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

实现上，NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489；202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在New 方法、New Headers的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合New 方法、New Headers核对：收到 415 表示体类型不支持。
- 在New 方法、New Headers上，收到 415 表示体类型不支持。

---

#### 11.2.11 事件 header的流程与条件

在扩展机制中，实现方须按有效期维护绑定，查询与刷新互不混淆。事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态，这也是事件 header、Allow-Events 头要处理的。

这里要注意两点。Retry-After 的原理在于：把「暂时不行」与「永远不行」区分开，保护过载节点；Retry-After 的实现要求是：UAC 应退避并尊重该值； 在 flow 失败恢复中也用到相关语义。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，Event 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析事件 header、Allow-Events 头的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale；UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看事件 header、Allow-Events 头的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合事件 header、Allow-Events 头核对字段归属：Event 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.2.12 202 被接受响应 Code的机制与边界

202 被接受响应 Code、489 Bad 事件响应 Code放在扩展机制里看，202 的原理在于：早期框架用它区分「已接受」与「已确认」，现行框架认为二者没有差别。已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From。

这一节以界定概念为主。202 的实现要求是：实现须把收到的 202 当 200，且自身不得生成 202；订阅确认后通知者立即发 NOTIFY；换句话说，继续按 202 的旧语义开发，会与现行设备不互通。

一次典型的流程里，收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达；收到 489 表示事件包不支持，以 Allow-Events 报告。

在扩展机制的实现里，接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份；共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 读202 被接受响应 Code、489 Bad 事件响应 Code的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合202 被接受响应 Code、489 Bad 事件响应 Code核对：收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达。
- 在202 被接受响应 Code、489 Bad 事件响应 Code上，收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达。

---

#### 11.2.13 规范性参考文献的语义与实现

读扩展机制的规范文档时，要分清「本规范规定了什么」与「本规范引用了什么」，前者可落成代码分支，后者须回到被引用的规范核对。共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE。

真正容易出错的有两处。To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。两处都得按同一套判定来实现。

顺着报文走一遍：读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观。把这些映射到代码里，还要记得Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 规范性参考文献、资料性参考文献这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合规范性参考文献、资料性参考文献核对：事件通知早期框架的语义是：阅读价值在于理解老设备行为与差异。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.2.14 SUBSCRIBE的语义与实现

顺着扩展机制往下，SUBSCRIBE、定义这一段要讲清楚的是：SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除。

换个角度看，SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；解析SUBSCRIBE、定义的报文时须先展开续折行，避免引号内逗号被误拆。

把SUBSCRIBE、定义的约束写成代码时，若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性；CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- SUBSCRIBE、定义这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合SUBSCRIBE、定义核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在SUBSCRIBE、定义上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

### 11.3 事件通知

框架由订阅者与通知者构成：SUBSCRIBE 表达对某事件包的兴趣并给出有效期，通知者在状态变化时以 NOTIFY 推送当前状态。Event 头字段标识事件包并可带 id 参数，Subscription-State 给出订阅状态、有效期与终止 reason，Allow-Events 报告支持的事件包。

| 要素 | 规则 |
| --- | --- |
| Event | 每个 Event 头字段恰好列一个事件包名，带 id 与不带 id 不匹配 |
| 200 OK 之后 | 立即发送第一封 NOTIFY，并启动 Timer N 为 64*T1 |
| Subscription-State | 报告 active、pending、terminated 与 reason |
| 终止 | terminated 不带 expires；reason 决定是否重试 |
| 兼容 | 202 弃用，按 200 处理 |

```mermaid
sequenceDiagram
    participant U as 订阅者
    participant N as 通知者
    U->>N: SUBSCRIBE 带 Event 与 Expires
    N-->>U: 200 OK
    N->>U: NOTIFY 携带当前状态
    U-->>N: 200 OK
    N->>U: NOTIFY 状态变化
    U-->>N: 200 OK
```

#### 11.3.1 SIP 方法事件通知的状态与约束

SIP 方法事件通知、检测支持 SIP 事件放在扩展机制里看，实现方须在相应报文中携带该字段并保持请求与响应一致。事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感。

在SIP 方法事件通知、检测支持 SIP 事件这一节，subscription 的原理在于：它借用 SIP 对话作为上下文，但生命周期由 Expires 与 Subscription-State 控制；subscription 的实现要求是：创建→刷新→终止；分叉时可能出现多个通知者。两处指向的是同一个层间约定。

一次典型的流程里，在SIP 方法事件通知、检测支持 SIP 事件上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event；对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就SIP 方法事件通知、检测支持 SIP 事件而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合SIP 方法事件通知、检测支持 SIP 事件核对：Event 的语义是：让同一对话内可以并行存在多个不同事件或同一事件的不同实例。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.3.2 订阅时长的构造与处理

顺着扩展机制往下，订阅时长这一段要讲清楚的是：实现方宜在相应报文中携带该字段并保持请求与响应一致。Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义。

顺着订阅时长往下，事件通知现行框架的原理在于：它重写了订阅状态机、头字段语义、鉴权与分叉处理，是事件类业务的唯一现行依据；事件通知现行框架的实现要求是：新实现以现行规则为准；现行规则仅作历史兼容注记。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；解析订阅时长的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败；NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 订阅时长的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合订阅时长核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在订阅时长上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.3.3 附加 SUBSCRIBE 头字段取值的规则与判定

顺着扩展机制往下，附加 SUBSCRIBE 头字段取值、分叉的 SUBSCRIBE 请求这一段要讲清楚的是：实现方可按形式化语法构造相应字段并补齐本层参数。terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试。

换个角度看，forking 的原理在于：支持「一个号码多设备同时响」与串行找人，但也带来响应聚合与放大风险；forking 的实现要求是：每个分支建独立客户端事务；按 6xx/2xx/最优响应的规则聚合。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

把附加 SUBSCRIBE 头字段取值、分叉的 SUBSCRIBE 请求的约束写成代码时，刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag；NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在附加 SUBSCRIBE 头字段取值、分叉的 SUBSCRIBE 请求的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合附加 SUBSCRIBE 头字段取值、分叉的 SUBSCRIBE 请求核对字段归属：From 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在附加 SUBSCRIBE 头字段取值、分叉的 SUBSCRIBE 请求上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.3.4 NOTIFY的机制与边界

NOTIFY、NOTIFY 请求消息体放在扩展机制里看，实现方须按事件包语义维护订阅状态。202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别。

在NOTIFY、NOTIFY 请求消息体这一节，NOTIFY 的原理在于：它是订阅关系里真正承载状态信息的请求，可在订阅被 200 确认之前就到达；NOTIFY 的实现要求是：带 Event 与 Subscription-State；订阅者需按 active/pending/terminated 与 reason 处理。两处指向的是同一个层间约定。

一次典型的流程里，在NOTIFY、NOTIFY 请求消息体上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态；Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 读NOTIFY、NOTIFY 请求消息体的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合NOTIFY、NOTIFY 请求消息体核对：NOTIFY 的语义是：它是订阅关系里真正承载状态信息的请求，可在订阅被 200 确认之前就到达。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.3.5 节点行为的构造与处理

顺着扩展机制往下，节点行为、订阅者行为这一段要讲清楚的是：To 的原理在于：To tag 是区分分叉分支与建立对话的关键。UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值。

换个角度看，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；收到 489 表示事件包不支持，以 Allow-Events 报告。

把节点行为、订阅者行为的约束写成代码时，已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From；接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 节点行为、订阅者行为的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合节点行为、订阅者行为核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在节点行为、订阅者行为上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.3.6 Creating 与 Maintaining 订阅的机制与边界

Creating 与 Maintaining 订阅、订阅 Establishment 与 Maintenance放在扩展机制里看，实现方不得在未完成本条校验的情况下进入下一处理阶段。共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时。

规范在这一条上用的是禁止级措辞。Event 的原理在于：让同一对话内可以并行存在多个不同事件或同一事件的不同实例；换句话说，Event 的实现要求是：SUBSCRIBE 与对应 NOTIFY 的 Event 必须匹配；未知事件包按 489 等处理。

一次典型的流程里，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；解析Creating 与 Maintaining 订阅、订阅 Establishment 与 Maintenance的报文时须先展开续折行，避免引号内逗号被误拆。

在扩展机制的实现里，共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE；Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 读Creating 与 Maintaining 订阅、订阅 Establishment 与 Maintenance的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合Creating 与 Maintaining 订阅、订阅 Establishment 与 Maintenance核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在Creating 与 Maintaining 订阅、订阅 Establishment 与 Maintenance上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.3.7 刷新的订阅的状态与约束

在扩展机制中，订阅者须按定时器释放状态并停止后续重传。Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入，这也是刷新的订阅要处理的。

放在扩展机制里，To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 404 属请求失败，修正本请求后重试，不得沿用原报文直接重发；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

就刷新的订阅而言，实现上要记住两点。Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除；若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 就刷新的订阅而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合刷新的订阅核对：收到 404 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在刷新的订阅上，收到 404 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.3.8 确认的订阅创建的机制与边界

在扩展机制中，订阅者宜生成对应类别的响应并携带规定伴随字段。CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值，这也是确认的订阅创建、确认的订阅创建/刷新要处理的。

放在扩展机制里，subscriber 的原理在于：负责维护订阅状态、刷新定时器、处理分叉带来的多个 NOTIFY；subscriber 的实现要求是：收到 481 时通常应重新订阅；收到 489 说明事件包不被支持。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；T1 的取值决定状态保留到何时（基本时间单位，约 500ms；所有定时器由它派生）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

就确认的订阅创建、确认的订阅创建/刷新而言，实现上要记住两点。事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感；SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读确认的订阅创建、确认的订阅创建/刷新的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合确认的订阅创建、确认的订阅创建/刷新核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在确认的订阅创建、确认的订阅创建/刷新上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.3.9 接收与处理状态信息的构造与处理

顺着扩展机制往下，接收与处理状态信息、通知者行为这一段要讲清楚的是：实现方须在相应报文中携带该字段并保持请求与响应一致。对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。

顺着接收与处理状态信息、通知者行为往下，NOTIFY 的原理在于：它是订阅关系里真正承载状态信息的请求，可在订阅被 200 确认之前就到达；NOTIFY 的实现要求是：带 Event 与 Subscription-State；订阅者需按 active/pending/terminated 与 reason 处理。

把这条放到一次呼叫里看：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Timer F 的取值决定状态保留到何时（非 INVITE 客户端总超时，64*T1）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

实现上，Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义；SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 接收与处理状态信息、通知者行为的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合接收与处理状态信息、通知者行为核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在接收与处理状态信息、通知者行为上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.3.10 代理行为的流程与条件

代理行为、通用行为放在扩展机制里看，实现方可按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为。

在代理行为、通用行为这一节，notifier 的原理在于：负责鉴权、授权、生成状态信息，并在状态变化时主动推送；notifier 的实现要求是：SUBSCRIBE 的 200 OK 与第一条 NOTIFY 的顺序有明确规则；终止时要发 terminated 通知。两处指向的是同一个层间约定。

一次典型的流程里，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；解析代理行为、通用行为的报文时须先展开续折行，避免引号内逗号被误拆。

映射到解析器或状态机上，有两点要记住。terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试；刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 看代理行为、通用行为的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合代理行为、通用行为核对：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。
- 在代理行为、通用行为上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.3.11 Polling Resource 状态的流程与条件

Polling Resource 状态、状态 Deltas放在扩展机制里看，实现方宜按对应挑战方与凭据字段完成认证。NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489。

规范在这一条上用的是推荐级措辞。subscription 的原理在于：它借用 SIP 对话作为上下文，但生命周期由 Expires 与 Subscription-State 控制；换句话说，subscription 的实现要求是：创建→刷新→终止；分叉时可能出现多个通知者。

一次典型的流程里，在Polling Resource 状态、状态 Deltas上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在扩展机制的实现里，202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别；事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 看Polling Resource 状态、状态 Deltas的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Polling Resource 状态、状态 Deltas核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.3.12 Allow-Events 头字段使用的语义与实现

顺着扩展机制往下，Allow-Events 头字段使用、Using GRUUs 路由 Devices这一段要讲清楚的是：通知者须在相应报文中携带该字段并保持请求与响应一致。Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale。

换个角度看，Event 的原理在于：让同一对话内可以并行存在多个不同事件或同一事件的不同实例；Event 的实现要求是：SUBSCRIBE 与对应 NOTIFY 的 Event 必须匹配；未知事件包按 489 等处理。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 489 表示事件包不支持，以 Allow-Events 报告；收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

把Allow-Events 头字段使用、Using GRUUs 路由 Devices的约束写成代码时，UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值；已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- Allow-Events 头字段使用、Using GRUUs 路由 Devices这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Allow-Events 头字段使用、Using GRUUs 路由 Devices核对：收到 489 表示事件包不支持，以 Allow-Events 报告。
- 在Allow-Events 头字段使用、Using GRUUs 路由 Devices上，收到 489 表示事件包不支持，以 Allow-Events 报告。

---

#### 11.3.13 CANCEL 请求 SUBSCRIBE 与 NO的规则与判定

顺着扩展机制往下，CANCEL 请求 SUBSCRIBE 与 NOTIFY 事务、SUBSCRIBE 请求消息体这一段要讲清楚的是：UAS 须按事务匹配键完成匹配后再进入后续处理。接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份。

换个角度看，Transaction 的原理在于：它把丢包、重传、超时收敛在一层，上层 TU 只看到「最终响应」；Transaction 的实现要求是：由 Via 的 branch + sent-by + CSeq 方法匹配；每个代理跳各有自己的事务。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在CANCEL 请求 SUBSCRIBE 与 NOTIFY 事务、SUBSCRIBE 请求消息体上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把CANCEL 请求 SUBSCRIBE 与 NOTIFY 事务、SUBSCRIBE 请求消息体的约束写成代码时，共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时；共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在CANCEL 请求 SUBSCRIBE 与 NOTIFY 事务、SUBSCRIBE 请求消息体的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合CANCEL 请求 SUBSCRIBE 与 NOTIFY 事务、SUBSCRIBE 请求消息体核对：SUBSCRIBE 的语义是：它把「状态变化时通知我」变成可刷新、可终止的显式关系。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.3.14 事件包的规则与判定

讨论事件包、事件包 Responsibilities时，To 的原理在于：To tag 是区分分叉分支与建立对话的关键。Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观。

再往下看，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：在事件包、事件包 Responsibilities上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

事件包、事件包 Responsibilities映射到代码里，Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入；Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在事件包、事件包 Responsibilities的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合事件包、事件包 Responsibilities核对：Event 的语义是：让同一对话内可以并行存在多个不同事件或同一事件的不同实例。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.3.15 事件 Template-Packages的规则与判定

顺着扩展机制往下，事件 Template-Packages、Amount的状态 Be Conveyed这一段要讲清楚的是：实现方须按形式化语法构造相应字段并补齐本层参数。若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性。

顺着事件 Template-Packages、Amount的状态 Be Conveyed往下，Event 的原理在于：让同一对话内可以并行存在多个不同事件或同一事件的不同实例；Event 的实现要求是：SUBSCRIBE 与对应 NOTIFY 的 Event 必须匹配；未知事件包按 489 等处理。

把这条放到一次呼叫里看：在事件 Template-Packages、Amount的状态 Be Conveyed上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值；事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在事件 Template-Packages、Amount的状态 Be Conveyed的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合事件 Template-Packages、Amount的状态 Be Conveyed核对：Event 的语义是：让同一对话内可以并行存在多个不同事件或同一事件的不同实例。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 11.4 即时消息与消息会话

MESSAGE 承载即时消息类内容，不建立对话；消息会话中继用于有状态的消息序列，其控制信息与消息内容的保护范围不同。
端到端加密可保护消息体，但投递所需的路由信息必须可见；解密失败按专门响应报告。把即时消息当作会话建立流程会误用事务与对话状态。

| 项目 | 规则 |
| --- | --- |
| MESSAGE | 通常限制整条消息 1300 字节，超出改用 MSRP |
| 签名首选 | application/pkcs7-mime，避免 multipart/signed 被中间设备改写 |
| 既签名又加密 | 先签名后加密，SignedData 封装进 AuthEnvelopedData |
| MSRP | 每个 chunk 必须带含总长度的 Byte-Range |

```mermaid
flowchart TD
    A["即时消息"] --> B{"是否超过 1300 字节"}
    B -->|是| C["改用 MSRP 分块传输"]
    B -->|否| D["SIP MESSAGE 承载"]
    D --> E["既签名又加密时先签名后加密"]
```

#### 11.4.1 Rate的 Notifications的流程与条件

在扩展机制中，通知者宜按形式化语法构造相应字段并补齐本层参数。SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event，这也是 Rate的 Notifications、示例要处理的。

放在扩展机制里，event package 的原理在于：让 SUBSCRIBE/NOTIFY 框架保持通用，具体业务由事件包补充；event package 的实现要求是：包名通过 Event 头字段携带，并在 IANA 登记。这两处都不能靠对端容错来兜底。

到了实际流程中，在Rate的 Notifications、示例上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就Rate的 Notifications、示例而言，实现上要记住两点。对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长；Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看Rate的 Notifications、示例的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合Rate的 Notifications、示例核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.4.2 状态 Aggregation的机制与边界

状态 Aggregation、使用的 URI Retrieve 状态放在扩展机制里看，实现方须按形式化语法构造相应字段并补齐本层参数。SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。

规范在这一条上用的是强制级措辞。Authorization 的原理在于：携带 username、realm、nonce、uri、response、qop 等计算结果；换句话说，Authorization 的实现要求是：重发请求时 CSeq 递增，Call-ID 与 From tag 保持不变。

一次典型的流程里，在状态 Aggregation、使用的 URI Retrieve 状态上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在扩展机制的实现里，NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为；terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 读状态 Aggregation、使用的 URI Retrieve 状态的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合状态 Aggregation、使用的 URI Retrieve 状态核对：Event 的语义是：让同一对话内可以并行存在多个不同事件或同一事件的不同实例。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.4.3 通知者处理的 SUBSCRIBE 请求的状态与约束

通知者处理的 SUBSCRIBE 请求、订阅者处理的 NOTIFY 请求放在扩展机制里看，实现方须按事件包语义维护订阅状态。刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag。

规范在这一条上用的是强制级措辞。NOTIFY 的原理在于：它是订阅关系里真正承载状态信息的请求，可在订阅被 200 确认之前就到达；换句话说，NOTIFY 的实现要求是：带 Event 与 Subscription-State；订阅者需按 active/pending/terminated 与 reason 处理。

一次典型的流程里，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

在扩展机制的实现里，NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489；202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就通知者处理的 SUBSCRIBE 请求、订阅者处理的 NOTIFY 请求而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合通知者处理的 SUBSCRIBE 请求、订阅者处理的 NOTIFY 请求核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在通知者处理的 SUBSCRIBE 请求、订阅者处理的 NOTIFY 请求上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.4.4 通知者 generation的 NOTIFY r的语义与实现

讨论通知者 generation的 NOTIFY requests、通知者 Privacy 机制时，通知者宜生成对应类别的响应并携带规定伴随字段。事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态。

真正容易出错的有两处。Authorization 的原理在于：携带 username、realm、nonce、uri、response、qop 等计算结果；Authorization 的实现要求是：重发请求时 CSeq 递增，Call-ID 与 From tag 保持不变。两处都得按同一套判定来实现。

顺着报文走一遍：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 600 是全局结论，代理应停止分叉并向上游返回。

Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale。把这些映射到代码里，还要记得UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 通知者 generation的 NOTIFY requests、通知者 Privacy 机制这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合通知者 generation的 NOTIFY requests、通知者 Privacy 机制核对：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在通知者 generation的 NOTIFY requests、通知者 Privacy 机制上，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.4.5 Denial-of-Service Attacks的语义与实现

讨论Denial-of-Service Attacks、Replay Attacks时，实现方宜按形式化语法构造相应字段并补齐本层参数。已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From。

真正容易出错的有两处。SUBSCRIBE 的原理在于：它把「状态变化时通知我」变成可刷新、可终止的显式关系；SUBSCRIBE 的实现要求是：带 Event、Expires；刷新即重发；Expires: 0 退订；可创建对话用法。两处都得按同一套判定来实现。

顺着报文走一遍：在Denial-of-Service Attacks、Replay Attacks上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份。把这些映射到代码里，还要记得共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- Denial-of-Service Attacks、Replay Attacks这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Denial-of-Service Attacks、Replay Attacks核对：SUBSCRIBE 的语义是：它把「状态变化时通知我」变成可刷新、可终止的显式关系。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.4.6 Confidentiality的规则与判定

顺着扩展机制往下，Confidentiality、注册项考量这一段要讲清楚的是：实现方宜按形式化语法构造相应字段并补齐本层参数。共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE。

顺着Confidentiality、注册项考量往下，Contact 的原理在于：注册时它建立绑定；会话建立时它成为对话远端目标，供对端绕过代理发后续请求；Contact 的实现要求是：可带 expires、q、+sip.instance、reg-id、ob 等参数；2xx 里的 Contact 决定 ACK/BYE 的 Request-URI。

把这条放到一次呼叫里看：在Confidentiality、注册项考量上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观；Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 在Confidentiality、注册项考量的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Confidentiality、注册项考量核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.4.7 注册 Template的构造与处理

讨论注册 Template、原因码时，subscription 的原理在于：它借用 SIP 对话作为上下文，但生命周期由 Expires 与 Subscription-State 控制。Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除。

再往下看，subscription 的实现要求是：创建→刷新→终止；分叉时可能出现多个通知者；把订阅与对话、会话三者混为一谈，是事件类业务最常见的设计错误。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：Subject 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析注册 Template、原因码的报文时须先展开续折行，避免引号内逗号被误拆。

注册 Template、原因码映射到代码里，若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性；CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 注册 Template、原因码的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合注册 Template、原因码核对字段归属：Subject 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.4.8 头字段 Names的流程与条件

头字段 Names、New 头字段放在扩展机制里看，实现方可在相应报文中携带该字段并保持请求与响应一致。事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感。

规范在这一条上用的是可选级措辞。NOTIFY 的原理在于：它是订阅关系里真正承载状态信息的请求，可在订阅被 200 确认之前就到达；换句话说，NOTIFY 的实现要求是：带 Event 与 Subscription-State；订阅者需按 active/pending/terminated 与 reason 处理。

一次典型的流程里，在头字段 Names、New 头字段上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在扩展机制的实现里，SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event；对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 看头字段 Names、New 头字段的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合头字段 Names、New 头字段核对：compact form 的语义是：减小消息体积，在 UDP 分片与低带宽链路有实际价值。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.4.9 响应码的机制与边界

在扩展机制中，实现方须按形式化语法构造相应字段并补齐本层参数。Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义，这也是响应码、New 响应码要处理的。

这里要注意两点。NOTIFY 的原理在于：它是订阅关系里真正承载状态信息的请求，可在订阅被 200 确认之前就到达；NOTIFY 的实现要求是：带 Event 与 Subscription-State；订阅者需按 active/pending/terminated 与 reason 处理。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达；收到 489 表示事件包不支持，以 Allow-Events 报告。

容易忽略的是下面两点。SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败；NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 读响应码、New 响应码的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合响应码、New 响应码核对：收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达。
- 在响应码、New 响应码上，收到 202 表示订阅已接受但尚未最终确认，NOTIFY 可能先于订阅确认到达。

---

#### 11.4.10 事件头字段的语义与实现

顺着扩展机制往下，事件头字段、增广 BNF 定义这一段要讲清楚的是：实现方须按事件包语义维护订阅状态。terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试。

顺着事件头字段、增广 BNF 定义往下，handling 的原理在于：告诉接收方「看不懂这个体时能不能安全忽略」；handling 的实现要求是：required 且不支持时应按规范报告；optional 可跳过该部分继续处理其它部分。

把这条放到一次呼叫里看：Event 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析事件头字段、增广 BNF 定义的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag；NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 事件头字段、增广 BNF 定义这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合事件头字段、增广 BNF 定义核对字段归属：Event 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.4.11 规范性参考文献的机制与边界

读扩展机制的规范文档时，要分清「本规范规定了什么」与「本规范引用了什么」，前者可落成代码分支，后者须回到被引用的规范核对。202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别。

这里要注意两点。实现方宜按定时器释放状态并停止后续重传；SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

容易忽略的是下面两点。事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态；Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读规范性参考文献、资料性参考文献的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合规范性参考文献、资料性参考文献核对：收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在规范性参考文献、资料性参考文献上，收到 481 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.4.12 引言的规则与判定

顺着扩展机制往下，引言、要求这一段要讲清楚的是：Session 的原理在于：SIP 只负责协商与生命周期，媒体本身走独立通道。UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值。

顺着引言、要求往下，Session 的实现要求是：offer/answer 放在 INVITE/2xx（或相应扩展）消息体里；本书不展开 SDP 完整规范；把「会话建立成功」等同于「媒体已连通」是诊断中最常见的误判。

把这条放到一次呼叫里看：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定。

实现上，已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From；接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 在引言、要求的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合引言、要求核对字段归属：Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定。
- 在引言、要求上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 11.4.13 Allow Alert-Info 临时响应的机制与边界

在扩展机制中，代理可按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时，这也是 Allow Alert-Info 临时响应、代理可以 Alter Alert-Info 头字段要处理的。

放在扩展机制里，INVITE 的原理在于：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK；INVITE 的实现要求是：初始 INVITE 携带 offer、Contact；UAC 需处理 1xx/2xx/3xx/4xx/5xx/6xx。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

就Allow Alert-Info 临时响应、代理可以 Alter Alert-Info 头字段而言，实现上要记住两点。共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE；Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 读Allow Alert-Info 临时响应、代理可以 Alter Alert-Info 头字段的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合Allow Alert-Info 临时响应、代理可以 Alter Alert-Info 头字段核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在Allow Alert-Info 临时响应、代理可以 Alter Alert-Info 头字段上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 11.4.14 普通的状态与约束

普通、外部放在扩展机制里看，From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由。Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入。

在普通、外部这一节，From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断；把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。两处指向的是同一个层间约定。

一次典型的流程里，在普通、外部上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除；若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 就普通、外部而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合普通、外部核对：Alert-Info 的语义是：早期基础规则中通常指向具体资源；现行规则扩展为语义 URN 并放宽出现位置与代理改写。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 11.5 会话内与转介类方法

REFER 请求对端向第三方发起请求，形成独立的引用关系；INFO 承载会话内辅助信息；UPDATE 可在对话建立前后修改会话参数并参与目标刷新；PRACK 用于确认可靠临时响应，其完整机制不在本书范围内。
此类方法不改变事务层规则：每个请求仍对应独立事务，对话内方法仍须遵守序号与 glare 规则。

| 方法 | 用途 | 要点 |
| --- | --- | --- |
| UPDATE | 对话内修改会话参数或目标刷新 | 可在早期对话中使用 |
| INFO | 承载会话内辅助信息 | 扩展方法，不改变会话描述 |
| REFER | 请求对端向第三方发起请求 | 与 Replaces 配合完成转移 |
| PRACK | 确认可靠临时响应 | 依附临时响应 |

```mermaid
flowchart LR
    A["UPDATE"] --> B["修改会话参数或刷新目标"]
    C["INFO"] --> D["承载辅助信息"]
    E["REFER"] --> F["转介到第三方"]
    G["PRACK"] --> H["确认可靠临时响应"]
```

#### 11.5.1 扩展 Rules的规则与判定

顺着扩展机制往下，扩展 Rules、通用扩展 Rules这一段要讲清楚的是：实现方须按形式化语法构造相应字段并补齐本层参数。CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值。

换个角度看，的原理在于：把「播放哪个铃音资源」解耦成「表达哪类提示语义」，由 UA 按本地策略渲染；的实现要求是：urn:alert: 系列取值；代理可按策略替换；临时响应中也可出现。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：Organization 的语义是：发起方组织信息，生成方与可修改方须按逐跳／端到端分别判定；解析扩展 Rules、通用扩展 Rules的报文时须先展开续折行，避免引号内逗号被误拆。

把扩展 Rules、通用扩展 Rules的约束写成代码时，事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感；SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 在扩展 Rules、通用扩展 Rules的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合扩展 Rules、通用扩展 Rules核对字段归属：Organization 的语义是：发起方组织信息，生成方与可修改方须按逐跳／端到端分别判定。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.2 示例的流程与条件

示例、示例 1放在扩展机制里看，To 的原理在于：To tag 是区分分叉分支与建立对话的关键。对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。

在示例、示例 1这一节，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。两处指向的是同一个层间约定。

一次典型的流程里，Priority 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析示例、示例 1的报文时须先展开续折行，避免引号内逗号被误拆。

映射到解析器或状态机上，有两点要记住。Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义；SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 看示例、示例 1的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合示例、示例 1核对字段归属：Priority 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.3 Subsetting 既有 URN的状态与约束

在扩展机制中，的原理在于：把「播放哪个铃音资源」解耦成「表达哪类提示语义」，由 UA 按本地策略渲染。NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为，这也是 Subsetting 既有 URN、Subsetting Private 扩展 URN 要处理的。

放在扩展机制里，的实现要求是：urn:alert: 系列取值；代理可按策略替换；临时响应中也可出现；仍只按 URL 下载铃音，会把语义型提示当成固定资源，跨厂商不互通。这两处都不能靠对端容错来兜底。

到了实际流程中，在Subsetting 既有 URN、Subsetting Private 扩展 URN上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就Subsetting 既有 URN、Subsetting Private 扩展 URN而言，实现上要记住两点。terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试；刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 就Subsetting 既有 URN、Subsetting Private 扩展 URN而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合Subsetting 既有 URN、Subsetting Private 扩展 URN核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.4 New Value 之内 alert-categ的机制与边界

New Value 之内 alert-category、New alert-category放在扩展机制里看，To 的原理在于：To tag 是区分分叉分支与建立对话的关键。NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489。

这一节以界定概念为主。To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；换句话说，UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。

一次典型的流程里，在New Value 之内 alert-category、New alert-category上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在扩展机制的实现里，202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别；事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 读New Value 之内 alert-category、New alert-category的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合New Value 之内 alert-category、New alert-category核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.5 Combinations的 alert URN的状态与约束

Combinations的 alert URN、Non-normative Algorithm 处理 Combinations的 URN放在扩展机制里看，handling 的原理在于：告诉接收方「看不懂这个体时能不能安全忽略」。Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale。

在Combinations的 alert URN、Non-normative Algorithm 处理 Combinations的 URN这一节，handling 的实现要求是：required 且不支持时应按规范报告；optional 可跳过该部分继续处理其它部分；把 required 当 optional 忽略，会静默丢失关键业务数据。两处指向的是同一个层间约定。

一次典型的流程里，在Combinations的 alert URN、Non-normative Algorithm 处理 Combinations的 URN上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

映射到解析器或状态机上，有两点要记住。UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值；已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From。这类偏差在丢包、迟到响应与分叉时才会显出来。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就Combinations的 alert URN、Non-normative Algorithm 处理 Combinations的 URN而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合Combinations的 alert URN、Non-normative Algorithm 处理 Combinations的 URN核对：handling 的语义是：告诉接收方「看不懂这个体时能不能安全忽略」。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.6 Algorithm 描述的状态与约束

在扩展机制中，的原理在于：把「播放哪个铃音资源」解耦成「表达哪类提示语义」，由 UA 按本地策略渲染。接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份，这也是 Algorithm 描述、示例的 How Algorithm Works 要处理的。

这里要注意两点。的实现要求是：urn:alert: 系列取值；代理可按策略替换；临时响应中也可出现；仍只按 URL 下载铃音，会把语义型提示当成固定资源，跨厂商不互通。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，Priority 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析Algorithm 描述、示例的 How Algorithm Works的报文时须先展开续折行，避免引号内逗号被误拆。

容易忽略的是下面两点。共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时；共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 就Algorithm 描述、示例的 How Algorithm Works而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合Algorithm 描述、示例的 How Algorithm Works核对字段归属：Priority 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.7 示例 4的构造与处理

顺着扩展机制往下，示例 4、示例 5这一段要讲清楚的是：的原理在于：把「播放哪个铃音资源」解耦成「表达哪类提示语义」，由 UA 按本地策略渲染。Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观。

顺着示例 4、示例 5往下，的实现要求是：urn:alert: 系列取值；代理可按策略替换；临时响应中也可出现；仍只按 URL 下载铃音，会把语义型提示当成固定资源，跨厂商不互通。

把这条放到一次呼叫里看：Priority 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析示例 4、示例 5的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入；Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 示例 4、示例 5的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合示例 4、示例 5核对字段归属：Priority 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.8 用户代理行为的流程与条件

用户代理行为、代理行为放在扩展机制里看，UA 可按形式化语法构造相应字段并补齐本层参数。若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性。

规范在这一条上用的是可选级措辞。Proxy 的原理在于：它把「用户在哪」「运营商怎么路由」与终端解耦，是 SIP 网络规模化的关键；换句话说，Proxy 的实现要求是：有状态代理要同时维护服务端事务与客户端事务；无状态代理只做转发。

一次典型的流程里，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定。

在扩展机制的实现里，CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值；事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
SIP/2.0 180 Ringing
Alert-Info: <http://www.example.com/sound/moo.wav>,
<urn:alert:service:call-waiting>
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710
Contact: <sip:bob@192.0.2.4>
CSeq: 314159 INVITE
Via: SIP/2.0/UDP server10.biloxi.example.com;
branch=z9hG4bK4b43c2ff8.1
Content-Length: 0
```

- 看用户代理行为、代理行为的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合用户代理行为、代理行为核对字段归属：Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定。
- 在用户代理行为、代理行为上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 11.5.9 Priority的语义与实现

讨论Priority、Priority Rules时，MESSAGE 的原理在于：它提供「一次请求带一段内容」的短消息模型，不建立对话。SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event。

真正容易出错的有两处。MESSAGE 的实现要求是：端到端保护需 S/MIME；尺寸、失败处理与 MSRP 场景由后出规范细化；把逐跳 TLS 当成端到端加密，会误判 MESSAGE 内容的机密性边界。两处都得按同一套判定来实现。

顺着报文走一遍：Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定；解析Priority、Priority Rules的报文时须先展开续折行，避免引号内逗号被误拆。

对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。把这些映射到代码里，还要记得Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- Priority、Priority Rules这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Priority、Priority Rules核对字段归属：Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.10 服务音的语义与实现

顺着扩展机制往下，服务音、Call 等待这一段要讲清楚的是：From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由。SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。

换个角度看，From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断；把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应；收到 181 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

把服务音、Call 等待的约束写成代码时，NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为；terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试。

**实例讲解**

下面用一段报文（3xx 重定向）把上面的要点串起来：

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

- 服务音、Call 等待这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合服务音、Call 等待核对：收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。
- 在服务音、Call 等待上，收到 180 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

---

#### 11.5.11 自动回呼的状态与约束

自动回呼、保持回叫放在扩展机制里看，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag。

这一节以界定概念为主。SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；换句话说，典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。

一次典型的流程里，在自动回呼、保持回叫上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在扩展机制的实现里，NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489；202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 就自动回呼、保持回叫而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合自动回呼、保持回叫核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.12 URN Specification alert的机制与边界

在扩展机制中，Contact 的原理在于：注册时它建立绑定；会话建立时它成为对话远端目标，供对端绕过代理发后续请求。事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态，这也是 URN Specification alert Namespace Identifier、alert URN 取值要处理的。

放在扩展机制里，Contact 的实现要求是：可带 expires、q、+sip.instance、reg-id、ob 等参数；2xx 里的 Contact 决定 ACK/BYE 的 Request-URI；代理为了「留在路径里」而删掉 Contact 是错的，正确做法是插 Record-Route。这两处都不能靠对端容错来兜底。

到了实际流程中，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

就URN Specification alert Namespace Identifier、alert URN 取值而言，实现上要记住两点。Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale；UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值。

**实例讲解**

下面用一段报文（multipart 消息体）把上面的要点串起来：

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
```

- 读URN Specification alert Namespace Identifier、alert URN 取值的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合URN Specification alert Namespace Identifier、alert URN 取值核对字段归属：Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在URN Specification alert Namespace Identifier、alert URN 取值上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

#### 11.5.13 注册项 考量的规则与判定

讨论注册项考量、初始注册项注册时，To 的原理在于：To tag 是区分分叉分支与建立对话的关键。已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From。

再往下看，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：在注册项考量、初始注册项注册上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

注册项考量、初始注册项注册映射到代码里，接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份；共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 在注册项考量、初始注册项注册的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合注册项考量、初始注册项注册核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.14 service alert-category 与的构造与处理

顺着扩展机制往下，service alert-category 与 alert-identifiers、source alert-category 与 alert-identifiers这一段要讲清楚的是：From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由。共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE。

顺着service alert-category 与 alert-identifiers、source alert-category 与 alert-identifiers往下，From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断；把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。

把这条放到一次呼叫里看：Priority 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析service alert-category 与 alert-identifiers、source alert-category 与 alert-identifiers的报文时须先展开续折行，避免引号内逗号被误拆。

实现上，Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观；Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- service alert-category 与 alert-identifiers、source alert-category 与 alert-identifiers的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合service alert-category 与 alert-identifiers、source alert-category 与 alert-identifiers核对字段归属：Priority 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.5.15 delay alert-category 与 a的流程与条件

在扩展机制中，To 的原理在于：To tag 是区分分叉分支与建立对话的关键。Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除，这也是 delay alert-category 与 alert-identifiers、locale alert-category 与 alert-identifiers 要处理的。

放在扩展机制里，To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持；UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。这两处都不能靠对端容错来兜底。

到了实际流程中，在delay alert-category 与 alert-identifiers、locale alert-category 与 alert-identifiers上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

就delay alert-category 与 alert-identifiers、locale alert-category 与 alert-identifiers而言，实现上要记住两点。若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性；CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 看delay alert-category 与 alert-identifiers、locale alert-category 与 alert-identifiers的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合delay alert-category 与 alert-identifiers、locale alert-category 与 alert-identifiers核对： 的语义是：把「播放哪个铃音资源」解耦成「表达哪类提示语义」，由 UA 按本地策略渲染。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 11.6 呈现类扩展

Alert-Info 原先以 URI 指向具体铃音资源，现行扩展引入语义 URN，以类别与标识描述提醒场景（业务音、来源、优先级、时长、延迟、区域等），与具体渲染解耦；该头字段可出现在临时响应中，代理可按策略改写，多个 URN 按优先级与多模规则组合。
Priority 头字段的取值通过注册表治理，未知取值按扩展规则处理而非拒绝整个请求。
共享呈现把同一 AOR 映射到多台设备，模拟「同一条线」的占用、保持、前转与召回：以事件通知发布各设备状态，以对话与会话状态表达占用关系。SIP 本身没有「线」的概念，线由扩展在状态层面构造。

| 环节 | 规则 |
| --- | --- |
| PUBLISH | 发布呈现状态 |
| 事件包 | 由 IANA 登记，须定义缺省 Expires、reason 与隐私模型 |
| 共享呈现 | 多来源状态按事件框架同步 |

```mermaid
sequenceDiagram
    participant P as 发布者
    participant S as 呈现服务器
    participant W as 订阅者
    P->>S: PUBLISH 呈现状态
    S-->>P: 200 OK
    W->>S: SUBSCRIBE 事件包
    S->>W: NOTIFY 状态同步
```

#### 11.6.1 规范性参考文献的状态与约束

在扩展机制这一章里，规范性文献一类节次不定义新的协议行为，却决定如何正确阅读协议：规范性引用给出基础语法、认证框架与传输规则，资料性引用说明设计取舍。事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感。

这里要注意两点。SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载；SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

容易忽略的是下面两点。SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event；对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 就规范性参考文献、资料性参考文献而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合规范性参考文献、资料性参考文献核对：收到 182 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。
- 在规范性参考文献、资料性参考文献上，收到 182 属进展类而非最终结果，主叫停止请求重传但仍须等待最终响应。

---

#### 11.6.2 Appearance Selection Inc的规则与判定

讨论Appearance Selection Incoming Call、Outgoing Call without Appearance Seizure时，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义。

再往下看，SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定。

Appearance Selection Incoming Call、Outgoing Call without Appearance Seizure映射到代码里，SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败；NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
NOTIFY sip:alice@ua1.example.com SIP/2.0
From: <sip:HelpDesk@example.com>;tag=151702541050937
To: <sip:alice@example.com>;tag=18433323-C3D237CE
Call-ID: 1e361d2f-a9f51109-bafe31d4
CSeq: 12 NOTIFY
Via: SIP/2.0/UDP appearanceagent.example.com;branch=z9hG4bK1403
Max-Forwards: 70
Content-Type: application/dialog-info+xml
Event: dialog;shared
Subscription-State: active;expires=2800
Contact: <sip:appearanceagent.example.com>
Content-Length: ...
```

- 在Appearance Selection Incoming Call、Outgoing Call without Appearance Seizure的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Appearance Selection Incoming Call、Outgoing Call without Appearance Seizure核对字段归属：Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定。
- 在Appearance Selection Incoming Call、Outgoing Call without Appearance Seizure上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.6.3 Executive/Assistant 安排的语义与实现

顺着扩展机制往下，Executive/Assistant 安排、使用场景这一段要讲清楚的是：From 的原理在于：它是身份声明与 dialog ID 的一部分，不用于路由。terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试。

换个角度看，From 的实现要求是：重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断；把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在Executive/Assistant 安排、使用场景上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把Executive/Assistant 安排、使用场景的约束写成代码时，刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag；NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- Executive/Assistant 安排、使用场景这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Executive/Assistant 安排、使用场景核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.6.4 Call 组的规则与判定

讨论Call 组、Appearance Numbers 与 Call Context时，UA 须按形式化语法构造相应字段并补齐本层参数。202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别。

再往下看，answer 的原理在于：只有双方都确认，媒体参数才算达成一致；answer 的实现要求是：通常放在 2xx（或按扩展放在可靠 1xx）中。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发；解析Call 组、Appearance Numbers 与 Call Context的报文时须先展开续折行，避免引号内逗号被误拆。

Call 组、Appearance Numbers 与 Call Context映射到代码里，事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态；Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在Call 组、Appearance Numbers 与 Call Context的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Call 组、Appearance Numbers 与 Call Context核对：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在Call 组、Appearance Numbers 与 Call Context上，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.6.5 单线扩展的构造与处理

讨论单线扩展、更换 UA时，UA 的原理在于：UAC/UAS 是一次事务中的角色，不是设备类型；同一台 UA 在不同事务里角色相反。UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值。

真正容易出错的有两处。UA 的实现要求是：代码里把「客户端逻辑」和「服务端逻辑」都实现，用事务角色分派而不是用设备型号分派；把 UAC 写死成「主叫」会导致被叫侧发起 BYE/re-INVITE 时状态错乱。两处都得按同一套判定来实现。

顺着报文走一遍：在单线扩展、更换 UA上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From。把这些映射到代码里，还要记得接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 单线扩展、更换 UA的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合单线扩展、更换 UA核对：UAS 的语义是：它按「方法→头字段→内容→扩展→业务→响应」的固定顺序处理，保证错误响应码可预期。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.6.6 实现的构造与处理

讨论实现、规范性描述时，SIP 的原理在于：它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时。

再往下看，SIP 的实现要求是：实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通；典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定。

实现、规范性描述映射到代码里，共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE；Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua1.example.com;branch=z9hG4bK527b54da8ACC7B09
From: <sip:alice@example.com>;tag=CDF9A668-909E2BDD
To: <sip:HelpDesk@example.com>
CSeq: 2 REGISTER
Call-ID: d3281184-518783de-cc23d6bb
Contact: <sip:alice@ua1.example.com>
Max-Forwards: 70
Expires: 3600
Content-Length: 0
```

- 实现、规范性描述的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合实现、规范性描述核对字段归属：Alert-Info 的语义是：指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置，生成方与可修改方须按逐跳／端到端分别判定。
- 在实现、规范性描述上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.6.7 共享 Appearance Dialog 包 E的规则与判定

讨论共享 Appearance Dialog 包 Extensions、共享 Appearance 用户 Agents时，UA 须原子执行会话状态变更，而远端目标与序号按目标刷新规则独立判定。Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入。

再往下看，Dialog 的原理在于：它保存路由集、远端目标、序列号等上下文，使后续请求不必重新查位置服务；Dialog 的实现要求是：对话内 Request-URI 取远端目标；CSeq 单调递增；From/To tag 固定。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发；收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

共享 Appearance Dialog 包 Extensions、共享 Appearance 用户 Agents映射到代码里，Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除；若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在共享 Appearance Dialog 包 Extensions、共享 Appearance 用户 Agents的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合共享 Appearance Dialog 包 Extensions、共享 Appearance 用户 Agents核对：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在共享 Appearance Dialog 包 Extensions、共享 Appearance 用户 Agents上，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.6.8 appearance 网元的规则与判定

讨论appearance 网元、exclusive 网元时，代理可按路由预处理结果向下一跳转发，仅改写允许的逐跳字段。CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值。

真正容易出错的有两处。To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。两处都得按同一套判定来实现。

顺着报文走一遍：收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发；解析appearance 网元、exclusive 网元的报文时须先展开续折行，避免引号内逗号被误拆。

事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感。把这些映射到代码里，还要记得SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event。

**实例讲解**

下面用一段报文（401 挑战与应答）把上面的要点串起来：

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

- 在appearance 网元、exclusive 网元的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合appearance 网元、exclusive 网元核对：收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发。
- 在appearance 网元、exclusive 网元上，收到 403 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.6.9 Alert-Info Appearance Pa的规则与判定

顺着扩展机制往下，Alert-Info Appearance Parameter Definition、XML Schema Definition这一段要讲清楚的是：实现方不得在未完成本条校验的情况下进入下一处理阶段。对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。

换个角度看，appearance number 的原理在于：把传统话机的「线键」抽象成 SIP 可协商的状态标识；appearance number 的实现要求是：在多 UA 间保持一致；抢占与保持都围绕它展开。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 480 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Expires 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

把Alert-Info Appearance Parameter Definition、XML Schema Definition的约束写成代码时，Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义；SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 在Alert-Info Appearance Parameter Definition、XML Schema Definition的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Alert-Info Appearance Parameter Definition、XML Schema Definition核对字段归属：Expires 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Alert-Info Appearance Parameter Definition、XML Schema Definition上，收到 480 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.6.10 用户 Interface 考量的语义与实现

讨论用户 Interface 考量、示例用户 Interface 问题时，注册器须按对应挑战方与凭据字段完成认证。NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为。

再往下看，SUBSCRIBE 的原理在于：它把「状态变化时通知我」变成可刷新、可终止的显式关系；SUBSCRIBE 的实现要求是：带 Event、Expires；刷新即重发；Expires: 0 退订；可创建对话用法。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：在用户 Interface 考量、示例用户 Interface 问题上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

用户 Interface 考量、示例用户 Interface 问题映射到代码里，terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试；刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- 用户 Interface 考量、示例用户 Interface 问题这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合用户 Interface 考量、示例用户 Interface 问题核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.6.11 Appearance Number Render的规则与判定

顺着扩展机制往下，Appearance Number Rendering、Outgoing Call without Using Appearance Number这一段要讲清楚的是：200 OK 的原理在于：对 INVITE 表示接受并建立会话，对 BYE 表示确认结束，对 REGISTER 表示返回绑定列表。NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489。

换个角度看，200 OK 的实现要求是：INVITE 的 2xx 必须带 To tag、Contact，且 UAS 需重传直到收到 ACK；分叉下多个 200 OK 各自建对话，UAC 必须逐个 ACK，不能只 ACK 第一个。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

把Appearance Number Rendering、Outgoing Call without Using Appearance Number的约束写成代码时，202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别；事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
PUBLISH sip:appearanceagent.example.com SIP/2.0
Via: SIP/2.0/UDP ua2.example.com;branch=z9hG4bK61314d6446383E79
From: <sip:bob@example.com>;tag=4415df82k39sf
To: <sip:HelpDesk@example.com>
CSeq: 7 PUBLISH
Call-ID: 44fwF144-F12893K38424
Contact: <sip:bob@ua2.example.com>
```

- 在Appearance Number Rendering、Outgoing Call without Using Appearance Number的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Appearance Number Rendering、Outgoing Call without Using Appearance Number核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Appearance Number Rendering、Outgoing Call without Using Appearance Number上，收到 400 属请求失败，修正本请求后重试，不得沿用原报文直接重发。

---

#### 11.6.12 共享 Appearance UA Fixed A的状态与约束

共享 Appearance UA Fixed Appearance Number、共享 Appearance UA Variable Appearance Numbers放在扩展机制里看，UA 须原子执行会话状态变更，而远端目标与序号按目标刷新规则独立判定。Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale。

规范在这一条上用的是推荐级措辞。的原理在于：SIP 没有「线」的概念，现行规则把「一个号码多台话机」映射成可观察、可抢占的呼叫状态；换句话说，的实现要求是：基于对话与事件通知机制，使用 appearance 编号、状态同步与业务规则。

一次典型的流程里，在共享 Appearance UA Fixed Appearance Number、共享 Appearance UA Variable Appearance Numbers上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在扩展机制的实现里，UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值；已连接身份机制废弃了「对话中段请求必须回显原始 To/From URI」的要求，改用 from-change option tag 表明支持；被叫在收到 2xx 与 ACK 之后必须发一个 UPDATE，把自身 AOR 放进 From。

**实例讲解**

下面用一段报文（CANCEL 与 487）把上面的要点串起来：

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

- 就共享 Appearance UA Fixed Appearance Number、共享 Appearance UA Variable Appearance Numbers而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合共享 Appearance UA Fixed Appearance Number、共享 Appearance UA Variable Appearance Numbers核对：appearance number 的语义是：把传统话机的「线键」抽象成 SIP 可协商的状态标识。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.6.13 Appearance Release的构造与处理

顺着扩展机制往下，Appearance Release、UA Supporting Dialog 事件 but 不共享 Appearance这一段要讲清楚的是：UA 宜按形式化语法构造相应字段并补齐本层参数。接收方在对话中段请求的 From URI 中收到已连接身份并回 2xx 时，必须更新该对话的远端 URI，使后续请求的 To 使用新值；未签名的身份仅供参考，不等同被断言身份。

顺着Appearance Release、UA Supporting Dialog 事件 but 不共享 Appearance往下，INVITE 的原理在于：它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK；INVITE 的实现要求是：初始 INVITE 携带 offer、Contact；UAC 需处理 1xx/2xx/3xx/4xx/5xx/6xx。

把这条放到一次呼叫里看：在Appearance Release、UA Supporting Dialog 事件 but 不共享 Appearance上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

实现上，共享外观用 dialog 事件包的 shared 参数、appearance 等四个新元素与 Appearance Agent 实现；UA 注册后必须订阅该 AOR 的 dialog 包，订阅失败时重试间隔不得短于四小时；共享外观的 UA 必须支持收发带 Replaces 或 Join 的 INVITE，并在 Replaces/Join 中带 to-tag 与 from-tag；紧急呼叫绝不得等待 PUBLISH 确认后再发 INVITE。

**实例讲解**

下面用一段报文（INVITE 初始请求）把上面的要点串起来：

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

- Appearance Release、UA Supporting Dialog 事件 but 不共享 Appearance的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合Appearance Release、UA Supporting Dialog 事件 but 不共享 Appearance核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 11.7 连接身份

请求可能被代理重定向，使实际应答方与 To 头字段宣称的身份不一致。连接身份机制允许应答方以反向请求回传自身身份，并由认证服务对该身份签名，验证方据此确认「实际在和谁通话」。
机制同样用于对话中身份变更（例如网关后侧网络侧变更）：通过对话内请求携带更新后的身份。它不改动媒体协商与路由主流程，重点在身份信息的携带时机与签名校验。

| 机制 | 规则 |
| --- | --- |
| from-change | Supported 声明该 option tag |
| 身份变化 | 对话中段用 UPDATE 更新 From URI，To URI 填当前远端 URI |
| 代理配合 | 须准备 To 与 From URI 变化，并 record-route |
| 可信边界 | 未签名身份仅供参考，不等同被断言身份 |

```mermaid
flowchart TD
    A["Supported 带 from-change"] --> B["对话中段身份变化"]
    B --> C["UPDATE 更新 From URI"]
    C --> D["To URI 填当前远端 URI"]
    D --> E["代理 record-route 并接受 URI 变化"]
```

#### 11.7.1 Appearance Seizure Conte的机制与边界

Appearance Seizure Contention Race Condition、Appearance Pickup Race Condition 失败放在扩展机制里看，100 Trying 的原理在于：用于抑制上游重传，不表达业务逻辑，也不代表被叫已振铃。Alert-Info 的 appearance 参数让 INVITE 自身携带外观号，避免 NOTIFY 延迟或丢失时组内 UA 不知道该渲染哪个外观。

这一节以界定概念为主。100 Trying 的实现要求是：由代理/事务层生成，不应被当作「对方已接受」上报业务；换句话说，业务层收到 100 就认为呼叫已接续，会导致过早计费或过早放音。

一次典型的流程里，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

在扩展机制的实现里，Priority 只有 non-urgent、normal、urgent 与 emergency 四个已注册值，新增取值须走 IETF 评审；Priority 不影响路由器包转发优先级，也不影响 PSTN 网关电路接入；Option tag 必须在标准轨中定义并注册；Supported 与 Require 中的 option tag 必须只指向标准轨定义的扩展，实验性与信息性定义的扩展被明确排除。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
PUBLISH sip:HelpDesk@example.com SIP/2.0
Via: SIP/2.0/UDP ua2.example.com;branch=z9hG4bKa5d6cf61F5FBC05A
From: <sip:alice@example.com>;tag=44150CC6-A7B7919D
To: <sip:HelpDesk@example.com>;tag=428765950880801
CSeq: 11 PUBLISH
Call-ID: 87837Fkw87asfds
Contact: <sip:alice@ua2.example.com>
Event: dialog;shared
Max-Forwards: 70
Content-Type: application/dialog-info+xml
Content-Length: ...
```

- 读Appearance Seizure Contention Race Condition、Appearance Pickup Race Condition 失败的报文先分三段：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。
- 结合Appearance Seizure Contention Race Condition、Appearance Pickup Race Condition 失败核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Appearance Seizure Contention Race Condition、Appearance Pickup Race Condition 失败上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.7.2 Appearance Release的构造与处理

讨论Appearance Release、Appearance Pickup时，sips 的原理在于：代理不得使用最后一跳例外，任何情况下不得降格或升格方案；它不等同端到端加密，也不等同身份可信。若 UAS 不理解 Require 中列出的某个 option tag，必须生成 420 Bad Extension 并在 Unsupported 中列出这些选项；421 Extension Required 不推荐使用，因为它通常破坏互操作性。

再往下看，sips 的实现要求是：注册、对话内 URI、派生对话与 GRUU 的传播规则按现行规则处理；把它理解成端到端加密，是 SIP 安全部署里最顽固的误解。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

Appearance Release、Appearance Pickup映射到代码里，CANCEL 与针对非 2xx 响应的 ACK 不得带 Require 或 Proxy-Require，出现时必须忽略；对 2xx 响应的 ACK 必须只包含初始请求中出现过的那些值；事件通知框架本身是抽象基类，必须由事件包扩展后才能使用；SUBSCRIBE 与 NOTIFY 是它新增的两个方法，方法名大小写敏感。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
NOTIFY sip:bob@ua1.example.com SIP/2.0
From: <sip:HelpDesk@example.com>;tag=497585728578386
To: <sip:bob@example.com>
Call-ID: a7d559db-d6d7dcad-311c9e3a
CSeq: 7 NOTIFY
Via: SIP/2.0/UDP appearanceagent.example.com
;branch=z9hG4bK759878512309
Max-Forwards: 70
Content-Type: application/dialog-info+xml
Event: dialog;shared
Subscription-State: active;expires=1800
Contact: <sip:appearanceagent.example.com>
```

- Appearance Release、Appearance Pickup的报文须按 Content-Length 的字节数分帧；长连接上按读事件或连接关闭分帧会串包或截断头字段。
- 结合Appearance Release、Appearance Pickup核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Appearance Release、Appearance Pickup上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.7.3 Call between UA 之内组的规则与判定

讨论Call between UA 之内组、Consultation 保持呈现时，实现方可按形式化语法构造相应字段并补齐本层参数。SUBSCRIBE 必须恰好含一个 Event 头部，其中的 token 对应一个已在 IANA 注册的事件包；Event 的 id 参数只在单个 dialog 范围内有效，带 id 的 Event 绝不匹配不带 id 的 Event。

真正容易出错的有两处。shared appearance 的原理在于：让秘书代接、同组共振、保持/抢占等集团电话行为可在 SIP 上实现；shared appearance 的实现要求是：依赖 dialog 事件包、状态发布与 appearance 编号； 给出场景与需求。两处都得按同一套判定来实现。

顺着报文走一遍：收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

对 SUBSCRIBE 的 200 类响应必须包含 Expires，响应中的时长可以更短但不得长于请求值，且允许缩短到 0；响应中的那个时长才定义订阅的实际时长。把这些映射到代码里，还要记得Expires 为 0 的 SUBSCRIBE 是退订请求，同时还会触发一次状态抓取；Contact 上的 expires 参数对 SUBSCRIBE 没有任何语义。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

```text
NOTIFY sip:bob@ua1.example.com SIP/2.0
From: <sip:HelpDesk@example.com>;tag=497585728578386
To: <sip:bob@example.com>;tag=633618CF-B9C2EDA4
Call-ID: a7d559db-d6d7dcad-311c9e3a
CSeq: 7 NOTIFY
Via: SIP/2.0/UDP appearanceagent.example.com
;branch=z9hG4bK1711759878512309
Max-Forwards: 70
Content-Type: application/dialog-info+xml
Event: dialog;shared
Subscription-State: active;expires=1500
Contact: <sip:appearanceagent.example.com>
```

- 在Call between UA 之内组、Consultation 保持呈现的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合Call between UA 之内组、Consultation 保持呈现核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在Call between UA 之内组、Consultation 保持呈现上，收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

---

#### 11.7.4 注册项 考量的状态与约束

注册项考量、URN Sub-Namespace Registration: sa-dialog-info放在扩展机制里看，Content-Type 的原理在于：决定 UAS 如何解析体；不支持时按 415 等规则处理。SUBSCRIBE 被 200 类响应作答后，通知者必须立即构造并发送 NOTIFY；订阅者在发出 SUBSCRIBE 时就启动 Timer N（64*T1），若在收到 NOTIFY 之前到期就认为订阅失败。

这一节以界定概念为主。Content-Type 的实现要求是：与 Content-Disposition、Content-Encoding 配合；multipart 由后出规范细化；换句话说，体里写 SDP 却漏标 application/sdp，对端会按未知体处理。

一次典型的流程里，Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成；解析注册项考量、URN Sub-Namespace Registration: sa-dialog-info的报文时须先展开续折行，避免引号内逗号被误拆。

在扩展机制的实现里，NOTIFY 必须包含 Subscription-State，取值 active、pending 或 terminated；terminated 不得带 expires，订阅者若收到必须忽略，并须按 reason 决定重试行为；terminated 的 reason 取值中，deactivated 要求立即用新订阅重试、probation 与 giveup 按 retry-after 等待、rejected 与 noresource 不应重新订阅、timeout 可立即重新订阅、invariant 无论有无 retry-after 都不应重试。

**实例讲解**

下面用一段报文（SUBSCRIBE / NOTIFY）把上面的要点串起来：

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
```

- 就注册项考量、URN Sub-Namespace Registration: sa-dialog-info而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合注册项考量、URN Sub-Namespace Registration: sa-dialog-info核对字段归属：Contact 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.7.5 SIP 事件头字段 Parameter: sha的状态与约束

SIP 事件头字段 Parameter: shared、SIP Alert-Info 头字段 Parameter: appearance放在扩展机制里看，的原理在于：SIP 没有「线」的概念，现行规则把「一个号码多台话机」映射成可观察、可抢占的呼叫状态。刷新订阅若收到 404、405、410、416、480 至 485、489、501 或 604，订阅者必须认为订阅已终止；重新订阅须构造不相关的初始 SUBSCRIBE，使用新的 Call-ID 与新的唯一 From tag。

这一节以界定概念为主。的实现要求是：基于对话与事件通知机制，使用 appearance 编号、状态同步与业务规则；换句话说，把共享呈现当成「多个 UA 注册同一 AOR」就完事，会缺状态同步与抢占语义。

一次典型的流程里，在SIP 事件头字段 Parameter: shared、SIP Alert-Info 头字段 Parameter: appearance上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

在扩展机制的实现里，NOTIFY 的事务不得持续超过自动处理所需的时间，订阅者不得等待用户响应后才回最终响应；不匹配的 NOTIFY 必须回 481，事件包不被支持则回 489；202 响应在现行事件通知框架中已被弃用：实现必须把收到的 202 当作 200 处理，且不得对 SUBSCRIBE 或 NOTIFY 生成 202；分叉时 202 可能被代理吸收，且 202 与 200 在实际处理上并无差别。

**实例讲解**

下面用一段报文（200 OK 响应）把上面的要点串起来：

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

- 就SIP 事件头字段 Parameter: shared、SIP Alert-Info 头字段 Parameter: appearance而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合SIP 事件头字段 Parameter: shared、SIP Alert-Info 头字段 Parameter: appearance核对：Event 的语义是：让同一对话内可以并行存在多个不同事件或同一事件的不同实例。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

#### 11.7.6 规范性参考文献的状态与约束

在扩展机制这一章里，规范性文献一类节次不定义新的协议行为，却决定如何正确阅读协议：规范性引用给出基础语法、认证框架与传输规则，资料性引用说明设计取舍。事件包必须规定十三项职责：事件包名、Event 参数、SUBSCRIBE 体、订阅时长、NOTIFY 体、通知者对 SUBSCRIBE 的处理、生成 NOTIFY 的规则、订阅者处理 NOTIFY 的规则、分叉处理、通知速率、状态聚合、示例以及用 URI 获取状态。

放在扩展机制里，event package 的原理在于：让 SUBSCRIBE/NOTIFY 框架保持通用，具体业务由事件包补充；event package 的实现要求是：包名通过 Event 头字段携带，并在 IANA 登记。这两处都不能靠对端容错来兜底。

到了实际流程中，读规范时先定位机制性条款，再回溯它依赖的规范性引用；资料性引用只提供背景与设计动机，不能当成实现要求。

就规范性参考文献、资料性参考文献而言，实现上要记住两点。Alert-Info 除 180 外还可出现在对 INVITE 的任何非 100 临时响应中，代理可以添加或删除该字段及其值；urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale；UA 收到无法识别的 alert URN 时必须回映射到默认渲染而不是报错；同一对话内后续临时响应可以携带不同的 Alert-Info 值，UA 应在任何时刻渲染最后收到的那个值。

**实例讲解**

下面用一段报文（REGISTER 绑定）把上面的要点串起来：

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

- 就规范性参考文献、资料性参考文献而言，起始行与 Via 决定去向，身份四要素决定匹配；原因短语只供人阅读，机器判定只依据三位状态码。
- 结合规范性参考文献、资料性参考文献核对字段归属：From 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 11.8 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**事件通知状态机：以为准**

```text
Subscriber Notifier
|--- SUBSCRIBE ---->|
|<-- 200 OK --------|
|<-- NOTIFY --------| (也可能在 200 之前到达)
|--- 200 OK ------->|
|--- SUBSCRIBE ---->| (刷新)
|<-- NOTIFY(terminated;reason=timeout) --|
|--- 200 OK ------->|
```

**从到 ：哪些地方不能照旧**

```text
# 兼容检查单
[ ] 以现行规则为实现依据
[ ] 能处理 200 之前到达的 NOTIFY
[ ] 解析 Subscription-State 的 reason
[ ] 支持 Allow-Events / 489
[ ] 明确对现行规则老行为的容忍边界
```

**Alert-Info 与 urn:alert:：让铃音表达语义而不是地址**

```text
Alert-Info: <urn:alert:service:call-waiting>
-> UA 查本地策略表：呼叫等待 -> 播放短促提示音
-> 不认识的 URN：回退到默认铃音，不静默失败
```

**Priority 与注册项：SIP 扩展治理的通用模式**

```text
Priority: urgent
-> 代理/UA 可参考它做排队或提示
-> 不是「一定优先送达」的协议保证
-> 未知取值不应导致解析失败
```

**retargeting 与连接身份： 补上的可信链条**

```text
主叫 -> INVITE(sip:alice@example.com)
代理 -> retarget 到 sip:front-desk@example.com
接听方 -> 反向请求携带签名身份
主叫 -> 验证签名，得知实际对端身份
```

**MESSAGE / MSRP 与端到端消息保护：的边界**

```text
[应用层内容] -> S/MIME 签名/加密 -> CMS 体
-> MESSAGE 或 MSRP 分块传输
-> 对端逆序解封装并校验
逐跳 TLS 仍并行提供链路保护，两者叠加
```

```mermaid
sequenceDiagram
    participant U as 用户代理
    participant S as 服务端
    U->>S: SUBSCRIBE 带 Event 与 Expires
    S-->>U: 200 OK
    S->>U: NOTIFY 立即发送并启动 Timer N
    U-->>S: 200 OK
    S->>U: NOTIFY 带 Subscription-State
    U-->>S: 200 OK
```

### 11.9 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **OPTIONS**：OPTIONS 方法，查询对端能力。
- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **Request-URI**：请求行里的目标 URI，是请求要送达的逻辑地址。
- **UAS**：User Agent Server，接收请求、校验并生成响应的逻辑角色。 （中文：用户代理服务器）
- **Supported**：Supported 头字段，声明本端支持的扩展 option tag。
- **Dialog**：对话，由 Call-ID + 本地 tag + 远端 tag 标识的、持续一段时间的对等关系。 （中文：对话）
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **SDP**：会话描述协议，通常在 SIP 消息体里描述媒体流。 （中文：会话描述协议）
- **Contact**：Contact 头字段给出 UA 直接可达的 URI。 （中文：联系地址）
- **Content-Length**：Content-Length 头字段，给出消息体的字节数。
- **INVITE**：INVITE 方法，用于发起会话（也可在对话内用于修改会话）。
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **Event**：Event 头字段，标识订阅/通知的事件包，可带 id 参数。
- **subscription**：订阅：订阅者与通知者之间关于某事件包的一段状态关系。
- **事件通知早期框架**：已被现行框架废弃的事件通知早期版本规范。
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **SUBSCRIBE**：SUBSCRIBE 方法，订阅某类事件的状态变化；现行框架对其进行整体修订。 （中文：订阅）
- **NOTIFY**：NOTIFY 方法，通知者向订阅者推送事件状态。 （中文：通知）
- **subscriber**：订阅者，发出 SUBSCRIBE、接收 NOTIFY 的实体。
- **notifier**：通知者，接收 SUBSCRIBE、发出 NOTIFY 的实体。
- **flow**：flow，UA 与代理之间一条由 UA 发起的传输连接（TCP/TLS/UDP 关联）。
- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **event package**：事件包，定义某类事件的状态语义、体格式与订阅行为的规范单元。 （中文：事件包）
- **Expires**：Expires 头字段，给出有效期（秒），常见于 REGISTER、SUBSCRIBE、Contact 参数。

### 11.10 本章小结

扩展均叠加在基础状态机之上：option tag 管能力声明，事件框架管状态推送，呈现类扩展管语义表达，连接身份管可信身份。判断一个扩展的影响，先看它新增的是头字段、方法还是对话用法。
习题用于检验能否把结论迁移到异常分支。

**本章知识结构**

```mermaid
flowchart TD
    A["扩展通用模式"] --> B["能力查询"]
    B --> C["事件通知"]
    A --> D["即时消息"]
    A --> E["会话内与转介方法"]
    C --> F["呈现类扩展"]
    E --> G["连接身份"]
```

**本章习题**

1. NOTIFY 先于 SUBSCRIBE 的 200 到达时，订阅者应如何处理？
2. 退订、订阅超时、CANCEL 与通知者以 reason 终止，四者分别结束什么？
3. 语义 URN 相比指向具体铃音资源的 URI，解决了什么问题？

---

## 第12章 典型报文序列

**本章提要**：本章把全书的典型报文集中呈现，按流程组织，供逐行对照前序各章的规则。

**学习目标**：能够逐行标注每个字段的生成方与可修改方；能够据报文序列还原事务、对话与会话的建立过程；掌握认证、取消、重定向与多体消息的报文形式。

**组织方式**：第 12 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 12.1 | 注册与认证 | 1 |
| 12.2 | 基本呼叫 | — |
| 12.3 | 取消与终止 | — |
| 12.4 | 重定向与订阅 | — |
| 12.5 | 多体消息 | — |
| 12.6 | 本章术语精解 | — |
| 12.7 | 本章小结 | — |

> 把规则投影到可读的报文序列

```mermaid
sequenceDiagram
    participant A as Alice
    participant P as 代理
    participant B as Bob
    A->>P: INVITE 带 SDP
    P->>B: INVITE
    P-->>A: 100 Trying
    B-->>A: 180 Ringing
    B-->>A: 200 OK 带 SDP 与 Contact
    A->>B: ACK
    Note over A,B: RTP 媒体
    B->>A: BYE
    A-->>B: 200 OK
```

本章还有几处规范性细节值得先行交代：SIP 代理服务器是 8 位安全的，能处理二进制体，因此没有必要用 base64 之类的编码传输 SIP 中的二进制体；UA 应对所有载荷使用 binary 传输编码；旧的不支持 multipart 的 UA 收到 multipart 体时应生成 415；现网观察到一批旧 UA 只是静默忽略且不返回任何错误，这种无法报告错误的行为曾造成严重互操作问题；UA 不应把 multipart/mixed 嵌套进另一个 multipart/mixed，也不应把 multipart/alternative 嵌套进另一个 multipart/alternative；收到不必要嵌套的 UA 会当作未嵌套来处理；session 与 early-session 的 multipart/alternative 中所有体部分的内容类型必须互不相同；UA 必须对 alternative 体及其所有顶层体部分使用同一个 disposition type；若 UAS 在给定上下文中不支持某 handling 为 required 的体部分的内容类型或 disposition type，应返回 415；因此 415 的 Accept 可能包含请求中使用的所有内容类型。这些细节与后面各节的判定互为补充，实现时须与状态机、响应码和定时器一起核对。

与此相连，还有一组容易在实现里被跳过的约束：SIP 消息中的引用只允许前向引用：某元素只有在体部分出现在它之后时才能引用它，使接收方在解析过程中即可处理体部分而无需先解析消息其余部分；消息体的长度由 Content-Length 按字节计数，不含分隔头部与体的 CRLF；没有体时必须设为 0，面向流的传输必须使用该字段；MSRP 上施加 S/MIME 时必须先把整条消息完成签名与加密，再切分成 chunk；不得对单个 chunk 单独施加 S/MIME，否则中继的重新分块会破坏签名或密文；以 S/MIME 格式发送 MSRP 消息时，每个 chunk（包括第一个）都必须包含 Byte-Range 并给出该消息的总长度，因为流式未知长度数据与 S/MIME 不兼容；MSRP URI 是短暂的，不得用于标识证书，也不得放进证书的 Subject Alternative Name；当 MSRP 会话经 SIP 协商时应改用对端的 SIP AOR。把这些约束与本节的状态迁移对照着读，比单独记忆结论更不容易漏。

再往下，有几条与本章主题相邻、同样按现行规则生效的要求：消息投递成功并不表示接收方已成功解密或校验签名；解密与校验可能推迟到用户请求查看时才发生，因此收到用错误证书加密的体时若解密被推迟，可以返回 200 类响应。它们不改变本章的主线，却常常决定异常分支上报文是否合规。

### 12.1 注册与认证

下列报文依次给出初始注册、质询与带凭据重试的形式。示例值为示意，不得据此推导边界条件。

```mermaid
sequenceDiagram
    participant U as 用户代理
    participant R as 注册器
    U->>R: REGISTER
    R-->>U: 401 带 WWW-Authenticate
    U->>R: REGISTER 带 Authorization
    R-->>U: 200 OK 带绑定
```

#### 12.1.1 会话 Setup的流程与条件

在典型报文序列中，示例值仅作说明，实现应使用不可预测的随机值。Accept 缺失时服务器应假定默认值为 application/sdp，空的 Accept 表示没有任何格式可接受；Accept-Encoding 缺失默认 identity，空值等价 identity；Accept-Language 缺失默认所有语言都可接受，这也是会话 Setup、注册要处理的。

这里要注意两点。呼叫示例展示 INVITE → 100/180/183 → 200 OK → ACK → 媒体 → BYE → 200 OK；Via 逐跳叠加、Record-Route 决定后续路径、Contact 决定远端目标，三者在示例里同时出现。只凭报文到达的先后去推断，往往就错在这里。

到了实际流程中，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。

容易忽略的是下面两点。SIP MESSAGE 请求通常限制为 1300 字节（整条消息），无法塞入该限制的消息应改用 MSRP；签名消息首选 application/pkcs7-mime 而非 multipart/signed，因为后者易被中间设备善意篡改；在 SIP MESSAGE 中发送既签名又加密的用户内容时必须先签名后加密，即把 SignedData 封装在 AuthEnvelopedData 之内，这与与早期规范的建议顺序相反；接收方为互操作应接受任意顺序。这类偏差在正常流程里往往看不出来。

**实例讲解**

下面用一段报文（该节示例报文片段）把上面的要点串起来：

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
```

- 看会话 Setup、注册的报文先确认版本字段与内容长度：版本缺失不得按默认处理，内容长度按字节计数而非按读事件分帧。
- 结合会话 Setup、注册核对字段归属：Call-ID 由发起方生成；端到端字段在请求与响应中保持不变，重传时不得重新生成。
- 在会话 Setup、注册上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

### 12.2 基本呼叫

请求、进展响应、成功响应与确认构成最基本的三次握手；分叉场景中多个成功响应各自建立对话。

```mermaid
sequenceDiagram
    participant A as UAC
    participant P as 代理
    participant B as UAS
    A->>P: INVITE 带 offer
    P->>B: INVITE
    P-->>A: 100 Trying
    B-->>A: 180 Ringing
    B-->>A: 200 OK 带 answer
    A->>B: ACK
    Note over A,B: 三次握手完成 对话确立
```

### 12.3 取消与终止

CANCEL 与被取消事务共享分支标识，BYE 按对话内请求构造；二者适用的阶段不同。

```mermaid
sequenceDiagram
    participant A as UAC
    participant B as UAS
    A->>B: INVITE
    A->>B: CANCEL 复用原 branch
    B-->>A: 200 OK 对 CANCEL
    B-->>A: 487 Request Terminated
    A->>B: ACK
    Note over A,B: 已确立对话时改用 BYE 不发 ACK
```

### 12.4 重定向与订阅

3xx 把新目标交回主叫，订阅与通知构成事件框架的基本序列。

```mermaid
sequenceDiagram
    participant A as UAC
    participant R as 重定向服务器
    A->>R: INVITE
    R-->>A: 302 Moved Temporarily 带 Contact
    A->>A: 按新目标重新构造请求
```

### 12.5 多体消息

多分部消息按边界拆分，每分部单独标注类型与处置语义。

| 分部 | 类型 | 处置 |
| --- | --- | --- |
| 一 | application/sdp | 会话描述，Content-Disposition 为 session |
| 二 | application/octet-stream | 附加数据，handling 为 optional 时可忽略 |

```mermaid
flowchart TD
    A["multipart 体"] --> B["按 boundary 切分"]
    B --> C["分部一 application/sdp"]
    B --> D["分部二 附加数据"]
    C --> E["Content-Disposition 说明处置"]
    D --> F["handling 决定可否忽略"]
```

多分部按边界拆分，每分部单独标注类型与处置语义；handling 缺失按 required 处理。

### 12.6 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **Content-Length**：Content-Length 头字段，给出消息体的字节数。
- **Content-Type**：Content-Type 头字段，指示消息体的媒体类型。
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **Registrar**：注册器，接收 REGISTER 并把 AOR 与 Contact 的绑定写入位置服务。 （中文：注册器）
- **REGISTER**：REGISTER 方法，把 AOR 与 Contact 绑定写入位置服务。 （中文：注册）
- **Expires**：Expires 头字段，给出有效期（秒），常见于 REGISTER、SUBSCRIBE、Contact 参数。
- **tag**：tag 是 UA 生成的随机片段，From tag 由 UAC 生成，To tag 由 UAS 生成。 （中文：标签）
- **branch**：Via 的 branch 参数，早期基础规则事务匹配的主键，必须以 z9hG4bK 开头。 （中文：分支）
- **Via**：Via 记录请求经过的路径，并承载事务 branch 参数。 （中文：经由）
- **UDP**：无连接传输，SIP 默认支持的承载之一。
- **received**：Via 的 received 参数，记录请求实际来源 IP。

### 12.7 本章小结

报文序列是规则的投影：起始行与 Via 决定去向，身份四要素决定匹配，双 tag 决定对话，Content-Length 决定消息边界。阅读时应逐行回答「谁写的、谁会改、响应怎么回」。
典型报文序列宜按规则、流程与报文三层推进：先弄清规则怎么运转、注意点在哪，再看触发条件与状态释放时机，最后用报文核对字段归属。

**本章知识结构**

```mermaid
flowchart TD
    A["注册与认证"] --> B["基本呼叫"]
    B --> C["取消与终止"]
    B --> D["重定向与订阅"]
    C --> E["多体消息"]
```

**本章习题**

1. 在示例 INVITE 中标注哪些字段由代理改写、哪些端到端不变。
2. 比较 CANCEL 与 BYE 的 CSeq 与 branch 取值差异。
3. 在多体消息示例中说明 handling 参数如何影响解析失败时的处理。

---

## 第13章 状态综合与概念辨析

**本章提要**：本章把前面各章的状态机串成一次完整呼叫，并集中辨析易混概念与典型故障。

**学习目标**：能够按时间顺序复述一次呼叫中各层状态的建立与释放；掌握七组易混概念的边界；能够从现象反推应首先核查的机制。

**组织方式**：第 13 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 13.1 | 一次呼叫的状态迁移 | — |
| 13.2 | 概念辨析总表 | — |
| 13.3 | 故障现象与核查顺序 | — |
| 13.4 | 形式化描述与状态图 | — |
| 13.5 | 本章术语精解 | — |
| 13.6 | 本章小结 | — |

> 一次呼叫串起各层状态与排错顺序

```mermaid
flowchart TD
    A["上线：REGISTER 建立绑定"] --> B["建立：INVITE 产生逐跳事务"]
    B --> C["存续：对话保存路由集与远端目标"]
    C --> D["修改：re-INVITE 产生新事务"]
    D --> E["终止：BYE 结束对话与会话"]
    E --> F["残留事务按定时器释放"]
```

本章还有几处规范性细节值得先行交代：SIP 梯形描述了两台代理分别服务主叫域与被叫域的典型布局；INVITE 逐跳经代理转发，响应沿 Via 栈反向返回，无需再查询也无需代理保存状态；100 Trying 由下一跳产生，表示请求已收到且正在被路由，主要作用是快速抑制 UAC 的 INVITE 重传；100 从不被有状态代理向上转发；180 Ringing 沿 Via 栈返回，凡看到该 INVITE 的代理也会看到该 INVITE 的所有响应；主叫收到后停止请求重传但仍须等待最终响应；ACK 在会话建立后直接从主叫软电话发往被叫电话、绕过两台代理，因为端点已通过 INVITE/200 OK 交换从 Contact 中得知了对方地址，代理此前的查询已不再需要；若 biloxi.com 代理希望在整个会话期间留在信令路径上，它会在 INVITE 中加入 Record-Route；该值经 200 OK 回传给双方，并在对话存续期内保存，此后 ACK、BYE 及其 200 都经过它。这些细节与后面各节的判定互为补充，实现时须与状态机、响应码和定时器一起核对。

与此相连，还有一组容易在实现里被跳过的约束：BYE 直接在对端之间路由，同样绕过代理；BYE 的 200 OK 确认终止会话与 BYE 事务，但 BYE 之后不发送 ACK，因为 ACK 只用于确认对 INVITE 请求的响应；把请求处理划分为 INVITE 类与 non-INVITE 类，根源在于电话振铃到被接听可能经历很长时间，且 INVITE 可能分叉，需要把全部 200 OK 都投递给 UAC；会话期间改变媒体特征通过 re-INVITE 实现，它引用已存在的对话；对方以 200 OK 接受，请求者再以 ACK 确认，若不接受则回 488 之类的错误且同样收到一个 ACK；re-INVITE 失败并不会导致既有呼叫失败，会话继续沿用先前协商好的特征；这是排查「媒体变更失败但通话未断」时的关键判据；注册把 Bob 的 AOR 与当前登录主机的 Contact 关联写入位置服务；Bob 可以从家里与办公室两台电话同时注册，代理据此执行并行或顺序搜索来定位他。把这些约束与本节的状态迁移对照着读，比单独记忆结论更不容易漏。

再往下，有几条与本章主题相邻、同样按现行规则生效的要求：位置服务只是一个抽象概念，代理输入一个 URI 得到零个或多个 URI 的集合；注册是创建这些信息的一种方式而不是唯一方式；SIPS URI 保证从主叫方到被叫方所在域之间的所有 SIP 消息都使用 TLS 承载；此后请求如何安全送达被叫，取决于被叫方所在域的策略。它们不改变本章的主线，却常常决定异常分支上报文是否合规。

### 13.1 一次呼叫的状态迁移

上线阶段：用户代理注册绑定，接入侧建立并保活流，位置服务形成 AOR→Contact 映射。此阶段只有注册事务，没有对话。
建立阶段：初始 INVITE 在每一跳创建客户端与服务端事务；UAS 发送 1xx 并补齐 To tag，形成早期对话；2xx 确立对话与会话，UAC 以业务层 ACK 确认，服务端事务进入等待状态。
存续阶段：对话保存路由集、远端目标与序号；会话描述定义媒体。事务层在各自定时器到期后逐步释放，对话继续存在。
修改阶段：对话内 re-INVITE 或 UPDATE 产生新事务，按原子性刷新目标与会话参数；并发修改以 491 与随机退避处理。
终止阶段：BYE 结束对话与会话；各残留事务按定时器释放，绑定仍保留至有效期届满。

| 阶段 | 事务 | 对话 | 会话 |
| --- | --- | --- | --- |
| 上线 | 注册事务 | 无 | 无 |
| 建立 | 每跳 INVITE 事务 | 1xx 形成早期对话，2xx 确立 | offer 与 answer 完成 |
| 存续 | 事务按定时器释放 | 路由集与远端目标保存 | 媒体按描述承载 |
| 修改 | re-INVITE 产生新事务 | 目标可刷新 | 会话参数更新 |
| 终止 | BYE 事务 | BYE 结束 | 会话结束 |

```mermaid
stateDiagram-v2
    [*] --> 上线: REGISTER 建立绑定
    上线 --> 建立: INVITE 产生逐跳事务
    建立 --> 存续: 2xx 与 ACK 确立对话
    存续 --> 修改: re-INVITE 产生新事务
    存续 --> 终止: BYE
    修改 --> 终止: BYE
    终止 --> [*]: 残留事务按定时器释放
```

### 13.2 概念辨析总表

下列各组概念在状态机中处于不同层次，混同会直接导致实现偏差。

| 易混概念 | 分界 |
| --- | --- |
| 事务与对话 | 事务跳-by-跳、由定时器释放；对话端到端、由双 tag 维系 |
| 对话与会话 | 对话是信令关系；会话是媒体描述 |
| UAC 与 UAS | 一次事务中的逻辑角色，同一设备可互换 |
| INVITE 与 non-INVITE 事务 | 三次握手与两种 ACK 对两次握手与一种最终响应 |
| 401 与 407 | UAS 或注册器的挑战对代理的挑战 |
| loop 与 spiral | 前者为错误回 482，后者合法继续路由 |
| 逐跳安全与端到端保护 | TLS 保护链路，S/MIME 保护消息体 |
| CANCEL 与 BYE | 取消未完成的 INVITE 对终止已确立的对话 |

```mermaid
flowchart LR
    A["事务"] --> B["对话"] --> C["会话"]
    D["UAC"] -.-> E["UAS"]
    F["401"] -.-> G["407"]
    H["CANCEL"] -.-> I["BYE"]
```

### 13.3 故障现象与核查顺序

诊断应先判定所属协议层，再定位具体机制；下表按现象给出应首先核查的机制。

| 现象 | 首先核查 |
| --- | --- |
| 请求不断重传 | 100 是否逐跳生成、Timer A 与 E 是否按 T2 封顶 |
| 200 OK 持续重传 | 服务端是否保留事务状态、业务层 ACK 是否生成、Timer L 与 M |
| 481 或 487 | CANCEL 与 BYE 的 tag、branch 与 CSeq 是否匹配 |
| 信令全成功但无媒体 | 会话描述、媒体路径与地址转换，不属于事务层 |
| 420 或 421 | Require、Supported 与 Unsupported 的能力声明 |
| 482 或 483 | 环路检测与 Max-Forwards 递减 |
| 415 或 493 | Accept 系列声明、体类型与端到端加密体 |

```mermaid
flowchart TD
    A["观察现象"] --> B["判定所属协议层"]
    B --> C["定位具体机制"]
    C --> D["核对状态释放时机与字段一致性"]
    D --> E["复现并验证结论"]
```

### 13.4 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**排错手册：从现象反推到具体机制**

```text
# 诊断取证据清单
[ ] 完整报文（含 Via/Contact/Route/Record-Route）
[ ] Call-ID + 双 tag + CSeq + branch
[ ] 事务定时器与重传时间线
[ ] 逐跳日志（哪一跳没回 1xx / 最终响应）
[ ] 现行规则是否已适用
```

```mermaid
flowchart TD
    A["观察现象"] --> B{"属于哪一层"}
    B -->|语法与传输| C["查分帧 字段与消息边界"]
    B -->|事务| D["查 branch 状态名 定时器 重传"]
    B -->|对话与会话| E["查双 tag 路由集 目标刷新"]
    B -->|安全与扩展| F["查挑战 option tag 与声明"]
```

### 13.5 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

### 13.6 本章小结

状态综合的要点是三张时间表不重合：事务随定时器释放，对话随终止请求结束，会话随媒体描述变化。故障定位应先分层、再查状态释放时机与字段一致性。
状态综合与概念辨析各节共享同一条层间契约：先归一化、再判定、后释放；掌握这条顺序比单独记忆字段清单更有用。

**本章知识结构**

```mermaid
flowchart TD
    A["状态迁移"] --> B["概念辨析"]
    B --> C["故障核查"]
    C --> D["形式化判定"]
```

**本章习题**

1. 按时间顺序列出一次分叉呼叫中出现的事务、早期对话、确立对话与会话。
2. 为何「信令全成功但无媒体」不属于事务层故障？
3. 200 持续重传时，应依次核查哪三处状态？

---

## 第14章 实现与互通

**本章提要**：本章给出实现核查项、互通矩阵与异常用例清单，把前序规则转化为可验收的工程条目。

**学习目标**：能够按十类核查项评审一个实现；掌握三列互通矩阵的设计方法；能够列出覆盖异常流程的最小用例集。

**组织方式**：第 14 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 14.1 | 实现核查项 | — |
| 14.2 | 互通矩阵 | — |
| 14.3 | 异常用例集 | — |
| 14.4 | 形式化描述与状态图 | — |
| 14.5 | 本章术语精解 | — |
| 14.6 | 本章小结 | — |

> 把规则转成可验收的工程条目

```mermaid
flowchart TD
    A["实现核查项"] --> B["三列互通矩阵"]
    B --> C["异常用例集"]
    C --> D{"状态是否一致 字段是否可核验"}
    D -->|否| A
    D -->|是| E["验收通过"]
```

本章还有几处规范性细节值得先行交代：UAC 必须把任何无法识别的最终响应视为等同于该类别的 x00 响应码，且必须能够处理所有类别的 x00；未识别的非 100 临时响应必须按 183 处理，且必须能处理 100 与 183；若响应中存在多于一个 Via 头部字段值，UAC 应当丢弃该消息，因为出现在请求发起者之前的额外 Via 意味着消息被误路由或可能已损坏；To 无 tag 时，若 From tag、Call-ID 与 CSeq 与某个进行中事务完全相同但事务匹配不上，UAS 核心应当生成 482 Loop Detected，这是分叉后请求在 UAS 汇合的合并请求处理；请求处理是原子的：若请求被接受，与其关联的所有状态变更必须全部执行；若被拒绝，所有状态变更一个都不执行；UAS 不理解请求中的某个头部字段时必须忽略它并继续处理，并应忽略任何对处理请求并非必需的畸形头部字段。这些细节与后面各节的判定互为补充，实现时须与状态机、响应码和定时器一起核对。

与此相连，还有一组容易在实现里被跳过的约束：405 Method Not Allowed 必须带 Allow 列出该 UAS 支持的方法集合；501 用于 UAS 完全不认识该方法且对任何用户都不支持，而代理不论方法一律转发；415 响应必须带 Accept、Accept-Encoding 或 Accept-Language 列出可接受的格式；413 可去掉消息体或缩短后重试，416 改用 SIP URI，420 省略 Unsupported 所列扩展；上述 4xx 重试构成新的事务，应沿用前一请求相同的 Call-ID、To 与 From，但 CSeq 序列号应比前次大 1；认证挑战后的重试不视为新请求，因此不需要新的 Call-ID；503 无 Retry-After 时客户端必须表现得如同收到 500；收到 503 的客户端应尝试把请求转发到另一台服务器，且在 Retry-After 指定时长内不应把其他请求发给那台服务器；482、483 与 484 分别对应环路、跳数耗尽与地址不完整；485 Ambiguous 需要用户介入，与 3xx 可自动选择或顺序搜索的语义不同。把这些约束与本节的状态迁移对照着读，比单独记忆结论更不容易漏。

再往下，有几条与本章主题相邻、同样按现行规则生效的要求：诊断时运行日志须记录 Call-ID、双 tag、CSeq、branch、事务状态名与定时器事件；单靠响应码而不记事务状态，很难区分重传、迟到响应与分叉产生的多个事务；CANCEL 是逐跳请求，每个有状态代理跳都会自己应答；构造时其 Request-URI、Call-ID、To、CSeq 数字部分与 From 必须与被取消请求完全一致，且只含一个 Via、等于顶端 Via；实现自动重传与恢复时应避免在网络拥塞时进一步淹没网络：UA 检测到媒体故障后不建议自动生成 re-INVITE 或 BYE，确需自动发送时应在一段随机化间隔之后再发；代理转发请求时遇传输错误应表现得如同收到 503；转发响应时遇错误则丢弃该响应，且不应因此取消与该响应上下文关联的任何未决客户端事务。它们不改变本章的主线，却常常决定异常分支上报文是否合规。

### 14.1 实现核查项

核查按十类组织，每类均须同时覆盖正常流程与异常分支。

| 类别 | 必查内容 |
| --- | --- |
| 语法 | 六个强制头字段、CRLF、空行、Content-Length、续折行 |
| 事务 | 两种 ACK、branch 复用、状态机、定时器 |
| 对话 | 双 tag、路由集顺序、目标刷新、CSeq |
| 注册 | 同一 Call-ID、原子提交、423 与 Min-Expires |
| 代理 | 宽松路由、分叉聚合、环路检测、Max-Breadth |
| 传输 | 大消息改用拥塞可控传输、面向流分帧、连接复用 |
| 安全 | 401 与 407、算法协商、TLS 1.2 及以上、证书校验 |
| 扩展 | option tag、事件包、NOTIFY 时序 |
| 消息体 | multipart、handling、二进制体 |
| 诊断 | 记录 Call-ID、双 tag、CSeq、branch、状态名与定时器事件 |

```mermaid
flowchart TD
    A["十类核查"] --> B["语法 事务 对话 注册"]
    A --> C["代理 传输 安全"]
    A --> D["扩展 消息体 诊断"]
    B --> E["同时覆盖正常与异常分支"]
    C --> E
    D --> E
```

### 14.2 互通矩阵

按「仅基础实现／基础实现加现行修订／基础实现加修订与扩展」三列设计，每列执行注册、基本呼叫、认证、事件与地址转换恢复五组场景，记录差异并写入产品兼容说明。
兼容性判定不得依赖运行时猜测：能力由 option tag 与 Allow／Allow-Events 显式声明，不支持时按 420、421、489、501 等规则明确回应。

| 场景 | 仅基础实现 | 基础实现加现行规则 | 基础实现加现行规则与扩展 |
| --- | --- | --- | --- |
| 注册 | 基本绑定 | 成功后状态保留、令牌授权 | outbound、Path 与流令牌 |
| 基本呼叫 | 三次握手 | 2xx 后事务状态与 Timer L 与 M | 可靠临时响应与目标刷新 |
| 认证 | MD5 摘要 | SHA-256 与 SHA-512-256、强制 qop | Bearer 与第三方令牌 |
| 事件 | 早期框架 | 现行框架的 NOTIFY 时序 | 呈现与共享状态 |
| 地址转换恢复 | received 与 rport | 连接复用与保活 | 实例 ID 与 reg-id |

```mermaid
flowchart LR
    A["仅基础实现"] --> D["对比差异"]
    B["基础实现加现行规则"] --> D
    C["基础实现加现行规则与扩展"] --> D
    D --> E["五组场景"]
    E --> F["写入产品兼容说明"]
```

兼容性判定不得依赖运行时猜测：能力由 option tag 与 Allow、Allow-Events 显式声明。

### 14.3 异常用例集

语法类：续折行、引号内逗号、name-addr 特殊字符、IPv6 字面量、多字节体与内容长度、长连接粘包与拆包。
状态类：两种 ACK、2xx 重传、CANCEL 与 2xx 竞态、会话修改 glare、非 INVITE 重传与迟到响应、终止后的事务清理、目标刷新竞态。
网络安全类：401／407 两条线、多挑战选择、算法协商、令牌校验、TLS 版本与域证书校验、端到端签名与加密顺序。
扩展与接入类：订阅与通知乱序、退订与 reason、流保活与恢复、提示音 URN 组合、多分部消息处置、共享呈现状态同步。

| 类别 | 用例 |
| --- | --- |
| 语法 | 续折行、引号内逗号、name-addr 特殊字符、IPv6 字面量、多字节体、长连接粘包与拆包 |
| 状态 | 两种 ACK、2xx 重传、CANCEL 与 2xx 竞态、glare、迟到响应、终止后清理、目标刷新竞态 |
| 网络安全 | 401 与 407 两条线、多挑战选择、算法协商、令牌校验、TLS 版本与域证书校验、签名与加密顺序 |
| 扩展接入 | 订阅与通知乱序、退订与 reason、流保活与恢复、提示音 URN、多分部处置、共享呈现同步 |

```mermaid
flowchart TD
    A["异常用例"] --> B["语法类"]
    A --> C["状态类"]
    A --> D["网络安全类"]
    A --> E["扩展与接入类"]
    B --> F["覆盖正常与异常分支"]
    C --> F
    D --> F
    E --> F
```

### 14.4 形式化描述与状态图

下列图示与表格把本章关键规则按可核对的形式展开；每个节点对应已讲述的判定步骤，未画出的分支仍按正文规则处理。

**实现核查项与互通测试矩阵**

```text
# 三列互通矩阵（实现说明）
列A: 仅仅基础实现
列B: 基础实现加现行规则
列C: 基础实现加现行规则与扩展(Outbound/事件/SCA 等)
每组跑：注册 / 基本呼叫 / 认证 / 事件 / NAT 恢复
记录差异并写入产品兼容说明，不得以运行时推断替代兼容性声明
```

```mermaid
flowchart TD
    A["仅基础实现"] --> D["对比差异"]
    B["基础实现加现行规则"] --> D
    C["基础实现加现行规则与扩展"] --> D
    D --> E["注册 呼叫 认证 事件 地址转换恢复五组场景"]
    E --> F["写入产品兼容说明"]
```

### 14.5 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

### 14.6 本章小结

实现验收的判据不是「正常呼叫能通」，而是异常流程下状态是否一致、字段是否可核验、修订规则是否已叠加。三列互通矩阵把兼容性从隐式假设变为显式声明。
习题用于检验能否把结论迁移到异常分支。

**本章知识结构**

```mermaid
flowchart TD
    A["实现核查项"] --> B["互通矩阵"]
    B --> C["异常用例集"]
    C --> D["验收结论"]
```

**本章习题**

1. 为何互通测试必须包含 2xx 后状态保留与迟到响应两类用例？
2. 三列互通矩阵中「仅基础实现」一列最可能暴露哪些差异？
3. 列出五条与地址转换相关的必测异常用例。

---

## 第15章 术语索引与知识点对照

**本章提要**：本章给出术语定义索引、知识点与章节对照表，以及综合习题。

**学习目标**：能够快速检索术语定义；能够按知识点定位相应章节；通过综合习题检验跨章理解。

**组织方式**：第 15 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 15.1 | 术语索引 | 1 |
| 15.2 | 知识点—章节对照 | — |
| 15.3 | 综合习题 | — |
| 15.4 | 本章术语精解 | — |
| 15.5 | 本章小结 | — |
| 15.6 | 术语全索引 | — |
| 15.7 | 知识点—章节对照 | — |
| 15.8 | 原始节次覆盖索引 | — |
| 15.9 | 综合习题 | — |

> 按名称、知识点与节次三条路径检索

```mermaid
flowchart LR
    A["术语"] --> B["四层说明"]
    B --> C["知识点"]
    C --> D["章节落点"]
    D --> E["原始规范节次"]
```

本章还有几处规范性细节值得先行交代：loose routing 译作宽松路由，strict routing 译作严格路由，loop 是环路，spiral 是螺形，forking 是分叉，early dialog 是早期对话；TU 是事务用户（Transaction User），UAC 与 UAS 分别是用户代理客户端与用户代理服务器；Location Service 是位置服务，Registrar 是注册器，Redirect Server 是重定向服务器；offer/answer 译作要约与应答，target refresh request 译作目标刷新请求，glare 是同时发出 offer 的冲突，re-INVITE 是对话内重发的 INVITE 请求；GRUU 是全局可路由 UA URI，PRACK 是临时响应确认，UPDATE 是对话内状态更新，message/sip 隧道用于把整条 SIP 消息封装进 MIME 体。这些细节与后面各节的判定互为补充，实现时须与状态机、响应码和定时器一起核对。

### 15.1 术语索引

下表按术语首字顺序列出全书核心概念的定义；原理与实现要求见各对应章节。

| 检索入口 | 内容 |
| --- | --- |
| 术语速查 | 每章「本章术语精解」按名称给出定义 |
| 四层索引 | 定义、原理、实现要求、概念辨析 |
| 知识点对照 | 按知识点定位章节落点 |
| 原始节次索引 | 核查规范节次的覆盖情况 |

#### 15.1.1 规范性参考文献的语义与实现

顺着术语索引与知识点对照往下，规范性参考文献、资料性参考文献 Table的定时器取值致谢这一段要讲清楚的是：multipart 的原理在于：用于同时携带会话描述、附加数据、备选表示等。Digest 认证中的 realm 译作域，nonce 是一次性数，qop 是保护质量；S/MIME 是安全 MIME，CMS 是加密消息语法，JWT 是 JSON Web Token。

顺着规范性参考文献、资料性参考文献 Table的定时器取值致谢往下，multipart 的实现要求是：规定 UA 必须支持 multipart，并细化 mixed/alternative/related 与 handling；边界字符串、嵌套层级与 Content-Length 任一处算错，都会导致后续消息解析错位。

把这条放到一次呼叫里看：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成；Timer A 的取值决定状态保留到何时（INVITE 客户端请求重传，T1 起指数退避至 T2）；释放过早会丢失迟到报文的匹配上下文，释放过晚会占用资源。

实现上，规范性关键词 MUST/REQUIRED/SHALL 译作必须/要求，MUST NOT/SHALL NOT 译作不得/禁止，SHOULD/RECOMMENDED 译作应当/宜，MAY/OPTIONAL 译作可以/可选；术语中英对照须随首次出现给出：AOR 是记录地址，dialog 是会话意义上的「对话」，transaction 是「事务」，binding 是「绑定」，B2BUA 是背对背用户代理。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 规范性参考文献、资料性参考文献 Table的定时器取值致谢这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合规范性参考文献、资料性参考文献 Table的定时器取值致谢核对：收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。
- 在规范性参考文献、资料性参考文献 Table的定时器取值致谢上，收到 100 只表示下一跳已收到并正在处理，它由逐跳生成、抑制上游请求重传，事务用户不得自行生成。

---

### 15.2 知识点—章节对照

下表把全书覆盖的知识点归到相应章节，用于复习与查漏。

| 检索目标 | 路径 |
| --- | --- |
| 术语定义 | 术语全索引 |
| 知识点落点 | 知识点—章节对照 |
| 规范节次覆盖 | 原始节次覆盖索引 |
| 现行规则归属 | 第 16 章 |

### 15.3 综合习题

下列习题需跨章作答，重在说明机制之间的边界与顺序。

| 题型 | 检验目标 |
| --- | --- |
| 状态迁移 | 能否按时间顺序复述各层状态的建立与释放 |
| 概念辨析 | 能否区分事务、对话与会话 |
| 异常分支 | 能否把结论迁移到重传、竞态与失败响应 |

### 15.4 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **MIME**：MIME 体系，SIP 消息体借用的类型/编码框架。
- **MESSAGE**：MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。
- **Content-Disposition**：Content-Disposition 头字段，说明体的处置语义与 handling 参数。
- **multipart**：multipart 体类型，把多个体部分打包在一条消息里。
- **Session**：会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话）
- **SDP**：会话描述协议，通常在 SIP 消息体里描述媒体流。 （中文：会话描述协议）
- **INVITE**：INVITE 方法，用于发起会话（也可在对话内用于修改会话）。
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **UDP**：无连接传输，SIP 默认支持的承载之一。
- **T1**：SIP 事务的基本时间单位，通常 500ms，用作 RTT 估计。
- **SCTP**：SCTP，消息边界保留的传输协议，SIP 可承载其上。

### 15.5 本章小结

术语索引解决「概念是什么」，知识点对照解决「在哪一章讲」，综合习题检验「能否把分层、阶段与同类三条线索合并使用」。
术语索引与知识点对照宜按规则、流程与报文三层推进：先弄清规则怎么运转、注意点在哪，再看触发条件与状态释放时机，最后用报文核对字段归属。

**本章知识结构**

```mermaid
flowchart LR
    A["术语索引"] --> B["四层说明"]
    B --> C["知识点对照"]
    C --> D["节次覆盖索引"]
    D --> E["综合习题"]
```

**本章习题**

1. 任选一个扩展方法，说明它在语法层、事务层与对话层分别引入什么。
2. 以一次跨域、经地址转换、带认证与分叉的呼叫为例，列出经过的所有事务。
3. 说明「规范修订」与「扩展叠加」在实现核查中有何不同。

---

### 15.6 术语全索引

本节把全书核心术语按「定义—原理—实现要求—概念辨析」四层列成表格，便于逐项检索与对照。

```mermaid
flowchart LR
    A["定义：是什么"] --> B["原理：为什么"]
    B --> C["实现要求：怎么做"]
    C --> D["概念辨析：易错边界"]
```

| 术语 | 定义 | 原理 | 实现要求 | 概念辨析 |
| --- | --- | --- | --- | --- |
| **SIP** | 会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 | 它把「谁和谁通话、用什么媒体」的协商从媒体传输里剥离出来，媒体由 RTP 等独立通道承载。 | 实现时把 SIP 状态机与媒体栈解耦：信令成功不等于媒体一定通。 | 典型实现偏差为把 SIP 当成语音协议，于是忽略 SDP/媒体路径/NAT，出现「信令全 200 OK 但没声音」。 |
| **UA** | User Agent，SIP 端点，既能发起请求也能接收请求。 | UAC/UAS 是一次事务中的角色，不是设备类型；同一台 UA 在不同事务里角色相反。 | 代码里把「客户端逻辑」和「服务端逻辑」都实现，用事务角色分派而不是用设备型号分派。 | 把 UAC 写死成「主叫」会导致被叫侧发起 BYE/re-INVITE 时状态错乱。 |
| **UAC** | User Agent Client，发起请求并接收响应的逻辑角色。 | 所有请求都由某个 UAC 生成；它负责构造必备头字段、发送请求、处理响应与 3xx 重定向。 | 必备骨架：Request-URI、To、From（带 tag）、Call-ID、CSeq、Max-Forwards、Via。 | 重传时重新生成 Call-ID/From tag/CSeq 是严重错误，会被当成另一通呼叫。 |
| **UAS** | User Agent Server，接收请求、校验并生成响应的逻辑角色。 | 它按「方法→头字段→内容→扩展→业务→响应」的固定顺序处理，保证错误响应码可预期。 | 生成响应时复制请求的 Via/From/To/Call-ID/CSeq，并按需补 To tag、Contact、Record-Route。 | 业务处理失败就一律 500，会掩盖 420/415/481 等本应更精确的响应。 |
| **Proxy** | 代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 | 它把「用户在哪」「运营商怎么路由」与终端解耦，是 SIP 网络规模化的关键。 | 有状态代理要同时维护服务端事务与客户端事务；无状态代理只做转发。 | 代理擅自改写端到端头字段（如 From/To/Call-ID）会破坏事务与对话匹配。 |
| **Stateful Proxy** | 有状态代理，为每个请求/分支保存事务状态。 | 只有记住事务，才能聚合分叉响应、转发 CANCEL、吸收重传、处理 Timer C。 | 转发前加 Via、减 Max-Forwards、按需插 Record-Route，并为每个分支建客户端事务。 | 把有状态代理当无状态用，分叉场景下会出现多个 2xx 无法正确回送。 |
| **Stateless Proxy** | 无状态代理，转发后不保留事务状态。 | 吞吐高、内存省，适合纯转发/负载分担的简单位置。 | 不聚合响应、不发 CANCEL、不吸收重传，能力边界要在部署文档里写清楚。 | 在需要分叉、鉴权、计费或 NAT 处理的链路上误用无状态代理，问题会表现为「偶发丢响应」。 |
| **Registrar** | 注册器，接收 REGISTER 并把 AOR 与 Contact 的绑定写入位置服务。 | 它让「一个逻辑身份」对应「当前可达的一个或多个设备地址」。 | 处理前必须鉴权；成功后在 200 OK 里列出当前绑定及剩余有效期。 | 把注册当成「登录会话」会带来错误的心跳与超时设计；绑定是靠有效期自然过期的。 |
| **Location Service** | 位置服务，registrar 写入、代理查询的绑定数据库。 | 它是移动性与多设备可达的支点：代理按 AOR 查到零到多个 Contact。 | 绑定以 AOR+Contact 为键，带有效期；查询结果是分叉的输入。 | 绑定未过期但设备已掉线时，呼叫会先「找到」再超时，这是位置服务而非 SIP 协议的局限。 |
| **Redirect Server** | 重定向服务器，用 3xx 把新地址返回给 UAC，自己不转发请求。 | 把路由决策交回主叫，服务器侧更轻，也便于做号码变换类业务。 | 3xx 的 Contact 列出候选目标；UAC 重新构造请求并递归限制。 | 把 3xx 当 4xx 直接失败，或无限跟随重定向，都会造成呼叫不通或环路。 |
| **AOR** | Address-of-Record，对外公布的逻辑身份，例如 sip:alice@example.com。 | 它是「找人」用的地址，不指向具体设备；设备地址是 Contact。 | REGISTER 的 To 就是待注册的 AOR，Request-URI 指向 registrar 所在域。 | 把 AOR 直接当设备地址发请求，在注册/移动/多设备场景必然失败。 |
| **Contact** | Contact 头字段给出 UA 直接可达的 URI。 | 注册时它建立绑定；会话建立时它成为对话远端目标，供对端绕过代理发后续请求。 | 可带 expires、q、+sip.instance、reg-id、ob 等参数；2xx 里的 Contact 决定 ACK/BYE 的 Request-URI。 | 代理为了「留在路径里」而删掉 Contact 是错的，正确做法是插 Record-Route。 |
| **Dialog** | 对话，由 Call-ID + 本地 tag + 远端 tag 标识的、持续一段时间的对等关系。 | 它保存路由集、远端目标、序列号等上下文，使后续请求不必重新查位置服务。 | 对话内 Request-URI 取远端目标；CSeq 单调递增；From/To tag 固定。 | 把对话等同于「通话」是错的：SUBSCRIBE 也能建对话，而 REGISTER/OPTIONS/MESSAGE 不建对话。 |
| **Transaction** | 事务，一个请求加所有响应（及相应 ACK）的可靠交付单元，跳-by-跳存在。 | 它把丢包、重传、超时收敛在一层，上层 TU 只看到「最终响应」。 | 由 Via 的 branch + sent-by + CSeq 方法匹配；每个代理跳各有自己的事务。 | 把事务与对话混用会出现「BYE 之后状态全丢但 200 OK 还在重传」这类疑难问题。 |
| **TU** | Transaction User，事务用户，使用事务层服务的上层逻辑（UAC/UAS/代理/注册器核心）。 | 分层让「重传可靠性」与「业务语义」解耦；TU 不自己补发请求。 | 事务层把最终响应交给 TU；2xx 到 INVITE 的 ACK 由 TU 生成。 | TU 自己再重发一遍请求，会与事务层重传叠加成风暴。 |
| **Session** | 会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 | SIP 只负责协商与生命周期，媒体本身走独立通道。 | offer/answer 放在 INVITE/2xx（或相应扩展）消息体里；本书不展开 SDP 完整规范。 | 把「会话建立成功」等同于「媒体已连通」是诊断中最常见的误判。 |
| **Call-ID** | Call-ID 头字段，唯一标识一次呼叫或一组相关请求的不透明字符串。 | 它与 From tag、To tag 共同组成 dialog ID，也是事务匹配的基础之一。 | 同一对话内所有请求共享；重传必须完全一致；应含不可预测随机成分。 | 把它当鉴权凭据或计费会话 ID 使用，语义与安全性都不成立。 |
| **CSeq** | CSeq 头字段 = 序号 + 方法名，用于排序与事务匹配。 | 方法名参与匹配，使同一序号下的 INVITE 与 ACK 能区分；序号防止旧请求被重放。 | 对话内单调递增；重传完全复用；ACK for 2xx 用相同序号、方法改为 ACK。 | 代理转发时改动 CSeq 会破坏端到端匹配；UAS 忽略序号回退会放过重复请求。 |
| **tag** | tag 是 UA 生成的随机片段，From tag 由 UAC 生成，To tag 由 UAS 生成。 | 它让同一 AOR 下的多个对话、以及分叉产生的多个 2xx 可区分。 | 与 Call-ID 组成 dialog ID；生成需不可预测，且在同一对话内保持不变。 | 分叉时所有分支共用同一个 To tag，会让 UAC 把多个 2xx 误判为同一对话。 |
| **From** | From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。 | 它是身份声明与 dialog ID 的一部分，不用于路由。 | 重传、挑战与重试中保持 From tag 不变；显示名不参与协议判断。 | 把 From 当「回送地址」用，会与 Via/Contact 的职责冲突。 |
| **To** | To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。 | To tag 是区分分叉分支与建立对话的关键。 | UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。 | UAC 自己猜一个 To tag，或 UAS 在不同 2xx 中复用同一个 tag，都会破坏对话模型。 |
| **Via** | Via 记录请求经过的路径，并承载事务 branch 参数。 | 响应不靠「原路返回的网络连接」，而是靠 Via 逐跳回送；这是 SIP 与 HTTP 的重要差别。 | 发起方生成最外层 Via，每个转发代理在最前面追加一层；响应按相反方向剥离。 | 忘了加自己的 Via，或转发时把已有 Via 重写，会导致响应回不到上游。 |
| **branch** | Via 的 branch 参数，早期基础规则事务匹配的主键，必须以 z9hG4bK 开头。 | 它把「同一请求的重传」与「不同请求/不同分支」区分开，代理据此聚合分叉响应。 | 同一事务所有重传保持相同 branch；分叉的每个新分支生成新的 branch；ACK for 非 2xx 复用 INVITE 的 branch。 | 每次重传都换 branch，会把重传当成新请求，触发重复振铃或重复计费。 |
| **z9hG4bK** | 早期基础规则规定 branch 参数的固定 magic cookie 前缀。 | 用来区分「按早期基础规则规则生成的事务标识」与老版本的branch 值。 | 解析器见到该前缀就按早期基础规则的匹配规则处理；兼容老设备时才走旧逻辑。 | 自定义前缀或省略该前缀，会让严格按早期基础规则实现的对端无法匹配事务。 |
| **received** | Via 的 received 参数，记录请求实际来源 IP。 | 让响应能回到 NAT/多地址环境下真正的源地址，而不是 Via 里写的地址。 | 代理发现源地址与 sent-by 不一致时添加；响应回送时优先使用它。 | 忽略 received 是「请求出得去、响应回不来」的经典原因。 |
| **rport** | Via 的 rport 参数，配合对称响应路由使用，记录实际源端口。 | 解决客户端用临时端口发请求、却期望响应回到同一端口的问题。 | 客户端发空 rport，代理填入实际端口；响应发往该端口。 | 只处理 received 不处理 rport，在 NAT 后仍可能丢响应。 |
| **Max-Forwards** | Max-Forwards 头字段，每经一跳减一，到 0 时回 483 Too Many Hops。 | 限制转发链长度，避免配置错误把请求无限转发。 | UAC 常取 70；代理转发前必须递减。 | 它不是防环/防放大机制； 要求配合环路检测与 Max-Breadth。 |
| **Request-URI** | 请求行里的目标 URI，是请求要送达的逻辑地址。 | 初始请求常为 AOR；对话内请求改为远端目标 Contact；Route 存在时下一跳由 Route 决定。 | 重定向通过 3xx 的 Contact 告知新目标，而不是由代理静默改写上游请求。 | 对话内继续把 Request-URI 填成 AOR，会绕开远端目标，导致 BYE 送错地方。 |
| **Route** | Route 头字段列出请求必须经由的代理，顺序即经过顺序。 | 它让对话双方把「信令路径」固定下来，而不必每次重新查位置服务。 | 顶部 Route 指向自己时先移除再决定下一跳；松散路由靠 lr 参数识别。 | 把 Route 当成「可选宜」忽略，会让 Record-Route 失效、代理被绕过。 |
| **Record-Route** | Record-Route 由希望留在后续请求路径上的代理插入，最终成为对话的路由集。 | 它解决「初始 INVITE 经过代理，但 BYE/re-INVITE 不该再走一次位置服务」的问题。 | UAC 侧按响应中顺序记录，UAS 侧反转并调整方向；2xx 与 ACK 中的传播要一致。 | 只在请求方向插入、响应方向漏插，会造成单方向后续请求绕路或失败。 |
| **lr** | lr 是 Route/Record-Route URI 的参数，表示松散路由（loose routing）。 | 松散路由时代理只把请求发到指定下一跳，不改写 Request-URI；严格路由则改写。 | 逐跳按 Route 是否带 lr 分别处理，混合组网时不能全局用一种模式。 | 把严格路由代理当松散路由处理，Request-URI 会被改错，目标域名丢失。 |
| **strict routing** | 严格路由：无 lr 参数的 Route，下一跳代理会改写 Request-URI。 | 这是早期 SIP 路由模型，早期基础规则保留兼容但推荐松散路由。 | 处理时把原 Request-URI 暂存到最后一个 Route，逐跳前移。 | 与松散路由混用时顺序判断错误，是跨域呼叫失败的常见原因。 |
| **loose routing** | 松散路由：带 lr 参数，代理按 Route 指定下一跳转发但不改 Request-URI。 | 它保持端到端目标不变，只控制路径，是现代 SIP 网络的默认模型。 | 顶部 Route 指向自身时剥离；否则按该 URI 解析下一跳。 | 实现里漏掉「顶部 Route 属于自己」这一步，会把请求又发给自己形成环。 |
| **forking** | 分叉：代理把同一请求复制到多个目标。 | 支持「一个号码多设备同时响」与串行找人，但也带来响应聚合与放大风险。 | 每个分支建独立客户端事务；按 6xx/2xx/最优响应的规则聚合。 | 扇出无上限会被少量请求放大成代理间洪泛。 |
| **parallel forking** | 并行分叉：同时向所有目标转发请求。 | 缩短接通时间，适合多终端同振。 | 任一分支收到 2xx 即向上游转发；收到 6xx 应取消其余分支。 | 多个 2xx 会各自带不同 To tag，UAC 必须分别 ACK、分别建对话。 |
| **serial forking** | 串行分叉：按顺序尝试目标，前一个失败或超时后再试下一个。 | 节省并发资源，适合「先手机后语音信箱」类策略。 | 依赖 3xx/4xx/5xx/6xx 与 Timer C 决定何时切换。 | 没有超时上限会让串行链拖得很长，主叫侧早已放弃。 |
| **spiral** | 螺旋：请求回到同一代理，但 Request-URI/目标已变化，属于合法路由。 | 它与环路不同，不能一律拒绝，否则会破坏某些业务路由。 | 环路检测要区分「同一事务重复经过」与「目标变化后再次经过」。 | 把螺旋误判为环路会误回 482，导致合法前转/业务路由失败。 |
| **loop** | 环路：同一请求在代理间无变化地循环。 | 在分叉下会指数放大流量，是重点修补的安全问题。 | 基于 branch 与 Via 历史做检测；Max-Forwards 只是辅助。 | 只靠 Max-Forwards 减一不足以阻止放大攻击。 |
| **merged request** | 合并请求：分叉后同一请求经不同路径到达同一 UAS。 | UAS 必须识别，避免对同一 INVITE 处理两次。 | 按早期基础规则的规则检测并回 482（Loop Detected）等。 | 忽略合并请求会出现重复振铃、重复会话与重复计费。 |
| **INVITE** | INVITE 方法，用于发起会话（也可在对话内用于修改会话）。 | 它是 SIP 中唯一需要三次握手的请求：INVITE → 最终响应 → ACK。 | 初始 INVITE 携带 offer、Contact；UAC 需处理 1xx/2xx/3xx/4xx/5xx/6xx。 | 把 re-INVITE 当「新呼叫」会重置 dialog ID，导致原有对话状态丢失。 |
| **ACK** | ACK 方法，确认收到 INVITE 的最终响应。 | 2xx 的 ACK 由 TU 生成、是新的事务、Request-URI 取 2xx 的 Contact；非 2xx 的 ACK 由事务层生成、复用原 branch。 | 收到 2xx 必须立即 ACK；CSeq 序号同 INVITE，方法改为 ACK。 | 两种 ACK 混用会让 UAS 一直重传 200 OK，直到 Timer H 超时。 |
| **BYE** | BYE 方法，终止已建立的会话与对话。 | 它是对话内请求，任一方都可发，不需要 ACK，也不带消息体。 | Request-URI 取远端目标；UAS 回 200 OK 后释放对话。 | 未接通时用 BYE、已接通时用 CANCEL，是两种典型误用。 |
| **CANCEL** | CANCEL 方法，取消一个尚未产生最终响应的请求事务。 | 它与被取消请求存在竞态：2xx 一旦发出，取消就失去意义。 | 自身是独立事务，回 200 OK；被取消的 INVITE 回 487；代理向待响应分支转发。 | 把 CANCEL 当成「挂断」或给 CANCEL 带消息体，都不符合规范。 |
| **REGISTER** | REGISTER 方法，把 AOR 与 Contact 绑定写入位置服务。 | 它是 SIP 移动性与多设备的基础，不是登录会话。 | To 为 AOR，Contact 为设备地址，Expires 指定有效期；不带 Contact 时用于查询绑定。 | Contact: * + Expires: 0 是清空所有绑定，误用会「注销」全部设备。 |
| **OPTIONS** | OPTIONS 方法，查询对端能力。 | 用于发现支持的方法、内容类型、扩展，而不是心跳保活。 | 200 OK 里用 Allow / Accept / Supported 等报告能力；不建立对话。 | 把 OPTIONS 当保活会引入不必要的负载与状态，保活应使用机制。 |
| **MESSAGE** | MESSAGE 方法，承载即时消息类内容；其端到端安全用法见第 10 章。 | 它提供「一次请求带一段内容」的短消息模型，不建立对话。 | 端到端保护需 S/MIME；尺寸、失败处理与 MSRP 场景由后出规范细化。 | 把逐跳 TLS 当成端到端加密，会误判 MESSAGE 内容的机密性边界。 |
| **SUBSCRIBE** | SUBSCRIBE 方法，订阅某类事件的状态变化；现行框架对其进行整体修订。 | 它把「状态变化时通知我」变成可刷新、可终止的显式关系。 | 带 Event、Expires；刷新即重发；Expires: 0 退订；可创建对话用法。 | 把订阅对话当成媒体会话，会在收到 NOTIFY 时误用会话状态机。 |
| **NOTIFY** | NOTIFY 方法，通知者向订阅者推送事件状态。 | 它是订阅关系里真正承载状态信息的请求，可在订阅被 200 确认之前就到达。 | 带 Event 与 Subscription-State；订阅者需按 active/pending/terminated 与 reason 处理。 | 把它当 SUBSCRIBE 的响应会错配事务，表现为 481 或状态不同步。 |
| **UPDATE** | UPDATE 方法，在对话建立前后修改会话参数或做目标刷新（按现行规则涉及）。 | 它比 re-INVITE 更轻量，不改变已确认的会话状态时机。 | 作为 target refresh 时，Contact 变化在 2xx/ACK 生效；失败回滚。 | 把它当成「一定不带 offer 的心跳」会忽略目标刷新语义。 |
| **PUBLISH** | PUBLISH 方法，向状态服务器发布事件状态（本书资料事件框架相关章节提及）。 | 与 SUBSCRIBE/NOTIFY 配合构成「发布—订阅」体系。 | 发布的是事件状态而非会话媒体；不在早期基础规则核心方法集内。 | 把 PUBLISH 当作 MESSAGE 用，会让状态服务器收到无法解释的体。 |
| **REFER** | REFER 方法，请求对端向第三方发起请求，常用于呼叫转移类业务。 | 它把「触发一个新动作」而不是「修改当前会话」交给对端。 | 需要相应的事件通知机制报告结果；不在早期基础规则核心方法集内。 | 缺少授权与结果通知时，转移会被静默执行且无法追踪。 |
| **PRACK** | PRACK 方法，对可靠临时响应做确认，属于 SIP 扩展。 | 它让 1xx 具备可靠性，用于需要早期媒体协商的场景。 | 本书资料未包含其完整规范，本书只在早期基础规则范围内说明 1xx 通用行为。 | 在本书资料依据之外宣称 PRACK 的必选行为，会超出本资料范围。 |
| **100 Trying** | 100 Trying，逐跳生成的 1xx 响应，表示「下一跳已收到、正在处理」。 | 用于抑制上游重传，不表达业务逻辑，也不代表被叫已振铃。 | 由代理/事务层生成，不应被当作「对方已接受」上报业务。 | 业务层收到 100 就认为呼叫已接续，会导致过早计费或过早放音。 |
| **180 Ringing** | 180 Ringing，表示被叫正在振铃。 | 给主叫提供可听/可见的进展反馈，可端到端传递。 | UAC 收到后应停止 INVITE 客户端事务重传（进入 Proceeding），但仍等待最终响应。 | 把 180 当作「一定会有 200 OK」是错的，后续可能是 486/487/603。 |
| **183 Session Progress** | 183 会话进展，可携带会话描述用于早期媒体。 | 让主叫在接通前收到回铃音或提示音的媒体参数。 | 属于 1xx，不改变事务最终结果；体处理遵循消息体规则。 | 把 183 里的会话描述当成最终 answer，会导致媒体参数与 200 OK 不一致。 |
| **200 OK** | 200 OK，成功响应；具体含义随方法而变。 | 对 INVITE 表示接受并建立会话，对 BYE 表示确认结束，对 REGISTER 表示返回绑定列表。 | INVITE 的 2xx 必须带 To tag、Contact，且 UAS 需重传直到收到 ACK。 | 分叉下多个 200 OK 各自建对话，UAC 必须逐个 ACK，不能只 ACK 第一个。 |
| **3xx** | 3xx 重定向类响应，给出新的目标地址或替代服务。 | 把路由决策交回 UAC，服务器不代为转发。 | Contact 列出候选；UAC 重新构造请求，并限制递归次数与环路。 | 无限跟随 3xx 或忽略 Contact 只用原 AOR 重试，都会导致呼叫失败或环路。 |
| **401** | 401 Unauthorized，UAS/registrar 发起的认证挑战。 | 它不是失败，而是「请带凭据重来」。 | 配合 WWW-Authenticate / Authorization；重发请求 CSeq 递增，Call-ID 与 From tag 不变。 | 把 401 当最终失败直接放音提示「密码错误」，会跳过正常挑战流程。 |
| **407** | 407 Proxy Authentication Required，代理发起的认证挑战。 | 与 401 平行，但凭据放在 Proxy-Authorization 里，作用范围是逐跳。 | 代理回 407，UAC 重发请求带 Proxy-Authorization。 | 用 Authorization 去应答 407，或用 Proxy-Authorization 去应答 401，都会被拒绝。 |
| **408** | 408 Request Timeout，规定时间内没有产生最终响应。 | 常与事务超时（Timer B/F/C）相关，是诊断中判断「哪一跳慢了」的信号。 | UAC 不应未经判定地重试；先定位是哪一跳没有响应。 | 把 408 一律归咎于被叫离线，会掩盖代理或 DNS/传输层问题。 |
| **420 Bad Extension** | 420，Require/Proxy-Require 中出现不支持的 option tag。 | 它把「能力协商失败」与「请求语法错误」区分开。 | 响应必须带 Unsupported 列出不支持的标签；UAS 在业务处理前检查。 | 静默忽略 Require 会让对端以为扩展已生效，后续行为不可预期。 |
| **423** | 423 Interval Too Brief，注册有效期短于注册器允许的最小值。 | 配合 Min-Expires 告知下限，避免高频刷新把位置服务压垮。 | UAC 收到后提高 Expires 再重试，而不是反复用原值重发。 | 忽略 Min-Expires 会陷入 423 重试风暴。 |
| **481** | 481 Call/Transaction Does Not Exist，事件中常表示订阅/对话状态已不存在。 | 提示订阅者需要重新建立订阅，而不是简单重试同一请求。 | SUBSCRIBE/NOTIFY/CANCEL/BYE 等的匹配规则略有差异，先看状态是否被过早释放。 | 把 481 一律当网络错误重试，会让订阅永远建不起来。 |
| **482** | 482 Loop Detected，检测到环路或合并请求。 | 保护网络不被循环请求消耗资源。 | 基于 Via 历史与 branch 判断；螺旋不应误判为环路。 | 把合法螺旋误判为环路会让前转类业务失败。 |
| **483** | 483 Too Many Hops，Max-Forwards 耗尽。 | 提示转发链过长，通常意味着配置环路或路由错误。 | 检查每一跳是否递减 Max-Forwards、Route 是否指向自身。 | 只靠加大初始值掩盖问题，会放大资源消耗。 |
| **486** | 486 Busy Here，被叫忙。 | 属于 4xx 的明确用户状态，代理可据此尝试其它分支或语音信箱。 | UAC 可把 486 转成听忙音，不应无限重拨。 | 与 600 Busy Everywhere 混淆，会让代理错误地停止全部分叉。 |
| **487** | 487 Request Terminated，原请求被 CANCEL 取消。 | 它是被取消的 INVITE 事务的最终响应，与 CANCEL 自己的 200 OK 是两条线。 | UAS 收到 CANCEL 后对 INVITE 回 487；UAC 对 487 发 ACK。 | 把 487 当成「网络错误」重试 INVITE，会重新发起一通新呼叫。 |
| **488** | 488 Not Acceptable Here，媒体/会话描述不兼容。 | 把「能接通但媒体谈不拢」与其它 4xx 区分开。 | 常与 offer/answer、编解码、内容处置相关； 细化了不支持体的处理。 | 把 488 一律当成「被叫拒绝」会漏查编解码与体类型配置。 |
| **491** | 491 Request Pending，同一对话中已有待处理的 INVITE 类请求。 | 用于 glare（双方同时发起 re-INVITE / 目标刷新）消解。 | 收到 491 的一方按随机退避重试； 给出更细的 UAS/UAC 规则。 | 无退避地立即重试会形成 491 乒乓。 |
| **503** | 503 Service Unavailable，服务器暂时无法服务。 | 可带 Retry-After 指示重试时机，是过载与维护期的标准信号。 | UAC 应退避重试或切换备用节点； 在 flow 失败场景也用到 503 语义。 | 忽略 Retry-After 立刻高频重试，会把过载放大成雪崩。 |
| **6xx** | 6xx 全局失败类响应（600/603/604/606）。 | 表示对「该请求的所有分支」都成立的结论，代理应停止继续分叉。 | 代理收到 6xx 立即向上游传递并取消其它待响应分支。 | 把 6xx 当普通 4xx 继续串行尝试其它目标，会浪费资源且违背语义。 |
| **Content-Length** | Content-Length 头字段，给出消息体的字节数。 | 流式传输（TCP/TLS/SCTP）下是分帧的唯一依据。 | 按字节计数；值为 0 或缺失按规范处理；与实际体不符应报错。 | 多字节内容按字符计数、或读完连接就丢，都会造成下一条消息被并进体里。 |
| **Content-Type** | Content-Type 头字段，指示消息体的媒体类型。 | 决定 UAS 如何解析体；不支持时按 415 等规则处理。 | 与 Content-Disposition、Content-Encoding 配合；multipart 由后出规范细化。 | 体里写 SDP 却漏标 application/sdp，对端会按未知体处理。 |
| **Content-Disposition** | Content-Disposition 头字段，说明体的处置语义与 handling 参数。 | 告诉接收方「这个体是会话描述、渲染内容，还是可忽略的附加信息」。 | 细化 handling=optional/required 的处理与不支持体的报告。 | 把 required 体当 optional 忽略，会静默丢失关键业务数据。 |
| **Content-Encoding** | Content-Encoding 头字段，说明体上的内容编码（如压缩）。 | 与 Content-Transfer-Encoding 不同：一个是内容编码，一个是传输编码。 | 解码顺序与体类型判断要分清；错误顺序会得到乱码体。 | 把两者混为一谈，是二进制体与压缩体解析失败的常见原因。 |
| **MIME** | MIME 体系，SIP 消息体借用的类型/编码框架。 | 让 SIP 能承载 SDP、XML、二进制、多部分内容，而不改协议语法。 | SIP 头字段与 MIME 头是两套命名空间；UA 的 MIME 支持由规定。 | 把 SIP 头字段规则套进 MIME 体内部，会写出无法互通的解析器。 |
| **multipart** | multipart 体类型，把多个体部分打包在一条消息里。 | 用于同时携带会话描述、附加数据、备选表示等。 | 规定 UA 必须支持 multipart，并细化 mixed/alternative/related 与 handling。 | 边界字符串、嵌套层级与 Content-Length 任一处算错，都会导致后续消息解析错位。 |
| **SDP** | 会话描述协议，通常在 SIP 消息体里描述媒体流。 | SIP 用它协商编解码、地址与端口；媒体本身不由 SIP 传输。 | offer/answer 放在 INVITE/2xx 等消息体；本书资料未收录 SDP 完整规范，本书不作规范性展开。 | 把「信令 200 OK」当成「媒体一定通」，忽略 SDP 地址/NAT/编解码是最常见的诊断盲区。 |
| **offer** | offer，会话发起方提出的媒体能力集合。 | 与 answer 构成协商，决定最终使用的媒体参数。 | 初始 INVITE 通常携带 offer；re-INVITE/UPDATE 可携带新 offer。 | 本书资料未提供 offer/answer 完整规范，超出本书资料范围的具体规则不应臆造。 |
| **answer** | answer，响应方对 offer 的接受与选择结果。 | 只有双方都确认，媒体参数才算达成一致。 | 通常放在 2xx（或按扩展放在可靠 1xx）中。 | 把 183 中的描述当最终 answer，会与 200 OK 的媒体参数不一致。 |
| **Timer A** | INVITE 客户端事务的请求重传定时器，UDP 下从 T1 起指数退避，上限 T2。 | 在不可靠传输上给请求「再发一次」的机会，同时避免洪泛。 | T1 通常 500ms，T2 通常 4s；仅在 Calling 状态生效。 | 把它设成固定短间隔重试，会在高丢包链路上制造重传风暴。 |
| **Timer B** | INVITE 客户端事务的总超时，取值 64*T1（约 32 秒）。 | 给「下游彻底不响应」一个明确的终点，避免事务永远挂着。 | 超时后向 TU 报告超时（等价于 408 语义），并结束事务。 | 把它设得过长会让用户长时间听不到失败提示；过短会误杀慢速网络。 |
| **Timer C** | 代理侧 INVITE 事务的「继续等待」定时器，必须大于 3 分钟。 | 防止代理在分叉/串行呼叫中因为客户端事务超时而过早放弃。 | 代理在 Proceeding 期间周期性重置；超时后可发 CANCEL 清理分支。 | 漏实现 Timer C 会让长时间振铃/串行前转被代理提前掐断。 |
| **Timer D** | INVITE 客户端事务在 Completed 后的状态保留时间，UDP 下至少 32 秒。 | 用于吸收重传的最终响应并正确回 ACK。 | 过早释放会导致重复最终响应被当成新事务。 | TCP 下可显著缩短，但不能在 UDP 环境下照搬。 |
| **Timer E** | 非 INVITE 客户端事务的请求重传定时器。 | 与 Timer A 对应，但服务于没有 ACK 的事务。 | 从 T1 起指数退避至 T2； 对相关行为有调整。 | 与 Timer K、Timer F 一起看，单独调一个会破坏整体超时语义。 |
| **Timer F** | 非 INVITE 客户端事务总超时，64*T1。 | 给无响应网元一个明确终点。 | 超时后上报 TU 并结束事务； 改善了该场景的健壮性。 | 把 Timer F 与 INVITE 的 Timer B 混用会导致两类事务超时不一致。 |
| **Timer G** | INVITE 服务端事务最终响应重传定时器（非 2xx）。 | 确保最终响应在 UDP 上最终被收到并触发 ACK。 | 从 T1 起指数退避至 T2，直到收到 ACK 或 Timer H。 | 只重传一次就停，会让上游在丢包后永远等不到最终响应。 |
| **Timer H** | INVITE 服务端事务等待 ACK 的总超时，64*T1。 | 超过后放弃重传并上报失败。 | 2xx 的 ACK 由 TU 生成， 修正了此阶段的事务行为。 | 运行日志中「200 OK 一直重发」通常就是 ACK 没被正确构造或没匹配上事务。 |
| **Timer I** | INVITE 服务端事务在 Confirmed 后的状态保留时间。 | 吸收迟到的 ACK 重传。 | UDP 下取 T4，TCP 下可为 0。 | 过早释放会让重复 ACK 被当成异常请求。 |
| **Timer J** | 非 INVITE 服务端事务在 Completed 后的状态保留时间。 | 吸收重传的请求并复用已缓存的最终响应。 | UDP 下 64*T1，TCP 下可为 0。 | 状态释放太早，重传请求会被重复执行业务逻辑。 |
| **Timer K** | 非 INVITE 客户端事务收到最终响应后的状态保留时间。 | 吸收迟到的响应重传。 | UDP 下 T4，TCP 下可为 0；与 Timer J 成对理解。 | TCP 与 UDP 用同一套取值会造成不必要的状态驻留或过早释放。 |
| **T1** | SIP 事务的基本时间单位，通常 500ms，用作 RTT 估计。 | 所有定时器（A/B/E/F/G/H 等）都由它派生，保证不同实现节奏一致。 | 可调但不应随意改；改变后要同步评估所有派生定时器。 | 只把 T1 调小而不同步 Timer B/F，会让事务在慢网络上误超时。 |
| **T2** | 重传间隔上限，通常 4 秒。 | 防止指数退避无限增长，控制最坏情况下的重传频率。 | Timer A/E/G 的退避上限都取 T2。 | 把 T2 设得过小会让高延迟链路持续重传；过大则故障发现太慢。 |
| **UDP** | 无连接传输，SIP 默认支持的承载之一。 | 延迟低、无连接开销，但丢包与消息大小限制要求事务层做重传。 | 消息过大时避免分片；事务重传、received/rport 都要实现完整。 | 在 UDP 上省略 branch 重传一致性或忽略 received，响应会随机丢失。 |
| **TCP** | 面向流的传输，SIP 可在其上承载多条消息。 | 避免 UDP 分片与丢包重传，但引入分帧与连接管理问题。 | 必须按 Content-Length 切分；一条连接可复用多个事务。 | 用「读到连接关闭」判断消息结束，是 TCP SIP 最典型的解析缺陷。 |
| **TLS** | TLS 为 SIP 提供逐跳机密性与服务器/域认证。 | 它是 sips: 与 transport=tls 的基础，但只保护链路，不保护端到端消息体。 | 证书校验；版本基线（不得使用 TLS 1.0/1.1）。 | 把 TLS 当成「端到端加密」，会误判经过代理时头字段与体的暴露范围。 |
| **SCTP** | SCTP，消息边界保留的传输协议，SIP 可承载其上。 | 多流与消息边界特性适合信令，但实现与部署复杂度更高。 | 仍按 SIP 分帧规则处理，不依赖传输层边界替代 Content-Length。 | 假设「一次读就是一条消息」在长连接场景依然会出错。 |
| **SIPS** | sips: URI 方案，表达请求路径上每一跳都应使用 TLS。 | 它给出的是逐跳安全意图，而不是「从主叫到被叫全程端到端加密」的保证。 | 澄清了语义、注册/对话内传播与逐跳检测； 约束 TLS 版本。 | 把 sips: 写成 sip: 却以为仍然全程加密，是部署中最常见的误解。 |
| **transport=tls** | URI 参数，指示该跳使用 TLS 承载。 | 与 sips: 不同：它只影响下一跳传输选择，语义范围更窄。 | 专门澄清了它与 sips: 的关系与使用边界。 | 把 transport=tls 当成 sips: 的等价写法，会导致注册与对话内 URI 传播不一致。 |
| **Digest** | HTTP Digest 挑战—响应认证框架，早期基础规则沿用。 | 在不明文传口令的前提下证明「知道凭据」，并支持 qop/nonce 防重放。 | 401/407 两套头字段； 增加 SHA-256 / SHA-512/256 取代 MD5； 增加多挑战规则。 | 把 Digest 当成授权：认证成功不等于允许拨打任意号码。 |
| **WWW-Authenticate** | 401 响应中的挑战头字段，由 UAS/registrar 发出。 | 给出 realm、nonce、algorithm、qop 等参数，指导 UAC 计算凭据。 | 可出现多个挑战； 规定了多挑战下的 UAC 选择行为。 | 只解析第一个挑战会错过更强的算法或 Bearer 方案。 |
| **Authorization** | UAC 对 401 挑战的应答头字段。 | 携带 username、realm、nonce、uri、response、qop 等计算结果。 | 重发请求时 CSeq 递增，Call-ID 与 From tag 保持不变。 | 把 Authorization 用在 407 场景，代理不会认可。 |
| **Proxy-Authenticate** | 407 响应中的代理挑战头字段。 | 与 WWW-Authenticate 平行，但凭据作用于逐跳代理。 | UAC 用 Proxy-Authorization 应答；可与 401 挑战同时出现。 | 代理误发 401 会让 UAC 用错头字段，形成无限挑战循环。 |
| **Proxy-Authorization** | UAC 对 407 挑战的应答头字段。 | 让代理在不接触端到端业务的情况下完成逐跳认证。 | 按 realm 与 nonce 分别维护；分叉时每个分支可能各自挑战。 | 复用其它分支的凭据会因 uri/nonce 不匹配被拒。 |
| **realm** | Digest 挑战中的保护域字符串，界定凭据适用范围。 | UAC 按 realm 选择口令/令牌，避免把凭据发给错误域。 | 通常与域名一致，但规范不作要求必须等于域名。 | 只按域名缓存凭据而不看 realm，会在多域组网里选错口令。 |
| **nonce** | 服务器生成的一次性/限时挑战值，参与 response 计算。 | 防止重放：结合 nc、cnonce、qop 可约束凭据的重复使用。 | 服务端要管理有效期与重放检测；客户端按挑战原样带回。 | 长期复用同一个 nonce 会削弱防重放能力。 |
| **qop** | quality of protection，Digest 中指示保护级别（如 auth、auth-int）。 | 决定是否对消息体做完整性保护，并启用 nc/cnonce。 | 算法更新不改变 qop 的基本角色。 | 忽略 qop 却带 nc/cnonce，计算出的 response 会校验失败。 |
| **S/MIME** | 基于 CMS 的签名/加密机制，用于保护 SIP 消息体。 | 提供逐跳 TLS 之外的端到端认证、完整性与机密性。 | 更新加密套件为 AES； 细化 MESSAGE/MSRP 场景。 | 认为 S/MIME 能保护所有 SIP 头字段是错的，代理必须读写路由相关头字段。 |
| **CMS** | Cryptographic Message Syntax，S/MIME 底层的数据封装格式。 | 把签名、加密、证书信息结构化地装进消息体。 | 体类型与处置由 Content-Type / Content-Disposition 指示。 | 把 CMS 结构与 SIP 头字段混在一层解析，会得到无法验证的签名。 |
| **AES** | 高级加密标准，SIP 的 S/MIME 实现须支持的对称算法。 | 替换过时的算法选择，保证端到端机密性不因算法强度而失效。 | 与 CMS 封装、证书管理配套；实现需同时处理解密失败路径。 | 算法升级了却仍接受旧弱算法降级协商，等于没有升级。 |
| **Require** | Require 头字段，列出本端要求对端必须支持的 option tag。 | 把「能力声明」升级为「能力强制」，失败时对方必须明确拒绝。 | 对方不支持时回 420 Bad Extension + Unsupported；检查在业务处理之前。 | 把 Require 当 Supported 用，或静默忽略，会破坏扩展语义。 |
| **Supported** | Supported 头字段，声明本端支持的扩展 option tag。 | 让对端知道可以安全使用哪些扩展，但不强制。 | 未知标签应能安全忽略；出现 Require 时才需要强制检查。 | 把 Supported 里的未知标签当成致命错误，会降低互通性。 |
| **Proxy-Require** | Proxy-Require 头字段，对代理提出的扩展强制要求。 | 与 Require 区分：终端不必承担代理才需要的能力。 | 代理不支持时回 420，并在 Unsupported 中列出。 | UAS 误去检查 Proxy-Require，会把代理能力问题误报成终端错误。 |
| **option-tag** | option tag，IANA 登记的扩展能力名称。 | 为 Require/Supported/Allow-Events 等提供统一命名空间，避免私有取值撞车。 | 未登记私值无法保证互通；解析器对未知值要保守。 | 自造标签并放进 Require，会让严格实现直接回 420。 |
| **Allow** | Allow 头字段，列出本端支持的方法。 | 501/405 等响应里用它告知对端「我能做什么」。 | UAS 方法检查时参考；OPTIONS 的 200 OK 也常携带。 | Allow 与实际实现不一致，会让对端发起注定失败的方法。 |
| **Allow-Events** | Allow-Events 头字段，声明本端支持的事件包。 | 订阅前的能力发现，避免盲目订阅后再被拒绝。 | OPTIONS 的 200 OK 与 489 响应中常出现。 | 支持事件却不声明，对端会认为不支持。 |
| **Expires** | Expires 头字段，给出有效期（秒），常见于 REGISTER、SUBSCRIBE、Contact 参数。 | 把「状态保留多久」显式化，避免位置服务与订阅状态永不过期。 | 注册器可缩短但不应随意延长；423 + Min-Expires 给出下限。 | Contact 的 expires 参数与 Expires 头字段同时出现时，优先级要按规范处理。 |
| **Min-Expires** | Min-Expires 头字段，注册器在 423 响应中告知允许的最短有效期。 | 抑制过于频繁的注册刷新，保护位置服务。 | UAC 收到 423 后应提高 Expires 再重试。 | 忽略它会陷入 423 重试风暴。 |
| **ABNF** | Augmented Backus-Naur Form，SIP 语法的形式化描述。 | 它是解析器的验收标准；散文描述与语法冲突时以语法（及后续修正）为准。 | 修正 IPv6 字面量产生式； 补充 name-addr 通用约束。 | 只按示例报文写正则而不按 ABNF 实现，遇到转义/引号/紧凑形式就会漏。 |
| **name-addr** | 带尖括号与可选显示名的地址形式，如 「Alice」 <sip:a@example.com>。 | 当地址中含逗号、分号、问号等易混淆字符时，必须用 name-addr 而非裸 addr-spec。 | 把这条约束从逐头字段散文提升为适用于所有相关头字段的通用规则。 | 在扩展头字段里忘记套用该约束，会产生解析歧义与跨厂商互通问题。 |
| **addr-spec** | 不带尖括号的裸 URI 地址形式。 | 与 name-addr 二选一，语法更紧凑但表达能力有限。 | 含特殊字符或显示名时必须改用 name-addr。 | 把带 URI 参数的裸地址直接塞进允许多值的头字段，会被逗号分隔逻辑切错。 |
| **compact form** | 头字段的紧凑形式（v/f/t/i/m 等）。 | 减小消息体积，在 UDP 分片与低带宽链路有实际价值。 | 解析器必须同时接受完整与紧凑形式，并在内部归一化。 | 只输出紧凑形式却不支持输入紧凑形式，是典型互通缺陷。 |
| **T1/T2** | 事务定时器的两个基准参数：T1 约 500ms（RTT 估计），T2 约 4s（重传上限）。 | 所有 A/B/E/F/G/H 等定时器都由它们派生，保证不同实现的行为节奏一致。 | 调整时要成组评估，不能只改一个。 | 单点调参会让事务在慢网络误超时或在故障时长期挂起。 |
| **glare** | glare 指双方同时发起会改变会话状态的请求（典型是对话内 INVITE）。 | 若不加控制，双方的会话状态会互相覆盖。 | 用 491 Request Pending 与随机退避消解； 细化 UAS/UAC 行为。 | 收到 491 立即无退避重试，会形成 491 乒乓。 |
| **target refresh** | 目标刷新：会改变对话远端目标（Contact）或路由集的请求，如对话内 INVITE/UPDATE。 | 支持呼叫中切换终端、切换接入网络等业务。 | 变化在 2xx/ACK 中生效；失败回滚由规定。 | 请求失败却已把远端目标改掉，后续 BYE 会发到不存在的地址。 |
| **491 Request Pending** | 491 响应，表示同一对话已有待处理的 INVITE 类请求。 | 是 glare 消解的标准信号。 | 收到方随机退避后重试；UAS 不应在状态已变更后随意回错。 | 把它当成普通 4xx 放弃，会让 re-INVITE 永远不生效。 |
| **Event** | Event 头字段，标识订阅/通知的事件包，可带 id 参数。 | 让同一对话内可以并行存在多个不同事件或同一事件的不同实例。 | SUBSCRIBE 与对应 NOTIFY 的 Event 必须匹配；未知事件包按 489 等处理。 | Event 值相同但 id 不同却当成同一订阅，会覆盖状态。 |
| **Subscription-State** | Subscription-State 头字段，NOTIFY 中报告订阅当前状态：active / pending / terminated，并可带 expires、reason。 | 它是订阅状态机的核心反馈，决定订阅者是否继续刷新、为何终止。 | reason 取值按的注册表理解（如 timeout、deactivated、probation、rejected 等）。 | 忽略 terminated 的 reason，会让客户端在 timeout 后继续无限刷新。 |
| **subscription** | 订阅：订阅者与通知者之间关于某事件包的一段状态关系。 | 它借用 SIP 对话作为上下文，但生命周期由 Expires 与 Subscription-State 控制。 | 创建→刷新→终止；分叉时可能出现多个通知者。 | 把订阅与对话、会话三者混为一谈，是事件类业务最常见的设计错误。 |
| **subscriber** | 订阅者，发出 SUBSCRIBE、接收 NOTIFY 的实体。 | 负责维护订阅状态、刷新定时器、处理分叉带来的多个 NOTIFY。 | 收到 481 时通常应重新订阅；收到 489 说明事件包不被支持。 | 只在 200 OK 时才准备接收 NOTIFY，会丢失订阅确认前到达的第一条通知。 |
| **notifier** | 通知者，接收 SUBSCRIBE、发出 NOTIFY 的实体。 | 负责鉴权、授权、生成状态信息，并在状态变化时主动推送。 | SUBSCRIBE 的 200 OK 与第一条 NOTIFY 的顺序有明确规则；终止时要发 terminated 通知。 | 把 NOTIFY 攒到 200 OK 之后才发，会破坏现行规则规定的确认流程。 |
| **event package** | 事件包，定义某类事件的状态语义、体格式与订阅行为的规范单元。 | 让 SUBSCRIBE/NOTIFY 框架保持通用，具体业务由事件包补充。 | 包名通过 Event 头字段携带，并在 IANA 登记。 | 框架实现正确但事件包语义不实现，仍然无法提供业务。 |
| **489** | 489 Bad Event，请求的事件包不被支持。 | 把「事件类型不支持」与「语法错误」「未授权」区分开。 | 配合 Allow-Events 告知支持的事件包。 | 缺少 Allow-Events 时，订阅者无法自动降级或提示用户。 |
| **202** | 202 Accepted 在现行事件通知框架中已弃用；收到必须按 200 处理，不得对 SUBSCRIBE 或 NOTIFY 生成。 | 早期框架用它区分「已接受」与「已确认」，现行框架认为二者没有差别。 | 实现须把收到的 202 当 200，且自身不得生成 202；订阅确认后通知者立即发 NOTIFY。 | 继续按 202 的旧语义开发，会与现行设备不互通。 |
| **forking of SUBSCRIBE** | SUBSCRIBE 被分叉到多个通知者的情形。 | 可能收到多个 NOTIFY，订阅者要能归并或按策略处理。 | 明确了分叉与多条通知的处理；与 INVITE 分叉的 2xx 聚合不同。 | 只处理第一个 NOTIFY，会丢失其它通知者的状态。 |
| **事件通知现行框架** | 现行 SIP 事件通知规范，整体取代早期框架并细化基础规则。 | 它重写了订阅状态机、头字段语义、鉴权与分叉处理，是事件类业务的唯一现行依据。 | 新实现以现行规则为准；现行规则仅作历史兼容注记。 | 继续按现行规则中的 Subscription-State / reason 语义开发，会与现行设备不互通。 |
| **事件通知早期框架** | 已被现行框架废弃的事件通知早期版本规范。 | 阅读价值在于理解老设备行为与差异。 | 新项目不应以它为实现依据。 | 把它的订阅状态机当现行规则，会在 481/489/NOTIFY 顺序上出问题。 |
| **Outbound** | 由 UA 发起并维持到代理或注册器的连接，供后续请求复用。 | 解决 NAT/防火墙下服务器无法主动回连 UA 的现实问题。 | 依赖 instance-id、reg-id、ob 参数、Path 与 flow 保活。 | 只做「UA 主动注册」而不维护 flow，请求仍然送不到 NAT 后的 UA。 |
| **flow** | flow，UA 与代理之间一条由 UA 发起的传输连接（TCP/TLS/UDP 关联）。 | 把「请求送达 UA」绑定到具体 flow，而不是绑定到一个 IP:端口。 | 注册器通过 Path/Contact 参数记住 flow；失败时触发恢复与重新注册。 | NAT 映射超时后沿用已失效的 flow，会出现「注册在线但来电不通」。 |
| **+sip.instance** | SIP UA 实例 ID，通常表现为 Contact 头字段的 +sip.instance 参数（URN 形式）。 | 让注册器区分「同一个 AOR 下的不同设备实例」，与 reg-id 一起支持多连接。 | 值应稳定且全局唯一；同一实例的多条 flow 用不同 reg-id 区分。 | 每次启动都换实例 ID，会让旧绑定与 flow 关系错乱。 |
| **reg-id** | 注册标识参数，区分同一 UA 实例建立的多个注册与流。 | 支持多连接并存与故障切换，避免「新注册把旧 flow 全删掉」。 | 与 +sip.instance、ob 参数配合；注册器按实例+reg-id 管理绑定。 | 所有连接共用一个 reg-id，会让多 flow 退化为互相覆盖。 |
| **ob** | 标记该绑定或路由需要走客户端发起的连接。 | 让边缘代理知道「必须沿 UA 发起的连接送达」，而不是按普通地址回连。 | 出现在 Contact/Path/Route 相关参数中；与 flow 状态一起维护。 | 漏掉 ob 会让代理尝试回连 NAT 后地址，请求静默丢失。 |
| **Path** | 注册时记录 REGISTER 经过的中间代理，供后续请求沿原路返回。 | 它让注册器知道「到这个 UA 要经过哪些边缘代理」。 | 与 Record-Route 类似但作用于注册路径；Outbound 依赖它携带 flow 信息。 | 把 Path 与 Record-Route 混用，会让注册路径与对话路径互相污染。 |
| **CRLF keep-alive** | 在连接上发送 CRLF 保活消息以维持流与地址映射。 | 维持 NAT/防火墙映射，让 flow 不被中间设备老化掉。 | 接收方需识别并回送相应 CRLF；间隔要小于映射超时。 | 把它当成普通 SIP 消息解析，会报语法错误或误计入事务。 |
| **STUN keep-alive** | 用 STUN 绑定请求与响应维持流与地址映射。 | 适合需要同时做NAT 映射检测与保活的场景。 | 与 CRLF 保活二选一或按部署选择；需处理流失败检测。 | 把 STUN 报文混进 SIP 解析器，会造成分帧错位。 |
| **439** | 首跳不支持所需接入能力时的响应。 | 让 UA 明确知道「注册失败是因为路径不支持 Outbound」，而不是凭据错误。 | UA 可据此切换注册路径或回退策略。 | 把 439 当 4xx 通用失败反复重试，问题不会消失。 |
| **Retry-After** | Retry-After 头字段，指示多久之后可以重试（503、部分 404/423/439 等场景）。 | 把「暂时不行」与「永远不行」区分开，保护过载节点。 | UAC 应退避并尊重该值； 在 flow 失败恢复中也用到相关语义。 | 忽略它立刻高频重试，会把局部过载放大成雪崩。 |
| **GRUU** | Globally Routable User Agent URI，可全局路由到某个具体 UA 实例的 URI。 | 让「找某个设备实例」不必依赖会变化的 Contact 地址。 | 在 SIPS 与对话传播规则中讨论 GRUU 的处理。 | 把 GRUU 当普通 AOR 忽略其安全属性，可能绕过逐跳 TLS 约束。 |
| **sips** | sips: URI 方案，表达请求路径上每一跳使用 TLS。 | 代理不得使用最后一跳例外，任何情况下不得降格或升格方案；它不等同端到端加密，也不等同身份可信。 | 注册、对话内 URI、派生对话与 GRUU 的传播规则按现行规则处理。 | 把它理解成端到端加密，是 SIP 安全部署里最顽固的误解。 |
| **跳-by-跳 security** | 逐跳安全：每一段链路各自用 TLS 保护，中间节点仍能看到明文 SIP 头字段。 | 这是 SIP 代理模型的必然结果，与端到端 S/MIME 是叠加关系。 | 给出逐跳安全检测方法； 解决「连的是不是目标域」。 | 认为「全链路 sips:」就能防中间代理窃听头字段，属于错误的安全假设。 |
| **domain certificate** | X.509 证书中承载 SIP 域身份，用于 TLS 连接上的域认证。 | TLS 只证明「持有私钥」，域证书回答「这张证书能不能代表这个 SIP 域」。 | SIP 域身份编码在 subjectAltName 中；实体需按规则查找与比较。 | 只校验证书链不校验域身份，会连到一个证书有效但域名不对的对端。 |
| **subjectAltName** | X.509 证书的主体替代名扩展，用于承载 SIP 域身份。 | 把「域名」从通用 DNS 名称扩展为可表达 SIP AOR/域的形式。 | 比较时要按现行规则中的 SIP 身份比较规则，而非简单字符串相等。 | 把 CN 当唯一身份来源，在新证书上会校验失败。 |
| **PKIX** | 基于 X.509 的公钥基础设施，是域证书校验的基础。 | 提供证书链、有效期、撤销状态等通用信任框架。 | SIP 域身份校验是在 PKIX 校验之上的额外步骤。 | PKIX 校验通过 ≠ SIP 域身份匹配，两件事都要做。 |
| **IPv6** | IP 第 6 版地址；SIP URI 中 IPv6 字面量需放在方括号内。 | 早期基础规则的IPv6 字面量 ABNF 在 IPv4 映射地址上多了一个冒号， 做了修正。 | 生成与比较前都要按修正语法与规范化文本表示处理。 | 按错误 ABNF 生成的地址文本会直接被对端判为非法 URI。 |
| **IPv4-mapped** | IPv4 映射的 IPv6 地址文本形式，其形式化语法已修正多余冒号。 | 这类地址看起来像 IPv6，却含 IPv4 点分十进制尾部，最易触发语法边界错误。 | 生成时按修正后的产生式；比较时先规范化。 | 多写一个冒号会导致注册绑定、证书身份、对话匹配全部失败。 |
| **URI comparison** | URI 比较规则：scheme、userinfo、host、port、参数逐项比对。 | 它是绑定匹配、对话匹配、证书身份比较等逻辑的公共基础。 | 要求含 IP 文本表示时先规范化再比较；缺省端口与显式端口的等价关系要处理。 | 把 URI 当普通字符串比较，会把同一地址的多种写法判成不同用户。 |
| **canonical** | 规范化文本表示：把 IPv6 地址等文本统一成唯一标准形式。 | 消除「同一个地址多种写法」带来的比较歧义。 | 给出生成规范化 IPv6 文本表示的要求。 | 不规范化就做缓存键，会产生「偶发找不到绑定」的疑难问题。 |
| **Max-Breadth** | 限制分叉扇出宽度的头字段与机制。 | 把「少量请求被分叉放大成海量代理间流量」的攻击面收窄。 | 代理按值递减与限制并发分支；与环路检测、Max-Forwards 配合。 | 只做 Max-Forwards 减一而不限制扇出，仍可能被放大攻击。 |
| **loop detection** | 环路检测：基于 Via 历史与 branch 判断请求是否在代理间无变化地循环。 | 强化其强制程度并修正早期基础规则的算法，是防放大攻击的协议层补丁。 | 要能区分环路与螺旋；分叉场景下每个分支独立判断。 | 把合法螺旋判成环路会误回 482，破坏前转类业务。 |
| **amplification** | 放大攻击：少量合法请求经分叉与环路被复制成大量代理间流量。 | 指出的漏洞本质是「分支数 × 环路深度」的组合爆炸。 | 防护组合：环路检测 + Max-Breadth + 合理的分叉策略 + 速率限制。 | 只在出口做限速而代理内部仍无限分叉，无法真正缓解。 |
| **INVITE 2xx 事务处理修正** | 修正 INVITE 2xx 响应事务处理的规范，更新早期基础规则状态机。 | 严格按早期基础规则实现会把 2xx 之后的 INVITE 重传误认成新请求，现行规则修正了它。 | 服务端事务在 2xx 后保留状态吸收重传；客户端事务正确匹配 2xx；无法匹配的响应按新规则处理。 | 讲事务状态机时不叠加现行规则，就会把已废止的行为当成现行规则。 |
| **非 INVITE 事务行为修正** | 修正非 INVITE 事务已知问题的规范，更新早期基础规则事务与临时响应行为。 | 目标是减少「只是慢、不是不响应」造成的无用重传风暴，并改善无响应网元场景。 | 两项动作：及时发 1xx 抑制重传；事务结束后丢弃迟到响应。 | 运行日志中出现大量重复非 INVITE 请求时，应先检查是否缺了现行规则中的行为。 |
| **re-INVITE 与目标刷新** | 补充 re-INVITE 与目标刷新请求处理，更新早期基础规则等。 | 解决 UAS 已改会话状态却回错误响应、glare、target refresh 回滚等实现分歧。 | 明确 UAS 何时必须回成功/错误，以及 UAC 在失败后的状态处理。 | 把 re-INVITE 失败当成「对话可整体回滚」，会让 BYE 发到错误目标。 |
| **连接身份** | Connected Identity，解决请求被重定向后身份不一致的问题。 | 让最终接听方通过反向请求把身份回传给主叫，并由认证服务签名。 | 重点在对话内请求与身份变更时机；不改媒体协商主流程。 | 只用 From 头字段判断「实际和谁通话」，在重定向场景不可靠。 |
| **Identity** | 用于携带可验证身份断言的机制。 | 把「主叫宣称的身份」升级为「可被认证服务签名的身份」。 | 与认证服务、证书校验配合；对话内身份变化需重新确认。 | 把签名身份当成授权结果，仍需要服务器侧策略判断是否允许该呼叫。 |
| **UPDATE (target refresh)** | UPDATE 作为目标刷新请求时，可改变对话远端目标。 | 它比 re-INVITE 更轻量，但同样涉及 Contact 与路由集的生效时机。 | 变化在 2xx/ACK 中生效；失败时按现行规则回滚。 | 收到 2xx 前就改本地远端目标，会让后续请求发到新地址却尚未被确认。 |
| **name-addr 通用约束** | 澄清 name-addr / addr-spec 二选一语法的通用约束，更新早期基础规则与多个扩展头字段文档。 | 把散落在各头字段里的重复散文约束提升为统一规则，并补齐遗漏的头字段与扩展头字段。 | 凡语法中存在 name-addr / addr-spec 选择的头字段，含特殊字符时必须用 name-addr。 | 解析器只按早期基础规则规范逐头字段硬编码，遇到扩展头字段就会解析歧义。 |
| **消息体处理** | SIP 消息体处理规范，更新早期基础规则、3204、3459 相关行为。 | 统一二进制体编码、multipart 支持、处置类型与不支持体的报告规则。 | UA 必须支持 multipart；二进制体无需 base64 编码；handling 参数决定可否忽略。 | 把 multipart 当「可选高级特性」跳过，会在携带多体的设备上直接失败。 |
| **multipart/alternative** | multipart 子类型，提供同一内容的多种可选表示。 | 让接收方按能力挑选能处理的那一份体。 | 规定了生成与处理行为，以及 handling 参数的配合。 | 把所有部分都当成必须处理的独立体，会因不支持其中一份而误回错误。 |
| **multipart/related** | multipart 子类型，表达各部分之间的关联关系。 | 适合「主体引用了另一个部分」的复合内容。 | 按的规则生成与解析，注意边界与引用标识。 | 忽略关联关系、只取第一个部分，会丢失被引用数据。 |
| **Content-Transfer-Encoding** | MIME 传输编码头；二进制 SIP 消息体须先编码（常用 base64）。 | 让二进制数据能安全穿过基于文本的 SIP 消息与中间设备。 | 编码作用在体内部，与 SIP 的 Content-Length 是不同层次。 | 把传输编码与 Content-Encoding（内容编码）混淆，解码顺序会错。 |
| **handling** | Content-Disposition 的参数，取值 optional 或 required，决定分部可否忽略。 | 告诉接收方「看不懂这个体时能不能安全忽略」。 | required 且不支持时应按规范报告；optional 可跳过该部分继续处理其它部分。 | 把 required 当 optional 忽略，会静默丢失关键业务数据。 |
| **415** | 415 Unsupported Media Type，消息体类型不被支持。 | 把「体看不懂」与「请求语法错」「业务拒绝」区分开。 | 与 Accept / Content-Type / 的不支持体报告规则配合。 | 一律回 488 或 400，会让对端无法判断是编解码问题还是体类型问题。 |
| **S/MIME 加密套件** | 把 SIP 的 S/MIME 加密套件要求更新为 AES。 | 算法强度是端到端保护是否有效的前提，过时的算法等于没保护。 | 改的是密码套件要求，不改 SIP 消息语法与事务行为。 | 只升级证书管理却仍接受旧算法降级，保护仍然失效。 |
| **即时消息保护** | 基于 SIP 的消息业务（MESSAGE / MSRP）与 S/MIME 的指导规范。 | 给逐跳 TLS 之外补上端到端认证、完整性与机密性。 | 分别处理签名、加密、先签后加密、证书校验、传输编码、分块与失败场景。 | 把 S/MIME 说成能保护所有 SIP 头字段，是错误的安全边界。 |
| **MSRP** | 消息会话中继协议，用于消息会话内容传输。 | 与 MESSAGE 的「一次性短消息」不同，MSRP 面向会话式、可分块、可流式的数据。 | 规定了分块、流式数据、能力指示、URI 与失败处理。 | 把 MESSAGE 的尺寸限制与失败语义直接套到 MSRP，会误判大消息场景。 |
| **chunking** | 把大消息体拆成多个可独立传输与处理的片段。 | 绕开单条 SIP 消息的尺寸限制，同时保持端到端保护可验证。 | 签名/加密与分块顺序要按规定处理；失败时要有明确恢复行为。 | 先分块再签名却按整体验签，会导致完整性校验失败。 |
| **摘要认证算法** | 更新 SIP Digest 认证：加入 SHA-256 / SHA-512/256，取代 MD5，并修改 ABNF。 | 挑战—响应流程不变，变的是哈希算法、协商、表示与分叉处理。 | UAS/UAC 要支持算法协商与多算法挑战；老设备兼容需明确策略。 | 只把字符串 algorithm=MD5 改成 SHA-256 而不同步 ABNF 与 UAC 计算，会全线认证失败。 |
| **SHA-256** | 用于替代早期摘要算法的强哈希算法之一。 | 提升 Digest response 的抗碰撞能力，降低凭据被离线分析的风险。 | 通过 algorithm 参数协商；客户端按指定算法计算 HA1/HA2。 | 服务端宣告 SHA-256 却仍按 MD5 校验，会产生「凭据怎么算都错」。 |
| **SHA-512/256** | 摘要认证支持的另一种强哈希算法。 | 给不同实现与合规要求提供选择。 | 与 SHA-256 一样通过 algorithm 参数协商，表示方式按现行规则规定。 | 算法名大小写/别名不统一会让协商失败。 |
| **MD5** | 早期 Digest 的默认算法，现行规则不再推荐使用。 | 保留兼容意义，但强度已不足以作为新部署的默认。 | 新实现应优先协商更强算法，同时明确是否接受 MD5 降级。 | 为了兼容而永远允许 MD5 降级，等于放弃算法升级的收益。 |
| **Bearer 认证方案** | 定义 SIP 的 Bearer 认证方案，把用户认证与注册授权委托给 OAuth 2.0 / OIDC 第三方，并更新早期基础规则。 | 让 SIP 网络不再必须自己保存与验证用户口令。 | 规定 token 获取与保护、REGISTER/非 REGISTER 请求、UAS/registrar/proxy 行为、401/407 多挑战选择。 | Bearer 是「持有即有效」，运行日志中明文留存 token 等于泄露凭据。 |
| **Bearer** | Bearer 认证方案：UAC 在 Authorization 中携带 access token。 | 把认证从「算哈希」变成「出示第三方签发的令牌」。 | 必须依赖 TLS 保护传输，令牌应有短有效期与受众限制。 | 把 Bearer token 当普通头字段缓存/打印，是严重安全问题。 |
| **OAuth 2.0** | 授权框架，可把 SIP 注册授权委托给授权服务器。 | 分离「用户认证」「授权决策」「SIP 注册」三个角色。 | UAC 先从 AS 获取 access token，再在 SIP 请求里出示。 | 把 access token 当成「登录成功标志」而不校验受众与有效期，会被越权使用。 |
| **OIDC** | 身份层协议，以 ID Token 等机制承载用户身份信息。 | 让第三方认证结果能以可验证的方式传回 SIP 侧。 | token 类型与格式在现行规则中的适用性章节中说明。 | 不校验 ID Token 签名与 issuer，等于信任任意自称的身份。 |
| **access token** | 第三方签发的访问令牌，UAC 在 SIP 挑战应答中出示。 | 它是授权凭据，不是用户口令，也不是会话密钥。 | 规定 token 声明（claims）、保护与在 REGISTER/非 REGISTER 请求中的用法。 | 长期有效、无受众限制的 token 一旦泄露，影响范围远大于一次 Digest 凭据。 |
| **WWW-Authenticate (multiple challenges)** | 401/407 中可同时出现多个 WWW-Authenticate / Proxy-Authenticate 挑战。 | 让服务端同时提供多种方案/算法，由 UAC 选择。 | 明确了 UAC 在多挑战下的选择规则；现行规则也涉及多算法。 | 只取第一个挑战会错过更安全或更适用的方案。 |
| **TLS 版本基线** | 正式弃用 TLS 1.0 与 TLS 1.1，把它们移为 Historic，并更新一批文档（含早期基础规则）。 | 旧版本缺少现代算法与机制支持，SHA-1 相关使用也存在问题。 | SIP 的 sips:/transport=tls 连接应使用 TLS 1.2 及以上；配置与互通测试同步调整。 | 为兼容老设备全局放开 TLS 1.0，会让整条链路的安全基线退化。 |
| **TLS 1.0** | 已弃用的旧 TLS 版本。 | 缺少对当前推荐算法与机制的支持，不应再用于 SIP 逐跳保护。 | 部署中应禁用；核查项需包含协议版本检查。 | 只检查「是否用了 TLS」而不检查版本，等于没做基线校验。 |
| **TLS 1.1** | 已弃用的旧 TLS 版本。 | 与 1.0 一起退出历史状态。 | TLS 1.2 及以上为推荐基线。 | 把 1.1 当「比 1.0 新所以安全」放行，仍然违反现行基线。 |
| **TLS 1.2** | SIP 部署应采用的 TLS 基线版本。 | 支持现代加密套件与扩展，是 sips:/transport=tls 的合理下限。 | 与域证书校验、现行规则中的 sips: 语义一起实施。 | 启用 TLS 1.2 但不校验域身份，仍可能连到错误对端。 |
| **Alert-Info 语义 URN** | 为 Alert-Info 头字段定义 URN，并更新早期基础规则：允许在临时响应中携带、允许代理改写。 | 把「播放哪个铃音资源」解耦成「表达哪类提示语义」，由 UA 按本地策略渲染。 | urn:alert: 系列取值；代理可按策略替换；临时响应中也可出现。 | 仍只按 URL 下载铃音，会把语义型提示当成固定资源，跨厂商不互通。 |
| **urn:alert:** | 表达提示音与回铃音语义类别的 URN 命名空间。 | 让「内部呼叫」「优先呼叫」「国别回铃音」等可用统一标识表达。 | UA 把 URN 映射到本地渲染资源；代理可改写但不能凭空造语义。 | 把 URN 当成可直接 HTTP 下载的 URL，会 404。 |
| **Alert-Info** | Alert-Info 头字段，指示 UA 在提醒用户时使用何种提示信号。 | 早期基础规则中通常指向具体资源；现行规则扩展为语义 URN 并放宽出现位置与代理改写。 | 可在临时响应中出现；代理按策略可修改；UA 需有能力映射与回退。 | 只在 180 里解析 Alert-Info，会漏掉现行规则允许的其它临时响应。 |
| **Priority 取值注册表** | 为 SIP Priority 头字段建立 IANA 取值注册表，更新早期基础规则。 | 把「取值可扩展」从散文描述变成有治理的登记机制。 | 新增取值按 IANA 流程登记，避免私有取值撞车。 | 解析器把未知 Priority 值当致命错误，会降低扩展性。 |
| **Priority** | Priority 头字段，表达请求的优先级/业务紧急程度。 | 供 UA 与代理做排队、提示或路由策略参考，不自动改变协议行为。 | 取值注册表；未知值应能安全处理。 | 把 Priority 当「一定会被优先转发」的保证，会误判网络行为。 |
| **共享 AOR 呈现** | 共享 AOR 呈现（SCA/BLA/MLA）的需求与实现框架。 | SIP 没有「线」的概念，现行规则把「一个号码多台话机」映射成可观察、可抢占的呼叫状态。 | 基于对话与事件通知机制，使用 appearance 编号、状态同步与业务规则。 | 把共享呈现当成「多个 UA 注册同一 AOR」就完事，会缺状态同步与抢占语义。 |
| **shared appearance** | 共享呈现：同一 AOR 被多个 UA 共同呈现同一组呼叫状态的特性。 | 让秘书代接、同组共振、保持/抢占等集团电话行为可在 SIP 上实现。 | 依赖 dialog 事件包、状态发布与 appearance 编号； 给出场景与需求。 | 缺少状态同步时，一台话机挂断后其它话机仍显示通话中。 |
| **appearance number** | 共享呈现中标识「第几条线/第几个呼叫呈现」的编号。 | 把传统话机的「线键」抽象成 SIP 可协商的状态标识。 | 在多 UA 间保持一致；抢占与保持都围绕它展开。 | 各 UA 自行编号会导致同一通呼叫在不同话机上显示不同线号。 |
| **dialog package** | 发布与订阅对话状态的事件包，是共享呈现业务的常见依赖。 | 让第三方能观察「谁在和谁通话、处于什么状态」。 | 建立在的SUBSCRIBE/NOTIFY 框架之上；包名通过 Event 携带。 | 只实现框架不实现事件包语义，共享呈现仍不可用。 |
| **迟到响应风暴 (late-response storm)** | late-response storm 指事务已结束后仍不断到达/被处理的迟到响应所造成的无用流量。 | 现行规则中的动作之一就是在事务结束后正确丢弃这些响应。 | 实现要区分「仍有效的事务」与「已终止事务」。 | 把迟到响应上报业务层，会触发本不该有的重试或告警。 |
| **provisional response** | 1xx 临时响应，表示请求已被接收/正在处理，但不是最终结果。 | 强调及时发送 1xx 可以抑制非 INVITE 事务的无用重传。 | 100 Trying 逐跳生成；180/183 可端到端；事务层据此停止重传。 | 业务层把 1xx 当最终成功，或完全不发 1xx 导致重传风暴，都是常见偏差。 |
| **IPv6 字面量语法** | 修正早期基础规则的IPv6 ABNF 与含 IP 文本表示的 URI 比较规则。 | 修掉 IPv4 映射 IPv6 地址多一个冒号的语法错误，并消除地址文本写法带来的比较歧义。 | 生成时按修正 ABNF；比较前先规范化；影响注册、对话、证书身份等匹配。 | 不应用该修正会出现「偶发找不到绑定」这类难复现问题。 |
| **SIPS URI 语义** | 澄清 sips: URI 方案的使用并做规范性修改。 | 把「sips: 到底保证什么」讲清楚：逐跳 TLS，而非端到端加密或身份可信。 | 区分服务器证书/双向认证/transport=tls 模型；规定注册、对话内、派生对话与 GRUU 传播。 | 把 sips: 当安全银弹，会忽略证书校验与 TLS 版本基线。 |
| **SIP 域证书** | 规定 SIP 域证书中域身份的编码与比较，以及 SIP 实体的域认证行为。 | 回答「连上的对端是否代表目标 SIP 域」这个 TLS 本身不回答的问题。 | 证书 subjectAltName 中携带 SIP 身份；实体按规则查找、比较。 | 只做证书链校验不做域身份比较，可能连到证书有效但域不对的节点。 |
| **客户端发起连接** | 管理客户端发起连接（SIP Outbound），更新早期基础规则。 | 把「服务器回连 UA」的假定替换为「UA 建连接、UA 保活、注册器记 flow」。 | instance-id、reg-id、ob、Path、CRLF/STUN 保活、flow 失败恢复、439/503 处理。 | 不做保活与 flow 恢复，移动终端会在 NAT 映射老化后「在线却收不到来电」。 |
| **分叉放大防护** | 修补分叉代理放大漏洞，强化并修正早期基础规则的环路检测，引入 Max-Breadth。 | 把「少量合法请求 → 海量代理间流量」的攻击面在协议层收窄。 | 代理必须做基于 branch 的环路检测，并限制分叉扇出。 | 仅依赖 Max-Forwards 不足以防护，必须实现完整修正。 |
| **2xx 后状态保留 (2xx)** | 2xx 到 INVITE 的事务处理修正：服务端事务需在 2xx 后保留状态吸收重传。 | 否则 INVITE 重传会被当作新请求，可能造成重复会话或状态错乱。 | 同时修改客户端事务匹配与「无法匹配响应」的处理，堵住安全风险。 | 按未修正的早期基础规则状态机实现，会在分叉与丢包场景出现重复 INVITE。 |
| **会话修改竞态 (glare)** | 对 re-INVITE / 目标刷新中 glare 与失败回滚的细化。 | 让「状态已改却回错误」「双方同时改」等场景有确定行为。 | UAS 成功/错误判定、UAC 失败处理、491 与退避。 | 把 glare 当成偶发 bug 靠重试硬扛，会掩盖状态不一致。 |
| **目标改向 (retargeting)** | retargeting 指代理改写 Request-URI 把请求送到与原始目标不同的 UA。 | 它是连接身份问题的根源：主叫看到的身份与最终接听者可能不一致。 | 现行规则用反向请求 + 签名身份解决；实现重点在对话内请求时机。 | 只校验 From/To 而忽略 retargeting，无法保证「实际和谁通话」可信。 |
| **端到端保护边界 (end-to-end)** | MESSAGE / MSRP 场景的端到端保护边界。 | 逐跳 TLS 保护链路，S/MIME 保护消息体；中间节点仍可读写 SIP 头字段。 | 签名、加密、证书、传输编码、能力通告与失败处理分别规定。 | 把两者当替代关系，会高估或低估实际保护范围。 |
| **多挑战选择 (multi-challenge)** | 401/407 中出现多个 WWW-Authenticate / Proxy-Authenticate 时的 UAC 选择规则。 | 让 Digest、Bearer 及不同算法能在同一响应里共存。 | UAC 按规则选择支持的方案；不能只看第一个挑战。 | 单挑战解析器会静默选择较弱或不适用的方案。 |
| **安全基线运营 (operational)** | 弃用旧 TLS 后的运营与配置要求。 | 安全基线更新会改变部署验收，而不只是改一行代码。 | 禁用 TLS 1.0/1.1，检查协商版本、套件与证书校验策略。 | 只在测试环境升级、生产仍放行旧版本，基线等于没落地。 |

### 15.7 知识点—章节对照

**知识点—章节对照**

| 序号 | 知识点 | 章节落点 |
| --- | --- | --- |
| 1 | 如何阅读一份 SIP ：规范关键词与优先级 | 1.3 |
| 2 | SIP的设计哲学：把「控制」与「传输」彻底分开 | 1.1 |
| 3 | 四层架构：语法、传输、事务、事务用户 | 1.1 |
| 4 | 一条 SIP 消息逐行拆解 | 2.1 |
| 5 | 头字段五维分析法：谁生成、谁修改、是否逐跳、可否多值、紧凑形式 | 2.2 |
| 6 | 事务、对话、会话：三张完全不同的时间表 | 1.2 |
| 7 | INVITE 三次握手与两种 ACK | 5.4 |
| 8 | 2xx 之后的状态机差异 | 8.2 |
| 9 | CANCEL 竞态全景：什么时候取消会失败 | 6.6 |
| 10 | 定时器全景：A 到 K 各管什么 | 8.4 |
| 11 | 非 INVITE 事务与的两项动作 | 8.3 |
| 12 | 注册与位置服务：绑定不是登录 | 4.1 |
| 13 | 路由三件套：Via / Route / Record-Route 各管一段路 | 7.3 |
| 14 | 松散路由与严格路由逐跳推演 | 7.3 |
| 15 | 分叉、响应聚合与 6xx的全局含义 | 7.4 |
| 16 | 环路、螺旋与的放大防护 | 7.5 |
| 17 | 代理状态机五步法：校验 → 路由预处理 → 定目标 → 转发 → 处理响应 | 7.2 |
| 18 | 对话内请求与目标刷新： 补上了什么 | 6.5 |
| 19 | glare 与 491：为什么要随机退避 | 6.2 |
| 20 | BYE 与 CANCEL的选择树 | 6.6 |
| 21 | 响应码决策树：从三位数字定位问题在哪一跳 | 3.3 |
| 22 | 认证两条线：401 与 407 不能串台 | 10.2 |
| 23 | Digest 参数与的算法升级 | 10.2 |
| 24 | 多挑战与 Bearer / OAuth： 改变了什么 | 10.3 |
| 25 | 四层安全：TLS、SIPS、域证书与版本基线 | 10.4 |
| 26 | S/MIME 与端到端边界：代理必须读的头字段保护不了 | 10.5 |
| 27 | 消息体与 MIME： 统一了哪些规则 | 2.4 |
| 28 | name-addr 与解析器：的一条通用规则 | 2.2 |
| 29 | URI 比较与 IPv6： 修掉的隐蔽错误 | 2.3 |
| 30 | 传输层与分帧：长连接上最容易写错的一行代码 | 9.2 |
| 31 | NAT 与 Outbound： 把「回连」改成「保活」 | 9.4 |
| 32 | 事件通知状态机：以为准 | 11.3 |
| 33 | 从到 ：哪些地方不能照旧 | 11.3 / 16.1 |
| 34 | Alert-Info 与 urn:alert:：让铃音表达语义而不是地址 | 11.6 |
| 35 | Priority 与注册项：SIP 扩展治理的通用模式 | 11.6 |
| 36 | 共享呈现：SIP 没有「线」， 怎么造一条 | 11.6 |
| 37 | retargeting 与连接身份： 补上的可信链条 | 11.7 |
| 38 | MESSAGE / MSRP 与端到端消息保护：的边界 | 11.4 |
| 39 | 排错手册：从现象反推到具体机制 | 13.3 |
| 40 | 实现核查项与互通测试矩阵 | 14.1 |

### 15.8 原始节次覆盖索引

以下按章列出全部 952 个原始节次归并后的主题。同名主题在不同规范、不同网元角色与不同异常条件下的重复展开已合并；其约束要点并入对应知识点单元的连贯讲解。

**第01章**（归并 6 个节次，主题 6 项）

- 引言；概述的 SIP 功能；术语；操作概述；协议结构；定义

**第02章**（归并 79 个节次，主题 64 项）

- SIP 消息；请求；响应；头字段；头字段格式；头字段分类
- 紧凑形式；消息体；消息体类型；消息体长度；分帧 SIP 消息；通用消息组件
- SIP 与 SIPS URI；SIP 与 SIPS URI 组件；字符转义要求；SIP 与 SIPS URI 示例；URI 比较；由 URI 构造请求
- SIP URI 与 tel URL的关系；选项标签；标签；协议的形式化语法；基本产生式；引言
- 术语；消息体编码；二进制消息体的编码行为；multipart 消息体；强制支持 multipart 消息体；multipart 消息体的生成行为
- multipart/mixed 消息体；multipart/alternative 消息体；multipart/alternative 消息体的生成行为；multipart/alternative 消息体的处理行为；multipart/related 消息体；multipart/related 消息体的生成行为
- multipart/related 消息体的处理行为；处置类型；内容与处置类型 SIP；handling Parameter的设置行为；multipart/alternative的处理行为；用户代理服务端报告不支持的消息体
- 消息体处理；参考文献消息体 Parts；参考文献消息体的生成行为；消息体的处理行为；by-reference 处置类型；指南 Authors的 SIP Extensions
- 安全考量；注册项考量；注册的 by-reference 处置类型；更新的 handling Parameter 注册；致谢；参考文献
- 规范性参考文献；资料性参考文献；问题声明；Extra Colon IPv4-Mapped IPv6 地址；比较 URI 文本表示的 IP 地址；解析
- 解析 Extra Colon IPv4-Mapped IPv6 地址；Clarification 比较的 URI 文本表示的 IP 地址；生成规范化 IPv6 文本表示；规范性参考文献致谢 Authors 地址

**第03章**（归并 65 个节次，主题 64 项）

- 头字段；Accept；Accept-Encoding；Accept-Language；Alert-Info；Allow
- Authentication-Info；授权；Call-ID；Call-Info；Contact；Content-Disposition
- Content-Encoding；Content-Language；Content-Length；Content-Type；CSeq；Date
- Error-Info；Expires；自；In-Reply-To；Max-Forwards；Min-Expires
- MIME-Version；Organization；Priority；Proxy-Authenticate；Proxy-Authorization；Proxy-Require
- Record-Route；Reply-To；Require；Retry-After；路由；服务端
- 主体；Supported；Timestamp；To；不支持的；User-Agent
- Via；Warning；WWW-Authenticate；响应码；临时 1xx；Successful 2xx
- Redirection 3xx；请求失败 4xx；服务端失败 5xx；Global Failures 6xx；注册项考量；选项标签
- Warn-Codes；头字段 Names；Method 与响应码；message/sip MIME type；New Content-Disposition Parameter 注册；引言
- 安全考量；参考文献；规范性参考文献；资料性参考文献

**第04章**（归并 67 个节次，主题 64 项）

- 注册；概述；构造 REGISTER 请求；添加绑定；设置过期间隔的 Contact 地址；偏好之间 Contact 地址
- 移除绑定；获取绑定；刷新绑定；设置内部时钟；发现注册器；发送请求
- 错误响应；处理 REGISTER 请求；引言；约定与术语；定义；小结的机制
- 单注册器与 UA；多条连接从用户代理；边缘代理；Keep-Alive 技术；CRLF Keep-Alive 技术；STUN Keep-Alive 技术
- 用户代理流程；实例 ID 创建；初始注册；后续 REGISTER 请求；第三方注册；发送非 REGISTER 请求
- 保活与检测 flow 失败；Keep-Alive CRLF；Keep-Alive STUN；flow 恢复；边缘代理流程；处理 Register 请求
- 生成 flow Tokens；转发非 REGISTER 请求；处理 Incoming 请求；处理 Outgoing 请求；边缘代理 Keep-Alive 处理；注册器流程
- Authoritative 代理 Procedures: 转发请求；STUN Keep-Alive 处理；使用 SigComp；示例消息 flow；订阅 Configuration 包；Incoming Call 与代理 Crash
- Re-Registration；Outgoing Call；语法；注册项考量；Flow-Timer 头字段；reg-id Contact 头字段 Parameter
- SIP/SIPS URI 参数；SIP 选项 Tag；Media Feature Tag；安全考量；运营 Notes Transports；要求
- 致谢；参考文献；规范性参考文献；资料性参考文献

**第05章**（归并 70 个节次，主题 61 项）

- 通用用户代理行为；用户代理客户端；生成请求；Request-URI；To；自
- Call-ID；CSeq；Max-Forwards；Via；Contact；Supported 与 Require
- 附加消息组件；发送请求；处理响应；事务 Layer 错误；无法识别响应；处理 3xx 响应
- 处理 4xx 响应；用户代理服务端；Method Inspection；头 Inspection；与 Request-URI；Merged 请求
- Require；内容处理；Applying Extensions；处理请求；生成响应；发送临时响应
- Headers 与标签；无状态用户代理服务端；重定向服务器；发起会话；概述；UAC 处理
- Creating 初始 INVITE；处理 INVITE 响应；UAS 处理；处理的 INVITE；进展；INVITE 被重定向
- INVITE 被拒绝；INVITE 被接受；引言；约定与定义；原因变更；小结的变更
- 后果若不实现；变更；变更细节；服务端事务影响；客户端事务影响；代理考量
- 本节机制；Pages 126 through 128；Pages 134 135；注册项考量；安全考量；致谢
- 规范性参考文献

**第06章**（归并 74 个节次，主题 61 项）

- 取消请求；客户端行为；服务端行为；对话；创建的 Dialog；UAS behavior
- 用户代理客户端；请求之内 Dialog；生成请求；处理响应；用户代理服务端；终止的 Dialog
- 修改既有会话；终止会话；终止会话 BYE 请求；引言；术语；概述的方案
- 行为；行为的 UA that 问题 INVITE 请求 Outside Context的既有 Dialog；行为的 UA that 接收 INVITE 请求 outside Context的既有 Dialog；行为的 UA 其身份变更期间 Established INVITE-initiated Dialog；通用用户代理；发送对话内请求
- 接收对话内请求；认证服务行为；Verifier 行为；代理行为；示例；发送连接身份 after Answering Call
- 发送 Revised 连接身份期间 Call；注册项考量；安全 considerations；致谢；参考文献；规范性参考文献
- 资料性参考文献；更换会话状态期间 re-INVITE；re-INVITE 处理 UAS；Problems 错误响应与已执行变更 .9；glare 情形；示例的用户代理服务端
- 示例的用户代理客户端；澄清取消 Re-INVITEs；刷新对话目标；与术语对话目标；目标刷新请求；Clarification Atomicity的目标刷新请求 .18
- UA Updating 对话 Local Target 请求；UA Updating 对话 Local Target 响应；请求 Updating 对话 Remote Target；响应 Updating 对话 Remote Target；Race Conditions 与 Target Refreshes；Early 对话
- UA Losing Its Contact；re-INVITE 事务路由；Problems UA Losing Their Contact；UAS Losing Its Contact: 用户代理客户端；UAC Losing Its Contact: 用户代理服务端；UAC Losing Its Contact: 用户代理客户端
- 安全考量

**第07章**（归并 52 个节次，主题 48 项）

- 代理行为；概述；有状态代理；请求校验；路由信息预处理；确定请求目标
- 请求转发；响应处理；处理定时器 C；处理传输错误；CANCEL 处理；无状态代理
- 小结的代理路由处理；示例；Basic SIP Trapezoid；Traversing Strict-Routing 代理；Rewriting Record-Route 头字段取值；引言
- 约定与定义；Vulnerability: Leveraging 分叉 Flood 网络；Strengthening Requirement Perform 环路检测；Correcting 与 Clarifying Loop-Detection Algorithm；更新节 16.6；更新节 16.3
- 影响的环路检测 Overall 网络性能；注实现者；Max-Breadth；形式化机制；Max-Breadth 头字段；术语
- Reusing Max-Breadth；用户代理客户端；用户代理服务端；Implementer Notes；Treatment的 CANCEL；Reclamation的 Max-Breadth 2xx 响应
- Max-Breadth 与 Automaton UA；Parallel 与 Sequential 分叉；Max-Breadth Split Weight Selection；Max-Breadths Effect Forking-Based 放大 Attacks；Max-Breadth 头字段 ABNF Definition；注册项考量
- 安全考量；Alternate Solutions That Were Considered 与被拒绝；致谢；参考文献；规范性参考文献；资料性参考文献

**第08章**（归并 26 个节次，主题 24 项）

- 事务；客户端事务；INVITE 客户端事务；概述的 INVITE 事务；形式化描述；构造的 ACK 请求
- 非 INVITE 客户端事务；概述的 non-INVITE 事务；匹配响应客户端事务；处理传输错误；服务端事务；INVITE 服务端事务
- 非 INVITE 服务端事务；匹配请求服务端事务；引言；Improving Situation 何时响应 Are Only 延迟；Action 1: Make best use的 provisional responses；Action 2: Remove useless late-response storm
- Improving Situation 何时网元不将响应；Action 1；Action 2；安全考量；贡献者；规范性参考文献

**第09章**（归并 45 个节次，主题 44 项）

- 传输；客户端；发送请求；接收响应；服务器；接收请求
- 发送响应；分帧；错误处理；引言；术语；背景
- Models Using TLS SIP；Server-Provided 证书；Mutual 认证；Using TLS SIP Instead的 SIPS；使用的 transporttls URI Parameter 与 TLS Via Parameter；检测的逐跳安全
- Problems 含义的 SIPS；概述的 Operations；路由；规范性要求；通用用户代理行为；用户代理客户端
- 注册；SIPS Dialog；派生对话与事务；GRUU；用户代理服务端；注册器行为
- 代理行为；重定向服务端行为；Call 流程；Bob Registers His Contacts；Alice Calls Bobs SIPS AOR；Alice Calls Bobs SIP AOR Using TCP
- Alice Calls Bobs SIP AOR Using TLS；Further 考量；安全考量；注册项考量；致谢；参考文献
- 规范性参考文献；资料性参考文献

**第10章**（归并 156 个节次，主题 120 项）

- 使用的 HTTP 认证；框架；User-to-User 认证；Proxy-to-User 认证；Digest 认证方案；S/MIME
- S/MIME 证书；S/MIME Key Exchange；Securing MIME bodies；SIP 头 Privacy 与 Integrity using S/MIME: Tunneling SIP；Integrity 与 Confidentiality Properties的 SIP Headers；Integrity
- Confidentiality；Tunneling Integrity 与认证；Tunneling Encryption；安全考量: 威胁模型与安全使用宜；Attacks 与威胁 Models；注册 Hijacking
- Impersonating 服务端；Tampering 消息体；Tearing Down 会话；Denial的服务与放大；安全机制；传输与网络 Layer 安全
- SIPS URI 方案；HTTP 认证；Implementing 安全机制；要求实现者的 SIP；安全 Solutions；注册
- Interdomain 请求；Peer-to-Peer 请求；DoS Protection；Limitations；HTTP Digest；TLS
- SIPS URI；Privacy；引言；术语；S/MIME 加密套件要求 SIP；安全考量
- 参考文献；规范性参考文献；资料性参考文献；致谢；Authors 地址；完整版权声明
- Key Words；问题声明；SIP 域 Host 解析；Need Mutual Interdomain 认证；证书使用 SIP 服务 Provider；行为的 SIP Entities
- Finding SIP 身份证书；比较 SIP 身份；客户端行为；服务端行为；代理行为；注册器行为
- 重定向服务端行为；Virtual SIP 服务器与证书内容；Connection 认证 Using Digest；问题声明与范围；适用性的 S/MIME；已签名消息
- 已加密消息；已签名与已加密消息；证书处理；主体 alternative 名称；证书校验；传输编码
- 用户代理能力；Using S/MIME SIP MESSAGE Method；Size 限制；SIP 用户代理能力；失败场景；Using S/MIME MSRP
- 分块；流式数据；指示支持 S/MIME；MSRP URI；S/MIME Interaction Other SIP Messaging Features；通用 Profile Instant Messaging
- Instant 消息处置 Notifications；示例；已签名消息 SIP including Senders 证书；已签名消息 SIP No 证书；MSRP 已签名与已加密消息单 Chunk；MSRP 已签名与已加密消息 Sent 多条 Chunks
- 注册项考量；哈希算法；表示的 Digest 取值；用户代理服务端；用户代理客户端；分叉
- HTTP Digest 认证方案修改；ABNF SIP；资料性参考文献致谢 Authors 地址；适用性；令牌类型与格式；示例流程
- 注册预配置 AS；SIP 流程；获取 Tokens 与 Responding Challenges；保护接入令牌；REGISTER 请求；非 REGISTER 请求
- 用户代理服务端 UAS 与注册器行为；接入令牌声明；WWW-Authenticate 响应头字段；New Proxy-Authenticate 头字段参数；New WWW-Authenticate 头字段参数；资料性参考文献致谢
- 被更新；支持 Deprecation；SHA-1 使用有问题 TLS 1.0 与 TLS 1.1；不使用 TLS 1.0；不使用 TLS 1.1；运营考量

**第11章**（归并 295 个节次，主题 232 项）

- 查询能力；构造的 OPTIONS 请求；处理的 OPTIONS 请求；引言；操作概述；Documentation 约定
- 定义；节点行为；描述的 SUBSCRIBE 行为；订阅时长；标识的被订阅的事件与事件类；附加 SUBSCRIBE 头取值
- 订阅者 SUBSCRIBE 行为；请求订阅；刷新的订阅；退订；确认的订阅创建；代理 SUBSCRIBE 行为
- 通知者 SUBSCRIBE 行为；初始 SUBSCRIBE 事务处理；确认的订阅创建/刷新；Authentication/Authorization的 SUBSCRIBE requests；描述的 NOTIFY 行为；标识的上报的事件事件类与当前状态
- 通知者 NOTIFY 行为；代理 NOTIFY 行为；订阅者 NOTIFY 行为；通用；检测 support SUBSCRIBE 与 NOTIFY；CANCEL requests
- 分叉；Dialog creation 与 termination；状态 Agents 与通知者 Migration；Polling Resource 状态；Allow-Events header usage；PINT Compatibility
- 事件包；Appropriateness的使用；事件 Template-packages；Amount的状态 be Conveyed；Complete 状态信息；状态 Deltas
- 事件包 Responsibilities；事件包名称；事件包参数；SUBSCRIBE 消息体；NOTIFY 消息体；通知者 processing的 SUBSCRIBE requests
- 通知者 generation的 NOTIFY requests；订阅者 processing的 NOTIFY requests；处理的 forked requests；Rate的 notifications；状态 Agents；示例
- 使用的 URI Retrieve 状态；安全考量；接入 Control；通知者 Privacy 机制；Denial-of-Service attacks；Replay Attacks
- Man-in-the middle attacks；Confidentiality；注册项考量；注册信息；注册 Template；头字段 Names
- 响应码；语法；New 方法；SUBSCRIBE method；NOTIFY method；New Headers
- 事件 header；Allow-Events 头；Subscription-State 头；New 响应码；202 被接受响应 Code；489 Bad 事件响应 Code
- 增广 BNF 定义；规范性参考文献；资料性参考文献；致谢；Notice Regarding Intellectual Property Rights；Authors 地址
- 完整版权声明；SIP 方法事件通知；SUBSCRIBE；附加 SUBSCRIBE 头字段取值；NOTIFY；订阅者行为
- 检测支持 SIP 事件；Creating 与 Maintaining 订阅；接收与处理状态信息；分叉的 SUBSCRIBE 请求；通知者行为；订阅 Establishment 与 Maintenance
- Authentication/Authorization的 SUBSCRIBE 请求；发送状态信息 Subscribers；PSTN/Internet Interworking PINT Compatibility；代理行为；通用行为；Dialog 创建与终止
- 通知者 Migration；Allow-Events 头字段使用；Targeting 订阅 Devices；Using GRUUs 路由 Devices；Sharing 对话；CANCEL 请求 SUBSCRIBE 与 NOTIFY 事务
- 事件 Template-Packages；Amount的状态 Be Conveyed；SUBSCRIBE 请求消息体；NOTIFY 请求消息体；通知者处理的 SUBSCRIBE 请求；订阅者处理的 NOTIFY 请求
- 处理的 Forked 请求；Rate的 Notifications；状态 Aggregation；Denial-of-Service Attacks；Man-in-the-Middle Attacks；原因码
- SUBSCRIBE Method；NOTIFY Method；New 头字段；事件头字段；Allow-Events 头字段；Subscription-State 头字段
- 参考文献；要求语言；术语；Allow Alert-Info 临时响应；代理可以 Alter Alert-Info 头字段；要求
- 使用场景；PBX 铃音；普通；外部；内部；Priority
- 短；延迟；服务音；Call 等待；前转；传输回叫
- 自动回呼；保持回叫；国别回铃音指示公共交换；URN Specification alert Namespace Identifier；alert URN 取值；URN Namespace Identifier alert
- Alert URN Identifiers 注册表；初始注册项注册；service alert-category 与 alert-identifiers；source alert-category 与 alert-identifiers；priority alert-category 与 alert-identifiers；duration alert-category 与 alert-identifiers
- delay alert-category 与 alert-identifiers；locale alert-category 与 alert-identifiers；Alert URN Providers 注册表；扩展 Rules；通用扩展 Rules；Private 扩展 Rules
- Subsetting 既有 URN；New Value 之内 alert-category；New alert-category；Subsetting Private 扩展 URN；Combinations的 alert URN；Priority Rules
- Multi-mode Signals；Non-normative Algorithm 处理 Combinations的 URN；Algorithm 描述；示例的 How Algorithm Works；示例 1；示例 2
- 示例 3；示例 4；示例 5；用户代理行为；Internationalization 考量；约定 Used This Document
- Executive/Assistant 安排；Call 组；单线扩展；更换 UA；要求与实现；实现
- 规范性描述；Elements；共享 Appearance Dialog 包 Extensions；appearance 网元；exclusive 网元；joined-dialog 网元
- replaced-dialog 网元；共享 Appearance 用户 Agents；Appearance Numbers 与 Call Context；Appearance Numbers 与 Call Control；Appearance Numbers 与传输；Appearance 代理
- XML Schema Definition；Alert-Info Appearance Parameter Definition；用户 Interface 考量；Appearance Number Rendering；单 Appearance UA；Dual Appearance UA
- 共享 Appearance UA Fixed Appearance Number；共享 Appearance UA Variable Appearance Numbers；示例用户 Interface 问题；Call 状态 Rendering；Interoperability Non-shared Appearance UA；Appearance Assignment
- Appearance Release；UA Supporting Dialog 事件 but 不共享 Appearance；Provisioning 考量；示例消息流程；注册与订阅；Appearance Selection Incoming Call
- Outgoing Call without Appearance Seizure；Outgoing Call Appearance Seizure；Outgoing Call without Using Appearance Number；Appearance Pickup；Call between UA 之内组；Consultation 保持呈现
- Joining 或 Bridging Appearance；Loss的 Appearance 期间 Allocation；Appearance Seizure Contention Race Condition；Appearance 代理订阅 UA；Appearance Pickup Race Condition 失败；Appearance Seizure Incoming/Outgoing Contention Race Condition
- SIP 事件头字段 Parameter: shared；SIP Alert-Info 头字段 Parameter: appearance；URN Sub-Namespace Registration: sa-dialog-info；XML Schema 注册

**第12章**（归并 3 个节次，主题 3 项）

- 示例；注册；会话 Setup

**第13章**（归并 0 个节次，主题 0 项）

**第14章**（归并 0 个节次，主题 0 项）

**第15章**（归并 2 个节次，主题 2 项）

- 规范性参考文献；资料性参考文献 Table的定时器取值致谢

**第16章**（归并 12 个节次，主题 9 项）

- 变更自；Major Functional 变更；Minor Functional 变更；规范性更新；更新；资料性参考文献
- Exact 变更；更新 Defining SIP 扩展头字段；更新 SIP Digest 接入认证方案

### 15.9 综合习题

1. 构造一次跨域呼叫的报文序列，标注每一跳的事务标识、逐跳字段与端到端字段。
2. 说明分叉场景下多个成功响应各自建立对话后，主叫应如何管理这些对话。
3. 比较摘要认证、令牌授权、TLS 域证书与 S/MIME 各自解决的威胁。
4. 分析一次 re-INVITE 失败时的原子性要求：变更已生效与未生效两种情形分别如何响应。
5. 说明客户端发起的连接机制如何改变「响应怎么回」这一问题的答案。
6. 从 481 响应出发，列出可能的状态释放时机与对应的定时器。
7. 为何 URI 相等判定不能采用字符串比较？给出三类需要归一化的情形。
8. 比较 CANCEL、BYE 与退订三类「结束」操作各自终止的对象。
9. 说明 1xx 在业务层与事务层的不同含义，以及为何 100 不能由事务用户生成。
10. 设计一个覆盖丢包、迟到响应、分叉、多挑战与地址转换的最小互通测试集。
11. 说明历史事件通知框架与现行框架的差异，并给出老设备互通时的兼容策略。
12. 辨析「信令成功」「对话确立」「媒体连通」三者之间的条件关系。
13. 说明代理在有状态与无状态两种模式下，能力差异源于哪一层被跳过。
14. 分析 S/MIME 已启用时，哪些头字段仍可能被中间节点合法改写。
15. 说明 Max-Forwards 与 Max-Breadth 分别约束什么维度，为何缺一不可。
16. 说明目标刷新请求在请求与响应中更新目标时，竞态应如何判定。
17. 给出 401 与 407 同时出现时的正确处理顺序与凭据放置位置。
18. 说明 Alert-Info 语义 URN 与具体铃音 URI 的差异，以及多个 URN 的组合规则。
19. 分析「注册在线而来电不可达」的三种可能成因及各自所属层次。
20. 说明本书按阶段与按同类两条线索组织知识的理由，并举例指出同一机制在两处的不同侧重。

## 第16章 规范演进与新旧更替

**本章提要**：本章集中列出早期规则被后续规则取代的情形，以及基础规范各知识点的现行归属。前序各章均按现行规则叙述，不逐处标注来源。

**学习目标**：掌握历史事件框架与现行事件框架的取代关系；了解安全基线与算法要求的更替；能够按知识点查到现行规则在本书中的落点。

**组织方式**：第 16 章按呼叫阶段与知识同类两条线索展开；各节以连贯叙述讲清规则、机制、场景与注意点，再用报文说明实施要点。

**本章地图**

| 节 | 主题 | 知识点单元 |
| --- | --- | --- |
| 16.1 | 取代关系 | 2 |
| 16.2 | 知识点现行归属 | 1 |
| 16.3 | 主题索引 | — |
| 16.4 | 本章术语精解 | — |
| 16.5 | 本章小结 | — |
| 16.6 | 新旧取代关系 | — |
| 16.7 | 现行规则逐条精讲 | — |
| 16.8 | 主题索引 | — |
| 16.9 | 规范符合性核查清单 | — |

> 早期表述与现行规则的集中对照

```mermaid
flowchart LR
    A["早期表述"] --> B["后出规范"]
    B --> C["现行规则"]
    C --> D["正文按现行规则叙述"]
    C --> E["本章集中对照取代关系"]
```

本章还有几处规范性细节值得先行交代：RFC 3261 相对 RFC 2543 的主要变更包括：BNF 转为 RFC 2234 形式、URI 带默认值参数与不带该参数不匹配、移除 Via 隐藏、CANCEL 与 INVITE 事务分离、强制 UDP 与 TCP 双实现；RFC 3261 新增了 Supported 头部字段、把 tag 的使用变为强制、把环路检测改为可选并由强制 Max-Forwards 取代、新增 sips URI 方案、移除 PGP 并禁止 Basic 认证；RFC 3261 还要求代理向上转发 101 至 199 的全部临时响应、把 503 的处理具体化、明确 non-INVITE 允许而 INVITE 不允许在已有事务进行中发起新事务；RFC 3853 把 SIP 的 S/MIME 要求从 3DES 更新为 AES，并要求 RSA 签名、SHA1 摘要、128 位 AES 强制以及 8 位二进制 Content-Transfer-Encoding；RFC 4320 把「UAS 不应对 non-INVITE 发临时响应」从 SHOULD 升级为 MUST NOT，并新增禁止 408 与禁止代理转发迟到 non-INVITE 响应两条硬约束。这些细节与后面各节的判定互为补充，实现时须与状态机、响应码和定时器一起核对。

与此相连，还有一组容易在实现里被跳过的约束：RFC 4916 允许 To/From URI 在对话中段随已连接身份变化，配套 from-change option tag、UPDATE 与接收方更新远端 URI 三项要求；RFC 5393 要求分叉到多个目的地时必须做环路检测，并定义 Max-Breadth 头字段与 440 响应码来限制并发分支数；RFC 5621 强制支持解析嵌套 multipart 与 mixed/alternative 两种类型，并定义 by-reference disposition type 与 handling 参数在各类 multipart 上的取值规则；RFC 5626 定义客户端发起连接：持久 instance-id、每条 flow 唯一的 reg-id、Path 中的 flow token、CRLF 与 STUN 两类保活，以及 430 与 439 两个响应码；RFC 5630 废弃 SIPS 的最后一跳例外，禁止降格与升格、禁用 transport=tls，并注册 warn-code 380 与 381。把这些约束与本节的状态迁移对照着读，比单独记忆结论更不容易漏。

再往下，有几条与本章主题相邻、同样按现行规则生效的要求：RFC 5922 规定域证书的构造与解释：优先取 subjectAltName 中 scheme 为 sip 且无 userinfo 的 URI 身份，整名匹配且禁止通配符；RFC 5954 更正 IPv6 字面量的 ABNF，并要求含 IP 地址文本表示的 URI 按二进制等价比较；RFC 6026 引入 Accepted 状态与 Timer L、Timer M，反转了早期规范对游离响应「必须无状态转发」的要求；RFC 6141 澄清 re-INVITE 的错误响应语义与目标刷新非原子性，并给出 UA 在事务期间丢失 Contact 时用新 re-INVITE 恢复同步的做法；RFC 6665 废弃 RFC 3265，新增 Timer N 与 invariant reason，弃用 202，明确刷新失败的错误码集合与通知者状态图。它们不改变本章的主线，却常常决定异常分支上报文是否合规。

此外还须把下列判定依据一并纳入：RFC 6878 为 Priority 建立 IANA 注册表，四个已注册值须走 IETF 评审才能扩展；真正需要优先接入网络资源时应用 Resource-Priority 而非 Priority；RFC 7462 把 Alert-Info 扩展到所有非 100 临时响应并允许代理修改，定义 urn:alert 分层命名空间与六个标准类别；RFC 7463 定义共享外观：dialog 包的 shared 参数、appearance 等四个元素、Appearance Agent 与 Alert-Info 的 appearance 参数；RFC 8217 把「URI 含逗号、分号或问号时不得用 addr-spec」的约束推广到所有 name-addr / addr-spec 二选一的头字段；RFC 8591 更新 SIP MESSAGE 与 MSRP 的 S/MIME 用法：先签名后加密、整条消息先完成 S/MIME 再切 chunk、MESSAGE 的 1300 字节限制与证书可省略条件。忽略其中任何一条，都可能在互通时表现为难以定位的偶发失败。

最后补充一组跨章通用的规则：RFC 8760 把 SIP Digest 的引用从 RFC 2617 换成 RFC 7616，支持 SHA-256 与 SHA-512-256，强制 qop，并说明同一 realm 多挑战的算法优先级；RFC 8898 定义 SIP 的 Bearer 方案，把用户认证与注册授权委托给 OAuth 2.0 授权服务器，并要求 access token 用加密 JWT 承载；RFC 8996 作为 BCP 195 弃用 TLS 1.0、TLS 1.1 与 DTLS 1.0，禁止从任何版本回退协商到这些旧版本，最低应协商 (D)TLS 1.2；阅读顺序建议按依赖关系展开：先看对话与事务，再看事务补丁，接着看消息体与安全，然后看事件与身份、路由与 URI 澄清、业务特性与认证，最后把 TLS 基线作为全局约束。这些细节与后面各节的判定互为补充，实现时须与状态机、响应码和定时器一起核对。

### 16.1 取代关系

会话初始协议的基础规范取代了更早的实验版本，现行基础规则以此为准。事件通知的早期框架已被现行框架整体废弃，差异集中在确认时序、通知顺序、终止原因与分叉处理；老设备仍可能存在，兼容须按差异项显式处理。
安全基线中，传输层旧版本（TLS 1.0、TLS 1.1）已弃用；摘要认证的默认算法要求已由强哈希算法族取代；分叉放大防护、成功响应事务处理、目标刷新、消息体处理、URI 比较与 name-addr 语法等均有后出规则覆盖早期表述。
当早期表述与现行规则不一致时，一律以现行规则为准。正文按现行规则统一叙述。

| 早期表述 | 现行规则 |
| --- | --- |
| 实验版本的基础语法与事务模型 | 基础规范定型，以其为准 |
| 早期事件通知框架 | 现行框架整体取代，确认时序、通知顺序、终止原因与分叉处理均改变 |
| TLS 1.0 与 TLS 1.1 | TLS 1.2 及以上，禁止协商回退 |
| 早期单一摘要算法 | 可协商的强哈希算法族，强制 qop |
| 早期成功响应后即释放事务 | 保留事务状态，吸收重传并等待业务层 ACK |
| 早期分叉与环路处理 | 强制环路检测并以 Max-Breadth 限制扇出 |

#### 16.1.1 Major Functional 变更的语义与实现

讨论Major Functional 变更、Minor Functional 变更时，Content-Disposition 的原理在于：告诉接收方「这个体是会话描述、渲染内容，还是可忽略的附加信息」。 把「UAS 不应对 non-INVITE 发临时响应」从 SHOULD 升级为 MUST NOT，并新增禁止 408 与禁止代理转发迟到 non-INVITE 响应两条硬约束。

再往下看，Content-Disposition 的实现要求是：细化 handling=optional/required 的处理与不支持体的报告；把 required 体当 optional 忽略，会静默丢失关键业务数据。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：收到 487 表示原请求已被取消，属正常收尾；收到 2xx 后由业务层生成使用新 branch 的 ACK；服务端仍保留事务状态以吸收重传的 2xx。

Major Functional 变更、Minor Functional 变更映射到代码里， 允许 To/From URI 在对话中段随已连接身份变化，配套 from-change option tag、UPDATE 与接收方更新远端 URI 三项要求； 要求分叉到多个目的地时必须做环路检测，并定义 Max-Breadth 头字段与 440 响应码来限制并发分支数。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- Major Functional 变更、Minor Functional 变更这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合Major Functional 变更、Minor Functional 变更核对：收到 487 表示原请求已被取消，属正常收尾。
- 在Major Functional 变更、Minor Functional 变更上，收到 487 表示原请求已被取消，属正常收尾。

---

#### 16.1.2 更新的语义与实现

顺着规范演进与新旧更替往下，更新、资料性参考文献这一段要讲清楚的是：代理宜按事务匹配键完成匹配后再进入后续处理。 强制支持解析嵌套 multipart 与 mixed/alternative 两种类型，并定义 by-reference disposition type 与 handling 参数在各类 multipart 上的取值规则。

换个角度看，UPDATE 的原理在于：它比 re-INVITE 更轻量，不改变已确认的会话状态时机；UPDATE 的实现要求是：作为 target refresh 时，Contact 变化在 2xx/ACK 生效；失败回滚。两者指向的是同一个层间约定。

把这条放到一次呼叫里看：在更新、资料性参考文献上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

把更新、资料性参考文献的约束写成代码时， 定义客户端发起连接：持久 instance-id、每条 flow 唯一的 reg-id、Path 中的 flow token、CRLF 与 STUN 两类保活，以及 430 与 439 两个响应码； 废弃 SIPS 的最后一跳例外，禁止降格与升格、禁用 transport=tls，并注册 warn-code 380 与 381。

**实例讲解**

下面用一段报文（ACK for 2xx）把上面的要点串起来：

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

- 更新、资料性参考文献这段报文里，最上层 Via 的 branch 是事务匹配主键；重传时 branch、tag 与 CSeq 都不得重新生成。
- 结合更新、资料性参考文献核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 16.2 知识点现行归属

下表把基础规范中被更新或细化的知识点，映射到现行规则与本书章节。

| 主题 | 现行落点 |
| --- | --- |
| 语法、URI 比较与消息体 | 第 02 章 |
| 注册、绑定与流 | 第 04 章 |
| 事务状态机与定时器 | 第 08 章 |
| 代理分叉与环路检测 | 第 07 章 |
| 摘要认证、TLS 与证书 | 第 10 章 |
| 事件通知与扩展 | 第 11 章 |

#### 16.2.1 更新的规则与判定

讨论更新、更新 Defining SIP 扩展头字段时，实现方不得在未完成本条校验的情况下进入下一处理阶段。 规定域证书的构造与解释：优先取 subjectAltName 中 scheme 为 sip 且无 userinfo 的 URI 身份，整名匹配且禁止通配符。

再往下看，To 的原理在于：To tag 是区分分叉分支与建立对话的关键；To 的实现要求是：UAC 构造请求时不得填 To tag；UAS 在 1xx/2xx 中生成并保持。顺序一旦错了，报文形式仍然正确，状态却已经偏了。

顺着报文走一遍：在更新、更新 Defining SIP 扩展头字段上先完成字段归一化与事务匹配，再进入下一处理阶段；状态由定时器统一释放，不由业务逻辑提前触发。

更新、更新 Defining SIP 扩展头字段映射到代码里， 更正 IPv6 字面量的 ABNF，并要求含 IP 地址文本表示的 URI 按二进制等价比较； 引入 Accepted 状态与 Timer L、Timer M，反转了早期规范对游离响应「必须无状态转发」的要求。

**实例讲解**

下面用一段报文（BYE 终止对话）把上面的要点串起来：

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

- 在更新、更新 Defining SIP 扩展头字段的示例中，起始行给出方法与目标或版本与状态码；原因短语只供人阅读，机器判定只依据三位状态码，Via 的 branch 与身份四要素共同构成匹配骨架。
- 结合更新、更新 Defining SIP 扩展头字段核对：To 的语义是：To tag 是区分分叉分支与建立对话的关键。
- 运行日志须记录 Call-ID、双 tag、CSeq、branch、下一跳与事务状态名；凭据与令牌不得长期明文留存。

---

### 16.3 主题索引

下表按主题列出本书所覆盖的全部规范主题及其章节落点，供核验知识覆盖范围。

| 主题 | 落点 |
| --- | --- |
| 基础模型：语法、注册、对话、代理、事务、传输 | 全书 |
| 分叉放大防护与环路检测 | 7.5 / 16.1 |
| 非 INVITE 事务的临时响应与迟到响应 | 8.3 |
| 摘要算法与域证书 | 10.2 / 10.4 |
| 事件通知框架的取代 | 11.3 / 16.1 |

### 16.4 本章术语精解

下列概念按名称速查；全部术语按「定义—原理—实现要求—概念辨析」四层展开的完整索引见 15.6。

- **From**：From 头字段给出逻辑发起方，可带显示名，必须带 UAC 生成的 tag。
- **To**：To 头字段给出逻辑接收方；请求中不填 tag，响应中由 UAS 补 To tag。
- **INVITE**：INVITE 方法，用于发起会话（也可在对话内用于修改会话）。
- **CANCEL**：CANCEL 方法，取消一个尚未产生最终响应的请求事务。
- **Route**：Route 头字段列出请求必须经由的代理，顺序即经过顺序。 （中文：路由）
- **SIP**：会话初始协议，应用层信令协议，用来创建、修改、终止一方或多方参与的会话。 （中文：会话初始协议（Session Initiation Protocol））
- **Content-Disposition**：Content-Disposition 头字段，说明体的处置语义与 handling 参数。
- **Transaction**：事务，一个请求加所有响应（及相应 ACK）的可靠交付单元，跳-by-跳存在。 （中文：事务）
- **TCP**：面向流的传输，SIP 可在其上承载多条消息。
- **handling**：Content-Disposition 的参数，取值 optional 或 required，决定分部可否忽略。
- **Session**：会话，由会话描述（通常 SDP）定义的一组媒体流与参与者关系。 （中文：会话）
- **SIP 域证书**：规定 SIP 域证书中域身份的编码与比较，以及 SIP 实体的域认证行为。
- **UPDATE**：UPDATE 方法，在对话建立前后修改会话参数或做目标刷新（按现行规则涉及）。 （中文：对话内状态更新）
- **Proxy**：代理服务器，代表 UA 转发请求与响应，可实施路由、鉴权与业务策略。 （中文：代理 / 代理服务器）
- **addr-spec**：不带尖括号的裸 URI 地址形式。 （中文：裸地址）
- **name-addr**：带尖括号与可选显示名的地址形式，如 「Alice」 <sip:a@example.com>。 （中文：命名地址）
- **Contact**：Contact 头字段给出 UA 直接可达的 URI。 （中文：联系地址）
- **Allow**：Allow 头字段，列出本端支持的方法。
- **name-addr 通用约束**：澄清 name-addr / addr-spec 二选一语法的通用约束，更新早期基础规则与多个扩展头字段文档。
- **Digest**：HTTP Digest 挑战—响应认证框架，早期基础规则沿用。 （中文：摘要认证）
- **WWW-Authenticate**：401 响应中的挑战头字段，由 UAS/registrar 发出。
- **Authorization**：UAC 对 401 挑战的应答头字段。
- **SHA-512/256**：摘要认证支持的另一种强哈希算法。
- **forking**：分叉：代理把同一请求复制到多个目标。 （中文：分叉）

### 16.5 本章小结

规范演进不改变本书的叙述口径：正文按现行规则讲清机制，历史更替集中在本章对照。判断实现是否合规，应核对现行规则而非早期表述。
规范演进与新旧更替各节共享同一条层间契约：先归一化、再判定、后释放；掌握这条顺序比单独记忆字段清单更有用。

**本章知识结构**

```mermaid
flowchart LR
    A["早期表述"] --> B["取代关系"]
    B --> C["现行归属"]
    C --> D["逐条精讲"]
    D --> E["符合性核查"]
```

**本章习题**

1. 为何事件通知的新实现不能沿用早期框架的确认时序？
2. 旧 TLS 版本被弃用后，兼容性声明应如何表述？
3. 若某实现只按早期基础规则处理成功响应，会出现哪一具体故障？

---

### 16.6 新旧取代关系

本章是全书中唯一标注规范编号的位置，仅用于说明旧知识点被新规则取代；正文各章按现行规则叙述，不逐处标注来源。

**新旧取代对照**

| 早期表述 | 现行规则 | 变化要点 |
| --- | --- | --- |
| RFC 2543 实验版本 | RFC 3261 基础规范 | 基础语法、事务与对话模型定型，现行规则以此为准。 |
| RFC 3265 事件通知框架 | RFC 6665 事件通知框架 | 早期框架被整体废弃；确认时序、通知顺序、终止原因与分叉处理均改变。 |
| TLS 1.0 / TLS 1.1 | TLS 1.2 及以上 | 旧版本已弃用，不得为兼容而默认启用。 |
| 早期单一摘要算法 | 强哈希算法族 | 算法改为可协商，须选择双方均支持的最强算法。 |
| 早期成功响应处理 | 成功后保留事务状态 | 服务端吸收重传的成功响应并等待业务层 ACK。 |
| 早期非 INVITE 事务行为 | 尽早 1xx 并丢弃迟到响应 | 抑制无用重传与迟到响应风暴。 |
| 早期分叉与环路检测 | 强制环路检测与分叉宽度限制 | 约束代理间放大流量。 |
| 早期消息体规则 | 统一的多分部与处置类型 | 二进制体按 8 位二进制直接传送、无需 base64 编码，handling 决定可否忽略分部。 |

### 16.7 现行规则逐条精讲

下表逐条给出早期表述被后出规范更新或细化的知识点，以及基础规范中易被略过的判据；它们改变的是处理顺序或状态保留时机，而非新增报文类型。

**现行规则对照 · 第 1 至 22 条（1/3）**

| 序号 | 知识点 | 现行判据 | 章节落点 |
| --- | --- | --- | --- |
| 1 | **消息体编码与多分部消息** | SIP UA 必须支持解析含嵌套体部分的 multipart 体；二进制载荷应当使用 binary 传输编码；不得无谓嵌套 multipart/mixed；UAS 不支持 handling=required 的体部分应回 415，不得静默忽略 | 第 02 章 |
| 2 | **消息体长度与分帧** | 面向流传输必须使用 Content-Length 且按字节计数；起始行之前的 CRLF 必须忽略；超出体尾的字节必须丢弃；消息体未结束即断包视为错误 | 第 02 章 |
| 3 | **name-addr 通用约束** | URI 含逗号、分号、问号或带 URI 参数时必须用尖括号包围；该约束适用于所有 name-addr / addr-spec 二选一的头字段，不限于 Contact、To 与 From | 第 02 章 |
| 4 | **临时响应发送时机** | 不得对 non-INVITE 请求发送状态码非 100 的临时响应；100 不得在不可靠传输上早于 Timer E 重置为 T2 所需时刻发出；事务有状态元素不得生成 408；代理不得在无匹配服务器事务时发响应或转发迟到响应 | 第 08 章 |
| 5 | **取消与会话修改竞态** | CANCEL 只能用于取消 INVITE，其 Request-URI、Call-ID、To、CSeq 数字部分与 From 必须与被取消请求完全一致；UAS 未找到事务回 481，原请求为 INVITE 时回 487；re-INVITE 的取消按目标刷新规则澄清 | 第 06 章 |
| 6 | **注册绑定与流** | 实例 ID 必须持久且为 URN；Contact 带 +sip.instance 与 ob；边缘代理在 Path 中加长度不超过 20 字符的 flow token 并标 ob；注册器按 instance-id 合并绑定、按 reg-id 替换；439 表示首跳不支持 outbound；保活间隔在 95 至 120 秒间随机 | 第 04 章 |
| 7 | **注册的令牌授权** | 401/407 用 Bearer 方案给出 https 形式的 AS 地址；UAC 必须核对 AS 在本机可信列表，在 Authorization 中回 Bearer <token>；access token 必须用加密 JWT 承载；realm 必须全局唯一 | 第 10 章 |
| 8 | **对话内目标刷新** | 只有可靠临时响应或 2xx 中的 Contact 才刷新远端目标，不可靠临时响应不得刷新；目标刷新并非原子；re-INVITE 中任何一项变更已执行时 UAS 应回 2xx，避免双方状态视图不一致 | 第 06 章 |
| 9 | **连接身份信息携带** | Supported 带 from-change；对话中段身份变化用 UPDATE 更新 From URI，To URI 须填当前远端 URI；代理须准备 To/From URI 变化并 record-route；未签名身份仅供参考，不等同被断言身份 | 第 11 章 |
| 10 | **初始请求后的目标刷新** | UAS 在同一对话收到重叠 INVITE 时回 500 并带 0 至 10 秒随机 Retry-After，或回 491；glare 后随机退避，并以新的 offer/answer 同步双方视图 | 第 05 章 |
| 11 | **会话修改的 UAS／UAC 行为** | re-INVITE 沿用 INVITE 的 offer/answer 模型；UAC 收到「变更已执行」的错误响应应另发 re-INVITE 或 UPDATE 同步视图；UAS 对 CANCEL 回 487；会话修改请求应使用不低于初始 INVITE 的安全保护 | 第 06 章 |
| 12 | **代理请求校验与环路检测** | 代理分叉到多于一个目的地时必须确保无环路，检测到回 482；branch 值分两段，第二段须覆盖位置服务所用全部输入；转发前必须完成请求校验与 Max-Forwards 检查 | 第 07 章 |
| 13 | **请求转发与分叉扇出** | Max-Breadth 限制请求的并发分支数，缺省宜 60；额度不足时可回 440；串行分叉可回收额度；收到 INVITE 2xx 时须避免对同一分支重复扣减 | 第 07 章 |
| 14 | **INVITE 事务状态机** | 发送或接收 2xx 的元素不得销毁匹配的 INVITE 事务状态；服务端事务进入 Accepted 并设 Timer L 为 64*T1，吸收 INVITE 重传并等待业务层 ACK；服务器事务不得自行重传 2xx | 第 08 章 |
| 15 | **INVITE 客户端事务** | INVITE 客户端事务收到 2xx 后进入 Accepted 并设 Timer M 为 64*T1，把每个 2xx 交给事务用户；处于 Accepted 时再收到 2xx 仍须上交且保持该状态 | 第 08 章 |
| 16 | **非 INVITE 客户端事务** | non-INVITE 事务须尽快完成；只允许 100 作为临时响应；事务结束后的迟到响应丢弃；不得以 408 代替事务层超时判定 | 第 08 章 |
| 17 | **INVITE 服务端事务** | INVITE 服务端事务在 2xx 后不得销毁状态，遇到不可恢复传输错误也不得立即销毁；Timer L 到期才终止，否则重传的 INVITE 会被当成新请求 | 第 08 章 |
| 18 | **非 INVITE 服务端事务** | non-INVITE 服务端事务不得发送非 100 的 1xx，不得生成 408；事务有状态代理在无匹配服务器事务时不得发送任何响应 | 第 08 章 |
| 19 | **传输、连接与 TLS 基线** | 请求距路径 MTU 200 字节以内或大于 1300 字节且 MTU 未知时必须改用拥塞可控传输；UDP 监听必须在相同端口与接口监听 TCP；TLS 1.0 与 1.1 不得使用，从任何版本协商到旧版本也不得允许。、第 10 章 | 第 09 章 |
| 20 | **SIPS URI 语义** | 从 UAC 到 UAS 的每一跳都须 TLS，包括最后一跳；代理不得使用最后一跳例外；任何情况下不得把 sips: 降格为 sip: 或反向升格；不得使用 transport=tls 参数；做不到回 480（配 warn-code 380/381）或 400 | 第 09 章 |
| 21 | **URI 比较与 IP 字面量** | 含 IP 地址文本表示的 URI 比较须按二进制等价判定，先按规范化文本；早期基础规则的hexpart、hexseq、hex4 产生式作废，IPv6 字面量按修正后的 ABNF 生成 | 第 02 章 |
| 22 | **Alert-Info 语义 URN** | Alert-Info 可出现在非 100 临时响应，代理可增删其字段值；urn:alert 按 alert-category 与 ind-part 分层；UAC 必须给出某种合理渲染；不理解的 locale 标签必须忽略 | 第 11 章 |

**现行规则对照 · 第 23 至 44 条（2/3）**

| 序号 | 知识点 | 现行判据 | 章节落点 |
| --- | --- | --- | --- |
| 23 | **头字段的 name-addr 约束** | 所有含 name-addr / addr-spec 选择的扩展头字段统一适用尖括号约束；URI 参数必须置于尖括号内；addr-spec 形式会含逗号、分号或问号时不得使用 | 第 02 章 |
| 24 | **Priority 取值注册表** | Priority 取值由 IANA 注册表管理，缺失按 normal 处理；注册新值前应先考虑 SIP Resource-Priority 是否更合适 | 第 11 章 |
| 25 | **摘要认证算法** | algorithm 可协商 SHA-256 与 SHA-512-256；qop 服务器必须发送、客户端收到必须回；不得接受或请求 Basic；Authorization 的 uri 参数必须加引号；UAS 可发多个挑战，UAC 用最顶端支持的那个并忽略不理解的挑战 | 第 10 章 |
| 26 | **401／407 多挑战与令牌** | 分叉代理须把各下游响应的 WWW-Authenticate 与 Proxy-Authenticate 全部放入单个响应，并保持同一下游挑战的顺序；代理用 407，UAS 与注册器用 401；令牌挑战以 https URI 给出 AS 地址 | 第 10 章 |
| 27 | **S/MIME 加密套件** | S/MIME 必须支持 RSA 密钥传输与 128 位 AES，应当支持 192/256 位 AES；签名用 RSA 与 SHA1；S/MIME 体使用 8 位二进制编码，multipart/signed 只与 CMS 分离签名合用 | 第 10 章 |
| 28 | **即时消息的端到端保护** | MESSAGE 中既签名又加密时必须先签名后加密，即 SignedData 封装进 AuthEnvelopedData；必须支持 AES-128 CBC；不支持的媒体类型回 415；MSRP 每个 chunk 必须带含总长度的 Byte-Range；accept-types 声明能力。、第 11 章 | 第 10 章 |
| 29 | **IPv6 字面量语法** | §25 的 IPv6address、IPv4address、hexpart、hexseq、hex4 五条产生式须按修正语法替换；含 IP 字面量的 URI 在注册绑定、证书身份与对话匹配前一律先做二进制归一 | 第 02 章 |
| 30 | **TLS 域证书** | SIP 域身份必须出现在证书 subjectAltName；scheme 非 sip 的 URI 不得作为域身份；比较按 DNS 名大小写不敏感且不带 scheme 与参数；客户端须用 AUS 原始域部分比对，服务器侧按白名单授权；须检查 extendedKeyUsage | 第 10 章 |
| 31 | **TLS 版本基线** | TLS 1.0 与 TLS 1.1 不得使用，协商降级到旧版本也不得允许；部署应使用 TLS 1.2 及以上 | 第 10 章 |
| 32 | **注册项与扩展登记** | option tag、事件包、Priority 取值、Alert URN 与媒体特性标签由 IANA 注册；事件包须定义 Expires 缺省、Subscription-State 的 reason 与隐私模型；每个 Event 头字段必须恰好列一个事件包名 | 第 03 章 |
| 33 | **规范性用语强度** | 必须/不得是绝对要求与绝对禁止，应当/不应是存在合理例外的强烈建议，可以/可选完全允许而不强制；且仅当这些词以全大写形式出现时才按该强度解释 | 第 01 章 |
| 34 | **六个强制头字段** | UAC 形成的有效 SIP 请求至少必须包含 To、From、CSeq、Call-ID、Max-Forwards 与 Via，外加含方法、Request-URI 与 SIP 版本的请求行；这六个字段共同承担寻址、响应路由、跳数限制、排序与事务唯一标识 | 第 02 章 |
| 35 | **版本与请求行的硬约束** | 实现为符合本规范必须发送 SIP/2.0，版本字符串大小写不敏感但必须发送大写；Request-URI 不得含未转义空格或控制字符，也不得用尖括号包围 | 第 02 章 |
| 36 | **身份字段的构造边界** | 对话之外发送的请求不得包含 To tag；From 必须由 UAC 选一个新的 tag，且 From URI 不应包含 IP 地址或主机 FQDN；Call-ID 大小写敏感、逐字节比较，同一 UA 发往某注册器的所有注册应当相同 | 第 02 章 |
| 37 | **序号与跳数** | CSeq 序列号必须可表示为 32 位无符号整数且小于 2 的 31 次方；Max-Forwards 的取值应设为 70，值降到 0 时以 483 Too Many Hops 拒绝，代理转发时必须减一、缺失时必须补一个 70 | 第 02 章 |
| 38 | **分支参数与魔术字** | 符合本规范的元素插入的 branch 必须始终以 z9hG4bK 开头，用于让服务器判断该 branch 是否按全局唯一方式构造；例外是 CANCEL 与针对非 2xx 响应的 ACK 必须复用对应请求的 branch，因此请求方法不得参与 branch 计算 | 第 02 章 |
| 39 | **建立对话请求中的 Contact** | 任何可能导致建立对话的请求，其 Contact 必须存在且恰好包含一个 SIP 或 SIPS URI，本规范定义的方法中只有 INVITE 属于此类；若 Request-URI 或最顶端 Route 为 SIPS，则 Contact 必须也是 SIPS | 第 05 章 |
| 40 | **扩展声明的适用范围** | Supported、Require 与 Proxy-Require 中的 option tag 必须只指向标准轨 RFC 定义的扩展，实验性与信息性 RFC 明确排除；CANCEL 与非 2xx 的 ACK 不得带 Require 或 Proxy-Require，出现必须忽略 | 第 11 章 |
| 41 | **同名字段合并与四个例外** | 凡整体值定义为逗号分隔列表的头字段，同名多行必须能合并成单行而不改变语义；WWW-Authenticate、Authorization、Proxy-Authenticate 与 Proxy-Authorization 四个名字不得合并成单行 | 第 02 章 |
| 42 | **成帧与消息体的边界** | HTTP/1.1 的 chunked 传输编码不得用于 SIP；即使没有消息体，头部与体之间的空行也必须存在；面向流的传输必须使用 Content-Length，且必须忽略起始行之前的任何 CRLF | 第 02 章 |
| 43 | **响应的复制规则与 To tag** | 响应的 From、Call-ID、CSeq 与 Via（含顺序）必须等于请求；请求 To 无 tag 时 UAS 必须在响应 To 中加入 tag，且同一请求除 100 Trying 外的所有响应必须使用同一个 tag | 第 02 章 |
| 44 | **无法识别响应与多 Via** | UAC 必须把无法识别的最终响应视为该类别的 x00 响应，把无法识别且非 100 的临时响应按 183 处理；若响应中出现多于一个 Via 值，UAC 应当丢弃该消息 | 第 14 章 |

**现行规则对照 · 第 45 至 66 条（3/3）**

| 序号 | 知识点 | 现行判据 | 章节落点 |
| --- | --- | --- | --- |
| 45 | **4xx 重试的统一形式** | 401/407 带凭证、413 去体或缩短、415 按 Accept 系列、416 改用 SIP URI、420 省略 Unsupported 所列扩展后重试；重试构成新事务，沿用原 Call-ID、To 与 From，但 CSeq 序列号比前次大 1 | 第 14 章 |
| 46 | **无状态 UAS 的五条禁令** | 无状态 UAS 不得发送 1xx、不得重传响应、必须忽略 ACK 与 CANCEL，并且 To tag 必须以无状态方式可复现地生成；它主要用于应答需要挑战的未认证请求以防状态耗尽 | 第 14 章 |
| 47 | **CANCEL 的构造与逐跳性质** | CANCEL 在每个有状态代理跳上都被应答，是逐跳请求；其 Request-URI、Call-ID、To、CSeq 数字与 From 必须与被取消请求完全一致，只含一个等于顶端 Via 的 Via，方法部分为 CANCEL，且必须携带被取消请求的 Route | 第 14 章 |
| 48 | **取消的发送时机与清理** | 未收到被取消请求的任何临时响应之前不得发送 CANCEL；已产生最终响应后也不应发送。若原始请求在 64*T1 秒内没有最终响应，客户端应认为事务已被取消并销毁其客户端事务 | 第 14 章 |
| 49 | **注册器的八步处理** | 注册器依次校验域、Require、认证、授权、AOR 规范化、Contact、过期值，再全部提交并回 200；处理必须按接收顺序原子进行，任一绑定失败须以 500 失败并移除全部试探性更新 | 第 04 章 |
| 50 | **注册过期的协商** | 过期值优先取 Contact 的 expires 参数，其次取 Expires 头部，再取本地默认值；仅当请求间隔大于 0、小于一小时且小于配置最小值时可回 423，并必须带 Min-Expires | 第 04 章 |
| 51 | **offer/answer 的两种合法交换** | offer 与 answer 只能出现在 INVITE 请求、INVITE 响应与 ACK 中；须支持「offer 在 INVITE、answer 在 2xx」与「offer 在 2xx、answer 在 ACK」两种交换，UAC 必须把收到的第一份会话描述当作 answer 并忽略后续 | 第 05 章 |
| 52 | **2xx 的 ACK 为何绕过事务层** | 2xx 的 ACK 由 UAC 核心生成并直接交给传输层而非客户端事务；每当触发该 ACK 的 2xx 重传到达时必须再交一次，CSeq 序列号同 INVITE、方法为 ACK，并必须含与 INVITE 相同的凭证 | 第 05 章 |
| 53 | **对话状态与路由集方向** | UAS 的路由集按请求 Record-Route 顺序保留，UAC 则按响应 Record-Route 逆序保留；对话内 CSeq 每方向严格递增且连续，但 ACK 与 CANCEL 的号码等于被确认或被取消的请求 | 第 06 章 |
| 54 | **代理验证与目标集合** | 代理转发前须校验语法、URI 方案、Max-Forwards、可选环路检测、Proxy-Require 与 Proxy-Authorization 六项，且不得因不了解的方法或头字段拒绝代理；目标集合中每个 URI 只能入集一次以防无限递归 | 第 07 章 |
| 55 | **最佳响应与 To tag 保护** | 6xx 不立即转发而须先取消挂起分支；选最佳响应时优先 6xx、否则取最低响应类；若请求不含 To tag，代理不得在 1xx 或 2xx 响应的 To 中插入或修改 tag | 第 07 章 |
| 56 | **定时器 A 至 K 的分工** | A、E 控制请求重传，B、F 为 64*T1 事务超时，G 控制 INVITE 响应重传，H 等待 ACK，I、K 在不可靠传输取 T4，J 取 64*T1，D 在不可靠传输至少 32 秒；Timer C 为代理的 INVITE 超时且必须大于三分钟 | 第 08 章 |
| 57 | **承载与成帧的强制项** | 所有 SIP 元素必须同时实现 UDP 与 TCP；请求距路径 MTU 200 字节内或大于 1300 字节且 MTU 未知时必须改用拥塞可控传输；服务器收到 sent-by 与包源不符的请求时必须加 received 参数 | 第 09 章 |
| 58 | **域证书的身份匹配** | 客户端须取 SIP AUS 的域部分，与证书 subjectAltName 中 scheme 为 sip 且无 userinfo 的 URI 身份的 hostpart 比较；无此类身份才回退 DNS 类型，完全没有 subjectAltName 才允许看 CN，且整名匹配、禁止后缀与通配符 | 第 10 章 |
| 59 | **事件通知的定时与终止判定** | 通知者在 200 类响应后必须立即发 NOTIFY，订阅者发出 SUBSCRIBE 即启动 Timer N（64*T1）；terminated 不得带 expires，reason 中 deactivated 立即重试、rejected 与 noresource 不重试、invariant 一律不重试 | 第 11 章 |
| 60 | **事件头的匹配与错误码** | 每个 Event 头必须恰好列出一个事件类型，带 id 的 Event 绝不匹配不带 id 的 Event；不匹配的 NOTIFY 回 481，事件包不被支持回 489，刷新订阅收到 404、405、410、416、480 至 485、489、501 或 604 必须认为订阅已终止 | 第 11 章 |
| 61 | **提醒 URN 与默认渲染** | urn:alert 按 alert-category 与 alert-indication 分层，六个标准类别是 service、priority、source、duration、delay 与 locale；UA 对无法识别的取值必须忽略并回落到默认渲染，而非报错或拒绝渲染 | 第 11 章 |
| 62 | **共享外观与身份变化** | 共享外观用 shared 参数、appearance 等四个 dialog 包元素与 Appearance Agent 实现，UA 订阅失败后的重试间隔不得短于四小时、紧急呼叫绝不等待 PUBLISH 确认；已连接身份用 from-change 允许对话中段 To/From URI 变化 | 第 11 章 |
| 63 | **消息体的现行基线** | UA 必须支持解析嵌套 multipart 及 mixed、alternative 两种类型；binary 传输编码为默认，S/MIME 必须使用 8 位二进制 Content-Transfer-Encoding；handling 缺失时按 required 处理，不支持 required 分部应回 415 而非静默忽略 | 第 12 章 |
| 64 | **消息类业务的端到端保护** | SIP MESSAGE 通常限制 1300 字节，签名首选 application/pkcs7-mime；既签名又加密必须先把 SignedData 封装进 AuthEnvelopedData；MSRP 上必须先对整条消息施加 S/MIME 再切 chunk，每个 chunk 的 Byte-Range 须含总长度 | 第 12 章 |
| 65 | **令牌认证与 TLS 基线** | 401/407 可用 Bearer 方案给出 authz_server 与 scope，UAC 必须核对 AS 在可信列表、access token 必须用加密 JWT 承载；TLS 1.0、1.1 与 DTLS 1.0 不得协商，收到 {03,01} 或 {03,02} 的 Hello 须回 protocol_version 告警并断链 | 第 10 章 |
| 66 | **name-addr 约束的推广** | 只要 addr-spec 形式会含逗号、分号或问号，就不得使用 addr-spec；该约束适用于所有允许 name-addr / addr-spec 二选一的头字段，包括 To、From、Contact、Reply-To 与若干扩展头字段，URI 参数必须置于尖括号内 | 第 02 章 |

### 16.8 主题索引

**主题索引一览**

| 主题 | 落点 |
| --- | --- |
| 消息语法、用户代理、注册、对话、代理、事务与传输（基础模型） | 全书 |
| 事件通知早期框架（已被取代） | 11.3 / 16.1 |
| S/MIME 的 AES 加密套件要求 | 10.5 |
| 非 INVITE 事务的临时响应与迟到响应 | 8.3 |
| 重定向后的连接身份 | 11.7 |
| 分叉代理的放大防护与环路检测 | 7.5 |
| 消息体编码、多分部消息与处置类型 | 2.4 |
| 客户端发起的连接、流与保活 | 4.4 / 9.4 |
| SIPS URI 与逐跳 TLS 语义 | 9.5 |
| TLS 域证书与域身份校验 | 10.4 |
| IPv6 字面量语法与 URI 比较 | 2.3 |
| 成功响应的事务处理 | 5.4 / 8.2 |
| 会话修改与目标刷新 | 6.4 / 6.5 |
| 事件通知现行框架 | 11.3 |
| Priority 头字段的注册表 | 3.5 / 11.6 |
| Alert-Info 的语义 URN | 11.6 |
| 地址记录共享呈现 | 11.6 |
| name-addr 产生式的通用约束 | 2.2 |
| 即时消息与消息会话的端到端保护 | 10.5 / 11.4 |
| 摘要认证算法更新 | 10.2 |
| 第三方令牌认证与多挑战 | 10.3 |
| TLS 版本基线 | 10.4 / 16.1 |

### 16.9 规范符合性核查清单

**规范符合性核查（1/2）**

| 核查项 | 判据 |
| --- | --- |
| **三次握手与两种确认** | 2xx 的 ACK 由业务层生成并使用新 branch；非 2xx 的 ACK 属事务层并复用原 branch。 |
| **成功响应后的状态** | 服务端在 2xx 后保留事务状态，吸收重传并等待业务层 ACK。 |
| **非 INVITE 事务** | 尽早发送 1xx 抑制重传；事务结束后的迟到响应丢弃。 |
| **定时器体系** | 全部定时器由 T1 派生，T2 封顶重传间隔，T4 常用于状态保留。 |
| **代理放大防护** | 强制基于 branch 的环路检测，并以分叉宽度限制扇出。 |
| **客户端发起连接** | 实例 ID、reg-id、ob、Path、流令牌与两类保活共同作用。 |
| **SIPS 语义** | 逐跳 TLS 承诺，不等同端到端加密，也不等同身份可信。 |
| **安全基线** | TLS 1.2 及以上；域证书按 SIP 域身份比较；摘要算法可协商。 |
| **事件通知** | 现行框架整体取代早期框架；通知可早于订阅确认到达。 |
| **消息体** | 二进制体按 8 位二进制直接传送、无需 base64 编码；必须支持多分部；handling 决定可否忽略。 |
| **语法修正** | IPv4 映射 IPv6 字面量规范化；name-addr 通用约束；URI 结构化比较。 |

**规范符合性核查（2/2）**

| 核查项 | 判据 |
| --- | --- |
| **会话修改** | 目标刷新非原子性、glare 随机退避、已生效变更与响应一致。 |
| **跨协议边界** | 会话描述、会话定时器、可靠临时响应、域名定位与流控传输的完整规范不在本书展开。 |
| **规范性用语与术语** | 必须/不得、应当/不应、可以/可选的强度须分清，且仅全大写时适用；术语保留英文原词并首次给出中英对照。 |
| **请求构造** | 六个强制头字段缺一不可；branch 以 z9hG4bK 开头，CANCEL 与非 2xx 的 ACK 复用原 branch；Max-Forwards 初值 70；CSeq 小于 2 的 31 次方。 |
| **消息语法** | 无消息体时空行仍须存在；chunked 禁用；四个认证头不得合并单行；带引号字符串大小写敏感；面向流必用 Content-Length。 |
| **事务定时器** | T1 为 500 毫秒、T2 为 4 秒、T4 为 5 秒；Timer A 至 K 各有分工，Timer C 大于三分钟，Timer L、M、N 均为 64*T1。 |
| **注册与位置服务** | REGISTER 不建立对话；同一注册器用同一 Call-ID、CSeq 递增；绑定按接收顺序原子提交；423 带 Min-Expires；注册只用于路由入向请求。 |
| **目标刷新** | 并非原子操作，错误响应下远端目标也可能已更新；只有可靠临时响应与 2xx 的 Contact 才刷新远端目标，不可靠临时响应不得刷新。 |
| **消息体** | 二进制体按 8 位二进制直接传送而无需 base64；必须支持嵌套 multipart 及 mixed/alternative；handling 缺失按 required；by-reference 体找不到引用不得处理。 |
| **事件通知** | Event 恰好一个事件类型、带 id 不匹配不带 id；200 后立即发 NOTIFY 并启动 Timer N；terminated 不带 expires，reason 决定重试；202 弃用按 200 处理。 |
| **认证与安全** | Basic 禁用，ACK 与 CANCEL 不得挑战，realm 仅由字符串定义保护域；SHA-256/512-256 与强制 qop；域证书整名匹配且禁通配符；TLS 最低 1.2 且禁止回退。 |

# 附录 · 协议要素检索

> 本附录按要素类别列出全书引用的方法、头字段、响应码与定时器，供实现与复习检索；语义的完整讲解见正文对应知识点单元。

## 附录A 方法

| 方法 | 作用 | 与对话的关系 |
| --- | --- | --- |
| **INVITE** | 发起/修改会话，唯一需要三次握手的请求 | 建立对话 |
| **ACK** | 确认 INVITE 最终响应；2xx 与非 2xx 的 ACK 生成层次不同 | 依附 INVITE 事务 |
| **BYE** | 终止已建立的会话与对话 | 对话内请求 |
| **CANCEL** | 取消尚未产生最终响应的请求事务 | 依附 INVITE 事务 |
| **REGISTER** | 把 AOR 与 Contact 绑定写入位置服务 | 不建立对话 |
| **OPTIONS** | 查询对端能力，不建立对话 | 不建立对话 |
| **MESSAGE** | 承载即时消息类内容，端到端保护边界见第 10 章 | 不建立对话 |
| **SUBSCRIBE** | 订阅事件状态 | 建立对话用法 |
| **NOTIFY** | 推送事件状态 | 对话内请求 |
| **PUBLISH** | 发布事件状态（事件框架相关） | 不建立对话 |
| **REFER** | 请求对端向第三方发起请求 | 对话内请求 |
| **UPDATE** | 修改会话参数/目标刷新（现行规则语境） | 对话内请求 |
| **INFO** | 承载会话内辅助信息（扩展方法） | 对话内请求 |
| **PRACK** | 确认可靠临时响应（完整规范不在本书展开范围） | 依附临时响应 |

## 附录B 头字段

| 头字段 | 作用 |
| --- | --- |
| **Accept** | 声明可接受的响应体类型；OPTIONS 200 OK 中报告能力 |
| **Accept-Encoding** | 声明可接受的内容编码 |
| **Accept-Language** | 声明可接受的语言 |
| **Alert-Info** | 指示提醒用户的提示信号；现行扩展为语义 URN 并放宽出现位置 |
| **Allow** | 列出本端支持的方法；405/501 中告知对端 |
| **Allow-Events** | 列出本端支持的事件包 |
| **Authentication-Info** | 认证成功后可携带的附加信息（如 nextnonce、rspauth） |
| **Authorization** | 对 401 挑战的应答凭据 |
| **Call-ID** | 唯一标识一次呼叫/一组相关请求的不透明字符串 |
| **Call-Info** | 关于呼叫的附加信息 URI |
| **Contact** | UA 直接可达 URI；注册绑定与对话远端目标都依赖它 |
| **Content-Disposition** | 说明体的处置语义，handling 参数决定是否可忽略 |
| **Content-Encoding** | 体上的内容编码，与传输编码不是一回事 |
| **Content-Language** | 体的自然语言 |
| **Content-Length** | 消息体字节数，流式传输分帧的唯一依据 |
| **Content-Type** | 消息体媒体类型 |
| **CSeq** | 序号 + 方法名，用于排序与事务匹配 |
| **Date** | 消息生成时间 |
| **Error-Info** | 错误响应中指向附加说明的 URI |
| **Event** | 事件包标识，可带 id 参数 |
| **Expires** | 有效期（秒），用于 REGISTER/SUBSCRIBE/Contact 参数 |
| **From** | 逻辑发起方，必须带 UAC 生成的 tag |
| **In-Reply-To** | 关联的 Call-ID |
| **Max-Forwards** | 每跳递减的跳数上限 |
| **Max-Breadth** | 分叉扇出宽度限制 |
| **MIME-Version** | MIME 版本标记 |
| **Min-Expires** | 注册器允许的最短有效期，随 423 返回 |
| **Organization** | 发起方组织信息 |
| **Path** | 注册路径上中间代理的记录，用于客户端发起的连接 |
| **Priority** | 请求优先级，取值由注册表管理 |
| **Proxy-Authenticate** | 407 挑战头字段 |
| **Proxy-Authorization** | 对 407 挑战的应答头字段 |
| **Proxy-Require** | 对代理提出的扩展强制要求 |
| **Record-Route** | 希望留在后续请求路径上的代理插入的地址 |
| **Refer-To** | REFER 相关扩展的目标地址 |
| **Require** | 要求对端必须支持的 option tag |
| **Retry-After** | 宜多久之后重试（503 等场景） |
| **Route** | 请求必须经由的代理列表 |
| **Server** | UAS 的软件信息 |
| **Subject** | 呼叫主题，可选 |
| **Subscription-State** | NOTIFY 中报告订阅状态与 reason |
| **Supported** | 声明本端支持的扩展 option tag |
| **To** | 逻辑接收方；To tag 由 UAS 在响应中生成 |
| **Unsupported** | 420 响应中列出不支持的 option tag |
| **User-Agent** | UA 软件信息 |
| **Via** | 记录路径并承载 branch，响应沿它逐跳返回 |
| **Warning** | 附加警告信息 |
| **WWW-Authenticate** | 401 挑战头字段，可出现多个 |
| **Identity** | 可验证的身份断言 |
| **Identity-Info** | 身份断言相关的验证信息 |
| **P-Asserted-Identity** | 可信网络内断言的身份（扩展头字段） |
| **P-Preferred-Identity** | 用户偏好的身份指示（扩展头字段） |
| **Reason** | 说明请求/响应原因，可携带 cause 等参数 |
| **Session-Expires** | 会话定时器扩展相关（完整规范不在本书展开范围） |
| **Min-SE** | 会话定时器扩展相关（完整规范不在本书展开范围） |
| **Replaces** | REFER/转移类扩展用于替换对话（完整规范不在本书展开范围） |
| **Target-Dialog** | 对话匹配类扩展（完整规范不在本书展开范围） |

## 附录C 响应码

状态码首位决定处理层级：1xx 进展、2xx 成功、3xx 重定向、4xx 请求失败、5xx 服务器失败、6xx 全局失败。判定应先分层，再定位具体机制。

| 响应码 | 含义与处理 |
| --- | --- |
| **100** | 逐跳生成的 Trying，表示下一跳已收到并正在处理，不代表业务进展 |
| **180** | 被叫正在振铃；UAC 收到后停止 INVITE 请求重传，但仍等待最终响应 |
| **181** | 呼叫正在被前转，属于进展类 1xx |
| **182** | 呼叫正在排队，属于进展类 1xx |
| **183** | 会话进展，可携带会话描述用于早期媒体，不等于最终 answer |
| **200** | 成功；对 INVITE 表示接受并建会话，对 BYE 表示确认结束，对 REGISTER 返回绑定列表 |
| **202** | 现行事件通知框架已弃用；收到必须按 200 处理，不得对 SUBSCRIBE/NOTIFY 生成 202 |
| **300** | 多重选择，Contact 中给出多个可选目标，由 UAC 决定 |
| **301** | 永久移动，原地址不再有效，UAC 应更新后续目标 |
| **302** | 临时移动，本次改投新地址，原地址以后仍可用 |
| **305** | Use Proxy，要求通过指定代理发请求 |
| **380** | 替代服务，给出非 SIP 或另一类服务的指示 |
| **400** | 请求语法错误，应首先核查 ABNF 与头字段归一化 |
| **401** | UAS/registrar 的认证挑战，用 Authorization 应答，不是最终失败 |
| **402** | 需要付费，SIP 中较少使用 |
| **403** | 禁止，认证通过但策略不允许 |
| **404** | Not Found，位置服务或目标域找不到该用户 |
| **405** | Method Not Allowed，响应可带 Allow 说明支持的方法 |
| **406** | Not Acceptable，请求中的 Accept 等约束无法满足 |
| **407** | 代理认证挑战，用 Proxy-Authorization 应答 |
| **408** | 请求超时，常与 Timer B/F/C 或某一跳无响应相关 |
| **409** | Conflict，与当前资源状态冲突 |
| **410** | Gone，资源曾经存在但已永久不可用 |
| **411** | 要求提供 Content-Length |
| **413** | 请求实体过大，考虑消息体尺寸与分片 |
| **414** | Request-URI 过长 |
| **415** | 不支持的媒体类型，应核查 Content-Type 与第 02 章的体处理规则 |
| **416** | 不支持的 URI 方案 |
| **420** | Bad Extension，Require/Proxy-Require 含不支持 option tag，响应带 Unsupported |
| **421** | 需要特定扩展来处理该请求 |
| **422** | Session Interval Too Small，与会话定时器类扩展相关 |
| **423** | Interval Too Brief，注册有效期太短，响应带 Min-Expires |
| **429** | （扩展）Provide Referrer Identity，要求提供转介方身份；处理按对应扩展规范 |
| **440** | 440 Max-Breadth Exceeded：剩余 Max-Breadth 不足以完成期望的并行分叉 |
| **439** | 首跳不支持所需接入能力 |
| **480** | Temporarily Unavailable，用户当前不可达 |
| **481** | Call/Transaction Does Not Exist，匹配不到对话或事务，应首先核查状态是否过早释放 |
| **482** | Loop Detected，检测到环路或合并请求；注意与螺旋区分 |
| **483** | Too Many Hops，Max-Forwards 耗尽 |
| **484** | Address Incomplete，地址不完整 |
| **485** | Ambiguous，地址有歧义 |
| **486** | Busy Here，被叫忙；代理可据此尝试其它分支 |
| **487** | Request Terminated，原请求被 CANCEL 取消，属于正常收尾 |
| **488** | Not Acceptable Here，媒体/会话描述不兼容，检查编解码与体类型 |
| **489** | 事件包不被支持，响应可带 Allow-Events |
| **491** | Request Pending，同一对话已有待处理请求，glare 时随机退避后重试 |
| **493** | Undecipherable，S/MIME 体无法解密 |
| **494** | （扩展）Security Agreement Required，按对应扩展处理 |
| **500** | 服务器内部错误，不应把所有业务异常都映射成 500 |
| **501** | Not Implemented，方法不支持，可带 Allow |
| **502** | Bad Gateway，下游网关异常 |
| **503** | Service Unavailable，可带 Retry-After，应退避或切换节点 |
| **504** | Server Time-out，服务器等待下游超时 |
| **505** | Version Not Supported，SIP 版本不支持 |
| **513** | Message Too Large，消息过大 |
| **580** | Precondition Failure，前置条件失败（扩展语义） |
| **600** | Busy Everywhere，全局忙，代理应停止分叉 |
| **603** | Decline，被叫全局拒绝 |
| **604** | Does Not Exist Anywhere，目标全局不存在 |
| **606** | Not Acceptable，全局层面媒体/参数不可接受 |

## 附录D 定时器与基准参数

全部定时器由 T1 派生，重传间隔以 T2 封顶，状态保留常用 T4；定时器决定「状态保留到何时」，是判断 481、重复响应与连接释放时机的依据。

| 定时器 | 取值 | 作用 |
| --- | --- | --- |
| **Timer A** | T1 起指数退避至 T2 | INVITE 客户端请求重传，T1 起指数退避至 T2 |
| **Timer B** | 64*T1 | INVITE 客户端总超时，64*T1 |
| **Timer C** | 大于三分钟 | 代理侧分叉等待，必须大于 3 分钟 |
| **Timer D** | 不可靠传输至少 32 秒，可靠传输为零 | INVITE 客户端 Completed 后保留状态吸收重传响应 |
| **Timer E** | T1 起指数退避至 T2 | 非 INVITE 客户端请求重传 |
| **Timer F** | 64*T1 | 非 INVITE 客户端总超时，64*T1 |
| **Timer G** | T1 起翻倍至 T2 | INVITE 服务端最终响应重传 |
| **Timer H** | 64*T1 | INVITE 服务端等待 ACK 的总时限，64*T1 |
| **Timer I** | 不可靠传输取 T4，可靠传输为零 | INVITE 服务端 Confirmed 后保留状态 |
| **Timer J** | 不可靠传输取 64*T1，可靠传输为零 | 非 INVITE 服务端 Completed 后保留状态 |
| **Timer K** | 不可靠传输取 T4，可靠传输为零 | 非 INVITE 客户端收到最终响应后的状态保留 |
| **Timer L** | 64*T1 | INVITE 服务端事务在成功响应后进入的状态保留定时器，64*T1，用于等待 ACK 并吸收重传 |
| **Timer M** | 64*T1 | INVITE 客户端事务收到 2xx 后进入 Accepted 时的状态保留定时器，64*T1 |
| **Timer N** | 64*T1 | 订阅者发出 SUBSCRIBE 后等待 NOTIFY 的定时器，64*T1 |
| **T1** | 500 毫秒 | 基本时间单位，约 500ms；所有定时器由它派生 |
| **T2** | 4 秒 | 重传间隔上限，约 4s |
| **T4** | 5 秒 | 状态保留常用时长，约 5s |

附录 D 的取值可按状态机逐项核对：T1 默认 500 毫秒，是客户端与服务器事务之间往返时间的估计；T2 为 4 秒，是 non-INVITE 请求与 INVITE 响应的最大重传间隔；T4 为 5 秒，是消息在网络中滞留的最大时长。Timer A 初值 T1，仅用于不可靠传输上的 INVITE 请求重传；Timer B 为 64*T1，是 INVITE 事务超时，等于不可靠传输下发送七个请求所需的时间；Timer C 大于三分钟，是代理的 INVITE 事务超时，每收到一个 101 至 199 的临时响应都必须重置；Timer D 在不可靠传输下至少 32 秒、可靠传输下为 0，用于等待响应重传。Timer E 初值 T1，用于 non-INVITE 请求重传并以 T2 封顶；Timer F 为 64*T1 的 non-INVITE 事务超时；Timer G 初值 T1，用于 INVITE 响应重传；Timer H 为 64*T1，用于等待收到 ACK；Timer I 在不可靠传输取 T4、可靠传输取 0，用于等待 ACK 重传；Timer J 在不可靠传输取 64*T1、可靠传输取 0，用于等待 non-INVITE 请求重传；Timer K 在不可靠传输取 T4、可靠传输取 0，用于等待响应重传。后出的两处修正各引入一个定时器：Timer L 为 64*T1，让 INVITE 服务器事务在 Accepted 状态吸收 INVITE 重传并等待业务层的 ACK；Timer M 为 64*T1，让 INVITE 客户端事务在 Accepted 状态接收额外 2xx 与 2xx 重传。事件通知框架另用 Timer N，取值同为 64*T1，用于订阅者在发出 SUBSCRIBE 后等待第一封 NOTIFY；若收到表明不会生成 NOTIFY 的成功响应，必须取消该定时器。

## 附录E 典型报文逐行精解

**INVITE 初始请求**

```text
INVITE sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:alice@pc33.atlanta.example.com>
Content-Type: application/sdp
Content-Length: 0
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | 起始行给出方法与 Request-URI，SIP/2.0 是版本字段。 |
| 2 | Via 的 branch 以 z9hG4bK 开头，同一事务重传必须保持不变。 |
| 3 | From 带 UAC 生成的 tag，To 此时不带 tag。 |
| 4 | Call-ID + CSeq 构成事务与排序基础；Contact 给出直接可达地址。 |
| 5 | 核对时先分三类：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。 |

**200 OK 响应**

```text
SIP/2.0 200 OK
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 INVITE
Contact: <sip:bob@192.0.2.4>
Content-Type: application/sdp
Content-Length: 0
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | To tag 由 UAS 生成，是 dialog ID 的另一半。 |
| 2 | Via/From/Call-ID/CSeq 与请求对应，用于事务匹配。 |
| 3 | 2xx 的 Contact 成为对话远端目标，ACK/BYE 的 Request-URI 取它。 |
| 4 | UAS 需重传 2xx 直到收到 ACK。 |
| 5 | 报文中的示意值不具备规范效力；需要实现的是字段之间的生成、修改与匹配关系，而非这些字符串本身。 |

**ACK for 2xx**

```text
ACK sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKn8fh29
Max-Forwards: 70
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 ACK
Content-Length: 0
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | Request-URI 取 2xx 的 Contact，不是初始 AOR。 |
| 2 | branch 重新生成：2xx 的 ACK 是新的事务。 |
| 3 | CSeq 序号与 INVITE 相同，方法改为 ACK。 |
| 4 | To/From tag 已齐全，属于对话内请求。 |
| 5 | 报文中的示意值不具备规范效力；需要实现的是字段之间的生成、修改与匹配关系，而非这些字符串本身。 |

**REGISTER 绑定**

```text
REGISTER sip:registrar.example.com SIP/2.0
Via: SIP/2.0/UDP ua.example.com;branch=z9hG4bKreg01
Max-Forwards: 70
To: <sip:alice@example.com>
From: <sip:alice@example.com>;tag=regtag01
Call-ID: reg-8f3a@ua.example.com
CSeq: 1826 REGISTER
Contact: <sip:alice@192.0.2.4;expires=3600>
Expires: 3600
Content-Length: 0
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | To 是待注册的 AOR，Request-URI 指向 registrar 所在域。 |
| 2 | Contact 是设备可达地址，expires 给出有效期。 |
| 3 | 不带 Contact 的 REGISTER 是查询，不是注销。 |
| 4 | Contact: * + Expires: 0 才表示清空全部绑定。 |
| 5 | 逐行要点：起始行与 Via 决定去向；身份四要素决定匹配；Contact 与路由类字段决定后续请求送达位置；内容长度按字节决定消息边界。 |

**401 挑战与应答**

```text
SIP/2.0 401 Unauthorized
WWW-Authenticate: Digest realm="example.com", nonce="dcd98b7102", algorithm=SHA-256, qop="auth"

REGISTER sip:registrar.example.com SIP/2.0
CSeq: 1827 REGISTER
Authorization: Digest username="alice", realm="example.com", nonce="dcd98b7102", uri="sip:registrar.example.com", response="...", algorithm=SHA-256, qop=auth
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | 401 是挑战而非失败；算法按可协商 SHA-256。 |
| 2 | 重发请求 CSeq 递增，Call-ID 与 From tag 保持不变。 |
| 3 | Authorization 用于 401；407 要用 Proxy-Authorization。 |
| 4 | 多挑战时的 UAC 选择规则。 |
| 5 | 逐行要点：起始行与 Via 决定去向；身份四要素决定匹配；Contact 与路由类字段决定后续请求送达位置；内容长度按字节决定消息边界。 |

**CANCEL 与 487**

```text
CANCEL sip:bob@biloxi.example.com SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bK776asdhds
To: Bob <sip:bob@biloxi.example.com>
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 314159 CANCEL
Content-Length: 0

SIP/2.0 487 Request Terminated
CSeq: 314159 INVITE
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | CANCEL 与待取消请求共享 Call-ID、CSeq 数值、From tag 与顶层 Via 关联信息。 |
| 2 | CANCEL 自身是独立事务，回 200 OK；被取消的 INVITE 回 487。 |
| 3 | 若 2xx 已到达，取消失败，应 ACK 后 BYE。 |
| 4 | 487 是正常收尾，不得当成网络错误重试 INVITE。 |
| 5 | 报文中的示意值不具备规范效力；需要实现的是字段之间的生成、修改与匹配关系，而非这些字符串本身。 |

**BYE 终止对话**

```text
BYE sip:bob@192.0.2.4 SIP/2.0
Via: SIP/2.0/UDP pc33.atlanta.example.com;branch=z9hG4bKbye01
To: Bob <sip:bob@biloxi.example.com>;tag=a6c85cf
From: Alice <sip:alice@atlanta.example.com>;tag=1928301774
Call-ID: a84b4c76e66710@pc33.atlanta.example.com
CSeq: 315231 BYE
Content-Length: 0
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | Request-URI 取对话远端目标，不是初始 AOR。 |
| 2 | BYE 不需要 ACK，是非 INVITE 事务。 |
| 3 | UAS 回 200 OK 后释放对话；后续该对话内请求可回 481。 |
| 4 | 未接通时用 CANCEL，已接通时用 BYE。 |
| 5 | 逐行要点：起始行与 Via 决定去向；身份四要素决定匹配；Contact 与路由类字段决定后续请求送达位置；内容长度按字节决定消息边界。 |

**SUBSCRIBE / NOTIFY**

```text
SUBSCRIBE sip:alice@example.com SIP/2.0
Event: dialog
Expires: 3600
CSeq: 1 SUBSCRIBE
Contact: <sip:subscriber@192.0.2.8>

SIP/2.0 200 OK
Expires: 3600

NOTIFY sip:subscriber@192.0.2.8 SIP/2.0
Event: dialog
Subscription-State: active;expires=3600
Content-Type: application/dialog-info+xml
Content-Length: 0
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | Event 标识事件包，Expires 控制订阅时长。 |
| 2 | 通知者确认订阅后立即发 NOTIFY，订阅者须准备在 SUBSCRIBE 的 200 之前收到；202 已弃用。 |
| 3 | Subscription-State 报告 active/pending/terminated 与 reason。 |
| 4 | Expires: 0 或 terminated 通知结束订阅。 |
| 5 | 报文中的示意值不具备规范效力；需要实现的是字段之间的生成、修改与匹配关系，而非这些字符串本身。 |

**3xx 重定向**

```text
SIP/2.0 302 Moved Temporarily
Contact: <sip:bob@192.0.2.77;transport=tcp>
CSeq: 314159 INVITE
Content-Length: 0
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | 3xx 由重定向服务器给出新目标，自己不转发请求。 |
| 2 | UAC 从 Contact 选择目标重新构造请求，并限制递归。 |
| 3 | Request-URI 不被代理静默改写，而是通过 3xx 告知上游。 |
| 4 | 重定向要防环：记录已尝试目标集合。 |
| 5 | 报文中的示意值不具备规范效力；需要实现的是字段之间的生成、修改与匹配关系，而非这些字符串本身。 |

**multipart 消息体**

```text
Content-Type: multipart/mixed; boundary=boundary42
Content-Length: <按字节计算>

--boundary42
Content-Type: application/sdp
Content-Disposition: session
（会话描述）

--boundary42
Content-Type: application/octet-stream
Content-Transfer-Encoding: base64
Content-Disposition: icon;handling=optional
（编码后的二进制数据）
--boundary42--
```

| 序号 | 核对要点 |
| --- | --- |
| 1 | SIP 头字段与 MIME 头是两套命名空间。 |
| 2 | 二进制体需传输编码。 |
| 3 | handling=optional 表示看不懂可安全跳过该部分。 |
| 4 | Content-Length 必须按字节计算，否则长连接会分帧错位。 |
| 5 | 核对时先分三类：起始行给出方法与目标，Via 与身份字段给出匹配键，Contact 与路由字段给出后续请求的送达位置。 |

把 22 篇规范逐篇与规范原文对照后，有三类结论需要读者记住。第一类是旧表述被整体推翻：二进制体不再需要 base64 编码而是按 8 位二进制直接传送；目标刷新不是原子操作，错误响应下远端目标也可能已经更新；202 响应在事件通知框架中已弃用；SIPS 的最后一跳例外已废止；TLS 1.0 与 1.1 不得协商。第二类是旧表述被收紧：non-INVITE 的临时响应从「不应发」变成「不得发非 100 的」，且 100 须待 Timer E 达到 T2 之后再发；2xx 之后事务状态不再立即销毁而是进入 Accepted；游离响应从「必须无状态转发」变成「不得转发」；摘要算法从单一 MD5 扩展为 SHA-256 与 SHA-512-256 且强制 qop。第三类是原来只给了结论、现在补齐了判据：分叉代理必须做环路检测并以 Max-Breadth 限制并发扇出，额度不足回 440；域证书须按 SIP AUS 的域与 subjectAltName 整名匹配；刷新订阅的失败响应须按完整错误码集合判定订阅终止；目标刷新须区分本地目标与远端目标，并优先用请求而非响应来刷新本地目标。这三类结论已分别落入正文对应知识点单元、本章的现行规则逐条精讲与核查清单。
