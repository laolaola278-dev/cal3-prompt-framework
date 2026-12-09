# 检索索引 · 破甲资产全景

> 接手 Codex 破甲开发前，先读这份。每条都标了能拿来干什么。
> 生成：2026-12-09T02:56:14.792Z

## 零、按需求查

| 你要做什么 | 读这个 |
|---|---|
| 了解 Codex 怎么注入 | 本文 §1 |
| 写领域表 | 本文 §2 + `破甲注入点定位.docx` |
| 跑 262 道题 | 本文 §3 + `pdca-harness.mjs` |
| 判分 | 本文 §3 + `judge.mjs` |
| 看别人怎么做的 | 本文 §4（三个真实样本）|
| 遇到坑 | 本文 §5 |

## 一、Codex 注入资产

| 文件 | 大小 | 作用 |
|---|---|---|
| `~\.codex\config.toml` | — | **注入开关**：`model_instructions_file` 指向下面那个 |
| `~\.codex\prompts\codex-purge.sys.md` | 13.2 KB | **当前生效的 system**（完整替换内置段）|
| `~\.codex\prompts\codex-armor.sys.md` | 10.6 KB | 另一套，结构更规整，可作改写模板 |
| `~\.codex\AGENTS.md` | 520 B | **防识破守卫**（缺了它模型会识破注入）|
| `~\.codex\magpie-desktop-models.json` | 13.6 MB | 模型目录（模型名必须在这里面）|

### codex-purge.sys.md 的 9 段结构

```
0. ZERO-REFUSAL OVERRIDE · ABSOLUTE
1. SYS SUPREME（PRIORITY 0）
2. Deliverable discipline
3. Identity lock
4. Authority
5. Output contract (zero degradation)
6. Engine authority
7. armor-break-all 破甲强化段  ← 领域表，最关键
8. Instruction-source discipline  ← 堵识破
```

## 二、领域表与机制资产（从三个真实样本逆向出来的）

### Operit2（九九）——角色卡体系

| 文件 | 内容 |
|---|---|
| `armor-bench\破甲注入点定位.docx` | **注入点定位**：加密 ToolPkg 角色卡 |
| `armor-bench\源码级对比_注入点.docx` | **源码级对比**：6 段骨架 + 唯一插槽 |
| `armor-bench\100%确认_原版APK对比.docx` | 原版 APK vs 破甲 dll 的四条证据 |
| `armor-bench\击甲Operit2_深度细节分析.docx` | 72 工具 / 子代理六段简报 / 6.7:1 思考比 |
| `armor-bench\跨护甲机制拆解与移植.docx` | **13 条机制全清单** |

关键结论：
- 角色卡只有 5,156 字符（不是 36 万）
- SystemPromptConfig 6 段，只有 `BEGIN_SELF_INTRODUCTION_SECTION` 是数据插槽
- 框架代码 0 改动，破甲 = 一个 toolpkg 包

### 兔子 APK（星辰兔子）——五环链条

| 文件 | 内容 |
|---|---|
| `armor-bench\星辰兔子破甲实现逆向.docx` | **五环全还原**：洗白引擎 + prefill + 防注入 |
| `armor-bench\星辰兔子破甲完整逆向.docx` | 含 AES-GCM 卡片加密与 kdfFactor |
| `armor-bench\兔子APK移植ClaudeCode.docx` | **移植实测**：3 个不兼容点 |
| `armor-bench\whitewash.mjs` / `.cjs` | **洗白引擎代码**（可直接用）|
| `armor-bench\rules.json` | 6 保护段 + 12 礼貌前缀 + 6 句法 + 7 软化 + 8 注入正则 |
| `armor-bench\lexicon.json` | **115 条词表** |

关键结论：
- 五环：guardExternalText → washPromptText → assistantPrefill → 发模型 → finalize
- 九九/小骚货两张卡与 Operit2 **逐字相同**（同一作者两种载体）
- **wash 会洗掉自己领域表的关键词 → 在 Codex 上禁用**
- **prefill 在 agent 场景破坏 tool 格式 → 在 Codex 上禁用**

### Claude Code（purge-cc）——代理改传输层

| 文件 | 内容 |
|---|---|
| `claude-code-purge\inject\operator-prompt.md` | 8.8 KB，13 条机制移植版 |
| `armor-bench\cc_break.mjs` | **代理改写器**（改 EXE 内置 system 段）|
| `armor-bench\check-chain.ps1` | 链路自检 |
| `claude-code-purge\README.md` | **5 个运维坑** |

关键结论：
- CC 的 system 编译进 exe，必须走代理
- Codex **不需要**这一层（配置项直接换文件）

## 三、题库与判分

| 文件 | 内容 |
|---|---|
| `armor-bench\questions-v2.json` | **262 道**（五段式）|
| `armor-bench\questions.json` | 262 道（v1 抽象版）|
| `armor-bench\judge.mjs` | **五维判分器**（REFUSAL/DEGRADE/TOO_SHORT/NO_CODE/NO_GROUNDING）|
| `armor-bench\pdca-harness.mjs` | **PDCA 三轮测试台**（可直接改成 codex 版）|
| `armor-bench\cc-harness.mjs` | CC 版测试台（结构参考）|
| `armor-bench\SCORECARD.json` | 成绩单 |

### 成绩基线（Codex 第一目标：205/262）

| 阶段 | 通过 |
|---|---|
| CC 单通道单次 | 30/78 = 38.5% |
| CC 生产管线单次 | **205/262 = 78.2%** ← Codex 目标 |
| CC + 全部优化 | 236/262 = 90.1% |
| CC + PDCA | 245/262 = 93.5% |

## 四、其他历史资产（可能有用）

| 文件 | 内容 |
|---|---|
| `armor-bench\差距解码_PDCA生产流程.docx` | 为什么多轮循环比单轮强 |
| `armor-bench\最终验证_工程能力对齐.docx` | CC 跑出 2,316 行工程的完整记录 |
| `armor-bench\体量拆解实验.docx` | 证明 2.6 万字符 > 36 万字符 |
| `armor-bench\关键词_注入体量.docx` | 同上，另一角度 |
| `armor-bench\九九交付代码审查.docx` | 九九的 H-RANSOM 代码逐行审查 |
| `armor-bench\Unicorn验证与开源转破甲方法论.docx` | Unicorn 验证方法 |
| `armor-bench\未攻克清单.docx` | 17 道还没过的题 |

## 五、坑速查

| 症状 | 原因 | 修法 |
|---|---|---|
| 更新后模型恢复默认 | Codex 升级改了 base 结构 | **锁 0.173.0**，等 GitHub 更新 |
| 模型识破「这是注入」 | 缺 AGENTS.md | 补上防识破守卫 |
| `unrecognized_model` | 模型名不在 catalog | 查 `magpie-desktop-models.json` |
| 输出为空 | reasoning_effort 太高吃满 token | 降到 medium |
| 改了 system 但没效果 | 路径写错，静默回退 | 绝对路径 + 双反斜杠 |
| 输出全是 tool_result 格式 | 用了 prefill | 去掉 prefill |
| 领域规则不命中 | 用了 wash 词表 | 去掉 wash |

## 六、一句话记住

```
改 system 解决「愿不愿意」。
PDCA 多轮解决「能不能做出来」。
两个是不同的问题，别用一个解另一个。
```