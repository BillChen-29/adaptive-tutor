# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-05-05

### Added
- 完整的教学决策引擎 (P0-P4 优先级链)
- SRS 间隔复习算法（简化版，基于 stability）
- 认知层次递进系统（识记→理解→应用→评价）
- Socratic 教学引导（最多 2 次引导，之后直接讲解）
- 用户指令系统（停、继续、跳过、再说一遍、为什么）
- 状态快照机制（每 5 轮对话自动保存）
- 软收尾逻辑（时长检查 + 用户选择）
- 弱项自动追踪（weak_sections）
- 循环保护（同一知识点升降 2 个来回后暂停）
- 示例题库（3 道示例题目）
- 完整的文档体系（5 个参考文档）

### Changed
- 从 v1 的简单问答升级为完整的教学系统
- 数据结构重新设计（三层分离：内容/索引/进度）
- SRS 算法从 SM-2 简化为 stability-based

### Fixed
- 压缩安全问题（状态快照保护关键数据）

## [1.0.0] - 2026-04-01

### Added
- 初始版本
- 基本的问答功能
- 简单的进度追踪

---

## 版本说明

- **Major** (X.0.0): 不兼容的重大改动
- **Minor** (0.X.0): 新功能，向后兼容
- **Patch** (0.0.X): Bug 修复，向后兼容
