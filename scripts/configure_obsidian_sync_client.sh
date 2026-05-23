#!/usr/bin/env bash
# 文件职责：把当前设备配置为指定 GitHub 私有 Obsidian vault 的同步客户端。
# 所属模块：同步客户端配置脚本。

set -euo pipefail

readonly SCRIPT_DIRECTORY="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly REPOSITORY_DIRECTORY="$(cd "${SCRIPT_DIRECTORY}/.." && pwd)"
readonly SYNC_CLIENT_CONFIG_PATH="${REPOSITORY_DIRECTORY}/config/obsidian_sync_client.env"
readonly OBSIDIAN_GIT_SETTINGS_PATH="${REPOSITORY_DIRECTORY}/config/obsidian_git_settings.json"
readonly APPLY_SETTINGS_SCRIPT_PATH="${SCRIPT_DIRECTORY}/apply_obsidian_git_settings.mjs"

source "$SYNC_CLIENT_CONFIG_PATH"

# 功能说明：输出脚本使用说明。
# 参数含义：无。
# 返回值类型及含义：无输出状态要求，仅向标准输出写入帮助文本。
printUsage() {
  printf '%s\n' "用法：bash scripts/configure_obsidian_sync_client.sh [目标目录] [--skip-open]"
  printf '%s\n' ""
  printf '%s\n' "默认目标目录：${DEFAULT_VAULT_PATH}"
  printf '%s\n' "目标 GitHub 仓库：${GITHUB_REPOSITORY_URL}"
}

# 功能说明：将用户传入路径转换为绝对路径。
# 参数含义：$1 为用户传入的目标路径。
# 返回值类型及含义：字符串，表示转换后的绝对路径。
resolveAbsolutePath() {
  local raw_target_path="$1"

  if [[ "$raw_target_path" == /* ]]; then
    printf '%s\n' "$raw_target_path"
  else
    printf '%s/%s\n' "$(pwd)" "$raw_target_path"
  fi
}

# 功能说明：解析命令行参数。
# 参数含义：$@ 为脚本接收到的所有命令行参数。
# 返回值类型及含义：通过全局变量 TARGET_VAULT_PATH 和 SHOULD_OPEN_OBSIDIAN 保存解析结果。
parseCommandArguments() {
  TARGET_VAULT_PATH=""
  SHOULD_OPEN_OBSIDIAN="true"

  for command_argument in "$@"; do
    case "$command_argument" in
      --skip-open)
        SHOULD_OPEN_OBSIDIAN="false"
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

# 功能说明：确认命令行依赖已安装。
# 参数含义：无。
# 返回值类型及含义：无；缺少依赖时退出脚本。
ensureCommandDependencies() {
  if ! command -v git >/dev/null 2>&1; then
    printf '错误：当前设备未安装 Git，请先安装 Git。\n' >&2
    exit 1
  fi

  if ! command -v gh >/dev/null 2>&1; then
    printf '错误：当前设备未安装 GitHub CLI，请先安装 gh。\n' >&2
    exit 1
  fi

  if ! command -v node >/dev/null 2>&1; then
    printf '错误：当前设备未安装 Node.js，无法安全写入 JSON 配置。\n' >&2
    exit 1
  fi
}

# 功能说明：确认同步客户端仓库配置已经从占位符改成真实仓库地址。
# 参数含义：无。
# 返回值类型及含义：无；仍使用 xxx 占位符时退出脚本。
ensureSyncClientConfigIsCustomized() {
  if [[ "$GITHUB_REPOSITORY_SLUG" == xxx/* ]] || [[ "$GITHUB_REPOSITORY_URL" == *"github.com/xxx/"* ]]; then
    printf '错误：当前仍使用占位仓库配置：%s\n' "$GITHUB_REPOSITORY_URL" >&2
    printf '请先编辑 config/obsidian_sync_client.env，把 xxx 替换为自己的 GitHub 用户名或组织名。\n' >&2
    exit 1
  fi
}

# 功能说明：确认 GitHub CLI 已登录并能访问目标私有仓库。
# 参数含义：无。
# 返回值类型及含义：无；权限不足时退出脚本并提示登录方式。
ensureGithubRepositoryAccess() {
  if ! gh auth status >/dev/null 2>&1; then
    printf '错误：GitHub CLI 未登录，请执行：gh auth login\n' >&2
    exit 1
  fi

  if ! gh repo view "$GITHUB_REPOSITORY_SLUG" >/dev/null 2>&1; then
    printf '错误：当前 GitHub 账号无法访问私有仓库：%s\n' "$GITHUB_REPOSITORY_SLUG" >&2
    printf '请确认账号权限，或执行：gh auth login\n' >&2
    exit 1
  fi
}

# 功能说明：读取本地 Git 仓库的 origin 地址。
# 参数含义：$1 为本地 vault 路径。
# 返回值类型及含义：字符串，表示 origin 远程地址；不存在时为空字符串。
getOriginRemoteUrl() {
  local target_vault_path="$1"

  git -C "$target_vault_path" remote get-url origin 2>/dev/null || true
}

# 功能说明：判断远程地址是否匹配内置目标仓库地址。
# 参数含义：$1 为本地 Git 仓库的 origin 地址。
# 返回值类型及含义：状态码，0 表示匹配，1 表示不匹配。
isExpectedRemoteUrl() {
  local origin_remote_url="$1"

  [[ "$origin_remote_url" == "$GITHUB_REPOSITORY_URL" ]] || [[ "$origin_remote_url" == "${GITHUB_REPOSITORY_URL%.git}" ]]
}

# 功能说明：判断目录是否为空。
# 参数含义：$1 为待检查目录路径。
# 返回值类型及含义：状态码，0 表示目录为空，1 表示目录不为空。
isDirectoryEmpty() {
  local target_directory_path="$1"

  [[ -z "$(find "$target_directory_path" -mindepth 1 -maxdepth 1 -print -quit)" ]]
}

# 功能说明：检查已有目标目录是否安全可用。
# 参数含义：$1 为本地 vault 路径。
# 返回值类型及含义：无；目录不安全时退出脚本。
ensureExistingTargetDirectoryIsSafe() {
  local target_vault_path="$1"

  if [[ ! -d "$target_vault_path" ]]; then
    return
  fi

  if isDirectoryEmpty "$target_vault_path"; then
    return
  fi

  if [[ ! -d "${target_vault_path}/.git" ]]; then
    printf '错误：目标目录已存在但不是 Git 仓库，为避免覆盖已有文件已停止：%s\n' "$target_vault_path" >&2
    exit 1
  fi

  local origin_remote_url
  origin_remote_url="$(getOriginRemoteUrl "$target_vault_path")"

  if ! isExpectedRemoteUrl "$origin_remote_url"; then
    printf '错误：目标目录 origin 不是目标仓库，为避免误操作已停止。\n' >&2
    printf '当前 origin：%s\n' "$origin_remote_url" >&2
    printf '期望 origin：%s\n' "$GITHUB_REPOSITORY_URL" >&2
    exit 1
  fi
}

# 功能说明：clone 私有 Obsidian vault，或复用已经存在的目标仓库。
# 参数含义：$1 为本地 vault 路径。
# 返回值类型及含义：无；成功后目标目录为目标 Git 仓库。
cloneOrReuseVaultRepository() {
  local target_vault_path="$1"

  ensureExistingTargetDirectoryIsSafe "$target_vault_path"

  if [[ -d "$target_vault_path" ]] && ! isDirectoryEmpty "$target_vault_path"; then
    printf '目标目录已存在且 origin 正确，复用本地仓库：%s\n' "$target_vault_path"
    return
  fi

  mkdir -p "$(dirname "$target_vault_path")"
  gh repo clone "$GITHUB_REPOSITORY_SLUG" "$target_vault_path"
}

# 功能说明：确认 Obsidian Git 插件目录已存在。
# 参数含义：$1 为本地 vault 路径。
# 返回值类型及含义：无；插件目录缺失时退出脚本。
ensureObsidianGitPluginExists() {
  local target_vault_path="$1"
  local plugin_directory_path="${target_vault_path}/.obsidian/plugins/${OBSIDIAN_PLUGIN_ID}"

  if [[ ! -d "$plugin_directory_path" ]]; then
    printf '错误：未找到 Obsidian Git 插件目录：%s\n' "$plugin_directory_path" >&2
    printf '请先在 Obsidian 内安装社区插件 Obsidian Git，或把插件目录加入私有 vault 仓库后再运行。\n' >&2
    exit 1
  fi
}

# 功能说明：写入 Obsidian Git 插件启用状态和同步配置。
# 参数含义：$1 为本地 vault 路径。
# 返回值类型及含义：无；成功时更新 community-plugins.json 和 data.json。
configureObsidianGitPlugin() {
  local target_vault_path="$1"
  local community_plugins_path="${target_vault_path}/.obsidian/community-plugins.json"
  local plugin_settings_path="${target_vault_path}/.obsidian/plugins/${OBSIDIAN_PLUGIN_ID}/data.json"

  node "$APPLY_SETTINGS_SCRIPT_PATH" "$community_plugins_path" "$plugin_settings_path" "$OBSIDIAN_GIT_SETTINGS_PATH"
}

# 功能说明：输出 Git 仓库状态、远程地址和分支跟踪关系。
# 参数含义：$1 为本地 vault 路径。
# 返回值类型及含义：无；向标准输出打印检查结果。
printGitRepositorySummary() {
  local target_vault_path="$1"

  printf '%s\n' ""
  printf '%s\n' "===== git status ====="
  git -C "$target_vault_path" status

  printf '%s\n' ""
  printf '%s\n' "===== git remote -v ====="
  git -C "$target_vault_path" remote -v

  printf '%s\n' ""
  printf '%s\n' "===== git branch -vv ====="
  git -C "$target_vault_path" branch -vv
}

# 功能说明：通过 Obsidian URL Scheme 打开本地 vault。
# 参数含义：$1 为本地 vault 路径。
# 返回值类型及含义：无；非 macOS 或用户跳过时不打开。
openObsidianVault() {
  local target_vault_path="$1"

  if [[ "$SHOULD_OPEN_OBSIDIAN" != "true" ]]; then
    return
  fi

  if [[ "$(uname -s)" != "Darwin" ]]; then
    printf '当前系统不是 macOS，请手动用 Obsidian 打开：%s\n' "$target_vault_path"
    return
  fi

  local encoded_vault_path
  encoded_vault_path="$(node -e 'console.log(encodeURIComponent(process.argv[1]))' "$target_vault_path")"
  open "obsidian://open?path=${encoded_vault_path}"
}

# 功能说明：执行 Obsidian GitHub 同步客户端配置主流程。
# 参数含义：$@ 为脚本接收到的所有命令行参数。
# 返回值类型及含义：无；成功时完成本机同步客户端配置。
runMain() {
  parseCommandArguments "$@"
  ensureCommandDependencies
  ensureSyncClientConfigIsCustomized
  ensureGithubRepositoryAccess
  cloneOrReuseVaultRepository "$TARGET_VAULT_PATH"
  ensureObsidianGitPluginExists "$TARGET_VAULT_PATH"
  configureObsidianGitPlugin "$TARGET_VAULT_PATH"
  printGitRepositorySummary "$TARGET_VAULT_PATH"
  openObsidianVault "$TARGET_VAULT_PATH"

  printf '%s\n' ""
  printf '已完成 Obsidian GitHub 同步客户端配置：%s\n' "$TARGET_VAULT_PATH"
}

runMain "$@"
