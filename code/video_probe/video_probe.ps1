#==============================================================================
# 视频信息探测脚本 (PowerShell / Windows 10/11)
# ------------------------------------------------------------------------------
# 功能：
#   递归扫描指定目录，用 ffprobe 探测所有视频文件的编码信息，在输出目录生成
#     <目录名>_video_info.csv   Tab 分隔清单
#   列: 编码类型 帧宽 帧高 帧率(fps) 时长(hh:mm:ss) 码率(kbps) 大小(MB) 文件名 所在路径
#   「所在路径」是文件所在的目录，不含文件名
#
#   探测只取必要字段：ffprobe 输出为纯 ASCII 的精简 JSON，中文 / 特殊字符路径
#   不进入 JSON；成败以「是否解析出视频流」为准，ffprobe 退出码仅用于诊断。
#   码率默认按 文件大小×8÷时长 计算平均总码率，与 Windows 属性口径一致。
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
# 1. 配置区
#==============================================================================

# ------------------------------------------------------------------------------
# CSV 文件编码
#   0 = ANSI (GB18030)  【默认】国标汉字编码，简体中文 Windows 的 Excel
#                        双击 .csv 即可正常显示，无需导入向导。
#                        不用 GBK(代码页 936)：GB18030(代码页 54936) 是其严格超集，
#                        额外支持生僻字（㐈）、欧元符号（€）、半角片假名、
#                        emoji（🎬）等。
#                        【自动回退】转换失败时自动改用 UTF-8 无 BOM 重写一次：
#                        清单照常产出、不中断、文件名一字不改（不静默丢弃或
#                        替换成 '?'），并在末尾留一行标记、汇总里标明实际编码。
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
$script:VerboseProbe = $true

# ------------------------------------------------------------------------------
# 码率口径
#   average   = 文件大小×8÷容器时长，平均总码率，与 Windows 属性「总比特率」
#               一致（默认）。VBR、封装开销、标称值不准都能得到可复现的结果。
#   container = ffprobe 的 format.bit_rate 标称值；部分 MKV/FLV 缺失或写成占位值。
#   两种口径统一换算为 kbps（1 kbps = 1000 bps）；缺失时互为后备，都取不到记 0。
$script:BitrateSource = 'average'

# ffprobe 只输出用到的字段，不输出 filename / tags / chapters / disposition。
# 输出恒定几百字节且为 ASCII，中文路径不会进入 JSON，也不会触发解析长度上限。
$script:FfprobeEntries = 'stream=codec_type,codec_name,width,height,r_frame_rate,duration,bit_rate:format=duration,bit_rate'

#==============================================================================
# 2. 控制台输出
#==============================================================================
# 所有输出统一直写 stdout（横幅、帮助、日志、汇总走同一条流）
function Write-ColorLine {
    param([string]$Prefix, [string]$Msg, [System.ConsoleColor]$Color)
    $old = [System.ConsoleColor]::Gray
    try {
        $old = [Console]::ForegroundColor
        [Console]::ForegroundColor = $Color
        [Console]::Write($Prefix)
    } catch {
        [Console]::Write($Prefix)
    } finally {
        try { [Console]::ForegroundColor = $old } catch { }
    }
    [Console]::WriteLine($Msg)
}
function Write-Info  { param([string]$Msg) Write-ColorLine '[信息] ' $Msg 'Blue' }
function Write-Ok    { param([string]$Msg) Write-ColorLine '[完成] ' $Msg 'Green' }
function Write-Warn2 { param([string]$Msg) Write-ColorLine '[警告] ' $Msg 'Yellow' }
function Write-Err2  { param([string]$Msg) Write-ColorLine '[错误] ' $Msg 'Red' }
function Write-Line  { param([string]$Msg) [Console]::WriteLine($Msg) }

# 控制台按 UTF-8 输出，中文路径与提示不乱码；个别宿主不允许改写时忽略即可
try { [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false) } catch { }

# 运行环境预判（一次性，避免每个文件重复判断）
# StartInfo 是否支持 .ArgumentList（.NET Core / PS7 支持；.NET Framework 不支持）
try {
    $script:PsiHasArgList = $null -ne ([System.Diagnostics.ProcessStartInfo]::new()).PSObject.Properties['ArgumentList']
} catch {
    $script:PsiHasArgList = $false
}

# 是否有 EnumerationOptions（.NET Core / PS7；.NET Framework / PS5.1 没有）
try {
    $script:HasEnumOptions = $null -ne ('System.IO.EnumerationOptions' -as [type])
} catch {
    $script:HasEnumOptions = $false
}

#==============================================================================
# 3. 显示帮助
#==============================================================================
function Show-Help {
    $helpText = @'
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

码率口径:
  打开脚本，改配置区的 $script:BitrateSource：
      average   = 文件大小×8÷时长，平均总码率，与 Windows 属性「总比特率」一致（默认）
      container = ffprobe 的 format.bit_rate 标称值（部分容器缺失或不准）
  两种口径均以 kbps 写出，缺失时互为后备

依赖: ffprobe 需在 PATH 中，或与本脚本同目录

示例:
  powershell -ExecutionPolicy Bypass -File video_probe.ps1 E:\1118
  powershell -ExecutionPolicy Bypass -File video_probe.ps1 E:\1118 E:\out
'@
    [Console]::WriteLine($helpText)
}

#==============================================================================
# 4. 格式化与通用工具
#==============================================================================

# 判断扩展名是否属于视频（参数：文件名）
function Test-VideoExt {
    param([string]$Name)
    $ext = [System.IO.Path]::GetExtension($Name)
    if ([string]::IsNullOrEmpty($ext)) { return $false }
    return ($script:VideoExts -contains $ext.ToLowerInvariant())
}

# 任意 ffprobe 数值字段 -> 非负 [double]；"N/A" / 空 / 非数字 -> 0
function Convert-ToNumber {
    param([string]$Text)
    $v = 0.0
    if ([string]::IsNullOrWhiteSpace($Text)) { return 0.0 }
    if (-not [double]::TryParse($Text,
            [System.Globalization.NumberStyles]::Float,
            [System.Globalization.CultureInfo]::InvariantCulture, [ref]$v)) { return 0.0 }
    if ([double]::IsNaN($v) -or [double]::IsInfinity($v) -or $v -lt 0) { return 0.0 }
    return $v
}

# 秒数 -> hh:mm:ss（时/分/秒均按整数截断，超过 24 小时自然进位，不按天截断）
function Format-Duration {
    param([double]$Seconds)
    if ([double]::IsNaN($Seconds) -or [double]::IsInfinity($Seconds) -or $Seconds -lt 0) { $Seconds = 0 }
    $total = [int64][math]::Floor($Seconds)
    $h = [int64][math]::Floor($total / 3600.0)
    $m = [int64][math]::Floor(($total % 3600) / 60.0)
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
    if ($parts[0] -notmatch '^\d+$' -or $parts[1] -notmatch '^\d+$') { return '0.00' }
    $num = 0.0; $den = 0.0
    $inv = [System.Globalization.CultureInfo]::InvariantCulture
    if (-not [double]::TryParse($parts[0], [System.Globalization.NumberStyles]::Float, $inv, [ref]$num)) { return '0.00' }
    if (-not [double]::TryParse($parts[1], [System.Globalization.NumberStyles]::Float, $inv, [ref]$den)) { return '0.00' }
    if ($den -eq 0) { return '0.00' }
    return ([math]::Floor(($num / $den) * 100 + 0.5) / 100).ToString('0.00', $inv)
}

# 码率 -> kbps
#   Bytes=文件字节数 Duration=容器时长(秒) NominalBps=format.bit_rate(bps)
#   average / container 两口径缺失时互为后备，结果按整数 kbps 四舍五入
function Get-BitrateKbps {
    param([int64]$Bytes, [double]$Duration, [double]$NominalBps)
    $avg = 0.0
    if ($Duration -gt 0 -and $Bytes -gt 0) { $avg = $Bytes * 8.0 / $Duration / 1000.0 }
    $nom = 0.0
    if ($NominalBps -gt 0) { $nom = $NominalBps / 1000.0 }
    if ($script:BitrateMode -eq 'container') {
        $k = if ($nom -gt 0) { $nom } else { $avg }
    } else {
        $k = if ($avg -gt 0) { $avg } else { $nom }
    }
    if ($k -lt 0) { $k = 0 }
    return [int64][math]::Floor($k + 0.5)
}

# 字节 -> MB，保留两位小数（1 MB = 1048576 字节）
function Format-MB {
    param([int64]$Bytes)
    if ($Bytes -lt 0) { $Bytes = 0 }
    $v = [math]::Floor($Bytes / 1048576.0 * 100 + 0.5) / 100
    return $v.ToString('0.00', [System.Globalization.CultureInfo]::InvariantCulture)
}

# 清洗 CSV 字段：Tab 与换行会撑歪列，替换成空格
function Clean-CsvField {
    param([string]$Text)
    if ($null -eq $Text) { return '' }
    return $Text -replace "[`t`r`n]", ' '
}

#==============================================================================
# 5. CSV 编码解析与写入
#==============================================================================

# 校验并规范化配置，结果写入 $script:EncMode / $script:BitrateMode
#   非法值 / 空值 -> 警告并回落默认值（不中断扫描）
function Resolve-Config {
    $raw = [string]$script:FileEncode
    $mode = $raw.Trim()
    if ([string]::IsNullOrWhiteSpace($mode)) {
        Write-Warn2 '配置区 $script:FileEncode 为空，已回落为 0 (ANSI/GB18030)'
        $mode = '0'
    } elseif ($mode -ne '0' -and $mode -ne '1' -and $mode -ne '2') {
        Write-Warn2 ('配置区 $script:FileEncode 非法值 [' + $raw + ']，已回落为 0 (ANSI/GB18030)')
        $mode = '0'
    }
    $script:EncMode = $mode

    $src = ([string]$script:BitrateSource).Trim().ToLowerInvariant()
    if ($src -ne 'average' -and $src -ne 'container') {
        Write-Warn2 ('配置区 $script:BitrateSource 非法值 [' + $src + ']，已回落为 average')
        $src = 'average'
    }
    $script:BitrateMode = $src
}

# 按模式返回 [System.Text.Encoding]
#   0 = GB18030(54936)，带 EncoderExceptionFallback，无法编码的字符直接抛异常
#   1 = UTF-8 无 BOM   2 = UTF-8 with BOM
#   环境不提供 54936 时返回 $null，由 Write-EncodedCsv 转成交给调用方回退
function Resolve-Encoding {
    param([string]$Mode)
    if ($Mode -eq '1') { return [System.Text.UTF8Encoding]::new($false) }
    if ($Mode -eq '2') { return [System.Text.UTF8Encoding]::new($true) }

    # PowerShell 7 / .NET Core 需要先注册代码页提供程序；桌面版 .NET Framework 自带
    try {
        [void][System.Text.Encoding]::RegisterProvider([System.Text.CodePagesEncodingProvider]::Instance)
    } catch { }
    try {
        return [System.Text.Encoding]::GetEncoding(
            54936,
            [System.Text.EncoderExceptionFallback]::new(),
            [System.Text.DecoderExceptionFallback]::new())
    } catch {
        return $null
    }
}

# 按指定编码把 UTF-8 中间态文本写入 $Path
#   $Mode 用于区分「GB18030 转换失败」与「其它写入失败」
#   返回码: 0=成功   1=写入失败   2=GB18030 不可用或转换失败，调用方应回退 UTF-8 无 BOM
function Write-EncodedCsv {
    param([string]$Path, [string]$Text, $Enc, [string]$Mode)
    if ($null -eq $Enc) { return 2 }
    try {
        [System.IO.File]::WriteAllText($Path, $Text, $Enc)
        return 0
    } catch {
        if ($Mode -eq '0') { return 2 }
        return 1
    }
}

#==============================================================================
# 6. ffprobe 调用与单文件探测
#==============================================================================

# 定位 ffprobe：先找 PATH，再找脚本同目录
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

# 调用 ffprobe，返回 @{ Out; Err; Code }
#   以 .NET Process 直接启动：stdout / stderr 按 UTF-8 解码，命令行走 CreateProcessW
#   （Unicode），中文 / 全角字符 / 空格路径都能原样送达；退出码与 stderr 仅作诊断
function Invoke-Ffprobe {
    param([string]$Exe, [string]$Path)

    $psi = [System.Diagnostics.ProcessStartInfo]::new()
    $psi.FileName = $Exe
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = [System.Text.UTF8Encoding]::new($false)
    $psi.StandardErrorEncoding = [System.Text.UTF8Encoding]::new($false)

    $ffArgs = @('-v', 'error', '-show_entries', $script:FfprobeEntries, '-of', 'json', $Path)
    if ($script:PsiHasArgList) {
        # .NET Core / PowerShell 7：逐项传参，路径里的空格与全角字符原样保留
        foreach ($a in $ffArgs) { [void]$psi.ArgumentList.Add($a) }
    } else {
        # .NET Framework / Windows PowerShell 5.1：Unicode 命令行 + 双引号包裹路径
        $psi.Arguments = '-v error -show_entries "' + $script:FfprobeEntries +
            '" -of json "' + $Path + '"'
    }

    $p = [System.Diagnostics.Process]::new()
    $p.StartInfo = $psi
    try {
        [void]$p.Start()
        $outTask = $p.StandardOutput.ReadToEndAsync()
        $errTask = $p.StandardError.ReadToEndAsync()
        $p.WaitForExit()
        return @{ Out = $outTask.Result; Err = $errTask.Result; Code = $p.ExitCode }
    } catch {
        return @{ Out = ''; Err = $_.Exception.Message; Code = -1 }
    } finally {
        if ($null -ne $p) { $p.Dispose() }
    }
}

# 探测单个文件
#   返回 hashtable: Codec Width Height Fps Duration BitRate Bytes Ok Fail
#   成败判据：能否解析出视频流；失败时 Ok=$false、Bytes 仍有效、Fail 带诊断信息
function Get-VideoInfo {
    param([string]$Path)

    # 文件大小无论如何都取（失败时也要能显示大小）
    $bytes = [int64]0
    try {
        $fi = [System.IO.FileInfo]::new($Path)
        if ($fi.Exists) { $bytes = $fi.Length }
    } catch { $bytes = 0 }
    if ($bytes -lt 0) { $bytes = 0 }

    $probe = Invoke-Ffprobe -Exe $script:Ffprobe -Path $Path
    $errText = ([string]$probe.Err) -replace "[\r\n\t]", ' '
    if ($errText.Length -gt 240) { $errText = $errText.Substring(0, 240) }
    $diag = '(退出码 ' + $probe.Code
    if (-not [string]::IsNullOrWhiteSpace($errText)) { $diag += ': ' + $errText }
    $diag += ')'

    $failed = @{
        Codec='unknown'; Width=0; Height=0; Fps='0/0'; Duration=0.0
        BitRate=0.0; Bytes=$bytes; Ok=$false; Fail=''
    }

    if ([string]::IsNullOrWhiteSpace([string]$probe.Out)) {
        $failed.Fail = 'ffprobe 无输出 ' + $diag
        return $failed
    }
    try {
        $data = [string]$probe.Out | ConvertFrom-Json
    } catch {
        $failed.Fail = 'JSON 解析失败 ' + $diag
        return $failed
    }

    # 收集流：顶层 streams + programs[].streams（TS / M2TS 会把视频流放在节目里）
    $streams = New-Object System.Collections.Generic.List[object]
    foreach ($s in @($data.streams)) { if ($null -ne $s) { [void]$streams.Add($s) } }
    foreach ($pg in @($data.programs)) {
        foreach ($s in @($pg.streams)) { if ($null -ne $s) { [void]$streams.Add($s) } }
    }
    # 取第一个 codec_type=video 的流（不能盲取 [0]：首流可能是数据/附件流）
    $v = $null
    foreach ($s in $streams) {
        if ($s.codec_type -eq 'video') { $v = $s; break }
    }
    if ($null -eq $v) {
        $failed.Fail = '未找到视频流 ' + $diag
        return $failed
    }

    $fmt = $data.format
    if ($null -eq $fmt) { $fmt = @{} }

    # 时长统一以容器为准（与 Windows 属性一致），容器缺失才用视频流
    $dur = Convert-ToNumber ([string]$fmt.duration)
    if ($dur -le 0) { $dur = Convert-ToNumber ([string]$v.duration) }
    # 容器标称码率仅作为另一种口径的输入，单位 bps
    $nominal = Convert-ToNumber ([string]$fmt.bit_rate)

    $codec = [string]$v.codec_name
    if ([string]::IsNullOrWhiteSpace($codec)) { $codec = 'unknown' }

    $wVal = Convert-ToNumber ([string]$v.width)
    $hVal = Convert-ToNumber ([string]$v.height)

    return @{
        Codec    = $codec
        Width    = [int64][math]::Floor($wVal)
        Height   = [int64][math]::Floor($hVal)
        Fps      = [string]$v.r_frame_rate
        Duration = $dur
        BitRate  = $nominal
        Bytes    = $bytes
        Ok       = $true
        Fail     = ''
    }
}

#==============================================================================
# 7. 主流程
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

    # 配置校验（非法 / 空值回落默认值，不中断）
    Resolve-Config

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
    # 注意：这里【不用 Split-Path】。它在某些 PS 宿主（ISE、被 profile 改写
    # 过默认参数集的环境）下会抛 AmbiguousParameterSet，改用 DirectoryInfo 属性取值。
    $scanIsDriveRoot = $false
    if ($scanDir.EndsWith('\') -and $scanDir.Length -eq 3 -and $scanDir[1] -eq ':') {
        $scanIsDriveRoot = $true
    } else {
        $scanDir = $scanDir.TrimEnd('\')
    }

    $dirObj = [System.IO.DirectoryInfo]::new($scanDir)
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
        try { $outDir = ([System.IO.DirectoryInfo]::new($outDir)).FullName } catch { }
    } else {
        try {
            [void][System.IO.Directory]::CreateDirectory($outDir)
            $outDir = ([System.IO.DirectoryInfo]::new($outDir)).FullName
        } catch {
            Write-Warn2 ("无法创建输出目录 [" + $outDir + "]，改为输出到探测目录内: " + $scanDir)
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

    $encLabel = switch ($script:EncMode) {
        '0' { 'ANSI / GB18030 (0)' }
        '1' { 'UTF-8 无 BOM (1)' }
        '2' { 'UTF-8 with BOM (2)' }
    }
    $bitrateLabel = if ($script:BitrateMode -eq 'container') {
        '容器标称码率 (container)'
    } else {
        '平均总码率 (average)'
    }

    Write-Line '=============================================='
    Write-Info  '视频信息探测'
    Write-Info  ("探测目录: " + $scanDir)
    Write-Info  ("输出目录: " + $outDir)
    Write-Info  ("ffprobe : " + $script:Ffprobe)
    Write-Info  ('编码设置: ' + $encLabel)
    Write-Info  ('码率口径: ' + $bitrateLabel)
    Write-Line '=============================================='

    # ---------------- 收集视频文件 ----------------
    # 全程用【字符串完整路径】而非 FileInfo：
    #   - 枚举走 .NET 原生方法，无 cmdlet 绑定 / PSObject 包装
    #   - List[string] 追加是 O(1)，去掉 $videos += $f 的 O(n²) 拷贝
    #   - 排序用 StringComparer.Ordinal，结果可复现
    $extSet = @{}
    foreach ($e in $script:VideoExts) { $extSet[$e.ToLowerInvariant()] = $true }

    $total = 0
    $videoList = [System.Collections.Generic.List[string]]::new()

    $enumOk = $false
    if ($script:HasEnumOptions) {
        # .NET Core / PowerShell 7：原生递归枚举
        # AttributesToSkip 默认是 Hidden|System，必须显式清 0 才等价于 Get-ChildItem -Force，
        # 否则带隐藏 / 系统属性的视频会被静默漏掉。
        # 惰性 IEnumerable 的异常要到遍历时才抛，所以 try 必须包住 foreach 本身。
        try {
            $enumOpts = [System.IO.EnumerationOptions]::new()
            $enumOpts.RecurseSubdirectories = $true
            $enumOpts.IgnoreInaccessible = $true
            $enumOpts.AttributesToSkip = 0
            $enumOpts.ReturnSpecialDirectories = $false
            $n = 0
            foreach ($p in [System.IO.Directory]::EnumerateFiles($scanDir, '*', $enumOpts)) {
                $n++
                $ext = [System.IO.Path]::GetExtension($p)
                if (-not [string]::IsNullOrEmpty($ext) -and $extSet.ContainsKey($ext.ToLowerInvariant())) {
                    [void]$videoList.Add([string]$p)
                }
            }
            $total = $n
            $enumOk = $true
        } catch {
            $enumOk = $false
        }
    }
    if (-not $enumOk) {
        # 无原生枚举，或枚举中途出错：清空重来，保证清单不半截
        $videoList.Clear()
        $total = 0
        $files = Get-ChildItem -LiteralPath $scanDir -Recurse -File -Force -ErrorAction SilentlyContinue |
                 ForEach-Object { $_.FullName }
        foreach ($p in $files) {
            $total++
            $ext = [System.IO.Path]::GetExtension($p)
            if (-not [string]::IsNullOrEmpty($ext) -and $extSet.ContainsKey($ext.ToLowerInvariant())) {
                [void]$videoList.Add([string]$p)
            }
        }
        if ($script:HasEnumOptions) {
            Write-Warn2 '原生枚举未完成，已改用 Get-ChildItem 重新收集（结果完整）'
        }
    }
    $videoList.Sort([System.StringComparer]::Ordinal)

    $videoCnt = 0
    $failCnt  = 0

    # ---------------- 写 CSV ----------------
    # 先写内存，最后一次性落盘，中途出错不留半成品；换行统一 LF，两个平台一致
    $lines = [System.Collections.Generic.List[string]]::new()

    # sep= 指令：Excel / LibreOffice 据此定分隔符，避免它们按区域设置的逗号拆分
    $lines.Add('sep=' + "`t")
    # 表头
    $lines.Add('编码类型' + "`t" + '帧宽' + "`t" + '帧高' + "`t" + '帧率(fps)' + "`t" +
        '时长(hh:mm:ss)' + "`t" + '码率(kbps)' + "`t" + '大小(MB)' + "`t" +
        '文件名' + "`t" + '所在路径')

    foreach ($fpath in $videoList) {
        $videoCnt++
        $info = Get-VideoInfo -Path $fpath
        $fps = Format-Fps $info.Fps
        $dur = Format-Duration ([double]$info.Duration)
        $mb  = Format-MB ([int64]$info.Bytes)

        $rel = $fpath
        if ($rel.StartsWith($scanDir, [System.StringComparison]::OrdinalIgnoreCase)) {
            $rel = $rel.Substring($scanDir.Length).TrimStart('\')
        }
        if ([string]::IsNullOrWhiteSpace($rel)) { $rel = [System.IO.Path]::GetFileName($fpath) }

        # 所在路径 = 文件所在目录；文件名从路径末段取，均走 .NET 静态方法
        $fname = [System.IO.Path]::GetFileName($fpath)
        $fdir  = [System.IO.Path]::GetDirectoryName($fpath)
        if ($null -eq $fdir) { $fdir = '' }

        if (-not $info.Ok) {
            $failCnt++
            Write-Warn2 ('探测失败: ' + $rel + '  (' + $mb + ' MB) | ' + $info.Fail)
            # 失败也留一行，编码类型记 unknown，方便回头排查
            $lines.Add(('unknown' + "`t0`t0`t0.00`t00:00:00`t0`t" + $mb + "`t" +
                (Clean-CsvField $fname) + "`t" + (Clean-CsvField $fdir)))
            continue
        }

        $kbps = Get-BitrateKbps -Bytes ([int64]$info.Bytes) -Duration ([double]$info.Duration) -NominalBps ([double]$info.BitRate)
        $lines.Add(($info.Codec + "`t" + $info.Width + "`t" + $info.Height + "`t" +
            $fps + "`t" + $dur + "`t" + $kbps + "`t" + $mb + "`t" +
            (Clean-CsvField $fname) + "`t" + (Clean-CsvField $fdir)))

        if ($script:VerboseProbe) {
            Write-Line ($videoCnt.ToString('D5') + ': ' + $rel + ' -> ' +
                $info.Codec + ' ' + $info.Width + 'x' + $info.Height + ' ' +
                $fps + 'fps ' + $dur + ' ' + $kbps + 'kbps ' + $mb + 'MB')
        }
    }

    # ---------------- 落盘 ----------------
    $body = ($lines -join "`n") + "`n"
    $enc = Resolve-Encoding -Mode $script:EncMode
    $usedFallback = $false
    $rc = Write-EncodedCsv -Path $csvFile -Text $body -Enc $enc -Mode $script:EncMode

    if ($rc -eq 2) {
        # GB18030 不可用或转换失败 -> 自动回退 UTF-8 无 BOM 重写一次，清单照常产出
        Write-Warn2 'GB18030 输出未成功（环境不提供该编码，或内容含其无法编码的字符）'
        Write-Warn2 '已自动改以 UTF-8 无 BOM 重新写入，清单内容完整、文件名未做替换'
        $fallbackEnc = [System.Text.UTF8Encoding]::new($false)
        # 在清单末尾留一行可见标记，避免文件被转手后看不出实际编码
        $note = "`n" + '# 注：本清单原请求 GB18030，实际以 UTF-8 无 BOM 写出；内容完整，文件名未做任何替换。' + "`n"
        $rc2 = Write-EncodedCsv -Path $csvFile -Text ($body + $note) -Enc $fallbackEnc -Mode '1'
        if ($rc2 -ne 0) {
            Write-Err2 ('UTF-8 无 BOM 写入仍失败: ' + $csvFile)
            return 1
        }
        $usedFallback = $true
    } elseif ($rc -ne 0) {
        Write-Err2 ('写入清单失败: ' + $csvFile)
        return 1
    }

    # ---------------- 结果汇总 ----------------
    Write-Line '=============================================='
    Write-Ok   '扫描完成'
    Write-Info ("扫描文件: " + $total)
    Write-Info ("视频文件: " + $videoCnt)
    if ($failCnt -gt 0) { Write-Warn2 ("探测失败: " + $failCnt) }
    Write-Info ("清单文件: " + $csvFile)
    if ($usedFallback) {
        Write-Warn2 '清单实际编码: UTF-8 无 BOM（GB18030 已回退，用记事本 / VS Code 打开正常）'
    } else {
        Write-Info ('清单实际编码: ' + $encLabel)
    }
    Write-Line '=============================================='
    return 0
}

#==============================================================================
# 8. 脚本入口
#==============================================================================
# 必须把【顶层】$args 传进去；函数体内 $args 会被隐式改写为「该函数的参数」。
# 退出码取 Invoke-Main 的返回值，不取 $LASTEXITCODE（那是 ffprobe 的退出码）。
$exitCode = Invoke-Main -ArgList $args
if ($exitCode -is [array]) { $exitCode = $exitCode[-1] }
if ($null -eq $exitCode) { $exitCode = 0 }
exit [int]$exitCode
