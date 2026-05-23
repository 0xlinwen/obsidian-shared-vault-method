// 文件职责：把内置 Obsidian Git 同步配置写入目标 vault 的插件配置文件。
// 所属模块：同步客户端配置脚本。

import fs from 'node:fs';
import path from 'node:path';

const OBSIDIAN_GIT_PLUGIN_ID = 'obsidian-git';

/**
 * 功能说明：读取 JSON 文件，不存在时返回默认值。
 * 参数含义：filePath 为 JSON 文件路径，fallbackValue 为文件不存在时使用的默认值。
 * 返回值类型及含义：任意 JSON 值，表示解析后的配置内容。
 */
function readJsonFile(filePath, fallbackValue) {
  if (!fs.existsSync(filePath)) {
    return fallbackValue;
  }

  const fileContent = fs.readFileSync(filePath, 'utf8').trim();
  if (fileContent.length === 0) {
    return fallbackValue;
  }

  try {
    return JSON.parse(fileContent);
  } catch (parseError) {
    throw new Error(`无法解析 JSON 文件：${filePath}，原因：${parseError.message}`);
  }
}

/**
 * 功能说明：将 JSON 数据写入目标文件，并确保父目录存在。
 * 参数含义：filePath 为目标文件路径，jsonValue 为待写入的 JSON 数据。
 * 返回值类型及含义：无；成功时文件被格式化写入。
 */
function writeJsonFile(filePath, jsonValue) {
  fs.mkdirSync(path.dirname(filePath), { recursive: true });
  fs.writeFileSync(filePath, `${JSON.stringify(jsonValue, null, 2)}\n`, 'utf8');
}

/**
 * 功能说明：校验命令行参数数量并返回路径参数。
 * 参数含义：argv 为 Node 进程参数数组。
 * 返回值类型及含义：对象，包含社区插件列表、插件配置、内置配置三个路径。
 */
function parseCommandArguments(argv) {
  const [, , communityPluginsPath, pluginSettingsPath, requiredSettingsPath] = argv;

  if (!communityPluginsPath || !pluginSettingsPath || !requiredSettingsPath) {
    throw new Error('用法：node scripts/apply_obsidian_git_settings.mjs <community-plugins.json> <data.json> <settings.json>');
  }

  return {
    communityPluginsPath,
    pluginSettingsPath,
    requiredSettingsPath,
  };
}

/**
 * 功能说明：确保社区插件启用列表中包含 Obsidian Git。
 * 参数含义：communityPlugins 为 Obsidian 社区插件启用数组。
 * 返回值类型及含义：字符串数组，表示修正后的插件启用列表。
 */
function buildEnabledCommunityPlugins(communityPlugins) {
  if (!Array.isArray(communityPlugins)) {
    throw new Error('community-plugins.json 必须是 JSON 数组。');
  }

  if (communityPlugins.includes(OBSIDIAN_GIT_PLUGIN_ID)) {
    return communityPlugins;
  }

  return [...communityPlugins, OBSIDIAN_GIT_PLUGIN_ID];
}

/**
 * 功能说明：合并现有 Obsidian Git 配置和内置同步配置。
 * 参数含义：currentSettings 为现有插件配置，requiredSettings 为必须写入的同步配置。
 * 返回值类型及含义：对象，表示合并后的插件配置。
 */
function buildMergedPluginSettings(currentSettings, requiredSettings) {
  if (currentSettings === null || Array.isArray(currentSettings) || typeof currentSettings !== 'object') {
    throw new Error('Obsidian Git data.json 必须是 JSON 对象。');
  }

  if (requiredSettings === null || Array.isArray(requiredSettings) || typeof requiredSettings !== 'object') {
    throw new Error('内置同步配置必须是 JSON 对象。');
  }

  return {
    ...currentSettings,
    ...requiredSettings,
  };
}

/**
 * 功能说明：执行 Obsidian Git 同步配置写入流程。
 * 参数含义：无，直接读取命令行参数。
 * 返回值类型及含义：无；成功时输出配置完成信息。
 */
function runMain() {
  const {
    communityPluginsPath,
    pluginSettingsPath,
    requiredSettingsPath,
  } = parseCommandArguments(process.argv);

  const communityPlugins = readJsonFile(communityPluginsPath, []);
  const currentPluginSettings = readJsonFile(pluginSettingsPath, {});
  const requiredPluginSettings = readJsonFile(requiredSettingsPath, {});

  const enabledCommunityPlugins = buildEnabledCommunityPlugins(communityPlugins);
  const mergedPluginSettings = buildMergedPluginSettings(currentPluginSettings, requiredPluginSettings);

  writeJsonFile(communityPluginsPath, enabledCommunityPlugins);
  writeJsonFile(pluginSettingsPath, mergedPluginSettings);

  console.log('已写入 Obsidian Git 插件启用状态和同步配置。');
}

try {
  runMain();
} catch (error) {
  console.error(`错误：${error.message}`);
  process.exit(1);
}
