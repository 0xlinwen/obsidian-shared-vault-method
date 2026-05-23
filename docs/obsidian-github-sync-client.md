# Obsidian GitHub 同步客户端配置方法

> 文件职责：记录把一台设备配置成指定私有 Obsidian GitHub 仓库同步客户端的完整方法。

## 目标

把当前设备配置为 `https://github.com/xxx/obsidian-vault` 的 Obsidian Git 同步客户端。

本方法不会创建新的 GitHub 仓库，不会覆盖远端仓库，也不会删除本地已有目录。

使用前请把所有 `xxx` 替换成自己的 GitHub 用户名或组织名。

## 内置配置

仓库地址和默认本地路径集中在 `config/obsidian_sync_client.env`：

```bash
# 使用前请把 xxx 替换为自己的 GitHub 用户名或组织名。
GITHUB_REPOSITORY_SLUG="xxx/obsidian-vault"
GITHUB_REPOSITORY_URL="https://github.com/xxx/obsidian-vault.git"
DEFAULT_VAULT_PATH="${HOME}/Documents/obsidian-vault"
OBSIDIAN_PLUGIN_ID="obsidian-git"
```

Obsidian Git 同步参数集中在 `config/obsidian_git_settings.json`：

```json
{
  "autoSaveInterval": 5,
  "autoPullInterval": 5,
  "autoPullOnBoot": true,
  "autoCommitOnlyStaged": false,
  "pullBeforePush": true,
  "autoBackupAfterFileChange": true,
  "disablePush": false
}
```

## 一键配置

在本仓库根目录执行：

```bash
bash scripts/configure_obsidian_sync_client.sh
```

如果还没有替换 `xxx`，脚本会停止并提示先修改 `config/obsidian_sync_client.env`。

默认会把私有 vault clone 到：

```bash
~/Documents/obsidian-vault
```

也可以指定其他本地目录：

```bash
bash scripts/configure_obsidian_sync_client.sh ~/Documents/obsidian-vault
```

如果只想配置和检查，不打开 Obsidian：

```bash
bash scripts/configure_obsidian_sync_client.sh --skip-open
```

## 执行流程

脚本会依次完成：

1. 确认已安装 Git。
2. 确认已安装 GitHub CLI。
3. 检查 `config/obsidian_sync_client.env` 是否已经替换 `xxx` 占位符。
4. 使用替换后的仓库标识检查私有仓库访问权限，例如 `gh repo view xxx/obsidian-vault`。
5. 如果目标目录不存在，则 clone 私有仓库。
6. 如果目标目录已存在，则检查是否为目标仓库，不会删除或覆盖。
7. 确认 `.obsidian/plugins/obsidian-git/` 插件目录存在。
8. 确认并启用 `.obsidian/community-plugins.json` 中的 `obsidian-git`。
9. 写入 `.obsidian/plugins/obsidian-git/data.json` 中的同步配置。
10. 输出 `git status`、`git remote -v`、`git branch -vv`。
11. 使用 Obsidian 打开本地 vault。

## 权限不足时

如果 GitHub 权限不足，先执行：

```bash
gh auth login
```

登录账号需要能访问私有仓库：

```text
xxx/obsidian-vault
```

## 已有目录保护

如果目标目录已存在且不是 Git 仓库，脚本会直接停止，避免覆盖已有笔记。

如果目标目录已存在但为空，脚本会直接 clone 到这个空目录。

如果目标目录是 Git 仓库但 `origin` 不是：

```text
https://github.com/xxx/obsidian-vault.git
```

脚本也会停止，避免把错误目录当成目标 vault。

## 插件说明

本方法假设私有 vault 仓库中已经包含 Obsidian Git 插件目录：

```text
.obsidian/plugins/obsidian-git/
```

如果插件目录不存在，请先在 Obsidian 内安装社区插件 `Obsidian Git`，或把插件目录加入私有 vault 仓库后再运行脚本。
