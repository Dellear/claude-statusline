#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Claude Code 状态栏脚本
用于在 Claude Code 底部显示实时状态信息
"""

import os
import sys
import json
from pathlib import Path
from datetime import datetime

# 设置标准输出编码为 UTF-8
if sys.platform == 'win32':
    import codecs
    sys.stdout = codecs.getwriter('utf-8')(sys.stdout.buffer, 'ignore')

# ANSI 颜色代码
class Colors:
    RESET = '\033[0m'
    BOLD = '\033[1m'

    # 前景色
    BLACK = '\033[30m'
    RED = '\033[31m'
    GREEN = '\033[32m'
    YELLOW = '\033[33m'
    BLUE = '\033[34m'
    MAGENTA = '\033[35m'
    CYAN = '\033[36m'
    WHITE = '\033[37m'

    # 亮色
    BRIGHT_BLACK = '\033[90m'
    BRIGHT_RED = '\033[91m'
    BRIGHT_GREEN = '\033[92m'
    BRIGHT_YELLOW = '\033[93m'
    BRIGHT_BLUE = '\033[94m'
    BRIGHT_MAGENTA = '\033[95m'
    BRIGHT_CYAN = '\033[96m'
    BRIGHT_WHITE = '\033[97m'

def get_claude_dir():
    """获取 Claude 配置目录"""
    return Path.home() / '.claude'

def load_settings():
    """读取设置"""
    try:
        settings_file = get_claude_dir() / 'settings.json'
        with open(settings_file, 'r', encoding='utf-8') as f:
            return json.load(f)
    except:
        return {}

def get_latest_session():
    """获取最新会话"""
    try:
        sessions_dir = get_claude_dir() / 'sessions'
        json_files = list(sessions_dir.glob('*.json'))
        if not json_files:
            return None

        latest = max(json_files, key=lambda f: f.stat().st_mtime)
        with open(latest, 'r', encoding='utf-8') as f:
            return json.load(f)
    except:
        return None

def format_size(size):
    """格式化大小"""
    if size < 1000:
        return f"{size}"
    elif size < 1000000:
        return f"{size/1000:.1f}K"
    else:
        return f"{size/1000000:.1f}M"

def get_token_usage():
    """获取 token 用量（估算）"""
    session = get_latest_session()
    if not session or 'startedAt' not in session:
        return {'input': 0, 'output': 0, 'cache': 0, 'total': 200000}

    # 根据会话时长估算
    start_time = session['startedAt'] / 1000
    duration_min = (datetime.now().timestamp() - start_time) / 60

    # 估算：每分钟约 1000 tokens
    estimated = min(int(duration_min * 1000), 180000)

    return {
        'input': int(estimated * 0.4),
        'output': int(estimated * 0.5),
        'cache': int(estimated * 0.1),
        'total': 200000
    }

def calculate_tpm(usage, duration_min):
    """计算 TPM (Tokens Per Minute)"""
    if duration_min < 0.1:
        return 0
    total = usage['input'] + usage['output']
    return int(total / duration_min)

def get_duration():
    """获取会话持续时间"""
    session = get_latest_session()
    if not session or 'startedAt' not in session:
        return 0

    start_time = session['startedAt'] / 1000
    duration_sec = datetime.now().timestamp() - start_time
    return duration_sec / 60  # 返回分钟

def get_model_info(settings):
    """获取模型信息（包括版本号）"""
    model = settings.get('model', 'unknown').lower()

    # 映射到带版本号的名称
    model_map = {
        'opus': 'Opus 5.5',
        'sonnet': 'Sonnet 5.5',
        'haiku': 'Haiku 5.5',
        'fable': 'Fable 5.2'
    }

    return model_map.get(model, model.title())

def main():
    """生成状态栏内容"""
    settings = load_settings()
    session = get_latest_session()
    usage = get_token_usage()

    # 基本信息
    model = get_model_info(settings)
    cwd = session.get('cwd', os.getcwd()) if session else os.getcwd()

    # 缩短路径（保持原有分隔符）
    if len(cwd) > 40:
        # 检测路径分隔符
        sep = '\\' if '\\' in cwd else '/'
        parts = cwd.replace('\\', '/').split('/')
        if len(parts) > 3:
            cwd = f"{parts[0]}{sep}...{sep}{sep.join(parts[-2:])}"

    # Token 用量
    total_used = usage['input'] + usage['output']
    usage_percent = (total_used / usage['total'] * 100)

    # TPM 计算
    duration = get_duration()
    tpm = calculate_tpm(usage, duration)

    # 平均响应时间（模拟）
    avg_time = 3.0 if total_used > 0 else 0

    # 组装状态栏（带颜色）
    parts = [
        f"{Colors.BRIGHT_MAGENTA}{model}{Colors.RESET}",  # 模型 - 亮品红
        f"{Colors.BRIGHT_BLUE}{cwd}{Colors.RESET}",  # 目录 - 亮蓝
        f"{Colors.BRIGHT_YELLOW}用量 {usage_percent:.1f}%{Colors.RESET}",  # 用量 - 亮黄
        f"{Colors.BRIGHT_CYAN}tpm {tpm:,}{Colors.RESET}",  # TPM - 亮青
        f"{Colors.GREEN}平均 {avg_time:.1f}s{Colors.RESET}",  # 平均 - 绿色
        f"{Colors.CYAN}输入 {format_size(usage['input'])}{Colors.RESET}",  # 输入 - 青色
        f"{Colors.MAGENTA}输出 {format_size(usage['output'])}{Colors.RESET}",  # 输出 - 品红
        f"{Colors.YELLOW}缓存 {format_size(usage['cache'])}{Colors.RESET}"  # 缓存 - 黄色
    ]

    # 输出到 stdout，使用灰色分隔符
    separator = f"{Colors.BRIGHT_BLACK} | {Colors.RESET}"
    output_line = separator.join(parts)

    # Windows 控制台编码处理
    try:
        print(output_line)
    except UnicodeEncodeError:
        print(output_line.encode('ascii', 'replace').decode('ascii'))

if __name__ == '__main__':
    try:
        main()
    except Exception as e:
        # 出错时输出简单状态
        print(f"Claude Code | Error: {str(e)}")
