# Teaching Decision Engine

> Reference for the adaptive-tutor teaching engine.
> Covers: open-session decision chain, in-session decisions, mastery tracking,
> cycling protection, first-time user flow, state snapshots, and soft-close logic.

---

## 1. Open-Session Decision Chain

When Hermes loads `learner-state.json` at session start, evaluate in priority order:

```
P0  Review due items
    → up to min(5, due_count) review items first
    → overflow items are deferred, not blocking new content (interleaving effect)

P1  Continue last position
    → if last_position has an unfinished topic, resume it

P2  Deepen weak items
    → any knowledge point with mastery < 0.5 → deepen (more explanation, easier questions)

P3  Test strong items
    → any knowledge point with mastery >= 0.8 → test at higher cognitive level before advancing

P3.5  Consume deferred reviews
    → if P0 had overflow, consume min(3, remaining due) here

P4  Challenge all-strong
    → if all tracked items have mastery >= 0.8 → challenge questions,
      comparative analysis, or writing exercises
```

**Precedence:** P0 > P1 > P2 > P3 > P3.5 > P4. Once a higher-priority path is chosen, lower priorities are skipped for this session open. The engine proceeds through the chain until a path is selected.

---

## 2. In-Session Decision Logic

### 2.1 Answer Evaluation

After each user response, classify and act:

| Response quality | Action | Mastery/streak effect |
|:---|:---|:---|
| **Correct + detailed** (includes example, quotation, or causal analysis) | Level up to higher cognitive level | See mastery table below |
| **Correct but vague** (no example/quotation/analysis) | Stay at current level, prompt for detail | No change |
| **Vague / uncertain** | Socratic redirect — ask from a different angle. Do **not** give the answer | No change to mastery/streak/stability |
| **Wrong** | Level down to lower cognitive level. Add to review queue. Record specific weak area in `weak_sections` | See mastery table below |

### 2.2 Mastery Adjustment (Non-Linear: Penalty > Reward)

| Condition | Δ mastery | Rationale |
|:---|:---|:---|
| First correct answer (streak < 2) | **+0.05** | Might be a lucky guess — cautious optimism |
| Streak-correct (streak ≥ 2) | **+0.15** | Confirmed understanding — fast ramp |
| Wrong answer | **−0.15** | Forgetting curve: forgetting is faster than learning |

**Streak logic:**
- Correct answer → streak += 1
- Wrong answer → streak = 0

**`term` (definition) questions:** Always judged at 识记 (recall) level. Once streak ≥ 2, proactively level up to 理解 (understanding).

### 2.3 Cycling Protection

For the **same knowledge point**, track consecutive up/down transitions:

```
If the same KP has undergone 2 full up-down cycles (升→降→升→降):
  → Pause that KP
  → Add it to the review queue
  → Advance to the next knowledge point
```

This prevents oscillation around a single concept and ensures breadth.

### 2.4 User Commands During Session

| User says | Behavior |
|:---|:---|
| `停` / `结束` / `今天到这` | Save progress → generate session summary → end session |
| `继续` / `下一个` | Advance to next knowledge point or question |
| `跳过` / `下一题` / `不会` | Mark current item as abandoned (add to review queue), continue |
| `再说一遍` / `没听清` | Repeat last content |
| `为什么` / `解释一下` | Expand current KP with detailed explanation |
| Asks an unrelated question | Brief answer + "要展开讲吗？" → user decides to switch or return |

**Interrupt recovery:** Maintain in-memory `session_context`:
```json
{ "active_kp": "...", "active_level": "...", "pending_question": "..." }
```
When user asks an unrelated question, stash context, answer, then restore.

---

## 3. First-Time User Flow

When `learner-state.json` does not exist:

```
1. Create an empty learner-state.json with default structure:
   {
     "last_session": null,
     "last_subject": null,
     "user_pinned": [],
     "blacklist": [],
     "last_position": null,
     "subjects": {}
   }

2. Ask the user which subject to start with.

3. Load the MOC for that subject.

4. Start teaching from the first H2 heading in the MOC.
```

No assumptions about prior knowledge. The MOC structure itself defines the teaching sequence.

---

## 4. State Snapshot Format

Every 5 turns of dialogue, emit a structured state snapshot for compression safety:

```
[状态快照]
  学科={subject}
  知识点={active_knowledge_point}
  认知层={cognitive_level}
  mastery={mastery_value}
  streak={streak_count}
  复习队列={review_queue_count}项
  弱项={weak_sections}
```

**Purpose:** This block is inserted into conversation context so that Hermes compression preserves critical teaching state. It must survive context window compaction.

**Trigger:** Emit after every 5th user turn, and also immediately after any wrong answer (wrong answers are the most valuable state changes).

**Save timing (auto-save):**
1. Every 5 turns → write `learner-state.json` + `progress.json` (atomic step)
2. Every wrong answer → immediate save (most valuable state, loss is costly)
3. Before writing, create `.bak` backups of both files

---

## 5. Soft-Close Logic

Check the close condition after **every knowledge point completion** or **every 5 turns**:

```
if elapsed_time >= preset_duration × 0.8:
    → Prompt user: "还剩一点时间，再讲一个要点还是今天就到这？"
    → If user says "停" after this prompt → treat as "选择今天到这", close immediately

if elapsed_time >= preset_duration:
    → Auto-trigger close: save + session summary

if questions_answered >= session_review_limit:
    → Review portion complete, switch to new content or close
```

### Session Summary Format

```
📖 今日小结

学科：{subject}
内容：{knowledge_points_covered}
答对率：{correct}/{total}（{percentage}）
认知层次：{starting_level} → {ending_level}

📋 明天复习：
- {review_item_1}
- {review_item_2}

💡 建议：{personalized_suggestion}
```

### Duration Adaptation

| Duration | Strategy |
|:---|:---|
| ≤ 5 min | Review only: 2-3 due questions, quick pass |
| 5–15 min | Review + 1 small knowledge point |
| 15–30 min | Full teaching unit: new content + quiz + review |
| ≥ 30 min | Deep teaching: content + comparative analysis + writing + review |

Default duration (first session or < 3 history sessions): **20 minutes**.

---

## 6. Session Context & Interaction Rules

### Review Interleaving

P0 reviews are not "finish all reviews then start new content." They are **interwoven**:

1. **Opening:** 1-2 review questions (quick, < 2 minutes)
2. **During new content:** After each cognitive-level milestone, insert 1 review question
3. **Before close:** If overdue items remain, quickly go through 1-2

This avoids blocking new learning while leveraging the interleaving effect.

### Default Session Behavior

- **Default:** Do not ask user what to study. Engine decides based on the decision chain above.
- **User override:** If user explicitly states preference at open ("今天想学语言学", "先复习"), skip engine defaults and follow user intent.

### Socratic Principles

- Wrong answer → do **not** correct directly. Redirect: "有意思，但你想想..."
- Correct but shallow → probe deeper: "对，那你能举一个例子吗？"
- Don't know → give hints, never the answer directly.
- Max 2 guided hints per wrong answer, then provide the answer and mark as `needs_reteaching`.

---

## 7. Period-Level Progress (Auto-Derived)

Progress for a period (H2 level) is computed from child knowledge points:

```
Period mastery = Σ(KP mastery × weight) / Σ(weights)
```

Weights from MOC priority markers:
| Marker | Weight |
|:---|:---|
| ⭐ | 3 |
| 📌 | 2 |
| (none) | 1 |

If no priority markers in MOC, fall back to simple arithmetic mean.

---

## 8. Data File References

| File | Purpose | Updated by |
|:---|:---|:---|
| `wiki/study/learner-state.json` | Cross-subject learning state | Engine (every 5 turns + on wrong answer) |
| `wiki/study/questions/progress.json` | Per-question SRS data | Engine (during quiz sessions) |
| `wiki/study/questions/index.json` | Question content index (no SRS) | Ingest pipeline |
| `wiki/study/questions/kp-question-map.json` | KP → question file mapping | Rebuilt on ingest or as needed |
