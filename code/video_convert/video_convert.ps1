#Requires -Version 5.1
<#
==============================================================================
 视频批量转码脚本 —— Windows 版（Windows PowerShell 5.1 / PowerShell 7 均可运行）
 由 video_convert.sh 移植，编码逻辑、参数计算、判断条件与输出行为保持一致。

 运行前提：
   1) Win10 / Win11 自带的 PowerShell 5.1 即可，无需 WSL、无需 Bash；
   2) ffmpeg 与 ffprobe 需在 PATH 中（jq / bc / grep / sed / tr 等已由 PowerShell 原生替代）；
   3) 本文件必须保存为 UTF-8（带 BOM），否则 PowerShell 5.1 读取中文会乱码。

 用法：
   powershell -ExecutionPolicy Bypass -File video_convert.ps1 <输入目录> <输出目录>
   powershell -ExecutionPolicy Bypass -File video_convert.ps1 <配置文件> <输出目录>

 注：
   也可以将输入目录或配置文件拖动到 run_video_convert.bat 运行，此时输出目录自动命名为 <原名-enc>
   此时注意 bat 脚本中的 video_convert.ps1 路径要对（当前默认值是两个脚本位于相同目录）
==============================================================================
#>

#==============================================================================
# 编码配置选项
#==============================================================================

# 视频编码器选择
[int]$enc_hevc = 1              # 0 = H.264 / 1 = HEVC (H.265)
                                # 注意：此选项影响软编码和硬编码的编码器选择

# 编码模式选择
[int]$enc_2pass = 1             # 0 = CRF恒定质量模式（单次编码）
                                # 1 = 2-pass恒定码率模式（两次编码）
                                # 注意：CUDA硬件编码不支持真正的2-pass，启用时自动降级为CQP

# 是否启用CUDA硬件加速编码
[int]$enc_cuda = 0              # 0 = 纯软件编码（libx264/libx265）
                                # 1 = CUDA硬件编码（h264_nvenc/hevc_nvenc）
                                # 前提：系统需安装NVIDIA驱动及支持NVENC的GPU

# 高度参考值配置（仅用于文件夹批量处理模式）
[string]$height_refer = "1080"  # 参考高度（单位：像素）
                                # 当视频较短边大于height_limit时，将自动缩放到此高度
                                # 设置为空字符串 "" 则不限制

[string]$height_limit = "1100"  # 触发自动缩放的高度阈值（单位：像素）
                                # 较短边超过该值才会进行缩放

# 帧率限制配置
[string]$fps_limit = "30"       # 帧率上限（单位：fps）
                                # 当视频原始帧率高于此值时，自动降低到该值
                                # 设置为空字符串 "" 则保留原始帧率

# GOP倍率设置
[int]$gop_multiplier = 2        # GOP设置为FPS的几倍，默认约2秒的帧数，范围[24,600]

# CRF / CQP 质量值
[string]$CRF_VALUE = "23"       # - 软件编码（libx264/libx265）：0-51，值越小质量越高，23为默认
                                # - 硬件编码（NVENC）：-cq 参数范围可能不同，但此处通用值23通常有效

# 码率基准（按分辨率线性推算【视频轨】目标码率，单位 kbps）
# 推算结果直接用于 -b:v / -maxrate，不含音频；音频由 AUDIO_BITRATE 独立给定。
[int]$bitrate_base = 1300            # 720p (1280×720) 对应的 H.264 视频基准码率
[int]$bitrate_base_pixels = 921600   # 基准像素数（1280×720）
[int]$bitrate_small_pixels = 1000000 # 低于该像素数视为小分辨率
[int]$bitrate_small_scale = 1000     # 小分辨率缩放（千分比，1000=不缩放）
[int]$bitrate_high_scale = 923       # 高分辨率缩放（千分比，923≈12/13，即 1200kbps@720p）
[int]$bitrate_hevc_scale = 800       # HEVC 相对 H.264 的码率（千分比，800=80%）
[int]$bitrate_round = 100            # 结果取整步长（kbps）
[int]$bitrate_skip_ratio = 120       # 主视频流码率超过目标视频码率的该百分比才重新编码（120=1.2 倍）

# 音频编码器及码率（统一使用AAC 64kbps，兼容性好）
[string]$AUDIO_CODEC = "aac"
[string]$AUDIO_BITRATE = "64k"

# 仅探测
[int]$only_probe = 0            # 0 = 探测并执行编码；1 = 仅探测不编码

# 全局裁剪窗口（格式 "(x,y,w,h)"，对整个任务生效）
# 优先级：配置文件中该行指定的 (x,y,w,h) > 本项 > auto_crop 自动黑边探测
# 留空 ""、格式非法或窗口超出源画面（x+w>宽 / y+h>高）时本项不生效；
# 此时若 auto_crop>0，自动黑边探测仍按原逻辑继续生效。
# 示例：$crop_window = "(400,0,480,720)"
[string]$crop_window = ""

# 黑边探测与裁剪预览的起始时间（与剪切起始时间解耦，格式 SS / MM:SS / HH:MM:SS）
# 仅影响探测与预览，不改变剪切起点；有剪切起始时间时优先用它，否则取本项，两者都为空则从头开始。
# 仅当使用本项时，起点 + max(5, auto_crop, preview_at) 超出视频时长才自动退回 0。
[string]$crop_begin = ""

# 自动黑边探测（仅在没有手动指定 crop 参数时生效）
# 配置文件中裁剪参数写 (auto) 时，对该行单独启用自动探测，不受 auto_crop 开关限制
[int]$auto_crop = 0             # 0 = 关闭自动探测
                                # >0 = 开启，值为「从片头采样的秒数」（如 5 表示采样前 5 秒）
                                # 手动指定了 (x,y,w,h) 时本选项被忽略；写 (auto) 则只对该行强制探测
                                # (auto) 且 auto_crop=0 时按默认 5 秒采样
                                # 采样越久结果越稳，但启动越慢；黑边若仅出现在片尾需调大
[int]$crop_black = 32           # 黑边判定阈值（0-255）：边像素亮度低于此值才算黑边
                                # 深灰边裁不掉 → 调大；暗场景画面被误裁 → 调小
[int]$crop_threshold = 16       # 最小裁剪量（像素）：裁掉的宽度/高度取较大者，达到此值才真裁
                                # 几像素的安慰性裁剪没意义还多一次重编码，可调大到 32
                                # 想更激进地裁 → 调小到 8
# 裁剪预览图（把探测结果画到一帧实拍画面上，肉眼确认裁得对不对）
[int]$crop_preview = 1          # 裁剪预览图：0 = 不生成；1 = 只要本次发生裁剪就生成一张 PNG
                                # 覆盖配置文件指定、全局裁剪窗口、自动黑边探测三种来源
                                # 绿框内=保留画面，压暗区=将被裁掉，底部信息栏给出各边裁掉量
[int]$preview_at = 2            # 取第几秒的帧做预览（超出时长会自动回退到中点）
[int]$preview_max = 1280        # 预览图最长边（像素），4K 源也不会出超大图
[string]$preview_font = "C\:\\Windows\\Fonts\\simhei.ttf"   # 预览图用字体（需支持中文）

#==============================================================================
# 全局初始化
#==============================================================================

# 严格错误处理（等价原脚本 set -e）；单文件处理循环内用 try/catch 局部容错
$ErrorActionPreference = 'Stop'

# 无 BOM 的 UTF-8 编码器，用于写日志文件（避免 PS 5.1 默认 UTF-16 或 ANSI 造成中文乱码）
$script:Utf8NoBom = New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false

# 临时目录（替代原脚本 /tmp）
$script:TempDir = [System.IO.Path]::GetTempPath()

# 配置文件行解析正则（等价原脚本 ^([^[\(<]+)(\[.*\])?[[:space:]]*(\(.*\))?[[:space:]]*(<.*>)?$）
$script:LinePattern = '^([^\[\(<]+)(\[.*\])?\s*(\(.*\))?\s*(<.*>)?$'

# ffprobe 只输出用到的字段，不输出 filename / tags / chapters / disposition。
# 输出恒定几百字节且为 ASCII，中文路径不会进入 JSON，也不会触发解析长度上限。
# stream=bit_rate 仅供【音频流】取码率；视频流的 bit_rate 不参与任何计算
# （fMP4 / DASH 分片里它是封装器声明的档位带宽，可能比实际字节高数倍）。
$script:FfprobeEntries = 'stream=codec_type,codec_name,width,height,r_frame_rate,duration,bit_rate:format=duration,bit_rate,size,format_name'

# StartInfo 是否支持 .ArgumentList（.NET Core / PS7 支持；.NET Framework 不支持）
try {
    $script:PsiHasArgList = $null -ne ([System.Diagnostics.ProcessStartInfo]::new()).PSObject.Properties['ArgumentList']
} catch {
    $script:PsiHasArgList = $false
}

# ffprobe 可执行文件（主流程依赖检查后填入绝对路径）
$script:FfprobePath = 'ffprobe'

#==============================================================================
# 根据配置选择编码器及相关显示名称
# 优先级：enc_cuda 覆盖软/硬编码器选择
#==============================================================================
if ($enc_cuda -eq 1) {
    if ($enc_hevc -eq 1) {
        $VIDEO_CODEC = "hevc_nvenc"
        $CODEC_NAME  = "HEVC (H.265 NVENC)"
    } else {
        $VIDEO_CODEC = "h264_nvenc"
        $CODEC_NAME  = "H.264 (NVENC)"
    }
} else {
    if ($enc_hevc -eq 1) {
        $VIDEO_CODEC = "libx265"
        $CODEC_NAME  = "HEVC (H.265)"
    } else {
        $VIDEO_CODEC = "libx264"
        $CODEC_NAME  = "H.264"
    }
}

#==============================================================================
# 通用辅助函数
#==============================================================================

# 追加一行文本到日志（无 BOM UTF-8，等价于原脚本 echo ... >> log）
function Append-Log {
    param([string]$Path, [string]$Text)
    [System.IO.File]::AppendAllText($Path, $Text + [Environment]::NewLine, $script:Utf8NoBom)
}

# 生成用于显示的命令行（含空格的参数加引号，接近原脚本 eval 前的字符串）
function Format-CommandLine {
    param([string[]]$Parts)
    return (($Parts | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }) -join ' ')
}

# 执行 ffmpeg：按参数数组直接调用（不拼接字符串、不 eval），
# 完整输出写入临时日志（等价 tee），仅显示进度行（等价 grep -E），以退出码判定成败。
function Invoke-Ffmpeg {
    param(
        [string[]]$Arguments,
        [string]$CaptureLog,
        [string]$Label = 'ffmpeg'
    )

    # 外部命令的 stderr 不能被全局 Stop 打断；PS 7.3+ 也不要把非零退出码变成异常
    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false

    Write-Host ("执行：ffmpeg " + (Format-CommandLine -Parts $Arguments)) -ForegroundColor Blue

    $lines = New-Object -TypeName 'System.Collections.Generic.List[string]'
    $lastWasProgress = $false

    & ffmpeg @Arguments 2>&1 | ForEach-Object {
        $line = $_.ToString()
        [void]$lines.Add($line)
        if ($line -match 'frame=|fps=|size=|time=|bitrate=|speed=') {
            Write-Host "`r$line" -NoNewline -ForegroundColor Cyan
            $lastWasProgress = $true
        }
        else {
            # 非进度行：如果上一行是进度，先换行再输出
            if ($lastWasProgress) {
                Write-Host ""
                $lastWasProgress = $false
            }
            Write-Host $line
        }
    }

    # 如果最后一行是进度，补换行
    if ($lastWasProgress) {
        Write-Host ""
    }

    $exit = $LASTEXITCODE
    try {
        [System.IO.File]::WriteAllLines($CaptureLog, $lines, $script:Utf8NoBom)
    } catch { }

    if ($exit -ne 0) {
        $err = $lines | Where-Object { $_ -match '(?i)error|failed|invalid' } | Select-Object -First 1
        if ([string]::IsNullOrEmpty($err)) { $err = '未知错误' }
        Write-Host "${Label}失败: $err" -ForegroundColor Red
        return $false
    }
    return $true
}

#==============================================================================
# 调用 ffprobe，返回 @{ Out; Err; Code }
#   以 .NET Process 直接启动：stdout / stderr 按 UTF-8 解码，命令行走 CreateProcessW
#   （Unicode），中文 / 全角字符 / 空格路径都能原样送达；退出码与 stderr 仅作诊断，
#   是否成功由调用方以「能否解析出视频流」判定。
#==============================================================================
function Invoke-Ffprobe {
    param([string[]]$Arguments)

    $psi = New-Object -TypeName System.Diagnostics.ProcessStartInfo
    $psi.FileName = $script:FfprobePath
    $psi.UseShellExecute = $false
    $psi.RedirectStandardOutput = $true
    $psi.RedirectStandardError = $true
    $psi.CreateNoWindow = $true
    $psi.StandardOutputEncoding = $script:Utf8NoBom
    $psi.StandardErrorEncoding = $script:Utf8NoBom

    if ($script:PsiHasArgList) {
        foreach ($a in $Arguments) { [void]$psi.ArgumentList.Add($a) }
    } else {
        $quoted = $Arguments | ForEach-Object { if ($_ -match '\s') { '"' + $_ + '"' } else { $_ } }
        $psi.Arguments = $quoted -join ' '
    }

    $p = New-Object -TypeName System.Diagnostics.Process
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

#==============================================================================
# 帮助信息函数（显示当前配置及使用方法）
#==============================================================================
function Show-Help {
    Write-Host "视频批量转码脚本"
    $m = if ($enc_2pass -eq 1) { '2-pass' } else { 'CRF' }
    Write-Host "当前配置: $CODEC_NAME, 编码模式: $m"
    if ($enc_cuda -eq 1) {
        Write-Host "硬件加速: CUDA (NVENC)"
    }
    if (-not [string]::IsNullOrEmpty($height_refer)) {
        Write-Host "高度参考: ${height_refer}px (限制: ${height_limit}px)"
    }
    if (-not [string]::IsNullOrEmpty($fps_limit)) {
        Write-Host "帧率限制: ${fps_limit}fps"
    }
    Write-Host "码率基准: 视频轨: ${bitrate_base}kbps@${bitrate_base_pixels}px, HEVC=${bitrate_hevc_scale}/1000, 跳过阈值=${bitrate_skip_ratio}%"

    $self = if ($PSCommandPath) { $PSCommandPath } else { 'video_convert.ps1' }

    Write-Host ""
    Write-Host "用法:"
    Write-Host "  powershell -ExecutionPolicy Bypass -File `"$self`" <输入目录> <输出目录>     处理目录下所有视频文件"
    Write-Host "  powershell -ExecutionPolicy Bypass -File `"$self`" <输入文件> <输出目录>     按配置文件处理"
    Write-Host ""
    Write-Host "配置文件格式:"
    Write-Host "  <视频文件名> [时间范围] (裁剪参数) <缩放比例>"
    Write-Host ""
    Write-Host "示例:"
    Write-Host "  video.mp4 [00:01:44-01:00:01] (100,100,1920,800) <1/2>"
    Write-Host "  movie.mkv (0,140,1920,800) <2/3>"
    Write-Host "  clip.avi [00:10:00-] <1>"
    Write-Host "  video2.mp4 <3/4>"
    Write-Host ""
    Write-Host "注意:"
    Write-Host "  在文件夹处理模式下，如果设置了height_refer，系统会根据视频高度自动缩放"
    Write-Host "  如果设置了fps_limit，系统会将高于此帧率的视频降低到fps_limit"
    Write-Host "  auto_crop>0 时开启自动去黑边，其值即从片头采样的秒数（0=关闭）"
    Write-Host "  自动探测仅在未手动指定 (x,y,w,h) 时生效；crop_black 调黑边判定阈值，crop_threshold 调最小裁剪量"
    Write-Host "  crop_window=`"(x,y,w,h)`" 为全局裁剪窗口：优先级低于配置文件指定、高于 auto_crop"
    Write-Host "  该窗口为空、格式非法或超出源画面时不生效，此时 auto_crop 仍可继续生效"
    Write-Host "  crop_preview=1 时，只要发生裁剪就生成 <原名>_裁剪预览.png（绿框=保留，压暗=裁掉）"
    Write-Host "  有剪切起始时间时，探测/预览从其起算；否则取 crop_begin，两者都为空则从头开始"
    Write-Host "  使用 crop_begin 时，起点 + max(5, auto_crop, preview_at) 超出视频时长则退回 0"
    Write-Host "  配置文件中裁剪参数写 (auto) 时，对该行单独启用自动黑边探测，优先于全局裁剪窗口"
    Write-Host "  (auto) 不受 auto_crop 开关限制；auto_crop=0 时按默认 5 秒采样"
    Write-Host "  CUDA模式下2-pass会被强制降为CQP恒定质量模式"
    Write-Host "  多视频流文件按主视频流(v:0)码率判定；跳过编码时保留全部视频流，重编码时仅写入主视频流"
    Write-Host "  依赖：ffmpeg / ffprobe 需加入 PATH（无需 jq、bc 等 Linux 工具）"
    exit 1
}

#==============================================================================
# 工具函数：获取视频容器格式（如mp4、mkv等）
# 参数：$1 - 输入文件路径
# 返回：小写的格式名
#==============================================================================
function Get-ContainerFormat {
    param([string]$InputFile)
    $probe = Invoke-Ffprobe -Arguments @('-v', 'error', '-show_entries', 'format=format_name',
                                        '-of', 'default=noprint_wrappers=1:nokey=1', $InputFile)
    $fmt = ([string]$probe.Out).Trim()
    if ([string]::IsNullOrEmpty($fmt)) { return '' }
    return $fmt.Split([char]10)[0].Trim().ToLowerInvariant()
}

#==============================================================================
# 工具函数：获取视频基本信息
# 参数：$1 - 输入文件路径
# 输出：宽度 高度 时长(秒) 全部视频流合计码率(kbps) 视频编码 音频编码 总码率 音频码率 视频流数量
# 用 ConvertFrom-Json 解析精简 JSON
#==============================================================================
function Get-VideoInfo {
    param([string]$InputFile)

    $probe = Invoke-Ffprobe -Arguments @('-v', 'error', '-show_entries', $script:FfprobeEntries,
                                        '-of', 'json', $InputFile)
    $errText = ([string]$probe.Err) -replace "[\r\n\t]", ' '
    if ($errText.Length -gt 240) { $errText = $errText.Substring(0, 240) }
    $diag = '(退出码 ' + $probe.Code
    if (-not [string]::IsNullOrWhiteSpace($errText)) { $diag += ': ' + $errText }
    $diag += ')'

    if ([string]::IsNullOrWhiteSpace([string]$probe.Out)) { throw "ffprobe 未返回数据 $diag" }
    try {
        $info = ([string]$probe.Out) | ConvertFrom-Json
    } catch {
        throw "JSON 解析失败 $diag"
    }

    # 收集流：顶层 streams + programs[].streams（TS / M2TS 会把视频流放在节目里）
    $streams = New-Object -TypeName 'System.Collections.Generic.List[object]'
    foreach ($st in @($info.streams)) { if ($null -ne $st) { [void]$streams.Add($st) } }
    foreach ($pg in @($info.programs)) {
        foreach ($st in @($pg.streams)) { if ($null -ne $st) { [void]$streams.Add($st) } }
    }
    # 取第一个视频流作为主视频流（首流可能是数据 / 附件流）
    # TS/M2TS 同一条流会同时出现在 streams 与 programs[].streams，
    # 顶层有视频流时只按顶层计数，避免重复报告视频流数量
    $vs = $null
    $videoCount = 0
    foreach ($st in @($info.streams)) {
        if ($null -ne $st -and $st.codec_type -eq 'video') {
            $videoCount++
            if ($null -eq $vs) { $vs = $st }
        }
    }
    if ($videoCount -eq 0) {
        foreach ($pg in @($info.programs)) {
            foreach ($st in @($pg.streams)) {
                if ($null -ne $st -and $st.codec_type -eq 'video') {
                    $videoCount++
                    if ($null -eq $vs) { $vs = $st }
                }
            }
        }
    }
    if ($null -eq $vs) { throw "未找到视频流 $diag" }

    $fmt = $info.format
    if ($null -eq $fmt) { $fmt = @{} }

    $width = 0; $height = 0
    try { $width = [int][double]$vs.width } catch { }
    try { $height = [int][double]$vs.height } catch { }

    # 时长统一以容器为准，容器缺失才用视频流
    $duration = [string]$fmt.duration
    if ([string]::IsNullOrEmpty($duration) -or $duration -eq 'N/A') { $duration = [string]$vs.duration }
    if ([string]::IsNullOrEmpty($duration) -or $duration -eq 'N/A') { $duration = '0' }

    # 总码率 kbps：优先 文件大小×8÷容器时长（与 Windows 属性一致），后备 format.bit_rate
    $size = 0.0; $dur = 0.0; $nominal = 0.0
    try { $size = [double]::Parse([string]$fmt.size, [System.Globalization.CultureInfo]::InvariantCulture) } catch { }
    try { $dur = [double]::Parse($duration, [System.Globalization.CultureInfo]::InvariantCulture) } catch { }
    $nraw = [string]$fmt.bit_rate
    if ($nraw -match '^\d+(\.\d+)?$') {
        $nominal = [double]::Parse($nraw, [System.Globalization.CultureInfo]::InvariantCulture)
    }
    $totalBps = 0.0
    if ($size -gt 0 -and $dur -gt 0) { $totalBps = $size * 8.0 / $dur }
    elseif ($nominal -gt 0) { $totalBps = $nominal }
    $totalKbps = [int][math]::Truncate($totalBps / 1000)

    # 音频码率 kbps：优先音频流 bit_rate，有音轨但缺失时用 AUDIO_BITRATE 配置值
    $audioBps = 0.0; $hasAudio = $false
    foreach ($st in $streams) {
        if ($st.codec_type -eq 'audio') {
            $hasAudio = $true
            $abr = [string]$st.bit_rate
            if ($abr -match '^\d+(\.\d+)?$') {
                $audioBps = [double]::Parse($abr, [System.Globalization.CultureInfo]::InvariantCulture)
            }
            break
        }
    }
    $audioKbps = 0
    if ($audioBps -gt 0) {
        $audioKbps = [int][math]::Truncate($audioBps / 1000)
    } elseif ($hasAudio) {
        $cfg = [string]$AUDIO_BITRATE -replace '[^0-9]', ''
        if ($cfg -ne '') { $audioKbps = [int]$cfg }
    }

    # 原始视频码率 = 总码率 - 音频码率（下限 0）；视频流 bit_rate 全程不取用
    $videoKbps = $totalKbps - $audioKbps
    if ($videoKbps -lt 0) { $videoKbps = 0 }

    $codec = [string]$vs.codec_name
    if ([string]::IsNullOrWhiteSpace($codec)) { $codec = 'unknown' }

    # 音频编码格式（第一个音频流）
    $audioCodec = ''
    foreach ($st in $streams) {
        if ($st.codec_type -eq 'audio') { $audioCodec = [string]$st.codec_name; break }
    }

    return [pscustomobject]@{
        Width        = $width
        Height       = $height
        Duration     = $duration
        Bitrate      = $videoKbps
        TotalBitrate = $totalKbps
        AudioBitrate = $audioKbps
        VideoCount   = $videoCount
        Codec        = $codec
        AudioCodec   = $audioCodec
    }
}

#==============================================================================
# 工具函数：获取视频帧率（四舍五入到整数）
# 参数：$1 - 输入文件路径
# 返回：整数帧率
#==============================================================================
function Get-VideoFps {
    param([string]$InputFile)
    $probe = Invoke-Ffprobe -Arguments @('-v', 'error', '-select_streams', 'v:0',
                                        '-show_entries', 'stream=r_frame_rate',
                                        '-of', 'default=noprint_wrappers=1:nokey=1', $InputFile)
    $outLines = ([string]$probe.Out) -split "`n"
    $fpsInfo = $outLines[0].Trim()

    if ([string]::IsNullOrEmpty($fpsInfo) -or $fpsInfo -eq 'N/A') {
        return 25   # 默认值
    }

    if ($fpsInfo -match '^(\d+)/(\d+)$') {
        $num = [double]$Matches[1]
        $den = [double]$Matches[2]
        if ($den -ne 0) {
            # 等价：bc scale=2 得到两位小数，再 printf %.0f 四舍五入
            $fps = [math]::Round($num / $den, 2, [System.MidpointRounding]::AwayFromZero)
            return [int][math]::Round($fps, 0, [System.MidpointRounding]::AwayFromZero)
        }
    }

    try {
        $v = [double]::Parse($fpsInfo, [System.Globalization.CultureInfo]::InvariantCulture)
    } catch {
        return 25
    }
    # 直接取整（舍去小数）
    return [int][math]::Round($v, 0, [System.MidpointRounding]::AwayFromZero)
}

#==============================================================================
# 工具函数：主视频流（v:0）真实平均码率
# 参数：$InputFile - 输入文件路径，$Duration - 容器时长(秒)
# 返回：主视频流平均码率 kbps；取不到记 0
# 用 v:0 的 packet=size 求和 ÷ 时长，得到真实视频字节，不读 stream.bit_rate
# （fMP4 / DASH 分片里 stream.bit_rate 是档位带宽声明，可能比实际字节高数倍）。
# 输出为紧凑 CSV 数字行，不进 JSON、不解码，中文路径不参与解析。
#==============================================================================
function Get-MainVideoBitrate {
    param([string]$InputFile, [double]$Duration)

    if ($Duration -le 0) { return 0 }
    $probe = Invoke-Ffprobe -Arguments @('-v', 'error', '-select_streams', 'v:0',
                                        '-show_entries', 'packet=size', '-of', 'csv=p=0', $InputFile)
    $bytes = 0.0
    foreach ($line in (([string]$probe.Out) -split "`n")) {
        $t = $line.Trim()
        if ($t -match '^\d+$') { $bytes += [double]$t }
    }
    if ($bytes -le 0) { return 0 }
    return [int][math]::Truncate($bytes * 8.0 / $Duration / 1000)
}

#==============================================================================
# 码率计算函数（基于分辨率）
# 参数：$1 - 宽度，$2 - 高度
# 返回：推荐的视频码率（kbps），已四舍五入到100的倍数
# 算法：基于720p (1280×720) 使用1300kbps的H.264基准，像素数线性缩放
#       HEVC码率 = H.264码率 × 0.8，最后四舍五入到100的倍数
#==============================================================================
function Calculate-Bitrate {
    param([int]$Width, [int]$Height)

    [long]$pixels = [long]$Width * [long]$Height

    # 配置防御：防止除零
    [long]$base = $bitrate_base; [long]$bp = $bitrate_base_pixels
    [long]$sp = $bitrate_small_pixels; [long]$ss = $bitrate_small_scale
    [long]$hs = $bitrate_high_scale; [long]$hevc = $bitrate_hevc_scale
    [long]$unit = $bitrate_round
    if ($bp -le 0) { $bp = 921600 }
    if ($unit -le 0) { $unit = 100 }
    if ($base -le 0) { $base = 1300 }
    if ($sp -le 0) { $sp = 1000000 }
    if ($ss -le 0) { $ss = 1000 }
    if ($hs -le 0) { $hs = 923 }
    if ($hevc -le 0) { $hevc = 800 }

    # 等效 H.264 码率 = 像素数 × 基准码率 ÷ 基准像素数 × 分辨率缩放
    [long]$scale = $hs
    if ($pixels -le $sp) { $scale = $ss }
    [long]$v1 = [long][math]::Floor([double]$pixels * $base / $bp)
    [long]$h264 = [long][math]::Floor([double]$v1 * $scale / 1000)

    # HEVC 效率提升
    if ($enc_hevc -eq 1) {
        $h264 = [long][math]::Floor([double]$h264 * $hevc / 1000)
    }

    # 四舍五入到 bitrate_round 的倍数；极小分辨率结果不低于一个取整步长，
    # 避免目标码率算成 0 后 -b:v 0k / -maxrate 0k 这类无效参数
    [long]$half = [long][math]::Floor($unit / 2)
    [long]$rate = [long][math]::Floor(($h264 + $half) / $unit) * $unit
    if ($rate -lt $unit) { $rate = $unit }
    return [int]$rate
}

#==============================================================================
# 计算关键帧间隔（GOP大小）
# 参数：$1 - 输出帧率
# 返回：GOP帧数
#==============================================================================
function Calculate-GopSize {
    param([int]$Fps)
    $gop = $Fps * $gop_multiplier
    if ($gop -lt 24) { $gop = 24 }
    elseif ($gop -gt 600) { $gop = 600 }
    return $gop
}

#==============================================================================
# 获取GOP相关编码参数（根据软/硬编码区分参数格式）
# 参数：$1 - GOP大小
# 返回：ffmpeg 的编码器参数部分字符串
#==============================================================================
function Get-GopParams {
    param([int]$Gop)
    if ($enc_cuda -eq 1) {
        # NVENC 参数：固定GOP，禁用场景检测（避免插入额外关键帧影响编码控制）
        return @('-g', "$Gop", '-no-scenecut', '1')
    }
    if ($enc_hevc -eq 1) {
        # libx265 参数：通过x265-params传递关键帧间隔，并禁用场景切换检测
        return @('-g', "$Gop", '-x265-params', "keyint=${Gop}:min-keyint=${Gop}:no-scenecut=1")
    }
    # libx264 参数：keyint_min 设置最小关键帧间隔，sc_threshold=0 禁用场景检测
    return @('-g', "$Gop", '-keyint_min', "$Gop", '-sc_threshold', '0')
}

#==============================================================================
# 日志记录函数：记录每条文件的处理状态到日志文件
# 参数：$1 - 文件名（标识），$2 - 状态（SUCCESS/ERROR/SKIPPED），$3 - 附加信息，$4 - 日志文件路径
# 说明：控制台保留彩色输出；日志文件写纯文本，不含 ANSI 转义符
#==============================================================================
function Log-Status {
    param([string]$Filename, [string]$Status, [string]$Message, [string]$LogFile)

    $ts = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    Append-Log $LogFile "[$ts] ${Status}: $Filename - $Message"

    switch ($Status) {
        'SUCCESS' { Append-Log $LogFile "[✓] 成功: $Filename" }
        'SKIPPED' { Append-Log $LogFile "[~] 跳过: $Filename - $Message" }
        'ERROR'   { Append-Log $LogFile "[✗] 错误: $Filename - $Message" }
    }
}

#==============================================================================
# 时间字符串 -> 秒数（支持 SS / MM:SS / HH:MM:SS；空或非法记 0）
# 用于把探测/预览起点换算成秒，再与 preview_at 偏移相加得到预览采样点
#==============================================================================
function Convert-TimeToSeconds {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return 0.0 }
    $parts = $Text.Split(':')
    if ($parts.Count -gt 3) { return 0.0 }
    $inv = [System.Globalization.CultureInfo]::InvariantCulture
    $v = 0.0
    foreach ($part in $parts) {
        $n = 0.0
        if (-not [double]::TryParse($part, [System.Globalization.NumberStyles]::Float, $inv, [ref]$n)) { return 0.0 }
        $v = $v * 60 + $n
    }
    if ($v -lt 0) { return 0.0 }
    return $v
}

#==============================================================================
# 全局裁剪窗口校验
# 参数：$Window - 窗口字符串 "(x,y,w,h)"，$SrcWidth / $SrcHeight - 源画面宽高
# 返回：合法时输出规范化后的 "(x,y,w,h)"；空 / 格式非法 / 超出画面输出空字符串
# 判定：四项均为非负整数，w、h 必须 >0，且 x+w≤源宽、y+h≤源高
#==============================================================================
function Test-CropWindow {
    param([string]$Window, [int]$SrcWidth, [int]$SrcHeight)

    if ([string]::IsNullOrWhiteSpace($Window)) { return '' }
    if ($Window -notmatch '^\((\d+),(\d+),(\d+),(\d+)\)$') { return '' }
    $x = [int]$Matches[1]; $y = [int]$Matches[2]
    $w = [int]$Matches[3]; $h = [int]$Matches[4]
    if ($w -le 0 -or $h -le 0) { return '' }
    if (($x + $w) -gt $SrcWidth -or ($y + $h) -gt $SrcHeight) { return '' }
    return "($x,$y,$w,$h)"
}

#==============================================================================
# 自动黑边探测函数
# 参数：$InputFile      - 输入文件路径
#       $SampleSecs     - 从片头采样的秒数（>0）
#       $BlackThreshold - 黑边亮度阈值（0-255），低于此值的边像素视为黑边
#       $StartTime      - 开始时间（如 00:01:44，可空）：有则从该处开始采样，否则从片头
# 返回："x,y,w,h" 字符串（如 "80,64,480,352"）；无黑边 / 探测失败返回空字符串
# 原理：片头取 SampleSecs 秒跑 cropdetect，对结果取众数去噪，再对齐到偶数
# 防线1：丢弃 w/h 为 0 的结果 —— 全黑帧（片头黑场/淡入淡出）会被滤镜判成"整帧皆黑边"
# 说明：cropdetect 自身按 16 像素块对齐输出，这里再做一次偶数对齐兜底（编码要求宽高为偶）
#==============================================================================
function Detect-Crop {
    param(
        [string]$InputFile,
        [int]$SampleSecs,
        [int]$BlackThreshold,
        [string]$StartTime = ''
    )

    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false

    if ($SampleSecs -le 0) { $SampleSecs = 5 }
    if ($BlackThreshold -lt 0) { $BlackThreshold = 0 }
    if ($BlackThreshold -gt 255) { $BlackThreshold = 255 }

    # cropdetect=阈值:对齐块数:重置帧数 —— limit 即黑边亮度阈值；
    # reset=1 表示每帧独立重算，由下方取众数去噪；reset=0 会跨帧累积最大内容区（只扩不缩），
    # 采样窗口开头短暂出现的转场 / 字幕会把边界永久拉宽，之后每帧重复打印同一个值，
    # 形成"高置信度"假象，取众数也救不了。
    $vf = "cropdetect=${BlackThreshold}:16:1"
    $ss = if ([string]::IsNullOrWhiteSpace($StartTime)) { '0' } else { $StartTime }
    $a = @('-ss', $ss, '-i', $InputFile, '-t', "$SampleSecs", '-vf', $vf, '-f', 'null', '-')
    Write-Host ("执行: ffmpeg " + (Format-CommandLine -Parts $a)) -ForegroundColor Blue

    # cropdetect 输出走 stderr，2>&1 合并后逐行解析
    $lines = New-Object -TypeName 'System.Collections.Generic.List[string]'
    & ffmpeg @a 2>&1 | ForEach-Object {
        [void]$lines.Add($_.ToString())
    }

    # 统计每个候选裁剪框出现次数，取众数（首帧/过渡帧的异常值会被自然过滤）
    $counts = @{}
    $maxCount = 0
    $bestCrop = ''
    foreach ($line in $lines) {
        if ($line -match 'cropdetect.*w:(\d+).*h:(\d+).*x:(\d+).*y:(\d+)') {
            $cw = [int]$Matches[1]
            $ch = [int]$Matches[2]
            $cx = [int]$Matches[3]
            $cy = [int]$Matches[4]
            # 防线1：丢弃全黑帧产生的 0 尺寸结果
            if ($cw -le 0 -or $ch -le 0) { continue }
            $key = "$cx,$cy,$cw,$ch"
            if (-not $counts.ContainsKey($key)) { $counts[$key] = 0 }
            $counts[$key]++
            if ($counts[$key] -gt $maxCount) {
                $maxCount = $counts[$key]
                $bestCrop = $key
            }
        }
    }

    if ([string]::IsNullOrEmpty($bestCrop)) {
        Write-Host "  黑边探测: 无有效采样帧，跳过" -ForegroundColor Blue
        return ''
    }

    # 对齐到偶数（视频编码普遍要求宽高为偶；cropdetect 已按 16 对齐，这里是兜底）
    $p = $bestCrop.Split(',')
    $cx = [int]$p[0]; $cy = [int]$p[1]; $cw = [int]$p[2]; $ch = [int]$p[3]
    if ($cx % 2 -ne 0) { $cx-- }
    if ($cy % 2 -ne 0) { $cy-- }
    if ($cw % 2 -ne 0) { $cw-- }
    if ($ch % 2 -ne 0) { $ch-- }
    if ($cx -lt 0) { $cx = 0 }
    if ($cy -lt 0) { $cy = 0 }

    Write-Host "  黑边探测: crop=$cx,$cy,$cw,$ch (阈值 ${BlackThreshold}, 置信度 ${maxCount})" -ForegroundColor Cyan
    return "$cx,$cy,$cw,$ch"
}

#==============================================================================
# 裁剪预览图生成函数
# 参数：$InputFile  - 视频路径
#       $Crop       - "x,y,w,h" 裁剪框
#       $Output     - 输出 PNG 路径
#       $AtSec      - 取第几秒的帧（相对剪切起点的偏移）
#       $Label      - 左上角标签（可空）
#       $StartSec   - 剪切起点秒数：有开始时间时从开始时间起算，否则从头
# 画面构成：整帧缩放 → 裁掉区压暗(black@0.55) → 保留区绿框 → 四角亮绿定位标 → 底部信息栏
# 说明：坐标按预览图缩放比例换算；失败只返回 $false，绝不影响主转码流程
#==============================================================================
function New-CropPreview {
    param(
        [string]$InputFile,
        [string]$Crop,
        [string]$Output,
        [int]$AtSec = 3,
        [string]$Label = '',
        [double]$StartSec = 0
    )

    $ErrorActionPreference = 'Continue'
    $PSNativeCommandUseErrorActionPreference = $false

    $cp = $Crop.Split(',')
    if ($cp.Count -lt 4) { return $false }
    $cx = [int]$cp[0]; $cy = [int]$cp[1]; $cw = [int]$cp[2]; $ch = [int]$cp[3]

    # 偶数对齐（与探测逻辑保持一致）
    if ($cx % 2 -ne 0) { $cx-- }
    if ($cy % 2 -ne 0) { $cy-- }
    if ($cw % 2 -ne 0) { $cw-- }
    if ($ch % 2 -ne 0) { $ch-- }
    if ($cx -lt 0) { $cx = 0 }
    if ($cy -lt 0) { $cy = 0 }

    # 源尺寸（复用 Get-VideoInfo，避免重复调 ffprobe）
    try {
        $vi = Get-VideoInfo -InputFile $InputFile
    } catch {
        return $false
    }
    $srcW = $vi.Width; $srcH = $vi.Height
    if ($srcW -le 0 -or $srcH -le 0) { return $false }

    # 裁剪框不得超出画面
    if ($cx + $cw -gt $srcW) { $cw = $srcW - $cx }
    if ($cy + $ch -gt $srcH) { $ch = $srcH - $cy }
    if ($cw -le 0 -or $ch -le 0) { return $false }

    # 预览图尺寸（最长边限制到 $preview_max，保持宽高比）
    $limit = $preview_max
    if ($limit -lt 320) { $limit = 320 }
    if ($srcW -ge $srcH) {
        $vw = $limit
        $vh = [int][math]::Round($srcH * $limit / $srcW)
    } else {
        $vh = $limit
        $vw = [int][math]::Round($srcW * $limit / $srcH)
    }
    if ($vw % 2 -ne 0) { $vw-- }
    if ($vh % 2 -ne 0) { $vh-- }
    if ($vw -le 0 -or $vh -le 0) { return $false }

    # 裁剪框换算到预览图坐标系
    $sx = $vw / [double]$srcW
    $sy = $vh / [double]$srcH
    $bx = [int][math]::Round($cx * $sx)
    $by = [int][math]::Round($cy * $sy)
    $bw = [int][math]::Round($cw * $sx)
    $bh = [int][math]::Round($ch * $sy)
    if ($bw -lt 8) { $bw = 8 }
    if ($bh -lt 8) { $bh = 8 }
    if ($bx + $bw -gt $vw) { $bw = $vw - $bx }
    if ($by + $bh -gt $vh) { $bh = $vh - $by }

    # 采样点不得超过时长（留 0.5s 余量，短片回退到中点）
    $at = $AtSec
    $dur = 0.0
    try { $dur = [double]$vi.Duration } catch { $dur = 0.0 }
    # 采样点：以剪切起点为基准，$at 是相对偏移；剩余时长不足时回退到剩余区间的中点
    # 绝对采样点 = 起点 + 偏移；无开始时间时起点为 0，即从片头算
    if ($StartSec -lt 0) { $StartSec = 0 }
    $span = $dur - $StartSec
    if ($span -lt 0) { $span = 0 }
    if ($span -gt 0.5) {
        if ($at -gt $span - 0.5) { $at = [int][math]::Round($span / 2) }
    } else {
        $at = 0
    }
    if ($at -lt 0) { $at = 0 }
    $absAt = ($StartSec + $at).ToString('0.###', [System.Globalization.CultureInfo]::InvariantCulture)

    $fsize = [int][math]::Round($vw / 55)
    if ($fsize -lt 12) { $fsize = 12 }

    # 信息栏文案
    $cutTop = $cy
    $cutBot = $srcH - $cy - $ch
    $cutLft = $cx
    $cutRgt = $srcW - $cx - $cw
    $info = "源 ${srcW}x${srcH} | 保留 ${cw}x${ch} @(${cx},${cy}) | 裁掉 上${cutTop} 下${cutBot} 左${cutLft} 右${cutRgt}"
    # 按字号估算可容纳字符数，超长则截断（避免文字溢出画面）
    $capChars = [int][math]::Floor(($vw - 28) / [math]::Max([int]($fsize * 0.62), 1))
    if ($info.Length -gt $capChars -and $capChars -gt 8) {
        $info = $info.Substring(0, $capChars)
    }
    $txt = $info
    if (-not [string]::IsNullOrEmpty($Label)) { $txt = "$Label  $info" }
    # drawtext 里需转义/剔除的字符（单引号会截断 filter 字符串）
    $txt = $txt -replace "'", '' -replace '%', ''

    # 组装滤镜链
    $chain = New-Object -TypeName 'System.Collections.Generic.List[string]'
    [void]$chain.Add("scale=${vw}:${vh}")

    # 1) 裁掉区压暗：上/下/左/右四条（black@0.55 半透明，仍能看到被裁掉的内容）
    $topH = $by
    $botY = $by + $bh
    $botH = $vh - $botY
    if ($topH -gt 0) { [void]$chain.Add("drawbox=x=0:y=0:w=${vw}:h=${topH}:color=black@0.55:t=fill") }
    if ($botH -gt 0) { [void]$chain.Add("drawbox=x=0:y=${botY}:w=${vw}:h=${botH}:color=black@0.55:t=fill") }
    if ($bx -gt 0) { [void]$chain.Add("drawbox=x=0:y=${by}:w=${bx}:h=${bh}:color=black@0.55:t=fill") }
    $rightX = $bx + $bw
    $rightW = $vw - $rightX
    if ($rightW -gt 0) { [void]$chain.Add("drawbox=x=${rightX}:y=${by}:w=${rightW}:h=${bh}:color=black@0.55:t=fill") }

    # 2) 保留区绿框
    [void]$chain.Add("drawbox=x=${bx}:y=${by}:w=${bw}:h=${bh}:color=green@0.9:t=3")

    # 3) 四角亮绿定位标（L 形，便于确认框线没被画面淹掉）
    $m = 10
    if ($vw -lt 900) { $m = 6 }
    $L = [int][math]::Round($bw / 6)
    if ($L -gt $m * 4) { $L = $m * 4 }
    if ($L -lt $m) { $L = $m }
    # 左上
    [void]$chain.Add("drawbox=x=${bx}:y=${by}:w=${L}:h=${m}:color=lime:t=fill")
    [void]$chain.Add("drawbox=x=${bx}:y=${by}:w=${m}:h=${L}:color=lime:t=fill")
    # 右下
    $rx1 = $bx + $bw - $L; $ry1 = $by + $bh - $m
    $rx2 = $bx + $bw - $m; $ry2 = $by + $bh - $L
    [void]$chain.Add("drawbox=x=${rx1}:y=${ry1}:w=${L}:h=${m}:color=lime:t=fill")
    [void]$chain.Add("drawbox=x=${rx2}:y=${ry2}:w=${m}:h=${L}:color=lime:t=fill")

    # 4) 底部信息栏
    $barH = [int][math]::Round($fsize * 2.1)
    $barY = $vh - $barH
    [void]$chain.Add("drawtext=text='${txt}':fontfile='${preview_font}':fontsize=${fsize}:fontcolor=white@0.9:x=14:y=$($barY + [int]($barH * 0.32))")

    $vf = $chain -join ','
    $a = @('-y', '-v', 'error', '-ss', $absAt, '-i', $InputFile,
           '-pix_fmt', 'rgba', '-frames:v', '1', '-vf', $vf, '-q:v', '2', $Output)
    Write-Host ("执行: ffmpeg " + (Format-CommandLine -Parts $a)) -ForegroundColor Blue

    & ffmpeg @a 2>&1 | Out-Null
    $ec = $LASTEXITCODE

    if ($ec -eq 0 -and (Test-Path -LiteralPath $Output)) { return $true }
    return $false
}

#==============================================================================
# 快速复制/剪切函数（不重新编码，直接复制流）
# 参数：$1 - 输入文件，$2 - 输出文件，$3 - 开始时间（可选），$4 - 结束时间（可选）
# 返回：0 成功，1 失败
# 优化：-ss 放在 -i 之前，实现快速 seek，避免完整解码
#==============================================================================
function Copy-Or-Cut-Video {
    param(
        [string]$InputFile,
        [string]$OutputFile,
        [string]$StartTime,
        [string]$EndTime
    )

    Write-Host "跳过编码，直接复制/剪切..." -ForegroundColor Blue

    # 构建命令：先指定开始时间（快速seek），再指定输入文件
    $a = New-Object -TypeName 'System.Collections.Generic.List[string]'
    if (-not [string]::IsNullOrEmpty($StartTime) -and $StartTime -ne '0') {
        [void]$a.Add('-ss'); [void]$a.Add($StartTime)
    }
    [void]$a.Add('-i'); [void]$a.Add($InputFile)
    if (-not [string]::IsNullOrEmpty($EndTime)) {
        [void]$a.Add('-to'); [void]$a.Add($EndTime)
    }

    # 流复制：保留全部视频流与音频流（使用?避免无对应流时报错）
    # 多视频流文件跳过编码时，绝不能只映射 0:v:0，否则第二条及之后的视频流会丢失
    [void]$a.Add('-c'); [void]$a.Add('copy')
    [void]$a.Add('-map'); [void]$a.Add('0:v?')
    [void]$a.Add('-map'); [void]$a.Add('0:a?')
    [void]$a.Add('-movflags'); [void]$a.Add('+faststart')
    [void]$a.Add('-y'); [void]$a.Add($OutputFile)

    $cap = Join-Path -Path $script:TempDir -ChildPath "ffmpeg_output_${PID}_copy.log"
    $ok = Invoke-Ffmpeg -Arguments $a.ToArray() -CaptureLog $cap -Label '复制/剪切'
    if ($ok) {
        Write-Host "复制/剪切完成" -ForegroundColor Green
        return $true
    }
    Write-Host "复制/剪切失败" -ForegroundColor Red
    return $false
}

#==============================================================================
# CRF/CQP 编码函数（兼容软件编码和NVENC硬件编码）
# 参数：$1 - 基础 ffmpeg 命令前缀（含输入、滤镜），$2 - 目标码率（用于maxrate限制），
#       $3 - 输出文件，$4 - 输出帧率
# 返回：0 成功，1 失败
#==============================================================================
function Encode-Crf {
    param(
        [string[]]$BaseArgs,
        [int]$TargetBitrate,
        [string]$OutputFile,
        [int]$Fps
    )

    Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') 开始CRF/CQP编码..." -ForegroundColor Yellow

    $gop = Calculate-GopSize -Fps $Fps
    $gopParams = Get-GopParams -Gop $gop

    Write-Host "编码参数: 质量值=$CRF_VALUE, 最大码率=${TargetBitrate}k, GOP=${gop}帧 (FPS: ${Fps})"

    $a = New-Object -TypeName 'System.Collections.Generic.List[string]'
    foreach ($x in $BaseArgs) { [void]$a.Add($x) }

    [void]$a.Add('-c:v'); [void]$a.Add($VIDEO_CODEC)
    foreach ($x in $gopParams) { [void]$a.Add($x) }

    # 根据软/硬编码添加不同的质量参数：NVENC使用 -cq 控制质量，软件编码使用 -crf
    if ($enc_cuda -eq 1) { [void]$a.Add('-cq') } else { [void]$a.Add('-crf') }
    [void]$a.Add($CRF_VALUE)
    [void]$a.Add('-maxrate'); [void]$a.Add("${TargetBitrate}k")
    [void]$a.Add('-bufsize'); [void]$a.Add("$($TargetBitrate * 2)k")

    # 音频编码
    [void]$a.Add('-c:a'); [void]$a.Add($AUDIO_CODEC)
    [void]$a.Add('-b:a'); [void]$a.Add($AUDIO_BITRATE)
    [void]$a.Add('-map'); [void]$a.Add('0:a?')

    # 输出容器特性：快速启动（faststart），HEVC需添加hvc1标签以确保兼容性
    [void]$a.Add('-movflags'); [void]$a.Add('+faststart')
    if ($enc_hevc -eq 1) { [void]$a.Add('-tag:v'); [void]$a.Add('hvc1') }
    [void]$a.Add('-y'); [void]$a.Add($OutputFile)

    $cap = Join-Path -Path $script:TempDir -ChildPath "ffmpeg_output_${PID}_crf.log"
    $ok = Invoke-Ffmpeg -Arguments $a.ToArray() -CaptureLog $cap -Label '编码'
    if ($ok) {
        Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') 编码成功" -ForegroundColor Green
        return $true
    }
    return $false
}

#==============================================================================
# 清理 2-pass 临时文件（等价原脚本 rm -f ffmpeg2pass-*.log / debug-*.log）
#==============================================================================
function Clear-2PassTemp {
    param([string]$PassLogPrefix, [string]$DebugPrefix)

    $dir  = Split-Path -Parent $PassLogPrefix
    $leaf = Split-Path -Leaf $PassLogPrefix
    Get-ChildItem -LiteralPath $dir -Filter "${leaf}*" -File -Force -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue

    $ddir  = Split-Path -Parent $DebugPrefix
    $dleaf = Split-Path -Leaf $DebugPrefix
    Get-ChildItem -LiteralPath $ddir -Filter "${dleaf}-*.log" -File -Force -ErrorAction SilentlyContinue |
        Remove-Item -Force -ErrorAction SilentlyContinue
}

#==============================================================================
# 2-pass 编码函数（仅软件编码，CUDA不支持）
# 参数：$1 - 基础 ffmpeg 命令前缀，$2 - 目标码率，$3 - 输出文件，$4 - 输出帧率
# 返回：0 成功，1 失败
#==============================================================================
function Encode-2Pass {
    param(
        [string[]]$BaseArgs,
        [int]$TargetBitrate,
        [string]$OutputFile,
        [int]$Fps
    )

    # CUDA模式下不应该调用此函数（已在外部判断）
    if ($enc_cuda -eq 1) {
        Write-Host "错误: CUDA模式下2-pass不被支持，该调用不应发生。" -ForegroundColor Red
        return $false
    }

    $gop = Calculate-GopSize -Fps $Fps
    $gopParams = Get-GopParams -Gop $gop

    Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') 开始2-pass编码..." -ForegroundColor Yellow
    Write-Host "编码参数: 目标码率=${TargetBitrate}k, GOP=${gop}帧 (FPS: ${Fps})"

    # 使用进程PID作为临时文件唯一后缀，防止并行处理时冲突
    $passLogPrefix = Join-Path -Path (Get-Location).Path -ChildPath "ffmpeg2pass-${PID}"
    $debugPrefix   = Join-Path -Path $script:TempDir -ChildPath "ffmpeg_output_${PID}"

    # 第一遍：分析视频，生成统计日志，不编码音频，输出到 NUL
    $p1 = New-Object -TypeName 'System.Collections.Generic.List[string]'
    foreach ($x in $BaseArgs) { [void]$p1.Add($x) }
    [void]$p1.Add('-c:v'); [void]$p1.Add($VIDEO_CODEC)
    foreach ($x in $gopParams) { [void]$p1.Add($x) }
    [void]$p1.Add('-b:v'); [void]$p1.Add("${TargetBitrate}k")
    [void]$p1.Add('-pass'); [void]$p1.Add('1')
    [void]$p1.Add('-passlogfile'); [void]$p1.Add($passLogPrefix)
    [void]$p1.Add('-an'); [void]$p1.Add('-f'); [void]$p1.Add('mp4')
    [void]$p1.Add('-y'); [void]$p1.Add('NUL')

    # 第二遍：使用第一遍的日志进行实际编码，同时加入音频
    $p2 = New-Object -TypeName 'System.Collections.Generic.List[string]'
    foreach ($x in $BaseArgs) { [void]$p2.Add($x) }
    [void]$p2.Add('-c:v'); [void]$p2.Add($VIDEO_CODEC)
    foreach ($x in $gopParams) { [void]$p2.Add($x) }
    [void]$p2.Add('-b:v'); [void]$p2.Add("${TargetBitrate}k")
    [void]$p2.Add('-pass'); [void]$p2.Add('2')
    [void]$p2.Add('-passlogfile'); [void]$p2.Add($passLogPrefix)
    [void]$p2.Add('-c:a'); [void]$p2.Add($AUDIO_CODEC)
    [void]$p2.Add('-b:a'); [void]$p2.Add($AUDIO_BITRATE)
    [void]$p2.Add('-map'); [void]$p2.Add('0:a?')
    [void]$p2.Add('-movflags'); [void]$p2.Add('+faststart')
    if ($enc_hevc -eq 1) { [void]$p2.Add('-tag:v'); [void]$p2.Add('hvc1') }
    [void]$p2.Add('-y'); [void]$p2.Add($OutputFile)

    # 执行第一遍
    Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') 开始第一次编码..." -ForegroundColor Yellow
    $ok1 = Invoke-Ffmpeg -Arguments $p1.ToArray() -CaptureLog "${debugPrefix}-1.log" -Label '第一次编码'
    if (-not $ok1) {
        Clear-2PassTemp -PassLogPrefix $passLogPrefix -DebugPrefix $debugPrefix
        return $false
    }
    Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') 第一次编码完成" -ForegroundColor Green

    # 执行第二遍
    Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') 开始第二次编码..." -ForegroundColor Yellow
    $ok2 = Invoke-Ffmpeg -Arguments $p2.ToArray() -CaptureLog "${debugPrefix}-2.log" -Label '第二次编码'
    if ($ok2) {
        Write-Host "$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') 编码成功" -ForegroundColor Green
    }
    Clear-2PassTemp -PassLogPrefix $passLogPrefix -DebugPrefix $debugPrefix
    return $ok2
}

#==============================================================================
# 自动缩放比例计算（仅用于文件夹模式且没有手动指定缩放比例的情况）
# 参数：$1 - 原始宽度，$2 - 原始高度
# 输出：如果触发缩放，打印 "分子 分母"；否则输出空字符串
# 逻辑：确定视频的较短边，若其大于 height_limit，则计算缩放到 height_refer 的比例
#==============================================================================
function Calculate-AutoScale {
    param([int]$Width, [int]$Height)

    if ([string]::IsNullOrEmpty($height_refer)) { return $null }

    if ($Height -gt $Width) {
        # 竖屏视频：宽度为较短边
        $reference = $Width
    } else {
        # 横屏或正方形：高度为较短边
        $reference = $Height
    }

    $limit = if ([string]::IsNullOrEmpty($height_limit)) { [int]::MaxValue } else { [int]$height_limit }
    if ($reference -gt $limit) {
        # 返回比例值：高度参考值 / 原始参考维度
        return "$height_refer $reference"
    }
    return $null
}

#==============================================================================
# 核心函数：处理单个视频文件
# 参数：$1 - 输入文件路径，$2 - 输出目录，$3 - 时间范围（如 [00:10:00-00:20:00]），
#       $4 - 裁剪参数（如 (x,y,w,h)），$5 - 手动缩放比例（如 <1/2>），$6 - 日志文件路径
# 返回：0 成功，1 失败
#==============================================================================
function Encode-Video {
    param(
        [string]$InputFile,
        [string]$OutputDir,
        [string]$TimeRange = '',
        [string]$CropParams = '',
        [string]$ScaleRatio = '',
        [string]$LogFile
    )

    # 提取文件名、基本名，生成输出路径（强制 .mp4 后缀）
    $filename  = [System.IO.Path]::GetFileName($InputFile)
    $basename  = [System.IO.Path]::GetFileNameWithoutExtension($filename)
    $outputFile = Join-Path -Path $OutputDir -ChildPath ($basename + '-encoded.mp4')
    Write-Host "开始处理: $filename" -ForegroundColor Green

    # 确定实际编码模式（CUDA下2-pass会被降级）
    if ($enc_cuda -eq 1 -and $enc_2pass -eq 1) {
        $actualMode = 'CQP（原2-pass已降级）'
    } elseif ($enc_2pass -eq 1) {
        $actualMode = '2-pass'
    } else {
        $actualMode = 'CRF/CQP'
    }
    Write-Host "编码配置: $CODEC_NAME, 模式: $actualMode"

    #---------------------------------------------------------------------
    # 1. 获取源文件信息
    #---------------------------------------------------------------------
    try {
        $info = Get-VideoInfo -InputFile $InputFile
    } catch {
        Log-Status $filename 'ERROR' '无法获取视频信息' $LogFile
        Write-Host "错误: 无法获取视频信息" -ForegroundColor Red
        return $false
    }

    if ($info.Width -eq 0 -or $info.Height -eq 0) {
        Log-Status $filename 'ERROR' '无效的视频分辨率' $LogFile
        Write-Host "错误: 无法获取视频信息" -ForegroundColor Red
        return $false
    }

    Write-Host "分辨率: $($info.Width)x$($info.Height), 时长: $($info.Duration)秒"
    # 判定用主视频流（v:0）真实平均码率，与目标视频码率同口径；
    # 取不到时回退「全部视频流合计」，方向保守（更容易触发重编码）
    $mainBitrate = Get-MainVideoBitrate -InputFile $InputFile -Duration ([double]$info.Duration)
    $bitrateSource = 'packet'
    if ($mainBitrate -le 0) {
        $mainBitrate = $info.Bitrate
        $bitrateSource = '合计回退'
    }
    $videoCount = [int]$info.VideoCount
    if ($videoCount -lt 1) { $videoCount = 1 }
    Write-Host "原始视频码率(主): ${mainBitrate}kbps [$bitrateSource] (全部视频流合计 $($info.Bitrate)kbps / ${videoCount}条, 总 $($info.TotalBitrate)kbps, 音频 $($info.AudioBitrate)kbps)"
    if ($videoCount -gt 1) {
        Write-Host "检测到 ${videoCount} 条视频流：判定按主视频流(v:0)；重编码时输出仅写入主视频流" -ForegroundColor Yellow
    }

    Write-Host "视频编码: $($info.Codec), 音频编码: $($info.AudioCodec)"

    # 获取帧率并判断是否需要降低
    $fps = Get-VideoFps -InputFile $InputFile
    Write-Host "原始帧率: ${fps}fps"

    $needReduceFps = $false
    $outputFps = $fps
    if (-not [string]::IsNullOrEmpty($fps_limit) -and $fps -gt [int]$fps_limit) {
        $needReduceFps = $true
        $outputFps = [int]$fps_limit
        Write-Host "帧率限制: ${fps_limit}fps (需要从${fps}fps降低)"
    }

    #---------------------------------------------------------------------
    # 2. 解析时间范围（用于剪切）
    #---------------------------------------------------------------------
    $startTime = ''
    $endTime   = ''
    if (-not [string]::IsNullOrEmpty($TimeRange) -and $TimeRange.Length -ge 2) {
        # 去掉外层方括号，按第一个 '-' 分割开始和结束时间
        $clean = $TimeRange.Substring(1, $TimeRange.Length - 2)
        $idx = $clean.IndexOf('-')
        if ($idx -ge 0) {
            $startTime = $clean.Substring(0, $idx)
            $endTime   = $clean.Substring($idx + 1)
            # 重命名输出文件，加上时间范围（将冒号替换为点号）
            $rangeFormatted = $clean -replace ':', '.'
            $outputFile = Join-Path -Path $OutputDir -ChildPath ($basename + '-encoded-' + $rangeFormatted + '.mp4')
        }
    }

    #---------------------------------------------------------------------
    # 3. 处理裁剪参数（crop）
    #---------------------------------------------------------------------
    $actualWidth  = $info.Width
    $actualHeight = $info.Height
    $filterChain  = ''

    # 黑边探测与裁剪预览的起始时间：剪切起始时间优先，否则取 crop_begin，否则从头
    $cropStart = '0'
    if (-not [string]::IsNullOrWhiteSpace($startTime)) {
        $cropStart = $startTime
    } elseif (-not [string]::IsNullOrWhiteSpace($crop_begin)) {
        $cropStart = $crop_begin

        # 仅取 crop_begin 值时校验：起点 + 探测/预览所需最大跨度不得超出视频时长
        $span = [math]::Max(5, [math]::Max($auto_crop, $preview_at))
        $beginSec = Convert-TimeToSeconds -Text $cropStart
        $durVal = 0.0
        try { $durVal = [double]::Parse([string]$info.Duration, [System.Globalization.CultureInfo]::InvariantCulture) } catch { }
        if ($beginSec + $span -gt $durVal) {
            $cropStart = '0'
            Write-Host "探测/预览起点超出时长，退回 0" -ForegroundColor Blue
        }
    }

    # 3.1 配置文件 (auto)：对该行单独启用自动黑边探测
    #     优先于全局裁剪窗口，且不依赖 auto_crop 开关；探测无效时不回落到全局窗口
    $forceAutoCrop = $false
    if ($CropParams -ieq '(auto)') {
        $CropParams = ''
        $forceAutoCrop = $true
        Write-Host "配置文件指定 (auto)：本行单独启用自动黑边探测" -ForegroundColor Blue
    }

    # 3.2 全局裁剪窗口：仅在该行未指定 (x,y,w,h) 时参与，优先级高于 auto_crop
    #     校验通过则复用手动裁剪的解析与滤镜拼接；不通过时 $CropParams 保持为空，
    #     下方 auto_crop 分支仍可继续生效
    if (-not $forceAutoCrop -and [string]::IsNullOrEmpty($CropParams) -and -not [string]::IsNullOrWhiteSpace($crop_window)) {
        $cwNorm = Test-CropWindow -Window $crop_window -SrcWidth $info.Width -SrcHeight $info.Height
        if (-not [string]::IsNullOrEmpty($cwNorm)) {
            $CropParams = $cwNorm
            Write-Host "全局裁剪窗口生效: $CropParams (源 $($info.Width)x$($info.Height))，应用" -ForegroundColor Blue
        } else {
            Write-Host "全局裁剪窗口无效：$crop_window (源 $($info.Width)x$($info.Height))，忽略" -ForegroundColor Yellow
        }
    }

    # 3.3 自动黑边探测：auto_crop>0 或该行指定 (auto)，且未手动指定 crop 时生效
    #     auto_crop 的值即采样秒数；(auto) 且 auto_crop=0 时用默认 5 秒
    #     探测失败/面积异常/裁剪量不足时保持 $CropParams 为空，走原逻辑
    #     全局裁剪窗口已生效时 $CropParams 非空，本分支自动跳过
    $detectSecs = $auto_crop
    if ($forceAutoCrop -and $detectSecs -le 0) { $detectSecs = 5 }
    if (($auto_crop -gt 0 -or $forceAutoCrop) -and [string]::IsNullOrEmpty($CropParams)) {
        Write-Host "自动黑边探测中 (采样 ${detectSecs}s, 阈值 ${crop_black})..." -ForegroundColor Yellow
        $detected = Detect-Crop -InputFile $InputFile -SampleSecs $detectSecs -BlackThreshold $crop_black -StartTime $cropStart

        if (-not [string]::IsNullOrEmpty($detected)) {
            $dc = $detected.Split(',')
            $dcX = [int]$dc[0]; $dcY = [int]$dc[1]
            $dcW = [int]$dc[2]; $dcH = [int]$dc[3]

            # 防线2：裁后面积不得小于原画面 10%，否则判定为整帧误检（全黑帧/极暗片）
            if ($dcW * $dcH -lt ($info.Width * $info.Height * 0.10)) {
                Write-Host "自动裁剪: 探测面积过小，判定误检，跳过" -ForegroundColor Blue
            } else {
                # 裁掉量取宽/高两个方向中较大的那个
                $cutW = $info.Width  - $dcW
                $cutH = $info.Height - $dcH
                $cut  = [math]::Max($cutW, $cutH)

                # 防线3：裁剪量阈值 —— 裁得太少不值得多一次重编码
                if ($cut -lt $crop_threshold) {
                    Write-Host "自动裁剪: 裁掉量 ${cut}px < ${crop_threshold}px，忽略" -ForegroundColor Blue
                } elseif ($cutW -le 0 -and $cutH -le 0) {
                    Write-Host "自动裁剪: 未发现黑边（探测尺寸≥原始尺寸），不裁剪" -ForegroundColor Blue
                } else {
                    # 包装成 (x,y,w,h) 复用下方手动 crop 的解析与滤镜拼接逻辑
                    $CropParams = "($dcX,$dcY,$dcW,$dcH)"
                    Write-Host "自动裁剪: 应用探测结果 $CropParams (裁掉 W=${cutW} H=${cutH})" -ForegroundColor Yellow
                }
            }
        } else {
            Write-Host "黑边探测无结果，跳过裁剪" -ForegroundColor Blue
        }
    }

    if (-not [string]::IsNullOrEmpty($CropParams) -and $CropParams.Length -ge 2) {
        $clean = $CropParams.Substring(1, $CropParams.Length - 2)
        $p = $clean.Split(',')
        if ($p.Count -lt 4) {
            Log-Status $filename 'ERROR' '裁剪参数格式不正确' $LogFile
            Write-Host "错误: 裁剪参数格式不正确" -ForegroundColor Red
            return $false
        }
        $actualWidth  = [int]$p[2]
        $actualHeight = [int]$p[3]
        $filterChain  = "crop=$($p[2]):$($p[3]):$($p[0]):$($p[1])"
        Write-Host "裁剪后分辨率: ${actualWidth}x${actualHeight}"
    }

    # 3.4 裁剪预览图：只要 $crop_preview=1 且本次确有裁剪就生成，
    #     覆盖配置文件指定 / 全局裁剪窗口 / 自动黑边探测三种来源；
    #     起点由剪切起始时间或 crop_begin 决定，否则从头算；生成失败只告警，不影响主转码流程
    if ($crop_preview -eq 1 -and -not [string]::IsNullOrEmpty($CropParams) -and $CropParams.Length -ge 2) {
        try {
            $pvClean = $CropParams.Substring(1, $CropParams.Length - 2)
            $pvStart = 0.0
            if (-not [string]::IsNullOrWhiteSpace($cropStart)) { $pvStart = Convert-TimeToSeconds -Text $cropStart }
            $pvName = $baseName + '_裁剪预览.png'
            $pvPath = Join-Path -Path $OutputDir -ChildPath $pvName
            $pvOk = New-CropPreview -InputFile $InputFile -Crop $pvClean `
                                    -Output $pvPath -AtSec $preview_at -Label '裁剪预览' -StartSec $pvStart
            if ($pvOk) {
                Write-Host "裁剪预览: $pvPath" -ForegroundColor Cyan
            } else {
                Write-Host "裁剪预览生成失败，跳过（不影响转码）" -ForegroundColor Yellow
            }
        } catch {
            Write-Host "裁剪预览生成异常，跳过（不影响转码）: $($_.Exception.Message)" -ForegroundColor Yellow
        }
    }
 #---------------------------------------------------------------------
    # 4. 处理缩放参数（手动指定 或 自动缩放）
    #---------------------------------------------------------------------
    $scaledWidth  = $actualWidth
    $scaledHeight = $actualHeight
    $needScale = $false
    $autoScaleApplied = $false

    if (-not [string]::IsNullOrEmpty($ScaleRatio) -and $ScaleRatio.Length -ge 2) {
        # 手动缩放比例（来自配置文件）
        $clean = $ScaleRatio.Substring(1, $ScaleRatio.Length - 2)
        if ($clean -match '^(\d+)/(\d+)$') {
            $num = [int]$Matches[1]
            $den = [int]$Matches[2]
            if ($den -eq 0) {
                Write-Host "错误: 缩放分母不能为0" -ForegroundColor Red
                return $false
            }
            if ($num -ne 1 -or $den -ne 1) {
                $needScale = $true
                $scaledWidth  = [int][math]::Floor($actualWidth  * $num / $den)
                $scaledHeight = [int][math]::Floor($actualHeight * $num / $den)
                # 确保宽度和高度为偶数（视频编码普遍要求）
                if ($scaledWidth  % 2 -ne 0) { $scaledWidth-- }
                if ($scaledHeight % 2 -ne 0) { $scaledHeight-- }
                # 追加到滤镜链
                if ([string]::IsNullOrEmpty($filterChain)) {
                    $filterChain = "scale=${scaledWidth}:${scaledHeight}"
                } else {
                    $filterChain = "$filterChain,scale=${scaledWidth}:${scaledHeight}"
                }
                Write-Host "手动缩放比例: ${num}/${den}"
                Write-Host "缩放后分辨率: ${scaledWidth}x${scaledHeight}"
            }
        }
    }
    elseif ([string]::IsNullOrEmpty($CropParams)) {
        # 文件夹模式且无手动缩放、无裁剪：尝试自动缩放
        $auto = Calculate-AutoScale -Width $actualWidth -Height $actualHeight
        if (-not [string]::IsNullOrEmpty($auto)) {
            $parts = $auto.Split(' ')
            $hr = [int]$parts[0]
            $needScale = $true
            $autoScaleApplied = $true

            # 根据视频方向计算缩放后的实际尺寸（保持宽高比）
            if ($actualHeight -gt $actualWidth) {
                # 竖屏：将宽度缩放到 height_refer
                $scaledWidth  = $hr
                $scaledHeight = [int][math]::Floor($actualHeight * $hr / $actualWidth)
            } else {
                # 横屏：将高度缩放到 height_refer
                $scaledHeight = $hr
                $scaledWidth  = [int][math]::Floor($actualWidth * $hr / $actualHeight)
            }

            # 确保偶数
            if ($scaledWidth  % 2 -ne 0) { $scaledWidth-- }
            if ($scaledHeight % 2 -ne 0) { $scaledHeight-- }

            if ([string]::IsNullOrEmpty($filterChain)) {
                $filterChain = "scale=${scaledWidth}:${scaledHeight}"
            } else {
                $filterChain = "$filterChain,scale=${scaledWidth}:${scaledHeight}"
            }

            Write-Host "自动缩放: 较短边 > ${height_limit}px，缩放到 ${hr}px"
            Write-Host "缩放后分辨率: ${scaledWidth}x${scaledHeight}"
        }
    }

    #---------------------------------------------------------------------
    # 5. 应用帧率限制（添加fps滤镜）
    #---------------------------------------------------------------------
    if ($needReduceFps) {
        if ([string]::IsNullOrEmpty($filterChain)) {
            $filterChain = "fps=$outputFps"
        } else {
            $filterChain = "$filterChain,fps=$outputFps"
        }
        Write-Host "帧率限制: 从${fps}fps降低到${outputFps}fps"
    }

    #---------------------------------------------------------------------
    # 6. 计算目标码率（基于最终缩放后的分辨率）
    #---------------------------------------------------------------------
    # 目标视频轨码率（由分辨率基准推算，不含音频）
    $targetBitrate = Calculate-Bitrate -Width $scaledWidth -Height $scaledHeight
    Write-Host "目标视频码率: ${targetBitrate}kbps"

    #---------------------------------------------------------------------
    # 7. 是否需要重新编码判断
    #    满足以下任一条件时必须编码：
    #    a) 需要缩放/裁剪/帧率降低
    #    b) 主视频流码率 > 目标视频码率 × bitrate_skip_ratio/100
    #    否则直接复制流
    #---------------------------------------------------------------------
    $needEncode = $true
    if ($needScale -or -not [string]::IsNullOrEmpty($CropParams) -or $needReduceFps) {
        $needEncode = $true
        if ($needScale)                                     { Write-Host "需要缩放，重新编码" -ForegroundColor Yellow }
        if (-not [string]::IsNullOrEmpty($CropParams))      { Write-Host "需要裁剪，重新编码" -ForegroundColor Yellow }
        if ($needReduceFps)                                 { Write-Host "需要降低帧率，重新编码" -ForegroundColor Yellow }
    }
    elseif ($mainBitrate -gt 0) {
        # 同口径比较：主视频流码率 vs 目标视频码率
        [int]$ratio = $bitrate_skip_ratio
        if ($ratio -le 0) { $ratio = 120 }
        $threshold = [int]([math]::Floor($targetBitrate * $ratio / 100))
        $ratioText = ([double]$ratio / 100).ToString('0.##', [System.Globalization.CultureInfo]::InvariantCulture)
        if ($mainBitrate -gt $threshold) {
            $needEncode = $true
            Write-Host "重新编码: 主视频流码率(${mainBitrate}kbps) > 目标视频码率(${targetBitrate}kbps) × ${ratioText}" -ForegroundColor Yellow
        } else {
            $needEncode = $false
            Write-Host "跳过编码: 主视频流码率(${mainBitrate}kbps) ≤ 目标视频码率(${targetBitrate}kbps) × ${ratioText}" -ForegroundColor Blue
        }
    } else {
        Write-Host "无法获取原始码率，重新编码" -ForegroundColor Yellow
        $needEncode = $true
    }

    # 如果仅探测，直接返回
    if ($only_probe -eq 1) {
        return $true
    }
    Write-Host "输出到: $outputFile"

    # 如果无需编码，直接复制/剪切
    if (-not $needEncode) {
        if (Copy-Or-Cut-Video -InputFile $InputFile -OutputFile $outputFile -StartTime $startTime -EndTime $endTime) {
            Log-Status $filename 'SUCCESS' '直接复制完成' $LogFile
            Write-Host "处理完成" -ForegroundColor Green
            return $true
        }
        Log-Status $filename 'ERROR' '直接复制失败' $LogFile
        Write-Host "处理失败" -ForegroundColor Red
        return $false
    }

    #---------------------------------------------------------------------
    # 8. 构建编码命令基础部分
    #    -ss 放在 -i 之前以实现快速 seek
    #---------------------------------------------------------------------
    $base = New-Object -TypeName 'System.Collections.Generic.List[string]'
    [void]$base.Add('-i'); [void]$base.Add($InputFile)
    if (-not [string]::IsNullOrEmpty($startTime) -and $startTime -ne '0') {
        [void]$base.Add('-ss'); [void]$base.Add($startTime)
    }
    if (-not [string]::IsNullOrEmpty($endTime)) {
        [void]$base.Add('-to'); [void]$base.Add($endTime)
    }

    # 滤镜和映射：若存在滤镜链，使用 -filter_complex 并映射输出标签 [v]
    if (-not [string]::IsNullOrEmpty($filterChain)) {
        [void]$base.Add('-filter_complex'); [void]$base.Add($filterChain + '[v]')
        [void]$base.Add('-map'); [void]$base.Add('[v]')
    } else {
        # 无滤镜时直接映射第一个视频流
        [void]$base.Add('-map'); [void]$base.Add('0:v:0')
    }

    #---------------------------------------------------------------------
    # 9. 根据编码模式选择执行函数（CUDA下强制使用CRF/CQP）
    #---------------------------------------------------------------------
    $actual2pass = $enc_2pass
    if ($enc_cuda -eq 1 -and $enc_2pass -eq 1) {
        Write-Host "警告: CUDA不支持2-pass，将采用CQP恒定质量模式" -ForegroundColor Yellow
        $actual2pass = 0
    }

    if ($actual2pass -eq 1) {
        $ok = Encode-2Pass -BaseArgs $base.ToArray() -TargetBitrate $targetBitrate -OutputFile $outputFile -Fps $outputFps
    } else {
        $ok = Encode-Crf   -BaseArgs $base.ToArray() -TargetBitrate $targetBitrate -OutputFile $outputFile -Fps $outputFps
    }

    #---------------------------------------------------------------------
    # 10. 记录结果
    #---------------------------------------------------------------------
    if ($ok) {
        Log-Status $filename 'SUCCESS' '编码完成' $LogFile
        Write-Host "编码完成: $filename" -ForegroundColor Green
    } else {
        Log-Status $filename 'ERROR' '编码过程失败' $LogFile
        Write-Host "编码失败: $filename" -ForegroundColor Red
    }

    Write-Host ""
    return $ok
}

#==============================================================================
# 主函数：程序入口
#==============================================================================
function main {
    $cli = @($args)   # 复制脚本的位置参数，避免与函数内 $args 混淆

    # 显示当前配置
    Write-Host "=== 视频转码脚本 ===" -ForegroundColor Green
    Write-Host "视频编码: $CODEC_NAME"
    if ($enc_cuda -eq 1) { Write-Host "硬件加速: CUDA (NVENC)" }
    $modeText = if ($enc_2pass -eq 1 -and $enc_cuda -eq 0) { '2-pass' } else { 'CRF/CQP' }
    Write-Host "编码模式: $modeText"
    Write-Host "音频编码: $AUDIO_CODEC $AUDIO_BITRATE"
    Write-Host "码率基准: 视频轨: ${bitrate_base}kbps@${bitrate_base_pixels}px, HEVC=${bitrate_hevc_scale}/1000"
    if (-not [string]::IsNullOrEmpty($height_refer)) {
        Write-Host "高度参考: ${height_refer}px (限制: ${height_limit}px)"
    }
    if (-not [string]::IsNullOrEmpty($fps_limit)) {
        Write-Host "帧率限制: ${fps_limit}fps"
    }
    if (-not [string]::IsNullOrWhiteSpace($crop_window)) {
        Write-Host "全局裁剪: $crop_window"
    }
    if (-not [string]::IsNullOrWhiteSpace($crop_begin)) {
        Write-Host "探测/预览起点: $crop_begin （无剪切起始时间时生效）"
    }
    if ($auto_crop -gt 0) {
        $pvTip = if ($crop_preview -eq 1) { "开" } else { "关" }
        Write-Host "自动黑边裁剪: 开启 (采样 ${auto_crop}s, 黑边阈值 ${crop_black}, 最小裁剪 ${crop_threshold}px, 预览图 ${pvTip})"
    }
    Write-Host ""

    # 参数检查：必须提供两个参数
    if ($cli.Count -ne 2) { Show-Help }

    $inputPath = [string]$cli[0]
    $outDir    = [string]$cli[1]

    # 若输出目录不存在则创建
    if (-not (Test-Path -LiteralPath $outDir -PathType Container)) {
        [void][System.IO.Directory]::CreateDirectory($outDir)
        Write-Host "创建输出目录: $outDir"
    }

    # 创建日志文件（带时间戳，存储在输出目录中）
    $logFile = Join-Path -Path $outDir -ChildPath ("encode_" + (Get-Date -Format 'yyyyMMdd_HHmmss') + '.log')
    Write-Host "日志文件: $logFile" -ForegroundColor Magenta
    Append-Log $logFile ("转码任务开始: " + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
    Append-Log $logFile "输入: $inputPath"
    Append-Log $logFile "输出目录: $outDir"
    Append-Log $logFile "配置: $CODEC_NAME, 模式: $modeText"
    if (-not [string]::IsNullOrEmpty($height_refer)) {
        Append-Log $logFile "高度参考: ${height_refer}px (限制: ${height_limit}px)"
    }
    if (-not [string]::IsNullOrEmpty($fps_limit)) {
        Append-Log $logFile "帧率限制: ${fps_limit}fps"
    }
    Append-Log $logFile "码率基准: 视频轨: ${bitrate_base}kbps@${bitrate_base_pixels}px, HEVC=${bitrate_hevc_scale}/1000, 跳过阈值=${bitrate_skip_ratio}%"
    if (-not [string]::IsNullOrWhiteSpace($crop_window)) {
        Append-Log $logFile "全局裁剪: $crop_window"
    }
    if (-not [string]::IsNullOrWhiteSpace($crop_begin)) {
        Append-Log $logFile "探测/预览起点: $crop_begin （无剪切起始时间时生效）"
    }
    Append-Log $logFile ''
    #---------------------------------------------------------------------
    # 检查必要的依赖工具（jq / bc 已由 PowerShell 原生替代，无需安装）
    #---------------------------------------------------------------------
    foreach ($tool in @('ffmpeg', 'ffprobe')) {
        $cmd = Get-Command $tool -ErrorAction SilentlyContinue
        if ($null -eq $cmd) {
            Write-Host "错误: $tool 未安装或未加入 PATH" -ForegroundColor Red
            Log-Status 'SYSTEM' 'ERROR' "$tool 未安装或未加入 PATH" $logFile
            Write-Host "请安装 ffmpeg 的 Windows 构建（含 ffprobe），并把 bin 目录加入 PATH"
            exit 1
        }
        if ($tool -eq 'ffprobe') { $script:FfprobePath = $cmd.Source }
    }

    #---------------------------------------------------------------------
    # 构建待处理文件列表
    # - 若输入是目录：递归搜索所有支持的视频文件
    # - 若输入是文件：视为配置文件，逐行解析
    #---------------------------------------------------------------------
    $fileList = New-Object -TypeName 'System.Collections.Generic.List[string]'
    $parseLine = $false

    if (Test-Path -LiteralPath $inputPath -PathType Container) {
        Write-Host "处理目录: $inputPath" -ForegroundColor Green

        # 常见视频扩展名列表（不区分大小写，等价 find -iname）
        $exts = @('mp4','avi','mkv','mov','wmv','flv','webm','m4v','mpg','mpeg','ts',
                  '3gp','f4v','rmvb','rm','asf','vob','dat','mts','m2ts')

        foreach ($ext in $exts) {
            Get-ChildItem -LiteralPath $inputPath -Recurse -File -Force -Filter "*.$ext" -ErrorAction SilentlyContinue |
                Where-Object { $_.Extension -ieq ".$ext" } |
                ForEach-Object { [void]$fileList.Add($_.FullName) }
        }
    }
    elseif (Test-Path -LiteralPath $inputPath -PathType Leaf) {
        Write-Host "处理配置文件: $inputPath" -ForegroundColor Green
        $parseLine = $true

        $lineNumber = 0
        foreach ($line in (Get-Content -LiteralPath $inputPath)) {
            $lineNumber++
            $trimmed = ([string]$line).Trim()

            # 跳过空行和注释行（以#开头）
            if ([string]::IsNullOrEmpty($trimmed) -or $trimmed.StartsWith('#')) { continue }

            if ($trimmed -match $script:LinePattern) {
                $fname = ([string]$Matches[1]).Trim()
                if (-not (Test-Path -LiteralPath $fname -PathType Leaf)) {
                    Write-Host "错误 (第${lineNumber}行): 文件不存在 - $fname" -ForegroundColor Red
                    Log-Status $fname 'ERROR' "第${lineNumber}行: 文件不存在" $logFile
                    continue
                }
                [void]$fileList.Add($trimmed)
            } else {
                Write-Host "错误 (第${lineNumber}行): 格式不正确" -ForegroundColor Red
                Log-Status "LINE $lineNumber" 'ERROR' "格式不正确: $trimmed" $logFile
            }
        }
    }
    else {
        Write-Host "错误: 输入不存在" -ForegroundColor Red
        Show-Help
    }

    #---------------------------------------------------------------------
    # 依次处理每个文件
    #---------------------------------------------------------------------
    $total = $fileList.Count
    $count = 0
    $successCount = 0
    $errorCount = 0
    Write-Host "需要处理 $total 个视频文件"

    foreach ($file in $fileList) {
        $count++
        Write-Host "==================== $count/$total ====================" -ForegroundColor Cyan

        try {
            if (-not $parseLine) {
                # 目录模式：直接传递文件路径
                if (-not (Test-Path -LiteralPath $file -PathType Leaf)) {
                    Write-Host "错误: 文件不存在 - $file" -ForegroundColor Red
                    Log-Status $file 'ERROR' '文件不存在' $logFile
                    $errorCount++
                    continue
                }
                Write-Host "文件: $file" -ForegroundColor Yellow

                # 单文件失败不影响后续文件（等价 set +e / set -e）
                $ok = Encode-Video -InputFile $file -OutputDir $outDir -LogFile $logFile
            }
            else {
                # 配置文件模式：再次解析行内容，提取各个参数
                if ($file -match $script:LinePattern) {
                    $fname       = ([string]$Matches[1]).Trim()
                    $timeRange   = [string]$Matches[2]
                    $cropParams  = [string]$Matches[3]
                    $scaleRatio  = [string]$Matches[4]

                    if (-not (Test-Path -LiteralPath $fname -PathType Leaf)) {
                        Write-Host "错误: 文件不存在 - $fname" -ForegroundColor Red
                        Log-Status $fname 'ERROR' '文件不存在' $logFile
                        $errorCount++
                        continue
                    }

                    Write-Host "文件: $fname" -ForegroundColor Yellow
                    if (-not [string]::IsNullOrEmpty($timeRange))  { Write-Host "时间范围: $timeRange" -ForegroundColor Yellow }
                    if (-not [string]::IsNullOrEmpty($cropParams))  { Write-Host "裁剪参数: $cropParams" -ForegroundColor Yellow }
                    if (-not [string]::IsNullOrEmpty($scaleRatio))  { Write-Host "缩放比例: $scaleRatio" -ForegroundColor Yellow }

                    $ok = Encode-Video -InputFile $fname -OutputDir $outDir -TimeRange $timeRange -CropParams $cropParams -ScaleRatio $scaleRatio -LogFile $logFile
                }
                else {
                    # 安全兜底：正常情况下不会执行到这里
                    Write-Host "错误: 无法解析行 - $file" -ForegroundColor Red
                    Log-Status 'LINE' 'ERROR' "无法解析: $file" $logFile
                    $errorCount++
                    continue
                }
            }

            if ($ok) { $successCount++ } else { $errorCount++ }
        }
        catch {
            Write-Host "错误: $($_.Exception.Message)" -ForegroundColor Red
            Log-Status $file 'ERROR' "处理异常: $($_.Exception.Message)" $logFile
            $errorCount++
        }

        # 文件之间增加空行提高可读性
        if ($count -lt $total) { Write-Host "" }
    }

    #---------------------------------------------------------------------
    # 输出最终统计信息
    #---------------------------------------------------------------------
    Write-Host "================================================" -ForegroundColor Cyan
    Write-Host "任务完成统计:" -ForegroundColor Green
    Write-Host "总共处理: $total 个文件"
    Write-Host "成功: $successCount" -ForegroundColor Green
    Write-Host "失败: $errorCount" -ForegroundColor Red
    Write-Host "日志文件: $logFile" -ForegroundColor Magenta

    # 同时写入日志文件
    Append-Log $logFile ''
    Append-Log $logFile '任务完成统计:'
    Append-Log $logFile "总共处理: $total 个文件"
    Append-Log $logFile "成功: $successCount"
    Append-Log $logFile "失败: $errorCount"
    Append-Log $logFile ("转码任务结束: " + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))

    Write-Host "所有任务完成！" -ForegroundColor Green
}

# 脚本入口（等价 main "$@"）
main @args
