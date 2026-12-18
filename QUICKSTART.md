# 快速开始

## ✅ 一键安装提示词

**直接复制下面这段话发给 Claude Code：**

---

> 请帮我安装 Claude Code 状态栏插件。按以下步骤操作：
> 
> 1. 在 `~/.claude/statusline/` 目录创建三个脚本文件
> 2. 配置 `~/.claude/settings.json` 添加 statusLine
> 3. 使用 Python 版本（推荐）
> 
> 安装后，底部状态栏会显示：模型、目录、用量、TPM、输入输出等信息，带彩色显示。

---

## 🚀 3 分钟快速安装

### 1. 创建目录

```bash
mkdir -p ~/.claude/statusline
```

### 2. 下载脚本

将 `statusline.py`、`statusline.ps1`、`statusline.sh` 复制到 `~/.claude/statusline/` 目录。

### 3. 配置 Claude Code

编辑 `~/.claude/settings.json`：

```json
{
  "statusLine": {
    "type": "command",
    "command": "python ~/.claude/statusline/statusline.py"
  }
}
```

### 4. 重启 Claude Code

```bash
exit
claude
```

## 📊 状态栏显示

```
Opus 5.5 | ~/.claude | 用量 2.3% | tpm 899 | 平均 3.0s | 输入 2.1K | 输出 2.6K | 缓存 519
```

每个数据都有独特的颜色，清晰易读！

## 🎨 颜色说明

- 🟣 **模型** - 亮品红色
- 🔵 **目录** - 亮蓝色
- 🟡 **用量** - 亮黄色
- 🔷 **TPM** - 亮青色
- 🟢 **平均响应** - 绿色
- 💠 **输入** - 青色
- 🟪 **输出** - 品红色
- 🟨 **缓存** - 黄色

## 🔧 切换版本

**Python（推荐）：**
```json
"command": "python ~/.claude/statusline/statusline.py"
```

**PowerShell（Windows）：**
```json
"command": "powershell -NoProfile -ExecutionPolicy Bypass -File %USERPROFILE%/.claude/statusline/statusline.ps1"
```

**Shell（Linux/macOS）：**
```json
"command": "bash ~/.claude/statusline/statusline.sh"
```

## 🐛 快速故障排除

### 状态栏不显示？

1. **测试脚本**：
   ```bash
   python ~/.claude/statusline/statusline.py
   ```

2. **检查配置**：
   ```bash
   cat ~/.claude/settings.json | grep statusLine
   ```

3. **重启 Claude Code**：
   ```bash
   exit
   claude
   ```

### Python 命令不存在？

**Linux/macOS：** 使用 `python3` 而不是 `python`
```json
"command": "python3 ~/.claude/statusline/statusline.py"
```

**Windows：** 安装 Python from https://www.python.org/downloads/

## 📁 安装位置

```
~/.claude/
└── statusline/
    ├── statusline.py          # Python（推荐）
    ├── statusline.ps1         # PowerShell
    └── statusline.sh          # Shell
```

## 📚 更多信息

- 完整文档：[README.md](README.md)
- 详细安装：[INSTALL.md](INSTALL.md)
- 配置示例：[settings.json.example](settings.json.example)

---

**立即重启 Claude Code 查看效果！** 🎉
