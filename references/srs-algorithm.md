# SRS 简化算法

## 核心规则

### 答题后更新

```
答对 + mastery ≥ 0.5 + streak ≥ 2 → stability *= 2  （间隔翻倍）
答对但条件不满足 → stability 不变（只更新 mastery）
答错 → stability = 1   （回到明天）
```

- **stability**：天数，决定下次复习间隔
- **streak**：连续答对次数，答错归零
- **mastery**：掌握度 0-1，答对 +0.05（首次）/ +0.15（streak≥2），答错 -0.15

### 到期判定

```
today - last_review >= stability × 0.9
```

**不存储 next_review。** due date 运行时从 `last_review + stability × 0.9` 动态计算。

### 每日复习上限

由 session 时长决定（见时长适配表）：

| 可用时长 | 复习上限 |
|:---|:---|
| ≤ 5 分钟 | 2-3 题 |
| 5-15 分钟 | 5 题 |
| 15-30 分钟 | 8 题 |
| ≥ 30 分钟 | 10 题 |

超出上限的到期项顺延到下个 session，不阻塞新课。

---

## 归档条件

```
streak ≥ 5 且对应知识点 mastery ≥ 0.9 → 移入归档队列
```

归档不是删除。归档题不参与日常扫描，但用户可随时复活。

### 活跃/归档队列分离

| 队列 | 内容 | 日常扫描 |
|:---|:---|:---|
| **活跃队列** | streak < 5 或知识点 mastery < 0.9 | ✅ 参与出题和复习 |
| **归档队列** | streak ≥ 5 且知识点 mastery ≥ 0.9 | ❌ 不参与扫描 |

---

## needs_reteaching 重置

当满足以下条件时标记 `needs_reteaching`：

```
SUM(correct) = 0 且 SUM(attempts) >= 3 （对该知识点所有题目聚合统计）
```

触发时机：每次答题评分后，对该知识点下所有题目做聚合统计。

重置动作：
1. 该知识点 stability 重置为 1
2. 该知识点下所有题目 streak 清零
3. 其他知识点不受影响

---

## kp-question-map.json

```json
{
  "Edgar Allan Poe": ["q001.md", "q003.md"],
  "音位": ["q005.md"],
  "超验主义": ["q010.md", "q012.md"]
}
```

- **Key**：wikilink 目标名（知识点名称）
- **Value**：对应题目文件名数组
- **更新时机**：每次 ingest 完成后重新生成，扫描 `questions/` 下所有 `.md` 的 frontmatter
- **用途**：开课时一次加载，用于确定"当前知识点有哪些题"，避免全量加载 index.json

---

## Learner State 中的 SRS 字段

每个知识点在 `learner-state.json` 中存储：

```json
{
  "mastery": 0.4,
  "last_studied": "2026-05-05",
  "weak_sections": ["文学理论", "同时代评价"],
  "stability": 2.5,
  "last_review": "2026-05-05"
}
```

字段说明：
- `mastery`：掌握度 0-1
- `stability`：间隔天数
- `last_review`：上次复习日期（唯一的时间锚点，next_review 不存储）
- `last_studied`：上次学习日期
- `weak_sections`：薄弱方面，自动追踪（连续 2 次在同一方面答对则清除）
