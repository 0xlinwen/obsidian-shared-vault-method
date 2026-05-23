# Copilot / AI 使用说明

> 文件职责：为 GitHub Copilot 和其他读取 `.github` 配置的 AI 工具提供仓库级上下文。

这个仓库是一个“Obsidian 共享库创建方法”仓库，不是用户的 Obsidian 笔记库。

仓库同时包含一个指定私有仓库同步客户端配置方法，目标是 `https://github.com/0xlinwen/obsidian-vault.git`。这个 URL 是内置配置，不包含访问令牌。

AI 修改本仓库时必须遵守：

- 只编辑本仓库内的文档、模板和脚本。
- 不要读取、复制或整理用户本地已有 Obsidian Vault。
- 不要把 `.obsidian/`、附件、私人笔记、工作区状态或插件数据加入 Git。
- 示例内容只能使用空白模板或明显虚构的占位说明。
- 涉及脚本修改时，保留“只创建空库，不复制本地文件”的安全设计。
- 涉及同步客户端脚本时，保留“clone 指定私有仓库，不创建新 GitHub 仓库，不覆盖远端仓库”的设计。

推荐验证命令：

```bash
bash -n scripts/create_shared_vault.sh
bash -n scripts/configure_obsidian_sync_client.sh
node --check scripts/apply_obsidian_git_settings.mjs
git status --short
git ls-files
```
