# Design Spec v5 — Adaptive Tutor

> 详见 `.hermes/plans/2026-05-05_113000-american-literature-study-skill.md`

本文件为 skill 打包的快照。实现前请读取 plans 目录中的最新版本（可能有更新）。

## 核心数据结构

### learner-state.json
- 用 wikilink 目标名作 key（如 `[[Edgar Allan Poe]]`）
- 每个知识点：mastery, last_studied, weak_sections, stability, last_review
- next_review 不存储，运行时从 last_review + stability × 0.9 动态计算

### 题库三层分离
- `questions/*.md` — 内容（人类可读编辑）
- `questions/index.json` — 索引（含 id, file, question, type, answer 等）
- `questions/progress.json` — SRS 追踪（attempts, correct, streak, last_result）

### SRS 算法（简化版）
- 答对 + mastery ≥ 0.5 + streak ≥ 2 → stability × 2
- 答对但条件不满足 → stability 不变
- 答错 → stability = 1
- 到期 → today - last_review ≥ stability × 0.9

### mastery 调整
- 第一次答对 → +0.05
- 连续答对(streak≥2) → +0.15
- 答错 → -0.15

## 决策引擎

### 开课决策
P0: 到期复习(上限min(5,到期数)) → P1: 继续上次 → P2: mastery<0.5深入 → P3: mastery≥0.8检验 → P3.5: P0顺延项 → P4: 全部≥0.8挑战题

### 交互规则
- 开场：默认不询问，用户可打断指定
- 出题：隐式(识记/理解) vs 显式(认知跃迁/到期复习)
- 答错：引导2次 → 第3次直接讲解 + reteaching
- 指令：停=结束，跳过/不会=跳题
- 软收尾：每知识点或5轮检查时长

### 认知层次 → 题型映射
| 层次 | 可选 type |
|:---|:---|
| 识记 | multiple_choice, fill_blank, term |
| 理解 | short_answer |
| 应用 | essay, analysis |
| 评价 | comparison, essay |
