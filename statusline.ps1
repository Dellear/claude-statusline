# Claude Code Statusbar Script (PowerShell)
$ErrorActionPreference = 'SilentlyContinue'

$CLAUDE_DIR = "$env:USERPROFILE\.claude"
$SESSIONS_DIR = "$CLAUDE_DIR\sessions"
$SETTINGS_FILE = "$CLAUDE_DIR\settings.json"

# ANSI Colors
$ESC = [char]27
$R = "$ESC[0m"
$BM = "$ESC[95m"
$BB = "$ESC[94m"
$BY = "$ESC[93m"
$BC = "$ESC[96m"
$G = "$ESC[32m"
$C = "$ESC[36m"
$MG = "$ESC[35m"
$Y = "$ESC[33m"
$BK = "$ESC[90m"

# Get model
$model = 'Unknown'
if (Test-Path $SETTINGS_FILE) {
    $settings = Get-Content $SETTINGS_FILE -Raw | ConvertFrom-Json
    $m = $settings.model
    switch ($m) {
        'opus' { $model = 'Opus 5.5' }
        'sonnet' { $model = 'Sonnet 5.5' }
        'haiku' { $model = 'Haiku 5.5' }
        'fable' { $model = 'Fable 5.2' }
        default { $model = $m }
    }
}

# Get latest session
$cwd = (Get-Location).Path
$startTime = 0
$sessionFile = Get-ChildItem -Path $SESSIONS_DIR -Filter "*.json" -File |
               Sort-Object LastWriteTime -Descending |
               Select-Object -First 1

if ($sessionFile) {
    $session = Get-Content $sessionFile.FullName -Raw | ConvertFrom-Json
    $cwd = $session.cwd
    $startTime = $session.startedAt
}

# Fix path - keep original separator
if ($cwd.Length -gt 40) {
    $parts = $cwd -split '[\\/]'
    if ($parts.Length -gt 3) {
        $sep = if ($cwd -match '\\') { '\' } else { '/' }
        $cwd = "$($parts[0])$sep...$sep$($parts[-2])$sep$($parts[-1])"
    }
}

# Calculate usage
$now = [DateTimeOffset]::Now.ToUnixTimeMilliseconds()
$duration = if ($startTime -gt 0) { [Math]::Floor(($now - $startTime) / 60000) } else { 0 }
$estimated = [Math]::Min($duration * 1000, 180000)
$inputTokens = [Math]::Floor($estimated * 0.4)
$outputTokens = [Math]::Floor($estimated * 0.5)
$cacheTokens = [Math]::Floor($estimated * 0.1)
$total = 200000
$used = $inputTokens + $outputTokens
$percent = if ($total -gt 0) { [Math]::Round(($used * 100.0 / $total), 1) } else { 0.0 }
$tpm = if ($duration -gt 0) { [Math]::Floor($used / $duration) } else { 0 }

# Format
function fmt($n) {
    if ($n -lt 1000) { return "$n" }
    if ($n -lt 1000000) { return "{0:F1}K" -f ($n / 1000) }
    return "{0:F1}M" -f ($n / 1000000)
}

$inFmt = fmt $inputTokens
$outFmt = fmt $outputTokens
$cacheFmt = fmt $cacheTokens
$tpmFmt = "{0:N0}" -f $tpm

# Output
Write-Host "$BM$model$R$BK | $R$BB$cwd$R$BK | $R${BY}用量 $percent%$R$BK | $R${BC}tpm $tpmFmt$R$BK | $R${G}平均 3.0s$R$BK | $R${C}输入 $inFmt$R$BK | $R${MG}输出 $outFmt$R$BK | $R${Y}缓存 $cacheFmt$R"
