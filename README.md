# ObNotion

Notion 风格的 Obsidian 增强套件，把「属性助手」和「斜杠菜单」合并为一个插件。

> 仓库地址：<https://github.com/hshibao01/obnotion>

- **属性助手（Property Studio）**：让笔记顶部的 YAML 属性像 Notion 字段一样编辑。支持文本、数字、选择、多选、状态、日期、人员、文件与媒体、复选框、URL、邮箱、电话、关联、公式、查询引用、按钮、创建时间、最后编辑时间、唯一 ID。
- **斜杠菜单（Slash Menu）**：编辑器里输入 `/` 调出分组菜单，一键转换标题、列表、待办、折叠列表、引用、提示框、代码块、公式、表格、分割线、目录，或插入链接、图片、文件、日期时间；可从模板目录加载模板，并按页面类型属性全量同步 frontmatter 属性。
- 设置页按「通用 / 属性助手 / 斜杠菜单」三个标签页区分。

## 环境要求

- Obsidian
- 已安装 Components 插件体系（插件运行依赖 `obsidian`、`@obsidian-components/ai-api`、`@codemirror/*`）

## 安装

1. 在本 vault 的 `.agents/plugins/` 目录下新建 `obnotion/` 文件夹。
2. 把本仓库的 `plugin.json` 和 `xdb-ai/` 文件夹放进去（`data.json` 由插件自动生成，不需要下载）：

```
.agents/plugins/obnotion/
├── plugin.json
└── xdb-ai/
    ├── main.js
    └── styles.css
```

3. 重启 Obsidian（或在插件面板里重新加载 obnotion）。

也可以用 git 直接拉（其他 vault / 另一台电脑）：

```bash
cd <vault>/.agents/plugins
git clone https://github.com/hshibao01/obnotion.git
# 以后更新：cd obnotion && git pull
```

> 这种方式会覆盖 `data.json` 吗？不会——`data.json` 已被 `.gitignore` 忽略，`git pull` 不会动它。

## 版本文件说明

| 文件 | 作用 |
| --- | --- |
| `plugin.json` | 插件元信息，`version` 是唯一版本号来源 |
| `xdb-ai/main.js` | 插件代码（属性助手 + 斜杠菜单 + 合并入口） |
| `xdb-ai/styles.css` | 插件样式 |
| `data.json` | 本机设置（已忽略，不入库） |

## 开发与维护

### 日常修改

1. 直接改 `xdb-ai/main.js` / `xdb-ai/styles.css`。
2. 先做语法检查：`node --check xdb-ai/main.js`
3. 在 Obsidian 里重载插件，验证功能。
4. 提交：

```bash
git add -A
git commit -m "feat: 简短说明改了什么"
git push
```

提交信息建议沿用 [Conventional Commits](https://www.conventionalcommits.org/)：`feat:` 新功能、`fix:` 修复、`style:` 样式、`docs:` 文档、`chore:` 杂项、`refactor:` 重构。

### 发版（打 tag + GitHub Release）

版本号只改 `plugin.json` 的 `version`，用脚本一步搞定：

```bash
# 修复版：1.0.0 → 1.0.1
./scripts/release.sh patch

# 小功能：1.0.0 → 1.1.0
./scripts/release.sh minor

# 大版本：1.0.0 → 2.0.0
./scripts/release.sh major

# 或者直接指定版本号
./scripts/release.sh 1.2.0
```

脚本会：检查工作区是否干净 → 更新 `plugin.json` 版本 → 重新生成 `CHANGELOG.md` 对应小节（若存在 `scripts/` / 手动维护则跳过）→ 提交、打 `vX.Y.Z` 标签 → 推送 → 用 `gh` 创建 GitHub Release，并上传 `dist/obnotion-vX.Y.Z.zip`（含 `plugin.json`、`xdb-ai/main.js`、`xdb-ai/styles.css`）。

> 需要本机已登录 `gh`（`gh auth login`），且已安装 `zip`（macOS 自带）。

### 更新到其他 vault / 电脑

打开 [Releases](../../releases) 下载最新 `obnotion-vX.Y.Z.zip`，解压后覆盖 `.agents/plugins/obnotion/` 里的 `plugin.json` 和 `xdb-ai/`，重启 Obsidian。`data.json` 保留不动，设置不会丢。

## License

MIT（见 [LICENSE](LICENSE)）
