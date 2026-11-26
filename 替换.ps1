# 替换.ps1 —— 把 Src 模板里的中文括号占位符换成 主体信息.json 里的新主体信息
# 用法：双击 生成站点.bat，或在命令行执行  pwsh -File 替换.ps1
# 输出：发布\<公司简称>\ 目录，Src 模板本身不会被改动
# 生成过程会做四件事：替换占位符、压缩营业执照图、检查残留占位符、检查站内断链

[CmdletBinding()]
param(
    [string]$配置 = "主体信息.json",
    [string]$输出目录 = "发布"
)

$ErrorActionPreference = "Stop"

function Format-Price($v) {
    if ($null -eq $v) { return '' }
    $n = 0.0
    if ([double]::TryParse([string]$v, [ref]$n)) { return ('{0:N0}' -f $n) }
    return [string]$v
}

function To-JsString([string]$s) {
    if ($null -eq $s) { return '' }
    return $s.Replace('\', '\\').Replace('"', '\"').Replace("`r`n", '\n').Replace("`n", '\n').Replace("`r", '\n')
}

function Get-Meta([object]$o, [string]$k, [string]$d) {
    $v = $o.$k
    if ([string]::IsNullOrWhiteSpace([string]$v)) { return $d }
    return [string]$v
}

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
$domain = ([string]$cfg.'站点域名').Trim().TrimEnd('/')

$warnings = New-Object System.Collections.Generic.List[string]

# ---------- 收集键值 ----------
$map = [ordered]@{}
foreach ($p in $cfg.PSObject.Properties) {
    if ($p.Name -in '营业执照图片', '商品包', '主题') { continue }
    $v = [string]$p.Value
    if ($v -match '[【】]') { Fail ("配置项【" + $p.Name + "】的值里含中文方括号，替换后会残留占位符，请去掉。") }
    if ($v -match '[<>]') { Fail ("配置项【" + $p.Name + "】的值里含 < 或 >，会破坏网页结构，请改写。") }
    $map[$p.Name] = $v
}

# 模板里登记的占位符键（模板新增占位符时，在这里补一个）
$knownKeys = @(
    '公司名称', '公司简称', '法定代表人', '客服热线', '投诉邮箱', 'ICP备案号',
    '注册地址', '统一社会信用代码', '登记机关', '成立日期', '注册资本',
    '经营范围', '服务对象', '公安备案号', '站点域名'
)

# ---------- 简单格式体检（只提示，不阻断生成） ----------
$icp = [string]$cfg.'ICP备案号'
if ($icp -notmatch '^[\u4e00-\u9fa5]+ICP备\d+号(-\d+)?$') {
    $warnings.Add("ICP备案号“" + $icp + "”不像常见格式（如 粤ICP备2026033793号-1），请核对备案批复原文。")
}
$phone = [string]$cfg.'客服热线'
if ($phone -notmatch '^[0-9+\-\s]{7,20}$') {
    $warnings.Add("客服热线“" + $phone + "”含非号码字符，tel: 链接可能点不通。")
}
$mail = [string]$cfg.'投诉邮箱'
if ($mail -notmatch '^[^\s@]+@[^\s@]+\.[^\s@]+$') {
    $warnings.Add("投诉邮箱“" + $mail + "”格式可疑，mailto: 链接可能点不通。")
}
if ([string]::IsNullOrWhiteSpace($domain)) {
    $warnings.Add("没有填 站点域名，sitemap.xml 与 robots.txt 里的地址会不完整。")
} elseif ($domain -notmatch '^https?://') {
    $warnings.Add("站点域名“" + $domain + "”缺少 http:// 或 https:// 前缀。")
} elseif ($domain -match 'example\.com') {
    $warnings.Add("站点域名还是示例值（" + $domain + "），上线前请改成真实域名，否则 sitemap/robots 指向错误。")
}

# 模板里用到、但配置里没有的键，先拦下来
$templateFiles = Get-ChildItem -LiteralPath $template -Recurse -File | Where-Object { $_.Extension -in '.html', '.js', '.css', '.txt', '.xml' }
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

# ---------- 主题配色：一套模板换主色 ----------
$themeName = [string]$cfg.'主题'
if ([string]::IsNullOrWhiteSpace($themeName)) { $themeName = '靛蓝' }
$palettes = @{
    '靛蓝' = @('#533afd', '#4434d4', '#2e2b8c', '#665efd', '#b9b9f9')
    '青绿' = @('#0f766e', '#115e59', '#134e4a', '#14b8a6', '#99f6e4')
    '深蓝' = @('#1d4ed8', '#1e40af', '#1e3a8a', '#3b82f6', '#bfdbfe')
    '暖棕' = @('#b45309', '#92400e', '#78350f', '#d97706', '#fde68a')
    '石墨' = @('#334155', '#1e293b', '#0f172a', '#475569', '#cbd5e1')
}
if (-not $palettes.ContainsKey($themeName)) {
    $warnings.Add("主题“" + $themeName + "”不在预设里，已回退为靛蓝。可选：" + (($palettes.Keys) -join '、'))
    $themeName = '靛蓝'
}
$pal = $palettes[$themeName]
$themeCss = ":root{`r`n  --c-primary: " + $pal[0] + ";`r`n  --c-primary-deep: " + $pal[1] + ";`r`n  --c-primary-press: " + $pal[2] + ";`r`n  --c-primary-soft: " + $pal[3] + ";`r`n  --c-primary-subdued: " + $pal[4] + ";`r`n}`r`n"
[System.IO.File]::WriteAllText((Join-Path $target 'css\theme.css'), $themeCss, (New-Object System.Text.UTF8Encoding($false)))

foreach ($f in (Get-ChildItem -LiteralPath $target -Recurse -File -Filter *.html)) {
    $t = [System.IO.File]::ReadAllText($f.FullName)
    if ($t -match 'theme\.css') { continue }
    $rel = 'css/theme.css'
    if ($f.DirectoryName -ne $target) { $rel = '../css/theme.css' }
    $line = "`t`t<link rel=""stylesheet"" type=""text/css"" href=""$rel"">`r`n`t</head>"
    $t = $t.Replace('</head>', $line)
    [System.IO.File]::WriteAllText($f.FullName, $t, (New-Object System.Text.UTF8Encoding($false)))
}

# ---------- 商品页：按商品包生成详情页与列表页 ----------
$packName = [string]$cfg.'商品包'
$goodsStats = ""
if (-not [string]::IsNullOrWhiteSpace($packName)) {
    $packPath = Join-Path (Join-Path $root '内容库\商品') ($packName + '.json')
    if (-not (Test-Path -LiteralPath $packPath)) {
        Fail ("找不到商品包：" + $packPath + "`r`n请检查 主体信息.json 里的 商品包 字段。")
    }
    $pack = (Get-Content -LiteralPath $packPath -Raw -Encoding UTF8) | ConvertFrom-Json
    $items = @($pack.商品)
    if ($items.Count -eq 0) { Fail ("商品包“" + $packName + "”里没有商品。") }

    # 按主体名称派生的种子打乱商品顺序：不同主体排序不同，同一主体每次生成一致
    $seed = 0
    foreach ($ch in $company.ToCharArray()) { $seed = ($seed * 31 + [int]$ch) % 2147483647 }
    $rand = New-Object System.Random([Math]::Abs($seed))
    $shuffled = @($items)
    for ($s = $shuffled.Count - 1; $s -gt 0; $s--) {
        $j = $rand.Next($s + 1)
        $tmp = $shuffled[$s]; $shuffled[$s] = $shuffled[$j]; $shuffled[$j] = $tmp
    }
    $items = $shuffled

    # 按主体再从商品池里取子集：不同公司经营的重点商品不同，避免 50 个站SKU完全一致
    $minKeep = 6
    $maxKeep = [Math]::Min($items.Count, 10)
    if ($maxKeep -lt $minKeep) { $minKeep = $maxKeep }
    $keepCount = $minKeep + $rand.Next($maxKeep - $minKeep + 1)
    $items = @($items | Select-Object -First $keepCount)

    $detailTpl = [System.IO.File]::ReadAllText((Join-Path $root '内容库\模板\商品详情.html'))
    $listTpl = [System.IO.File]::ReadAllText((Join-Path $root '内容库\模板\商品列表.html'))

    # 商品包的栏目文案：服务类套餐会用到“自营服务 / 立即预约”等说法
    $colName = Get-Meta $pack '栏目名' '自营商品'
    $buyText = Get-Meta $pack '下单文案' '立即下单'
    $sideText = Get-Meta $pack '配套按钮文案' '批量采购咨询'
    $deliverText = Get-Meta $pack '履约说明' '发货与售后：全国配送，签收 7 日内可申请退换，企业客户可开增值税发票。'
    $descTitle = Get-Meta $pack '说明标题' '商品说明'
    $specTitle = Get-Meta $pack '规格标题' '规格参数'
    $listTitle = Get-Meta $pack '列表标题' '自营商品'
    $listIntro = Get-Meta $pack '列表简介' '由【公司名称】自营发货，面向企业客户提供通讯与办公设备批量采购，支持对公转账、增值税发票与全国配送。'
    $buyWord = Get-Meta $pack '采购说明' '采购与售后'
    $salesVal = Get-Meta $pack '销售栏目' '通讯设备销售'

    # 生成 js\goods.js：订单页按 ?sku= 读取，不依赖详情页 DOM
    $gb = New-Object System.Text.StringBuilder
    [void]$gb.AppendLine('// 商品与套餐数据：由 内容库\商品 生成，请勿手工修改')
    [void]$gb.AppendLine('const goodsData = [')
    for ($gi = 0; $gi -lt $items.Count; $gi++) {
        $gIt = $items[$gi]
        [void]$gb.AppendLine('    {')
        [void]$gb.AppendLine('        编号: "' + (To-JsString $gIt.编号) + '",')
        [void]$gb.AppendLine('        名称: "' + (To-JsString $gIt.名称) + '",')
        [void]$gb.AppendLine('        品类: "' + (To-JsString $gIt.品类) + '",')
        [void]$gb.AppendLine('        价格: ' + [int]$gIt.价格 + ',')
        [void]$gb.AppendLine('        单位: "' + (To-JsString $gIt.单位) + '",')
        [void]$gb.AppendLine('        图片: "' + (To-JsString $gIt.图片) + '",')
        [void]$gb.AppendLine('        卖点: "' + (To-JsString $gIt.卖点) + '"')
        if ($gi -eq $items.Count - 1) { [void]$gb.AppendLine('    }') } else { [void]$gb.AppendLine('    },') }
    }
    [void]$gb.AppendLine('];')
    [void]$gb.AppendLine('')
    [void]$gb.AppendLine('const packInfo = {')
    [void]$gb.AppendLine('    销售栏目: "' + (To-JsString $salesVal) + '",')
    [void]$gb.AppendLine('    栏目名: "' + (To-JsString $colName) + '",')
    [void]$gb.AppendLine('    下单文案: "' + (To-JsString $buyText) + '",')
    [void]$gb.AppendLine('    说明标题: "' + (To-JsString $descTitle) + '",')
    [void]$gb.AppendLine('    规格标题: "' + (To-JsString $specTitle) + '"')
    [void]$gb.AppendLine('};')
    [void]$gb.AppendLine('')
    [void]$gb.AppendLine('export { goodsData, packInfo };')
    [System.IO.File]::WriteAllText((Join-Path (Join-Path $target 'js') 'goods.js'), $gb.ToString(), (New-Object System.Text.UTF8Encoding($false)))

    $imgSrc = Join-Path (Join-Path $root '内容库\图片库') $packName
    if (Test-Path -LiteralPath $imgSrc) {
        $imgDst = Join-Path $target 'images\goods'
        New-Item -ItemType Directory -Path $imgDst -Force | Out-Null
        Copy-Item -Path (Join-Path $imgSrc '*') -Destination $imgDst -Force
    }

    # 清掉模板里可能残留的静态商品页
    Get-ChildItem -LiteralPath (Join-Path $target 'pages') -File -Filter *.html |
        Where-Object { $_.Name -match '^a\d+\.html$' -or $_.Name -eq 'list.html' } |
        Remove-Item -Force

    function New-GoodsCard([object]$it) {
        return ('<div class="goods_card" data-cat="' + $it.品类 + '"><a href="' + $it.编号 + '.html">' +
                '<div class="thumb"><img src="../images/goods/' + $it.图片 + '" alt="' + $it.名称 + '"></div>' +
                '<div class="body"><h4>' + $it.名称 + '</h4>' +
                '<p class="p">¥' + (Format-Price $it.价格) + '<span>/' + $it.单位 + '</span></p>' +
                '<p class="s">' + $it.卖点 + '</p></div></a></div>')
    }

    $goodsPages = 0
    for ($i = 0; $i -lt $items.Count; $i++) {
        $it = $items[$i]
        $tags = (($it.标签 | ForEach-Object { '<li>' + $_ + '</li>' }) -join '')
        $rows = (($it.参数 | ForEach-Object { '<tr><th>' + $_[0] + '</th><td>' + $_[1] + '</td></tr>' }) -join "`r`n")
        $related = ""
        for ($k = 1; $k -le 3; $k++) { $related += (New-GoodsCard $items[($i + $k) % $items.Count]) }

        $html = $detailTpl
        $html = $html.Replace('{{编号}}', $it.编号).Replace('{{名称}}', $it.名称).Replace('{{品类}}', $it.品类)
        $html = $html.Replace('{{价格}}', (Format-Price $it.价格)).Replace('{{单位}}', $it.单位).Replace('{{图片}}', $it.图片)
        $html = $html.Replace('{{卖点}}', $it.卖点).Replace('{{描述}}', $it.描述)
        $html = $html.Replace('{{标签HTML}}', $tags).Replace('{{参数行HTML}}', $rows).Replace('{{相关HTML}}', $related)
        $html = $html.Replace('{{店铺}}', '【公司简称】自营店')
        $html = $html.Replace('{{栏目名}}', $colName).Replace('{{下单文案}}', $buyText).Replace('{{配套按钮文案}}', $sideText)
        $html = $html.Replace('{{履约说明}}', $deliverText).Replace('{{说明标题}}', $descTitle).Replace('{{规格标题}}', $specTitle)
        [System.IO.File]::WriteAllText((Join-Path (Join-Path $target 'pages') ($it.编号 + '.html')), $html, (New-Object System.Text.UTF8Encoding($false)))
        $goodsPages++
    }

    $cats = @($items | ForEach-Object { $_.品类 } | Sort-Object -Unique)
    $btns = '<button class="active" data-cat="全部">全部</button>'
    foreach ($c in $cats) { $btns += ('<button data-cat="' + $c + '">' + $c + '</button>') }
    $cards = ""
    foreach ($it in $items) { $cards += (New-GoodsCard $it) }
    $listHtml = $listTpl.Replace('{{分类按钮HTML}}', $btns).Replace('{{卡片HTML}}', $cards)
    $listHtml = $listHtml.Replace('{{栏目名}}', $colName).Replace('{{列表标题}}', $listTitle).Replace('{{列表简介}}', $listIntro).Replace('{{采购说明}}', $buyWord)
    [System.IO.File]::WriteAllText((Join-Path (Join-Path $target 'pages') 'list.html'), $listHtml, (New-Object System.Text.UTF8Encoding($false)))

    $goodsStats = ("商品：" + $goodsPages + " 个详情页 + 1 个列表页（包：" + $packName + "，主题：" + $themeName + "）")
}

# ---------- 服务与商户数据：按内容库 + 主体种子生成 js\data.js ----------
$dataStats = ""
$svcDir = Join-Path (Join-Path $root '内容库\服务') $packName
if (-not (Test-Path -LiteralPath $svcDir)) { $svcDir = Join-Path $root '内容库\服务' }
$jobsPoolPath = Join-Path $svcDir '企业咨询.json'
$tradePath = Join-Path $svcDir '交易.json'
$merchPath = Join-Path (Join-Path $root '内容库\商户') ($packName + '.json')
if (-not (Test-Path -LiteralPath $merchPath)) { $merchPath = Join-Path (Join-Path $root '内容库\商户') '通讯与办公设备.json' }

if ((Test-Path -LiteralPath $jobsPoolPath) -and (Test-Path -LiteralPath $merchPath)) {
    $jobsPool = @(((Get-Content -LiteralPath $jobsPoolPath -Raw -Encoding UTF8) | ConvertFrom-Json).条目)
    $merchants = @(((Get-Content -LiteralPath $merchPath -Raw -Encoding UTF8) | ConvertFrom-Json).商户)
    $tradePool = @()
    if (Test-Path -LiteralPath $tradePath) {
        $tradePool = @(((Get-Content -LiteralPath $tradePath -Raw -Encoding UTF8) | ConvertFrom-Json).条目)
    }

    if ($jobsPool.Count -eq 0 -or $merchants.Count -eq 0) {
        $warnings.Add("内容库\服务 或 内容库\商户 为空，data.js 保留模板原内容。")
    } else {
        $baseSeed = 0
        if ($null -ne (Get-Variable -Name seed -ErrorAction SilentlyContinue)) { $baseSeed = $seed }
        if ($baseSeed -eq 0) {
            foreach ($ch in $company.ToCharArray()) { $baseSeed = ($baseSeed * 31 + [int]$ch) % 2147483647 }
        }
        $seed2 = ($baseSeed + 7919) % 2147483647
        $rand2 = New-Object System.Random([Math]::Abs($seed2))

        function Shuffle-Take([object[]]$pool, [int]$take, [System.Random]$rng) {
            $arr = @($pool)
            for ($s = $arr.Count - 1; $s -gt 0; $s--) {
                $j = $rng.Next($s + 1)
                $tmp = $arr[$s]; $arr[$s] = $arr[$j]; $arr[$j] = $tmp
            }
            return @($arr | Select-Object -First ([Math]::Min($take, $arr.Count)))
        }


        $jobs = @(Shuffle-Take $jobsPool 6 $rand2)
        $pubs = @(Shuffle-Take $merchants 6 $rand2)

        $prodItems = @()
        if ($null -ne (Get-Variable -Name items -ErrorAction SilentlyContinue)) { $prodItems = @($items) }

        # 交易条目：有 交易.json 就用内容库；没有就从商品包派生（服务套餐站）
        $tradeSrc = '内容库'
        if ($tradePool.Count -gt 0) {
            $trades = @(Shuffle-Take $tradePool 6 $rand2)
        } elseif ($prodItems.Count -gt 0) {
            $tradeSrc = '商品包派生'
            $pick = @(Shuffle-Take $prodItems ([Math]::Min(6, $prodItems.Count)) $rand2)
            $trades = @()
            foreach ($pi in $pick) {
                $trades += [pscustomobject]@{
                    标题 = [string]$pi.名称
                    价格 = [int]$pi.价格
                    单位 = [string]$pi.单位
                    描述 = [string]$pi.卖点
                    图片 = [string]$pi.图片
                }
            }
        } else {
            $trades = @()
        }

        $prodImgs = @($prodItems | ForEach-Object { [string]$_.图片 })
        if ($prodImgs.Count -eq 0) { $prodImgs = @('job.webp') }

        $now = Get-Date
        $jobsJs = New-Object System.Text.StringBuilder
        for ($i = 0; $i -lt $jobs.Count; $i++) {
            $j = $jobs[$i]; $p = $pubs[$i % $pubs.Count]
            $suf = @('', '-b', '-c')[$i % 3]
            [void]$jobsJs.AppendLine('    {')
            [void]$jobsJs.AppendLine('        id: ' + ($i + 1) + ',')
            [void]$jobsJs.AppendLine('        title: "' + (To-JsString $j.标题) + '",')
            [void]$jobsJs.AppendLine('        salary: "' + (To-JsString $j.价格) + '",')
            [void]$jobsJs.AppendLine('        location: "线上服务 / 全国",')
            [void]$jobsJs.AppendLine('        description: "' + (To-JsString $j.描述) + '",')
            [void]$jobsJs.AppendLine('        requirements: "' + (To-JsString $j.要求) + '",')
            [void]$jobsJs.AppendLine('        company: "【公司简称】",')
            [void]$jobsJs.AppendLine('        images: ["../images/service/consult' + $suf + '.webp"],')
            [void]$jobsJs.AppendLine('        publishDate: "' + $now.AddDays(-3 - $i).ToString('yyyy-M-dd') + '",')
            [void]$jobsJs.AppendLine('        publisher: { id: ' + (101 + $i) + ', name: "' + (To-JsString $p.名称) + '", phone: "登录后可见", avatar: "" }')
            if ($i -eq $jobs.Count - 1) { [void]$jobsJs.AppendLine('    }') } else { [void]$jobsJs.AppendLine('    },') }
        }

        $tradesJs = New-Object System.Text.StringBuilder
        for ($i = 0; $i -lt $trades.Count; $i++) {
            $s = $trades[$i]; $p = $pubs[$i % $pubs.Count]
            $kw = [string]$s.图片
            $img = ''
            foreach ($pi in $prodItems) {
                if ([System.IO.Path]::GetFileNameWithoutExtension([string]$pi.图片) -eq $kw) { $img = [string]$pi.图片; break }
            }
            if (-not $img) { $img = $prodImgs[$i % $prodImgs.Count] }
            [void]$tradesJs.AppendLine('    {')
            [void]$tradesJs.AppendLine('        id: ' + ($i + 1) + ',')
            [void]$tradesJs.AppendLine('        title: "' + (To-JsString $s.标题) + '",')
            [void]$tradesJs.AppendLine('        price: ' + $s.价格 + ',')
            [void]$tradesJs.AppendLine('        condition: "' + (To-JsString $s.单位) + '",')
            [void]$tradesJs.AppendLine('        location: "线上下单 / 全国配送",')
            [void]$tradesJs.AppendLine('        description: "' + (To-JsString $s.描述) + '",')
            [void]$tradesJs.AppendLine('        images: ["../images/goods/' + (To-JsString $img) + '"],')
            [void]$tradesJs.AppendLine('        publishDate: "' + $now.AddDays(-2 - $i).ToString('yyyy-M-dd') + '",')
            [void]$tradesJs.AppendLine('        publisher: { id: ' + (101 + $i) + ', name: "' + (To-JsString $p.名称) + '", phone: "登录后可见", avatar: "" }')
            if ($i -eq $trades.Count - 1) { [void]$tradesJs.AppendLine('    }') } else { [void]$tradesJs.AppendLine('    },') }
        }

        $svcImgSrc = Join-Path (Join-Path $root '内容库\图片库') '服务'
        if (Test-Path -LiteralPath $svcImgSrc) {
            $svcImgDst = Join-Path $target 'images\service'
            New-Item -ItemType Directory -Path $svcImgDst -Force | Out-Null
            Copy-Item -Path (Join-Path $svcImgSrc '*') -Destination $svcImgDst -Force
        }

        $dataPath = Join-Path (Join-Path $target 'js') 'data.js'
        $origData = [System.IO.File]::ReadAllText($dataPath)
        $defaultBlock = [regex]::Match($origData, '(?s)const defaultImages = \{.*?\n\};').Value
        if ([string]::IsNullOrWhiteSpace($defaultBlock)) { $defaultBlock = 'const defaultImages = { job: "", secondHand: "" };' }

        $sb = New-Object System.Text.StringBuilder
        [void]$sb.AppendLine('// 平台演示数据：由 内容库\服务、内容库\商户 按主体种子生成，请勿手工修改')
        [void]$sb.AppendLine('// 主体：【公司名称】')
        [void]$sb.AppendLine('')
        [void]$sb.AppendLine('const jobsData = [')
        [void]$sb.Append($jobsJs.ToString())
        [void]$sb.AppendLine('];')
        [void]$sb.AppendLine('')
        [void]$sb.AppendLine('const secondHandData = [')
        [void]$sb.Append($tradesJs.ToString())
        [void]$sb.AppendLine('];')
        [void]$sb.AppendLine('')
        [void]$sb.AppendLine($defaultBlock)
        [void]$sb.AppendLine('')
        [void]$sb.AppendLine('// 工具函数：获取安全的图片URL')
        [void]$sb.AppendLine('export function getSafeImageUrl(type, originalUrl) {')
        [void]$sb.AppendLine('    if (originalUrl && originalUrl.trim()) {')
        [void]$sb.AppendLine('        return originalUrl;')
        [void]$sb.AppendLine('    }')
        [void]$sb.AppendLine('    return defaultImages[type] || defaultImages.job;')
        [void]$sb.AppendLine('}')
        [void]$sb.AppendLine('')
        [void]$sb.AppendLine('export { jobsData, secondHandData };')
        [System.IO.File]::WriteAllText($dataPath, $sb.ToString(), (New-Object System.Text.UTF8Encoding($false)))

        $dataStats = ("服务：" + $jobs.Count + " 条咨询 + " + $trades.Count + " 条交易（" + $tradeSrc + "），发布方取商户池 " + $pubs.Count + " 家")
    }
}

# ---------- 行业文案：销售栏目名与首页业务段落 ----------
if ($null -ne (Get-Variable -Name pack -ErrorAction SilentlyContinue)) {
    $salesLabel = Get-Meta $pack '销售栏目' '通讯设备销售'
    $colName = Get-Meta $pack '栏目名' '自营商品'
    if ($salesLabel -ne '通讯设备销售') {
        foreach ($f in (Get-ChildItem -LiteralPath $target -Recurse -File | Where-Object { $_.Extension -in '.html', '.js' })) {
            $txt = [System.IO.File]::ReadAllText($f.FullName)
            if ($txt.Contains('通讯设备销售')) {
                $txt = $txt.Replace('通讯设备销售', $salesLabel)
                # 导航改指向自营套餐页，而不是交易信息列表
                $txt = $txt.Replace('href="pages/second-hand-list.html">' + $salesLabel, 'href="pages/list.html">' + $salesLabel)
                $txt = $txt.Replace('href="second-hand-list.html">' + $salesLabel, 'href="list.html">' + $salesLabel)
                $txt = $txt.Replace('进入自营商品', '进入' + $colName)
                [System.IO.File]::WriteAllText($f.FullName, $txt, (New-Object System.Text.UTF8Encoding($false)))
            }
        }
    }
    $heroNew = Get-Meta $pack '首页商品段落' ''
    if (-not [string]::IsNullOrWhiteSpace($heroNew)) {
        $idxPath = Join-Path $target 'index.html'
        $idxTxt = [System.IO.File]::ReadAllText($idxPath)
        $oldHero = '<p>基于在线数据处理与交易处理业务资质（EDI），围绕通讯设备、移动终端、智能家庭消费设备、办公设备及电子用品等商品，提供在线展示、下单、支付、履约的完整电子商务流程，平台留存交易处理记录。</p>'
        if ($idxTxt.Contains($oldHero)) {
            $idxTxt = $idxTxt.Replace($oldHero, '<p>' + $heroNew + '</p>')
            [System.IO.File]::WriteAllText($idxPath, $idxTxt, (New-Object System.Text.UTF8Encoding($false)))
        }
    }

    # 页面里的栏目类模板变量（非商品模板）
    $tokenMap = @{
        '{{栏目名}}'   = $colName
        '{{销售栏目}}' = $salesLabel
        '{{列表标题}}' = (Get-Meta $pack '列表标题' ($colName + '列表'))
        '{{列表简介}}' = (Get-Meta $pack '列表简介' ('平台在售的' + $colName + '，支持在线下单与履约。'))
    }
    foreach ($f in (Get-ChildItem -LiteralPath $target -Recurse -File -Filter *.html)) {
        $txt = [System.IO.File]::ReadAllText($f.FullName)
        if ($txt.Contains('{{')) {
            foreach ($k in $tokenMap.Keys) { $txt = $txt.Replace($k, [string]$tokenMap[$k]) }
            [System.IO.File]::WriteAllText($f.FullName, $txt, (New-Object System.Text.UTF8Encoding($false)))
        }
    }
}

# ---------- 站点地图：按实际页面生成 ----------
$sitemap = New-Object System.Text.StringBuilder
[void]$sitemap.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
[void]$sitemap.AppendLine('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">')
foreach ($f in (Get-ChildItem -LiteralPath $target -Recurse -File -Filter *.html)) {
    if ($f.Name -eq '404.html') { continue }
    $rel = $f.FullName.Substring($target.Length).Replace('\', '/')
    $pri = '0.6'
    if ($rel -eq '/index.html') { $pri = '1.0' }
    elseif ($rel -match '/(platform|job-list|second-hand-list|list)\.html$') { $pri = '0.8' }
    elseif ($rel -match '/a\d+\.html$') { $pri = '0.5' }
    [void]$sitemap.AppendLine("  <url><loc>【站点域名】$rel</loc><priority>$pri</priority></url>")
}
[void]$sitemap.AppendLine('</urlset>')
[System.IO.File]::WriteAllText((Join-Path $target 'sitemap.xml'), $sitemap.ToString(), (New-Object System.Text.UTF8Encoding($false)))

# ---------- 执行替换 ----------
$textFiles = Get-ChildItem -LiteralPath $target -Recurse -File | Where-Object { $_.Extension -in '.html', '.js', '.css', '.txt', '.xml' }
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

# ---------- 营业执照图片（超过 400 KB 自动压缩到约 1400px 宽） ----------
$outImg = Join-Path $target "images\business-license.jpg"
$licenseNote = ""
if (-not [string]::IsNullOrWhiteSpace($licenseRel)) {
    $licensePath = if ([System.IO.Path]::IsPathRooted($licenseRel)) { $licenseRel } else { Join-Path $root $licenseRel }
    if (Test-Path -LiteralPath $licensePath) {
        $srcSize = (Get-Item -LiteralPath $licensePath).Length
        $ff = Get-Command ffmpeg -ErrorAction SilentlyContinue
        if ($ff -and $srcSize -gt 400KB) {
            $tmpImg = Join-Path ([System.IO.Path]::GetTempPath()) ("license_" + [System.Guid]::NewGuid().ToString("N") + ".jpg")
            & $ff.Source -y -i $licensePath -vf "scale=1400:-2" -q:v 4 -frames:v 1 $tmpImg 2>$null | Out-Null
            if (Test-Path -LiteralPath $tmpImg) {
                Move-Item -LiteralPath $tmpImg -Destination $outImg -Force
                $licenseNote = ("营业执照图已压缩：" + [Math]::Round($srcSize / 1KB) + " KB -> " + [Math]::Round((Get-Item $outImg).Length / 1KB) + " KB")
            } else {
                Copy-Item -LiteralPath $licensePath -Destination $outImg -Force
                $licenseNote = "营业执照图压缩失败，按原图复制"
            }
        } else {
            Copy-Item -LiteralPath $licensePath -Destination $outImg -Force
            $licenseNote = ("营业执照图：" + [Math]::Round($srcSize / 1KB) + " KB")
        }
    } else {
        Write-Host ("提示：没找到营业执照图片 " + $licensePath + "，输出目录里保留的是占位图。") -ForegroundColor Yellow
        $licenseNote = "营业执照图缺失，保留占位图"
    }
}

# ---------- 检查残留占位符（只看登记过的键） ----------
$leftTokens = New-Object System.Collections.Generic.List[string]
foreach ($f in $textFiles) {
    $t2 = [System.IO.File]::ReadAllText($f.FullName)
    if ($t2.Contains('{{')) {
        $leftTokens.Add($f.FullName.Substring($target.Length).TrimStart('\') + "  ->  未替换的模板变量 {{…}}")
    }
    foreach ($k in $knownKeys) {
        if (([regex]::Matches($t2, [regex]::Escape("【" + $k + "】"))).Count -gt 0) {
            $leftTokens.Add($f.FullName.Substring($target.Length).TrimStart('\') + "  ->  【" + $k + "】")
        }
    }
}

# ---------- 检查源站残留商户（整站扫描，命中即失败） ----------
$sourceNames = @('壹贰叁肆伍（吉林省）企业管理有限公司', '吉林省元禾科技有限公司', '吉林省云隐科技有限公司', '长春铂弘商务服务有限公司', '壹贰叁肆伍')
$residue = New-Object System.Collections.Generic.List[string]
foreach ($f in (Get-ChildItem -LiteralPath $target -Recurse -File | Where-Object { $_.Extension -in '.html', '.js' })) {
    $c = [System.IO.File]::ReadAllText($f.FullName)
    foreach ($bad in $sourceNames) {
        if ($c.Contains($bad)) {
            $residue.Add($f.FullName.Substring($target.Length).TrimStart('\') + "  ->  " + $bad)
            break
        }
    }
}

# ---------- 检查 js 模块引用是否存在 ----------
$missingJs = New-Object System.Collections.Generic.List[string]
foreach ($f in (Get-ChildItem -LiteralPath $target -Recurse -File -Filter *.js)) {
    $jst = [System.IO.File]::ReadAllText($f.FullName)
    foreach ($m in [regex]::Matches($jst, "from\s+'\./([A-Za-z0-9_.-]+\.js)'")) {
        $dep = Join-Path $f.DirectoryName $m.Groups[1].Value
        if (-not (Test-Path -LiteralPath $dep)) { $missingJs.Add($f.Name + "  ->  " + $m.Groups[1].Value) }
    }
}

# ---------- 检查站内断链（href / src / CSS url()） ----------
$broken = New-Object System.Collections.Generic.List[string]
function Test-LocalRef([string]$baseDir, [string]$ref) {
    if ([string]::IsNullOrWhiteSpace($ref)) { return $true }
    if ($ref -match '^(?:[a-zA-Z][a-zA-Z0-9+.-]*:|//)') { return $true }   # http / https / mailto / tel / data
    if ($ref.StartsWith('#')) { return $true }
    $clean = ($ref -split '#')[0]
    $clean = ($clean -split '\?')[0]
    if ([string]::IsNullOrWhiteSpace($clean)) { return $true }
    $clean = [System.Uri]::UnescapeDataString($clean)
    if ($clean.StartsWith('/')) { $full = Join-Path $target $clean.TrimStart('/') }
    else { $full = [System.IO.Path]::GetFullPath((Join-Path $baseDir $clean)) }
    return (Test-Path -LiteralPath $full)
}

foreach ($f in (Get-ChildItem -LiteralPath $target -Recurse -File | Where-Object { $_.Extension -eq '.html' })) {
    $html = [System.IO.File]::ReadAllText($f.FullName)
    $base = $f.DirectoryName
    foreach ($m in [regex]::Matches($html, '(?:href|src)=[""'']([^""'']+)["'']')) {
        $ref = $m.Groups[1].Value
        if (-not (Test-LocalRef $base $ref)) {
            $broken.Add($f.FullName.Substring($target.Length).TrimStart('\') + "  ->  " + $ref)
        }
    }
}
foreach ($f in (Get-ChildItem -LiteralPath $target -Recurse -File | Where-Object { $_.Extension -eq '.css' })) {
    $css = [System.IO.File]::ReadAllText($f.FullName)
    foreach ($m in [regex]::Matches($css, 'url\(([^)]+)\)')) {
        $ref = $m.Groups[1].Value.Trim(' ', '"', '''')
        if (-not (Test-LocalRef $f.DirectoryName $ref)) {
            $broken.Add($f.FullName.Substring($target.Length).TrimStart('\') + "  ->  " + $ref)
        }
    }
}

# ---------- 汇总 ----------
$pageCount = (Get-ChildItem -LiteralPath $target -Recurse -File -Filter *.html).Count
$totalKB = [Math]::Round(((Get-ChildItem -LiteralPath $target -Recurse -File | Measure-Object Length -Sum).Sum) / 1KB)
Write-Host ""
Write-Host "生成完成" -ForegroundColor Green
Write-Host ("输出目录：" + $target)
Write-Host ("主体：" + $company + "（" + $short + "）")
Write-Host ("页面：" + $pageCount + " 个（含 404），改动文件：" + $filesChanged + " 个，整站约 " + $totalKB + " KB")
if ($goodsStats) { Write-Host ("  " + $goodsStats) }
if ($dataStats) { Write-Host ("  " + $dataStats) }
Write-Host "替换统计："
foreach ($k in $map.Keys) {
    $n = 0
    if ($counts.ContainsKey($k)) { $n = $counts[$k] }
    Write-Host ("  " + $k.PadRight(8, ' ') + " " + $n + " 处")
}
if ($licenseNote) { Write-Host ("  " + $licenseNote) }
Write-Host ""
Write-Host "本地预览：双击 启动网站.bat（会自动指向 发布 里最新的目录）" -ForegroundColor Cyan

if ($warnings.Count -gt 0) {
    Write-Host ""
    Write-Host "需要留意：" -ForegroundColor Yellow
    foreach ($w in $warnings) { Write-Host ("  " + $w) -ForegroundColor Yellow }
}

if ($leftTokens.Count -gt 0) {
    Write-Host ""
    Write-Host ("失败：还有 " + $leftTokens.Count + " 处占位符没有对应配置，生成结果不完整：") -ForegroundColor Red
    foreach ($s in $leftTokens) { Write-Host ("  " + $s) -ForegroundColor Red }
    Write-Host "请在 主体信息.json 里补齐这些键后重新运行。" -ForegroundColor Red
    exit 1
}

if ($broken.Count -gt 0) {
    Write-Host ""
    Write-Host ("失败：发现 " + $broken.Count + " 处站内断链：") -ForegroundColor Red
    foreach ($b in $broken) { Write-Host ("  " + $b) -ForegroundColor Red }
    Write-Host "请修好 Src 里的引用后重新生成。" -ForegroundColor Red
    exit 1
}

if ($residue.Count -gt 0) {
    Write-Host ""
    Write-Host ("失败：站点里仍有源站示例商户 " + $residue.Count + " 处：") -ForegroundColor Red
    foreach ($r in $residue) { Write-Host ("  " + $r) -ForegroundColor Red }
    Write-Host "请检查 Src 页面模板与 内容库\商户 后重新生成。" -ForegroundColor Red
    exit 1
}

if ($missingJs.Count -gt 0) {
    Write-Host ""
    Write-Host ("失败：脚本站内引用缺失 " + $missingJs.Count + " 处：") -ForegroundColor Red
    foreach ($m in $missingJs) { Write-Host ("  " + $m) -ForegroundColor Red }
    exit 1
}

Write-Host ""
Write-Host "校验通过：无残留占位符，无源站商户残留，无断链，脚本引用完整。" -ForegroundColor Green
exit 0
