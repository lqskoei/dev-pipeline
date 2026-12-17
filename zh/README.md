# Dev Pipeline V1.0.0 — 中文版

## 简介

Dev Pipeline 是适用于 Claude Code 的多 Agent 软件工程工作流，包含功能开发（Feature Mode）和问题调查修复（Debug Mode）两种模式。

## 安装

1. 解压本语言包。
2. 将其中的 `.claude` 目录复制到目标项目根目录。
3. 不要覆盖项目已有的 `CLAUDE.md`。如需采用示例规则，请将 `CLAUDE.md.example` 中需要的内容合并到现有文件。
4. 在项目根目录运行 `claude`。
5. 如果 Skill 未显示，运行 `/reload-skills` 或重启 Claude Code。

## 使用

功能开发：

```text
/dev-pipeline --feature 开发用户登录功能，支持 JWT 和 RBAC。
```

Bug 调查与修复：

```text
/dev-pipeline --debug 设备运行一段时间后偶发重启，日志显示 watchdog timeout。
```

## Debug 模式的人为决策点

1. 根因分析审核后，User 决定批准修复、反馈责任方或补充调查。
2. Developer 修复和构建后，Main Agent 先询问 User 是否执行验证。
3. Main Agent 输出处理总结后，必须等待 User 明确确认才能关闭问题。

编译和烧录必须基于项目真实配置。不得猜测设备、命令或烧录参数；可能影响现场设备或生产固件的操作必须先取得确认。

## 包含的 Agent

- Investigator：问题调查
- Designer：架构设计与根因分析
- Developer：功能实现、Bug 修复、构建和适用的烧录
- Tester：测试与回归验证
- Reviewer：独立代码审查

## 版本与说明

- 版本：**V1.0.0**
- Agent 默认使用 `model: inherit`，继承当前 Claude Code 会话模型。
- 本工作流通过 Skill 和 Agent 提示词编排，不等同于不可绕过的 CI/CD 强制门禁。
- 开始前检查 `git status` 并保留已有用户修改。
- 未实际执行的测试、构建或烧录不得报告为成功。
- 不会自动执行 Git Merge、Push、部署或发布。
