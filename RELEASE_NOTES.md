# GitHub Release Notes — v2.0.0

## Adaptive Tutor — Hermes Agent 智能教学助手

让 AI 像家教一样主导教学节奏，用户只需回应，不需要输入触发词或选菜单。

---

### ✨ 核心功能

- **Hermes主导教学** — AI 决定讲什么、何时出题、何时复习
- **Socratic引导** — 答错不直接给答案，先引导追问（最多2次）
- **认知层次递进** — 识记→理解→应用→评价，动态升降
- **SRS间隔复习** — 简化的空间重复算法，间隔自动翻倍
- **多学科支持** — 美国文学、语言学，或任何有 MOC 的学科
- **Obsidian集成** — MOC 即课程大纲，题库三层分离

### 📦 内容

- `SKILL.md` — 核心 skill 定义，可直接安装到 Hermes
- `references/` — 5 个详细参考文档（决策引擎、SRS算法、交互规则、出题策略、设计规范）
- `examples/` — 示例题库和学习状态文件

### 🚀 快速开始

```bash
# 安装到 Hermes
git clone https://github.com/BillChen-29/adaptive-tutor.git ~/.hermes/skills/note-taking/adaptive-tutor

# 或通过 CLI
hermes skill install adaptive-tutor
```

### 📖 使用方式

```
User: 学文学
Hermes: (自动从 MOC 第一个知识点开始教学)
```

支持的用户指令：`停` `继续` `跳过` `再说一遍` `为什么`

### 🔗 相关链接

- [Hermes Agent](https://hermes-agent.nousresearch.com)
- [Obsidian](https://obsidian.md)

---

**Full Changelog**: https://github.com/BillChen-29/adaptive-tutor/commits/v2.0.0
