# AI 代理协作说明

> 文件职责：为 Codex、Claude Code、Cursor、Copilot 等 AI 代理提供本仓库的安全执行边界和操作方法。

## 仓库目标

本仓库只用于分享“如何创建一个可公开共享的 Obsidian 空白库”。AI 代理必须保持这个边界，不得读取、复制、导入或提交用户本地已有 Obsidian 库中的文件。

本仓库还内置了一个指定私有仓库同步客户端配置方法，目标仓库是 `https://github.com/0xlinwen/obsidian-vault.git`。AI 代理可以维护相关方法、脚本和配置模板，但仍然不得复制真实笔记内容。

## 严格禁止

- 禁止扫描用户本地的 `Obsidian Vault`、`~/Documents`、`~/Desktop` 等私人目录来收集笔记。
- 禁止复制任何现有 `.md`、图片、PDF、录音、插件数据或 `.obsidian/` 内容到本仓库。
- 禁止把访问令牌、密码、客户信息或真实私人笔记写入示例文件。
- 禁止为了演示效果生成包含真实私人信息的示例笔记。

## 允许操作

- 修改本仓库中的说明文档、模板和安全初始化脚本。
- 修改 `config/obsidian_sync_client.env` 中已内置的目标私有仓库地址和默认路径。
- 修改 `config/obsidian_git_settings.json` 中的 Obsidian Git 同步配置。
- 维护 `scripts/configure_obsidian_sync_client.sh`，用于在新设备上 clone 私有 vault 并写入同步配置。
- 在临时目录创建空白测试库，验证脚本输出结构。
- 添加与共享方法相关的 AI 使用说明、提示词和配置文档。
- 优化 `.gitignore`，降低误提交私人文件的风险。

## 推荐验证

修改后至少执行：

```bash
bash -n scripts/create_shared_vault.sh
bash -n scripts/configure_obsidian_sync_client.sh
node --check scripts/apply_obsidian_git_settings.mjs
```

如需验证生成结构，只能使用临时目录：

```bash
bash scripts/create_shared_vault.sh /private/tmp/obsidian-shared-vault-test
```

检查 Git 跟踪内容：

```bash
git status --short
git ls-files
```

## 代码和文档规范

- 所有新增说明优先使用中文。
- 脚本注释必须使用中文。
- 新增文件必须职责单一，避免把模板、脚本和长篇指南混在同一个文件。
- 涉及隐私边界的说明要直接、明确、可执行。
