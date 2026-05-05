# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 2.0.x   | ✅ Yes |
| < 2.0   | ❌ No |

## Reporting a Vulnerability

如果你发现安全漏洞，请不要公开 issue。请通过以下方式联系我们：

1. **Email**: 请通过 GitHub Issues 联系我们
2. **GitHub Security Advisories**: [创建私有报告](https://github.com/BillChen-29/adaptive-tutor/security/advisories/new)

### 报告内容

请包含以下信息：

- 漏洞描述
- 复现步骤
- 影响范围
- 建议的修复方案（如有）

### 响应时间

- 确认收到：48 小时内
- 初步评估：1 周内
- 修复发布：根据严重程度，2-4 周

## 安全注意事项

### 数据存储

Adaptive Tutor 将学习数据存储在本地 Obsidian vault 中：

- `learner-state.json` — 学习状态
- `questions/progress.json` — SRS 进度

这些文件包含用户的学习记录，请妥善保管。

### Hermes Agent

本 skill 运行在 [Hermes Agent](https://hermes-agent.nousresearch.com) 环境中。请参考 Hermes 的安全策略：

- [Hermes Security](https://hermes-agent.nousresearch.com/docs/security)

### 最佳实践

1. 不要将包含个人学习数据的 vault 公开
2. 定期备份学习数据
3. 使用 git 时，确保 `learner-state.json` 在 `.gitignore` 中

---

感谢你帮助保护 Adaptive Tutor 和它的用户！
