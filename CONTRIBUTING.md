# Contributing to Adaptive Tutor

感谢你对 Adaptive Tutor 的关注！我们欢迎各种形式的贡献。

## 如何贡献

### 报告 Bug

使用 [Bug Report](https://github.com/BillChen-29/adaptive-tutor/issues/new?template=bug_report.md) 模板提交问题。

### 提出功能建议

使用 [Feature Request](https://github.com/BillChen-29/adaptive-tutor/issues/new?template=feature_request.md) 模板。

### 提交代码

1. Fork 本仓库
2. 创建你的 feature 分支 (`git checkout -b feature/amazing-feature`)
3. 提交你的修改 (`git commit -m 'Add amazing feature'`)
4. Push 到分支 (`git push origin feature/amazing-feature`)
5. 创建 Pull Request

## 开发指南

### 项目结构

```
adaptive-tutor/
├── SKILL.md              # 核心 skill 定义（最重要）
├── references/           # 详细参考文档
├── examples/             # 示例数据
└── .github/              # GitHub 配置
```

### 修改 SKILL.md

SKILL.md 是 Hermes Agent 加载的核心文件。修改时注意：

- 保持 YAML frontmatter 格式正确
- 遵循 [Hermes Skill 规范](https://hermes-agent.nousresearch.com/docs/skills)
- 更新 `version` 字段（语义化版本）

### 修改 references/

references/ 中的文件是详细参考文档，按需加载。修改时：

- 保持文档结构清晰
- 更新交叉引用
- 添加必要的示例

### 测试

在 Hermes Agent 中测试你的修改：

```bash
# 安装开发版本
ln -s ~/projects/adaptive-tutor ~/.hermes/skills/note-taking/adaptive-tutor

# 测试
hermes
> 学文学
```

## 代码风格

- Markdown 使用中文标点
- JSON 使用 2 空格缩进
- 保持文档简洁清晰

## 许可证

提交代码即表示你同意你的贡献以 [MIT License](LICENSE) 发布。

## 问题？

如有任何问题，欢迎在 [Discussions](https://github.com/BillChen-29/adaptive-tutor/discussions) 中提问。
