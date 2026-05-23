# 共享库模板说明

> 文件职责：说明脚本创建的 Obsidian 共享库目录结构及各目录职责。

脚本会生成如下结构：

```text
shared-obsidian-vault/
├── 00-start.md
├── 10-notes/
│   └── README.md
├── 20-assets/
│   └── README.md
├── 99-private/
│   └── README.md
└── .gitignore
```

## 目录职责

- `00-start.md`：共享库入口页，放导航和公开说明。
- `10-notes/`：放确认可以公开的笔记。
- `20-assets/`：放确认可以公开的图片、PDF 或其他附件。
- `99-private/`：放本地临时草稿和私密内容，默认被 `.gitignore` 排除。

## 使用建议

优先在 `10-notes/` 内按主题继续拆分目录。不要把私人资料、账号、工作区状态或插件数据放入可提交目录。
