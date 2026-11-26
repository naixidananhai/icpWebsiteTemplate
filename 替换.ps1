# 替换.ps1 —— 把 Src 模板里的中文括号占位符换成 主体信息.json 里的新主体信息
# 用法：双击 生成站点.bat，或在命令行执行  pwsh -File 替换.ps1
# 输出：发布\<公司简称>\ 目录，Src 模板本身不会被改动

[CmdletBinding()]
param(
    [string]$配置 = "主体信息.json",
    [string]$输出目录 = "发布"
)

$ErrorActionPreference = "Stop"

function Fail([string]$msg) {
    Write-Host ""
    Write-Host $msg -ForegroundColor Red
    Write-Host ""
    exit 1
}

$root = $PSScriptRoot
$template = Join-Path $root "Src"
if (-not (Test-Path -LiteralPath $template)) { Fail ("找不到模板目录：" + $template) }

$configPath = if ([System.IO.Path]::IsPathRooted($配置)) { $配置 } else { Join-Path $root $配置 }
if (-not (Test-Path -LiteralPath $configPath)) {
    Fail ("找不到配置文件：" + $configPath + "`r`n请把 主体信息.示例.json 复制一份、改名为 主体信息.json，填好新主体信息后重试。")
}

try {
    $cfg = (Get-Content -LiteralPath $configPath -Raw -Encoding UTF8) | ConvertFrom-Json
} catch {
    Fail ("配置文件不是合法 JSON：" + $_.Exception.Message)
}

$company = [string]$cfg.'公司名称'
$short = [string]$cfg.'公司简称'
if ([string]::IsNullOrWhiteSpace($company)) { Fail "配置项【公司名称】不能为空。" }
if ([string]::IsNullOrWhiteSpace($short)) { Fail "配置项【公司简称】不能为空。" }

$licenseRel = [string]$cfg.'营业执照图片'

# ---------- 收集键值 ----------
$map = [ordered]@{}
foreach ($p in $cfg.PSObject.Properties) {
    if ($p.Name -eq '营业执照图片') { continue }
    $v = [string]$p.Value
    if ($v -match '[【】]') { Fail ("配置项【" + $p.Name + "】的值里含中文方括号，替换后会残留占位符，请去掉。") }
    if ($v -match '[<>]') { Fail ("配置项【" + $p.Name + "】的值里含 < 或 >，会破坏网页结构，请改写。") }
    $map[$p.Name] = $v
}

# 模板里登记的占位符键（模板新增占位符时，在这里补一个）
$knownKeys = @(
    '公司名称', '公司简称', '法定代表人', '客服热线', '投诉邮箱', 'ICP备案号',
    '注册地址', '统一社会信用代码', '登记机关', '成立日期', '注册资本',
    '经营范围', '服务对象', '公安备案号'
)

# 模板里用到、但配置里没有的键，先拦下来
$templateFiles = Get-ChildItem -LiteralPath $template -Recurse -File | Where-Object { $_.Extension -in '.html', '.js', '.css' }
$missing = @()
foreach ($k in $knownKeys) {
    if ($map.Contains($k)) { continue }
    $token = "【" + $k + "】"
    $hit = 0
    foreach ($f in $templateFiles) {
        $hit += ([regex]::Matches([System.IO.File]::ReadAllText($f.FullName), [regex]::Escape($token))).Count
    }
    if ($hit -gt 0) { $missing += ("  " + $k + "（模板里 " + $hit + " 处）") }
}
if ($missing.Count -gt 0) {
    Fail ("配置缺少以下占位符的值，请补齐后重试：`r`n" + ($missing -join "`r`n"))
}

# ---------- 准备输出目录 ----------
$outRoot = if ([System.IO.Path]::IsPathRooted($输出目录)) { $输出目录 } else { Join-Path $root $输出目录 }
$folder = ($short -replace '[\\/:*?"<>|]', '_').Trim()
if ([string]::IsNullOrWhiteSpace($folder)) { $folder = "站点" }
$target = Join-Path $outRoot $folder

if (Test-Path -LiteralPath $target) {
    Write-Host ("清理上一次生成的目录：" + $target) -ForegroundColor DarkGray
    Remove-Item -LiteralPath $target -Recurse -Force
}
New-Item -ItemType Directory -Path $target -Force | Out-Null
Copy-Item -Path (Join-Path $template "*") -Destination $target -Recurse -Force

# ---------- 执行替换 ----------
$textFiles = Get-ChildItem -LiteralPath $target -Recurse -File | Where-Object { $_.Extension -in '.html', '.js', '.css' }
$counts = @{}
$filesChanged = 0
foreach ($f in $textFiles) {
    $text = [System.IO.File]::ReadAllText($f.FullName)
    $orig = $text
    foreach ($k in $map.Keys) {
        $token = "【" + $k + "】"
        $c = ([regex]::Matches($text, [regex]::Escape($token))).Count
        if ($c -gt 0) {
            $text = $text.Replace($token, $map[$k])
            if (-not $counts.ContainsKey($k)) { $counts[$k] = 0 }
            $counts[$k] += $c
        }
    }
    if ($text -ne $orig) {
        [System.IO.File]::WriteAllText($f.FullName, $text, (New-Object System.Text.UTF8Encoding($false)))
        $filesChanged++
    }
}

# ---------- 营业执照图片 ----------
$outImg = Join-Path $target "images\business-license.jpg"
if (-not [string]::IsNullOrWhiteSpace($licenseRel)) {
    $licensePath = if ([System.IO.Path]::IsPathRooted($licenseRel)) { $licenseRel } else { Join-Path $root $licenseRel }
    if (Test-Path -LiteralPath $licensePath) {
        Copy-Item -LiteralPath $licensePath -Destination $outImg -Force
    } else {
        Write-Host ("提示：没找到营业执照图片 " + $licensePath + "，输出目录里保留的是占位图。") -ForegroundColor Yellow
    }
}

# ---------- 检查残留占位符（只看登记过的键） ----------
$leftTokens = New-Object System.Collections.Generic.List[string]
foreach ($f in $textFiles) {
    $t2 = [System.IO.File]::ReadAllText($f.FullName)
    foreach ($k in $knownKeys) {
        if (([regex]::Matches($t2, [regex]::Escape("【" + $k + "】"))).Count -gt 0) {
            $leftTokens.Add($f.FullName.Substring($target.Length).TrimStart('\') + "  ->  【" + $k + "】")
        }
    }
}

# ---------- 汇总 ----------
$pageCount = (Get-ChildItem -LiteralPath $target -Recurse -File -Filter *.html).Count
Write-Host ""
Write-Host "生成完成" -ForegroundColor Green
Write-Host ("输出目录：" + $target)
Write-Host ("主体：" + $company + "（" + $short + "）")
Write-Host ("页面：" + $pageCount + " 个，改动文件：" + $filesChanged + " 个")
Write-Host "替换统计："
foreach ($k in $map.Keys) {
    $n = 0
    if ($counts.ContainsKey($k)) { $n = $counts[$k] }
    Write-Host ("  " + $k.PadRight(8, ' ') + " " + $n + " 处")
}
Write-Host ""
Write-Host "本地预览：双击 启动网站.bat（会自动指向 发布 里最新的目录）" -ForegroundColor Cyan

if ($leftTokens.Count -gt 0) {
    Write-Host ""
    Write-Host ("警告：还有 " + $leftTokens.Count + " 处占位符没有对应配置，生成结果不完整：") -ForegroundColor Yellow
    foreach ($s in $leftTokens) { Write-Host ("  " + $s) -ForegroundColor Yellow }
    Write-Host "请在 主体信息.json 里补齐这些键后重新运行。" -ForegroundColor Yellow
    exit 1
}
exit 0
