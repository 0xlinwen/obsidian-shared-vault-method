# Obsidian 共享库创建方法

> 文件职责：作为仓库入口，说明如何安全创建可共享的 Obsidian 库，并声明本仓库不包含任何本地笔记内容。

这个仓库只分享“创建 Obsidian 共享库的方法”。它不读取、不复制、不提交你本地的 `Obsidian Vault` 或其他私人文件。

同时，本仓库也内置了一套指定私有仓库的同步客户端配置方法，用于把新设备接入：

```text
https://github.com/xxx/obsidian-vault
```

使用前请把 `xxx` 替换成自己的 GitHub 用户名或组织名。

## 适用场景

- 想公开分享一套 Obsidian 共享库搭建方法。
- 想给团队或朋友提供一个空白库模板。
- 想避免把本机已有笔记、附件、插件数据误传到 GitHub。

## 快速使用

创建一个新的空共享库：

```bash
bash scripts/create_shared_vault.sh ~/Documents/shared-obsidian-vault --init-git
```

脚本只会在目标目录生成空白结构和安全 `.gitignore`，不会扫描或复制任何本地 Obsidian 文件。

## 推荐流程

1. 运行脚本创建一个全新的空库。
2. 用 Obsidian 打开这个新目录。
3. 只手动复制确认可以公开的笔记到新库。
4. 运行 `git status` 检查待提交文件。
5. 确认没有隐私内容后再推送到远程仓库。

完整步骤见 [docs/obsidian-shared-vault-guide.md](docs/obsidian-shared-vault-guide.md)。

## 配置私有 vault 同步客户端

把当前设备配置为 `xxx/obsidian-vault` 的 Obsidian GitHub 同步客户端：

```bash
bash scripts/configure_obsidian_sync_client.sh
```

脚本会使用内置配置：

- 私有仓库：`https://github.com/xxx/obsidian-vault.git`
- 默认路径：`~/Documents/obsidian-vault`
- 插件：`obsidian-git`
- 自动保存间隔：`5`
- 自动拉取间隔：`5`
- 启动自动拉取：`true`
- 仅提交 staged 文件：`false`
- push 前先 pull：`true`
- 文件变化后自动备份：`true`
- 禁用 push：`false`

完整步骤见 [docs/obsidian-github-sync-client.md](docs/obsidian-github-sync-client.md)。

注意：如果仍然保留 `xxx` 占位符，脚本会停止并提示先修改 `config/obsidian_sync_client.env`。

## 给 AI 使用

本仓库已经包含 AI 代理配置：

- `AGENTS.md`：给 Codex、Claude Code、Cursor 等 AI 代理的安全边界。
- `.github/copilot-instructions.md`：给 GitHub Copilot 的仓库上下文。
- `docs/ai-agent-setup.md`：可复制给 ChatGPT 或其他 AI 的提示词。

给 AI 的核心要求是：只维护这个方法仓库，不读取、不复制、不提交你的本地 Obsidian 笔记库。

## 仓库内容

- `docs/obsidian-shared-vault-guide.md`：完整共享库创建方法。
- `docs/ai-agent-setup.md`：AI 代理配置和推荐提示词。
- `docs/obsidian-github-sync-client.md`：指定私有 vault 的同步客户端配置方法。
- `config/obsidian_sync_client.env`：私有仓库地址和默认本地路径。
- `config/obsidian_git_settings.json`：Obsidian Git 同步配置。
- `scripts/create_shared_vault.sh`：安全初始化空白共享库的脚本。
- `scripts/configure_obsidian_sync_client.sh`：配置当前设备为私有 vault 同步客户端的脚本。
- `scripts/apply_obsidian_git_settings.mjs`：写入 Obsidian Git JSON 配置的工具脚本。
- `templates/README.md`：共享库结构模板说明。
- `AGENTS.md`：AI 代理协作说明。
- `.github/copilot-instructions.md`：Copilot 仓库说明。
- `.gitignore`：防止本方法仓库误收集本地生成文件。

## 隐私边界

这个仓库刻意不包含：

- 你的本地 Obsidian 笔记。
- 你的附件、图片、PDF、录音或导出文件。
- Obsidian 工作区状态、插件数据、缓存和本机配置。
- 任何账号令牌、密码或私密协作凭证。

注意：本仓库按你的要求内置了占位私有仓库地址 `https://github.com/xxx/obsidian-vault.git`，但不包含访问令牌。使用者需要先把 `xxx` 改成自己的 GitHub 用户名或组织名，并通过 GitHub CLI 登录获得仓库权限。
