# AI 代理配置指南

> 文件职责：说明如何把本仓库交给 AI 代理使用，并确保 AI 不会误处理本地私人 Obsidian 文件。

## 一句话说明

把本仓库交给 AI 时，可以直接说明：只允许修改这个方法仓库，不允许读取或复制我的本地 Obsidian Vault。

## 推荐提示词

```text
你正在维护一个 Obsidian 共享库创建方法仓库。
请只修改当前仓库中的文档、模板和脚本。
不要读取、扫描、复制、整理或提交我本地已有的 Obsidian Vault。
这个仓库的目标是帮助用户从零创建一个空白共享库，并手动放入确认可以公开的内容。
修改脚本时必须保留安全边界：只创建空目录和模板文件，不导入任何现有笔记。
```

## 同步客户端配置提示词

如果要让 AI 在新设备上配置指定私有 vault，同步客户端提示词可以使用：

```text
请把这台设备配置成 Obsidian GitHub 同步客户端。
目标私有仓库是：https://github.com/xxx/obsidian-vault
请先把 xxx 替换为用户自己的 GitHub 用户名或组织名。
请使用当前方法仓库中的 scripts/configure_obsidian_sync_client.sh。
不要创建新的 GitHub 仓库，不要覆盖远端仓库。
如果本地目标目录已经存在，请先检查是否为目标 Git 仓库，不要删除或覆盖。
如果 GitHub 权限不足，请引导我执行 gh auth login。
配置完成后，请输出 git status、git remote -v 和 git branch -vv。
```

## 适配的 AI 工具

- Codex：读取 `AGENTS.md` 后可以获得安全边界和同步客户端配置规则。
- GitHub Copilot：读取 `.github/copilot-instructions.md` 后可以获得仓库上下文。
- Cursor / Claude Code：可以把本文件或 `AGENTS.md` 作为项目规则。
- ChatGPT：可以直接复制“推荐提示词”作为任务前置要求。

## 推荐交付方式

公开分享时建议只给 AI 或协作者仓库链接，而不是本地 Obsidian 库路径。

协作者可以运行：

```bash
git clone <仓库地址>
cd obsidian-shared-vault-method
bash scripts/create_shared_vault.sh ~/Documents/shared-obsidian-vault --init-git
```

## 隐私检查

分享前执行：

```bash
git ls-files
```

确认输出只包含方法仓库文件，不包含真实笔记、附件、`.obsidian/` 或本地库内容。
