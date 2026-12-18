# 安装指南

## 快速安装（3 步完成）

### 步骤 1：创建目录

**Windows (PowerShell):**
```powershell
mkdir $env:USERPROFILE\.claude\statusline
```

**Linux/macOS:**
```bash
mkdir -p ~/.claude/statusline
```

### 步骤 2：下载脚本

将三个脚本文件复制到 `~/.claude/statusline/` 目录：
- `statusline.py` - Python 版本（推荐）
- `statusline.ps1` - PowerShell 版本
- `statusline.sh` - Shell 版本

**添加执行权限（Linux/macOS）：**
```bash
chmod +x ~/.claude/statusline/statusline.sh
chmod +x ~/.claude/statusline/statusline.py
```

### 步骤 3：配置 Claude Code

编辑 `~/.claude/settings.json`，添加 `statusLine` 配置。

**完整配置示例：**

```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "your-token-here",
    "ANTHROPIC_BASE_URL": "https://api.anthropic.com"
  },
  "model": "opus",
  "tui": "fullscreen",
  "statusLine": {
    "type": "command",
    "command": "python ~/.claude/statusline/statusline.py"
  }
}
```

**其他版本的配置：**

**Windows (PowerShell):**
```json
{
  "statusLine": {
    "type": "command",
    "command": "powershell -NoProfile -ExecutionPolicy Bypass -File %USERPROFILE%/.claude/statusline/statusline.ps1"
  }
}
```

**Linux/macOS (Shell):**
```json
{
  "statusLine": {
    "type": "command",
    "command": "bash ~/.claude/statusline/statusline.sh"
  }
}
```

**Linux/macOS (Python):**
```json
{
  "statusLine": {
    "type": "command",
    "command": "python3 ~/.claude/statusline/statusline.py"
  }
}
```

---

## 详细安装步骤

### 1. 验证 Python 环境（Python 版本）

```bash
# 检查 Python 版本
python --version
# 或
python3 --version

# 需要 Python 3.6 或更高版本
```

### 2. 创建安装目录

**Windows:**
```powershell
# 使用 PowerShell
New-Item -ItemType Directory -Force -Path "$env:USERPROFILE\.claude\statusline"

# 或使用 CMD
mkdir %USERPROFILE%\.claude\statusline
```

**Linux/macOS:**
```bash
mkdir -p ~/.claude/statusline
```

### 3. 复制脚本文件

**方法 A：手动复制**

将脚本文件复制到 `~/.claude/statusline/` 目录。

**方法 B：使用命令行**

**Windows:**
```powershell
Copy-Item statusline.py $env:USERPROFILE\.claude\statusline\
Copy-Item statusline.ps1 $env:USERPROFILE\.claude\statusline\
```

**Linux/macOS:**
```bash
cp statusline.py ~/.claude/statusline/
cp statusline.sh ~/.claude/statusline/
chmod +x ~/.claude/statusline/*.{py,sh}
```

### 4. 测试脚本

运行脚本检查是否正常工作：

**Windows:**
```powershell
python %USERPROFILE%\.claude\statusline\statusline.py
```

**Linux/macOS:**
```bash
python3 ~/.claude/statusline/statusline.py
```

预期输出类似：
```
Opus 5.5 | ~/.claude | 用量 2.3% | tpm 899 | 平均 3.0s | 输入 2.1K | 输出 2.6K | 缓存 519
```

### 5. 配置 Claude Code

**重要：备份配置文件**

**Windows:**
```powershell
Copy-Item $env:USERPROFILE\.claude\settings.json $env:USERPROFILE\.claude\settings.json.backup
```

**Linux/macOS:**
```bash
cp ~/.claude/settings.json ~/.claude/settings.json.backup
```

**编辑配置文件：**

使用文本编辑器打开 `~/.claude/settings.json`，在现有配置中添加 `statusLine` 字段。

**示例：**

如果配置文件为空或很简单：
```json
{
  "model": "opus",
  "tui": "fullscreen",
  "statusLine": {
    "type": "command",
    "command": "python ~/.claude/statusline/statusline.py"
  }
}
```

如果已有其他配置，添加到末尾：
```json
{
  "env": {
    "ANTHROPIC_AUTH_TOKEN": "your-token"
  },
  "model": "opus",
  "enabledPlugins": {
    "superpowers@claude-plugins-official": true
  },
  "tui": "fullscreen",
  "statusLine": {
    "type": "command",
    "command": "python ~/.claude/statusline/statusline.py"
  }
}
```

**关键点：**
- 在前一个字段末尾添加逗号 `,`
- `statusLine` 通常放在配置文件末尾
- 保持 JSON 格式正确

### 6. 验证配置

检查 JSON 格式是否正确：

**Windows (PowerShell):**
```powershell
Get-Content $env:USERPROFILE\.claude\settings.json | ConvertFrom-Json
```

**Linux/macOS:**
```bash
python3 -m json.tool ~/.claude/settings.json
# 或
jq . ~/.claude/settings.json
```

### 7. 重启 Claude Code

```bash
# 退出当前会话
exit

# 重新启动
claude
```

---

## 路径说明

### Windows 路径格式

**推荐使用：**
```json
"command": "python ~/.claude/statusline/statusline.py"
```

**也可以使用：**
```json
"command": "python %USERPROFILE%/.claude/statusline/statusline.py"
```

```json
"command": "python C:/Users/YourName/.claude/statusline/statusline.py"
```

### Linux/macOS 路径格式

**推荐使用：**
```json
"command": "python3 ~/.claude/statusline/statusline.py"
```

**也可以使用：**
```json
"command": "python3 $HOME/.claude/statusline/statusline.py"
```

```json
"command": "/usr/bin/python3 /home/username/.claude/statusline/statusline.py"
```

---

## 常见问题

### Q: 状态栏不显示

**A: 检查以下几点**

1. **配置文件格式正确？**
   ```bash
   python3 -m json.tool ~/.claude/settings.json
   ```

2. **脚本路径正确？**
   ```bash
   ls -la ~/.claude/statusline/statusline.py
   ```

3. **脚本可以执行？**
   ```bash
   python3 ~/.claude/statusline/statusline.py
   ```

4. **重启了 Claude Code？**
   退出并重新启动

### Q: 显示 "Error: ..."

**A: 查看具体错误**
```bash
python3 ~/.claude/statusline/statusline.py 2>&1
```

常见错误：
- `FileNotFoundError` - 路径错误或文件不存在
- `json.decoder.JSONDecodeError` - sessions 文件损坏
- `PermissionError` - 权限不足（Linux/macOS 需要 `chmod +x`）

### Q: 路径有空格怎么办？

**A: 避免使用带空格的路径**

推荐使用 `~/.claude/statusline/` 目录，该路径通常不包含空格。

### Q: Python 命令不存在

**A: 检查 Python 安装**

**Windows:**
```powershell
where python
where python3
```

**Linux/macOS:**
```bash
which python
which python3
```

如果没有安装 Python，请先安装：
- Windows: https://www.python.org/downloads/
- Linux: `sudo apt install python3` (Ubuntu/Debian)
- macOS: `brew install python3`

### Q: 更新脚本后需要重启吗？

**A: 不需要**，状态栏会在下次刷新时自动使用新版本。

---

## 卸载

### 移除状态栏

编辑 `~/.claude/settings.json`，删除 `statusLine` 字段：

```json
{
  "model": "opus",
  "tui": "fullscreen"
}
```

### 删除脚本文件

**Windows:**
```powershell
Remove-Item -Recurse $env:USERPROFILE\.claude\statusline
```

**Linux/macOS:**
```bash
rm -rf ~/.claude/statusline
```

---

## 技术支持

如遇问题：
1. 检查 Python 版本（需要 3.6+）
2. 验证脚本路径
3. 测试脚本独立运行
4. 检查配置文件格式

需要帮助？提交 Issue！
