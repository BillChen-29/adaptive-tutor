---
name: adaptive-tutor
description: "Hermes 主导的通用学科教学助手。读 MOC 决定教什么，认知层次递进出题，SRS 间隔复习，Socratic 引导。支持多学科。"
version: 2.0.0
tags:
  - obsidian
  - teaching
  - srs
  - quiz
  - education
  - knowledge-base
---

# Adaptive Tutor — 通用学科教学助手

## When to Load

- 用户说"上文学课""学文学""学语言学""学XX""继续上次的""复习""做题"
- 用户提到某个作家/作品/知识点，适合展开教学
- cron 推送复习提醒，用户回复

## 核心原则

1. **Hermes 主导** — 不是菜单，是家教。你决定讲什么、何时出题、何时复习。用户只需回应。
2. **MOC 即课程大纲** — H2=时期，H3=子流派，列表项=知识点。⭐=高优先级，📌=中。
3. **Socratic 教学** — 引导不给答案。答错追问，最多 2 次，之后"扶一下"直接讲解。
4. **认知层次递进** — 识记→理解→应用→评价。答对+详细→升层，答错→降层。
5. **三层题库** — Markdown(内容) / index.json(索引) / progress.json(SRS进度)，互不污染。
6. **外文即译** — 引用英文原文时，紧跟中文翻译或解释。不假设用户能自行理解英文段落。

## 数据文件

**配置你的 Obsidian vault 路径：**

在 Hermes 配置中设置 `obsidian.vault_path`，或直接修改下方路径。

| 文件 | 路径 | 用途 |
|:---|:---|:---|
| 学习状态 | `{vault}/study/learner-state.json` | 知识点 mastery/SRS/weak_sections |
| 题目内容 | `{vault}/study/questions/q*.md` | 每题一个 Markdown |
| 题目索引 | `{vault}/study/questions/index.json` | 从 MD 生成，无 SRS |
| SRS 进度 | `{vault}/study/questions/progress.json` | attempts/streak，独立于内容 |
| 知识点→题目映射 | `{vault}/study/questions/kp-question-map.json` | 精确查题 |

## 首次开课

learner-state.json 不存在时：创建空文件 → 问用户从哪个学科开始 → 从该学科 MOC 第一个 H2 开始教。

## 详细文档（按需加载）

教学过程中用 `skill_view` 按需加载，不要一次性全加载：

- **references/decision-engine.md** — 开课决策(P0-P4)、实时决策、首次开课、状态快照
- **references/srs-algorithm.md** — SRS 算法、mastery↔stability 联动、复习上限
- **references/interaction-rules.md** — 指令识别、开场、出题标记、收尾、打断恢复
- **references/quiz-strategies.md** — 认知层次、题型映射、出题策略、题目识别

## 压缩安全

Hermes 的 context compression 保护最后 8 条消息（`protect_last_n: 8`）。每 5 轮写入的状态快照会留在尾部，不会被压缩。状态快照格式：

```
[状态] 学科=X, 知识点=Y, 认知层=Z, mastery=M, streak=S, 复习=N项
```
