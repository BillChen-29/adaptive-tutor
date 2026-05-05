# Adaptive Tutor

A Hermes Agent skill for intelligent, Socratic-style teaching with spaced repetition.

> 让 AI 像家教一样主导教学节奏，用户只需回应，不需要输入触发词或选菜单。

## Features

- **Hermes主导** — 不是菜单系统，是真正的家教。AI 决定讲什么、何时出题、何时复习。
- **MOC即大纲** — Obsidian 的 Map of Content 作为课程结构，H2=时期，H3=子流派。
- **Socratic教学** — 引导不给答案。答错追问，最多 2 次，之后直接讲解。
- **认知层次递进** — 识记→理解→应用→评价。答对+详细→升层，答错→降层。
- **SRS间隔复习** — 基于稳定性(stability)的简化算法，间隔自动翻倍。
- **多学科支持** — 美国文学、语言学，或任何有 MOC 的学科。

## Requirements

- [Hermes Agent](https://hermes-agent.nousresearch.com) installed
- Obsidian vault with MOC files for your subjects
- Python 3.10+ (Hermes's built-in Python)

## Installation

### Option 1: Via Hermes CLI

```bash
hermes skill install adaptive-tutor
```

### Option 2: Manual Install

```bash
# Clone to Hermes skills directory
git clone https://github.com/BillChen-29/adaptive-tutor.git ~/.hermes/skills/note-taking/adaptive-tutor
```

### Option 3: Skill Author Mode

```bash
# Clone and link
git clone https://github.com/BillChen-29/adaptive-tutor.git ~/projects/adaptive-tutor
cd ~/.hermes/skills/note-taking
ln -s ~/projects/adaptive-tutor adaptive-tutor
```

## Quick Start

1. **Configure your Obsidian vault path** in `SKILL.md` (or set in Hermes config):

   ```yaml
   # In your Hermes config
   obsidian:
     vault_path: "/path/to/your/obsidian/vault"
   ```

2. **Create MOC files** for your subjects in Obsidian:

   ```markdown
   # American Literature MOC

   ## Colonial & Puritan
   - [[William Bradford]]
   - [[Jonathan Edwards]]

   ## Romanticism
   - [[Edgar Allan Poe]]
   - [[Nathaniel Hawthorne]]
   ```

3. **Start learning:**

   ```
   User: 学文学
   Hermes: (自动从 MOC 第一个知识点开始教学)
   ```

## How It Works

### Decision Engine

When you start a session, the engine decides what to teach:

| Priority | Condition | Action |
|:---------|:----------|:-------|
| P0 | Due reviews | Review up to 5 overdue items first |
| P1 | Last session incomplete | Resume from last position |
| P2 | mastery < 0.5 | Deepen weak knowledge points |
| P3 | mastery ≥ 0.8 | Test at higher cognitive level |
| P4 | All strong | Challenge questions, comparative analysis |

### SRS Algorithm

Simplified spaced repetition based on stability:

```
Correct + mastery ≥ 0.5 + streak ≥ 2 → stability × 2 (interval doubles)
Correct but conditions not met → stability unchanged
Wrong → stability = 1 (back to tomorrow)

Due: today - last_review ≥ stability × 0.9
```

### Mastery Scoring

Non-linear: penalties > rewards (matches forgetting curve):

| Event | Δ mastery |
|:------|:----------|
| First correct | +0.05 |
| Streak-correct (≥2) | +0.15 |
| Wrong | −0.15 |

### Cognitive Levels

| Level | Meaning | Question Types |
|:------|:--------|:---------------|
| 识记 (Remember) | Facts & definitions | multiple_choice, fill_blank, term |
| 理解 (Understand) | Explain & exemplify | short_answer |
| 应用 (Apply) | Analyze with theory | essay, analysis |
| 评价 (Evaluate) | Judge & compare | comparison, essay |

## Data Structure

```
your-vault/
├── study/
│   ├── learner-state.json          # Cross-subject learning state
│   └── questions/
│       ├── index.json              # Question content index
│       ├── progress.json           # SRS tracking data
│       ├── kp-question-map.json    # Knowledge point → questions mapping
│       ├── q001.md                 # Individual question files
│       ├── q002.md
│       └── ...
└── your-moc-files.md
```

### learner-state.json

```json
{
  "last_session": "2026-05-05",
  "last_subject": "american-literature",
  "subjects": {
    "american-literature": {
      "Edgar Allan Poe": {
        "mastery": 0.65,
        "last_studied": "2026-05-05",
        "weak_sections": ["literary theory"],
        "stability": 4,
        "last_review": "2026-05-04"
      }
    }
  }
}
```

### Question File (q001.md)

```markdown
---
id: lit-poe-001
type: short_answer
subject: american-literature
knowledge_point: "Edgar Allan Poe"
source: "教学生成"
refs: ["单一效果", "厄舍府的崩塌"]
---

## Question

Poe 的短篇小说理论四原则是什么？

## Answer

1. 短篇应追求单一效果（single effect）
2. 每个细节都应服务于这个效果
3. 应在第一句话就建立这个效果
4. 篇幅应能在一小时内读完
```

## User Commands

| Command | Behavior |
|:--------|:---------|
| `停` / `结束` / `今天到这` | Save → session summary → end |
| `继续` / `下一个` | Next knowledge point or question |
| `跳过` / `下一题` / `不会` | Skip current item, add to review queue |
| `再说一遍` / `没听清` | Repeat last content |
| `为什么` / `解释一下` | Expand current topic |

## Session Summary

```
📖 今日小结

学科：美国文学
内容：Edgar Allan Poe — 核心思想、代表作品
答对率：3/5（60%）
认知层次：识记 → 理解

📋 明天复习：
- Poe 的文学理论
- 霍桑的象征手法

💡 建议：文学理论部分还不太熟，明天重点复习
```

## File Structure

```
adaptive-tutor/
├── README.md                    # This file
├── LICENSE                      # MIT License
├── SKILL.md                     # Core skill definition
├── references/
│   ├── decision-engine.md       # Session decision logic
│   ├── srs-algorithm.md         # Spaced repetition algorithm
│   ├── interaction-rules.md     # User interaction patterns
│   ├── quiz-strategies.md       # Question generation & cognitive levels
│   └── design-spec-v5.md        # Original design specification
└── examples/
    └── study/
        ├── learner-state.json   # Example learning state
        └── questions/
            ├── index.json       # Example question index
            ├── progress.json    # Example SRS progress
            └── q001.md          # Example question
```

## Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

Distributed under the MIT License. See `LICENSE` for more information.

## Acknowledgments

- Built for [Hermes Agent](https://hermes-agent.nousresearch.com)
- Inspired by SRS algorithms (Anki, SM-2)
- Designed for Obsidian-based knowledge management
