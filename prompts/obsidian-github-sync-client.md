# Obsidian GitHub 同步客户端配置提示词

> 文件职责：提供一段可复制给 AI 的提示词，用于把设备配置成 Obsidian GitHub 同步客户端。

请帮我把这台设备配置成 Obsidian GitHub 同步客户端。

目标：

1. 安装或确认已安装 Git。
2. 确认可以访问这个 GitHub 私有仓库：
   `https://github.com/xxx/obsidian-vault`
3. 将仓库 clone 到本机合适的位置，例如：
   `~/Documents/obsidian-vault`
4. 用 Obsidian 打开这个文件夹作为 vault。
5. 确认仓库里的 Obsidian Git 插件已存在并启用：
   `.obsidian/plugins/obsidian-git/`
   `.obsidian/community-plugins.json`
   `.obsidian/plugins/obsidian-git/data.json`
6. 确认 Obsidian Git 配置包含：
   `autoSaveInterval = 5`
   `autoPullInterval = 5`
   `autoPullOnBoot = true`
   `autoCommitOnlyStaged = false`
   `pullBeforePush = true`
   `autoBackupAfterFileChange = true`
   `disablePush = false`
7. 不要创建新的 GitHub 仓库，不要覆盖远端仓库。
8. 如果本地目标目录已经存在，请先检查是否已有笔记，不要直接删除或覆盖。
9. 配置完成后，执行 `git status` 和 `git remote -v`，确认本地分支跟踪：
   `https://github.com/xxx/obsidian-vault.git`

如果 GitHub 权限不足，请引导我登录 GitHub CLI：

```bash
gh auth login
```
