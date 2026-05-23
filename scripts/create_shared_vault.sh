#!/usr/bin/env bash
# 文件职责：初始化一个空白 Obsidian 共享库，避免复制或提交本地私人笔记。
# 所属模块：共享库创建脚本。

set -euo pipefail

readonly DEFAULT_VAULT_PATH="${HOME}/Documents/shared-obsidian-vault"
readonly PRIVATE_DIRECTORY_NAME="99-private"
readonly NOTES_DIRECTORY_NAME="10-notes"
readonly ASSETS_DIRECTORY_NAME="20-assets"
readonly START_FILE_NAME="00-start.md"

# 功能说明：输出脚本使用说明。
# 参数含义：无。
# 返回值类型及含义：无输出状态要求，仅向标准输出写入帮助文本。
printUsage() {
  printf '%s\n' "用法：bash scripts/create_shared_vault.sh [目标目录] [--init-git]"
  printf '%s\n' ""
  printf '%s\n' "示例：bash scripts/create_shared_vault.sh ~/Documents/shared-obsidian-vault --init-git"
}

# 功能说明：将相对路径转换为当前工作目录下的绝对路径。
# 参数含义：$1 为用户传入的目标路径。
# 返回值类型及含义：字符串，表示规范化后的目标路径。
resolveAbsolutePath() {
  local raw_target_path="$1"

  if [[ "$raw_target_path" == /* ]]; then
    printf '%s\n' "$raw_target_path"
  else
    printf '%s/%s\n' "$(pwd)" "$raw_target_path"
  fi
}

# 功能说明：解析命令行参数，得到目标目录和是否初始化 Git 仓库。
# 参数含义：$@ 为脚本接收到的所有命令行参数。
# 返回值类型及含义：通过全局变量 TARGET_VAULT_PATH 和 SHOULD_INITIALIZE_GIT 保存解析结果。
parseCommandArguments() {
  TARGET_VAULT_PATH=""
  SHOULD_INITIALIZE_GIT="false"

  for command_argument in "$@"; do
    case "$command_argument" in
      --init-git)
        SHOULD_INITIALIZE_GIT="true"
        ;;
      -h|--help)
        printUsage
        exit 0
        ;;
      --*)
        printf '错误：未知参数 %s\n' "$command_argument" >&2
        printUsage
        exit 1
        ;;
      *)
        if [[ -n "$TARGET_VAULT_PATH" ]]; then
          printf '错误：只能传入一个目标目录。\n' >&2
          printUsage
          exit 1
        fi
        TARGET_VAULT_PATH="$command_argument"
        ;;
    esac
  done

  if [[ -z "$TARGET_VAULT_PATH" ]]; then
    TARGET_VAULT_PATH="$DEFAULT_VAULT_PATH"
  fi

  TARGET_VAULT_PATH="$(resolveAbsolutePath "$TARGET_VAULT_PATH")"
}

# 功能说明：校验目标目录为空或不存在，避免覆盖已有内容。
# 参数含义：$1 为目标 Obsidian 库目录。
# 返回值类型及含义：无；校验失败时退出脚本。
ensureTargetDirectoryIsSafe() {
  local target_vault_path="$1"

  if [[ -d "$target_vault_path" ]] && [[ -n "$(find "$target_vault_path" -mindepth 1 -maxdepth 1 -print -quit)" ]]; then
    printf '错误：目标目录已存在且不为空，为避免覆盖文件已停止：%s\n' "$target_vault_path" >&2
    exit 1
  fi
}

# 功能说明：写入共享库根目录的 Git 忽略规则。
# 参数含义：$1 为目标 Obsidian 库目录。
# 返回值类型及含义：无；生成 .gitignore 文件。
writeVaultGitignore() {
  local target_vault_path="$1"

  cat > "${target_vault_path}/.gitignore" <<'GITIGNORE'
# 文件职责：定义共享 Obsidian 库中不应提交的本地文件和私密内容。

# macOS 本地文件
.DS_Store

# Obsidian 本机状态
.obsidian/workspace.json
.obsidian/workspace-mobile.json
.obsidian/cache/
.obsidian/plugins/*/data.json
.trash/

# 私密内容
99-private/
private/
*.icloud

# 临时导出
exports/
*.zip
GITIGNORE
}

# 功能说明：写入共享库入口笔记。
# 参数含义：$1 为目标 Obsidian 库目录。
# 返回值类型及含义：无；生成入口 Markdown 文件。
writeStartNote() {
  local target_vault_path="$1"

  cat > "${target_vault_path}/${START_FILE_NAME}" <<'MARKDOWN'
# 共享 Obsidian 库

> 文件职责：作为共享 Obsidian 库入口，记录公开内容导航和协作边界。

## 内容导航

- `10-notes/`：公开笔记。
- `20-assets/`：公开附件。
- `99-private/`：本地私密草稿，默认不会提交。

## 协作边界

只把确认可以公开的内容放入可提交目录。账号、客户资料、内部链接、未发布草稿和私人附件不要提交。
MARKDOWN
}

# 功能说明：写入子目录说明文件。
# 参数含义：$1 为目标 Obsidian 库目录。
# 返回值类型及含义：无；生成各目录 README 文件。
writeDirectoryGuides() {
  local target_vault_path="$1"

  cat > "${target_vault_path}/${NOTES_DIRECTORY_NAME}/README.md" <<'MARKDOWN'
# 公开笔记

> 文件职责：存放确认可以共享的 Obsidian Markdown 笔记。

请按主题继续拆分目录，并在提交前检查内容是否包含隐私信息。
MARKDOWN

  cat > "${target_vault_path}/${ASSETS_DIRECTORY_NAME}/README.md" <<'MARKDOWN'
# 公开附件

> 文件职责：存放确认可以共享的图片、PDF 或其他附件。

提交附件前请确认版权、隐私和体积是否适合公开。
MARKDOWN

  cat > "${target_vault_path}/${PRIVATE_DIRECTORY_NAME}/README.md" <<'MARKDOWN'
# 本地私密区

> 文件职责：存放不应提交的本地草稿、私人链接和临时资料。

该目录已被根目录 `.gitignore` 排除，不会进入 Git 提交。
MARKDOWN
}

# 功能说明：创建共享库目录和基础文件。
# 参数含义：$1 为目标 Obsidian 库目录。
# 返回值类型及含义：无；在目标目录生成空白库结构。
createSharedVaultStructure() {
  local target_vault_path="$1"

  mkdir -p "$target_vault_path"
  mkdir -p "${target_vault_path}/${NOTES_DIRECTORY_NAME}"
  mkdir -p "${target_vault_path}/${ASSETS_DIRECTORY_NAME}"
  mkdir -p "${target_vault_path}/${PRIVATE_DIRECTORY_NAME}"

  writeVaultGitignore "$target_vault_path"
  writeStartNote "$target_vault_path"
  writeDirectoryGuides "$target_vault_path"
}

# 功能说明：按需初始化 Git 仓库并创建首个提交。
# 参数含义：$1 为目标 Obsidian 库目录。
# 返回值类型及含义：无；当用户传入 --init-git 时初始化仓库。
initializeGitRepository() {
  local target_vault_path="$1"

  if ! command -v git >/dev/null 2>&1; then
    printf '错误：当前系统未找到 git，无法初始化仓库。\n' >&2
    exit 1
  fi

  git -C "$target_vault_path" init
  git -C "$target_vault_path" add .gitignore "$START_FILE_NAME" "$NOTES_DIRECTORY_NAME" "$ASSETS_DIRECTORY_NAME"
  git -C "$target_vault_path" commit -m "Initialize shared Obsidian vault"
}

# 功能说明：执行共享库创建主流程。
# 参数含义：$@ 为脚本接收到的所有命令行参数。
# 返回值类型及含义：无；成功时输出创建结果。
runMain() {
  parseCommandArguments "$@"
  ensureTargetDirectoryIsSafe "$TARGET_VAULT_PATH"
  createSharedVaultStructure "$TARGET_VAULT_PATH"

  if [[ "$SHOULD_INITIALIZE_GIT" == "true" ]]; then
    initializeGitRepository "$TARGET_VAULT_PATH"
  fi

  printf '已创建空白 Obsidian 共享库：%s\n' "$TARGET_VAULT_PATH"
  printf '注意：脚本没有读取或复制任何本地 Obsidian 文件。\n'
}

runMain "$@"
