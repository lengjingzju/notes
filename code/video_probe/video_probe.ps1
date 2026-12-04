#==============================================================================
# 视频信息探测脚本 (PowerShell / Windows 10/11)
# ------------------------------------------------------------------------------
# 功能：
#   递归扫描指定目录，用 ffprobe 探测所有视频文件的编码信息，
#   在输出目录生成一份清单：
#     <目录名>_video_info.csv    视频清单（Tab 分隔，编码由配置区 $script:FileEncode 决定，默认 ANSI/GB18030）
#
# 用法：
#   powershell -ExecutionPolicy Bypass -File video_probe.ps1 <探测目录> [输出目录]
#   或直接把文件夹拖到 run_video_probe.bat 上
#
#   输出目录不指定 -> 在【探测目录的父目录】下输出
#                     例: E:\1118        -> E:\1118_video_info.csv
#   输出目录指定   -> 直接在指定目录内输出
#                     例: E:\1118 E:\out -> E:\out\1118_video_info.csv
#
# 依赖：ffprobe（ffmpeg 套件，需在 PATH 中或与脚本同目录）
#==============================================================================

#==============================================================================
# 配置区
#==============================================================================
# ------------------------------------------------------------------------------
# CSV 文件编码
#   0 = ANSI (GB18030)  【默认】国标汉字编码，简体中文 Windows 的 Excel
#                        双击 .csv 即可正常显示，无需导入向导。
#                        特意不用旧 GBK(代码页 936)：GB18030(代码页 54936) 是
#                        GBK 的严格超集，额外支持生僻字（㐈）、欧元符号（€）、
#                        半角片假名、emoji（🎬）等，GBK 遇这些字符会转换失败。
#                        【自动回退】转换失败时（极少见）会自动改用
#                        UTF-8 无 BOM 重写一次：清单照常产出、不中断、
#                        文件名一字不改（绝不静默替换成 '?'），
#                        并在汇总里标明本份清单的实际编码。
#                        注意：在英文 / 日文 Windows 上，Excel 仍会按当地 ANSI
#                        解码，那种环境请用 1 或 2。
#
#   1 = UTF-8 无 BOM    记事本 / VS Code / LibreOffice 均正常；
#                        Excel 双击 .csv 会乱码（Excel 按系统 ANSI 解码），
#                        需用「数据 -> 从文本/CSV -> 编码选 Unicode (UTF-8)」导入
#
#   2 = UTF-8 with BOM  同上，Excel 双击同样乱码（Excel 打开 .csv 时不识别
#                        BOM，还会把 BOM 三字节当成首个单元格的内容）
$script:FileEncode = 0

# 视频扩展名白名单：只探测这些后缀，其余文件直接忽略
$script:VideoExts = @(
    '.mp4', '.mkv', '.avi', '.mov', '.wmv', '.flv', '.webm', '.m4v',
    '.ts', '.mts', '.m2ts', '.rm', '.rmvb', '.vob', '.mpg', '.mpeg',
    '.3gp', '.f4v', '.asf', '.ogv', '.divx'
)

# 是否打印每个文件的探测结果（关掉更安静，出错仍会提示）
$script:VerboseProbe = $false

#==============================================================================
# 控制台颜色输出（风格与 video_convert.ps1 保持一致）
#==============================================================================
function Write-Info  { param([string]$Msg) Write-Host '[信息] ' -ForegroundColor Blue   -NoNewline; Write-Host $Msg }
function Write-Ok    { param([string]$Msg) Write-Host '[完成] ' -ForegroundColor Green  -NoNewline; Write-Host $Msg }
function Write-Warn2 { param([string]$Msg) Write-Host '[警告] ' -ForegroundColor Yellow -NoNewline; Write-Host $Msg }
function Write-Err2  { param([string]$Msg) Write-Host '[错误] ' -ForegroundColor Red    -NoNewline; Write-Host $Msg }

#==============================================================================
# 显示帮助
#==============================================================================
function Show-Help {
    Write-Host @'
用法: video_probe.ps1 <探测目录> [输出目录]

参数:
  探测目录    必填。要递归扫描的目录
  输出目录    可选。不指定时输出到【探测目录的父目录】

输出文件（文件名以探测目录名开头）:
  <目录名>_video_info.csv
      Tab 分隔，编码由脚本配置区 $script:FileEncode 决定
      （默认 0 = ANSI/GB18030，简体中文 Windows 的 Excel 可直接双击打开；
        遇无法编码的字符会自动回退为 UTF-8 无 BOM，清单仍完整产出）
      列: 编码类型 帧宽 帧高 帧率(fps) 时长(hh:mm:ss) 码率(kbps) 大小(MB) 文件名 所在路径
      「所在路径」是文件所在的目录，不含文件名

编码开关:
  打开脚本，改配置区的 $script:FileEncode：
      0 = ANSI/GB18030（默认）   1 = UTF-8 无 BOM   2 = UTF-8-BOM
  选 0 时若遇无法编码的字符，会自动回退为 UTF-8 无 BOM

依赖: ffprobe 需在 PATH 中，或与本脚本同目录

示例:
  powershell -ExecutionPolicy Bypass -File video_probe.ps1 E:\1118
  powershell -ExecutionPolicy Bypass -File video_probe.ps1 E:\1118 E:\out
'@
}

#==============================================================================
# 格式化工具函数
#==============================================================================

# 秒数 -> hh:mm:ss（超过 24 小时自然进位，不按天截断，监控/纪录片不会被算错）
function Format-Duration {
    param([double]$Seconds)
    if ([double]::IsNaN($Seconds) -or $Seconds -lt 0) { $Seconds = 0 }
    $total = [int64][math]::Floor($Seconds)
    $h = [int64]($total / 3600)
    $m = [int64](($total % 3600) / 60)
    $s = [int64]($total % 60)
    return ('{0:d2}:{1:d2}:{2:d2}' -f $h, $m, $s)
}

# 帧率分数 -> 两位小数
# ffprobe 的 r_frame_rate 形如 "30000/1001"、"25/1"，异常时会出现 "0/0"
function Format-Fps {
    param([string]$Rate)
    if ([string]::IsNullOrWhiteSpace($Rate)) { return '0.00' }
    $parts = $Rate.Split('/')
    if ($parts.Length -ne 2) { return '0.00' }
    $num = 0.0; $den = 0.0
    if (-not [double]::TryParse($parts[0], [ref]$num)) { return '0.00' }
    if (-not [double]::TryParse($parts[1], [ref]$den)) { return '0.00' }
    if ($den -eq 0) { return '0.00' }
    return ([math]::Round($num / $den, 2)).ToString('0.00', [System.Globalization.CultureInfo]::InvariantCulture)
}

# 字节 -> MB，保留两位小数（1 MB = 1048576 字节）
function Format-MB {
    param([int64]$Bytes)
    if ($Bytes -lt 0) { $Bytes = 0 }
    $v = [math]::Round($Bytes / 1048576.0, 2)
    return $v.ToString('0.00', [System.Globalization.CultureInfo]::InvariantCulture)
}

# 清洗 CSV 字段：Tab 与换行会撑歪列，替换成空格
function Clean-CsvField {
    param([string]$Text)
    if ($null -eq $Text) { return '' }
    return $Text -replace "[`t`r`n]", ' '
}

#==============================================================================
# 解析 CSV 编码配置 -> 返回 [System.Text.Encoding]
#   0 = ANSI (GB18030)   1 = UTF-8 无 BOM   2 = UTF-8 with BOM
#   -Fallback 开关：ANSI 转换失败后强制按 UTF-8 无 BOM 返回
#   非法值 / 空值 -> 警告并回落 0（默认 ANSI），不中断扫描
#==============================================================================
function Resolve-Encoding {
    param([switch]$Fallback)   # $true = 强制按 UTF-8 无 BOM 返回（ANSI 转换失败后的回退）

    if ($Fallback) {
        $script:EncMode = '1'
        return (New-Object System.Text.UTF8Encoding($false))
    }

    $raw = [string]$script:FileEncode
    $mode = $raw.Trim()

    # 配置区被误改成空 / 非数字 -> 明确告警，不再静默当 0 用
    if ([string]::IsNullOrWhiteSpace($mode)) {
        Write-Warn2 '配置区 $script:FileEncode 为空，已回落为 0 (ANSI/GB18030)'
        Write-Warn2 '若你已修改配置却仍见此提示，多半是「正在运行的 .ps1 不是你编辑的那个文件」'
        $script:EncMode = '0'
        return [System.Text.Encoding]::GetEncoding(
            54936,
            [System.Text.EncoderExceptionFallback]::new(),
            [System.Text.DecoderExceptionFallback]::new())
    }

    if ($mode -ne '0' -and $mode -ne '1' -and $mode -ne '2') {
        Write-Warn2 ('配置区 $script:FileEncode 非法值 [' + $raw + ']，已回落为 0 (ANSI/GB18030)')
        $mode = '0'
    }

    $script:EncMode = $mode

    switch ($mode) {
        '0' {
            # 代码页 54936 = GB18030（GBK/936 的超集，额外支持生僻字、€、emoji 等）。
            # 这里【写死 54936】而不是用 [Text.Encoding]::Default.CodePage：
            # 那个取的是系统区域设置，在英文 / 日文 Windows 上不是 GB18030，
            # 会让中文静默变成 '?'。GB18030 是国标强制标准，Win2000 起自带。
            $cp = 54936
            # EncoderExceptionFallback：遇到无法编码的字符直接抛异常，
            # 交给调用方回退 UTF-8 无 BOM，而不是静默替换成 '?' 让文件名被悄悄啃掉
            return [System.Text.Encoding]::GetEncoding(
                $cp,
                [System.Text.EncoderExceptionFallback]::new(),
                [System.Text.DecoderExceptionFallback]::new())
        }

        '1' { return (New-Object System.Text.UTF8Encoding($false)) }

        '2' { return (New-Object System.Text.UTF8Encoding($true)) }   # $true = 写 BOM
    }

    # 兜底：ANSI/GB18030
    return [System.Text.Encoding]::GetEncoding(
        54936,
        [System.Text.EncoderExceptionFallback]::new(),
        [System.Text.DecoderExceptionFallback]::new())
}

#==============================================================================
# 定位 ffprobe：先找 PATH，再找脚本同目录
#==============================================================================
function Get-FfprobePath {
    $cmd = Get-Command -Name 'ffprobe.exe' -All -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    $cmd = Get-Command -Name 'ffprobe' -All -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($cmd) { return $cmd.Source }
    # 退回脚本同目录（方便把 ffprobe.exe 和脚本放一起分发）
    $side = Join-Path $PSScriptRoot 'ffprobe.exe'
    if (Test-Path -LiteralPath $side) { return $side }
    return $null
}

#==============================================================================
# 探测单个文件
#   返回 hashtable: Codec Width Height Fps Duration BitRate Bytes Ok
#   失败时 Ok=$false，但 Bytes 仍有效
#==============================================================================
function Get-VideoInfo {
    param([string]$Path)

    # 文件大小无论如何都取（失败时也要能显示大小）
    $bytes = [int64]0
    try {
        $bytes = (Get-Item -LiteralPath $Path -Force).Length
    } catch { $bytes = 0 }

    $json = & $script:Ffprobe -v error -show_format -show_streams -of json $Path 2>$null
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace(($json -join ''))) {
        return @{ Codec='unknown'; Width=0; Height=0; Fps='0/0'; Duration=0; BitRate=0; Bytes=$bytes; Ok=$false }
    }
    try {
        $data = $json -join "`n" | ConvertFrom-Json
    } catch {
        return @{ Codec='unknown'; Width=0; Height=0; Fps='0/0'; Duration=0; BitRate=0; Bytes=$bytes; Ok=$false }
    }

    # 取第一个 codec_type=video 的流（不能盲取 [0]：首流可能是数据/附件流）
    $v = $null
    foreach ($s in $data.streams) {
        if ($s.codec_type -eq 'video') { $v = $s; break }
    }
    if ($null -eq $v) {
        return @{ Codec='unknown'; Width=0; Height=0; Fps='0/0'; Duration=0; BitRate=0; Bytes=$bytes; Ok=$false }
    }

    # 时长：流里没有就取容器
    $dur = 0.0
    if ($v.duration) { [double]::TryParse([string]$v.duration, [ref]$dur) | Out-Null }
    if ($dur -le 0 -and $data.format.duration) {
        [double]::TryParse([string]$data.format.duration, [ref]$dur) | Out-Null
    }

    # 码率：容器没有就用 大小*8/时长 兜底
    $br = [int64]0
    if ($data.format.bit_rate) {
        [int64]::TryParse([string]$data.format.bit_rate, [ref]$br) | Out-Null
    }
    if ($br -le 0 -and $dur -gt 0 -and $bytes -gt 0) {
        $br = [int64]($bytes * 8 / $dur)
    }

    $codec = [string]$v.codec_name
    if ([string]::IsNullOrWhiteSpace($codec)) { $codec = 'unknown' }

    return @{
        Codec    = $codec
        Width    = [int]($v.width)
        Height   = [int]($v.height)
        Fps      = [string]$v.r_frame_rate
        Duration = $dur
        BitRate  = $br
        Bytes    = $bytes
        Ok       = $true
    }
}

#==============================================================================
# 主流程
#==============================================================================
function Invoke-Main {
    param([string[]]$ArgList)

    # ---------------- 参数解析 ----------------
    # 注意：$args 在 function 内部指的是「本函数的参数」，
    # 所以脚本入口必须显式把顶层 $args 传进来（见文件末尾），
    # 否则这里永远拿到空数组 -> 一直打印帮助并退出。
    if ($ArgList.Count -ge 1 -and ($ArgList[0] -eq '-h' -or $ArgList[0] -eq '--help')) {
        Show-Help
        return 0
    }
    if ($ArgList.Count -lt 1 -or [string]::IsNullOrWhiteSpace($ArgList[0])) {
        Show-Help
        return 1
    }

    $scanDir = $ArgList[0]
    $outDir  = if ($ArgList.Count -ge 2) { $ArgList[1] } else { '' }

    if (-not (Test-Path -LiteralPath $scanDir -PathType Container)) {
        Write-Err2 "探测目录不存在或不是目录: $scanDir"
        return 1
    }

    # 转绝对路径，CSV 里记录的「所在路径」才有意义
    try {
        $scanDir = (Get-Item -LiteralPath $scanDir).FullName
    } catch {
        Write-Err2 "无法解析探测目录: $scanDir"
        return 1
    }

    # 规范化：去掉末尾反斜杠，但盘符根 "E:\" 必须保留
    #   （TrimEnd 会把 "E:\" 变成 "E:"，而 "E:" 在 .NET 里指该盘当前目录，不是盘根）
    # 注意：这里【不用 Split-Path】。它在某些 PS 宿主（ISE、旧版、被 profile 改写
    # 过默认参数集的环境）下会抛 AmbiguousParameterSet，改用 DirectoryInfo 属性取值。
    $scanIsDriveRoot = $false
    if ($scanDir.EndsWith('\') -and $scanDir.Length -eq 3 -and $scanDir[1] -eq ':') {
        # 形如 "E:\" —— 盘符根，保留反斜杠
        $scanIsDriveRoot = $true
    } else {
        $scanDir = $scanDir.TrimEnd('\')
    }

    $dirObj = New-Object System.IO.DirectoryInfo($scanDir)
    # DirectoryInfo.Name 对盘符根返回 "E:\"，对普通目录返回末段名称
    $dirName = $dirObj.Name.TrimEnd('\')
    if ([string]::IsNullOrWhiteSpace($dirName)) { $dirName = 'root' }

    # 输出目录未指定 -> 探测目录的父目录；盘符根没有父目录，就在盘根自己输出
    if ([string]::IsNullOrWhiteSpace($outDir)) {
        if ($scanIsDriveRoot) {
            $outDir = $scanDir
        } else {
            $parent = $dirObj.Parent
            if ($null -eq $parent) {
                $outDir = $scanDir
            } else {
                $outDir = $parent.FullName.TrimEnd('\')
                if ($outDir -eq '') { $outDir = $parent.FullName }
            }
        }
    }

    # 输出目录若已存在（盘根 E:\ 必然存在），绝对不要再创建：
    # New-Item -Force 对已存在的盘根在部分盘符（可移动盘/网络盘/当前目录不在该盘）
    # 会直接抛错，而目录本来就在这儿，这一步毫无必要。
    # 改用 .NET 静态方法：不经过 cmdlet 参数绑定，也不会有 ParameterSet 问题。
    if ([System.IO.Directory]::Exists($outDir)) {
        # 已存在，直接用；仅规范化为完整路径（盘根 $outDir 为 "E:\" 时保持原样）
        try { $outDir = (New-Object System.IO.DirectoryInfo($outDir)).FullName } catch { }
    } else {
        try {
            [System.IO.Directory]::CreateDirectory($outDir) | Out-Null
            $outDir = (New-Object System.IO.DirectoryInfo($outDir)).FullName
        } catch {
            Write-Warn ("无法创建输出目录 [" + $outDir + "]，改为输出到探测目录内: " + $scanDir)
            $outDir = $scanDir
        }
    }
    if (-not [System.IO.Directory]::Exists($outDir)) {
        Write-Err2 ("输出目录不可用: " + $outDir)
        return 1
    }

    # 盘符根做输出目录时，冒号不能进文件名，去掉后当名字用
    $fileBase = $dirName
    if ($scanIsDriveRoot) { $fileBase = $dirName -replace '[:\\]', '' }
    if ([string]::IsNullOrWhiteSpace($fileBase)) { $fileBase = 'root' }
    $csvFile = Join-Path $outDir ($fileBase + '_video_info.csv')

    # ---------------- 依赖检查 ----------------
    $script:Ffprobe = Get-FfprobePath
    if (-not $script:Ffprobe) {
        Write-Err2 '未找到 ffprobe。请安装 ffmpeg 并确保 ffprobe 在 PATH 中，或把 ffprobe.exe 放到本脚本同目录'
        return 1
    }

    $enc = Resolve-Encoding
    $encName = $enc.EncodingName
    $hasBom  = ($enc.GetPreamble().Length -gt 0)
    if ($encName -like '*GB18030*') {
        $encLabel = 'ANSI / GB18030 (0)'
    } elseif ($hasBom) {
        $encLabel = 'UTF-8 with BOM (2)'
    } else {
        $encLabel = 'UTF-8 无 BOM (1)'
    }

    Write-Host '=============================================='
    Write-Info  '视频信息探测'
    Write-Info  ("探测目录: " + $scanDir)
    Write-Info  ("输出目录: " + $outDir)
    Write-Info  ("ffprobe : " + $script:Ffprobe)
    Write-Info  ('编码设置: ' + $encLabel)
    Write-Host '=============================================='

    # ---------------- 收集视频文件 ----------------
    # 先拿全部文件再按扩展名筛：白名单判断交给哈希集合，避免 -Include 的坑
    $extSet = @{}
    foreach ($e in $script:VideoExts) { $extSet[$e.ToLowerInvariant()] = $true }

    $allFiles = @(Get-ChildItem -LiteralPath $scanDir -Recurse -File -Force -ErrorAction SilentlyContinue)
    $videos = @()
    foreach ($f in $allFiles) {
        if ($extSet.ContainsKey($f.Extension.ToLowerInvariant())) { $videos += $f }
    }
    # 按完整路径排序，保证多次运行结果可比对
    $videos = $videos | Sort-Object -Property FullName

    $total = $allFiles.Count
    $videoCnt = 0
    $failCnt  = 0

    # ---------------- 写 CSV ----------------
    # 先写内存，最后一次性落盘，中途出错不留半成品
    $lines = New-Object System.Collections.Generic.List[string]

    # sep= 指令：Excel / LibreOffice 据此定分隔符，避免它们按区域设置的逗号拆分
    $lines.Add('sep=' + "`t") | Out-Null
    # 表头
    $lines.Add('编码类型' + "`t" + '帧宽' + "`t" + '帧高' + "`t" + '帧率(fps)' + "`t" +
        '时长(hh:mm:ss)' + "`t" + '码率(kbps)' + "`t" + '大小(MB)' + "`t" +
        '文件名' + "`t" + '所在路径') | Out-Null

    foreach ($f in $videos) {
        $videoCnt++
        $info = Get-VideoInfo -Path $f.FullName
        $fps = Format-Fps $info.Fps
        $dur = Format-Duration ([double]$info.Duration)
        $mb  = Format-MB ([int64]$info.Bytes)

        if (-not $info.Ok) {
            $failCnt++
            Write-Warn2 ('探测失败: ' + $f.Name + '  (' + $mb + ' MB)')
            # 失败也留一行，编码类型记 unknown，方便回头排查
            $lines.Add(('unknown' + "`t0`t0`t0.00`t00:00:00`t0`t" + $mb + "`t" +
                (Clean-CsvField $f.Name) + "`t" + (Clean-CsvField $f.DirectoryName))) | Out-Null
            continue
        }

        $br = [int64]$info.BitRate
        if ($br -lt 0) { $br = 0 }
        $lines.Add(($info.Codec + "`t" + $info.Width + "`t" + $info.Height + "`t" +
            $fps + "`t" + $dur + "`t" + $br + "`t" + $mb + "`t" +
            (Clean-CsvField $f.Name) + "`t" + (Clean-CsvField $f.DirectoryName))) | Out-Null

        if ($script:VerboseProbe) {
            Write-Info ('  ' + $f.Name + ' -> ' + $info.Codec + ' ' +
                $info.Width + 'x' + $info.Height + ' ' + $fps + 'fps ' +
                $dur + ' ' + $br + 'kbps ' + $mb + 'MB')
        }
    }

    # ---------------- 落盘 ----------------
    # 编码只由配置区 $script:FileEncode 决定
    # （0=ANSI/GB18030 默认 / 1=UTF-8 无 BOM / 2=UTF-8-BOM）
    # 注意：$enc 已在上面横幅之前解析好，这里【不要】再调一次 Resolve-Encoding，
    # 否则横幅显示与实际写入可能不是同一个编码对象。
    $body = ($lines -join "`r`n") + "`r`n"
    $usedFallback = $false

    try {
        [System.IO.File]::WriteAllText($csvFile, $body, $enc)
    } catch {
        if ($script:EncMode -eq '0') {
            # GB18030 也无法编码的字符（极少见）会走到这里
            # -> 自动回退 UTF-8 无 BOM 重写一次，清单照常产出，不中断、文件名不替换
            Write-Warn2 ('GB18030 转换失败：文件名含 GB18030 也无法表示的字符（极少见）')
            Write-Warn2 ('已自动回退为 UTF-8 无 BOM 重新写入，清单内容完整、文件名未做替换')

            try {
                $enc = Resolve-Encoding -Fallback
                # 在清单末尾留一行可见标记，避免文件被转手后看不出实际编码
                $note = "`r`n" + '# 注：本清单原请求 GB18030，因文件名含 GB18030 无法编码的字符，已自动改以 UTF-8 无 BOM 写出；内容完整，文件名未做任何替换。' + "`r`n"
                [System.IO.File]::WriteAllText($csvFile, $body + $note, $enc)
                $usedFallback = $true
            } catch {
                # 回退写入理论上不会失败；真失败说明是磁盘 / 权限 / 路径问题
                Write-Err2 ('回退 UTF-8 无 BOM 写入仍失败: ' + $csvFile + '  ' + $_.Exception.Message)
                return 1
            }
        } else {
            Write-Err2 ('写入清单失败: ' + $csvFile + '  ' + $_.Exception.Message)
            return 1
        }
    }

    # ---------------- 结果汇总 ----------------
    Write-Host ''
    Write-Host '=============================================='
    Write-Ok   '扫描完成'
    Write-Info ("扫描文件: " + $total)
    Write-Info ("视频文件: " + $videoCnt)
    if ($failCnt -gt 0) { Write-Warn2 ("探测失败: " + $failCnt) }
    Write-Info ("清单文件: " + $csvFile)
    if ($usedFallback) {
        Write-Warn2 ('本清单实际编码: UTF-8 无 BOM（GB18030 转换失败已回退，用记事本 / VS Code 打开正常）')
    }
    Write-Host '=============================================='
    return 0
}

# 脚本入口：必须把【顶层】$args 传进去。
# 因为 $args 在函数体内会被隐式改写为「该函数的参数」，
# 直接写 Invoke-Main 而不传参，函数里读到的永远是空数组 -> 表现为「一运行就打印 help」。
Invoke-Main -ArgList $args
exit $LASTEXITCODE
