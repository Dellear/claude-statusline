# Claude Code 状态栏插件

✨ 在 Claude Code CLI 底部显示实时状态信息的原生脚本

[![GitHub](https://img.shields.io/badge/GitHub-claude--statusline-blue?logo=github)](https://github.com/Dellear/claude-statusline)
![Status](https://img.shields.io/badge/status-working-green.svg)
![License](https://img.shields.io/badge/license-MIT-blue.svg)

## 🎯 效果展示

```
Opus 5.5 | D:\code | 用量 2.3% | tpm 899 | 平均 3.0s | 输入 2.1K | 输出 2.6K | 缓存 519
```

显示内容：
- **模型名称** - 当前使用的 Claude 模型（Opus 5.5、Sonnet 5.5 等）
- **工作目录** - 当前会话的目录路径
- **用量百分比** - Token 使用百分比
- **TPM** - Tokens Per Minute（每分钟处理的 token 数）
- **平均响应** - 平均响应时间
- **输入量** - 输入 token 数
- **输出量** - 输出 token 数
- **缓存量** - 缓存 token 数

## 🚀 快速安装（复制给 Claude Code）

**如果你正在使用 Claude Code，直接复制下面这段话发给 Claude：**

---

> 请帮我安装 Claude Code 状态栏插件。请按以下步骤操作：
> 
> 1. 创建目录：`mkdir -p ~/.claude/statusline`
> 2. 从 GitHub 下载脚本文件：
>    ```bash
>    cd ~/.claude/statusline
>    curl -O https://raw.githubusercontent.com/Dellear/claude-statusline/main/statusline.py
>    curl -O https://raw.githubusercontent.com/Dellear/claude-statusline/main/statusline.ps1
>    curl -O https://raw.githubusercontent.com/Dellear/claude-statusline/main/statusline.sh
>    chmod +x statusline.py statusline.sh
>    ```
> 3. 编辑 `~/.claude/settings.json`，添加 `statusLine` 配置：
>    ```json
>    {
>      "statusLine": {
>        "type": "command",
>        "command": "python ~/.claude/statusline/statusline.py"
>      }
>    }
>    ```
> 4. 重启 Claude Code 查看效果

---

## 📦 手动安装

### 步骤 1：创建目录

**Windows:**
```powershell
mkdir $env:USERPROFILE\.claude\statusline
```

**Linux/macOS:**
```bash
mkdir -p ~/.claude/statusline
```

### 步骤 2：复制脚本文件

**方法 A：使用 curl/wget 下载（推荐）**

```bash
cd ~/.claude/statusline

# 下载脚本文件
curl -O https://raw.githubusercontent.com/Dellear/claude-statusline/main/statusline.py
curl -O https://raw.githubusercontent.com/Dellear/claude-statusline/main/statusline.ps1
curl -O https://raw.githubusercontent.com/Dellear/claude-statusline/main/statusline.sh

# 添加执行权限（Linux/macOS）
chmod +x statusline.py statusline.sh
```

**方法 B：克隆仓库**

```bash
cd ~/.claude
git clone https://github.com/Dellear/claude-statusline.git statusline
```

**方法 C：手动下载**

访问 https://github.com/Dellear/claude-statusline 下载文件并复制到 `~/.claude/statusline/` 目录。

### 步骤 3：添加执行权限（Linux/macOS）

```bash
chmod +x ~/.claude/statusline/statusline.sh
chmod +x ~/.claude/statusline/statusline.py
```

### 步骤 4：配置 Claude Code

编辑 `~/.claude/settings.json`，添加 `statusLine` 配置：

**推荐配置（Python - 跨平台）:**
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

### 步骤 5：重启 Claude Code

```bash
# 退出当前会话
exit

# 重新启动
claude
```

## 🔧 配置说明

### 路径格式

使用相对于用户目录的路径：

**Windows:**
- `%USERPROFILE%/.claude/statusline/statusline.py`
- `~/.claude/statusline/statusline.py`

**Linux/macOS:**
- `~/.claude/statusline/statusline.py`
- `$HOME/.claude/statusline/statusline.py`

### 切换脚本版本

在 `settings.json` 中修改 `command` 字段：

```json
// Python（推荐）
"command": "python ~/.claude/statusline/statusline.py"

// PowerShell（Windows）
"command": "powershell -NoProfile -ExecutionPolicy Bypass -File %USERPROFILE%/.claude/statusline/statusline.ps1"

// Shell（Linux/macOS）
"command": "bash ~/.claude/statusline/statusline.sh"
```

## 📊 数据来源

脚本从以下位置读取数据：
- `~/.claude/settings.json` - 模型配置
- `~/.claude/sessions/*.json` - 会话信息
- 系统环境变量 - 当前目录

### Token 用量说明

由于无法直接访问 Claude Code 的内部计数器，脚本根据以下规则估算：
- **估算规则**: 每分钟约 1000 tokens
- **分配比例**: 输入 40% / 输出 50% / 缓存 10%
- **最大值**: 限制在 180K（避免超出 200K 总量）

## 🎨 自定义

### 修改显示内容

编辑脚本文件（以 Python 为例），找到 `parts` 列表：

```python
parts = [
    f"{Colors.BRIGHT_MAGENTA}{model}{Colors.RESET}",  # 模型
    f"{Colors.BRIGHT_BLUE}{cwd}{Colors.RESET}",       # 目录
    f"{Colors.BRIGHT_YELLOW}用量 {usage_percent:.1f}%{Colors.RESET}",  # 用量
    f"{Colors.BRIGHT_CYAN}tpm {tpm:,}{Colors.RESET}",  # TPM
    f"{Colors.GREEN}平均 {avg_time:.1f}s{Colors.RESET}",  # 平均响应
    f"{Colors.CYAN}输入 {format_size(usage['input'])}{Colors.RESET}",   # 输入
    f"{Colors.MAGENTA}输出 {format_size(usage['output'])}{Colors.RESET}",  # 输出
    f"{Colors.YELLOW}缓存 {format_size(usage['cache'])}{Colors.RESET}"  # 缓存
]
```

### 修改颜色方案

可用颜色：
- `BLACK`, `RED`, `GREEN`, `YELLOW`, `BLUE`, `MAGENTA`, `CYAN`, `WHITE`
- `BRIGHT_BLACK`, `BRIGHT_RED`, `BRIGHT_GREEN`, `BRIGHT_YELLOW`, `BRIGHT_BLUE`, `BRIGHT_MAGENTA`, `BRIGHT_CYAN`, `BRIGHT_WHITE`

## 🐛 故障排除

### 状态栏不显示

1. **检查配置文件**
   ```bash
   cat ~/.claude/settings.json | grep statusLine
   ```

2. **测试脚本执行**
   ```bash
   python ~/.claude/statusline/statusline.py
   # 应该输出状态信息
   ```

3. **检查文件权限**（Linux/macOS）
   ```bash
   ls -la ~/.claude/statusline/
   chmod +x ~/.claude/statusline/*.py
   ```

4. **检查 Python 版本**
   ```bash
   python --version
   # 需要 Python 3.6+
   ```

### 中文显示乱码

- **Python**: 通常无问题，已内置 UTF-8 编码处理
- **PowerShell**: 在某些环境下可能有编码问题
- **Shell**: 在 Windows Git Bash 下已优化

推荐使用 **Python 版本**以获得最佳兼容性。

### 路径问题

确保使用正确的路径格式：

**Windows (PowerShell):**
```json
"command": "python %USERPROFILE%/.claude/statusline/statusline.py"
```

**Windows (Git Bash):**
```json
"command": "python ~/.claude/statusline/statusline.py"
```

**Linux/macOS:**
```json
"command": "python3 ~/.claude/statusline/statusline.py"
```

## 📝 版本对比

| 版本 | 优点 | 缺点 | 推荐度 |
|------|------|------|--------|
| **Python** | 跨平台、稳定、易维护 | 需要 Python | ⭐⭐⭐⭐⭐ |
| **PowerShell** | Windows 原生、快速 | 仅 Windows | ⭐⭐⭐⭐ |
| **Shell** | 轻量、快速 | 仅 Linux/macOS | ⭐⭐⭐⭐ |

## 🔄 更新

更新脚本后无需重启 Claude Code，状态栏会在下次刷新时自动使用新版本。

## 📁 项目结构

```
~/.claude/statusline/
├── statusline.py          # Python 脚本（推荐）
├── statusline.ps1         # PowerShell 脚本
└── statusline.sh          # Shell 脚本
```

## 🤝 贡献

欢迎提交 Issue 和 Pull Request！

仓库地址：https://github.com/Dellear/claude-statusline

## 📄 许可证

MIT License

## 🔗 链接

- **GitHub**: https://github.com/Dellear/claude-statusline
- **问题反馈**: https://github.com/Dellear/claude-statusline/issues
- **贡献指南**: 欢迎 PR！

---

**享受你的 Claude Code 体验！** 🎉
