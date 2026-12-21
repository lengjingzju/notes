# Markdown 使用笔记

- **作者**：冷静
- **日期**：2026-12-21
- **版本**：v0.0.3
- **链接**：https://github.com/lengjingzju/notes

> 本文系统整理 Markdown 的写作语法、扩展能力与工具链配置，覆盖 CommonMark / GFM 基础语法、Mermaid 图表、LaTeX 数学公式，以及 mdbook、Markdown Preview Enhanced / crossnote 与 Typora 三套工具链的落地方式。全文按「语法规范 → 基础语法 → 图表与公式 → 工具链」组织，章节统一编号，同类写法集中说明，避免重复。
> 文中示例一律以「语法 / 效果」成对出现：**语法** 用四反引号 `markdown` 围栏展示可直接复制的源码，**效果** 由渲染器实际渲染；独立的配置原文与脚本则使用带语言标记的围栏便于高亮。所有语法均以中文说明其结构、关键字与适用边界。

## 目录

[TOC]

## 1. 概述

### 1.1 编写与构建工具

| 工具 | 定位 | 说明 |
| --- | --- | --- |
| [VS Code](https://code.visualstudio.com/) + [Markdown Preview Enhanced](https://shd101wyy.github.io/markdown-preview-enhanced/#/zh-cn/) | 推荐编辑器，缩略词 MPE | 预览即所得，支持图表、公式、幻灯片、文件导入、Code Chunk 与多种导出 |
| [crossnote](https://github.com/shd101wyy/crossnote) | 命令行引擎 | 驱动 VS Code 版 MPE，可脱离编辑器批量生成 HTML / PDF / EPUB |
| [Typora](https://typora.io/) | 所见即所得编辑器 | 上手快，图表与公式需在设置中开启，目前版本收费 |
| [mdbook](https://rust-lang.github.io/mdBook/) | 书籍构建工具 | 以 `SUMMARY.md` 组织章节，通过预处理器扩展公式、图表、目录与提示框 |

Markdown Preview Enhanced (MPE) 是面向 VS Code 的开源插件，采用 University of Illinois/NCSA Open Source License 发布，目标是提供流畅的 Markdown 写作体验；其 VS Code 版本由 crossnote 驱动。官方中文文档见 <https://shd101wyy.github.io/markdown-preview-enhanced/#/zh-cn/>，本文第 8 章按官方文档整理其常用能力。

不同编辑器一般支持基本语法，扩展语法则各不相同。本文所记录的语法，上述工具大多支持；仅某一工具支持的写法会单独注明。

### 1.2 基本知识

* 文本内容存储在扩展名为 `.md` 的纯文本文件中
* Markdown 有专有语法，也可以混用 HTML，例如 [HTML 表格](#29-html-表格语法)
* 注释使用 `<!-- 单行或多行注释 -->`，不会出现在渲染结果中；写在代码块中则原样显示
* 转义字符
    * 要显示原本用于格式化的字符，在字符前加反斜杠 `\`
    * CommonMark 允许反斜杠转义全部 ASCII 标点，下表列出完整集合，常用子集已涵盖其中

**语法**

````markdown
<!-- 单行注释 -->

<!--
  多行注释
  常用于隐藏 Mermaid 源码或导入指令
-->
\*这不是斜体\*   \# 这不是标题   \$ 不是公式定界符
````

**效果**

\*这不是斜体\*   \# 这不是标题   \$ 不是公式定界符

完整的可转义 ASCII 标点如下。反斜杠只对表中字符有效；行尾反斜杠表示硬换行，不要与转义混用。

| | | | | | | | | | | |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `\` | `` ` `` | `*` | `_` | `{` | `}` | `[` | `]` | `(` | `)` | `#` |
| `+` | `-` | `.` | `!` | `>` | `~` | `^` | `$` | `=` | `\|` | `:` |

`&` 与 `<` 可直接使用，无需写成 `&amp;` / `&lt;`；表格单元格内显示竖线用 `\|` 或 `&#124;`，代码块内无需转义。

### 1.3 语法规范分层

Markdown 没有单一「官方标准」。判断一条写法能否跨平台，先分清它出自哪一层。

| 层级 | 包含内容 | 性质 |
| --- | --- | --- |
| Gruber Markdown（2004） | 段落、标题、引用、列表、缩进代码块、分隔线、链接、图片、强调、行内代码 | 原始语法，无表格、无围栏代码块 |
| [CommonMark 0.31](https://commonmark.org/) | 消除原始语法歧义，增加围栏代码块、反斜杠硬换行等 | 规范定义，仍不含表格、删除线、任务列表、脚注 |
| [GFM 0.29-gfm](https://github.github.com/gfm/) | 表格、删除线、任务列表、裸 URL 自动链接、HTML 过滤五项扩展 | 规范定义 |
| 平台层 | 脚注 `[^1]`、`> [!NOTE]` 提示块、数学公式、Mermaid 围栏 | GitHub 等网站层能力，未写入 GFM 规范正文 |
| 编辑器 / 插件层 | `[TOC]`、`==高亮==`、定义列表、上下标、`{#id}`、`@import`、Code Chunk、include 指令 | 由具体工具提供，换工具即失效 |

GitHub 能渲染脚注和 `> [!NOTE]`，不代表 `cmark-gfm` 等解析库默认支持；mdbook 能渲染脚注，是因为 pulldown-cmark 自带 footnotes 扩展。

### 1.4 三工具能力对照

表中：✅ 默认支持；🔌 需配置或安装插件；❌ 不支持；⚠️ 有限制；? 未验证或依版本而定。

| 语法 / 能力 | 层级 | mdbook | MPE / crossnote | Typora |
| --- | --- | --- | --- | --- |
| 标题、段落、引用、列表、分隔线 | CommonMark | ✅ | ✅ | ✅ |
| 围栏代码块、行内代码、硬换行 | CommonMark | ✅ | ✅ | ✅ |
| 表格、删除线、任务列表、裸 URL | GFM | ✅ | ✅ | ✅ |
| 脚注 | 平台 / 编辑器扩展 | ✅ pulldown-cmark | ✅ | ✅ |
| 标题自定义 ID `## x {#id}` | Markdown Extra | ✅ | ✅ | ? |
| 定义列表 | Markdown Extra | ❌ | ✅ | ❌ |
| `==高亮==` | 编辑器扩展 | ❌ 用 `<mark>` | ✅ | 🔌 需勾选 |
| `^上标^` / `~下标~` | 编辑器扩展 | ❌ 用 `<sup>` / `<sub>` | ✅ | 🔌 需勾选 |
| `[TOC]` | 编辑器扩展 | 🔌 mdbook-toc | ✅ 仅预览 | ✅ 写回源文件 |
| `@import "[TOC]" {cmd="toc"}` | MPE 私有 | ❌ 当注释忽略 | ✅ | ❌ 当注释忽略 |
| YAML front matter | Jekyll / Pandoc | ⚠️ 按正文输出 | ✅ | ✅ |
| Emoji 简写 `:smile:` | 平台扩展 | 🔌 需插件 | ✅ | ✅ |
| `> [!NOTE]` 提示块 | GitHub Alerts | 🔌 mdbook-admonish | ✅ | ⚠️ 普通引用块 |
| 原始 HTML 块 / `<br>` | CommonMark | ✅ | ✅ | ✅ |
| include 系列指令 | mdbook 内置 | ✅ | ❌ | ❌ |
| `@import` 文件导入 | MPE 私有 | ❌ | ✅ | ❌ |
| Code Chunk `{cmd=...}` | MPE 私有 | ❌ | 🔌 需开脚本执行 | ❌ |
| Mermaid | 平台 / 插件扩展 | 🔌 mdbook-mermaid | ✅ | 🔌 需勾选「图表」 |
| 数学公式 | 平台 / 插件扩展 | 🔌 mdbook-katex | ✅ KaTeX ⇄ MathJax | 🔌 内联公式需勾选 |
| 幻灯片、PlantUML / WaveDrom / Vega / D2 | MPE 私有 | ❌ | ✅ | ❌ |
| 全书导航与搜索 | 工具能力 | ✅ `SUMMARY.md` | ⚠️ 侧栏目录 | ⚠️ 侧栏大纲 |
| PDF / EPUB / DOCX 导出 | 工具能力 | 🔌 外部后端 | ✅ | ✅ |

### 1.5 本工程构建链

同一份源文件在本工程有两条构建链：mdbook 走 `book.toml` 的预处理器链，crossnote 走 `src/md_auto_gen.sh` 的导出脚本。完整配置分别见 [7.4 配置 book.toml](#74-配置-booktoml) 与 [8.7.7 crossnote 导出脚本](#877-crossnote-导出脚本)，此处只说明交集与门禁：

* 正文收敛到 CommonMark + GFM，行内样式用 HTML 兜底
* 公式统一用 `$` / `$$`，由 mdbook-katex 在构建期预渲染
* 图表用 Mermaid 基础图与传统节点写法，页面由 `assets/mermaid-init.js` 渲染并提供「显示代码 / 下载 SVG / 复制」按钮
* `book.toml` 中 `mathjax-support = false`，因此 MathJax 定界符只在 crossnote / Typora 生效
* mdbook 保持公式构建门禁，CI 执行 `mdbook build`；Mermaid 用 `mmdc` 固定版本批量渲染校验
* front matter、`@import`、Code Chunk、`{cmd=...}` 等私有语法不写入主干，交付前固化为图片或标准写法

### 1.6 文档约定

* 标注 **语法** 的段落一律用 `四反引号 markdown` 围栏展示源码，不使用缩进代码块；标注 **效果** 的段落按 Markdown 规则实际渲染
* 要展示「本身带三反引号」的代码，外层必须用四个反引号，否则内层围栏会提前闭合，把语法显示成效果
* `[TOC]`、`@import`、include 指令、`admonish` 围栏、`$...$` 等会被工具直接消费的写法，演示时一律放进代码块；include 指令还须在左花括号前加反斜杠转义，详见 [7.6 文件包含指令](#76-文件包含指令)
* 凡带「扩展语法」标注的写法，均非 CommonMark / GFM 规范内容
* 标题、段落、代码块、表格、列表前后各留一个空行；段落之间留一个空行，不要用空格缩进段落
* 独立的配置原文与脚本用带语言标记的围栏，以便语法高亮

### 1.7 目录生成

任意位置放置 `[TOC]` 会根据标题显示目录；任意位置放置下列指令，保存时会根据标题插入目录文本（mdbook 不支持该指令）。

**语法**

````markdown
<!-- @import "[TOC]" {cmd="toc" depthFrom=2 depthTo=3 orderedList=false} -->
````

**效果**

保存后 MPE 按 2–3 级标题把目录链接写回光标处，源文件出现可点击的目录文本；mdbook 与 Typora 把这一行当作 HTML 注释，既不显示文字，也不会触发导入。

三种工具的目录行为并不等价：

| 工具 | 行为 |
| --- | --- |
| mdbook | 由 `mdbook-toc` 预处理器把 `[TOC]` 替换为页内目录，`max-level` 控制深度；全书导航另由 `src/SUMMARY.md` 生成 |
| MPE / crossnote | `[TOC]` 只在预览与导出时显示，不改写源文件；`@import` 指令会把目录写回源文件，保存时自动更新 |
| Typora | 会把生成的目录写回源文件 |

MPE 的目录指令支持 `orderedList`、`depthFrom`、`depthTo`、`ignoreLink`、`tab` 等参数；标题后追加 `{ignore=true}` 可将其排除在目录外，front matter 中的 `toc` 段可统一设置 `depth_from` / `depth_to` / `ordered`。跨工具定稿时，建议用 HTML 注释包裹 MPE 的导入指令：该写法在 mdbook 与 Typora 中只是注释，不会显示成文字目录，也不会误触发。

**语法**

````markdown
---
toc:
  depth_from: 1
  depth_to: 6
  ordered: false
---
````

**效果**

预览与导出时按 1–6 级标题生成目录，默认无序列表、条目带跳转链接；源文件不会被改写。

## 2. 块级语法

块级元素独占若干行，前后应留空行。本章按标题、段落、换行、分隔线、引用、代码、列表、表格的顺序集中说明。

### 2.1 标题语法

* 标题（Heading）使用 `#` 开头，有几个 `#` 就是几级标题
* 请用一个空格将 `#` 和标题隔开；标题上下各留一个空行
* 可选语法：文本下方添加任意数量的 `===` 标识一级标题，`---` 标识二级标题（Setext 写法）
* 标题背后可自定义 ID 与类名：`## 标题 {#id .class1 .class2}`

**语法**

````markdown
# 一级标题
## 二级标题
### 三级标题
#### 四级标题
##### 五级标题
###### 六级标题
````

**效果**

六个 `#` 依次渲染为 h1–h6，级别递减；此处不实际写出这些标题，以免污染全文目录与层级。

**语法**（Setext 写法）

````markdown
一级标题（Setext）
===

二级标题（Setext）
---
````

**效果**

为避免示例标题污染全文目录与层级，此处用元素名说明渲染结果，不在正文实际渲染 Setext 标题。Setext 只支持一级与二级；`---` 同时是分隔线、YAML front matter 边界和文档分页符，紧跟在文字后面时会被解析成标题，正式文档建议统一用 `#` 写法。

### 2.2 段落语法

* 要创建段落，请使用空白行将一行或多行文本分隔（mdbook 需要两行空行）
* 不要用空格符或制表符缩进段落，缩进是无效的
* 缩进 4 个空格或 1 个 Tab 会把段落变成代码块，这是段落「缩进无效」的真正原因
* 标题、段落、代码块、表格、列表前后各留一个空行；列表、引用、代码块结束后再空一行，否则后续文字会被并入上一个块
* 不要用 `<br>` 或连续空行去「撑」段落间距

### 2.3 换行语法

单个回车是软换行，渲染为空格或换行（依实现）；硬换行有三种写法：行尾两个空格、行尾反斜杠、HTML 的 `<br>`。

**语法**

````markdown
第一行
第二行（行尾两个空格）

第一行\
第二行（行尾反斜杠）

第一行<br>第二行
````

**效果**

第一行
第二行（行尾两个空格）

第一行\
第二行（行尾反斜杠）

第一行<br>第二行

Typora 中 `Shift+Enter` 生成硬换行，直接 `Enter` 生成新段落；导出时对软换行的处理跟随「导出 → 换行符」设置，默认忽略，与 GitHub / mdbook 一致。

### 2.4 分隔线语法

单独一行使用至少 3 个星号 `***`、连接号 `---`（建议使用）或下划线 `___`，上下留出空行，三种写法渲染结果相同。

**语法**

````markdown
***

---

___
````

**效果**

***

---

___

### 2.5 引用语法与提示块

* 引用使用大于号 `>` 开头
* 块引用可以包含多个段落，段落之间的空白行也需要添加 `>` 符号；同一段落内嵌套元素的效果会延续
* 块引用可以嵌套，在要嵌套的段落前添加 `>>`
* 块引用可以嵌套其他元素，但并非所有元素都可以使用

**语法**

````markdown
> 我是引用段落1
> * 列表
> 没有向右箭头我还在这里
>
> 我是引用段落2
>> 我是段落2嵌套引用
>
> 我是引用段落3
````

**效果**

> 我是引用段落1
> * 列表
> 没有向右箭头我还在这里
>
> 我是引用段落2
>> 我是段落2嵌套引用
>
> 我是引用段落3

GitHub 于 2023 年上线 `> [!NOTE]`、`> [!TIP]`、`> [!IMPORTANT]`、`> [!WARNING]`、`> [!CAUTION]` 告警块，属于网站层特性，不在 GFM 规范内；本工程 mdbook 用的是另一套 `admonish` 围栏写法，详见 [7.5 提示框 admonish](#75-提示框-admonish)；MPE / crossnote 也支持，Typora 把它当作普通引用块渲染。

**语法**

````markdown
> [!NOTE]
> 这是 GitHub Alerts 写法的提示块。
````

**效果**

> [!NOTE]
> 这是 GitHub Alerts 写法的提示块。

隐藏内容用 HTML 的 `<details>`；它也是基础章节给出的「渲染不佳时用图片引用 + 隐藏源码」兜底手段。Typora 是折叠隐藏，其他是不显示。

**语法**

````markdown
<details style="display:none">
<summary></summary>
要隐藏的内容
</details>
````

**效果**

<details style="display:none">
<summary></summary>
要隐藏的内容
</details>

### 2.6 代码语法

* 代码块内的 Markdown 语法一律不解析，这是显示语法原文最常用的手段
* 行内代码用单反引号（TAB键上面）包裹；行内代码内容含反引号时，可以用双反引号包裹，例如 ``a ` b``
* 多行代码块用三反引号围栏，并可加上代码类型（如 `c` / `json` / `html`）启用语法高亮
    * 多行代码块也可以不用三反引号围栏，而是将代码块增加一个层次的缩进代表代码块
    * 要原样显示一个带三反引号的围栏，外层必须用四个反引号，否则内层围栏会提前闭合
    * 围栏标记顶格写，前后留空行；带缩进的 `mermaid` 围栏在部分平台不渲染
        * 列表下可以在当前列表层次增加一个层次缩进并使用三反引号围栏，代表是列表下的代码块

**语法**

````markdown
```json
{
    "firstName": "Leng",
    "lastName": "Jing",
    "age": 34
}
```

```c
#include <stdio.h>
int main (void)
{
    printf("Hello World!");
    return 0;
}
```
````

**效果**

```json
{
    "firstName": "Leng",
    "lastName": "Jing",
    "age": 34
}
```

```c
#include <stdio.h>
int main (void)
{
    printf("Hello World!");
    return 0;
}
```

* MPE / crossnote 还支持围栏属性：`{.class1 .class2}` 指定类名，`.line-numbers` 显示行号，`{highlight=10}`、`{highlight=10-20}`、`{highlight=[1-10,15,20-22]}` 高亮指定行。Typora 可设置全局显示行号。

**语法**

````markdown
```javascript {.line-numbers} {highlight=2}
function add(x, y) {
  return x + y;
}
```
````

**效果**

```javascript {.line-numbers} {highlight=2}
function add(x, y) {
  return x + y;
}
```

* MPE / crossnote 可执行代码块（Code Chunk）在围栏语言标记后追加 `{cmd=true}` 形式的属性，会运行代码并把结果回写源文件。本工程 `md_auto_gen.sh` 已开启 `enableScriptExecution: true`；该开关默认关闭，打开后恶意 Markdown 可执行任意程序，主干文档不要使用。完整选项见 [8.4 Code Chunk](#84-code-chunk)。

**语法**

````markdown
```python3 {cmd=true}
def add(x, y):
    return x + y
print('3 + 4 = %d' % (add(3, 4)))
```
````

**效果**

```python3 {cmd=true}
def add(x, y):
    return x + y
print('3 + 4 = %d' % (add(3, 4)))
```

### 2.7 列表语法

#### 2.7.1 有序列表

* 使用 `n. ` 开头，例如 `1. ` `2. `；CommonMark 也接受 `n) `
* 请用一个空格将 `n.` 和内容隔开；同一层级不要混用符号
* 即使写的编号不连续，渲染引擎会自动连续编号，例如都写1，列表编号也是 `1. / 2. / 3. ...`
* 次级列表至少使用 4 个空格缩进，次级列表也可以是无序列表

**语法**

````markdown
1. First item
    1. First item sub1
2. Second item
3. Third item
````

**效果**

1. First item
    1. First item sub1
2. Second item
3. Third item

#### 2.7.2 无序列表

* 使用 `* ` 或 `- ` 或 `+ ` 开头，注意不要混用
* 请用一个空格将符号和内容隔开；次级列表至少使用 2 个空格缩进

**语法**

````markdown
* First item
    * First item sub1
* Second item
* Third item
````

**效果**

* First item
    * First item sub1
* Second item
* Third item

#### 2.7.3 在列表中嵌套其他元素

要在保留列表连续性的同时添加段落、图片、引用、代码、表格或次级列表，可将该元素缩进 2（或 4）个空格或一个制表符。

**语法**

````markdown
* First item
  附加段落
* Second item
  > 附加引用
* Third item
  | 符号 | 代码 | 描述 |
  |----|----|----|
  | $ ( x ) $ | `$ ( x ) $` | 小括号 |
  | $ [ x ] $ | `$ [ x ] $` | 中括号 |
  | $ \{ x \} $ | `$ \{ x \} $` | 大括号 |
````

**效果**

* First item
    附加段落
* Second item
    > 附加引用
* Third item
    | 符号 | 代码 | 描述 |
    |----|----|----|
    | $ ( x ) $ | `$ ( x ) $` | 小括号 |
    | $ [ x ] $ | `$ [ x ] $` | 中括号 |
    | $ \{ x \} $ | `$ \{ x \} $` | 大括号 |

#### 2.7.4 定义列表

* 定义列表(mdbook、Typora不支持)
    * 要创建定义列表，请在第一行上键入术语，在下一行键入一个冒号后跟一个空格和定义 `: 定义`

**语法**

````markdown
功能A
  : 定义
  : 作用
  : 适用场景
  : 其他说明
````

**效果**

功能A
  : 定义
  : 作用
  : 适用场景
  : 其他说明

定义列表来自 PHP Markdown Extra，不属于 CommonMark / GFM；投 GitHub 时建议改成两列表格。

#### 2.7.5 任务列表

已完成语法 `- [x] 任务信息`，未完成语法 `- [ ] 任务信息`。任务列表属于 GFM 规范扩展，三工具默认支持；mdbook 渲染为不可交互的复选框，GitHub Issues 中可点选。

**语法**

````markdown
- [x] 已完成任务
- [ ] 未完成任务
    - [ ] 子任务
````

**效果**

- [x] 已完成任务
- [ ] 未完成任务
    - [ ] 子任务

### 2.8 表格语法

* 第一行是表头，第二行是格式说明（分割线），第三行及之后都是数据
* 格式说明用任意个 `-` 代表一列，用 `|` 分隔每列；分隔线至少 3 个 `-`
* 连接符左侧 / 右侧 / 两侧添加冒号 `:`，分别表示左对齐 / 右对齐 / 居中对齐，默认左对齐
* 单元格内显示竖线用表格 HTML 字符代码 `&#124;` 或 `\|`（代码块内不需要转义），换行用 `<br>`
* 表格单元格内不能放块级元素；跨行列、垂直对齐、背景色请用 [2.9 HTML 表格语法](#29-html-表格语法)
* 可以使用 `标题名称<div style="width:600px;">` 指定列宽；该写法属于非标准 HTML 技巧，依赖宿主透传 HTML

**语法**

````markdown
| Title1 | Title2 | Title3 |
| --- | --- | --- |
| aa | bb | cc |

| 左对齐 | 右对齐 | 居中对齐<div style="width:600px;"> |
| :-- | --: | :-: |
| aa | bb | cc |
| aaaa | bbbb | cccc |
| aaaaaa | bbbbbb | cccccc |
````

**效果**

| Title1 | Title2 | Title3 |
| --- | --- | --- |
| aa | bb | cc |

| 左对齐 | 右对齐 | 居中对齐<div style="width:600px;"> |
| :-- | --: | :-: |
| aa | bb | cc |
| aaaa | bbbb | cccc |
| aaaaaa | bbbbbb | cccccc |

### 2.9 HTML 表格语法

Markdown也可以使用 [HTML 表格](https://developer.mozilla.org/zh-CN/docs/Web/HTML/Element/table)

* 必要元素
    * HTML 表格由 `<table>` 标签来定义，可用 `border="1"` 设置外框线的宽度
    * 每个表格均有若干行由 `<tr>` 标签定义，tr 是 table row 的缩写，表示表格的一行
    * 表格可以包含标题行由 `<th>` 标签定义，th 是 table header的缩写，表示表格的表头单元格
    * 表格的含内容行由 `<td>` 标签定义，td 是 table data 的缩写，表示表格的数据单元格
* 其它元素
    * `<thead>` 表格的页眉
    * `<tbody>` 表格的主体
    * `<tfoot>` 表格的页脚
* 修饰表格
    * 表格可以跨行跨列
        * `colspan="2"` 表示跨两列
        * `rowspan="2"`表示跨两行
    * 可指定对齐方式
        * `align="center"` 水平对齐方式(参数有left、center、right)
        * `valign="middle"`  垂直对齐方式(参数有top、middle、bottom)
    * 可指定宽高度
        * `width="500"`   单元格的宽度，设置后对当前一列的单元格都有影响
        * `height="100"`  单元格的高度，设置后对当前一行的单元格都有影响
    * 可指定颜色
        * `bgcolor="#ffff00"`  背景色

**语法**

````markdown
```html
<table border="1">
<thead>
<tr>
  <th>列标题1</th>
  <th>列标题2</th>
  <th>列标题3</th>
</tr>
</thead>
<tbody>
<tr>
  <td>行1，列1</td>
  <td>行1，列2</td>
  <td>行1，列3</td>
</tr>
<tr>
  <td>行2，列1</td>
  <td colspan="2" align="center">行2，列2、3</td>
</tr>
<tr>
  <td rowspan="2">行3、4，列1</td>
  <td>行3，列2</td>
  <td>行3，列3</td>
</tr>
<tr>
  <td>行4，列2</td>
  <td>行4，列3</td>
</tr>
<tr>
  <td>行5，列1</td>
  <td>行5，列2</td>
  <td><ul><li>A</li><li>B</li><li>C</li></ul></td>
</tr>
</tbody>
</table>
```
````

**效果**

<table border="1">
<thead>
<tr>
  <th>列标题1</th>
  <th>列标题2</th>
  <th>列标题3</th>
</tr>
</thead>
<tbody>
<tr>
  <td>行1，列1</td>
  <td>行1，列2</td>
  <td>行1，列3</td>
</tr>
<tr>
  <td>行2，列1</td>
  <td colspan="2" align="center">行2，列2、3</td>
</tr>
<tr>
  <td rowspan="2">行3、4，列1</td>
  <td>行3，列2</td>
  <td>行3，列3</td>
</tr>
<tr>
  <td>行4，列2</td>
  <td>行4，列3</td>
</tr>
<tr>
  <td>行5，列1</td>
  <td>行5，列2</td>
  <td><ul><li>A</li><li>B</li><li>C</li></ul></td>
</tr>
</tbody>
</table>

## 3. 行内语法

行内元素作用于一行文字内部，可嵌套使用；涉及工具差异的写法，统一在本章给出兜底方案。

### 3.1 强调语法

* 斜体：前后各加 1 个星号 `*`
* 粗体：前后各加 2 个星号 `**`
* 粗斜体：前后各加 3 个星号 `***`
* 也可用下划线 `_` 代替星号，但不建议使用，因为不同渲染器处理不同
* 删除线（扩展语法）：前后各加 2 个波浪号 `~~`
* 高亮（扩展语法，mdbook 不支持）：前后各加 2 个等号 `==`
* 上标（扩展语法）：单词或短语前后各加 1 个异或号 `^`
* 下标（扩展语法）：单词或短语前后各加 1 个波浪号 `~`

**语法**

````markdown
*我是斜体* **我是粗体** ***我是粗斜体*** ~~我被删除了~~ ==我高亮了== 上标x^n^ 下标 H~2~O
````

**效果**

*我是斜体* **我是粗体** ***我是粗斜体*** ~~我被删除了~~ ==我高亮了== 上标x^n^ 下标 H~2~O

* mdbook 的兜底写法是内联 HTML：

**语法**

````markdown
上标x<sup>n</sup> 下标H<sub>2</sub>O  <mark>高亮</mark>
````

**效果**

上标x<sup>n</sup> 下标H<sub>2</sub>O  <mark>高亮</mark>

| 写法 | mdbook | MPE / crossnote | Typora |
| --- | --- | --- | --- |
| `==高亮==` | ❌ 原样输出 | ✅（`enableCriticMarkupSyntax` 开启后亦支持 CriticMarkup） | 🔌 需勾选扩展语法 |
| `^上标^` / `~下标~` | ❌ 原样输出 | ✅ | 🔌 需勾选扩展语法 |
| `<mark>` / `<sup>` / `<sub>` | ✅ | ✅ | ✅ |

### 3.2 链接语法

#### 3.2.1 图片与超链接

* 图片语法：`![图片alt](图片路径 "可选的图片title")`
* 超链接语法：`[超链接显示名](超链接地址 "可选的超链接title")`
* 可选的 title 放在圆括号中链接地址后面，与地址之间以空格分隔，鼠标悬停时显示
* 链接文本也可以是图片路径；直接显示图片标题要单独书写，可用 HTML，例如 `<center><b><font size="5">加粗加大标题</font></b></center>`

**语法**

````markdown
[必应搜索](https://www.bing.com "可以替代百度")
````

**效果**

[必应搜索](https://www.bing.com "可以替代百度")

#### 3.2.2 自动链接

| 写法 | 层级 | 说明 |
| --- | --- | --- |
| `<https://www.bing.com>` | CommonMark | 尖括号自动链接 |
| `<lengjingzju@163.com>` | CommonMark | 邮箱自动链接 |
| `https://www.bing.com` | GFM 扩展 | 裸 URL 自动成链，mdbook不支持 |
| `www.example.com`、`mailto:` | GFM 扩展 | 同上 |

**语法**

````markdown
<https://www.bing.com> <lengjingzju@163.com> https://www.bing.com lengjingzju@163.com
````

**效果**

<https://www.bing.com> <lengjingzju@163.com> https://www.bing.com lengjingzju@163.com

### 3.3 引用式链接

引用式写法分两部分：与文本保持内联的部分，以及存储在文件中其他位置的定义部分。（Typora会显示第2部分内容，其他编辑器不会）

* 引用图片链接
    * 引用图片链接分为两部分：与文本保持内联的部分以及存储在文件中其他位置的部分
    * 第1部分语法：`![图片alt][图片的标签]`
    * 第2部分语法：`[图片的标签]: 图片路径 "可选的图片title"`

* 引用超链接
    * 引用超链接(参考样式链接)分为两部分：与文本保持内联的部分以及存储在文件中其他位置的部分
    * 第1部分语法：`[链接的文本][链接的标签]`，标签不区分大小写，可以包含字母，数字，空格或标点符号
    * 第2部分语法：`[链接的标签]: 链接的URL "链接的可选标题"`
        * 链接的URL，可以选择将其括在尖括号中
        * 链接的可选标题，可以将其括在双引号，单引号或小括号中

**语法**

````markdown
[必应搜索][bing]

[bing]: https://www.bing.com "可以替代百度"
````

**效果**

[必应搜索][bing]

[bing]: https://www.bing.com "可以替代百度"

### 3.4 脚注

创建脚注时，带有脚注的上标数字会出现在添加脚注参考的位置，单击可跳至页面底部的脚注内容（Typora不在底部，而是书写脚注位置）。脚注语法 `[^标签]`，标签可以是数字或单词，但不能包含空格或制表符；脚注内容语法 `[^标签]: 内容文本`；注意编号有顺序。

**语法**

````markdown
markdown[^1]

[^1]: Markdown是一种轻量级标记语言，排版语法简洁，让人们更多地关注内容本身而非排版。它使用易读易写的纯文本格式编写文档，可与HTML混编，可导出 HTML、PDF 以及本身的 .md 格式的文件。
````

**效果**

markdown[^1]

[^1]: Markdown是一种轻量级标记语言，排版语法简洁，让人们更多地关注内容本身而非排版。它使用易读易写的纯文本格式编写文档，可与HTML混编，可导出 HTML、PDF 以及本身的 .md 格式的文件。

### 3.5 标签跳转

* 标签跳转（Typora 需要 CTRL+左键点击）
    * 定义跳转ID的语法
        * 可以直接使用标题名作为跳转ID
        * 标题背后可以自定义ID，语法： `# 标题名字 {#跳转id}`
    * 跳转到本文件的指定ID的语法：`[名称](#跳转id)`
        * 跳转到指定ID的ID中含有的一些字符需要替换（不同边界工具可能不一样）
            * 替换成小写：大写字母替换成相应的小写字母
            * 替换成横线 `-`：空格，TAB
            * 删除该字符：所有英文标点和特殊字符
        * 可使用html语法`<a href="#跳转id">名称</a>`
    * 跳转到指定文件的指定ID的语法：`[名称](文件路径#跳转id)`

**语法**

````markdown
[点击](#1-概述) 跳转到 `1. 概述`
````

**效果**

[点击](#1-概述) 跳转到 `1. 概述`

### 3.6 内联 HTML 与显示格式

Markdown 可以直接使用 HTML 设置字体、颜色、尺寸与对齐方式。`<font>` / `<center>` 属于 HTML 兜底写法，三工具都透传，但 GFM 会过滤部分危险标签，PDF / EPUB 后端对复杂 HTML 的还原度取决于渲染引擎。

| 效果 | 语法 |
| ---- | ---- |
| <font face="黑体">我是黑体字</font> | `<font face="黑体">我是黑体字</font>` |
| <font color=red>我是红色</font> | `<font color=red>我是红色</font>` |
| <font color=#0000ff>我是蓝色</font> | `<font color=#0000ff>我是蓝色</font>` |
| <font size=5>我是尺寸</font> | `<font size=5>我是尺寸</font>` |
| <font face="黑体" color=green size=2>我是黑体，绿色，尺寸为2</font> | `<font face="黑体" color=green size=2>我是黑体，绿色，尺寸为2</font>` |
| <center>我居中</center > | `<center>我居中</center >` |

**语法**

````markdown
```html
<mark>高亮</mark> <kbd>Ctrl</kbd> + <kbd>B</kbd> <abbr title="Hyper Text Markup Language">HTML</abbr>
```
````

**效果**

<mark>高亮</mark> <kbd>Ctrl</kbd> + <kbd>B</kbd> <abbr title="Hyper Text Markup Language">HTML</abbr>

### 3.7 Emoji 与简码

[表情符号简码列表](https://gist.github.com/rxaviers/7360908)。`:smile:` `:warning:` `:+1:` 一类简写由编辑器或平台转换：MPE / crossnote 与 Typora 默认支持，GitHub 在多数 Markdown 字段支持，mdbook 需要 emoji 预处理器，否则原样显示。MPE 同时使用 `:fa-car:` 形式引用 Font Awesome 图标，且仅对 markdown-it 解析器有效。

|   |   |   |
|---|---|---|
| People | | |
| :bowtie: `:bowtie:` | :smile: `:smile:` | :laughing: `:laughing:` |
| :blush: `:blush:` | :smiley: `:smiley:` | :relaxed: `:relaxed:` |
| :smirk: `:smirk:` | :heart_eyes: `:heart_eyes:` | :kissing_heart: `:kissing_heart:` |
| :kissing_closed_eyes: `:kissing_closed_eyes:` | :flushed: `:flushed:` | :relieved: `:relieved:` |
| :satisfied: `:satisfied:` | :grin: `:grin:` | :wink: `:wink:` |
| :stuck_out_tongue_winking_eye: `:stuck_out_tongue_winking_eye:` | :stuck_out_tongue_closed_eyes: `:stuck_out_tongue_closed_eyes:` | :grinning: `:grinning:` |
| :kissing: `:kissing:` | :kissing_smiling_eyes: `:kissing_smiling_eyes:` | :stuck_out_tongue: `:stuck_out_tongue:` |
| :sleeping: `:sleeping:` | :worried: `:worried:` | :frowning: `:frowning:` |
| :anguished: `:anguished:` | :open_mouth: `:open_mouth:` | :grimacing: `:grimacing:` |
| :confused: `:confused:` | :hushed: `:hushed:` | :expressionless: `:expressionless:` |
| :unamused: `:unamused:` | :sweat_smile: `:sweat_smile:` | :sweat: `:sweat:` |
| :disappointed_relieved: `:disappointed_relieved:` | :weary: `:weary:` | :pensive: `:pensive:` |
| :disappointed: `:disappointed:` | :confounded: `:confounded:` | :fearful: `:fearful:` |
| :cold_sweat: `:cold_sweat:` | :persevere: `:persevere:` | :cry: `:cry:` |
| :sob: `:sob:` | :joy: `:joy:` | :astonished: `:astonished:` |
| :scream: `:scream:` | :neckbeard: `:neckbeard:` | :tired_face: `:tired_face:` |
| :angry: `:angry:` | :rage: `:rage:` | :triumph: `:triumph:` |
| :sleepy: `:sleepy:` | :yum: `:yum:` | :mask: `:mask:` |
| :sunglasses: `:sunglasses:` | :dizzy_face: `:dizzy_face:` | :imp: `:imp:` |
| :smiling_imp: `:smiling_imp:` | :neutral_face: `:neutral_face:` | :no_mouth: `:no_mouth:` |
| :innocent: `:innocent:` | :alien: `:alien:` | :yellow_heart: `:yellow_heart:` |
| :blue_heart: `:blue_heart:` | :purple_heart: `:purple_heart:` | :heart: `:heart:` |
| :green_heart: `:green_heart:` | :broken_heart: `:broken_heart:` | :heartbeat: `:heartbeat:` |
| :heartpulse: `:heartpulse:` | :two_hearts: `:two_hearts:` | :revolving_hearts: `:revolving_hearts:` |
| :cupid: `:cupid:` | :sparkling_heart: `:sparkling_heart:` | :sparkles: `:sparkles:` |
| :star: `:star:` | :star2: `:star2:` | :dizzy: `:dizzy:` |
| :boom: `:boom:` | :collision: `:collision:` | :anger: `:anger:` |
| :exclamation: `:exclamation:` | :question: `:question:` | :grey_exclamation: `:grey_exclamation:` |
| :grey_question: `:grey_question:` | :zzz: `:zzz:` | :dash: `:dash:` |
| :sweat_drops: `:sweat_drops:` | :notes: `:notes:` | :musical_note: `:musical_note:` |
| :fire: `:fire:` | :hankey: `:hankey:` | :poop: `:poop:` |
| :shit: `:shit:` | :+1: `:+1:` | :thumbsup: `:thumbsup:` |
| :-1: `:-1:` | :thumbsdown: `:thumbsdown:` | :ok_hand: `:ok_hand:` |
| :punch: `:punch:` | :facepunch: `:facepunch:` | :fist: `:fist:` |
| :v: `:v:` | :wave: `:wave:` | :hand: `:hand:` |
| :raised_hand: `:raised_hand:` | :open_hands: `:open_hands:` | :point_up: `:point_up:` |
| :point_down: `:point_down:` | :point_left: `:point_left:` | :point_right: `:point_right:` |
| :raised_hands: `:raised_hands:` | :pray: `:pray:` | :point_up_2: `:point_up_2:` |
| :clap: `:clap:` | :muscle: `:muscle:` | :metal: `:metal:` |
| :fu: `:fu:` | :walking: `:walking:` | :runner: `:runner:` |
| :running: `:running:` | :couple: `:couple:` | :family: `:family:` |
| :two_men_holding_hands: `:two_men_holding_hands:` | :two_women_holding_hands: `:two_women_holding_hands:` | :dancer: `:dancer:` |
| :dancers: `:dancers:` | :ok_woman: `:ok_woman:` | :no_good: `:no_good:` |
| :information_desk_person: `:information_desk_person:` | :raising_hand: `:raising_hand:` | :bride_with_veil: `:bride_with_veil:` |
| :person_with_pouting_face: `:person_with_pouting_face:` | :person_frowning: `:person_frowning:` | :bow: `:bow:` |
| :couplekiss: `:couplekiss:` | :couple_with_heart: `:couple_with_heart:` | :massage: `:massage:` |
| :haircut: `:haircut:` | :nail_care: `:nail_care:` | :boy: `:boy:` |
| :girl: `:girl:` | :woman: `:woman:` | :man: `:man:` |
| :baby: `:baby:` | :older_woman: `:older_woman:` | :older_man: `:older_man:` |
| :person_with_blond_hair: `:person_with_blond_hair:` | :man_with_gua_pi_mao: `:man_with_gua_pi_mao:` | :man_with_turban: `:man_with_turban:` |
| :construction_worker: `:construction_worker:` | :cop: `:cop:` | :angel: `:angel:` |
| :princess: `:princess:` | :smiley_cat: `:smiley_cat:` | :smile_cat: `:smile_cat:` |
| :heart_eyes_cat: `:heart_eyes_cat:` | :kissing_cat: `:kissing_cat:` | :smirk_cat: `:smirk_cat:` |
| :scream_cat: `:scream_cat:` | :crying_cat_face: `:crying_cat_face:` | :joy_cat: `:joy_cat:` |
| :pouting_cat: `:pouting_cat:` | :japanese_ogre: `:japanese_ogre:` | :japanese_goblin: `:japanese_goblin:` |
| :see_no_evil: `:see_no_evil:` | :hear_no_evil: `:hear_no_evil:` | :speak_no_evil: `:speak_no_evil:` |
| :guardsman: `:guardsman:` | :skull: `:skull:` | :feet: `:feet:` |
| :lips: `:lips:` | :kiss: `:kiss:` | :droplet: `:droplet:` |
| :ear: `:ear:` | :eyes: `:eyes:` | :nose: `:nose:` |
| :tongue: `:tongue:` | :love_letter: `:love_letter:` | :bust_in_silhouette: `:bust_in_silhouette:` |
| :busts_in_silhouette: `:busts_in_silhouette:` | :speech_balloon: `:speech_balloon:` | :thought_balloon: `:thought_balloon:` |
| :feelsgood: `:feelsgood:` | :finnadie: `:finnadie:` | :goberserk: `:goberserk:` |
| :godmode: `:godmode:` | :hurtrealbad: `:hurtrealbad:` | :rage1: `:rage1:` |
| :rage2: `:rage2:` | :rage3: `:rage3:` | :rage4: `:rage4:` |
| :suspect: `:suspect:` | :trollface: `:trollface:` | |
| Nature | | |
| :sunny: `:sunny:` | :umbrella: `:umbrella:` | :cloud: `:cloud:` |
| :snowflake: `:snowflake:` | :snowman: `:snowman:` | :zap: `:zap:` |
| :cyclone: `:cyclone:` | :foggy: `:foggy:` | :ocean: `:ocean:` |
| :cat: `:cat:` | :dog: `:dog:` | :mouse: `:mouse:` |
| :hamster: `:hamster:` | :rabbit: `:rabbit:` | :wolf: `:wolf:` |
| :frog: `:frog:` | :tiger: `:tiger:` | :koala: `:koala:` |
| :bear: `:bear:` | :pig: `:pig:` | :pig_nose: `:pig_nose:` |
| :cow: `:cow:` | :boar: `:boar:` | :monkey_face: `:monkey_face:` |
| :monkey: `:monkey:` | :horse: `:horse:` | :racehorse: `:racehorse:` |
| :camel: `:camel:` | :sheep: `:sheep:` | :elephant: `:elephant:` |
| :panda_face: `:panda_face:` | :snake: `:snake:` | :bird: `:bird:` |
| :baby_chick: `:baby_chick:` | :hatched_chick: `:hatched_chick:` | :hatching_chick: `:hatching_chick:` |
| :chicken: `:chicken:` | :penguin: `:penguin:` | :turtle: `:turtle:` |
| :bug: `:bug:` | :honeybee: `:honeybee:` | :ant: `:ant:` |
| :beetle: `:beetle:` | :snail: `:snail:` | :octopus: `:octopus:` |
| :tropical_fish: `:tropical_fish:` | :fish: `:fish:` | :whale: `:whale:` |
| :whale2: `:whale2:` | :dolphin: `:dolphin:` | :cow2: `:cow2:` |
| :ram: `:ram:` | :rat: `:rat:` | :water_buffalo: `:water_buffalo:` |
| :tiger2: `:tiger2:` | :rabbit2: `:rabbit2:` | :dragon: `:dragon:` |
| :goat: `:goat:` | :rooster: `:rooster:` | :dog2: `:dog2:` |
| :pig2: `:pig2:` | :mouse2: `:mouse2:` | :ox: `:ox:` |
| :dragon_face: `:dragon_face:` | :blowfish: `:blowfish:` | :crocodile: `:crocodile:` |
| :dromedary_camel: `:dromedary_camel:` | :leopard: `:leopard:` | :cat2: `:cat2:` |
| :poodle: `:poodle:` | :paw_prints: `:paw_prints:` | :bouquet: `:bouquet:` |
| :cherry_blossom: `:cherry_blossom:` | :tulip: `:tulip:` | :four_leaf_clover: `:four_leaf_clover:` |
| :rose: `:rose:` | :sunflower: `:sunflower:` | :hibiscus: `:hibiscus:` |
| :maple_leaf: `:maple_leaf:` | :leaves: `:leaves:` | :fallen_leaf: `:fallen_leaf:` |
| :herb: `:herb:` | :mushroom: `:mushroom:` | :cactus: `:cactus:` |
| :palm_tree: `:palm_tree:` | :evergreen_tree: `:evergreen_tree:` | :deciduous_tree: `:deciduous_tree:` |
| :chestnut: `:chestnut:` | :seedling: `:seedling:` | :blossom: `:blossom:` |
| :ear_of_rice: `:ear_of_rice:` | :shell: `:shell:` | :globe_with_meridians: `:globe_with_meridians:` |
| :sun_with_face: `:sun_with_face:` | :full_moon_with_face: `:full_moon_with_face:` | :new_moon_with_face: `:new_moon_with_face:` |
| :new_moon: `:new_moon:` | :waxing_crescent_moon: `:waxing_crescent_moon:` | :first_quarter_moon: `:first_quarter_moon:` |
| :waxing_gibbous_moon: `:waxing_gibbous_moon:` | :full_moon: `:full_moon:` | :waning_gibbous_moon: `:waning_gibbous_moon:` |
| :last_quarter_moon: `:last_quarter_moon:` | :waning_crescent_moon: `:waning_crescent_moon:` | :last_quarter_moon_with_face: `:last_quarter_moon_with_face:` |
| :first_quarter_moon_with_face: `:first_quarter_moon_with_face:` | :moon: `:moon:` | :earth_africa: `:earth_africa:` |
| :earth_americas: `:earth_americas:` | :earth_asia: `:earth_asia:` | :volcano: `:volcano:` |
| :milky_way: `:milky_way:` | :partly_sunny: `:partly_sunny:` | :octocat: `:octocat:` |
| :squirrel: `:squirrel:` | | |
| Objects | | |
| :bamboo: `:bamboo:` | :gift_heart: `:gift_heart:` | :dolls: `:dolls:` |
| :school_satchel: `:school_satchel:` | :mortar_board: `:mortar_board:` | :flags: `:flags:` |
| :fireworks: `:fireworks:` | :sparkler: `:sparkler:` | :wind_chime: `:wind_chime:` |
| :rice_scene: `:rice_scene:` | :jack_o_lantern: `:jack_o_lantern:` | :ghost: `:ghost:` |
| :santa: `:santa:` | :christmas_tree: `:christmas_tree:` | :gift: `:gift:` |
| :bell: `:bell:` | :no_bell: `:no_bell:` | :tanabata_tree: `:tanabata_tree:` |
| :tada: `:tada:` | :confetti_ball: `:confetti_ball:` | :balloon: `:balloon:` |
| :crystal_ball: `:crystal_ball:` | :cd: `:cd:` | :dvd: `:dvd:` |
| :floppy_disk: `:floppy_disk:` | :camera: `:camera:` | :video_camera: `:video_camera:` |
| :movie_camera: `:movie_camera:` | :computer: `:computer:` | :tv: `:tv:` |
| :iphone: `:iphone:` | :phone: `:phone:` | :telephone: `:telephone:` |
| :telephone_receiver: `:telephone_receiver:` | :pager: `:pager:` | :fax: `:fax:` |
| :minidisc: `:minidisc:` | :vhs: `:vhs:` | :sound: `:sound:` |
| :speaker: `:speaker:` | :mute: `:mute:` | :loudspeaker: `:loudspeaker:` |
| :mega: `:mega:` | :hourglass: `:hourglass:` | :hourglass_flowing_sand: `:hourglass_flowing_sand:` |
| :alarm_clock: `:alarm_clock:` | :watch: `:watch:` | :radio: `:radio:` |
| :satellite: `:satellite:` | :loop: `:loop:` | :mag: `:mag:` |
| :mag_right: `:mag_right:` | :unlock: `:unlock:` | :lock: `:lock:` |
| :lock_with_ink_pen: `:lock_with_ink_pen:` | :closed_lock_with_key: `:closed_lock_with_key:` | :key: `:key:` |
| :bulb: `:bulb:` | :flashlight: `:flashlight:` | :high_brightness: `:high_brightness:` |
| :low_brightness: `:low_brightness:` | :electric_plug: `:electric_plug:` | :battery: `:battery:` |
| :calling: `:calling:` | :email: `:email:` | :mailbox: `:mailbox:` |
| :postbox: `:postbox:` | :bath: `:bath:` | :bathtub: `:bathtub:` |
| :shower: `:shower:` | :toilet: `:toilet:` | :wrench: `:wrench:` |
| :nut_and_bolt: `:nut_and_bolt:` | :hammer: `:hammer:` | :seat: `:seat:` |
| :moneybag: `:moneybag:` | :yen: `:yen:` | :dollar: `:dollar:` |
| :pound: `:pound:` | :euro: `:euro:` | :credit_card: `:credit_card:` |
| :money_with_wings: `:money_with_wings:` | :e-mail: `:e-mail:` | :inbox_tray: `:inbox_tray:` |
| :outbox_tray: `:outbox_tray:` | :envelope: `:envelope:` | :incoming_envelope: `:incoming_envelope:` |
| :postal_horn: `:postal_horn:` | :mailbox_closed: `:mailbox_closed:` | :mailbox_with_mail: `:mailbox_with_mail:` |
| :mailbox_with_no_mail: `:mailbox_with_no_mail:` | :door: `:door:` | :smoking: `:smoking:` |
| :bomb: `:bomb:` | :gun: `:gun:` | :hocho: `:hocho:` |
| :pill: `:pill:` | :syringe: `:syringe:` | :page_facing_up: `:page_facing_up:` |
| :page_with_curl: `:page_with_curl:` | :bookmark_tabs: `:bookmark_tabs:` | :bar_chart: `:bar_chart:` |
| :chart_with_upwards_trend: `:chart_with_upwards_trend:` | :chart_with_downwards_trend: `:chart_with_downwards_trend:` | :scroll: `:scroll:` |
| :clipboard: `:clipboard:` | :calendar: `:calendar:` | :date: `:date:` |
| :card_index: `:card_index:` | :file_folder: `:file_folder:` | :open_file_folder: `:open_file_folder:` |
| :scissors: `:scissors:` | :pushpin: `:pushpin:` | :paperclip: `:paperclip:` |
| :black_nib: `:black_nib:` | :pencil2: `:pencil2:` | :straight_ruler: `:straight_ruler:` |
| :triangular_ruler: `:triangular_ruler:` | :closed_book: `:closed_book:` | :green_book: `:green_book:` |
| :blue_book: `:blue_book:` | :orange_book: `:orange_book:` | :notebook: `:notebook:` |
| :notebook_with_decorative_cover: `:notebook_with_decorative_cover:` | :ledger: `:ledger:` | :books: `:books:` |
| :bookmark: `:bookmark:` | :name_badge: `:name_badge:` | :microscope: `:microscope:` |
| :telescope: `:telescope:` | :newspaper: `:newspaper:` | :football: `:football:` |
| :basketball: `:basketball:` | :soccer: `:soccer:` | :baseball: `:baseball:` |
| :tennis: `:tennis:` | :8ball: `:8ball:` | :rugby_football: `:rugby_football:` |
| :bowling: `:bowling:` | :golf: `:golf:` | :mountain_bicyclist: `:mountain_bicyclist:` |
| :bicyclist: `:bicyclist:` | :horse_racing: `:horse_racing:` | :snowboarder: `:snowboarder:` |
| :swimmer: `:swimmer:` | :surfer: `:surfer:` | :ski: `:ski:` |
| :spades: `:spades:` | :hearts: `:hearts:` | :clubs: `:clubs:` |
| :diamonds: `:diamonds:` | :gem: `:gem:` | :ring: `:ring:` |
| :trophy: `:trophy:` | :musical_score: `:musical_score:` | :musical_keyboard: `:musical_keyboard:` |
| :violin: `:violin:` | :space_invader: `:space_invader:` | :video_game: `:video_game:` |
| :black_joker: `:black_joker:` | :flower_playing_cards: `:flower_playing_cards:` | :game_die: `:game_die:` |
| :dart: `:dart:` | :mahjong: `:mahjong:` | :clapper: `:clapper:` |
| :memo: `:memo:` | :pencil: `:pencil:` | :book: `:book:` |
| :art: `:art:` | :microphone: `:microphone:` | :headphones: `:headphones:` |
| :trumpet: `:trumpet:` | :saxophone: `:saxophone:` | :guitar: `:guitar:` |
| :shoe: `:shoe:` | :sandal: `:sandal:` | :high_heel: `:high_heel:` |
| :lipstick: `:lipstick:` | :boot: `:boot:` | :shirt: `:shirt:` |
| :tshirt: `:tshirt:` | :necktie: `:necktie:` | :womans_clothes: `:womans_clothes:` |
| :dress: `:dress:` | :running_shirt_with_sash: `:running_shirt_with_sash:` | :jeans: `:jeans:` |
| :kimono: `:kimono:` | :bikini: `:bikini:` | :ribbon: `:ribbon:` |
| :tophat: `:tophat:` | :crown: `:crown:` | :womans_hat: `:womans_hat:` |
| :mans_shoe: `:mans_shoe:` | :closed_umbrella: `:closed_umbrella:` | :briefcase: `:briefcase:` |
| :handbag: `:handbag:` | :pouch: `:pouch:` | :purse: `:purse:` |
| :eyeglasses: `:eyeglasses:` | :fishing_pole_and_fish: `:fishing_pole_and_fish:` | :coffee: `:coffee:` |
| :tea: `:tea:` | :sake: `:sake:` | :baby_bottle: `:baby_bottle:` |
| :beer: `:beer:` | :beers: `:beers:` | :cocktail: `:cocktail:` |
| :tropical_drink: `:tropical_drink:` | :wine_glass: `:wine_glass:` | :fork_and_knife: `:fork_and_knife:` |
| :pizza: `:pizza:` | :hamburger: `:hamburger:` | :fries: `:fries:` |
| :poultry_leg: `:poultry_leg:` | :meat_on_bone: `:meat_on_bone:` | :spaghetti: `:spaghetti:` |
| :curry: `:curry:` | :fried_shrimp: `:fried_shrimp:` | :bento: `:bento:` |
| :sushi: `:sushi:` | :fish_cake: `:fish_cake:` | :rice_ball: `:rice_ball:` |
| :rice_cracker: `:rice_cracker:` | :rice: `:rice:` | :ramen: `:ramen:` |
| :stew: `:stew:` | :oden: `:oden:` | :dango: `:dango:` |
| :egg: `:egg:` | :bread: `:bread:` | :doughnut: `:doughnut:` |
| :custard: `:custard:` | :icecream: `:icecream:` | :ice_cream: `:ice_cream:` |
| :shaved_ice: `:shaved_ice:` | :birthday: `:birthday:` | :cake: `:cake:` |
| :cookie: `:cookie:` | :chocolate_bar: `:chocolate_bar:` | :candy: `:candy:` |
| :lollipop: `:lollipop:` | :honey_pot: `:honey_pot:` | :apple: `:apple:` |
| :green_apple: `:green_apple:` | :tangerine: `:tangerine:` | :lemon: `:lemon:` |
| :cherries: `:cherries:` | :grapes: `:grapes:` | :watermelon: `:watermelon:` |
| :strawberry: `:strawberry:` | :peach: `:peach:` | :melon: `:melon:` |
| :banana: `:banana:` | :pear: `:pear:` | :pineapple: `:pineapple:` |
| :sweet_potato: `:sweet_potato:` | :eggplant: `:eggplant:` | :tomato: `:tomato:` |
| :corn: `:corn:` | | |
| Places | | |
| :house: `:house:` | :house_with_garden: `:house_with_garden:` | :school: `:school:` |
| :office: `:office:` | :post_office: `:post_office:` | :hospital: `:hospital:` |
| :bank: `:bank:` | :convenience_store: `:convenience_store:` | :love_hotel: `:love_hotel:` |
| :hotel: `:hotel:` | :wedding: `:wedding:` | :church: `:church:` |
| :department_store: `:department_store:` | :european_post_office: `:european_post_office:` | :city_sunrise: `:city_sunrise:` |
| :city_sunset: `:city_sunset:` | :japanese_castle: `:japanese_castle:` | :european_castle: `:european_castle:` |
| :tent: `:tent:` | :factory: `:factory:` | :tokyo_tower: `:tokyo_tower:` |
| :japan: `:japan:` | :mount_fuji: `:mount_fuji:` | :sunrise_over_mountains: `:sunrise_over_mountains:` |
| :sunrise: `:sunrise:` | :stars: `:stars:` | :statue_of_liberty: `:statue_of_liberty:` |
| :bridge_at_night: `:bridge_at_night:` | :carousel_horse: `:carousel_horse:` | :rainbow: `:rainbow:` |
| :ferris_wheel: `:ferris_wheel:` | :fountain: `:fountain:` | :roller_coaster: `:roller_coaster:` |
| :ship: `:ship:` | :speedboat: `:speedboat:` | :boat: `:boat:` |
| :sailboat: `:sailboat:` | :rowboat: `:rowboat:` | :anchor: `:anchor:` |
| :rocket: `:rocket:` | :airplane: `:airplane:` | :helicopter: `:helicopter:` |
| :steam_locomotive: `:steam_locomotive:` | :tram: `:tram:` | :mountain_railway: `:mountain_railway:` |
| :bike: `:bike:` | :aerial_tramway: `:aerial_tramway:` | :suspension_railway: `:suspension_railway:` |
| :mountain_cableway: `:mountain_cableway:` | :tractor: `:tractor:` | :blue_car: `:blue_car:` |
| :oncoming_automobile: `:oncoming_automobile:` | :car: `:car:` | :red_car: `:red_car:` |
| :taxi: `:taxi:` | :oncoming_taxi: `:oncoming_taxi:` | :articulated_lorry: `:articulated_lorry:` |
| :bus: `:bus:` | :oncoming_bus: `:oncoming_bus:` | :rotating_light: `:rotating_light:` |
| :police_car: `:police_car:` | :oncoming_police_car: `:oncoming_police_car:` | :fire_engine: `:fire_engine:` |
| :ambulance: `:ambulance:` | :minibus: `:minibus:` | :truck: `:truck:` |
| :train: `:train:` | :station: `:station:` | :train2: `:train2:` |
| :bullettrain_front: `:bullettrain_front:` | :bullettrain_side: `:bullettrain_side:` | :light_rail: `:light_rail:` |
| :monorail: `:monorail:` | :railway_car: `:railway_car:` | :trolleybus: `:trolleybus:` |
| :ticket: `:ticket:` | :fuelpump: `:fuelpump:` | :vertical_traffic_light: `:vertical_traffic_light:` |
| :traffic_light: `:traffic_light:` | :warning: `:warning:` | :construction: `:construction:` |
| :beginner: `:beginner:` | :atm: `:atm:` | :slot_machine: `:slot_machine:` |
| :busstop: `:busstop:` | :barber: `:barber:` | :hotsprings: `:hotsprings:` |
| :checkered_flag: `:checkered_flag:` | :crossed_flags: `:crossed_flags:` | :izakaya_lantern: `:izakaya_lantern:` |
| :moyai: `:moyai:` | :circus_tent: `:circus_tent:` | :performing_arts: `:performing_arts:` |
| :round_pushpin: `:round_pushpin:` | :triangular_flag_on_post: `:triangular_flag_on_post:` | :jp: `:jp:` |
| :kr: `:kr:` | :cn: `:cn:` | :us: `:us:` |
| :fr: `:fr:` | :es: `:es:` | :it: `:it:` |
| :ru: `:ru:` | :gb: `:gb:` | :uk: `:uk:` |
| :de: `:de:` | | |
| Symbols | | |
| :one: `:one:` | :two: `:two:` | :three: `:three:` |
| :four: `:four:` | :five: `:five:` | :six: `:six:` |
| :seven: `:seven:` | :eight: `:eight:` | :nine: `:nine:` |
| :keycap_ten: `:keycap_ten:` | :1234: `:1234:` | :zero: `:zero:` |
| :hash: `:hash:` | :symbols: `:symbols:` | :arrow_backward: `:arrow_backward:` |
| :arrow_down: `:arrow_down:` | :arrow_forward: `:arrow_forward:` | :arrow_left: `:arrow_left:` |
| :capital_abcd: `:capital_abcd:` | :abcd: `:abcd:` | :abc: `:abc:` |
| :arrow_lower_left: `:arrow_lower_left:` | :arrow_lower_right: `:arrow_lower_right:` | :arrow_right: `:arrow_right:` |
| :arrow_up: `:arrow_up:` | :arrow_upper_left: `:arrow_upper_left:` | :arrow_upper_right: `:arrow_upper_right:` |
| :arrow_double_down: `:arrow_double_down:` | :arrow_double_up: `:arrow_double_up:` | :arrow_down_small: `:arrow_down_small:` |
| :arrow_heading_down: `:arrow_heading_down:` | :arrow_heading_up: `:arrow_heading_up:` | :leftwards_arrow_with_hook: `:leftwards_arrow_with_hook:` |
| :arrow_right_hook: `:arrow_right_hook:` | :left_right_arrow: `:left_right_arrow:` | :arrow_up_down: `:arrow_up_down:` |
| :arrow_up_small: `:arrow_up_small:` | :arrows_clockwise: `:arrows_clockwise:` | :arrows_counterclockwise: `:arrows_counterclockwise:` |
| :rewind: `:rewind:` | :fast_forward: `:fast_forward:` | :information_source: `:information_source:` |
| :ok: `:ok:` | :twisted_rightwards_arrows: `:twisted_rightwards_arrows:` | :repeat: `:repeat:` |
| :repeat_one: `:repeat_one:` | :new: `:new:` | :top: `:top:` |
| :up: `:up:` | :cool: `:cool:` | :free: `:free:` |
| :ng: `:ng:` | :cinema: `:cinema:` | :koko: `:koko:` |
| :signal_strength: `:signal_strength:` | :u5272: `:u5272:` | :u5408: `:u5408:` |
| :u55b6: `:u55b6:` | :u6307: `:u6307:` | :u6708: `:u6708:` |
| :u6709: `:u6709:` | :u6e80: `:u6e80:` | :u7121: `:u7121:` |
| :u7533: `:u7533:` | :u7a7a: `:u7a7a:` | :u7981: `:u7981:` |
| :sa: `:sa:` | :restroom: `:restroom:` | :mens: `:mens:` |
| :womens: `:womens:` | :baby_symbol: `:baby_symbol:` | :no_smoking: `:no_smoking:` |
| :parking: `:parking:` | :wheelchair: `:wheelchair:` | :metro: `:metro:` |
| :baggage_claim: `:baggage_claim:` | :accept: `:accept:` | :wc: `:wc:` |
| :potable_water: `:potable_water:` | :put_litter_in_its_place: `:put_litter_in_its_place:` | :secret: `:secret:` |
| :congratulations: `:congratulations:` | :m: `:m:` | :passport_control: `:passport_control:` |
| :left_luggage: `:left_luggage:` | :customs: `:customs:` | :ideograph_advantage: `:ideograph_advantage:` |
| :cl: `:cl:` | :sos: `:sos:` | :id: `:id:` |
| :no_entry_sign: `:no_entry_sign:` | :underage: `:underage:` | :no_mobile_phones: `:no_mobile_phones:` |
| :do_not_litter: `:do_not_litter:` | :non-potable_water: `:non-potable_water:` | :no_bicycles: `:no_bicycles:` |
| :no_pedestrians: `:no_pedestrians:` | :children_crossing: `:children_crossing:` | :no_entry: `:no_entry:` |
| :eight_spoked_asterisk: `:eight_spoked_asterisk:` | :eight_pointed_black_star: `:eight_pointed_black_star:` | :heart_decoration: `:heart_decoration:` |
| :vs: `:vs:` | :vibration_mode: `:vibration_mode:` | :mobile_phone_off: `:mobile_phone_off:` |
| :chart: `:chart:` | :currency_exchange: `:currency_exchange:` | :aries: `:aries:` |
| :taurus: `:taurus:` | :gemini: `:gemini:` | :cancer: `:cancer:` |
| :leo: `:leo:` | :virgo: `:virgo:` | :libra: `:libra:` |
| :scorpius: `:scorpius:` | :sagittarius: `:sagittarius:` | :capricorn: `:capricorn:` |
| :aquarius: `:aquarius:` | :pisces: `:pisces:` | :ophiuchus: `:ophiuchus:` |
| :six_pointed_star: `:six_pointed_star:` | :negative_squared_cross_mark: `:negative_squared_cross_mark:` | :a: `:a:` |
| :b: `:b:` | :ab: `:ab:` | :o2: `:o2:` |
| :diamond_shape_with_a_dot_inside: `:diamond_shape_with_a_dot_inside:` | :recycle: `:recycle:` | :end: `:end:` |
| :on: `:on:` | :soon: `:soon:` | :clock1: `:clock1:` |
| :clock130: `:clock130:` | :clock10: `:clock10:` | :clock1030: `:clock1030:` |
| :clock11: `:clock11:` | :clock1130: `:clock1130:` | :clock12: `:clock12:` |
| :clock1230: `:clock1230:` | :clock2: `:clock2:` | :clock230: `:clock230:` |
| :clock3: `:clock3:` | :clock330: `:clock330:` | :clock4: `:clock4:` |
| :clock430: `:clock430:` | :clock5: `:clock5:` | :clock530: `:clock530:` |
| :clock6: `:clock6:` | :clock630: `:clock630:` | :clock7: `:clock7:` |
| :clock730: `:clock730:` | :clock8: `:clock8:` | :clock830: `:clock830:` |
| :clock9: `:clock9:` | :clock930: `:clock930:` | :heavy_dollar_sign: `:heavy_dollar_sign:` |
| :copyright: `:copyright:` | :registered: `:registered:` | :tm: `:tm:` |
| :x: `:x:` | :heavy_exclamation_mark: `:heavy_exclamation_mark:` | :bangbang: `:bangbang:` |
| :interrobang: `:interrobang:` | :o: `:o:` | :heavy_multiplication_x: `:heavy_multiplication_x:` |
| :heavy_plus_sign: `:heavy_plus_sign:` | :heavy_minus_sign: `:heavy_minus_sign:` | :heavy_division_sign: `:heavy_division_sign:` |
| :white_flower: `:white_flower:` | :100: `:100:` | :heavy_check_mark: `:heavy_check_mark:` |
| :ballot_box_with_check: `:ballot_box_with_check:` | :radio_button: `:radio_button:` | :link: `:link:` |
| :curly_loop: `:curly_loop:` | :wavy_dash: `:wavy_dash:` | :part_alternation_mark: `:part_alternation_mark:` |
| :trident: `:trident:` | :black_square: `:black_square:` | :white_square: `:white_square:` |
| :white_check_mark: `:white_check_mark:` | :black_square_button: `:black_square_button:` | :white_square_button: `:white_square_button:` |
| :black_circle: `:black_circle:` | :white_circle: `:white_circle:` | :red_circle: `:red_circle:` |
| :large_blue_circle: `:large_blue_circle:` | :large_blue_diamond: `:large_blue_diamond:` | :large_orange_diamond: `:large_orange_diamond:` |
| :small_blue_diamond: `:small_blue_diamond:` | :small_orange_diamond: `:small_orange_diamond:` | :small_red_triangle: `:small_red_triangle:` |
| :small_red_triangle_down: `:small_red_triangle_down:` | :shipit: `:shipit:` | |

## 4. Mermaid 图表

绘图使用 [Mermaid](https://mermaid.js.org/intro/) 语法，代码围栏的语言标记为 `mermaid`。图关键字上一行可加入 `%% 注释的内容` 表示注释。本章按「通用规则 → 流程与状态 → 结构与交互 → 层级与布局 → 项目、流程与分析 → 数据图表」分组，以官方文档 `docs/syntax/` 的 33 种图类型为索引，对每种类型给出中文语法说明、可复制的源码与实际渲染效果；每组按常用程度排列，4.1.3 清单的行序与 4.2–4.6 的章节顺序一致。

### 4.1 通用规则

#### 4.1.1 基本写法

一张图由「图类型声明 + 图内容」构成，声明必须写在第一行；注释用 `%%`，可独占一行或跟在语句行尾。

* 围栏语言标记固定为 `mermaid`，围栏顶格写，前后各留一个空行
* 声明关键字决定后续语句的语法，例如 `flowchart TD`、`sequenceDiagram`、`stateDiagram-v2`
* 图内容靠缩进或语句顺序表达层级，同一张图内不要混用别的图类型的语句
* `%%` 注释不参与渲染；需要隐藏源码时可用 [2.5 引用语法与提示块](#25-引用语法与提示块) 的 `<details>` 写法

**语法**

````markdown
```mermaid
图关键字
    代码内容
```
````

**效果**

围栏内首行声明图类型，渲染器据此把「代码内容」转成 SVG；上面只是占位骨架，需把「图关键字」替换为 `flowchart`、`sequenceDiagram` 等真实关键字才会出图。

如果使用 Typora，需要在设置中开启图表支持：`设置 → Markdown → Markdown 扩展语法 → 勾选图表`。若渲染 Mermaid 效果不佳，可以通过「图片引用 + 隐藏源码」规避，隐藏方法如下：

````markdown
<details style="display:none">
<summary></summary>
要隐藏的内容
</details>
````

#### 4.1.2 版本与关键字迁移

Mermaid 当前已发展到 v11 / v12，v13 处于 beta。官网公告称 v13 改为 DOM-free、按插件拆包，flowchart-only 包约 100 kB，渲染速度约为 v12 的 50 倍，语法保持不变。以下几处最容易过时的写法：

| 旧写法 | 新写法 | 说明 |
| --- | --- | --- |
| `stateDiagram` | `stateDiagram-v2` | v2 对齐 PlantUML 语法，支持复合状态、并发、`note`、`classDef`；v12 起默认 neo 外观与 ELK 布局 |
| `graph TD` | `flowchart TD` | 二者关键字等价，但 `flowchart` 自 v8.4 起承载全部新能力；`TD` 与 `TB` 完全同义 |
| `A["文本"]` | `A@{ shape: rect, label: "文本" }` | 新形状语法需 v11.3.0+，老宿主会报错 |
| `%%{init: {...}}%%` | YAML front matter 配置块 | v11 后官方更推荐后者，init 指令仍可用 |

**语法**

````markdown
```mermaid
flowchart LR
    A@{ shape: rect, label: "开始" } --> B@{ shape: diamond, label: "校验通过?" }
    B -- 是 --> C@{ shape: cylinder, label: "写入库" }
```
````

**效果**

```mermaid
flowchart LR
    A@{ shape: rect, label: "开始" } --> B@{ shape: diamond, label: "校验通过?" }
    B -- 是 --> C@{ shape: cylinder, label: "写入库" }
```

在 v11.3+ 的宿主中渲染为「开始（矩形）→ 校验通过?（菱形）→ 写入库（圆柱）」的流程图；旧版本不认识 `@{ shape: ... }` 会报错，此时回退 `A["文本"]` 传统写法。

#### 4.1.3 官方图类型完整清单

下表按官方文档 `docs/syntax/` 目录收录的 33 种图类型整理，行序与本章 4.2–4.6 的章节顺序一致，同类图按常用程度排列。带 `-beta` 后缀的关键字**不能省略后缀**；「详解位置」指向对应小节。mdbook 与 Typora 能否渲染取决于各自捆绑的 Mermaid 版本，`MPE-v0.8.44` / `crossnote-v0.9.51` (`mermaid-v12.4.1`) 实测支持表中全部类型；正式交付前请用 `mmdc` 固定版本批量渲染校验。

| # | 图类型 | 关键字 | 状态 / 版本 | 用途 | 详解位置 |
| --- | --- | --- | --- | --- | --- |
| 1 | 流程图 | `flowchart` / `graph` | 稳定，v8 | 流程、决策、请求路径 | 4.2.1 |
| 2 | 状态图 | `stateDiagram-v2` / `stateDiagram` | 稳定，v8.13+ | 状态机、生命周期 | 4.2.2 |
| 3 | 泳道图 | `swimlane-beta` / flowchart 子图 | 实验性 | 跨角色流程分栏 | 4.2.3 |
| 4 | Agent 流程图 | `agentflow` | v12.4.1 实测 | AI Agent / 工具调用流程 | 4.2.4 |
| 5 | 时序图 | `sequenceDiagram` | 稳定，v8 | 对象间按时间顺序的消息 | 4.3.1 |
| 6 | 类图 | `classDiagram` | 稳定，v8 | 类、接口、继承与关联 | 4.3.2 |
| 7 | ER 图 | `erDiagram` | 稳定，v9.1 | 数据库实体关系 | 4.3.3 |
| 8 | C4 图 | `C4Context` / `C4Container` / `C4Component` / `C4Dynamic` / `C4Deployment` | 实验起于 v8.2 | 软件架构分层 | 4.3.4 |
| 9 | 架构图 | `architecture-beta` | v11.1 | 带图标的部署结构 | 4.3.5 |
| 10 | 用例图 | `usecase-beta` | v12.4.1 实测 | 参与者与系统用例 | 4.3.6 |
| 11 | ZenUML | `zenuml` | 实验性 | 类 UML 的嵌套时序 | 4.3.7 |
| 12 | 需求图 | `requirementDiagram` | 稳定，v9.3 | SysML 需求跟踪与验证 | 4.3.8 |
| 13 | 数据包图 | `packet` / `packet-beta` | v11.0 | 二进制报文位域 | 4.3.9 |
| 14 | 思维导图 | `mindmap` | 稳定，v9.1 | 头脑风暴、层级结构 | 4.4.1 |
| 15 | 目录树 | `treeView-beta` | 新 | 文件 / 目录结构 | 4.4.2 |
| 16 | 方块图 | `block` / `block-beta` | beta，v11.0 | 手动网格排版 | 4.4.3 |
| 17 | 铁路语法图 | `railroad-ebnf-beta` | 新 | EBNF 语法规则 | 4.4.4 |
| 18 | 甘特图 | `gantt` | 稳定，v8 | 排期、依赖、里程碑 | 4.5.1 |
| 19 | 时间线 | `timeline` | 稳定，v10.2 | 按年代排列事件 | 4.5.2 |
| 20 | Git 图 | `gitGraph` | 稳定，v9.4 | 分支、合并、标签 | 4.5.3 |
| 21 | 看板图 | `kanban` | 新 | 待办 / 进行中 / 已完成 | 4.5.4 |
| 22 | 用户旅程图 | `journey` | 稳定，v9 | 体验触点与满意度 | 4.5.5 |
| 23 | 事件建模图 | `eventmodeling` | 新 | 命令、事件与读模型 | 4.5.6 |
| 24 | 鱼骨图 | `ishikawa-beta` | 新 | 根因分析 | 4.5.7 |
| 25 | Wardley 地图 | `wardley-beta` | 新 | 价值链与演化程度 | 4.5.8 |
| 26 | Cynefin 图 | `cynefin-beta` | 新 | 清晰 / 繁杂 / 复杂 / 混乱域 | 4.5.9 |
| 27 | 饼图 | `pie` | 稳定，v8 | 占比 | 4.6.1 |
| 28 | XY 图 | `xychart-beta` | beta，v10.0 | 柱状图 / 折线图 | 4.6.2 |
| 29 | 象限图 | `quadrantChart` | 稳定，v10 | 四象限优先级分析 | 4.6.3 |
| 30 | 雷达图 | `radar-beta` | v11.6 | 多维度对比 | 4.6.4 |
| 31 | 矩形树图 | `treemap` / `treemap-beta` | v11.7 | 面积表示占比的层级图 | 4.6.5 |
| 32 | 韦恩图 | `venn-beta` | 新 | 集合交集 | 4.6.6 |
| 33 | 桑基图 | `sankey-beta` | beta，v10.3 | 流量守恒与分流 | 4.6.7 |

**兼容性与渲染兜底**

| 现象 | 原因 | 处理 |
| --- | --- | --- |
| 状态图用旧渲染器 | 写了 `stateDiagram` | 统一 `stateDiagram-v2` |
| 新形状语法报错 | 宿主 Mermaid < 11.3 | 回退 `A["文本"]` 传统写法 |
| `-beta` 图不显示 | 漏写后缀或版本不足 | 补齐后缀并锁定版本 |
| `look` / ELK 被忽略 | 宿主版本低或未带 ELK | 删除配置，不影响渲染 |
| 围栏带缩进或语言后多空格 | `mermaid` 后带空格 | 顶格写 `mermaid` 围栏 |
| 导出 PDF 图表空白 | Puppeteer 截图早于异步渲染 | 调大 `puppeteerWaitForTimeout` |
| 编辑器预览正常、发布报错 | 各宿主锁定版本不同 | 用 `mmdc` 固定版本批量渲染校验 |

* `Typora-v0.11.18` (`mermaid-v8.8.3`) 支持的类型仅有：
    * `stateDiagram-v2` `graph` `flowchart` `sequenceDiagram` `classDiagram` `erDiagram` `gantt` `journey` `pie`
* `mdbook-mermaid-v0.16.2` (`mermaid-v11.6.0`) 支持的类型除上面外还有：
    * `mindmap` `requirementDiagram` `C4Context` `architecture-beta` `packet-beta` `timeline` `gitGraph` `kanban` `quadrantChart` `radar-beta`
* `MPE-v0.8.44` / `crossnote-v0.9.51` (`mermaid-v12.4.1`) 上表列出的所有类型都支持

#### 4.1.4 通用配置、主题与样式

v11 之后官方推荐用 YAML front matter 写配置，放在图内容之前；`%%{init: {...}}%%` 旧式指令须置于图首，仍可使用。

**语法**

````markdown
```mermaid
---
title: 订单流转
config:
  theme: base
  look: classic
  layout: elk
---
flowchart LR
    %% 单行注释，不参与渲染
    A[开始] --> B{校验}
    B -- 是 --> C[写入库]
    B -- 否 --> D[退回]
    classDef primary fill:#eef3ff,stroke:#3366cc;
    class C primary;
    click A "https://mermaid.js.org/" _blank
```
````

**效果**

```mermaid
---
title: 订单流转
config:
  theme: base
  look: classic
  layout: elk
---
flowchart LR
    %% 单行注释，不参与渲染
    A[开始] --> B{校验}
    B -- 是 --> C[写入库]
    B -- 否 --> D[退回]
    classDef primary fill:#eef3ff,stroke:#3366cc;
    class C primary;
    click A "https://mermaid.js.org/" _blank
```

渲染为带标题「订单流转」的流程图：`theme: base` 打底、`look: classic` 决定外观，`classDef primary` 给「写入库」节点上色，`click` 让「开始」节点可跳转，`%%` 注释不出现在图中。

* 主题可选 `default` / `base` / `dark` / `forest` / `neutral`；自定义颜色必须先用 `base` 打底再改 `themeVariables`
* `look` 取 `classic` / `handDrawn`（v11）/ `neo`（v12 起默认）；`layout: elk` 需宿主带 ELK 依赖，节点上百或 Dagre 严重重叠时再启用
* 样式推荐 `classDef` + `:::类名`，旧式 `style 节点ID ...`、`linkStyle 线序号 ...` 仍可用
* 节点文字写小写 `end` 会被当作子图结束关键字，请写 `End` / `END` 或加引号；连线以 `o` / `x` 开头时同样要加空格
* `click 节点ID "URL"` 为节点添加超链接，导出 SVG 后仍可点击

### 4.2 流程与状态图

描述过程的推进与状态的迁移：节点、连线、转换与分支是主要表达手段。

#### 4.2.1 流程图 `flowchart` / `graph`

官方推荐用 `flowchart` 代替 `graph`，二者关键字等价、`TD` 与 `TB` 同义；`flowchart` 自 v8.4 起承载新形状、ELK、折叠子图等全部新能力。本节保留 `graph` 写法的示例，新写的图建议一律用 `flowchart`。

* 布局：`graph 布局标志`，不带标志默认从上到下

| 布局标志 | 方向 | 说明 |
| --- | --- | --- |
| TB | top bottom | 从上到下 |
| TD | 等同于 TB | 从上到下 |
| BT | bottom top | 从下到上 |
| RL | right left | 从右到左 |
| LR | left right | 从左到右 |

* 节点：`节点ID 左符号 节点显示文本 右符号`；不带标志默认矩形；文本用双引号包围可避免特殊字符错误，也可使用 HTML 实体字符

| 图形标志 | 形状 | 功能说明 |
| --- | --- | --- |
| `{{hexagon}}` | 六边形 | 表示准备之意，多用作流程起始 |
| `([ellipse])` | 椭圆形 | 一般用作流程结束 |
| `(rounded rectangle)` | 圆角矩形 | 表示程序的开始或结束 |
| `[rectangle]` | 矩形 | 表示执行的处理（process） |
| `{diamond}` | 菱形 | 表示决策或判断 |
| `[/parallelogram/]` | 右倾平行四边形 | 表示数据的输入或输出 |
| `[\parallelogram\]` | 左倾平行四边形 | 表示数据的输入或输出 |
| `[[bilateral rectangle]]` | 双边矩形 | 可理解为子流程 |
| `((circle))` | 圆形 | 表示从一个进程到另一个进程的交叉引用 |
| `[(cylindrical)]` | 圆柱形 | 表示数据库 |
| `[/trapezoid\]` | 正梯形 | 一般用作手动操作 |
| `[\reverse trapezoid/]` | 倒梯形 | 一般用作手动操作 |
| `>label shape]` | 不对称节点 | 特殊形状 |

* 连线：无方向连线表示相关性，有方向连线表示数据流向或依赖关系；实线表示强关联，虚线表示弱关联
* 带文字连线有两种写法：`--text-->` 或 `-->|text|`，虚线用 `-.text.->`；增加字符可加长连线，例如 `--->`

| 无向连线 | 有向连线 | 说明 |
| --- | --- | --- |
| `---` | `-->` | 实线 |
| `----` | `--->` | 长实线 |
| `-.-` | `.->` | 虚线 |
| `===` | `==>` | 粗实线 |

* 样式：`linkStyle 数字` 设置第几根线（从 0 开始）的颜色和粗细；`style 节点ID` 设置节点背景、边框颜色与粗细

**语法**

````markdown
```mermaid
graph LR
    开始{{开始}}
    执行1[i = 1]
    执行2[j = 0]
    执行3[i++]
    执行4["a = arr[j], b = arr[j+1]"]
    执行5[交换 a, b]
    执行6[j ++]
    判断1{i < n}
    判断2{j < n - i}
    判断3{a > b}
    结束([结束])

    开始 --> 执行1
    执行1 --> 判断1
    判断1 --Yes--> 执行2
    执行2 --> 判断2
    判断2 --Yes--> 执行4
    判断2 --No--> 执行3
    执行3 --> 判断1
    执行4 --> 判断3
    判断3 --No--> 判断2
    判断3 --Yes--> 执行5
    执行5 --> 执行6
    执行6 --> 判断2
    判断1 --No--> 结束

    标题[冒泡排序]

    linkStyle 0 stroke:#0ff,stroke-width:4px;
    linkStyle 12 stroke:#0ff,stroke-width:4px;
    style 开始 fill:#ccf,stroke:#f66,stroke-width:4px
    style 结束 fill:#ccf,stroke:#f66,stroke-width:4px
```
````

**效果**

```mermaid
graph LR
    开始{{开始}}
    执行1[i = 1]
    执行2[j = 0]
    执行3[i++]
    执行4["a = arr[j], b = arr[j+1]"]
    执行5[交换 a, b]
    执行6[j ++]
    判断1{i < n}
    判断2{j < n - i}
    判断3{a > b}
    结束([结束])

    开始 --> 执行1
    执行1 --> 判断1
    判断1 --Yes--> 执行2
    执行2 --> 判断2
    判断2 --Yes--> 执行4
    判断2 --No--> 执行3
    执行3 --> 判断1
    执行4 --> 判断3
    判断3 --No--> 判断2
    判断3 --Yes--> 执行5
    执行5 --> 执行6
    执行6 --> 判断2
    判断1 --No--> 结束

    标题[冒泡排序]

    linkStyle 0 stroke:#0ff,stroke-width:4px;
    linkStyle 12 stroke:#0ff,stroke-width:4px;
    style 开始 fill:#ccf,stroke:#f66,stroke-width:4px
    style 结束 fill:#ccf,stroke:#f66,stroke-width:4px
```

多重链可以使用 `&` 字符一次连接多个节点，避免重复书写同一条边。

**语法**

````markdown
```mermaid
graph
    a --> b & c --> d

    A & B --> C & D

    X --> M
    X --> N
    Y --> M
    Y --> N
```
````

**效果**

```mermaid
graph
    a --> b & c --> d

    A & B --> C & D

    X --> M
    X --> N
    Y --> M
    Y --> N
```

子图需要把 `graph` 关键字改为 `flowchart`，在代码段开始加入 `subgraph`，尾部加入 `end`。子图之间也可以互相连线。

**语法**

````markdown
```mermaid
flowchart TB
    subgraph one
        a1-->a2
    end

    subgraph two
        b1-->b2
    end

    subgraph three
        c1-->c2
    end

    c1-->a2
    one --> two
    three --> two
    two --> c2

    title[subgraph]
```
````

**效果**

```mermaid
flowchart TB
    subgraph one
        a1-->a2
    end

    subgraph two
        b1-->b2
    end

    subgraph three
        c1-->c2
    end

    c1-->a2
    one --> two
    three --> two
    two --> c2

    title[subgraph]
```

#### 4.2.2 状态图 `stateDiagram-v2`

官方当前推荐 `stateDiagram-v2`；旧 `stateDiagram` 标注为 Older renderer，保留兼容但新特性（复合状态、并发分区、`note`、`classDef`，以及 v12 起的 neo 外观与 ELK 布局）均以 v2 为准。本节示例统一使用 v2。

* 关键字：`stateDiagram-v2`；状态：稳定，v8.13+，适合状态机、生命周期与并发流程
* 开始节点和结束节点通过 `[*]` 声明
* 状态描述语法：`state "状态描述性文字" as 状态ID` 或 `状态ID : 状态描述性文字`
* 状态转换：`状态ID1 --> 状态ID2`；带描述：`状态ID1 --> 状态ID2 : 状态描述性文字`
* 状态嵌套：用大括号 `{ }` 描述子状态

**语法**

````markdown
```mermaid
stateDiagram-v2
    [*] --> 第一层
    第一层 --> 第二层
    第一层 --> 第三层

    state 第一层 {
        [*] --> 第一层子节点
        第一层子节点 --> [*]
    }
    state 第二层 {
        [*] --> 第二层子节点
        第二层子节点 --> [*]
    }
    state 第三层 {
        [*] --> 第三层子节点
        第三层子节点 --> [*]
        state 第三层子节点 {
            [*] --> 第四层子节点
            第四层子节点 --> [*]
        }
    }
```
````

**效果**

```mermaid
stateDiagram-v2
    [*] --> 第一层
    第一层 --> 第二层
    第一层 --> 第三层

    state 第一层 {
        [*] --> 第一层子节点
        第一层子节点 --> [*]
    }
    state 第二层 {
        [*] --> 第二层子节点
        第二层子节点 --> [*]
    }
    state 第三层 {
        [*] --> 第三层子节点
        第三层子节点 --> [*]
        state 第三层子节点 {
            [*] --> 第四层子节点
            第四层子节点 --> [*]
        }
    }
```

使用 `<<fork>>` 描述分支，使用 `<<join>>` 描述聚合。

**语法**

````markdown
```mermaid
stateDiagram-v2
    state 分支 <<fork>>
        分支 --> 分支2
        分支 --> 分支3

    state 合并 <<join>>
        分支2 --> 合并
        分支3 --> 合并

    [*] --> 分支
    合并 --> 状态4
    状态4 --> [*]
```
````

**效果**

```mermaid
stateDiagram-v2
    state 分支 <<fork>>
        分支 --> 分支2
        分支 --> 分支3

    state 合并 <<join>>
        分支2 --> 合并
        分支3 --> 合并

    [*] --> 分支
    合并 --> 状态4
    状态4 --> [*]
```

下图把订单履约过程写成状态机，演示分支与终态的组合。

**语法**

````markdown
```mermaid
stateDiagram-v2
    [*] --> 下单成功
    下单成功 --> 备货
    备货 --> 出货中
    state 出货中 <<fork>>
        出货中 --> 出货失败
        出货失败 --> [*]

        出货中 --> 出货确认
        出货确认 --> 出货完毕
        出货完毕 --> 订单完成
        订单完成 --> [*]
```
````

**效果**

```mermaid
stateDiagram-v2
    [*] --> 下单成功
    下单成功 --> 备货
    备货 --> 出货中
    state 出货中 <<fork>>
        出货中 --> 出货失败
        出货失败 --> [*]

        出货中 --> 出货确认
        出货确认 --> 出货完毕
        出货完毕 --> 订单完成
        订单完成 --> [*]
```

对于同步完成的状态转换，可以用 `--` 符号声明并行效果，把互不干扰的两组状态画在同一个复合状态内。

**语法**

````markdown
```mermaid
stateDiagram-v2
    [*] --> 激活状态

    state 激活状态 {
        [*] --> NumLock关
        NumLock关 --> NumLock开 : 按下 NumLock 键
        NumLock开 --> NumLock关 : 按下 NumLock 键
        --
        [*] --> CapsLock关
        CapsLock关 --> CapsLock开 : 按下 CapsLock 键
        CapsLock开 --> CapsLock关 : 按下 CapsLock 键
    }
```
````

**效果**

```mermaid
stateDiagram-v2
    [*] --> 激活状态

    state 激活状态 {
        [*] --> NumLock关
        NumLock关 --> NumLock开 : 按下 NumLock 键
        NumLock开 --> NumLock关 : 按下 NumLock 键
        --
        [*] --> CapsLock关
        CapsLock关 --> CapsLock开 : 按下 CapsLock 键
        CapsLock开 --> CapsLock关 : 按下 CapsLock 键
    }
```

备注分单行与多行两种：单行 `note <left|right> of 状态ID : 备注内容`；多行以 `note <left|right> of 状态ID` 起、`end note` 收尾。

**语法**

````markdown
```mermaid
stateDiagram-v2
    状态1 --> 状态2
    note left of 状态1 : 左侧描述
    note right of 状态2
        右侧描述
    end note
```
````

**效果**

```mermaid
stateDiagram-v2
    状态1 --> 状态2
    note left of 状态1 : 左侧描述
    note right of 状态2
        右侧描述
    end note
```

#### 4.2.3 泳道图 `swimlane-beta / flowchart 子图`

* 关键字：`swimlane-beta / flowchart 子图`；状态：实验性
* 用于把跨角色、跨团队的流程按责任方分栏展示
* 官方目前主要用 `flowchart` 的 `subgraph` 实现：每个 `subgraph` 是一条泳道，泳道之间用普通连线衔接
* `swimlane-beta` 是实验性关键字，支持度取决于宿主版本
* 泳道内可继续使用节点形状、条件分支与样式
* 若宿主不支持，退回 [4.1.3 兼容性与渲染兜底](#413-官方图类型完整清单)

**语法**

````markdown
```mermaid
flowchart LR
    subgraph 开发
        A1[编码] --> A2[自测]
    end
    subgraph 测试
        B1[用例] --> B2[回归]
    end
    A2 --> B1
```
````

**效果**

```mermaid
flowchart LR
    subgraph 开发
        A1[编码] --> A2[自测]
    end
    subgraph 测试
        B1[用例] --> B2[回归]
    end
    A2 --> B1
```

#### 4.2.4 Agent 流程图 `agentflow`

* 关键字：`agentflow`；状态：实验性，`mermaid-v12.4.1` 实测可用
* 用于描述 AI Agent 的任务编排：一个 `flow` 块代表一个 Agent，块内节点按执行顺序连接，以 `end` 收尾
* 顶层声明带方向，例如 `agentflow TB`；`flow 名称["显示名"]` 定义 Agent
* 节点用 `@{ shape: ... }` 指定类型，常用 `input`（输入）、`task`（任务）、`tool`（工具调用）、`decision`（判断）
* 块内用 `-->` 连接节点，可连续写 `A --> B --> C`
* 该图类型较新，旧捆绑的 Mermaid 版本不支持

**语法**

````markdown
```mermaid
agentflow TB
  flow reviewer["Review Agent"]
    changes["Gather changes"]@{ shape: input }
    analyse["Analyse diff"]@{ shape: task }
    lint["run_linter"]@{ shape: tool }
    ok["Clean?"]@{ shape: decision }

    changes --> analyse --> lint --> ok
  end
```
````

**效果**

```mermaid
agentflow TB
  flow reviewer["Review Agent"]
    changes["Gather changes"]@{ shape: input }
    analyse["Analyse diff"]@{ shape: task }
    lint["run_linter"]@{ shape: tool }
    ok["Clean?"]@{ shape: decision }

    changes --> analyse --> lint --> ok
  end
```

### 4.3 结构与交互图

描述系统由哪些元素组成、元素之间如何关联与按时间顺序交互。

#### 4.3.1 时序图 `sequenceDiagram`

绘制时序图必须包含类型声明、对象及消息三个部分。

* 角色：使用关键字 `participant` 定义
    * 角色名也是角色 ID（可省略定义）：`participant 角色`
    * 角色名和角色 ID 分开：`participant 角色ID as 角色名`
* 连线

| 类型 | 实线 | 虚线 |
| --- | --- | --- |
| 无箭头 | `->` | `-->` |
| 有箭头 | `->>` | `-->>` |
| 有 x 号 | `-x` | `--x` |

* 备注

| 表述 |
| --- |
| `Note left of 角色ID: 左侧备注` |
| `Note right of 角色ID: 右侧备注` |
| `Note over 角色ID: 当中备注` |
| `Note over 角色ID1, 角色ID2: 当中备注` |

* 活动期：`activate 角色ID` 激活控制焦点，`deactivate 角色ID` 结束；也可在连线后加 `+` / `-`
* 循环：`loop describing_text ... end`
* 条件：`alt describing_text ... else describing_text ... end`
* 可选与并行：`opt ... end`、`par ... and ... end`、`critical ... option ... end`、`break ... end`，全部以 `end` 收尾，可嵌套
* 可用 `autonumber` 自动编号，`rect rgb(...)` 高亮一段区间

**语法**

````markdown
```mermaid
sequenceDiagram
    participant A
    Note left of A: 左侧备注
    Note right of B: 右侧备注
    Note over A, B: 当中备注
    A->B: 无箭头实线
    A-->B: 无箭头虚线
    A->>B: 有箭头实线
    A-->>B: 有箭头虚线
    A-xB: 有箭头实线，加上叉
    A--xB: 有箭头虚线，加上叉
```
````

**效果**

```mermaid
sequenceDiagram
    participant A
    Note left of A: 左侧备注
    Note right of B: 右侧备注
    Note over A, B: 当中备注
    A->B: 无箭头实线
    A-->B: 无箭头虚线
    A->>B: 有箭头实线
    A-->>B: 有箭头虚线
    A-xB: 有箭头实线，加上叉
    A--xB: 有箭头虚线，加上叉
```

下图把认证、课程列表与成绩查询组合成完整的请求流程，演示 `opt` / `alt` 嵌套与 `+` / `-` 激活简写。

**语法**

````markdown
```mermaid
sequenceDiagram
    participant a as 学生
    participant b as 教务系统
    participant c as 课程
    participant d as 成绩

    opt 认证
        a->>b: 用户名/密码
        activate b
        alt 正确
            b->>a: 下一步操作
        else 错误
            b->>a: 密码错误，请重试
        end
        deactivate b
    end
    a->>+b: 请求课程列表
    b->>+c: 获取课程列表
    c-->>-b: 返回课程列表
    b->>+d: 获取成绩信息
    d-->>-b: 返回成绩信息
    b-->>-a: 显示成绩
```
````

**效果**

```mermaid
sequenceDiagram
    participant a as 学生
    participant b as 教务系统
    participant c as 课程
    participant d as 成绩

    opt 认证
        a->>b: 用户名/密码
        activate b
        alt 正确
            b->>a: 下一步操作
        else 错误
            b->>a: 密码错误，请重试
        end
        deactivate b
    end
    a->>+b: 请求课程列表
    b->>+c: 获取课程列表
    c-->>-b: 返回课程列表
    b->>+d: 获取成绩信息
    d-->>-b: 返回成绩信息
    b-->>-a: 显示成绩
```

#### 4.3.2 类图 `classDiagram`

类是类图的核心组成，成员包括属性、方法与扩展信息。一个类实例由三层组成：最顶端是类名，中间是属性，最下层是方法。

* 使用 `:` 表示类成员，也可以用 `{ }` 描述成员
* 区分属性与方法依赖于是否以小括号 `()` 结尾，无括号解释为属性，有括号解释为方法
* `+` public、`-` private、`#` protected、`~` package/internal
* 方法小括号结尾处增加数据类型描述，可给方法设置入参及返回值
* 箭头关系语法：`[类A][箭头][类B]: 可选的标签文字`

| 语法 | 关系 |
| --- | --- |
| `--\|>` `<\|--` | 继承关系 |
| `--*` `*--` | 组成关系 |
| `--o` `o--` | 集合关系 |
| `-->` `<--` | 关联关系 |
| `--` | 实现连接 |
| `..>` `<..` | 依赖关系 |
| `..\|>` `<\|..` | 实现关系 |
| `..` | 虚线连接 |

**语法**

````markdown
```mermaid
classDiagram
    classA --|> classB : 继承
    classC --* classD : 组成
    classE --o classF : 集合
    classG --> classH : 关联
    classI -- classJ : 实线连接
    classK ..> classL : 依赖
    classM ..|> classN : 实现
    classO .. classP : 虚线连接
```
````

**效果**

```mermaid
classDiagram
    classA --|> classB : 继承
    classC --* classD : 组成
    classE --o classF : 集合
    classG --> classH : 关联
    classI -- classJ : 实线连接
    classK ..> classL : 依赖
    classM ..|> classN : 实现
    classO .. classP : 虚线连接
```

下例用 `{ }` 声明成员，并用 `<|--` 表达继承。

**语法**

````markdown
```mermaid
classDiagram
    Animal <|-- Duck
    Animal <|-- Fish
    Animal <|-- Zebra

    Animal: +int age
    Animal: +String gender
    Animal: +isMammal()
    Animal: +mate()

    class Duck {
        +String beakColor
        +swim()
        +quack()
    }

    class Fish {
        -int sizeInFeet
        -canEat()
    }

    class Zebra {
        +bool is_wild
        +run()
    }
```
````

**效果**

```mermaid
classDiagram
    Animal <|-- Duck
    Animal <|-- Fish
    Animal <|-- Zebra

    Animal: +int age
    Animal: +String gender
    Animal: +isMammal()
    Animal: +mate()

    class Duck {
        +String beakColor
        +swim()
        +quack()
    }

    class Fish {
        -int sizeInFeet
        -canEat()
    }

    class Zebra {
        +bool is_wild
        +run()
    }
```

#### 4.3.3 ER 图 `erDiagram`

* 关键字：`erDiagram`；状态：稳定，v9.1
* 用于数据库实体关系建模，实体名通常大写，关系写在两个实体之间
* 基数符号：`||` 恰好一个、`o|` 零或一个、`}o` 零或多个、`}|` 一个或多个；左右两侧分别描述两端
* 关系语法 `A ||--o{ B : 标签`，冒号后写关系说明
* 实体属性写在 `实体名 { ... }` 块内，每行 `类型 名称`，可加 `PK` / `FK` / `UK` 与注释
* 适合画表结构、一对一/一对多关系

**语法**

````markdown
```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--|{ LINE-ITEM : contains
    CUSTOMER {
        string name
        string email
    }
```
````

**效果**

```mermaid
erDiagram
    CUSTOMER ||--o{ ORDER : places
    ORDER ||--|{ LINE-ITEM : contains
    CUSTOMER {
        string name
        string email
    }
```

#### 4.3.4 C4 架构图 `C4Context 等`

* 关键字：`C4Context 等`；状态：实验起于 v8.2
* C4 是一套软件架构表达方法，五个关键字对应五个层次：`C4Context`（上下文）、`C4Container`（容器）、`C4Component`（组件）、`C4Dynamic`（动态）、`C4Deployment`（部署）
* 元素用 `Person(别名, "标签", "描述")`、`System(...)`、`System_Ext(...)`、`SystemDb(...)` 声明
* 边界用 `Enterprise_Boundary(别名, "标签") { ... }`、`System_Boundary(...) { ... }` 嵌套
* 关系用 `Rel(来源, 目标, "说明", "技术")`；`UpdateRelStyle` 可调整线条样式
* `title` 写标题，`UpdateLayoutConfig` 调整列数；大括号必须成对

**语法**

````markdown
```mermaid
C4Context
    title System Context
    Person(customer, "Banking Customer")
    System(banking, "Internet Banking System")
    System_Ext(email, "E-mail system")
    Rel(customer, banking, "Uses")
    Rel(banking, email, "Sends e-mail")
```
````

**效果**

```mermaid
C4Context
    title System Context
    Person(customer, "Banking Customer")
    System(banking, "Internet Banking System")
    System_Ext(email, "E-mail system")
    Rel(customer, banking, "Uses")
    Rel(banking, email, "Sends e-mail")
```

#### 4.3.5 架构图 `architecture-beta`

* 关键字：`architecture-beta`；状态：v11.1
* 带图标的部署结构图，内置 cloud、server、database、disk、internet 等图标
* `group 组名(图标)[标题]` 定义分组，`service 服务名(图标)[标题] in 组名` 定义服务
* 连线用 `服务1:L -- R:服务2` 指定端口（L/R/T/B 分别代表左右上下），也可写 `服务1 -- 服务2` 由布局自动选边
* `junction` 可定义汇合点；组与组之间也能连线
* 适合画云上部署拓扑；图标依赖宿主图标包

**语法**

````markdown
```mermaid
architecture-beta
    group api(cloud)[API]

    service db(database)[Database] in api
    service disk1(disk)[Storage] in api
    service disk2(disk)[Storage] in api
    service server(server)[Server] in api

    db:L -- R:server
    disk1:T -- B:server
    disk2:T -- B:db
```
````

**效果**

```mermaid
architecture-beta
    group api(cloud)[API]

    service db(database)[Database] in api
    service disk1(disk)[Storage] in api
    service disk2(disk)[Storage] in api
    service server(server)[Server] in api

    db:L -- R:server
    disk1:T -- B:server
    disk2:T -- B:db
```

#### 4.3.6 用例图 `usecase-beta`

* 关键字：`usecase-beta`；状态：实验性，`mermaid-v12.4.1` 实测可用
* `actor 名称("显示名")` 定义参与者，`systemBoundary "标题" ... end` 定义系统边界
* 边界内用 `用例名("显示名")` 声明用例
* `actor --> 用例` 表示参与者与用例的关联，可加标签
* `direction LR` / `direction TB` 控制排布方向
* 适合表达系统功能范围与外部角色；旧捆绑的 Mermaid 版本不支持

**语法**

````markdown
```mermaid
usecase-beta
direction LR
actor Customer("Customer")
systemBoundary "Order system"
  Checkout("Place order")
end
Customer --> Checkout
```
````

**效果**

```mermaid
usecase-beta
direction LR
actor Customer("Customer")
systemBoundary "Order system"
  Checkout("Place order")
end
Customer --> Checkout
```

#### 4.3.7 ZenUML `zenuml`

* 关键字：`zenuml`；状态：实验性，`mermaid-v12.4.1` 实测可用
* 与 `sequenceDiagram` 是两套语法：异步消息写 `A->B: 消息文本`，同步调用写 `A.method()` 并用 `{}` 包裹调用体
* 参与者随消息隐式声明，也可用 `A as Alice` 定义别名，或用 `@Actor` / `@Database` 等注解改变外观
* `if(条件) { ... } else { ... }` 表达分支，`while(条件) { ... }`、`opt { ... }`、`par { ... }` 表达循环、可选与并行
* `// 注释` 写在消息上方，支持 Markdown；同步调用的返回值用 `return 值`，异步回复可用 `@return A->B: 结果`
* `title` 设置标题；适合用接近代码的写法描述对象间调用顺序，旧捆绑版本不支持

**语法**

````markdown
```mermaid
zenuml
    title Order lookup
    // 注释渲染在消息上方，支持 Markdown
    Alice->OrderService.getOrder() {
        OrderService->Repository: findById
        if(found) {
            return order
        } else {
            return empty
        }
    }
```
````

**效果**

```mermaid
zenuml
    title Order lookup
    // 注释渲染在消息上方，支持 Markdown
    Alice->OrderService.getOrder() {
        OrderService->Repository: findById
        if(found) {
            return order
        } else {
            return empty
        }
    }
```

#### 4.3.8 需求图 `requirementDiagram`

* 关键字：`requirementDiagram`；状态：稳定，v9.3
* 源自 SysML，用于需求跟踪与验证关系
* `requirement 名称 { ... }` 定义需求，块内写 `id:`、`text:`、`risk:`（high/medium/low）、`verifymethod:`（test/analysis/inspection/demonstration）
* `element 名称 { type: ... }` 定义实现元素；也支持 `functionalRequirement`、`performanceRequirement`、`interfaceRequirement`、`physicalRequirement`、`designConstraint` 等类型
* 关系用 `- satisfies ->`、`- contains ->`、`- verifies ->`、`- refines ->`、`- traces ->`、`- copies ->` 表示
* 适合把需求、设计元素与测试用例串成一条可追溯链

**语法**

````markdown
```mermaid
    requirementDiagram

    requirement test_req {
    id: 1
    text: the test text.
    risk: high
    verifymethod: test
    }

    element test_entity {
    type: simulation
    }

    test_entity - satisfies -> test_req
```
````

**效果**

```mermaid
    requirementDiagram

    requirement test_req {
    id: 1
    text: the test text.
    risk: high
    verifymethod: test
    }

    element test_entity {
    type: simulation
    }

    test_entity - satisfies -> test_req
```

#### 4.3.9 数据包图 `packet / packet-beta`

* 关键字：`packet / packet-beta`；状态：v11.0
* 用于描述二进制协议报文的位域划分
* 每行写 `起始位-结束位: "字段名"`，也可用 `+N` 表示相对位宽
* `title` 设置标题；字段按声明顺序从 0 开始排列，位数总和决定报文宽度
* 适合画 TCP/IP 头部、寄存器位域、文件格式布局
* `packet` 与早期 `packet-beta` 等价；中文标签在部分版本可能不显示，建议用英文

**语法**

````markdown
```mermaid
packet-beta
    title TCP Packet
    0-15: "Source Port"
    16-31: "Destination Port"
    32-63: "Sequence Number"
```
````

**效果**

```mermaid
packet-beta
    title TCP Packet
    0-15: "Source Port"
    16-31: "Destination Port"
    32-63: "Sequence Number"
```

### 4.4 层级与布局图

靠缩进或网格表达层级、目录与版面，不需要箭头与关系连线。

#### 4.4.1 思维导图 `mindmap`

* 关键字：`mindmap`；状态：稳定，v9.1
* 根节点写在最前，其后各行靠缩进逐层展开，适合头脑风暴与知识梳理
* 思维导图使用不同的缩进表示父子关系，没有箭头和连线符号
* 节点可以直接写文本（同时作为 ID 与显示文本），也可以用 `节点ID 左符号 节点显示文本 右符号` 指定形状
* 节点形状与 4.2.1 节所述的流程图相同
* 可以用 `::icon(图标代码)` 给节点增加小图片，图标代码使用 [Font Awesome 5](https://fontawesome.com/v5/search?o=r&m=free)

**语法**

````markdown
```mermaid
mindmap
  根((根))
    起源
      悠久的历史
      ::icon(fa fa-book)
      普及
        英国流行心理学作家托尼·布赞
    研究
      关于有效性和特点
      关于自动创建
        使用
          创作技巧
          战略规划
          参数映射
    工具
      笔和纸
      Mermaid绘图
```
````

**效果**

```mermaid
mindmap
  根((根))
    起源
      悠久的历史
      ::icon(fa fa-book)
      普及
        英国流行心理学作家托尼·布赞
    研究
      关于有效性和特点
      关于自动创建
        使用
          创作技巧
          战略规划
          参数映射
    工具
      笔和纸
      Mermaid绘图
```

#### 4.4.2 目录树 `treeView-beta`

* 关键字：`treeView-beta`；状态：新
* 直接用 Unicode 树形字符（`├──`、`└──`、`│`）描述文件与目录结构，所见即所得
* 每行一个节点，靠缩进与连接符表达层级，末尾 `/` 表示目录
* 配合图标插件可为节点附加文件类型图标
* 适合在文档中展示工程目录、包结构，比代码块里的 ASCII 树更美观
* 关键字带 `-beta` 后缀

**语法**

````markdown
```mermaid
treeView-beta
├── src/
│   ├── index.ts
│   └── utils.ts
├── package.json
└── README.md
```
````

**效果**

```mermaid
treeView-beta
├── src/
│   ├── index.ts
│   └── utils.ts
├── package.json
└── README.md
```

#### 4.4.3 方块图 `block / block-beta`

* 关键字：`block / block-beta`；状态：beta，v11.0
* 与自动排版的图不同，方块图由作者手动指定网格：`columns N` 定义列数
* 节点按书写顺序逐个填入网格；`space` 占一个空位
* `block:ID ... end` 定义可整体参与连线的块组，`blockArrowId<["标签"]>(down)` 画方向箭头
* 支持 `-->` 连线和 `style 节点ID` 样式
* 适合画版面示意、模块占位图；`block` 与早期 `block-beta` 等价

**语法**

````markdown
```mermaid
block
columns 1
  db(("DB"))
  blockArrowId6<["&nbsp;&nbsp;&nbsp;"]>(down)
  block:ID
    A
    B["A wide one in the middle"]
    C
  end
  space
  D
  ID --> D
  C --> D
  style B fill:#969,stroke:#333,stroke-width:4px
```
````

**效果**

```mermaid
block
columns 1
  db(("DB"))
  blockArrowId6<["&nbsp;&nbsp;&nbsp;"]>(down)
  block:ID
    A
    B["A wide one in the middle"]
    C
  end
  space
  D
  ID --> D
  C --> D
  style B fill:#969,stroke:#333,stroke-width:4px
```

#### 4.4.4 铁路语法图 `railroad-ebnf-beta`

* 关键字：`railroad-ebnf-beta`；状态：新
* 用 EBNF 规则描述形式语法，渲染成铁路图（语法图）
* 每条规则写成 `名称 = 表达式 ;`，以分号结束
* `|` 表示选择分支，双引号内是终结符，方括号与花括号可表示可选与重复
* `title "标题"` 给图加标题；关键字带 `-ebnf-beta` 后缀，不能省略
* 适合写协议格式、命令行参数、语言文法

**语法**

````markdown
```mermaid
railroad-ebnf-beta
title "Digit Definition"

digit = "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" ;
```
````

**效果**

```mermaid
railroad-ebnf-beta
title "Digit Definition"

digit = "0" | "1" | "2" | "3" | "4" | "5" | "6" | "7" | "8" | "9" ;
```

### 4.5 项目、流程与分析图

围绕时间、排期、体验与决策框架组织内容，适合项目管理与复盘分析。

#### 4.5.1 甘特图 `gantt`

基本的甘特图由标题 `title`、日期格式约定 `dateFormat`、分组及任务 `section` 三部分组成。一张图表可以包含多个分组，一个分组内可以定义多个任务。

* 关键字：`gantt`；状态：稳定，v8，适合项目排期、里程碑与依赖跟踪
* 任务定义格式：`<任务名> : [任务状态], [任务ID], [前置任务], <周期>`，其中任务名和周期是必要项
* 任务状态：`done` 已完成、`active` 正在进行、`crit` 关键任务；默认未开始；默认前置任务为上一个任务，可用 `after task` 指定
* 时间单位支持 `d`（天）、`h`（小时）、`y`（年）；`excludes weekends` 排除周末，`axisFormat %b %d` 设置坐标轴格式
* `milestone` 标记里程碑，`todayMarker` 控制今日竖线

**语法**

````markdown
```mermaid
gantt
    title                甘特图实例
    dateFormat           YYYY-MM-DD

    section 基本任务
    已完成任务            :done,    des1, 2014-01-06, 2014-01-08
    进行中任务            :active,  des2, 2014-01-09, 3d
    未开始任务1           :         des3, after des2, 5d
    未开始任务2           :         des4, after des3, 5d

    section 紧急任务
    已完成紧急任务        :crit, done, 2014-01-06, 24h
    已完成紧急任务1       :crit, done, after des1, 2d
    进行中紧急任务2       :crit, active, 3d
    未开始紧急任务3       :crit, 5d
    未开始一般任务4       :2d
    未开始一般任务5       :1d

    section 文档编写
    进行中文档任务1       :active, a1, after des1, 3d
    未开始文档任务2       :after a1, 20h
    未开始文档任务3       :doc1, after a1, 48h

    section 其他部分
    其他任务1            :after doc1, 3d
    其他任务2            :20h
    其他任务3            :48h
```
````

**效果**

```mermaid
gantt
    title                甘特图实例
    dateFormat           YYYY-MM-DD

    section 基本任务
    已完成任务            :done,    des1, 2014-01-06, 2014-01-08
    进行中任务            :active,  des2, 2014-01-09, 3d
    未开始任务1           :         des3, after des2, 5d
    未开始任务2           :         des4, after des3, 5d

    section 紧急任务
    已完成紧急任务        :crit, done, 2014-01-06, 24h
    已完成紧急任务1       :crit, done, after des1, 2d
    进行中紧急任务2       :crit, active, 3d
    未开始紧急任务3       :crit, 5d
    未开始一般任务4       :2d
    未开始一般任务5       :1d

    section 文档编写
    进行中文档任务1       :active, a1, after des1, 3d
    未开始文档任务2       :after a1, 20h
    未开始文档任务3       :doc1, after a1, 48h

    section 其他部分
    其他任务1            :after doc1, 3d
    其他任务2            :20h
    其他任务3            :48h
```

#### 4.5.2 时间线 `timeline`

* 关键字：`timeline`；状态：稳定，v10.2
* 按时间顺序罗列事件，比甘特图更轻，只管先后不管排期
* `title` 设置标题；每行 `时期 : 事件`，同一时期的多行事件可省略左侧时期
* `section` 可把时间线按阶段分组
* 适合写版本演进、公司大事记、技术迭代史
* 时间标签可以是年份、日期或任意字符串

**语法**

````markdown
```mermaid
timeline
    title History of Social Media Platform
    2002 : LinkedIn
    2004 : Facebook
         : Google
    2005 : YouTube
    2006 : Twitter
```
````

**效果**

```mermaid
timeline
    title History of Social Media Platform
    2002 : LinkedIn
    2004 : Facebook
         : Google
    2005 : YouTube
    2006 : Twitter
```

#### 4.5.3 Git 图 `gitGraph`

* 关键字：`gitGraph`；状态：稳定，v9.4
* 用 `commit` 生成提交，可带 `id: "标识"`、`tag: "版本"`、`type: HIGHLIGHT | REVERSE | NORMAL`
* `branch 分支名` 创建分支，`checkout 分支名` 切换，`merge 分支名` 合并，`cherry-pick id:"..."` 挑选提交
* 默认主线为 `main`；`gitGraph LR` / `TB` 可改方向
* 适合画分支策略、发布流程；凡是有主线、支线最终并回主线的过程都能用它表达

**语法**

````markdown
```mermaid
---
title: Example Git diagram
---
gitGraph
   commit
   commit
   branch develop
   checkout develop
   commit
   commit
   checkout main
   merge develop
   commit
   commit
```
````

**效果**

```mermaid
---
title: Example Git diagram
---
gitGraph
   commit
   commit
   branch develop
   checkout develop
   commit
   commit
   checkout main
   merge develop
   commit
   commit
```

#### 4.5.4 看板图 `kanban`

* 关键字：`kanban`；状态：新
* 靠缩进表达列与卡片：顶格 `列ID[列标题]`，缩进一级 `卡片ID[卡片文本]`
* 卡片后可加元数据块 `@{ assigned: "负责人", priority: "High", ticket: "ISSUE-1" }`
* 列内可继续缩进子卡片，适合表达待办 / 进行中 / 已完成
* 语法与思维导图一样靠缩进，但多出属性块
* 适合 Sprint 任务板、需求池

**语法**

````markdown
```mermaid
kanban
  column1[Column Title]
    task1[Task Description]
```
````

**效果**

```mermaid
kanban
  column1[Column Title]
    task1[Task Description]
```

#### 4.5.5 用户旅程图 `journey`

* 关键字：`journey`；状态：稳定，v9
* 描述用户完成一件事的各个触点及满意度
* `title` 设置标题，`section 阶段名` 划分阶段
* 每行 `任务名: 评分: 参与者`，评分为 1–5，多个参与者用逗号分隔
* 渲染时按阶段把任务铺成时间线，并用表情表示满意度
* 适合体验地图、服务设计、流程痛点梳理

**语法**

````markdown
```mermaid
journey
    title 我的工作日
    section 上班
      泡茶: 5: 我
      上楼: 3: 我
      工作: 1: 我, 猫
    section 下班
      下楼: 5: 我
      坐下: 5: 我
```
````

**效果**

```mermaid
journey
    title 我的工作日
    section 上班
      泡茶: 5: 我
      上楼: 3: 我
      工作: 1: 我, 猫
    section 下班
      下楼: 5: 我
      坐下: 5: 我
```

#### 4.5.6 事件建模图 `eventmodeling`

* 关键字：`eventmodeling`；状态：新
* 用于事件驱动架构，描述 UI、命令、事件与读模型之间的流转
* 每行 `tf <序号> <类型> <名称>` 定义一个时间框元素，类型常用 `ui`、`cmd`、`evt`、`rm`（读模型）
* 序号决定横向排列顺序，可续写 `tf` 行扩展流程
* 适合 CQRS / Event Sourcing 系统设计
* 属较新的图类型，部分渲染器对中文标签支持有限

**语法**

````markdown
```mermaid
eventmodeling

tf 01 ui CartUI
tf 02 cmd AddItem
tf 03 evt ItemAdded
```
````

**效果**

```mermaid
eventmodeling

tf 01 ui CartUI
tf 02 cmd AddItem
tf 03 evt ItemAdded
```

#### 4.5.7 鱼骨图 `ishikawa-beta`

* 关键字：`ishikawa-beta`；状态：新
* 又称石川图、因果图，用于从结果反推成因
* 第一行是「结果」，随后缩进一级是主因，再缩进一级是子因
* 不需要连线符号，层级完全由缩进决定
* 适合质量分析、故障复盘、根因归类
* 关键字带 `-beta` 后缀

**语法**

````markdown
```mermaid
ishikawa-beta
    Blurry Photo
    Process
        Out of focus
        Shutter speed too slow
        Protective film not removed
        Beautification filter applied
    User
        Shaky hands
    Equipment
        LENS
            Inappropriate lens
            Damaged lens
            Dirty lens
        SENSOR
            Damaged sensor
            Dirty sensor
    Environment
        Subject moved too quickly
        Too dark
```
````

**效果**

```mermaid
ishikawa-beta
    Blurry Photo
    Process
        Out of focus
        Shutter speed too slow
        Protective film not removed
        Beautification filter applied
    User
        Shaky hands
    Equipment
        LENS
            Inappropriate lens
            Damaged lens
            Dirty lens
        SENSOR
            Damaged sensor
            Dirty sensor
    Environment
        Subject moved too quickly
        Too dark
```

#### 4.5.8 Wardley 地图 `wardley-beta`

* 关键字：`wardley-beta`；状态：新
* 横轴是演化程度（从全新到商品化），纵轴是与用户的距离（价值链可见性）
* `anchor 名称 [x, y]` 定义用户锚点，`component 名称 [x, y]` 定义组件，坐标取 0–1
* `A -> B` 表示依赖关系，`evolve 名称 0.62` 标注组件沿演化轴的位置
* `note "说明" [x, y]` 添加注释；`title` 设置标题
* 适合做技术战略与自建/采购分析

**语法**

````markdown
```mermaid
wardley-beta
title Tea Shop Value Chain

anchor Business [0.95, 0.63]
component Cup of Tea [0.79, 0.61]
component Tea [0.63, 0.81]
component Hot Water [0.52, 0.80]
component Kettle [0.43, 0.35]
component Power [0.10, 0.70]

Business -> Cup of Tea
Cup of Tea -> Tea
Cup of Tea -> Hot Water
Hot Water -> Kettle
Kettle -> Power

evolve Kettle 0.62
evolve Power 0.89

note "Standardising power allows Kettles to evolve faster" [0.30, 0.49]
```
````

**效果**

```mermaid
wardley-beta
title Tea Shop Value Chain

anchor Business [0.95, 0.63]
component Cup of Tea [0.79, 0.61]
component Tea [0.63, 0.81]
component Hot Water [0.52, 0.80]
component Kettle [0.43, 0.35]
component Power [0.10, 0.70]

Business -> Cup of Tea
Cup of Tea -> Tea
Cup of Tea -> Hot Water
Hot Water -> Kettle
Kettle -> Power

evolve Kettle 0.62
evolve Power 0.89

note "Standardising power allows Kettles to evolve faster" [0.30, 0.49]
```

#### 4.5.9 Cynefin 图 `cynefin-beta`

* 关键字：`cynefin-beta`；状态：新
* 按 Cynefin 框架把问题分入五个域：`clear`（清晰）、`complicated`（繁杂）、`complex`（复杂）、`chaotic`（混乱）、`confusion`（困惑）
* 每个域下缩进写该域的应对条目，域名独占一行
* `title` 设置标题；域的排列由渲染器决定
* 适合决策分类、事故响应策略梳理

**语法**

````markdown
```mermaid
cynefin-beta
  title Incident Response

  complex
    "Investigate root cause"
    "Run chaos experiment"

  complicated
    "Analyze performance data"
    "Expert review needed"

  clear
    "Restart service"
    "Apply known fix"

  chaotic
    "Page on-call immediately"

  confusion
    "Unknown failure mode"
```
````

**效果**

```mermaid
cynefin-beta
  title Incident Response

  complex
    "Investigate root cause"
    "Run chaos experiment"

  complicated
    "Analyze performance data"
    "Expert review needed"

  clear
    "Restart service"
    "Apply known fix"

  chaotic
    "Page on-call immediately"

  confusion
    "Unknown failure mode"
```

### 4.6 数据图表

把数值直接写进图里，由渲染器计算占比、坐标、面积或流量带宽。

#### 4.6.1 饼图 `pie`

饼图包含标题、内容名称和内容权重三个元素；内容权重会在渲染时自动转换为百分比并显示在饼图上。`pie showData` 可直接显示数值。

* 关键字：`pie`；状态：稳定，v8
* 首行 `pie` 或 `pie showData` 声明图类型，`title 标题` 单独一行写标题
* 每行写 `"标签" : 数值`，标签用双引号可含空格与中文，数值必须是正数
* 各扇区占比由渲染器按数值之和自动换算，无需自行写百分比
* 适合表达组成占比、份额分布；不支持多组数据叠加，多组对比请用 `xychart-beta`

**语法**

````markdown
```mermaid
pie title 宠物的选择
    "狗" : 500
    "猫" : 300
    "其它" : 100
```
````

**效果**

```mermaid
pie title 宠物的选择
    "狗" : 500
    "猫" : 300
    "其它" : 100
```

#### 4.6.2 XY 图 `xychart-beta`

* 关键字：`xychart-beta`；状态：实验性，`mermaid-v12.4.1` 实测可用
* `title` 设置标题；`x-axis [类目1, 类目2, ...]` 定义类目轴，也可写 `x-axis "名称" 起始 --> 结束` 定义数值轴
* `y-axis "名称" 最小值 --> 最大值` 定义数值轴及范围，省略范围时由数据自动推断
* `bar [值列表]` 画柱状系列，`line [值列表]` 画折线系列，两者可叠加；系列值个数应与类目个数一致
* `xychart-beta horizontal` 把柱形图改为横向；适合趋势对比与多系列对照

**语法**

````markdown
```mermaid
xychart-beta
    title "Monthly visitors"
    x-axis [Jan, Feb, Mar, Apr, May, Jun]
    y-axis "Visitors" 0 --> 5000
    bar [1200, 1800, 2600, 2400, 3900, 4600]
    line [1200, 1800, 2600, 2400, 3900, 4600]
```
````

**效果**

```mermaid
xychart-beta
    title "Monthly visitors"
    x-axis [Jan, Feb, Mar, Apr, May, Jun]
    y-axis "Visitors" 0 --> 5000
    bar [1200, 1800, 2600, 2400, 3900, 4600]
    line [1200, 1800, 2600, 2400, 3900, 4600]
```

#### 4.6.3 象限图 `quadrantChart`

* 关键字：`quadrantChart`；状态：稳定，v10
* `x-axis 左 --> 右` 与 `y-axis 下 --> 上` 定义两个维度
* `quadrant-1` 至 `quadrant-4` 分别给四个象限命名
* 每行 `条目: [x, y]` 放置一个点，坐标取 `[0..1, 0..1]`
* `title` 设置标题；点的半径、颜色可通过配置调整
* 适合优先级矩阵、竞品定位、投入产出分析

**语法**

````markdown
```mermaid
quadrantChart
    title Reach and engagement of campaigns
    x-axis Low Reach --> High Reach
    y-axis Low Engagement --> High Engagement
    quadrant-1 We should expand
    quadrant-2 Need to promote
    quadrant-3 Re-evaluate
    quadrant-4 May be improved
    Campaign A: [0.3, 0.6]
    Campaign B: [0.45, 0.23]
    Campaign C: [0.57, 0.69]
    Campaign D: [0.78, 0.34]
    Campaign E: [0.40, 0.34]
    Campaign F: [0.35, 0.78]
```
````

**效果**

```mermaid
quadrantChart
    title Reach and engagement of campaigns
    x-axis Low Reach --> High Reach
    y-axis Low Engagement --> High Engagement
    quadrant-1 We should expand
    quadrant-2 Need to promote
    quadrant-3 Re-evaluate
    quadrant-4 May be improved
    Campaign A: [0.3, 0.6]
    Campaign B: [0.45, 0.23]
    Campaign C: [0.57, 0.69]
    Campaign D: [0.78, 0.34]
    Campaign E: [0.40, 0.34]
    Campaign F: [0.35, 0.78]
```

#### 4.6.4 雷达图 `radar-beta`

* 关键字：`radar-beta`；状态：v11.6
* `axis 别名["标签"]` 定义维度，多个维度可写在一行并用逗号分隔
* `curve 别名["系列名"]{值1, 值2, ...}` 定义一条数据曲线，值的个数应与维度数一致
* `max 100` / `min 0` 定义取值范围，`ticks 5` 控制刻度数
* 可叠加多条曲线做多维度对比
* 适合能力评估、方案打分

**语法**

````markdown
```mermaid
---
title: "Grades"
---
radar-beta
  axis m["Math"], s["Science"], e["English"]
  axis h["History"], g["Geography"], a["Art"]
  curve a["Alice"]{85, 90, 80, 70, 75, 90}
  curve b["Bob"]{70, 75, 85, 80, 90, 85}

  max 100
  min 0
```
````

**效果**

```mermaid
---
title: "Grades"
---
radar-beta
  axis m["Math"], s["Science"], e["English"]
  axis h["History"], g["Geography"], a["Art"]
  curve a["Alice"]{85, 90, 80, 70, 75, 90}
  curve b["Bob"]{70, 75, 85, 80, 90, 85}

  max 100
  min 0
```

#### 4.6.5 矩形树图 `treemap-beta`

* 关键字：`treemap-beta`；状态：v11.7
* 靠缩进表达层级，面积表示占比，同时表达「谁属于谁」与「各占多大」
* 顶格 `"分区名"` 定义一级节点，缩进一级 `"叶子名": 数值` 定义带权重的叶子
* 数值必须为正数，同一层级的子项面积按数值比例分配
* 可多层缩进形成嵌套结构
* 适合磁盘占用、预算构成、代码模块规模

**语法**

````markdown
```mermaid
treemap-beta
"Category A"
    "Item A1": 10
    "Item A2": 20
"Category B"
    "Item B1": 15
    "Item B2": 25
```
````

**效果**

```mermaid
treemap-beta
"Category A"
    "Item A1": 10
    "Item A2": 20
"Category B"
    "Item B1": 15
    "Item B2": 25
```

#### 4.6.6 韦恩图 `venn-beta`

* 关键字：`venn-beta`；状态：新
* `set 名称` 定义一个集合（圆）
* `union A,B["交集标签"]` 定义两个集合的重叠区域，多个集合用逗号连接
* `title` 设置标题；集合数量越多，重叠区域越复杂
* 适合表达概念交集、能力重叠、市场覆盖
* 关键字带 `-beta` 后缀，语法只有 `set` 与 `union` 两个核心词

**语法**

````markdown
```mermaid
venn-beta
  title What makes a good feature
  set Desirable
  set Feasible
  set Viable
  union Desirable,Feasible["Buildable"]
  union Feasible,Viable["Sustainable"]
  union Desirable,Viable["Marketable"]
  union Desirable,Feasible,Viable["Ship it"]
```
````

**效果**

```mermaid
venn-beta
  title What makes a good feature
  set Desirable
  set Feasible
  set Viable
  union Desirable,Feasible["Buildable"]
  union Feasible,Viable["Sustainable"]
  union Desirable,Viable["Marketable"]
  union Desirable,Feasible,Viable["Ship it"]
```

#### 4.6.7 桑基图 `sankey-beta`

* 关键字：`sankey-beta`；状态：实验性，`mermaid-v12.4.1` 实测可用
* 采用 CSV 三列写法 `源,目标,数值`，每行一条流量，数值决定分流带宽
* 字段内含逗号时用双引号包裹，例如 `"Heating, lighting"`；空行可分组，无需逗号
* 同名节点自动合并，适合表达流量守恒与分流（能源、预算、渠道转化）
* 可用 YAML front matter 的 `config: sankey:` 段调整节点对齐、间距与配色

**语法**

````markdown
```mermaid
sankey-beta
Electricity grid,Over generation / exports,104.453
Electricity grid,Heating and cooling - homes,113.726
Electricity grid,H2 conversion,27.14
```
````

**效果**

```mermaid
sankey-beta
Electricity grid,Over generation / exports,104.453
Electricity grid,Heating and cooling - homes,113.726
Electricity grid,H2 conversion,27.14
```

## 5. 数学公式

Markdown 的符号和公式一般使用 **LaTeX** 语法。本章先说明渲染引擎与定界符差异，再给出公式结构、符号速查与常用模板。

### 5.1 渲染引擎与定界符

#### 5.1.1 KaTeX 与 MathJax

MPE / crossnote 使用 [KaTeX](https://katex.org/) 或 [MathJax](https://www.mathjax.org/) 渲染数学表达式：KaTeX 性能更快，但支持的特性少于 MathJax；可在插件设置中切换渲染引擎并修改分隔符，`config.js` 中的 `katexConfig` / `mathjaxConfig` 分别传给两个引擎。Typora 使用 MathJax 并内置 mhchem 与 AMSmath；mdbook 通过 mdbook-katex 在构建期把公式预渲染成 HTML，页面无需 JavaScript。

* 行内公式（inline）用一对美元符号 `$` 包裹
* 整行公式（displayed）用一对紧挨的两个美元符号 `$$` 包裹
* mdbook 使用 `mdbook-katex` 插件，美元符和公式之间一定要有空格
* 公式分类索引：定界符与上下标、括号见 5.3.1–5.3.2；关系符与运算符见 5.3.3–5.3.4；希腊字母、其他字符、重音符、箭头见 5.3.5–5.3.8；矩阵与方程组见 5.3.9；多行对齐、字体、颜色、空格、宏与化学式见 5.2

#### 5.1.2 定界符与工具差异

| 写法 | mdbook（本工程 mdbook-katex） | MPE / crossnote | Typora | 说明 |
| --- | --- | --- | --- | --- |
| `$...$` 行内 | ✅ | ✅（`mathRenderingOption: 'KaTeX'`） | 🔌 需勾「内联公式」 | 最通用的行内写法 |
| `$$...$$` 行间 | ✅ | ✅ | ✅ | 建议独占一行 |
| `\(...\)` / `\[...\]` | ❌ 本工程 `mathjax-support = false` | 🔌 切 MathJax 后可用 | ✅ MathJax | 见 5.1.4 |
| `math` 围栏 | ❌ mdbook-katex 只扫描 `$` / `$$` | ✅ | ✅ | GitHub / VS Code 常用，投 mdbook 前改回 `$$` |
| 自动编号 | ❌ | 🔌 MathJax 下可 | 🔌 设置可开 | KaTeX 用 `\tag{}` 手工编号，每个环境仅限一次 |

mdbook-katex 在构建期用 Rust 的 katex crate 预渲染公式，`throw-on-error = true` 时公式写错会让构建失败。MPE 可在 KaTeX 与 MathJax 间切换；KaTeX 的 auto-render 默认不含单 `$`，自建页面时要显式加规则且必须排在 `$$` 规则之后。

#### 5.1.3 Latex 语法

- `$ \int x dx = \frac{x^2}{2} + C $` 是行内公式 $ \int x dx = \frac{x^2}{2} + C $
- `$$ \mu = \frac{1}{N} \sum_{i=0} x_i $$` 是整行公式 $$ \mu = \frac{1}{N} \sum_{i=0} x_i $$

#### 5.1.4 MathJax 语法

mdbook 的符号和公式也可以使用 **MathJax** 语法，需要将 `book.toml` 中的 `mathjax-support` 置为 `true`：行内公式用 `\\( 公式内容 \\)` 包裹，整行公式用 `\\[ 公式内容 \\]` 包裹；公式内容中使用斜杠可能需要二次转义。

**语法**

````markdown
\( \int x dx = \frac{x^2}{2} + C \)
\[ \mu = \frac{1}{N} \sum_{i=0} x_i \]
````

**效果**

本工程 `mathjax-support = false`，mdbook 会把这两行原样输出；在 MPE 切换为 MathJax 或 Typora 中，它们分别渲染为行内公式与整行公式。

本工程 `book.toml` 中 `mathjax-support = false`，因此 `\(...\)` / `\[...\]` 只在 crossnote / Typora 中生效；投 mdbook 时请改回 `$` / `$$`。`\ce{}` 化学式依赖 mhchem 扩展：Typora 与 MathJax 内置，mdbook-katex 不支持，替代写法是 `\mathrm{H_2O}` 或改用 mdbook-mathjax。

### 5.2 公式结构与排版

#### 5.2.1 多行对齐与编号

KaTeX **不支持顶层 `align` 环境**，多行对齐一律用 `aligned`；`\tag{}` 在**每个数学环境只允许出现一次**，同一个 `aligned` 内写多个会触发 `ParseError: KaTeX parse error: Multiple \tag`，逐行编号请改用行尾 `\text{(n)}`，或把每行拆成独立的 `$$...$$` 环境。`\eqref`、`\label`、`\ref` 交叉引用不支持。`leqno` / `fleqn` 只控制左右位置，不自动递增编号。行距挤时用 `\\[0.2em]` 手动撑开。

**语法**

````markdown
$$
\begin{aligned}
(a+b)^2 &= a^2 + 2ab + b^2 \quad \text{(1)} \\
(a-b)^2 &= a^2 - 2ab + b^2 \quad \text{(2)} \\[0.2em]
\nabla_\theta J(\theta) &= \mathbb{E}_{s,a}\left[ \nabla_\theta \log \pi_\theta(a|s)\, Q^\pi(s,a) \right] \quad \text{(3)}
\end{aligned}
$$
````

**效果**

$$
\begin{aligned}
(a+b)^2 &= a^2 + 2ab + b^2 \quad \text{(1)} \\
(a-b)^2 &= a^2 - 2ab + b^2 \quad \text{(2)} \\[0.2em]
\nabla_\theta J(\theta) &= \mathbb{E}_{s,a}\left[ \nabla_\theta \log \pi_\theta(a|s)\, Q^\pi(s,a) \right] \quad \text{(3)}
\end{aligned}
$$

#### 5.2.2 字体、颜色与框

| 效果 | 代码 | 说明 |
| --- | --- | --- |
| $ \mathbb{R} $ | `$ \mathbb{R} $` | 黑板粗体，主要支持大写拉丁字母 |
| $ \mathbf{v} $ | `$ \mathbf{v} $` | 粗体 |
| $ \mathcal{L} $ $ \mathfrak{g} $ $ \mathsf{A} $ | `$ \mathcal{L} $` `$ \mathfrak{g} $` `$ \mathsf{A} $` | 花体 / 哥特体 / 无衬线 |
| $ \text{文字} $ | `$ \text{文字} $` | 公式内正体文字 |
| $ \operatorname{diag} $ | `$ \operatorname{diag} $` | 自定义函数名 |
| $ \color{red}{x} $ $ \boxed{E=mc^2} $ | `$ \color{red}{x} $` `$ \boxed{E=mc^2} $` | 颜色 / 加框 |

`\color` 默认按 LaTeX 规则作用到后续全体；`\colorbox`、`\href` 一类命令在 mdbook-katex 的 `trust = false` 下会受限。

#### 5.2.3 空格与排版

| 效果 | 代码 | 宽度 |
| --- | --- | --- |
| $ a\,b $ | `$ a\,b $` | 细空格 |
| $ a\:b $ | `$ a\:b $` | 中空格 |
| $ a\;b $ | `$ a\;b $` | 粗空格 |
| $ a\quad b $ | `$ a\quad b $` | 1em |
| $ a\qquad b $ | `$ a\qquad b $` | 2em |
| $ a\!b $ | `$ a\!b $` | 负细空格 |

GitHub 预处理曾吞掉 `\,` `\:` `\;` `\!`，跨平台优先用 `\quad` 或 `\text{ }`。行内强制上下置用 `\displaystyle`。

#### 5.2.4 特殊函数

| 符号 | 代码 |
|------|------|
| $ \sin x $ | `$ \sin x $` |
| $ \log x $ | `$ \log x $` |
| $ \ln x $ | `$ \ln x $` |
| $ \exp x $ | `$ \exp x $` |
| $ \lim_{x\to 0} $ | `$ \lim_{x\to 0} $` |
| $ \max $ | `$ \max $` |
| $ \min $ | `$ \min $` |
| $ \arg $ | `$ \arg $` |
| $ \det $ | `$ \det $` |
| $ \gcd $ | `$ \gcd $` |
| $ \dim $ | `$ \dim $` |
| $ \ker $ | `$ \ker $` |

#### 5.2.5 常用公式模板

**语法**

````markdown
$$
f(x) = \begin{cases} 1, & x \ge 0 \\ -1, & x < 0 \end{cases}
\qquad
A = \begin{pmatrix} a_{11} & a_{12} \\ a_{21} & a_{22} \end{pmatrix}
$$

$$
\left( \sum_{k=1}^{n} a_k b_k \right)^2 \le \left( \sum_{k=1}^{n} a_k^2 \right)\left( \sum_{k=1}^{n} b_k^2 \right)
$$

$$
P(A \mid B) = \frac{P(B \mid A)\,P(A)}{P(B)},\qquad
\hat{\theta} = \mathop{\arg\max}\limits_{\theta}\; \mathcal{L}(\theta)
$$

$$
\left\{ x \in \mathbb{R} \;\middle|\; 0 \le x \le 1 \right\}
\qquad
\begin{array}{c|c} \text{符号} & \text{含义} \\ \hline \alpha & \text{学习率} \\ \lambda & \text{正则化系数} \end{array}
$$
````

**效果**

$$
f(x) = \begin{cases} 1, & x \ge 0 \\ -1, & x < 0 \end{cases}
\qquad
A = \begin{pmatrix} a_{11} & a_{12} \\ a_{21} & a_{22} \end{pmatrix}
$$

$$
\left( \sum_{k=1}^{n} a_k b_k \right)^2 \le \left( \sum_{k=1}^{n} a_k^2 \right)\left( \sum_{k=1}^{n} b_k^2 \right)
$$

$$
P(A \mid B) = \frac{P(B \mid A)\,P(A)}{P(B)},\qquad
\hat{\theta} = \mathop{\arg\max}\limits_{\theta}\; \mathcal{L}(\theta)
$$

$$
\left\{ x \in \mathbb{R} \;\middle|\; 0 \le x \le 1 \right\}
\qquad
\begin{array}{c|c} \text{符号} & \text{含义} \\ \hline \alpha & \text{学习率} \\ \lambda & \text{正则化系数} \end{array}
$$

### 5.3 符号与结构速查

以下表格按类别完整收录，行内代码一列给出可直接复制的写法。

#### 5.3.1 定界符和上下标

* 定界符
    * 默认情况下，上下标符号仅仅对下一个字符作用，必须使用大括号 `{ }` 来界定结合性
    * 例如： `$ A^ix $` 表示 $ A^ix $ ; `$ A^{ix} $` 表示  $ A^{ix} $
    * 真正表示大括号时需要使用转义字符 `\{` 和 `\}`

* 上下标
    * 左上标： `$ ^aA $` 表示 $ ^aA $
    * 左下标： `$ _bA $` 表示 $ _bA $
    * 右上标： `$ A^c $` 表示 $ A^c $
    * 右下标： `$ A_d $` 表示 $ A_d $
    * 四周标： `$ ^a_bA^c_d $` 表示 $ ^a_bA^c_d $
    * 四周标： `$ _b^aA_d^c $` 表示 $ _b^aA_d^c $

#### 5.3.2 括号

| 符号 | 代码 | 描述 |
|----|----|----|
| $ ( x ) $ | `$ ( x ) $` | 小括号 |
| $ [ x ] $ | `$ [ x ] $` | 中括号 |
| $ \{ x \} $ | `$ \{ x \} $` | 大括号 |
| $ \lbrace x \rbrace $ | `$ \lbrace x \rbrace $` | 大括号 |
| $ \langle x \rangle $ | `$ \langle x \rangle $` | 尖括号 |
| $ \lceil x \rceil $ | `$ \lceil x \rceil $` | 上取整 |
| $ \lfloor x \rfloor $ | `$ \lfloor x \rfloor $` | 下取整 |
| $ \frac{a+b}{c+d} $ | `$ \frac{a+b}{c+d} $` | 分数 |
| $ \sqrt{a+b} $ | `$ \sqrt{a+b} $` | 根号 |
| $ \sqrt[c+d]{a+b} $ | `$ \sqrt[c+d]{a+b} $` | 根号 |
| $ \overline{a+b+c+d} $ | `$ \overline{a+b+c+d} $` | 上划线 |
| $ \underline{a+b+c+d} $ | `$ \underline{a+b+c+d} $` | 下划线  |
| $ \overbrace{a+\underbrace{b+c}_{1.0}+d}^{2.0} $ | `$ \overbrace{a+\underbrace{b+c}_{1.0}+d}^{2.0} $` | 选择线 |

* 原始括号并不会随着公式的大小自动缩放，可以使用 `\left( \right)` 来自适应的调整括号。如 `$ (\frac xy) $` `$ \left( \frac xy \right) $` 的区别 $ (\frac xy) $ $ \left( \frac xy \right) $

#### 5.3.3 二元关系符

| 符号 | 代码 | 描述 |
|----|----|----|
| $ < $ | `$ < $` | 小于 |
| $ \not< $ | `$ \not< $` | 不大于 |
| $ > $ | `$ > $` | 大于 |
| $ \not> $ | `$ \not> $` | 不大于 |
| $ = $ | `$ = $` | 等于 |
| $ \ne $ $ \neq $ $ \not= $ | `$ \ne $` `$ \neq $` `$ \not= $` | 不等于 |
| $ \le $ $ \leq $ | `$ \le $` `$ \leq $` | 小于等于 |
| $ \ge $ $ \geq $ | `$ \ge $` `$ \geq $` | 大于等于 |
| $ \equiv $ | `$ \equiv $` | 等价于、恒等于 |
| $ \sim $ | `$ \sim $` |  |
| $ \approx $ | `$ \approx $` | 约等于 |
| $ \simeq $ | `$ \simeq $` |  |
| $ \cong $ | `$ \cong $` | 约等于 |
| $ \ll $ | `$ \ll $` | 左移、远大于 |
| $ \gg $ | `$ \gg $` | 右移、远小于 |
| $ \subset $ $ \supset $ | `$ \subset $` `$ \supset $` | 子集 |
| $ \not\subset $ $ \not\supset $ | `$ \not\subset $` `$ \not\supset $` |  |
| $ \subseteq $ $ \supseteq $ | `$ \subseteq $` `$ \supseteq $` | 真子集 |
| $ \not\subseteq $ $ \not\supseteq $ | `$ \not\subseteq $` `$ \not\supseteq $` |  |
| $ \in $ $ \ni $ $ \owns $ | `$ \in $` `$ \ni $` `$ \owns $` | 集合元素 |
| $ \notin $ $ \notni $ | `$ \notin $` `$ \notni $` |  |
| $ \mid $ | `$ \mid $` | 竖线 |
| $ \parallel $ | `$ \parallel $` | 平行 |
| $ \emptyset $ | `$ \emptyset $` | 空集 |
| $ \biguplus $ | `$ \biguplus $` | 多重集 |
| $ \bigsqcup $ | `$ \bigsqcup $` |  |

#### 5.3.4 二元运算符

| 符号 | 代码 | 描述 |
|----|----|----|
| $ + $ | `$ + $` | 加号 |
| $ - $ | `$ - $` | 减号 |
| $ \times $ | `$ \times $` | 乘号 |
| $ \div $ | `$ \div $` | 除号 |
| $ \pm $ | `$ \pm $` | 正负号 |
| $ \mp $ | `$ \mp $` | 负正号 |
| $ \cup $ $ \bigcup $ | `$ \cup $` `$ \bigcup $` | 并集 |
| $ \cap $ $ \bigcap $ | `$ \cap $` `$ \bigcap $` | 交集 |
| $ \vee $ $ \lor $ $ \bigvee $ | `$ \vee $` `$ \lor $` `$ \bigvee $` | 逻辑或 |
| $ \wedge $ $ \land $ $ \bigwedge $ | `$ \wedge $` `$ \land $` `$ \bigwedge $` | 逻辑与 |
| $ \oplus $ $ \bigoplus $ | `$ \oplus $` `$ \bigoplus $` | 异或 |
| $ \ominus $ | `$ \ominus $` |  |
| $ \odot $ $ \bigodot $ | `$ \odot $` `$ \bigodot $` |  |
| $ \oslash $ | `$ \oslash $` |  |
| $ \otimes $ $ \bigotimes $ | `$ \otimes $` `$ \bigotimes $` | 克罗内克积 |
| $ \bigtriangleup $ | `$ \bigtriangleup $` |  |
| $ \bigtriangledown $ | `$ \bigtriangledown $` |  |
| $ \bigcirc $ | `$ \bigcirc $` |  |
| $ \infty $ | `$ \infty $` | 无穷 |
| $ \nabla $ | `$ \nabla $` | 梯度 |
| $ \because $ | `$ \because $` | 因为 |
| $ \therefore $ | `$ \therefore $` | 所以 |
| $ \forall $ | `$ \forall $` | 任意 |
| $ \exists $ | `$ \exists $` | 存在 |
| $ \sum $ | `$ \sum $` | N元求和 |
| $ \sum_{k=1}^N k^2 $ | `$ \sum_{k=1}^N k^2 $` |  |
| $ \begin{matrix} \sum_{k=1}^N k^2 \end{matrix} $ | `$ \begin{matrix} \sum_{k=1}^N k^2 \end{matrix} $` | 居中 |
| $ \prod $ | `$ \prod $` | N元乘积 |
| $ \prod_{i=1}^N x_i $ | `$ \prod_{i=1}^N x_i $` |  |
| $ \coprod $ | `$ \coprod $` | N元余积 |
| $ \int $ | `$ \int $` | 积分 |
| $ \int_{-N}^{N} e^x\, dx $ | `$ \int_{-N}^{N} e^x\, dx $` |  |
| $ \int_{-\infty}^{\infty} e^{x} dx $ | `$ \int_{-\infty}^{\infty} e^{x} dx $` |  |
| $ \iint $ | `$ \iint $` | 双重积分 |
| $ \iiint $ | `$ \iiint $` | 三重积分 |
| $ \oint $ | `$ \oint $` | 曲线积分 |
| $ \oint_{C} x^3 dx + 4y^2 dy $ | `$ \oint_{C} x^3 dx + 4y^2 dy $` |  |
| $ \prime $ | `$ \prime $` | 求导 |

#### 5.3.5 希腊字母

| 符号 | 代码 | 描述 |
|----|----|----|
| $ \alpha $ $ \Alpha $ | `$ \alpha $` `$ \Alpha $` |  |
| $ \beta $ $ \Beta $ | `$ \beta $` `$ \Beta $` |  |
| $ \gamma $ $ \Gamma $ | `$ \gamma $` `$ \Gamma $` |  |
| $ \delta $ $ \Delta $ | `$ \delta $` `$ \Delta $` |  |
| $ \epsilon $ $ \Epsilon $ | `$ \epsilon $` `$ \Epsilon $` |  |
| $ \zeta $ $ \Zeta $ | `$ \zeta $` `$ \Zeta $` |  |
| $ \eta $ $ \Eta $ | `$ \eta $` `$ \Eta $` |  |
| $ \theta $ $ \Theta $ | `$ \theta $` `$ \Theta $` |  |
| $ \iota $ $ \Iota $ | `$ \iota $` `$ \Iota $` |  |
| $ \kappa $ $ \Kappa $ | `$ \kappa $` `$ \Kappa $` |  |
| $ \lambda $ $ \Lambda $ | `$ \lambda $` `$ \Lambda $` |  |
| $ \mu $ $ \Mu $ | `$ \mu $` `$ \Mu $` |  |
| $ \nu $ $ \Nu $ | `$ \nu $` `$ \Nu $` |  |
| $ \xi $ $ \Xi $ | `$ \xi $` `$ \Xi $` |  |
| $ \omega $ $ \Omega $ | `$ \omega $` `$ \Omega $` |  |
| $ \pi $ $ \Pi $ | `$ \pi $` `$ \Pi $` |  |
| $ \rho $ $ \Rho $ | `$ \rho $` `$ \Rho $` |  |
| $ \sigma $ $ \Sigma $ | `$ \sigma $` `$ \Sigma $` |  |
| $ \tau $ $ \Tau $ | `$ \tau $` `$ \Tau $` |  |
| $ \upsilon $ $ \Upsilon $ | `$ \upsilon $` `$ \Upsilon $` |  |
| $ \phi $ $ \Phi $ | `$ \phi $` `$ \Phi $` |  |
| $ \chi $ $ \Chi $ | `$ \chi $` `$ \Chi $` |  |
| $ \psi $ $ \Psi $ | `$ \psi $` `$ \Psi $` |  |
| $ \omicron $ $ \Omicron $ | `$ \omicron $` `$ \Omicron $` |  |

#### 5.3.6 其他字符

| 符号 | 代码 | 描述 |
|----|----|----|
| $ \varepsilon $ | `$ \varepsilon $` |  |
| $ \vartheta $ | `$ \vartheta $` |  |
| $ \varpi $ | `$ \varpi $` |  |
| $ \varrho $ | `$ \varrho $` |  |
| $ \varsigma $ | `$ \varsigma $` |  |
| $ \varphi $ | `$ \varphi $` |  |
| $ \mho $ | `$ \mho $` |  |
| $ \partial $ | `$ \partial $` |  |
| $ \hbar $ | `$ \hbar $` |  |
| $ \imath $ | `$ \imath $` |  |
| $ \jmath $ | `$ \jmath $` |  |
| $ \ell $ | `$ \ell $` |  |
| $ \Re $ | `$ \Re $` |  |
| $ \Im $ | `$ \Im $` |  |
| $ \aleph $ | `$ \aleph $` |  |
| $ \wp $ | `$ \wp $` |  |
| $ \cdot $ | `$ \cdot $` | 点 |
| $ \dots $ | `$ \dots $` | 省略号 |
| $ \cdots $ | `$ \cdots $` |  |
| $ \vdots $ | `$ \vdots $` |  |
| $ \ddots $ | `$ \ddots $` |  |
| $ \ast $ | `$ \ast $` | 星号 |
| $ \star $ | `$ \star $` |  |
| $ \circ $ | `$ \circ $` | 圈 |
| $ \bullet $ | `$ \bullet $` |  |
| $ \diamond $ $ \Diamond $ | `$ \diamond $` `$ \Diamond $` |  |
| $ \setminus $ | `$ \setminus $` |  |
| $ \triangle $ | `$ \triangle $` |  |
| $ \triangleleft $ | `$ \triangleleft $` |  |
| $ \triangleright $ | `$ \triangleright $` |  |
| $ \Box $ | `$ \Box $` |  |
| $ \bot $ | `$ \bot $` |  |
| $ \top $ | `$ \top $` |  |
| $ \angle $ | `$ \angle $` |  |
| $ \surd $ | `$ \surd $` |  |
| $ \neg $ $ \lnot $ | `$ \neg $` `$ \lnot $`|  |
| $ \flat $ | `$ \flat $` |  |
| $ \natural $ | `$ \natural $` |  |
| $ \sharp $ | `$ \sharp $` |  |
| $ \diamondsuit $ | `$ \diamondsuit $` |  |
| $ \heartsuit $ | `$ \heartsuit $` |  |
| $ \clubsuit $ | `$ \clubsuit $` |  |
| $ \spadesuit $ | `$ \spadesuit $` |  |

#### 5.3.7 重音符

| 符号 | 代码 | 描述 |
|----|----|----|
| $ \bar{a} $ | `$ \bar{a} $` |  |
| $ \hat{a} $ | `$ \hat{a} $` | 期望值 |
| $ \widehat{A} $ | `$ \widehat{A} $` |  |
| $ \breve{a} $ | `$ \breve{a} $` |  |
| $ \acute{a} $ | `$ \acute{a} $` |  |
| $ \tilde{a} $ | `$ \tilde{a} $` |  |
| $ \widetilde{A} $ | `$ \widetilde{A} $` |  |
| $ \vec{a} $ | `$ \vec{a} $` |  |
| $ \check{a} $ | `$ \check{a} $` | |
| $ \dot{a} $ | `$ \dot{a} $` |  |
| $ \ddot{a} $ | `$ \ddot{a} $` |  |
| $ \grave{a} $ | `$ \grave{a} $` |  |

#### 5.3.8 箭头

| 符号 | 代码 | 描述 |
|----|----|----|
| $ \uparrow $ $ \Uparrow $ | `$ \uparrow $` `$ \Uparrow $` |  |
| $ \downarrow $ $ \Downarrow $ | `$ \downarrow $` `$ \Downarrow $` |  |
| $ \leftarrow $ $ \gets $ $ \Leftarrow $ | `$ \leftarrow $` `$ \gets $` `$ \Leftarrow $` |  |
| $ \longleftarrow $ $ \Longleftarrow $ | `$ \longleftarrow $` `$ \Longleftarrow $` |  |
| $ \rightarrow $ $ \to $ $ \Rightarrow $ | `$ \rightarrow $` `$ \to $` `$ \Rightarrow $` |  |
| $ \longrightarrow $ $ \Longrightarrow $ | `$ \longrightarrow $` `$ \Longrightarrow $` |  |
| $ \leftrightarrow $ $ \Leftrightarrow $ | `$ \leftrightarrow $` `$ \Leftrightarrow $` |  |
| $ \longleftrightarrow $ $ \Longleftrightarrow $ $ \iff $ | `$ \longleftrightarrow $` `$ \Longleftrightarrow $` `$ \iff $` |  |
| $ \updownarrow $ $ \Updownarrow $ | `$ \updownarrow $` `$ \Updownarrow $` |  |
| $ \nearrow $ | `$ \nearrow $` |  |
| $ \searrow $ | `$ \searrow $` |  |
| $ \swarrow $ | `$ \swarrow $` |  |
| $ \nwarrow $ | `$ \nwarrow $` |  |
| $ \leftharpoonup $ | `$ \leftharpoonup $` |  |
| $ \rightharpoonup $ | `$ \rightharpoonup $` |  |
| $ \leftharpoondown $ | `$ \leftharpoondown $` |  |
| $ \rightharpoondown $ | `$ \rightharpoondown $` |  |
| $ \rightleftharpoons $ | `$ \rightleftharpoons $` |  |

#### 5.3.9 矩阵方程

| 符号 | 代码 | 描述 |
|----|----|----|
| $ \begin{matrix} a & b \\ c & d  \end{matrix} $ | `$ \begin{matrix} a & b \\ c & d  \end{matrix} $` | 不带括号的矩阵matrix |
| $ \begin{pmatrix} a & b \\ c & d  \end{pmatrix} $ | `$ \begin{pmatrix} a & b \\ c & d  \end{pmatrix} $` | 带小括号的矩阵pmatrix |
| $ \begin{bmatrix} a & b \\ c & d  \end{bmatrix} $ | `$ \begin{bmatrix} a & b \\ c & d  \end{bmatrix} $` | 带中括号的矩阵bmatrix |
| $ \begin{Bmatrix} a & b \\ c & d  \end{Bmatrix} $ | `$ \begin{Bmatrix} a & b \\ c & d  \end{Bmatrix} $` | 带大括号的矩阵Bmatrix |
| $ \begin{vmatrix} a & b \\ c & d  \end{vmatrix} $ | `$ \begin{vmatrix} a & b \\ c & d  \end{vmatrix} $` | 单竖线的矩阵vmatrix |
| $ \begin{Vmatrix} a & b \\ c & d  \end{Vmatrix} $ | `$ \begin{Vmatrix} a & b \\ c & d  \end{Vmatrix} $` | 双竖线的矩阵Vmatrix |
| $ \begin{Bmatrix} a & b & \cdots & g \\ h & i & \cdots & n \\ \vdots & \vdots & \ddots & \vdots \\ u & v & \cdots & z \end{Bmatrix} $ | `$ \begin{Bmatrix} a & b & \cdots & g \\ h & i & \cdots & n \\ \vdots & \vdots & \ddots & \vdots \\ u & v & \cdots & z \end{Bmatrix} $` | 矩阵中间有省略号 |
| $ \begin{cases} 3x + 5y + z = 0 \\ 7x - 2y + 4z = 0 \\ -6x + 3y + 2z = 0 \end{cases} $ | `$ \begin{cases} 3x + 5y + z = 0 \\ 7x - 2y + 4z = 0 \\ -6x + 3y + 2z = 0 \end{cases} $` | 方程组 |

* 矩阵中间加横线
    * 代码: `$ \left\{ \begin{array}{ccc|c} a & b & c & g \\ h & i & j & n \\ o & p & q & t \\ u & v & w & z \end{array} \right\} $`
    * 效果:  $ \left\{ \begin{array}{ccc|c} a & b & c & g \\ h & i & j & n \\ o & p & q & t \\ u & v & w & z \end{array} \right\} $

## 6. 输出与排版

### 6.1 输出格式

MPE / crossnote 可以使用 [Puppeteer PDF 选项](https://pptr.dev/api/puppeteer.pdfoptions) 设置 PDF 生成格式。

* 文件顶部加上下面代码可改变 PDF 生成结果（注意缩进）；
    * `format` 修改页面大小
    * `landscape` 改为横向布局
    * `outline` 生成书签目录
    * `displayHeaderFooter` / `footerTemplate` 生成页脚

**语法**

````markdown
---
puppeteer:
  format: "A4"
  landscape: true
  outline: true
  displayHeaderFooter: true
  footerTemplate: '<div style="font-size: 9px; width: 100%; text-align: center;"><span class="pageNumber"></span> / <span class="totalPages"></span></div>'
---
````

**效果**

导出 A4 横向 PDF：按标题生成书签大纲，页脚居中显示「当前页 / 总页数」；mdbook 不识别该 front matter，会把它当正文输出。

### 6.2 打印与页面样式

* PDF 默认每边有 1 cm 页边距，PNG / JPEG 导出会写入整个页面；只有开启 `printBackground` 才会打印背景
* MPE / crossnote 可在 `style.less` 中用 `@media print` 定制打印样式，mdbook 用 `assets/custom.css` 覆盖默认变量
* 本工程 `custom.css` 设置了侧栏宽度、页宽、表格边框、图片居中，以及 Mermaid 图表的「下载 SVG / 复制代码」按钮样式
* 文件太大可能导致渲染超时，此时需要去掉 `puppeteerWaitForTimeout` 上的注释并修改为合适的值
* 图表在 Chrome 导出前需等待异步渲染完成，必要时调大等待时间

### 6.3 跨工具排版基线

| 项目 | 约定 |
| --- | --- |
| 空行 | 块级元素前后各一个空行，段落之间一个空行 |
| 字体与颜色 | 优先用内联 HTML 兜底，避免私有扩展语法 |
| 图片 | 需要居中和控制尺寸时用 HTML `<img>` 或 `style` 属性 |
| 表格 | 普通表格用 GFM，跨行列与复杂对齐用 HTML 表格 |
| 代码块 | 围栏顶格写并标注语言，展示围栏本身用四反引号 |
| 打印 | 用 `@media print` 定制打印样式，PDF 需开启 `printBackground` 才带背景 |

## 7. mdbook

### 7.1 环境安装

* mdbook 使用 Rust 编写，需要安装 rust 环境
    * 需要在 `~/.bashrc` 导出 `export PATH=$PATH:/home/$USER/.cargo/bin`

```bash
sudo apt install rustc cargo
```

**可能要求高版本的 rustc，此时不能使用 apt 仓库的 rustc，而应该使用下面的命令获取：**

```bash
sudo apt update
sudo apt install rustup
rustup update
```

* 安装 mdbook ：
    * 部分插件（ `mermaid` 与 `admonish` ）需要运行 `mdbook-xxx install path/to/your/book` 把资源安装到书籍目录

    | 插件 | 作用 | 参考 |
    | --- | --- | --- |
    | mdbook-katex | 构建期公式预渲染 | <https://github.com/lzanini/mdbook-katex> |
    | mdbook-mermaid | Mermaid 图表 | <https://github.com/badboy/mdbook-mermaid> |
    | mdbook-toc | `[TOC]` 页内目录 | <https://github.com/badboy/mdbook-toc> |
    | mdbook-admonish | 提示框 | <https://github.com/tommilligan/mdbook-admonish> |
    | mdbook-pdf / mdbook-epub | PDF / EPUB 后端 | <https://github.com/rust-lang/mdBook/wiki/Third-party-plugins> |

```bash
cargo install mdbook            # markdown编译器
cargo install mdbook-katex      # 支持公式
cargo install mdbook-mermaid    # 支持图表
cargo install mdbook-pdf        # 支持pdf
cargo install mdbook-toc        # 支持 `[TOC]` 生成目录；也可用 mdbook-pagetoc 生成右上侧目录
cargo install mdbook-admonish   # 支持提示/警告框等
```

**mdbook-katex 与 mdbook-admonish 可能不兼容 mdbook v0.5.x，需要指定版本；下面是 Debian 13 下的配置：**

```bash
cargo install mdbook@0.4.52         # markdown编译器
cargo install mdbook-katex@0.9.4    # 支持公式
cargo install mdbook-mermaid@0.16.2 # 支持图表
cargo install mdbook-pdf            # 支持pdf
cargo install mdbook-toc@0.14.2     # 支持 `[TOC]` 生成目录；也可用 mdbook-pagetoc 生成右上侧目录
cargo install mdbook-admonish       # 支持提示/警告框等
```

更多插件参考 [mdBook 第三方插件列表](https://github.com/rust-lang/mdBook/wiki/Third-party-plugins)。

### 7.2 命令使用

* `mdbook init` 初始化一本书

**语法**

````markdown
.
|-- book.toml
|-- book
`-- src
    |-- SUMMARY.md
    `-- chapter_1.md
````

**效果**

`mdbook init` 生成的目录结构：`book.toml` 为配置，`book/` 为 HTML 输出，`src/SUMMARY.md` 为章节清单，`src/chapter_1.md` 为示例正文。

其中 `book.toml` 是配置文件，`book` 目录是 HTML 输出位置，`src` 目录包含所有源文件与配置文件，`SUMMARY.md` 是章节列表。

* `mdbook build` 编译生成 HTML（生成 `book` 文件夹）
* `mdbook serve` 编译并启动本地服务器预览，浏览器打开 `http://127.0.0.1:3000`
* `mdbook clean` 清除编译生成的文件

### 7.3 章节文件 `SUMMARY.md`

* `# Summary` 到第一个主标题之间的段落为前言，`---` 后面的段落为附录
* `[标题](文件路径)` 为章节语法，文件路径为空渲染为 TODO
* 本工程的章节文件位于 `src/md/`，由 `src/SUMMARY.md` 统一组织

**语法**

````markdown
# Summary

[介绍](README.md)

# 类别A

- [A段落1](类别A/段落1.md)

# 类别B

- [B段落1](类别B/段落1.md)
  - [B1子段落1](类别B/段落1/段落1.md)
    - [Draft chapter]()

---

[贡献者](misc/contributors.md)
````

**效果**

左侧导航栏按缩进生成两级章节，「Draft chapter」因路径为空显示为 TODO，`---` 之后的「贡献者」成为附录；这份导航与页内 `[TOC]` 互不冲突。

### 7.4 配置 `book.toml`

#### 7.4.1 完整配置

```toml
[book]
title = "学习笔记"
description = "学习笔记"
authors = ["冷静"]
language = "zh-CN"

[preprocessor.links]

[preprocessor.katex]
after = ["links"]

[preprocessor.mermaid]

[preprocessor.toc]
marker = "[TOC]"
max-level = 4

[preprocessor.admonish]
command = "mdbook-admonish"
assets_version = "3.1.0"

[output.html]
mathjax-support = false
additional-js = ["assets/fzf.umd.js", "assets/elasticlunr.js", "assets/mermaid.min.js", "assets/mermaid-init.js"]
additional-css = ["assets/custom.css", "assets/mdbook-admonish.css"]

[output.html.fold]
enable = true
level = 2
```

#### 7.4.2 预处理器逐项说明

* `[book]`：书名、作者、语言；本工程 `src` 默认指向 `src/`，章节文件在 `src/md/`
* `[preprocessor.links]`：展开 `include` 系列指令，默认启用
* `[preprocessor.katex]`：公式预渲染，`after = ["links"]` 保证 include 进来的公式也被处理；`mathjax-support = false`
* `[preprocessor.mermaid]`：把 `mermaid` 围栏转成可渲染容器；首次使用需执行 `mdbook-mermaid install <book目录>` 复制 `mermaid.min.js` / `mermaid-init.js`
* `[preprocessor.toc]`：把 `[TOC]` 替换为页内目录，`marker` 自定义标记、`max-level` 控制深度；只对 HTML 生效，PDF / EPUB 输出时标记会残留为正文文字
* `[preprocessor.admonish]`：配合 `admonish` 围栏使用，需先安装资源（`assets_version = "3.1.0"`）
* `[output.html]`：`additional-js` 中 `fzf.umd.js` + `elasticlunr.js` 补中文搜索，`mermaid.min.js` + `mermaid-init.js` 渲染图表；`additional-css` 覆盖默认样式
* `[output.html.fold]`：控制左侧章节折叠层级

mdbook 本体只有 HTML 后端：PDF 走浏览器打印（`[output.html.print] enable = true`）或 `mdbook-pdf`，EPUB 走 `mdbook-epub` / Calibre。预处理器若写了 `renderers = ["html"]`，PDF / EPUB 后端会漏掉公式与图。

#### 7.4.3 覆盖默认设置

用自定义 CSS 覆盖默认生成的 `book/css/variables.css` 与 `book/css/general.css`，改变默认页宽和表格样式。本工程的 `assets/custom.css` 还实现了图片居中，以及 Mermaid 图表渲染图（下载）与代码（复制）的切换。

```css
:root {
    --sidebar-width: 300px;
    --page-padding: 10px;
    --content-max-width: 1200px;
}

.light {
    --table-border-color: hsl(0, 0%, 90%);
    --table-header-bg: hsl(0, 0%, 95%);
    --table-alternate-bg: hsl(0, 0%, 99%);
}

table thead th {
    border: 1px var(--table-border-color) solid;
}
```

#### 7.4.4 Mermaid 渲染脚本

`assets/mermaid-init.js` 把 `pre.mermaid` 转成 `div.mermaid`，调用 `mermaid.initialize` 后渲染，再为每个图表添加「显示代码」「下载」「复制」按钮，并监听 mdbook 主题切换以重新初始化。本工程捆绑的 `assets/mermaid.min.js` 头部版权标注为 2014–2022，属较旧版本；v10 之后的新图类型需要先升级该文件，否则请按 [4.1.3 官方图类型完整清单-兼容性兜底](#413-官方图类型完整清单) 处理。

### 7.5 提示框 admonish

多行代码块三点后面使用 `admonish xxx` 选择提示框类型，`xxx` 取值如下：

| 类型 | 关键字 |
| --- | --- |
| Note 提示框（默认） | `note` |
| Abstract 提示框 | `abstract` `summary` `tldr` |
| Info 提示框 | `info` `todo` |
| Tip 提示框 | `tip` `hint` `important` |
| Success 提示框 | `success` `check` `done` |
| Question 提示框 | `question` `help` `faq` |
| Warning 提示框 | `warning` `caution` `attention` |
| Failure 提示框 | `failure` `fail` `missing` |
| Danger 提示框 | `danger` `error` |
| Bug 提示框 | `bug` |
| Example 提示框 | `example` |
| Quote 提示框 | `quote` `cite` |

**语法**

````markdown
```admonish info
A plain info.
```
````

**效果**

```admonish info
A plain info.
```

### 7.6 文件包含指令

由内置的 `links` 预处理器展开。该预处理器在 Markdown 解析之前按纯文本扫描，行内代码与围栏代码块里的指令同样会被展开，所以字面演示**必须在左花括号前加反斜杠转义**，写成 `\{{#include file.rs}}`（渲染时反斜杠被吃掉，显示为指令原文）。

| 指令 | 作用 |
| --- | --- |
| `\{{#include file.rs}}` | 嵌入文件全文，可用 `lang=rust` 指定代码高亮 |
| `\{{#rustdoc_include file.rs:5:12}}` | 按行或锚点取片段，范围外行仍参与 `mdbook test` |
| `\{{#playground file.rs}}` | 嵌入可运行 Rust 代码，页面出现运行按钮 |
| `\{{#playpen file.rs}}` | `playground` 的旧名，构建时告警，应迁移 |

字面展示指令本身要写成 `\{{#include x.rs}}`。`rustdoc_include` 的设计意图是「完整示例文件只展示关键行，但测试时仍编译全量代码」。crossnote / Typora 均不支持这些指令。

### 7.7 构建日志与警告处理

下表对应 `mdbook build` 的实际输出，按 ERROR 优先、WARN 其次的顺序排查。前两项属于文档示例写法，本文示例已按规范书写；其余为环境侧配置。

| 日志 | 级别 | 成因 | 处理 |
| --- | --- | --- | --- |
| `Could not read file for link file.rs` | ERROR | `links` 预处理器按纯文本扫描指令，行内代码乃至围栏代码块里的指令同样会被展开，于是去读并不存在的 `file.rs` | 字面演示一律在左花括号前加反斜杠，写成 `\{{#include file.rs}}`；7.6 表格即按此书写 |
| `the \{{#playpen}} expression has been renamed to \{{#playground}}` | WARN | 旧名 `playpen` 仍被当作指令扫描 | 新代码统一用 `\{{#playground file.rs}}`，演示旧名时同样转义 |
| `mdbook-katex was built against mdbook v0.4.48, but we are being called from mdbook v0.4.52` | WARN | 预处理器编译时链接的 mdbook 版本与主程序不一致 | 用当前依赖重新编译安装：`cargo install mdbook-katex --locked --force`；版本对齐后警告消失，公式渲染不受影响 |
| `ParseError: KaTeX parse error: Multiple \tag` | ERROR（保留原文） | 同一个 `aligned` 环境里写了多个 `\tag{}`，KaTeX 每个数学环境只允许一个 | 逐行编号改为行尾 `\text{(n)}`，或把每行拆成独立 `$$...$$`；5.2.1 采用此写法 |
| `search index is very large (25788931 bytes)` | WARN | 单篇文档生成的搜索索引约 25 MB，拖慢构建与首屏 | 不需要全文搜索时可关闭索引；仍需要搜索则拆分章节、把大段示例外置为图片或独立文件 |

关闭全文搜索索引的可选配置（`book.toml`）：

```toml
[output.html.search]
enable = false
```

保存后重新执行 `mdbook build`，不再生成约 25 MB 的 `searchindex.json`，大索引警告消失；左侧搜索框随配置关闭。若需保留搜索，请改用拆章方案，不要只调 `limit-results`（它只限制结果条数，索引体积不变）。

`throw-on-error = true` 时公式写错会让构建失败，修复后可用 `mdbook build` 继续作为公式门禁；CI 同时用 `mmdc` 锁定 Mermaid 版本批量渲染图表，避免「本地预览正常、发布后报错」。

## 8. MPE 与 crossnote

### 8.1 概述与生态

[Markdown Preview Enhanced](https://shd101wyy.github.io/markdown-preview-enhanced/#/zh-cn/) 是面向 VS Code 的 Markdown 插件，目标是提供流畅的写作体验；项目以 University of Illinois/NCSA Open Source License 开源，VS Code 版本由 [crossnote](https://github.com/shd101wyy/crossnote) 驱动。官方中文文档按「编写 Markdown / 文档导出 / 定制与扩展」组织，覆盖：

| 分组 | 主要章节 |
| --- | --- |
| 编写 Markdown | Markdown 基本要素、反向链接与图谱视图、数学、图表、TOC、导入文件、Code Chunk、幻灯片、Pandoc |
| 文档导出 | HTML、Puppeteer（PDF / PNG / JPEG）、PDF、eBook、Prince、Pandoc、Markdown (GFM)、crossnote 服务器与独立 wiki |
| 定制与扩展 | 设置、配置、自定义 CSS、扩展 Markdown Parser、图片助手、AI 翻译、开发者文档 |

本章按官方文档整理其常用能力；通用 Markdown 语法见第 2、3 章，公式见第 5 章，Mermaid 图表见第 4 章。

### 8.2 预览与基础扩展

#### 8.2.1 目录与标题属性

MPE 提供 `Markdown Preview Enhanced: Create TOC` 命令，在光标处插入目录指令；可创建多个目录，标题后追加 `{ignore=true}` 可排除该标题。目录指令参数包括 `orderedList`、`depthFrom` / `depthTo`（1–6，含边界）、`ignoreLink`（条目不带超链接）、`tab`（每级缩进）。该指令与 `[TOC]` 的通用写法、三工具差异见 [1.7 目录生成](#17-目录生成)。

标题可追加 `{#id .class1 .class2}` 指定 ID 与类名；代码块可追加 `{.class1 .class2}`、`.line-numbers`、`{highlight=1-10}` 等属性，详见 [2.6 代码语法](#26-代码语法)。

#### 8.2.2 私有扩展语法

以下写法属于 MPE / crossnote 扩展，换工具即失效；通用写法见第 2、3 章。

| 扩展 | 写法 | 说明 |
| --- | --- | --- |
| 缩略 | `*[HTML]: Hyper Text Markup Language` | 首次出现时自动加注 |
| CriticMarkup | `{++ 添加 ++}` `{-- 删除 --}` `{~~ 旧 ~> 新 ~~}` `{>> 注释 <<}` `{== 高亮 ==}` | 默认关闭，需开启 `enableCriticMarkupSyntax`；仅对 markdown-it 解析器有效 |
| Admonition | `!!! note 标题` + 缩进正文 | MkDocs Material 风格提示块 |
| Wiki 链接 | `[[Note]]`、`[[Note\|显示文本]]`、`[[Note#Heading]]`、`[[Note^block-id]]` | Obsidian 风格，支持点击创建不存在的笔记 |
| 笔记嵌入 | `![[Note]]`、`![[Note#Heading]]`、`![[image.png]]` | 最多嵌套 3 层，同时生成反向链接 |
| 块引用 | 段落末尾 `^block-id` | 配合 `Copy Block Reference` 命令引用 |
| 标签 | `#tag-name`、`#parent/child` | 预览中点击可列出同标签笔记 |
| 扩展表格 | 需要 `enableExtendedTableSyntax` | 支持更复杂的表格语法 |
| Emoji / Font Awesome | `:smile:`、`:fa-car:` | 默认启用，仅对 markdown-it 解析器有效 |

**语法**

````markdown
*[HTML]: Hyper Text Markup Language
The HTML specification is maintained by the W3C.

这一段可以被引用。 ^my-block

参见 [[Note#^my-block]]，或者直接嵌入：![[Note^my-block]]
````

**效果**

`*[HTML]:` 给首次出现的 HTML 加注；`^my-block` 使段落可被 `[[Note#^my-block]]` 引用，`![[...]]` 把目标内容直接嵌入当前位置；这些写法在 mdbook 与 Typora 中按普通文本显示。

#### 8.2.3 数学与化学式配置

MPE / crossnote 默认把 `$...$` / `\(...\)` 作为行内公式，`$$...$$` / `\[...\]` / `math` 围栏作为块级公式，可在设置中切换 KaTeX 与 MathJax 并修改分隔符。`config.js` 中的 `katexConfig` / `mathjaxConfig` 会传给对应引擎，`mermaidConfig` 会传给 `mermaid.initialize`。配置脚本必须求值为一个对象，写在圆括号中，在沙箱中运行。

**语法**

````markdown
```javascript
({
  katexConfig: {
    macros: {},
  },
  mathjaxConfig: {
    tex: {},
    options: {},
    loader: {},
  },
  mermaidConfig: {
    startOnLoad: false,
    theme: "base",
    themeVariables: { primaryColor: "#ffe8a3" },
  },
});
```
````

**效果**

`katexConfig` / `mathjaxConfig` 分别传给对应公式引擎，`mermaidConfig` 传给 `mermaid.initialize`；`theme: base` 配合 `themeVariables.primaryColor` 把图表主色改为浅黄。脚本在沙箱中运行，不能读文件或执行程序。

#### 8.2.4 反向链接与图谱

Wiki 链接与 `![[...]]` 嵌入会同时生成反向链接，可在工作区内查看笔记之间的引用关系与图谱视图，适合把零散笔记组织成知识库。

### 8.3 文件导入 `@import`

#### 8.3.1 基本写法

三种写法等价，注释形式必须写在一行之内。

**语法**

````markdown
@import "your_file"

<!-- @import "your_file" -->

![](file/path/to/your_file)
![[ file/path/to/your_file ]]
````

**效果**

三种写法等价：直接导入、注释形式（必须写在一行之内）、图片 / Wikilink 形式；MPE 按扩展名把目标渲染为图片、表格、图表、HTML 或代码块。

#### 8.3.2 支持的文件类型

| 文件类型 | 处理方式 |
| --- | --- |
| `.jpeg` `.jpg` `.gif` `.png` `.apng` `.svg` `.bmp` `.webp` `.avif` | 当作 Markdown 图片 |
| `.csv` | 转换成 Markdown 表格 |
| `.mermaid` `.pele` | 交给 Mermaid / Pele 渲染 |
| `.dot` | 交给 Viz.js（GraphViz）渲染 |
| `.plantuml` `.puml` | 交给 PlantUML 渲染 |
| `.html` | 直接嵌入 |
| `.js` | 引用为 `<script src="...">`，需 `enableScriptExecution` 与 `enablePreviewScripts` |
| `.less` `.css` | 引用为样式；LESS 目前只支持本地文件 |
| `.pdf` | 由 `pdf2svg` 转为 SVG 后嵌入 |
| Markdown 文件 | 解析后直接嵌入 |
| 其他文件 | 渲染为代码块 |

#### 8.3.3 属性参数

**语法**

````markdown
@import "test.png" {width="300px" height="200px" title="图片的标题" alt="我的 alt"}
@import "test.pdf" {page_no=1}
@import "test.pdf" {page_begin=2 page_end=4}
@import "test.puml" {code_block=true class="line-numbers"}
@import "test.json" {as="vega-lite"}
@import "test.md" {line_begin=2 line_end=10}
@import "test.md" {line_end=-4}
@import "test.md#Heading"
@import "test.md#^block-id"
@import "test.py" {cmd="python3"}
````

**效果**

图片按 300×200 px 显示并带上标题与 alt；PDF 只取第 1 页或第 2–4 页；`.puml` 强制按带行号的代码块显示；`as="vega-lite"` 交给 Vega-Lite 渲染；`line_begin` / `line_end` 截取行；`#Heading` 导入整节内容；`cmd="python3"` 把文件当作 Code Chunk 运行。

* 图片属性：`width`、`height`、`title`、`alt`
* PDF 页码：`page_no` 指定单页；`page_begin` / `page_end` 指定连续范围，含边界
* `code_block=true` 强制渲染为代码块；`as="vega-lite"` 把文件交给指定图表引擎
* `line_begin` / `line_end` 截取行范围，`line_end=-4` 表示去掉末尾 4 行
* `#Heading` 导入某个标题及其全部内容，直到下一个同级或更高级标题；`#^block-id` 导入带块 ID 的段落
* `cmd="python3"` 把导入文件当作 Code Chunk 运行

#### 8.3.4 在线文件、缓存与安全

**语法**

````markdown
@import "https://raw.githubusercontent.com/shd101wyy/markdown-preview-enhanced/master/LICENSE.md"
````

**效果**

预览中嵌入该在线 LICENSE.md 的解析结果；修改远程内容后点预览右上角刷新按钮清空缓存并重新拉取。

预览右上角的刷新按钮会清空文件缓存并刷新预览，修改图片或 LESS 后可用它重新编译。导入在线文件、PDF 与脚本时要留意来源：`.js` 与 `cmd` 类导入只在开启脚本执行后生效，只应对信任的文件开启。

### 8.4 Code Chunk

#### 8.4.1 格式与安全

Code Chunk 把代码块变成可运行的程序，并把运行结果渲染在预览中。写法是在围栏语言标记之后追加花括号属性，形如 `lang {cmd=your_cmd opt1=value1 opt2=value2 ...}`；属性值为 `true` 时可以省略，`{cmd hide}` 等价于 `{cmd=true hide=true}`。未提供 `cmd` 时，`lang` 会被当作命令。

**语法**

````markdown
```bash {cmd}
ls .
```

```javascript {cmd="node"}
const date = Date.now()
console.log(date.toString())
```
````

**效果**

`Shift+Enter` 运行光标所在 chunk，`ls .` 的输出追加到预览，Node 示例打印当前时间戳；`enableScriptExecution` 关闭时只显示代码，`run` 按钮不起作用。

**脚本运行默认禁用**，需要在 VS Code 扩展设置中显式开启 `enableScriptExecution`。开启后，打开带有恶意代码的 Markdown 文档可能危及系统安全；设置关闭时 `run` 按钮不起作用，也不显示输出。相关命令：`Run Code Chunk`（`Shift+Enter`）运行光标所在 chunk，`Run All Code Chunks`（`Ctrl+Shift+Enter`）运行全部。

#### 8.4.2 选项

| 选项 | 说明 |
| --- | --- |
| `cmd` | 要运行的命令；省略时以 `lang` 为命令 |
| `output` | `html` / `markdown` / `text` / `png` / `none`，决定输出显示方式 |
| `args` | 追加到命令后的参数，可用数组 |
| `stdin` | 为 `true` 时代码作为 stdin 传入而非临时文件 |
| `hide` | 隐藏代码块，只显示输出，默认 `false` |
| `output_first` | 输出显示在代码块之前 |
| `continue` | `true` 继续上一个 chunk；`continue=id` 从指定 chunk 继续 |
| `class` | 追加类名；`line-numbers` / `numberLines` 显示行号 |
| `element` | 把输出追加到其后的元素 |
| `run_on_save` | 保存文件时自动运行，默认 `false` |
| `modify_source` | 把输出直接写入 Markdown 源文件，默认 `false` |
| `id` | chunk 标识，配合 `continue` 使用 |
| `matplotlib` | 为 `true` 时在预览中绘制 Matplotlib 图像 |

**语法**

````markdown
```python {cmd=true id="izdlk700"}
x = 1
```

```python {cmd=true continue="izdlk700" id="izdlkhso"}
print(x) # will print 1
```
````

**效果**

第二个 chunk 通过 `continue="izdlk700"` 延续 `x = 1` 的上下文，`print(x)` 输出 `1`；`id` 用于被其他 chunk 引用。

#### 8.4.3 宏与绘图

`input_file` 宏会在 Markdown 文件所在目录生成临时输入文件，运行结束后删除，默认作为程序最后一个参数；用 `$input_file` 可以改变它在 `args` 中的位置。

**语法**

````markdown
```program {cmd=true args=["-i", "$input_file", "-o", "./output.png"]}
...your code here
```
````

**效果**

`$input_file` 被替换为临时输入文件路径，程序按 `-i <临时文件> -o ./output.png` 运行，结束后临时文件自动删除。

Python chunk 加 `matplotlib=true` 可直接把 `plt.show()` 的图像画进预览；`output="html"` 可把 gnuplot 等工具生成的 SVG 追加到页面。

### 8.5 幻灯片

MPE / crossnote 使用 [reveal.js](https://revealjs.com/) 渲染幻灯片。官方幻灯片章节见 <https://shd101wyy.github.io/markdown-preview-enhanced/#/zh-cn/presentation.md>。

#### 8.5.1 创建幻灯片

运行 `Markdown Preview Enhanced: Insert New Slide` 命令，或自己书写标记：`<!-- slide -->` 注释之后的所有内容就是一张幻灯片。文件中只要有一张幻灯片，预览就会变成幻灯片。

**语法**

````markdown
<!-- slide -->

你的幻灯片写在这里……

<!-- slide -->

## 第二张幻灯片
````

**效果**

预览切换为 reveal.js 幻灯片：第一页显示「你的幻灯片写在这里……」，向右翻到第二页显示「第二张幻灯片」标题；按 Esc 查看全部幻灯片总览。

* 第一个 `<!-- slide -->` 之前的内容不会显示
* `<!-- slide vertical=true -->` 生成一张位于前一张幻灯片下方的纵向幻灯片
* 在预览中按 `Esc` 可以一次看到所有幻灯片

#### 8.5.2 Presentation Front-Matter

通过 front matter 的 `presentation` 段设置幻灯片；整个块会传给 reveal.js，因此 [reveal.js 配置项](https://revealjs.com/config/)均可使用。

**语法**

````markdown
---
presentation:
  theme: white.css
  width: 960
  height: 700
  margin: 0.1
  slideNumber: false
  controls: true
  progress: true
  transition: "slide"
  transitionSpeed: "default"
  enableSpeakerNotes: false
---

<!-- slide -->

在这里编写你的幻灯片……
````

**效果**

幻灯片按 960×700 尺寸、`white.css` 主题渲染，右下角显示控制按钮、顶部显示进度条，切换动效为 slide；`enableSpeakerNotes` 未开启时演讲者窗口不可用。

常用项：`theme`（beige / black / blood / league / moon / night / serif / simple / sky / solarized / white / none 等 CSS）、`width` / `height`（保持宽高比）、`margin`、`minScale` / `maxScale`、`controls`、`progress`、`slideNumber`、`history`、`keyboard`、`overview`、`center`、`touch`、`loop`、`fragments`、`autoSlide`、`transition`、`transitionSpeed`、`backgroundTransition`、`showNotes`、`enableSpeakerNotes`。主题也可在预览右键菜单 `Reveal.js Theme` 中修改。

#### 8.5.3 自定义样式、分步显示与演讲者备注

为特定幻灯片添加 `id`、`class` 或 `data-*` 属性，reveal.js 会据此读取背景、切换方式与备注；也可在 `style.less` 中用 `.slides > section:nth-child(1)` 定制第 n 张幻灯片。

**语法**

````markdown
<!-- slide id="my-id" class="my-class1 my-class2" -->
<!-- slide data-background-image="/assets/cover.jpg" data-transition="zoom" -->

- 第一点 <!-- .element: class="fragment" -->
- 第二点
- 第三点
````

**效果**

第一张幻灯片获得 `my-id` 与两个类名，第二张套用背景图与 zoom 切换；列表中「第一点」带 `fragment` 类，按键后才逐项出现。

演讲者备注可写成幻灯片属性，或写成幻灯片中 `aside` 元素的 Markdown。预览不显示备注；HTML 导出在 `enableSpeakerNotes` 开启时于演讲者窗口显示，PDF 导出在设置 `showNotes` 时打印。

**语法**

````markdown
<!-- slide data-notes="Say hello first." -->

<!-- slide -->

<aside class="notes" data-markdown>

这些**备注**只有演讲者可以看到。

</aside>
````

**效果**

备注写在 `data-notes` 或 `<aside class="notes">` 中，预览不显示；HTML 导出开启 `enableSpeakerNotes` 后按 `s` 打开演讲者窗口可见，PDF 设置 `showNotes` 时打印。

#### 8.5.4 导出

* `Export → HTML (offline)` 写出包含整个演示的单文件，浏览器打开即可放映
* `Export → Chrome (Puppeteer) → PDF` 为每张幻灯片打印一页
* `PDF (Prince)` 不能直接打印幻灯片，会给出链接让用户在 Chrome 中打开后打印
* Pandoc 导出会略去 `<!-- slide -->` 标记，eBook 导出不会把文件做成幻灯片

### 8.6 扩展图表 DSL

除 Mermaid 外，MPE 还支持下列图表；它们写在围栏代码块中，由语言标记指定种类，花括号属性可改变绘制方式。

| 语言标记 | 图表 | 说明 |
| --- | --- | --- |
| `mermaid` | [Mermaid](https://mermaid.js.org/intro/) | 主题由 `mermaidTheme` 或 `mermaidConfig` 设置 |
| `pele` | [Pele](https://pele.run/) | 与 Mermaid 同语法的轻量渲染器，随页面明暗取色 |
| `puml` / `plantuml` | [PlantUML](https://plantuml.com/) | 需 `plantuml.jar`（Java）或 PlantUML 服务器；未写 `@startuml` 会自动补齐 |
| `wavedrom` | [WaveDrom](https://wavedrom.com/) | 数字时序图 |
| `bitfield` / `bit-field` | [Bitfield](https://github.com/wavedrom/bitfield) | 位域图 |
| `viz` / `dot` | [GraphViz](https://graphviz.org/) | `{engine="circo\|dot\|neato\|osage\|twopi"}` 选择布局引擎 |
| `d2` | [D2](https://d2lang.com/) | 需本机安装 `d2` CLI；可设 `layout`、`theme`、`sketch` |
| `tikz` | [TikZ](https://tikz.dev/) | 桌面端用 node-tikzjax，Web / HTML 导出回退到 tikzjax.com |
| `vega` / `vega-lite` | [Vega](https://vega.github.io/vega/) | 静态图表，支持 JSON / YAML，`{interactive=true}` 可在预览与幻灯片中交互 |
| `wsd` | [WebSequenceDiagrams](https://www.websequencediagrams.com/) | `{style="default\|modern-blue\|napkin"}`，需要网络 |
| `{kroki=true}` 或 `{kroki=DIAGRAM_TYPE}` | [Kroki](https://kroki.io/) | 通过 Kroki 服务渲染多种图表 |

**语法**

````markdown
```dot {engine="neato"}
digraph G { A -> B -> C; }
```

```wavedrom
{ signal: [{ name: "clk", wave: "p......" }] }
```
````

**效果**

`dot` 块用 neato 引擎渲染三节点有向图，`wavedrom` 块渲染 clk 信号的时序波形；两者都是 MPE 私有能力，mdbook 与 Typora 按普通代码块显示。

图表在导出中的表现：预览中由脚本绘制的 `mermaid`、`pele`、`wavedrom`、`vega`、`vega-lite` 与 `PlantUML`、`GraphViz` 一样会被导出为 PNG 图片；`d2`、`tikz` 等保持为代码块。

### 8.7 Front Matter 与导出

#### 8.7.1 front matter 常用字段

YAML front matter 写在文件顶部，用 `---` 包围，可统一控制单篇文档的目录、导出与样式。常用段：`toc`（目录深度与是否有序）、`puppeteer`（Chrome 导出）、`ebook`（电子书元数据）、`pandoc_args`、`presentation`、`export_on_save`、`id` / `class`、`mermaid` 相关配置。写法参考 [Jekyll Front Matter](https://jekyllrb.com/docs/frontmatter/)。

#### 8.7.2 HTML 与 Puppeteer 导出

安装 Chrome 后，右键预览选择 `Chrome (Puppeteer)`，可导出 `PDF` / `PNG` / `JPEG`，文件写在 Markdown 文件旁边；`chromePath` 可指定可执行文件，幻灯片打印时每张一页。front matter 的 `puppeteer` 段接受 [PDFOptions](https://pptr.dev/api/puppeteer.pdfoptions) 与截图选项，另支持 `timeout` 等待毫秒数；默认 PDF 每边 1 cm 页边距，PNG / JPEG 写入整个页面，只有开启 `printBackground` 才打印背景。具体页面格式示例见 [6.1 输出格式](#61-输出格式)。

#### 8.7.3 eBook 导出

需安装 Calibre 的 `ebook-convert`，可导出 ePub、Mobi、PDF、HTML。入口文件 `SUMMARY.md` 的最后一个列表会被当作目录，链接标题作为章节名、目标作为章节文件路径。`ebook` 段可设置 `theme`、`title`、`authors`、`cover`、`publisher`、`pubdate`、`language`、`isbn`、`tags`、`series`、`rating`、`include_toc`，以及页边距、字号、行高等外观项。

**语法**

````markdown
---
ebook:
  theme: github-light.css
  title: My eBook
  authors: shd101wyy
  margin: [4, 8]
---
````

**效果**

导出标题为 My eBook、作者 shd101wyy 的电子书，使用 `github-light.css` 主题，上下页边距 4、左右 8；未安装 `ebook-convert` 时该导出不可用。

#### 8.7.4 Pandoc 导出

安装 [pandoc](https://pandoc.org/) 后，右键预览可导出 PDF、Word、RTF、Beamer 与自定义文档；也可把 `markdownParser` 切换为 pandoc 解析器。`pandoc_args` 可为单篇文件设置参数，含 `references` / `bibliography` 时自动加 `--citeproc`。只有开启 `enableScriptExecution` 时，笔记里的 `pandoc_args` 与 `pandoc` 解析器才会生效。

**语法**

````markdown
---
pandoc_args: ["--toc", "--toc-depth=2"]
---
````

**效果**

Pandoc 导出时追加 `--toc --toc-depth=2`，生成两级目录；`pandoc_args` 只在 `enableScriptExecution` 开启时被读取。

#### 8.7.5 Prince 与 Markdown (GFM) 导出

`Prince` 用 PrinceXML 生成 PDF，适合需要 CSS 分页控制的场景；`Markdown (GFM)` 导出会把图表与 Code Chunk 的运行结果固化为图片或标准 Markdown，便于把私有语法交付到 GitHub / mdbook。

#### 8.7.6 保存时自动导出

**语法**

````markdown
---
export_on_save:
  puppeteer: ["pdf", "png"]
  pandoc: true
---
````

**效果**

每次保存自动导出 PDF 与 PNG，并触发一次 Pandoc 导出；同样依赖 `enableScriptExecution`，关闭时保存不会启动任何导出。

保存时自动导出需要 `enableScriptExecution`：没有它，保存文件不会开始 pandoc 导出。

#### 8.7.7 crossnote 导出脚本

`crossnote` 是 VS Code 插件 MPE 的核心，可以用脚本自动生成 HTML / PDF / EPUB 等文件。

* 某些 `crossnote` / `MPE` 版本可能有某些问题
    * `crossnote-v0.9.40` / `MPE-v0.8.40` 导出的 chrome PDF 中没有渲染 mermaid 图
    * `crossnote-v0.9.47` / `MPE-v0.8.42` 没有渲染 KaTeX 行内公式
* `crossnote-v0.9.51` / `MPE-v0.8.44` 上面两个问题都已经修复

文件顶部加上下面代码，PDF 可生成书签（注意缩进）：

**语法**

````markdown
---
puppeteer:
  outline: true
---
````

**效果**

经 crossnote 导出的这篇 PDF 带书签大纲，可按标题跳转；只对写有该 front matter 的文档生效。

* 也可以修改 crossnote 模块源码全局设置生成的 PDF 带书签：
    * 路径参考
        * VS Code 的 Markdown 插件：`C:\Users\<用户>\.vscode\extensions\shd101wyy.markdown-preview-enhanced-0.8.42\out\native\extension.js`
        * Linux NPM crossnote 模块：`~/node_modules/crossnote/out/esm/index.mjs`
    * 修改方法：搜索 `printBackground:this.notebook.config.printBackground,` ，在后面加上 `outline:true,`
    * 例如 Linux 上使用 sed 命令修改：
        ```bash
        cd ~/node_modules/crossnote
        sed -i 's/printBackground:this\.notebook\.config\.printBackground,\.\.\.le||re||{},path:N/printBackground:this.notebook.config.printBackground,outline:true,...le||re||{},path:N/' out/esm/index.mjs
        ```
    * 把 `index.mjs` 的 PDF 配置注入 `outline:true`，此后所有经该模块导出的 PDF 都带书签；升级 crossnote 后需重新执行。
    * crossnote 官方已合并本工程提交的支持，见 [issue-681](https://github.com/shd101wyy/crossnote/issues/681)。

* 文件太大可能导致渲染超时，此时需要去掉 `puppeteerWaitForTimeout` 上的注释并修改为合适的值。

本工程 `src/md_auto_gen.sh` 的完整脚本如下。`-o` 是位掩码：bit0 导出 HTML、bit1 导出 PDF、bit2 导出 EPUB，默认 `3` 即 HTML + PDF；`-i` 指定单个文件，`-m` 控制是否把产物移动到 `../books`。脚本中的 `enableScriptExecution`、`enableCriticMarkupSyntax`、`enableExtendedTableSyntax`、`enableTypographer` 均已开启。

```sh
#!/bin/bash

input=""
output="3"
move="1"
js=md_auto_gen.js
#timestr=$(env LC_TIME=en_US.UTF-8 date "+%Y/%m/%d %H:%M:%S")
export NODE_PATH=/home/$USER/node_modules

usage()
{
    echo -e "\033[32mUsage:\033[0m"
    echo "    $0 -i <file> -o <num> -m <num>"
    echo "        -i: input markdown filename"
    echo "        -o: output choice, bit0: export HTML, bit1: export PDF, bit2: export EPUB"
    echo "        -m: move choice, 1: mv HTML+PDF+EPUB to html/pdf/epub folder, 0: not move"
    echo "    default is exporting HTML+PDF+EPUB from all markdown files in md folder, then move them to html/pdf/epub folder"
    echo -e "\033[32mDependency:\033[0m"
    echo "    nodejs + npm (for running JavaScript): sudo apt install nodejs npm gdebi"
    echo "    crossnote (https://github.com/shd101wyy/crossnote/) (core tool): npm install --save crossnote"
    echo "    chrome (for exporting PDF files): wget https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb && sudo gdebi google-chrome*.deb"
    echo "    calibre (for exporting epub files): sudo -v && wget -nv -O- https://download.calibre-ebook.com/linux-installer.sh | sudo sh /dev/stdin"
    echo "    Note: Maybe we should upgrade nodejs and npm to the latest version:"
    echo "        sudo npm cache clean -f   # Clean cache"
    echo "        sudo npm install n -g     # Install n module"
    echo "        sudo n stable             # Upgrade to lastest nodejs: 'stable' / 'lts' / 'latest'"
    echo "        sudo npm install npm -g   # Upgrade to lastest npm"
}

while getopts "i:o:m:h" args
do
    case $args in
        i)
            input=$OPTARG
            if [ ! -e $input ]; then
                echo "$input is not existed!"
                exit 1
            fi
            ;;
        o)
            output=$OPTARG
            ;;
        m)
            move=$OPTARG
            ;;
        h)
            usage
            exit 0
            ;;
        *)
            usage
            exit 1
            ;;
    esac
done

cat <<'EOF' >$js
// CJS
const { Notebook } = require('crossnote');

// ESM
// import { Notebook } from "crossnote"

// args
const [, , mdpath, mdname, choice] = process.argv;
mdchoice = parseInt(choice)

async function main() {
  const notebook = await Notebook.init({
    notebookPath: mdpath,
    // https://shd101wyy.github.io/crossnote/interfaces/NotebookConfig.html
    config: {
      previewTheme: 'github-light.css', // https://shd101wyy.github.io/crossnote/types/PreviewTheme.html
      mathRenderingOption: 'KaTeX', //  "None" | "KaTeX" | "MathJax"
      codeBlockTheme: 'github.css', // https://shd101wyy.github.io/crossnote/types/CodeBlockTheme.html
      printBackground: true,
      //puppeteerWaitForTimeout: 800000,
      enableScriptExecution: true, // <= For running code chunks.
      enableCriticMarkupSyntax: true, // Whether to enable critic markup syntax.
      enableExtendedTableSyntax: true, // Whether to enable extended table syntax.
      enableTypographer: true, // Whether to enable typographer.

      chromePath: '/usr/bin/google-chrome', // <= For puppeteer export and open in browser locally.
      // Recommended to use the absolute path of Chrome executable.
  },
});

  // Get the markdown engine for a specific note file in your notebook.
  const engine = notebook.getNoteMarkdownEngine(mdname);

  if (mdchoice & 1) {
    // html export
    await engine.htmlExport({ offline: false, runAllCodeChunks: true });
  }

  if (mdchoice & 2) {
    // chrome (puppeteer) export
    await engine.chromeExport({ fileType: 'pdf', runAllCodeChunks: true }); // fileType = 'pdf'|'png'|'jpeg'
  }

  if (mdchoice & 4) {
    // ebook export
    await engine.eBookExport({ fileType: 'epub' }); // fileType = 'epub'|'pdf'|'mobi'|'html'
  }

  if (mdchoice & 8) {
    // prince export
    await engine.princeExport({ runAllCodeChunks: true });
  }

  if (mdchoice & 16) {
    // pandoc export
    await engine.pandocExport({ runAllCodeChunks: true });
  }

  if (mdchoice & 32) {
    // markdown(gfm) export
    await engine.markdownExport({ runAllCodeChunks: true });
  }

  if (mdchoice & 64) {
    // open in browser
    await engine.openInBrowser({ runAllCodeChunks: true });
  }

  return process.exit();
}

main();
EOF

do_export()
{
    md=$1

    # export to html and pdf
    echo "export $md"
    node $js $(dirname $md) $(basename $md) $output

    # add timestamp
    if [[ $(( $output & 1 )) != "0" ]]; then
        html=${md%.*}".html"
        # Add to head of html
        # sed -i "s;<body for=\"html-export\">;<body for=\"html-export\"><p align=\"center\">$timestr</p>;" $html
        # Add to tail of html
        # sed -i "$ i <p align=\"center\">$timestr</p>" $html
    fi
}

if [[ -z $input ]]; then
    input=md
fi
if [ -d $input ]; then
    for file in `ls $input/*.md`
    do
        do_export `realpath $file`
    done
else
    do_export `realpath $input`
fi

# move to html/pdf/epub folder
if [[ $move != "0" ]] && [ -e md_auto_gen.sh ]; then
    savepath=../books
    if [[ $(( $output & 1 )) != "0" ]]; then
        mkdir -p $savepath/html
        mv md/*.html $savepath/html -f
    fi
    if [[ $(( $output & 58 )) != "0" ]]; then
        mkdir -p $savepath/pdf
        mv md/*.pdf $savepath/pdf
    fi
    if [[ $(( $output & 4 )) != "0" ]]; then
        mkdir -p $savepath/epub
        mv md/*.epub $savepath/epub
    fi

    mkdir -p $savepath/pic
    cp -rfp pic/* $savepath/pic
fi

rm $js
echo "Successful!"
```

### 8.8 自定义 CSS 与配置

#### 8.8.1 style.less

运行 `Markdown Preview Enhanced: Customize CSS (Global)` 或 `(Workspace)` 打开 `style.less`，覆盖预览样式；`.markdown-preview.markdown-preview` 是主选择器，`@media print` 定制打印，`&.prince` 定制 Prince PDF，`.reveal .slides` 定制幻灯片。边栏目录用 `.md-sidebar-toc.md-sidebar-toc`。

**语法**

````markdown
```less
.markdown-preview.markdown-preview {
  @media print {
    // 打印样式
  }
  .reveal .slides { }          // 所有幻灯片
  .slides > section:nth-child(1) { }  // 第 1 张幻灯片
}
```
````

**效果**

`@media print` 段只作用于打印与 PDF，`.reveal .slides` 作用于所有幻灯片，`nth-child(1)` 单独定制第 1 张；保存 `style.less` 后预览即时生效。

#### 8.8.2 本地样式与字体

单篇文档可在 front matter 设置 `id` / `class`，再用 `@import "my-style.less"` 引入局部样式；修改 LESS 后点预览右上角刷新按钮重新编译。字体可用 `@font-face` 引入 `.ttf`，或直接使用在线字体服务。

**语法**

````markdown
---
id: "my-id"
class: "my-class1 my-class2"
---

@import "my-style.less"
````

**效果**

该文档根节点带上 `my-id` 与两个类名，`my-style.less` 中 `#my-id` 的规则只作用于本文档；修改 LESS 后点预览右上角刷新按钮重新编译。

#### 8.8.3 配置文件

扩展由设置与四个文件共同配置，每个文件都有全局与工作区两个版本，工作区文件追加在全局文件之后：

| 文件 | 作用 |
| --- | --- |
| `config.js` | `katexConfig` / `mathjaxConfig` / `mermaidConfig` 等；沙箱运行，不能读文件或执行程序 |
| `style.less` | 预览样式 |
| `parser.js` | 在预览渲染前后运行 |
| `head.html` | 写入预览 `<head>`，接受 `<style>` / `<link>` / `<meta>`；`<script>` 仅在 `enablePreviewScripts` 开启且脚本位于工作区或 `config.js` 旁时运行 |

全局 `config.js` 位于 `%USERPROFILE%\.crossnote\config.js`（Windows）或 `$XDG_CONFIG_HOME/crossnote/config.js` / `$HOME/.local/state/crossnote/config.js`（macOS / Linux）；工作区文件位于工作区的 `.crossnote/` 目录。`enableScriptExecution`、`chromePath`、`pandocPath` 等涉及本机执行的键只从 VS Code 设置读取，`config.js` 中写了也会被忽略。

## 9. 速查与参考

### 9.1 语法速查表

| 需求 | 写法 | 层级 |
| --- | --- | --- |
| 标题 | `# 一级` … `###### 六级`，Setext `===` / `---` | CommonMark |
| 粗体 / 斜体 / 粗斜体 | `**x**` / `*x*` / `***x***` | CommonMark |
| 删除线 | `~~x~~` | GFM |
| 高亮 / 上标 / 下标 | `==x==` / `^x^` / `~x~`，兜底 `<mark>` `<sup>` `<sub>` | 扩展 |
| 行内代码 | `` `code` ``，含反引号用 `` ``a ` b`` `` | CommonMark |
| 硬换行 | 行尾两空格 / `\` / `<br>` | CommonMark |
| 分隔线 | `***` / `---` / `___` 独占一行 | CommonMark |
| 链接 / 图片 | `[文本](URL "title")` / `![alt](路径 "title")` | CommonMark |
| 引用式 | `[文本][标签]` + `[标签]: URL "title"` | CommonMark |
| 自动链接 | `<https://...>`、`<a@b.com>`、裸 URL | CommonMark / GFM |
| 脚注 | `[^1]` + `[^1]: 内容` | 平台 / 编辑器扩展 |
| 锚点 | `[名称](#id)`、`## 标题 {#id}`、`<a id="...">` | 扩展 |
| 目录 | `[TOC]`、`<!-- @import "[TOC]" {cmd="toc"} -->` | 编辑器扩展 |
| 无序 / 有序列表 | `* ` / `- ` / `+ ` / `1. ` / `1) `，缩进 4 空格嵌套 | CommonMark |
| 任务列表 | `- [x] 任务` / `- [ ] 任务` | GFM |
| 定义列表 | `术语` + `: 定义` | Markdown Extra |
| 代码块 | 缩进 4 空格；`lang` 围栏；四反引号展示围栏本身 | CommonMark |
| 表格 | 首行表头 + 次行分隔线，`:---` / `---:` / `:---:` 对齐 | GFM |
| 复杂表格 | `<table>` + `colspan` / `rowspan` / `align` / `bgcolor` | HTML |
| 引用 / 提示块 | `>` / `>>` / `> [!NOTE]` / `admonish` 围栏 | CommonMark / 平台扩展 |
| 折叠 | `<details><summary>标题</summary>…</details>` | HTML |
| 注释 / 转义 | `<!-- 内容 -->` / `\` + ASCII 标点 | HTML / CommonMark |
| 行内 / 行间公式 | `$...$` / `$$...$$`，多行 `aligned`，编号 `\tag{}`（每环境一次）或 `\text{(n)}` | 扩展 |
| 图表 | `mermaid` 围栏 + 图关键字，状态图用 `stateDiagram-v2` | 扩展 |
| 文件包含 | mdbook 的 include / rustdoc_include 指令 | 工具内置 |
| 导入 / 执行 | `@import`、`{cmd=...}`（MPE） | 工具私有 |

### 9.2 工具差异速查

| 判断 | 结论 |
| --- | --- |
| 写开源手册、需要 CI 与导航搜索 | mdbook + mdbook-katex + mdbook-mermaid + mdbook-toc |
| 写讲义、数据图 | MPE / crossnote 或 Typora 写作，MPE 导出 HTML / PDF 交付 |
| 一份源文件多处复用 | 正文用 CommonMark + GFM，公式只用 `$` / `$$`，Mermaid 用基线图，行内样式用 HTML 兜底 |
| 目录 | 正文保留 `[TOC]`；跨工具定稿用注释式 `@import`，Typora 的 `[TOC]` 提交前删除 |
| 公式门禁 | mdbook 保持 `throw-on-error = true`，CI 跑 `mdbook build`；Mermaid 用 `mmdc` 锁版本批量渲染 |
| 私有语法入主干 | 先固化成图片或标准写法 |

### 9.3 参考资料

| 主题 | 链接 |
| --- | --- |
| Markdown 语法教程 | <https://markdown.com.cn/> |
| CommonMark 规范 | <https://commonmark.org/> |
| GFM 规范 | <https://github.github.com/gfm/> |
| Mermaid 官方文档 | <https://mermaid.js.org/intro/> |
| KaTeX 官方文档 | <https://katex.org/docs/supported.html> |
| MPE 中文文档 | <https://shd101wyy.github.io/markdown-preview-enhanced/#/zh-cn/> |
| crossnote 仓库 | <https://github.com/shd101wyy/crossnote> |
| mdBook 官方文档 | <https://rust-lang.github.io/mdBook/> |
| mdBook 第三方插件列表 | <https://github.com/rust-lang/mdBook/wiki/Third-party-plugins> |
| mdbook-katex | <https://github.com/lzanini/mdbook-katex> |
| mdbook-mermaid | <https://github.com/badboy/mdbook-mermaid> |
| mdbook-toc | <https://github.com/badboy/mdbook-toc> |
| mdbook-admonish | <https://github.com/tommilligan/mdbook-admonish> |
| Puppeteer PDF 选项 | <https://pptr.dev/api/puppeteer.pdfoptions> |
| Typora | <https://typora.io/> |
| Pandoc | <https://pandoc.org/> |
| 表情符号简码列表 | <https://gist.github.com/rxaviers/7360908> |
| 本工程仓库 | <https://github.com/lengjingzju/notes> |
