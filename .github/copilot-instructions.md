# Copilot / AI 使用说明

> 文件职责：为 GitHub Copilot 和其他读取 `.github` 配置的 AI 工具提供仓库级上下文。

这个仓库是一个“Obsidian 共享库创建方法”仓库，不是用户的 Obsidian 笔记库。

AI 修改本仓库时必须遵守：

- 只编辑本仓库内的文档、模板和脚本。
- 不要读取、复制或整理用户本地已有 Obsidian Vault。
- 不要把 `.obsidian/`、附件、私人笔记、工作区状态或插件数据加入 Git。
- 示例内容只能使用空白模板或明显虚构的占位说明。
- 涉及脚本修改时，保留“只创建空库，不复制本地文件”的安全设计。

推荐验证命令：

```bash
bash -n scripts/create_shared_vault.sh
git status --short
git ls-files
```
