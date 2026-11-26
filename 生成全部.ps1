# 生成全部.ps1 —— 按 主体清单.csv 批量生成站点
# 用法：双击 批量生成.bat，或  powershell -File 生成全部.ps1
# 每个主体输出到 发布\<简称>\，并写一份生成记录 CSV

[CmdletBinding()]
param(
    [string]$清单 = "主体清单.csv",
    [string]$输出目录 = "发布"
)

$ErrorActionPreference = "Stop"
$root = $PSScriptRoot
$logDir = Join-Path $root '生成日志'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null

function Fail([string]$msg) {
    Write-Host ""
    Write-Host $msg -ForegroundColor Red
    Write-Host ""
    exit 1
}

$listPath = if ([System.IO.Path]::IsPathRooted($清单)) { $清单 } else { Join-Path $root $清单 }
if (-not (Test-Path -LiteralPath $listPath)) {
    Fail ("找不到主体清单：" + $listPath + "`r`n请把 主体清单.示例.csv 复制一份改名为 主体清单.csv，按行填好主体信息。")
}

$rows = @(Import-Csv -LiteralPath $listPath -Encoding UTF8)
if ($rows.Count -eq 0) { Fail "主体清单里没有数据行。" }

$requiredCols = @('公司名称', '简称', '法定代表人', '客服热线', '投诉邮箱', 'ICP备案号', '注册地址',
    '统一社会信用代码', '登记机关', '成立日期', '注册资本', '经营范围', '服务对象', '公安备案号', '站点域名')
$header = $rows[0].PSObject.Properties.Name
foreach ($col in $requiredCols) {
    if ($header -notcontains $col) { Fail ("主体清单缺少列：" + $col + "`r`n请对照 主体清单.示例.csv 的列名补齐。") }
}

# ---------- 批次级查重 ----------
$problems = New-Object System.Collections.Generic.List[string]
foreach ($col in @('站点域名', 'ICP备案号', '客服热线', '投诉邮箱')) {
    $emptyCount = 0
    foreach ($r in $rows) { if ([string]::IsNullOrWhiteSpace([string]$r.$col)) { $emptyCount++ } }
    if ($emptyCount -gt 0) { $problems.Add("有 " + $emptyCount + " 行的 " + $col + " 为空。") }
    $dups = @($rows | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_.$col) } |
        Group-Object { ([string]$_.$col).Trim() } | Where-Object { $_.Count -gt 1 })
    if ($dups.Count -gt 0) {
        $problems.Add("列 " + $col + " 存在重复：" + (($dups | ForEach-Object { $_.Name + "×" + $_.Count }) -join "、"))
    }
}
$nameDups = @($rows | Group-Object { ([string]$_.'公司名称').Trim() } | Where-Object { $_.Count -gt 1 })
if ($nameDups.Count -gt 0) {
    $problems.Add("公司名称重复：" + (($nameDups | ForEach-Object { $_.Name }) -join "、"))
}
if ($problems.Count -gt 0) {
    Fail ("清单自检没通过：`r`n  " + (($problems | ForEach-Object { $_ }) -join "`r`n  "))
}

# ---------- 默认值 ----------
$defaultScope = "技术服务、技术开发、技术咨询、技术交流、技术转让、技术推广；软件开发；信息系统集成服务；通讯设备销售；第一类增值电信业务、第二类增值电信业务（依法须经批准的项目，经相关部门批准后方可开展经营活动）"

$outRoot = if ([System.IO.Path]::IsPathRooted($输出目录)) { $输出目录 } else { Join-Path $root $输出目录 }
$tmpDir = Join-Path $root "临时\配置"
New-Item -ItemType Directory -Path $tmpDir -Force | Out-Null

$stamp = Get-Date -Format 'yyyyMMdd_HHmmss'
$ledgerPath = Join-Path $logDir ("生成记录_" + $stamp + ".csv")

# 只保留最近几份台账/报告，避免根目录越堆越多
foreach ($pair in @(@('生成记录_*.csv', 9), @('批量报告_*.md', 4), @('相似度矩阵_*.csv', 4))) {
    $pattern = $pair[0]
    $keep = $pair[1]
    $files = @(Get-ChildItem -LiteralPath $logDir -File -Filter $pattern | Sort-Object LastWriteTime -Descending)
    if ($files.Count -gt $keep) {
        $files | Select-Object -Skip $keep | Remove-Item -Force -ErrorAction SilentlyContinue
    }
}
$results = @()
$okCount = 0
$failCount = 0
$index = 0

foreach ($row in $rows) {
    $index++
    $company = ([string]$row.'公司名称').Trim()
    $short = ([string]$row.'简称').Trim()
    if ([string]::IsNullOrWhiteSpace($company) -or [string]::IsNullOrWhiteSpace($short)) {
        Write-Host ("[" + $index + "] 公司名称或简称为空，跳过") -ForegroundColor Red
        $failCount++
        $results += [pscustomobject]@{
            序号 = $index; 公司名称 = $company; 简称 = $short; 域名 = ""; ICP备案号 = ""; 页面数 = 0; 体积KB = 0;
            状态 = "失败"; 备注 = "公司名称或简称为空"; 输出目录 = ""; 生成时间 = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
        }
        continue
    }

    Write-Host ""
    Write-Host ("[" + $index + "/" + $rows.Count + "] 生成 " + $company + " ...") -ForegroundColor Cyan

    $config = [ordered]@{}
    foreach ($col in $requiredCols) {
        $keyName = $col
        if ($col -eq '简称') { $keyName = '公司简称' }
        $config[$keyName] = ([string]$row.$col).Trim()
    }
    if ([string]::IsNullOrWhiteSpace($config['经营范围'])) { $config['经营范围'] = $defaultScope }
    $config['商品包'] = if ([string]::IsNullOrWhiteSpace([string]$row.'商品包')) { '通讯与办公设备' } else { ([string]$row.'商品包').Trim() }
    $config['主题'] = if ([string]::IsNullOrWhiteSpace([string]$row.'主题')) { '靛蓝' } else { ([string]$row.'主题').Trim() }
    $license = ([string]$row.'营业执照图片').Trim()
    if ([string]::IsNullOrWhiteSpace($license)) { $license = "主体资料\" + $short + ".jpg" }
    $config['营业执照图片'] = $license

    $cfgPath = Join-Path $tmpDir ($short + ".json")
    [System.IO.File]::WriteAllText($cfgPath, ($config | ConvertTo-Json -Depth 5), (New-Object System.Text.UTF8Encoding($true)))

    $mainScript = Join-Path $root '替换.ps1'
    $log = & powershell -NoProfile -ExecutionPolicy Bypass -File $mainScript -配置 $cfgPath -输出目录 $outRoot 2>&1 | Out-String
    $code = $LASTEXITCODE

    $siteDir = Join-Path $outRoot $short
    $pages = 0
    $kb = 0
    if (Test-Path -LiteralPath $siteDir) {
        $pages = @(Get-ChildItem -LiteralPath $siteDir -Recurse -File -Filter *.html).Count
        $kb = [Math]::Round(((Get-ChildItem -LiteralPath $siteDir -Recurse -File | Measure-Object Length -Sum).Sum) / 1KB)
    }

    $status = "成功"
    $note = ""
    if ($code -ne 0) {
        $status = "失败"
        $failCount++
        $note = (($log -split "`r?`n") | Where-Object { $_ -match '失败：|错误|缺少' } | Select-Object -First 1)
        Write-Host ("  [失败] 退出码 " + $code) -ForegroundColor Red
        if ($note) { Write-Host ("  " + $note) -ForegroundColor Red }
    } else {
        $okCount++
        $note = (($log -split "`r?`n") | Where-Object { $_ -match '需要留意|不在预设|占位图|压缩' } | ForEach-Object { $_.Trim() } | Select-Object -First 2) -join "；"
        Write-Host ("  [成功] 页面 " + $pages + " 个，约 " + $kb + " KB") -ForegroundColor Green
    }

    $results += [pscustomobject]@{
        序号 = $index; 公司名称 = $company; 简称 = $short; 域名 = $config['站点域名']; ICP备案号 = $config['ICP备案号'];
        页面数 = $pages; 体积KB = $kb; 状态 = $status; 备注 = $note; 输出目录 = $siteDir; 生成时间 = (Get-Date -Format 'yyyy-MM-dd HH:mm:ss')
    }
}

$results | Export-Csv -LiteralPath $ledgerPath -NoTypeInformation -Encoding UTF8

# ---------- 批量报告：文案重复度 / 图片复用率 ----------
$reportPath = Join-Path $logDir ("批量报告_" + $stamp + ".md")
$matrixPath = Join-Path $logDir ("相似度矩阵_" + $stamp + ".csv")

$siteStats = @()
foreach ($r in $results) {
    if ($r.状态 -ne '成功') { continue }
    $dir = [string]$r.输出目录
    if (-not (Test-Path -LiteralPath $dir)) { continue }

    $sentences = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($jsName in @('data.js', 'goods.js')) {
        $p = Join-Path (Join-Path $dir 'js') $jsName
        if (-not (Test-Path -LiteralPath $p)) { continue }
        $text = [System.IO.File]::ReadAllText($p)
        foreach ($m in [regex]::Matches($text, '[\u4e00-\u9fa5]{8,}')) {
            [void]$sentences.Add($m.Value)
        }
    }

    $images = New-Object 'System.Collections.Generic.HashSet[string]'
    foreach ($f in (Get-ChildItem -LiteralPath $dir -Recurse -File -Filter *.html)) {
        $html = [System.IO.File]::ReadAllText($f.FullName)
        foreach ($m in [regex]::Matches($html, 'images/[A-Za-z0-9_\-./]+\.(webp|jpg|jpeg|png|svg)')) {
            [void]$images.Add($m.Value)
        }
    }

    $siteStats += [pscustomobject]@{
        简称 = [string]$r.简称
        文案数 = $sentences.Count
        图片数 = $images.Count
        文案集 = $sentences
        图片集 = $images
    }
}

$pairRows = @()
$highPairs = 0
$maxPair = $null
$maxScore = -1.0
$sumScore = 0.0
$pairCount = 0
for ($i = 0; $i -lt $siteStats.Count; $i++) {
    for ($j = $i + 1; $j -lt $siteStats.Count; $j++) {
        $a = $siteStats[$i]
        $b = $siteStats[$j]
        $inter = 0
        foreach ($s in $a.文案集) { if ($b.文案集.Contains($s)) { $inter++ } }
        $union = $a.文案数 + $b.文案数 - $inter
        $score = if ($union -gt 0) { [Math]::Round($inter / $union, 3) } else { 0 }
        $imgInter = 0
        foreach ($img in $a.图片集) { if ($b.图片集.Contains($img)) { $imgInter++ } }
        $imgUnion = $a.图片数 + $b.图片数 - $imgInter
        $imgScore = if ($imgUnion -gt 0) { [Math]::Round($imgInter / $imgUnion, 3) } else { 0 }

        $pairRows += [pscustomobject]@{
            主体A = $a.简称; 主体B = $b.简称; 文案相似度 = $score; 图片相似度 = $imgScore
        }
        $sumScore += $score
        $pairCount++
        if ($score -ge 0.6) { $highPairs++ }
        if ($score -gt $maxScore) { $maxScore = $score; $maxPair = ($a.简称 + " / " + $b.简称) }
    }
}
$avgScore = if ($pairCount -gt 0) { [Math]::Round($sumScore / $pairCount, 3) } else { 0 }
$sortedPairs = @($pairRows | Sort-Object -Property 文案相似度 -Descending)
$sortedPairs | Export-Csv -LiteralPath $matrixPath -NoTypeInformation -Encoding UTF8

$allImages = New-Object 'System.Collections.Generic.HashSet[string]'
$totalImageRefs = 0
foreach ($s in $siteStats) {
    foreach ($img in $s.图片集) { [void]$allImages.Add($img); $totalImageRefs++ }
}
$reuseRate = if ($totalImageRefs -gt 0) { [Math]::Round(1 - ($allImages.Count / $totalImageRefs), 3) } else { 0 }

$rb = New-Object System.Text.StringBuilder
[void]$rb.AppendLine('# 批量生成报告（' + $stamp + '）')
[void]$rb.AppendLine('')
[void]$rb.AppendLine('- 主体：成功 ' + $okCount + ' 个，失败 ' + $failCount + ' 个，共 ' + $rows.Count + ' 个')
[void]$rb.AppendLine('- 文案相似度（两两平均）：' + $avgScore + '；0.6 以上组合：' + $highPairs + ' 组')
if ($maxPair) { [void]$rb.AppendLine('- 最相似组合：' + $maxPair + '（' + $maxScore + '）') }
[void]$rb.AppendLine('- 图片：引用 ' + $totalImageRefs + ' 次，去重 ' + $allImages.Count + ' 张，复用率 ' + ($reuseRate * 100) + '%')
[void]$rb.AppendLine('')
[void]$rb.AppendLine('| 主体 | 文案片段 | 引用图片 |')
[void]$rb.AppendLine('|---|---|---|')
foreach ($s in $siteStats) { [void]$rb.AppendLine('| ' + $s.简称 + ' | ' + $s.文案数 + ' | ' + $s.图片数 + ' |') }
[void]$rb.AppendLine('')
[void]$rb.AppendLine('## 最相似的五组')
[void]$rb.AppendLine('')
[void]$rb.AppendLine('| 主体A | 主体B | 文案相似度 | 图片相似度 |')
[void]$rb.AppendLine('|---|---|---|---|')
foreach ($pr in ($sortedPairs | Select-Object -First 5)) {
    [void]$rb.AppendLine('| ' + $pr.主体A + ' | ' + $pr.主体B + ' | ' + $pr.文案相似度 + ' | ' + $pr.图片相似度 + ' |')
}
[void]$rb.AppendLine('')
[void]$rb.AppendLine('读法：文案相似度是各站 `data.js` / `goods.js` 里中文片段的 Jaccard 交集比；图片相似度按各站引用的图片路径算。0.6 以上说明两站内容来源池太小，容易被看出是同一套站，建议扩内容库或按行业/地区再分组抽取。')
[System.IO.File]::WriteAllText($reportPath, $rb.ToString(), (New-Object System.Text.UTF8Encoding($false)))

Write-Host ""
Write-Host ("批量完成：成功 " + $okCount + " 个，失败 " + $failCount + " 个，共 " + $rows.Count + " 个主体。") -ForegroundColor Green
Write-Host ("输出目录：" + $outRoot)
Write-Host ("生成记录：" + $ledgerPath) -ForegroundColor Cyan
Write-Host ("批量报告：" + $reportPath) -ForegroundColor Cyan
if ($failCount -gt 0) { exit 1 }
exit 0
