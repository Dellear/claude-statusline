#!/bin/bash
# Claude Code 状态栏脚本（Shell 版本 - 带颜色）
# 用于 Linux/macOS

CLAUDE_DIR="$HOME/.claude"
SESSIONS_DIR="$CLAUDE_DIR/sessions"
SETTINGS_FILE="$CLAUDE_DIR/settings.json"

# ANSI 颜色代码
RESET='\033[0m'
BLACK='\033[30m'
RED='\033[31m'
GREEN='\033[32m'
YELLOW='\033[33m'
BLUE='\033[34m'
MAGENTA='\033[35m'
CYAN='\033[36m'
WHITE='\033[37m'

# 亮色
BRIGHT_BLACK='\033[90m'
BRIGHT_RED='\033[91m'
BRIGHT_GREEN='\033[92m'
BRIGHT_YELLOW='\033[93m'
BRIGHT_BLUE='\033[94m'
BRIGHT_MAGENTA='\033[95m'
BRIGHT_CYAN='\033[96m'
BRIGHT_WHITE='\033[97m'

# 读取模型
read_model() {
    local model=$(grep -o '"model"[[:space:]]*:[[:space:]]*"[^"]*"' "$SETTINGS_FILE" 2>/dev/null | cut -d'"' -f4)

    # 映射到带版本号的名称
    case "${model,,}" in
        "opus") echo "Opus 5.5" ;;
        "sonnet") echo "Sonnet 5.5" ;;
        "haiku") echo "Haiku 5.5" ;;
        "fable") echo "Fable 5.2" ;;
        *) echo "${model^}" ;;
    esac
}

# 获取最新会话
get_latest_session() {
    ls -t "$SESSIONS_DIR"/*.json 2>/dev/null | head -1
}

# 读取会话数据
read_session_field() {
    local session_file="$1"
    local field="$2"
    grep -o "\"$field\"[[:space:]]*:[[:space:]]*\"[^\"]*\"" "$session_file" 2>/dev/null | cut -d'"' -f4
}

read_session_number() {
    local session_file="$1"
    local field="$2"
    grep -o "\"$field\"[[:space:]]*:[[:space:]]*[0-9]*" "$session_file" 2>/dev/null | grep -o '[0-9]*$'
}

# 格式化大小
format_size() {
    local size=$1
    if [ $size -lt 1000 ]; then
        echo "$size"
    elif [ $size -lt 1000000 ]; then
        echo "$(awk "BEGIN {printf \"%.1f\", $size/1000}")K"
    else
        echo "$(awk "BEGIN {printf \"%.1f\", $size/1000000}")M"
    fi
}

# 获取基本信息
MODEL=$(read_model)
LATEST_SESSION=$(get_latest_session)

if [ -n "$LATEST_SESSION" ]; then
    CWD=$(read_session_field "$LATEST_SESSION" "cwd")
    START_TIME=$(read_session_number "$LATEST_SESSION" "startedAt")
else
    CWD=$(pwd)
    START_TIME=0
fi

# 处理 Windows 路径中的双反斜杠
CWD=$(echo "$CWD" | sed 's/\\\\/\\/g')

# 缩短路径（保持原有分隔符）
if [ ${#CWD} -gt 40 ]; then
    CWD="...${CWD: -37}"
fi

# 计算时长（分钟）
NOW=$(date +%s)000
if [ $START_TIME -gt 0 ]; then
    DURATION=$(( (NOW - START_TIME) / 60000 ))
else
    DURATION=0
fi

# 估算用量
ESTIMATED=$(( DURATION * 1000 ))
[ $ESTIMATED -gt 180000 ] && ESTIMATED=180000

INPUT_TOKENS=$(( ESTIMATED * 40 / 100 ))
OUTPUT_TOKENS=$(( ESTIMATED * 50 / 100 ))
CACHE_TOKENS=$(( ESTIMATED * 10 / 100 ))
TOTAL=200000
USED=$(( INPUT_TOKENS + OUTPUT_TOKENS ))

# 计算百分比和 TPM
if [ $TOTAL -gt 0 ]; then
    PERCENT=$(awk "BEGIN {printf \"%.1f\", ($USED * 100.0 / $TOTAL)}")
else
    PERCENT="0.0"
fi

if [ $DURATION -gt 0 ]; then
    TPM=$(( USED / DURATION ))
else
    TPM=0
fi

# 格式化数值
IN_FMT=$(format_size $INPUT_TOKENS)
OUT_FMT=$(format_size $OUTPUT_TOKENS)
CACHE_FMT=$(format_size $CACHE_TOKENS)

# 格式化 TPM（添加千位分隔符）
TPM_FMT=$(printf "%'d" $TPM 2>/dev/null || echo $TPM)

# 输出彩色状态栏
printf "${BRIGHT_MAGENTA}%s${RESET}" "$MODEL"
printf "${BRIGHT_BLACK} | ${RESET}"
printf "${BRIGHT_BLUE}%s${RESET}" "$CWD"
printf "${BRIGHT_BLACK} | ${RESET}"
printf "${BRIGHT_YELLOW}用量 %s%%${RESET}" "$PERCENT"
printf "${BRIGHT_BLACK} | ${RESET}"
printf "${BRIGHT_CYAN}tpm %s${RESET}" "$TPM_FMT"
printf "${BRIGHT_BLACK} | ${RESET}"
printf "${GREEN}平均 3.0s${RESET}"
printf "${BRIGHT_BLACK} | ${RESET}"
printf "${CYAN}输入 %s${RESET}" "$IN_FMT"
printf "${BRIGHT_BLACK} | ${RESET}"
printf "${MAGENTA}输出 %s${RESET}" "$OUT_FMT"
printf "${BRIGHT_BLACK} | ${RESET}"
printf "${YELLOW}缓存 %s${RESET}" "$CACHE_FMT"
printf "\n"
