#!/bin/bash
#==============================================================================
# 脚本功能：批量视频转码
# 用法：
#   ./video_convert.sh <输入目录> <输出目录>    # 处理目录下所有视频文件
#   ./video_convert.sh <配置文件> <输出目录>    # 按配置文件逐行处理
#==============================================================================

#==============================================================================
# 编码配置选项（用户可根据需求修改以下变量）
#==============================================================================

# 视频编码器选择
enc_hevc=1          # 0 = H.264 / 1 = HEVC (H.265)
                    # 注意：此选项影响软编码和硬编码的编码器选择

# 编码模式选择
enc_2pass=1         # 0 = CRF恒定质量模式（单次编码）
                    # 1 = 2-pass恒定码率模式（两次编码）
                    # 注意：CUDA硬件编码不支持真正的2-pass，启用时自动降级为CQP

# 是否启用CUDA硬件加速编码
enc_cuda=0          # 0 = 纯软件编码（libx264/libx265）
                    # 1 = CUDA硬件编码（h264_nvenc/hevc_nvenc）
                    # 前提：系统需安装NVIDIA驱动及支持NVENC的GPU

# 高度参考值配置（仅用于文件夹批量处理模式）
height_refer=1080   # 参考高度（单位：像素）
                    # 当视频较短边大于height_limit时，将自动缩放到此高度
                    # 设置为空字符串 "" 则不限制

height_limit=1100   # 触发自动缩放的高度阈值（单位：像素）
                    # 较短边超过该值才会进行缩放

# 帧率限制配置
fps_limit=30        # 帧率上限（单位：fps）
                    # 当视频原始帧率高于此值时，自动降低到该值
                    # 设置为空字符串 "" 则保留原始帧率

# GOP倍率设置
gop_multiplier=2    # GOP设置为FPS的几倍，默认约2秒的帧数，范围[24,600]

# CRF / CQP 质量值
CRF_VALUE="23"      # - 软件编码（libx264/libx265）：0-51，值越小质量越高，23为默认
                    # - 硬件编码（NVENC）：-cq 参数范围可能不同，但此处通用值23通常有效

# 码率基准（按分辨率线性推算【视频轨】目标码率，单位 kbps）
# 推算结果直接用于 -b:v / -maxrate，不含音频；音频由 AUDIO_BITRATE 独立给定。
bitrate_base=1300            # 720p (1280×720) 对应的 H.264 视频基准码率
bitrate_base_pixels=921600   # 基准像素数（1280×720）
bitrate_small_pixels=1000000 # 低于该像素数视为小分辨率
bitrate_small_scale=1000     # 小分辨率缩放（千分比，1000=不缩放）
bitrate_high_scale=923       # 高分辨率缩放（千分比，923≈12/13，即 1200kbps@720p）
bitrate_hevc_scale=800       # HEVC 相对 H.264 的码率（千分比，800=80%）
bitrate_round=100            # 结果取整步长（kbps）
bitrate_skip_ratio=120       # 主视频流码率超过目标视频码率的该百分比才重新编码（120=1.2 倍）

# 音频编码器及码率（统一使用AAC 64kbps，兼容性好）
AUDIO_CODEC="aac"
AUDIO_BITRATE="64k"

# 仅探测
only_probe=0        # 0 = 探测并执行编码；1 = 仅探测不编码

# 全局裁剪窗口（格式 "(x,y,w,h)"，对整个任务生效）
# 优先级：配置文件中该行指定的 (x,y,w,h) > 本项 > auto_crop 自动黑边探测
# 留空 ""、格式非法或窗口超出源画面（x+w>宽 / y+h>高）时本项不生效；
# 此时若 auto_crop>0，自动黑边探测仍按原逻辑继续生效。
# 示例：crop_window="(400,0,480,720)"
crop_window=""

# 黑边探测与裁剪预览的起始时间（与剪切起始时间解耦，格式 SS / MM:SS / HH:MM:SS）
# 仅影响探测与预览，不改变剪切起点；有剪切起始时间时优先用它，否则取本项，两者都为空则从头开始。
# 仅当使用本项时，起点 + max(5, auto_crop, preview_at) 超出视频时长才自动退回 0。
crop_begin=""

# 自动黑边探测（仅在没有手动指定 crop 参数时生效）
# 配置文件中裁剪参数写 (auto) 时，对该行单独启用自动探测，不受 auto_crop 开关限制
auto_crop=0         # 0 = 关闭自动探测
                    # >0 = 开启，值为「从片头采样的秒数」（如 5 表示采样前 5 秒）
                    # 手动指定了 (x,y,w,h) 时本选项被忽略；写 (auto) 则只对该行强制探测
                    # (auto) 且 auto_crop=0 时按默认 5 秒采样
                    # 采样越久结果越稳，但启动越慢；黑边若仅出现在片尾需调大
crop_black=32       # 黑边判定阈值（0-255）：边像素亮度低于此值才算黑边
                    # 深灰边裁不掉 → 调大；暗场景画面被误裁 → 调小
crop_threshold=16   # 最小裁剪量（像素）：裁掉的宽度/高度取较大者，达到此值才真裁
                    # 几像素的安慰性裁剪没意义还多一次重编码，可调大到 32
                    # 想更激进地裁 → 调小到 8
# 裁剪预览图（把探测结果画到一帧实拍画面上，肉眼确认裁得对不对）
crop_preview=1      # 0 = 不生成；1 = 只要本次发生裁剪就生成一张 PNG
                    # 覆盖配置文件指定、全局裁剪窗口、自动黑边探测三种来源
                    # 绿框内=保留画面，压暗区=将被裁掉，底部信息栏给出各边裁掉量
preview_at=3        # 取第几秒的帧做预览（超出时长会自动回退到中点）
preview_max=1280    # 预览图最长边（像素），4K 源也不会出超大图
preview_font="/usr/share/fonts/truetype/wqy/wqy-microhei.ttc"   # 预览图用字体（需支持中文）

# ffprobe 只输出用到的字段，不输出 filename / tags / chapters / disposition。
# 输出恒定几百字节且为 ASCII，中文路径不会进入 JSON，也不会触发解析长度上限。
# stream=bit_rate 仅供【音频流】取码率；视频流的 bit_rate 不参与任何计算
# （fMP4 / DASH 分片里它是封装器声明的档位带宽，可能比实际字节高数倍）。
FFPROBE_ENTRIES="stream=codec_type,codec_name,width,height,r_frame_rate,duration,bit_rate:format=duration,bit_rate,size,format_name"

# 设定严格错误处理：遇到未捕获的错误时立即退出
# （但会在单文件处理循环内临时关闭，以允许继续处理后续文件）
set -e

#==============================================================================
# 终端颜色定义（用于美化输出）
#==============================================================================
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # 恢复默认颜色

#==============================================================================
# 根据配置选择编码器及相关显示名称
# 优先级：enc_cuda 覆盖软/硬编码器选择
#==============================================================================
if [ $enc_cuda -eq 1 ]; then
    if [ $enc_hevc -eq 1 ]; then
        VIDEO_CODEC="hevc_nvenc"
        CODEC_NAME="HEVC (H.265 NVENC)"
    else
        VIDEO_CODEC="h264_nvenc"
        CODEC_NAME="H.264 (NVENC)"
    fi
else
    if [ $enc_hevc -eq 1 ]; then
        VIDEO_CODEC="libx265"
        CODEC_NAME="HEVC (H.265)"
    else
        VIDEO_CODEC="libx264"
        CODEC_NAME="H.264"
    fi
fi

#==============================================================================
# 帮助信息函数
# 显示当前配置及使用方法
#==============================================================================
show_help() {
    echo "视频批量转码脚本"
    echo "当前配置: $CODEC_NAME, 编码模式: $([ $enc_2pass -eq 1 ] && echo "2-pass" || echo "CRF")"
    if [ $enc_cuda -eq 1 ]; then
        echo "硬件加速: CUDA (NVENC)"
    fi
    if [ -n "$height_refer" ]; then
        echo "高度参考: ${height_refer}px (限制: ${height_limit}px)"
    fi
    if [ -n "$fps_limit" ]; then
        echo "帧率限制: ${fps_limit}fps"
    fi
    echo "码率基准: 视频轨: ${bitrate_base}kbps@${bitrate_base_pixels}px, HEVC=${bitrate_hevc_scale}/1000, 跳过阈值=${bitrate_skip_ratio}%"
    echo ""
    echo "用法:"
    echo "  $0 <输入目录> <输出目录>     处理目录下所有视频文件"
    echo "  $0 <输入文件> <输出目录>     按配置文件处理"
    echo ""
    echo "配置文件格式:"
    echo "  <视频文件名> [时间范围] (裁剪参数) <缩放比例>"
    echo ""
    echo "示例:"
    echo "  video.mp4 [00:01:44-01:00:01] (100,100,1920,800) <1/2>"
    echo "  movie.mkv (0,140,1920,800) <2/3>"
    echo "  clip.avi [00:10:00-] <1>"
    echo "  video2.mp4 <3/4>"
    echo ""
    echo "注意:"
    echo "  在文件夹处理模式下，如果设置了height_refer，系统会根据视频高度自动缩放"
    echo "  如果设置了fps_limit，系统会将高于此帧率的视频降低到fps_limit"
    echo "  auto_crop>0 时开启自动去黑边，其值即从片头采样的秒数（0=关闭）"
    echo "  自动探测仅在未手动指定 (x,y,w,h) 时生效；crop_black 调黑边判定阈值，crop_threshold 调最小裁剪量"
    echo "  crop_window=\"(x,y,w,h)\" 为全局裁剪窗口：优先级低于配置文件指定、高于 auto_crop"
    echo "  该窗口为空、格式非法或超出源画面时不生效，此时 auto_crop 仍可继续生效"
    echo "  crop_preview=1 时，只要发生裁剪就生成 <原名>_裁剪预览.png（绿框=保留，压暗=裁掉）"
    echo "  有剪切起始时间时，探测/预览从其起算；否则取 crop_begin，两者都为空则从头开始"
    echo "  使用 crop_begin 时，起点 + max(5, auto_crop, preview_at) 超出视频时长则退回 0"
    echo "  配置文件中裁剪参数写 (auto) 时，对该行单独启用自动黑边探测，优先于全局裁剪窗口"
    echo "  (auto) 不受 auto_crop 开关限制；auto_crop=0 时按默认 5 秒采样"
    echo "  CUDA模式下2-pass会被强制降为CQP恒定质量模式"
    echo "  多视频流文件按主视频流(v:0)码率判定；跳过编码时保留全部视频流，重编码时仅写入主视频流"
    exit 1
}

#==============================================================================
# 统一的 ffprobe 入口：精简字段、UTF-8 JSON、退出码与 stderr 仅作诊断，
# 是否成功由调用方以「能否解析出视频流」判定（|| true 避免 set -e 中断扫描）。
#==============================================================================
probe_json() {
    ffprobe -v error -show_entries "$FFPROBE_ENTRIES" -of json "$1" 2>/dev/null || true
}

#==============================================================================
# 工具函数：获取视频容器格式（如mp4、mkv等）
# 参数：$1 - 输入文件路径
# 返回：小写的格式名
#==============================================================================
get_container_format() {
    local input_file="$1"
    local format
    format=$(probe_json "$input_file" | jq -r '.format.format_name // ""' 2>/dev/null | head -1) || format=''
    printf '%s' "$format" | tr '[:upper:]' '[:lower:]'
}

#==============================================================================
# 工具函数：获取视频基本信息
# 参数：$1 - 输入文件路径
# 输出（空格分隔 9 字段）：
#       宽度 高度 时长(秒) 全部视频流合计码率(kbps) 视频编码 音频编码
#       总码率(kbps) 音频码率(kbps) 视频流数量
#       无音轨时「音频编码」用 '-' 占位，避免 IFS 合并空白导致后续字段错位。
# 口径：顶层 streams 与 programs[].streams 一起取第一个视频 / 音频流；
#       总码率 = 文件大小×8÷容器时长（优先，与 Windows 属性一致），
#               缺失时回退 format.bit_rate 标称值；
#       音频码率 = 音频流 bit_rate，缺失但有音轨时用 AUDIO_BITRATE 配置值；
#       原始视频码率 = 总码率 - 音频码率（下限 0）。
#       视频流的 bit_rate 全程不取用。
#==============================================================================
get_video_info() {
    local input_file="$1"
    local info_json parsed
    info_json=$(probe_json "$input_file")
    if [ -z "$info_json" ]; then return 1; fi

    # 逐字段逐行输出：空字段（如无音轨）保留为空行，不会被 IFS 吞掉
    parsed=$(printf '%s' "$info_json" | jq -r '
        [ (.streams // [])[], ((.programs // [])[] | (.streams // [])[]) ] as $all
        | ($all | map(select(.codec_type == "video")) | .[0]) as $v
        | ($all | map(select(.codec_type == "audio")) | .[0]) as $a
        | if ($v == null) then empty else
              ($v.width // 0), ($v.height // 0),
              (.format.duration // $v.duration // 0),
              (.format.size // 0),
              (.format.bit_rate // 0),
              ($v.codec_name // "unknown"),
              (if ($a == null) then "" else ($a.codec_name // "") end),
              (if ($a == null) then 0 else ($a.bit_rate // 0) end),
              (if ($a == null) then 0 else 1 end),
              ($v.r_frame_rate // "0/0"),
              (.format.format_name // ""),
              # TS/M2TS 同一条流会同时出现在 streams 与 programs[].streams，
              # 顶层有视频流时只按顶层计数，避免重复报告视频流数量
              (((.streams // []) | map(select(.codec_type == "video")) | length) as $nt
               | if $nt > 0 then $nt else ($all | map(select(.codec_type == "video")) | length) end)
          end
    ' 2>/dev/null) || parsed=''
    if [ -z "$parsed" ]; then return 1; fi

    local -a F
    mapfile -t F <<< "$parsed"
    local width=${F[0]:-0} height=${F[1]:-0} duration=${F[2]:-0}
    local size=${F[3]:-0} nominal=${F[4]:-0}
    local codec_name=${F[5]:-unknown} audio_codec=${F[6]:-}
    local audio_br=${F[7]:-0} has_audio=${F[8]:-0}

    case "$width"     in ''|*[!0-9]*)   width=0 ;; esac
    case "$height"    in ''|*[!0-9]*)   height=0 ;; esac
    case "$duration"  in ''|*[!0-9.]*) duration=0 ;; esac
    case "$size"      in ''|*[!0-9]*)   size=0 ;; esac
    case "$nominal"   in ''|*[!0-9]*)   nominal=0 ;; esac
    case "$audio_br"  in ''|*[!0-9]*)   audio_br=0 ;; esac
    case "$has_audio" in ''|*[!0-9]*)   has_audio=0 ;; esac
    [ -z "$codec_name" ] && codec_name="unknown"

    # 总码率 kbps：优先 大小×8÷时长，后备容器标称值
    local total_kbps
    total_kbps=$(awk -v s="$size" -v d="$duration" -v n="$nominal" 'BEGIN {
        v = (s > 0 && d > 0) ? s * 8 / d : n
        printf "%d", (v > 0) ? v / 1000 : 0
    }')

    # 音频码率 kbps：优先音频流真实码率，有音轨但缺失时用 AUDIO_BITRATE 配置值
    local audio_kbps
    audio_kbps=$(awk -v a="$audio_br" -v has="$has_audio" -v cfg="$AUDIO_BITRATE" 'BEGIN {
        gsub(/[^0-9]/, "", cfg)
        c = (cfg == "") ? 0 : cfg + 0
        v = (a > 0) ? a / 1000 : ((has > 0) ? c : 0)
        printf "%d", v
    }')

    # 原始视频码率 = 总码率 - 音频码率（下限 0）
    local video_kbps=$((total_kbps - audio_kbps))
    [ "$video_kbps" -lt 0 ] && video_kbps=0

    local audio_field="$audio_codec"
    [ -z "$audio_field" ] && audio_field='-'
    local video_count=${F[11]:-1}
    case "$video_count" in ''|*[!0-9]*) video_count=1 ;; esac
    [ "$video_count" -lt 1 ] && video_count=1
    echo "$width $height $duration $video_kbps $codec_name $audio_field $total_kbps $audio_kbps $video_count"
}

#==============================================================================
# 工具函数：获取视频帧率（四舍五入到整数）
# 参数：$1 - 输入文件路径
# 返回：整数帧率
#==============================================================================
get_video_fps() {
    local input_file="$1"
    local fps_info
    fps_info=$(probe_json "$input_file" | jq -r '
        [ (.streams // [])[], ((.programs // [])[] | (.streams // [])[]) ]
        | map(select(.codec_type == "video")) | .[0].r_frame_rate // ""
    ' 2>/dev/null | head -1) || fps_info=''

    if [ -z "$fps_info" ] || [ "$fps_info" = "N/A" ]; then
        echo "25"   # 默认值
        return
    fi

    # 处理分数形式帧率（如30000/1001）
    if [[ "$fps_info" =~ ^([0-9]+)/([0-9]+)$ ]]; then
        local numerator=${BASH_REMATCH[1]}
        local denominator=${BASH_REMATCH[2]}
        if [ "$denominator" -ne 0 ]; then
            awk -v n="$numerator" -v d="$denominator" 'BEGIN { printf "%.0f", int(n/d*100 + 0.5)/100 }'
            return
        fi
    fi

    case "$fps_info" in ''|*[!0-9.]*) echo "25"; return ;; esac
    awk -v v="$fps_info" 'BEGIN { printf "%.0f", int(v*100 + 0.5)/100 }'
}

#==============================================================================
# 工具函数：主视频流（v:0）真实平均码率
# 参数：$1 - 输入文件路径，$2 - 容器时长(秒)
# 返回：主视频流平均码率 kbps；取不到记 0
# 用 v:0 的 packet=size 求和 ÷ 时长，得到真实视频字节，不读 stream.bit_rate
# （fMP4 / DASH 分片里 stream.bit_rate 是档位带宽声明，可能比实际字节高数倍）。
# 输出为紧凑 CSV 数字行，不进 JSON、不解码，中文路径不参与解析。
#==============================================================================
get_main_video_bitrate() {
    local input_file="$1" dur="$2" bytes
    case "$dur" in ''|*[!0-9.]*) return 0 ;; esac
    bytes=$(ffprobe -v error -select_streams v:0 \
        -show_entries packet=size -of csv=p=0 "$input_file" 2>/dev/null \
        | awk '{ s += $1 } END { printf "%d", s + 0 }')
    case "$bytes" in ''|*[!0-9]*) bytes=0 ;; esac
    awk -v b="$bytes" -v d="$dur" 'BEGIN {
        printf "%d", (b > 0 && d > 0) ? b * 8 / d / 1000 : 0
    }'
}

#==============================================================================
# 码率计算函数（基于分辨率）
# 参数：$1 - 宽度，$2 - 高度
# 返回：推荐的视频码率（kbps），已四舍五入到100的倍数
# 算法：基于720p (1280×720) 使用1300kbps的H.264基准，像素数线性缩放
#       HEVC码率 = H.264码率 × 0.8，最后四舍五入到100的倍数
#==============================================================================
calculate_bitrate() {
    local width=$1
    local height=$2
    local pixels=$((width * height))

    # 配置防御：非法 / 空值回落到默认，避免除零
    local base="${bitrate_base:-1300}" bp="${bitrate_base_pixels:-921600}"
    local sp="${bitrate_small_pixels:-1000000}" ss="${bitrate_small_scale:-1000}"
    local hs="${bitrate_high_scale:-923}" hevc="${bitrate_hevc_scale:-800}"
    local unit="${bitrate_round:-100}"
    case "$base" in ''|*[!0-9]*) base=1300 ;; esac
    case "$bp"   in ''|*[!0-9]*) bp=921600 ;; esac
    case "$sp"   in ''|*[!0-9]*) sp=1000000 ;; esac
    case "$ss"   in ''|*[!0-9]*) ss=1000 ;; esac
    case "$hs"   in ''|*[!0-9]*) hs=923 ;; esac
    case "$hevc" in ''|*[!0-9]*) hevc=800 ;; esac
    case "$unit" in ''|*[!0-9]*) unit=100 ;; esac
    [ "$bp" -le 0 ] && bp=921600
    [ "$unit" -le 0 ] && unit=100
    [ "$base" -le 0 ] && base=1300

    # 等效 H.264 码率 = 像素数 × 基准码率 ÷ 基准像素数 × 分辨率缩放
    local scale="$hs"
    if [ "$pixels" -le "$sp" ]; then scale="$ss"; fi
    local h264_bitrate=$(( pixels * base / bp * scale / 1000 ))

    # HEVC 效率提升
    if [ $enc_hevc -eq 1 ]; then
        h264_bitrate=$(( h264_bitrate * hevc / 1000 ))
    fi

    # 四舍五入到 bitrate_round 的倍数；极小分辨率结果不低于一个取整步长，
    # 避免目标码率算成 0 后 -b:v 0k / -maxrate 0k 这类无效参数
    local rate=$(( ((h264_bitrate + unit / 2) / unit) * unit ))
    [ "$rate" -lt "$unit" ] && rate=$unit
    echo "$rate"
}

#==============================================================================
# 计算关键帧间隔（GOP大小）
# 参数：$1 - 输出帧率
# 返回：GOP帧数
#==============================================================================
calculate_gop_size() {
    local fps=$1
    local gop_size=$((fps * gop_multiplier))
    if [ $gop_size -lt 24 ]; then
        gop_size=24
    elif [ $gop_size -gt 600 ]; then
        gop_size=600
    fi
    echo "$gop_size"
}

#==============================================================================
# 获取GOP相关编码参数（根据软/硬编码区分参数格式）
# 参数：$1 - GOP大小
# 返回：ffmpeg 的编码器参数部分字符串
#==============================================================================
get_gop_params() {
    local gop_size=$1
    if [ $enc_cuda -eq 1 ]; then
        # NVENC 参数：固定GOP，禁用场景检测（避免插入额外关键帧影响编码控制）
        echo "-g $gop_size -no-scenecut 1"
    else
        if [ $enc_hevc -eq 1 ]; then
            # libx265 参数：通过x265-params传递关键帧间隔，并禁用场景切换检测
            echo "-g $gop_size -x265-params keyint=${gop_size}:min-keyint=${gop_size}:no-scenecut=1"
        else
            # libx264 参数：keyint_min 设置最小关键帧间隔，sc_threshold=0 禁用场景检测
            echo "-g $gop_size -keyint_min $gop_size -sc_threshold 0"
        fi
    fi
}

#==============================================================================
# 日志记录函数：记录每条文件的处理状态到日志文件
# 参数：$1 - 文件名（标识），$2 - 状态（SUCCESS/ERROR/SKIPPED），$3 - 附加信息，$4 - 日志文件路径
#==============================================================================
log_status() {
    local filename="$1"
    local status="$2"
    local message="$3"
    local log_file="$4"

    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] $status: $filename - $message" >> "$log_file"

    case "$status" in
        "SUCCESS")
            echo -e "${GREEN}[✓] 成功: $filename${NC}" >> "$log_file"
            ;;
        "SKIPPED")
            echo -e "${BLUE}[~] 跳过: $filename - $message${NC}" >> "$log_file"
            ;;
        "ERROR")
            echo -e "${RED}[✗] 错误: $filename - $message${NC}" >> "$log_file"
            ;;
    esac
}

#==============================================================================
# 时间字符串 -> 秒数（支持 SS / MM:SS / HH:MM:SS；空或非法记 0）
# 用于把探测/预览起点换算成秒，再与 preview_at 偏移相加得到预览采样点
#==============================================================================
time_to_seconds() {
    awk -v t="$1" 'BEGIN {
        n = split(t, p, ":")
        v = 0
        ok = 1
        if (n > 3) ok = 0
        for (i = 1; i <= n; i++) {
            if (p[i] !~ /^[0-9]+([.][0-9]+)?$/) ok = 0
            v = v * 60 + p[i] + 0
        }
        printf "%.3f", (ok && v > 0) ? v : 0
    }'
}

#==============================================================================
# 全局裁剪窗口校验
# 参数：$1 - 窗口字符串 "(x,y,w,h)"，$2 - 源画面宽，$3 - 源画面高
# 返回：合法时输出规范化后的 "(x,y,w,h)" 并回 0；空 / 格式非法 / 超出画面输出空并回 1
# 判定：四项均为非负整数，w、h 必须 >0，且 x+w≤源宽、y+h≤源高
#==============================================================================
validate_crop_window() {
    local win="$1" sw="$2" sh="$3"
    [ -z "$win" ] && return 1
    [[ "$win" =~ ^\(([0-9]+),([0-9]+),([0-9]+),([0-9]+)\)$ ]] || return 1
    local x=${BASH_REMATCH[1]} y=${BASH_REMATCH[2]}
    local w=${BASH_REMATCH[3]} h=${BASH_REMATCH[4]}
    [ "$w" -gt 0 ] && [ "$h" -gt 0 ] || return 1
    [ $((x + w)) -le "$sw" ] && [ $((y + h)) -le "$sh" ] || return 1
    printf '(%s,%s,%s,%s)' "$x" "$y" "$w" "$h"
    return 0
}

#==============================================================================
# 自动黑边探测函数
# 参数：$1 - 输入文件路径
#       $2 - 从片头采样的秒数（>0）
#       $3 - 黑边亮度阈值（0-255），低于此值的边像素视为黑边
#       $4 - 开始时间（如 00:01:44，可空）：有则从该处开始采样，否则从片头
# 返回：在全局变量 DETECTED_CROP 中写入 "x,y,w,h"（如 "80,64,480,352"）；
#       无黑边 / 探测失败时 DETECTED_CROP 为空
# 原理：片头采样跑 cropdetect，对结果取众数去噪，再对齐到偶数
# 防线1：丢弃 w/h 为 0 的结果 —— 全黑帧（片头黑场/淡入淡出）会被滤镜判成"整帧皆黑边"
# 说明：cropdetect 自身按 16 像素块对齐输出，这里再做一次偶数对齐兜底（编码要求宽高为偶）
#==============================================================================
detect_crop() {
    local input_file="$1"
    local sample_secs="${2:-5}"
    local black_threshold="${3:-24}"
    local start="${4:-0}"
    [ -z "$start" ] && start=0
    DETECTED_CROP=""

    [ "$sample_secs" -le 0 ] 2>/dev/null && sample_secs=5
    [ "$black_threshold" -lt 0 ] 2>/dev/null && black_threshold=0
    [ "$black_threshold" -gt 255 ] 2>/dev/null && black_threshold=255

    # cropdetect=阈值:对齐块数:重置帧数 —— limit 即黑边亮度阈值；
    # reset=1 表示每帧独立重算，由下方取众数去噪；reset=0 会跨帧累积最大内容区（只扩不缩），
    # 采样窗口开头短暂出现的转场 / 字幕会把边界永久拉宽，之后每帧重复打印同一个值，
    # 形成"高置信度"假象，取众数也救不了。
    echo -e "${BLUE}执行：ffmpeg -ss \"$start\" -i \"$input_file\" -t \"$sample_secs\" \
        -vf \"cropdetect=${black_threshold}:16:1\" -f null${NC}"
    local crop_lines
    crop_lines=$(ffmpeg -ss "$start" -i "$input_file" -t "$sample_secs" \
        -vf "cropdetect=${black_threshold}:16:1" -f null - 2>&1)

    # 统计每个候选裁剪框出现次数，取众数（首帧/过渡帧的异常值会被自然过滤）
    local -A counts=()
    local best_count=0 best_crop="" key
    while IFS= read -r line; do
        if [[ "$line" =~ cropdetect.*w:([0-9]+).*h:([0-9]+).*x:([0-9]+).*y:([0-9]+) ]]; then
            local w="${BASH_REMATCH[1]}" h="${BASH_REMATCH[2]}"
            local x="${BASH_REMATCH[3]}" y="${BASH_REMATCH[4]}"
            # 防线1：丢弃全黑帧产生的 0 尺寸结果
            [ "$w" -le 0 ] && continue
            [ "$h" -le 0 ] && continue
            key="$x,$y,$w,$h"
            counts[$key]=$(( ${counts[$key]:-0} + 1 ))
            if [ "${counts[$key]}" -gt "$best_count" ]; then
                best_count="${counts[$key]}"
                best_crop="$key"
            fi
        fi
    done <<< "$crop_lines"

    if [ -z "$best_crop" ]; then
        echo -e "${BLUE}  黑边探测: 无有效采样帧，跳过${NC}"
        return 0
    fi

    # 对齐到偶数（视频编码普遍要求宽高为偶；cropdetect 已按 16 对齐，这里是兜底）
    local cx cy cw ch
    IFS=',' read -r cx cy cw ch <<< "$best_crop"
    [ $((cx % 2)) -eq 1 ] && cx=$((cx - 1))
    [ $((cy % 2)) -eq 1 ] && cy=$((cy - 1))
    [ $((cw % 2)) -eq 1 ] && cw=$((cw - 1))
    [ $((ch % 2)) -eq 1 ] && ch=$((ch - 1))
    [ "$cx" -lt 0 ] && cx=0
    [ "$cy" -lt 0 ] && cy=0

    echo -e "${CYAN}  黑边探测: crop=${cx},${cy},${cw},${ch} (阈值 ${black_threshold}, 置信度 ${best_count})${NC}"
    DETECTED_CROP="$cx,$cy,$cw,$ch"
}

#==============================================================================
# 裁剪预览图生成函数
# 参数：$1 - 输入视频，$2 - "x,y,w,h" 裁剪框，$3 - 输出 PNG，$4 - 取第几秒，$5 - 左上角标签，
#       $6 - 剪切起点秒数：$4 为相对该起点的偏移，有开始时间时从开始时间起算，否则从头
# 返回：0 成功，非 0 失败（失败只告警，不影响主流程）
# 画面构成：整帧缩放 → 裁掉区压暗(black@0.55) → 保留区绿框 → 四角亮绿定位标 → 底部信息栏
# 说明：坐标按预览图缩放比例换算；无 bc 依赖，浮点换算一律走 awk
#==============================================================================
make_crop_preview() {
    local src="$1" crop="$2" out="$3" at="${4:-3}" label="${5:-}" start_sec="${6:-0}"

    local cx cy cw ch
    IFS=',' read -r cx cy cw ch <<< "$crop"
    [ $((cx % 2)) -eq 1 ] && cx=$((cx - 1))
    [ $((cy % 2)) -eq 1 ] && cy=$((cy - 1))
    [ $((cw % 2)) -eq 1 ] && cw=$((cw - 1))
    [ $((ch % 2)) -eq 1 ] && ch=$((ch - 1))
    [ "$cx" -lt 0 ] && cx=0
    [ "$cy" -lt 0 ] && cy=0

    # 源尺寸与时长（复用 get_video_info，避免重复调 ffprobe）
    local vi src_w src_h dur
    if ! vi=$(get_video_info "$src"); then return 1; fi
    read -r src_w src_h dur _ <<< "$vi"
    case "$src_w" in ''|*[!0-9]*) return 1 ;; esac
    case "$src_h" in ''|*[!0-9]*) return 1 ;; esac
    case "$dur"   in ''|*[!0-9.]*) dur=0 ;; esac
    if [ "$src_w" -le 0 ] || [ "$src_h" -le 0 ]; then return 1; fi

    # 裁剪框不得超出画面
    if [ $((cx + cw)) -gt "$src_w" ]; then cw=$((src_w - cx)); fi
    if [ $((cy + ch)) -gt "$src_h" ]; then ch=$((src_h - cy)); fi
    if [ "$cw" -le 0 ] || [ "$ch" -le 0 ]; then return 1; fi

    # 预览图尺寸（最长边限制，保持宽高比）
    local limit="${preview_max:-1280}" vw vh
    [ "$limit" -lt 320 ] 2>/dev/null && limit=320
    if [ "$src_w" -ge "$src_h" ]; then
        vw=$limit
        vh=$(awk -v a="$src_h" -v b="$limit" -v c="$src_w" 'BEGIN{printf "%d", a*b/c}')
    else
        vh=$limit
        vw=$(awk -v a="$src_w" -v b="$limit" -v c="$src_h" 'BEGIN{printf "%d", a*b/c}')
    fi
    [ $((vw % 2)) -eq 1 ] && vw=$((vw - 1))
    [ $((vh % 2)) -eq 1 ] && vh=$((vh - 1))
    if [ "$vw" -le 0 ] || [ "$vh" -le 0 ]; then return 1; fi

    # 裁剪框换算到预览图坐标系
    local sx sy bx by bw bh
    sx=$(awk -v a="$vw" -v b="$src_w" 'BEGIN{printf "%.6f", a/b}')
    sy=$(awk -v a="$vh" -v b="$src_h" 'BEGIN{printf "%.6f", a/b}')
    bx=$(awk -v a="$cx" -v b="$sx" 'BEGIN{printf "%d", a*b}')
    by=$(awk -v a="$cy" -v b="$sy" 'BEGIN{printf "%d", a*b}')
    bw=$(awk -v a="$cw" -v b="$sx" 'BEGIN{printf "%d", a*b}')
    bh=$(awk -v a="$ch" -v b="$sy" 'BEGIN{printf "%d", a*b}')
    [ "$bw" -lt 8 ] && bw=8
    [ "$bh" -lt 8 ] && bh=8
    if [ $((bx + bw)) -gt "$vw" ]; then bw=$((vw - bx)); fi
    if [ $((by + bh)) -gt "$vh" ]; then bh=$((vh - by)); fi

    # 采样点：以剪切起点为基准，$4 是相对偏移；剩余时长不足时回退到剩余区间的中点
    # 绝对采样点 = 起点 + 偏移；无开始时间时起点为 0，即从片头算
    case "$start_sec" in ''|*[!0-9.]*) start_sec=0 ;; esac
    local span abs_at
    span=$(awk -v d="$dur" -v s="$start_sec" 'BEGIN{printf "%.3f", (d>s)?(d-s):0}')
    if awk -v d="$span" 'BEGIN{exit !(d>0.5)}'; then
        at=$(awk -v a="$at" -v d="$span" 'BEGIN{printf "%.3f", (a<d-0.5)?a:(d/2)}')
    else
        at=0
    fi
    at=$(awk -v a="$at" 'BEGIN{printf "%.3f", (a>0)?a:0}')
    abs_at=$(awk -v s="$start_sec" -v a="$at" 'BEGIN{printf "%.3f", s+a}')

    # 字号与信息栏
    local fsize bar_h bar_y
    fsize=$(awk -v a="$vw" 'BEGIN{printf "%d", (a/55<12)?12:a/55}')
    bar_h=$(awk -v a="$fsize" 'BEGIN{printf "%d", a*2.1}')
    bar_y=$((vh - bar_h))

    local cut_top cut_bot cut_lft cut_rgt info txt
    cut_top="$cy"; cut_bot=$((src_h - cy - ch))
    cut_lft="$cx"; cut_rgt=$((src_w - cx - cw))
    info="源 ${src_w}x${src_h} | 保留 ${cw}x${ch} @(${cx},${cy}) | 裁掉 上${cut_top} 下${cut_bot} 左${cut_lft} 右${cut_rgt}"
    # 按字号估算可容纳字符数，超长截断
    local cap
    cap=$(awk -v w="$vw" -v f="$fsize" 'BEGIN{printf "%d", (w-28)/(f*0.62)}')
    if [ "${#info}" -gt "$cap" ] && [ "$cap" -gt 8 ]; then
        info=$(printf "%s" "$info" | cut -c1-"$cap")
    fi
    txt="$info"
    if [ -n "$label" ]; then txt="$label  $info"; fi
    # drawtext 需转义的字符
    txt=$(printf "%s" "$txt" | sed "s/['\\%]//g; s/:/\\:/g")

    # 字体缺失则退化为不画文字（滤镜仍可用）
    local font_ok=1
    if [ -n "${preview_font:-}" ] && [ ! -f "$preview_font" ]; then font_ok=0; fi

    # 组装滤镜链
    local chain="scale=${vw}:${vh}"
    # 1) 裁掉区压暗：上/下/左/右四条
    if [ "$by" -gt 0 ]; then chain="${chain},drawbox=x=0:y=0:w=${vw}:h=${by}:color=black@0.55:t=fill"; fi
    if [ $((by + bh)) -lt "$vh" ]; then
        chain="${chain},drawbox=x=0:y=$((by+bh)):w=${vw}:h=$((vh-by-bh)):color=black@0.55:t=fill"
    fi
    if [ "$bx" -gt 0 ]; then chain="${chain},drawbox=x=0:y=${by}:w=${bx}:h=${bh}:color=black@0.55:t=fill"; fi
    if [ $((bx + bw)) -lt "$vw" ]; then
        chain="${chain},drawbox=x=$((bx+bw)):y=${by}:w=$((vw-bx-bw)):h=${bh}:color=black@0.55:t=fill"
    fi
    # 2) 保留区绿框
    chain="${chain},drawbox=x=${bx}:y=${by}:w=${bw}:h=${bh}:color=green@0.9:t=3"
    # 3) 四角亮绿定位标（L 形）
    local m lvl
    m=10; [ "$vw" -lt 900 ] && m=6
    lvl=$((bw / 6)); [ "$lvl" -gt $((m * 4)) ] && lvl=$((m * 4))
    chain="${chain},drawbox=x=${bx}:y=${by}:w=${lvl}:h=${m}:color=lime:t=fill"
    chain="${chain},drawbox=x=${bx}:y=${by}:w=${m}:h=${lvl}:color=lime:t=fill"
    chain="${chain},drawbox=x=$((bx+bw-lvl)):y=$((by+bh-m)):w=${lvl}:h=${m}:color=lime:t=fill"
    chain="${chain},drawbox=x=$((bx+bw-m)):y=$((by+bh-lvl)):w=${m}:h=${lvl}:color=lime:t=fill"
    # 4) 底部信息栏
    if [ "$font_ok" -eq 1 ]; then
        chain="${chain},drawtext=text='${txt}':fontfile='${preview_font}':fontsize=${fsize}:fontcolor=white@0.9:x=14:y=$((bar_y + bar_h * 32 / 108))"
    fi

    echo -e "${BLUE}执行：ffmpeg -y -v error -ss \"$abs_at\" -i \"$src\" -pix_fmt rgba -frames:v 1 -vf \"$chain\" -q:v 2 \"$out\"${NC}"
    ffmpeg -y -v error -ss "$abs_at" -i "$src" -pix_fmt rgba -frames:v 1 -vf "$chain" -q:v 2 "$out" 2>/dev/null
}

#==============================================================================
# 快速复制/剪切函数（不重新编码，直接复制流）
# 参数：$1 - 输入文件，$2 - 输出文件，$3 - 开始时间（可选），$4 - 结束时间（可选）
# 返回：0 成功，1 失败
# 优化：-ss 放在 -i 之前，实现快速 seek，避免完整解码
#==============================================================================
copy_or_cut_video() {
    local input_file="$1"
    local output_file="$2"
    local start_time="$3"
    local end_time="$4"

    echo -e "${BLUE}跳过编码，直接复制/剪切...${NC}"

    # 使用进程PID作为临时文件唯一后缀，防止并行处理时冲突
    local UNIQUE_ID="$$"
    local DEBUGLOG_PREFIX="/tmp/ffmpeg_output_${UNIQUE_ID}"

    # 构建命令：先指定开始时间（快速seek），再指定输入文件
    local ffmpeg_cmd="ffmpeg"
    if [ -n "$start_time" ] && [ "$start_time" != "0" ]; then
        ffmpeg_cmd="$ffmpeg_cmd -ss $start_time"
    fi
    ffmpeg_cmd="$ffmpeg_cmd -i \"$input_file\""
    if [ -n "$end_time" ]; then
        ffmpeg_cmd="$ffmpeg_cmd -to $end_time"
    fi

    # 流复制：保留全部视频流与音频流（使用?避免无对应流时报错）
    # 多视频流文件跳过编码时，绝不能只映射 0:v:0，否则第二条及之后的视频流会丢失
    ffmpeg_cmd="$ffmpeg_cmd -c copy -map 0:v? -map 0:a? -movflags +faststart -y \"$output_file\""

    echo -e "${YELLOW}$(date '+%Y-%m-%d %H:%M:%S') 开始复制/剪切...${NC}"
    echo -e "${BLUE}执行：$ffmpeg_cmd${NC}"
    if eval $ffmpeg_cmd 2>&1 | tee ${DEBUGLOG_PREFIX}.log; then
        echo -e "\n${GREEN}$(date '+%Y-%m-%d %H:%M:%S') 复制/剪切完成${NC}"
        rm -f ${DEBUGLOG_PREFIX}.log
        return 0
    else
        local exit_code=$?
        local error_msg=$(grep -iE "error|failed|invalid" ${DEBUGLOG_PREFIX}.log | tail -1)
        echo -e "\n${RED}复制/剪切失败 (exit=$exit_code): ${error_msg:-未知错误}${NC}"
        rm -f ${DEBUGLOG_PREFIX}.log
        return 1
    fi
}

#==============================================================================
# CRF/CQP 编码函数（兼容软件编码和NVENC硬件编码）
# 参数：$1 - 基础 ffmpeg 命令前缀（含输入、滤镜），$2 - 目标码率（用于maxrate限制），
#       $3 - 输出文件，$4 - 输出帧率
# 返回：0 成功，1 失败
#==============================================================================
encode_crf() {
    local ffmpeg_cmd="$1"
    local target_bitrate="$2"
    local output_file="$3"
    local fps="$4"

    echo -e "${YELLOW}$(date '+%Y-%m-%d %H:%M:%S') 开始CRF/CQP编码...${NC}"

    local gop_size=$(calculate_gop_size $fps)
    local gop_params=$(get_gop_params $gop_size)

    echo -e "编码参数: 质量值=$CRF_VALUE, 最大码率=${target_bitrate}k, GOP=${gop_size}帧 (FPS: ${fps})"

    # 使用进程PID作为临时文件唯一后缀，防止并行处理时冲突
    local UNIQUE_ID="$$"
    local DEBUGLOG_PREFIX="/tmp/ffmpeg_output_${UNIQUE_ID}"

    # 根据软/硬编码添加不同的质量参数
    if [ $enc_cuda -eq 1 ]; then
        # NVENC使用 -cq 控制质量
        ffmpeg_cmd="$ffmpeg_cmd -c:v $VIDEO_CODEC $gop_params -cq $CRF_VALUE -maxrate ${target_bitrate}k -bufsize $((target_bitrate * 2))k"
    else
        # 软件编码使用 -crf
        ffmpeg_cmd="$ffmpeg_cmd -c:v $VIDEO_CODEC $gop_params -crf $CRF_VALUE -maxrate ${target_bitrate}k -bufsize $((target_bitrate * 2))k"
    fi

    # 音频编码
    ffmpeg_cmd="$ffmpeg_cmd -c:a $AUDIO_CODEC -b:a $AUDIO_BITRATE -map 0:a?"

    # 输出容器特性：快速启动（faststart），HEVC需添加hvc1标签以确保兼容性
    if [ $enc_hevc -eq 1 ]; then
        ffmpeg_cmd="$ffmpeg_cmd -movflags +faststart -tag:v hvc1 -y \"$output_file\""
    else
        ffmpeg_cmd="$ffmpeg_cmd -movflags +faststart -y \"$output_file\""
    fi

    # 执行编码并显示进度
    echo -e "${YELLOW}$(date '+%Y-%m-%d %H:%M:%S') 开始单次编码...${NC}"
    echo -e "${BLUE}执行：$ffmpeg_cmd${NC}"
    if eval $ffmpeg_cmd 2>&1 | tee ${DEBUGLOG_PREFIX}.log; then
        echo -e "\n${GREEN}$(date '+%Y-%m-%d %H:%M:%S') 编码完成${NC}"
        rm -f ${DEBUGLOG_PREFIX}.log
        return 0
    else
        local exit_code=$?
        local error_msg=$(grep -iE "error|failed|invalid" ${DEBUGLOG_PREFIX}.log | tail -1)
        echo -e "\n${RED}编码失败 (exit=$exit_code): ${error_msg:-未知错误}${NC}"
        rm -f ${DEBUGLOG_PREFIX}.log
        return 1
    fi
}

#==============================================================================
# 2-pass 编码函数（仅软件编码，CUDA不支持）
# 参数：$1 - 基础 ffmpeg 命令前缀，$2 - 目标码率，$3 - 输出文件，$4 - 输出帧率
# 返回：0 成功，1 失败
#==============================================================================
encode_2pass() {
    local ffmpeg_cmd="$1"
    local target_bitrate="$2"
    local output_file="$3"
    local fps="$4"

    # CUDA模式下不应该调用此函数（已在外部判断）
    if [ $enc_cuda -eq 1 ]; then
        echo -e "${RED}错误: CUDA模式下2-pass不被支持，该调用不应发生。${NC}"
        return 1
    fi

    local gop_size=$(calculate_gop_size $fps)
    local gop_params=$(get_gop_params $gop_size)

    echo -e "${YELLOW}$(date '+%Y-%m-%d %H:%M:%S') 开始2-pass编码...${NC}"
    echo -e "编码参数: 目标码率=${target_bitrate}k, GOP=${gop_size}帧 (FPS: ${fps})"

    # 使用进程PID作为临时文件唯一后缀，防止并行处理时冲突
    local UNIQUE_ID="$$"
    local PASSLOG_PREFIX="ffmpeg2pass-${UNIQUE_ID}"
    local DEBUGLOG_PREFIX="/tmp/ffmpeg_output_${UNIQUE_ID}"

    # 第一遍：分析视频，生成统计日志，不编码音频，输出到/dev/null
    local pass1_cmd="$ffmpeg_cmd -c:v $VIDEO_CODEC $gop_params -b:v ${target_bitrate}k -pass 1 -passlogfile ${PASSLOG_PREFIX} -an -f mp4 -y /dev/null"

    # 第二遍：使用第一遍的日志进行实际编码，同时加入音频
    local pass2_cmd="$ffmpeg_cmd -c:v $VIDEO_CODEC $gop_params -b:v ${target_bitrate}k -pass 2 -passlogfile ${PASSLOG_PREFIX} -c:a $AUDIO_CODEC -b:a $AUDIO_BITRATE -map 0:a?"

    if [ $enc_hevc -eq 1 ]; then
        pass2_cmd="$pass2_cmd -movflags +faststart -tag:v hvc1 -y \"$output_file\""
    else
        pass2_cmd="$pass2_cmd -movflags +faststart -y \"$output_file\""
    fi

    # 执行第一遍
    echo -e "${YELLOW}$(date '+%Y-%m-%d %H:%M:%S') 开始第一次编码...${NC}"
    echo -e "${BLUE}执行：$pass1_cmd${NC}"
    if eval $pass1_cmd 2>&1 | tee "${DEBUGLOG_PREFIX}-1.log"; then
        echo -e "\n${GREEN}$(date '+%Y-%m-%d %H:%M:%S') 第一次编码完成${NC}"
    else
        local exit_code=$?
        local error_msg=$(grep -i "error\|failed\|invalid" "${DEBUGLOG_PREFIX}-1.log" | head -1)
        echo -e "\n${RED}第一次编码失败 (exit=$exit_code): ${error_msg:-未知错误}${NC}"
        # 清理可能遗留的临时文件
        rm -f ${PASSLOG_PREFIX}-*.log ${PASSLOG_PREFIX}-*.log.mbtree ${DEBUGLOG_PREFIX}-*.log 2>/dev/null
        return 1
    fi

    # 执行第二遍
    echo -e "${YELLOW}$(date '+%Y-%m-%d %H:%M:%S') 开始第二次编码...${NC}"
    echo -e "${BLUE}执行：$pass2_cmd${NC}"
    if eval $pass2_cmd 2>&1 | tee "${DEBUGLOG_PREFIX}-2.log"; then
        echo -e "\n${GREEN}$(date '+%Y-%m-%d %H:%M:%S') 编码成功${NC}"
        rm -f ${PASSLOG_PREFIX}-*.log ${PASSLOG_PREFIX}-*.log.mbtree ${DEBUGLOG_PREFIX}-*.log 2>/dev/null
        return 0
    else
        local exit_code=$?
        local error_msg=$(grep -i "error\|failed\|invalid" "${DEBUGLOG_PREFIX}-2.log" | head -1)
        echo -e "\n${RED}第二次编码失败 (exit=$exit_code): ${error_msg:-未知错误}${NC}"
        rm -f ${PASSLOG_PREFIX}-*.log ${PASSLOG_PREFIX}-*.log.mbtree ${DEBUGLOG_PREFIX}-*.log 2>/dev/null
        return 1
    fi
}

#==============================================================================
# 自动缩放比例计算（仅用于文件夹模式且没有手动指定缩放比例的情况）
# 参数：$1 - 原始宽度，$2 - 原始高度
# 输出：如果触发缩放，打印 "分子 分母"；否则输出空字符串
# 逻辑：确定视频的较短边，若其大于 height_limit，则计算缩放到 height_refer 的比例
#==============================================================================
calculate_auto_scale() {
    local width=$1
    local height=$2

    local reference_dimension
    if [ $height -gt $width ]; then
        # 竖屏视频：宽度为较短边
        reference_dimension=$width
    else
        # 横屏或正方形：高度为较短边
        reference_dimension=$height
    fi

    if [ -n "$height_refer" ] && [ $reference_dimension -gt $height_limit ]; then
        # 返回比例值：高度参考值 / 原始参考维度
        echo "$height_refer $reference_dimension"
    else
        echo ""
    fi
}

#==============================================================================
# 核心函数：处理单个视频文件
# 参数：$1 - 输入文件路径，$2 - 输出目录，$3 - 时间范围（如 [00:10:00-00:20:00]），
#       $4 - 裁剪参数（如 (x,y,w,h)），$5 - 手动缩放比例（如 <1/2>），$6 - 日志文件路径
# 返回：0 成功，1 失败
#==============================================================================
encode_video() {
    local input_file="$1"
    local output_dir="$2"
    local time_range="${3:-}"
    local crop_params="${4:-}"
    local scale_ratio="${5:-}"
    local log_file="$6"

    # 提取文件名、基本名，生成输出路径（强制 .mp4 后缀）
    local filename=$(basename -- "$input_file")
    local basename="${filename%.*}"
    local output_file="${output_dir}/${basename}-encoded.mp4"
    echo -e "${GREEN}开始处理:${NC} $filename"

    # 确定实际编码模式（CUDA下2-pass会被降级）
    local actual_mode_name
    if [ $enc_cuda -eq 1 ] && [ $enc_2pass -eq 1 ]; then
        actual_mode_name="CQP（原2-pass已降级）"
    elif [ $enc_2pass -eq 1 ]; then
        actual_mode_name="2-pass"
    else
        actual_mode_name="CRF/CQP"
    fi
    echo -e "编码配置: $CODEC_NAME, 模式: $actual_mode_name"

    #---------------------------------------------------------------------
    # 1. 获取源文件信息
    #---------------------------------------------------------------------
    local video_info
    if ! video_info=$(get_video_info "$input_file"); then
        log_status "$filename" "ERROR" "无法获取视频信息" "$log_file"
        echo -e "${RED}错误: 无法获取视频信息${NC}"
        return 1
    fi

    local src_total src_audio video_count
    read -r width height duration bitrate codec_name audio_codec src_total src_audio video_count <<< "$video_info"
    [ "$audio_codec" = "-" ] && audio_codec=""
    [ -z "$src_total" ] && src_total=0
    [ -z "$src_audio" ] && src_audio=0
    case "$video_count" in ''|*[!0-9]*) video_count=1 ;; esac
    [ "$video_count" -lt 1 ] && video_count=1

    # 判定用主视频流（v:0）真实平均码率，与目标视频码率同口径；
    # 取不到时回退「全部视频流合计」，方向保守（更容易触发重编码）
    local main_bitrate
    main_bitrate=$(get_main_video_bitrate "$input_file" "$duration")
    case "$main_bitrate" in ''|*[!0-9]*) main_bitrate=0 ;; esac
    local bitrate_source="packet"
    if [ "$main_bitrate" -le 0 ]; then
        main_bitrate=$bitrate
        bitrate_source="合计回退"
    fi
    if [ $width -eq 0 ] || [ $height -eq 0 ]; then
        log_status "$filename" "ERROR" "无效的视频分辨率" "$log_file"
        echo -e "${RED}错误: 无法获取视频信息${NC}"
        return 1
    fi

    echo -e "分辨率: ${width}x${height}, 时长: ${duration}秒"
    echo -e "原始视频码率(主): ${main_bitrate}kbps [${bitrate_source}] (全部视频流合计 ${bitrate}kbps / ${video_count}条, 总 ${src_total}kbps, 音频 ${src_audio}kbps)"
    if [ "$video_count" -gt 1 ]; then
        echo -e "${YELLOW}检测到 ${video_count} 条视频流：判定按主视频流(v:0)；重编码时输出仅写入主视频流${NC}"
    fi
    echo -e "视频编码: $codec_name, 音频编码: $audio_codec"

    # 获取帧率并判断是否需要降低
    local fps=$(get_video_fps "$input_file")
    echo -e "原始帧率: ${fps}fps"

    local need_reduce_fps=false
    local output_fps=$fps
    if [ -n "$fps_limit" ] && [ $fps -gt $fps_limit ]; then
        need_reduce_fps=true
        output_fps=$fps_limit
        echo -e "帧率限制: ${fps_limit}fps (需要从${fps}fps降低)"
    fi

    #---------------------------------------------------------------------
    # 2. 解析时间范围（用于剪切）
    #---------------------------------------------------------------------
    local start_time=""
    local end_time=""
    if [ -n "$time_range" ]; then
        # 去掉外层方括号，分割开始和结束时间
        local time_range_clean=${time_range:1:-1}
        if [[ "$time_range_clean" == *-* ]]; then
            start_time="${time_range_clean%-*}"
            end_time="${time_range_clean#*-}"
            # 重命名输出文件，加上时间范围（将冒号替换为点号）
            output_file="${output_dir}/${basename}-encoded-$(echo ${time_range_clean} | sed 's/:/./g').mp4"
        fi
    fi

    #---------------------------------------------------------------------
    # 3. 处理裁剪参数（crop）
    #---------------------------------------------------------------------
    local actual_width=$width
    local actual_height=$height
    local filter_complex=""

    # 黑边探测与裁剪预览的起始时间：剪切起始时间优先，否则取 crop_begin，否则从头
    local crop_start=0
    if [ -n "$start_time" ]; then
        crop_start="$start_time"
    elif [ -n "${crop_begin:-}" ]; then
        crop_start="$crop_begin"

        # 仅取 crop_begin 值时校验：起点 + 探测/预览所需最大跨度不得超出视频时长
        local span=${auto_crop:-0} begin_sec
        [ "$span" -lt 5 ] 2>/dev/null && span=5 || span=${span:-5}
        [ "${preview_at:-3}" -gt "$span" ] 2>/dev/null && span="${preview_at:-3}"
        begin_sec=$(time_to_seconds "$crop_start")
        if awk -v b="$begin_sec" -v s="$span" -v d="$duration" 'BEGIN { exit !(b + s > d) }'; then
            crop_start=0
            echo -e "${BLUE}探测/预览起点超出时长，退回 0${NC}"
        fi
    fi

    # 3.1 配置文件 (auto)：对该行单独启用自动黑边探测
    #     优先于全局裁剪窗口，且不依赖 auto_crop 开关；探测无效时不回落到全局窗口
    local force_auto_crop=0
    if [ "${crop_params}" = "(auto)" ]; then
        crop_params=""
        force_auto_crop=1
        echo -e "${BLUE}配置文件指定 (auto)：本行单独启用自动黑边探测${NC}"
    fi

    # 3.2 全局裁剪窗口：仅在该行未指定 (x,y,w,h) 时参与，优先级高于 auto_crop
    #     校验通过则复用手动裁剪的解析与滤镜拼接；不通过时 crop_params 保持为空，
    #     下方 auto_crop 分支仍可继续生效
    if [ "$force_auto_crop" -eq 0 ] && [ -z "$crop_params" ] && [ -n "${crop_window:-}" ]; then
        local cw_norm
        cw_norm=$(validate_crop_window "$crop_window" "$width" "$height") || cw_norm=''
        if [ -n "$cw_norm" ]; then
            crop_params="$cw_norm"
            echo -e "${BLUE}全局裁剪窗口生效: $crop_params (源 ${width}x${height})，应用${NC}"
        else
            echo -e "${YELLOW}全局裁剪窗口无效: $crop_window (源 ${width}x${height})，忽略${NC}"
        fi
    fi

    # 3.3 自动黑边探测：auto_crop>0 或该行指定 (auto)，且未手动指定 crop 时生效
    #     auto_crop 的值即采样秒数；(auto) 且 auto_crop=0 时用默认 5 秒
    #     探测失败/面积异常/裁剪量不足时保持 crop_params 为空，走原逻辑
    #     全局裁剪窗口已生效时 crop_params 非空，本分支自动跳过
    local detect_secs=$auto_crop
    if [ "$force_auto_crop" -eq 1 ] && [ "$detect_secs" -le 0 ]; then detect_secs=5; fi
    if [ -z "$crop_params" ] && { [ "$auto_crop" -gt 0 ] || [ "$force_auto_crop" -eq 1 ]; }; then
        echo -e "${YELLOW}自动黑边探测中 (采样 ${detect_secs}s, 阈值 ${crop_black})...${NC}"
        detect_crop "$input_file" "$detect_secs" "$crop_black" "$crop_start"
        if [ -n "$DETECTED_CROP" ]; then
            local dc_x dc_y dc_w dc_h
            dc_x=$(echo "$DETECTED_CROP" | cut -d, -f1)
            dc_y=$(echo "$DETECTED_CROP" | cut -d, -f2)
            dc_w=$(echo "$DETECTED_CROP" | cut -d, -f3)
            dc_h=$(echo "$DETECTED_CROP" | cut -d, -f4)

            # 防线2：裁后面积不得小于原画面 10%，否则判定为整帧误检（全黑帧/极暗片）
            local area min_area
            area=$((dc_w * dc_h))
            min_area=$((width * height / 10))
            if [ "$area" -lt "$min_area" ]; then
                echo -e "${BLUE}自动裁剪: 探测面积过小，判定误检，跳过${NC}"
            else
                # 裁掉量取宽/高两个方向中较大的那个
                local cut_w cut_h cut
                cut_w=$((width  - dc_w))
                cut_h=$((height - dc_h))
                cut=$cut_w
                [ "$cut_h" -gt "$cut" ] && cut=$cut_h

                # 防线3：裁剪量阈值 —— 裁得太少不值得多一次重编码
                if [ "$cut" -lt "$crop_threshold" ]; then
                    echo -e "${BLUE}自动裁剪: 裁掉量 ${cut}px < ${crop_threshold}px，忽略${NC}"
                elif [ "$cut_w" -le 0 ] && [ "$cut_h" -le 0 ]; then
                    echo -e "${BLUE}自动裁剪: 未发现黑边（探测尺寸≥原始尺寸），不裁剪${NC}"
                else
                    # 包装成 (x,y,w,h) 复用下方手动 crop 的解析与滤镜拼接逻辑
                    crop_params="(${dc_x},${dc_y},${dc_w},${dc_h})"
                    echo -e "${YELLOW}自动裁剪: 应用探测结果 $crop_params (裁掉 W=${cut_w} H=${cut_h})${NC}"
                fi
            fi
        else
            echo -e "${BLUE}黑边探测无结果，跳过裁剪${NC}"
        fi
    fi

    if [ -n "$crop_params" ]; then
        local crop_clean=${crop_params:1:-1}
        IFS=',' read -r crop_x crop_y crop_w crop_h <<< "$crop_clean"
        actual_width=$crop_w
        actual_height=$crop_h
        filter_complex="crop=$crop_w:$crop_h:$crop_x:$crop_y"
        echo -e "裁剪后分辨率: ${actual_width}x${actual_height}"
    fi

    # 3.4 裁剪预览图：只要 crop_preview=1 且本次确有裁剪就生成，
    #     覆盖配置文件指定 / 全局裁剪窗口 / 自动黑边探测三种来源；
    #     起点由剪切起始时间或 crop_begin 决定，否则从头算；生成失败只告警，不影响主转码流程
    if [ "${crop_preview:-0}" -eq 1 ] && [ -n "$crop_params" ]; then
        local pv_crop=${crop_params:1:-1}
        local pv_start=0
        if [ -n "$crop_start" ]; then pv_start=$(time_to_seconds "$crop_start"); fi
        local pv_path="${output_dir}/${basename}_裁剪预览.png"
        if make_crop_preview "$input_file" "$pv_crop" "$pv_path" "${preview_at:-3}" "裁剪预览" "$pv_start"; then
            echo -e "${CYAN}裁剪预览: $pv_path${NC}"
        else
            echo -e "${YELLOW}裁剪预览生成失败，跳过（不影响转码）${NC}"
        fi
    fi
 #---------------------------------------------------------------------
    # 4. 处理缩放参数（手动指定 或 自动缩放）
    #---------------------------------------------------------------------
    local scaled_width=$actual_width
    local scaled_height=$actual_height
    local need_scale=false
    local scale_num=1
    local scale_den=1
    local auto_scale_applied=false

    if [ -n "$scale_ratio" ]; then
        # 手动缩放比例（来自配置文件）
        local scale_clean=${scale_ratio:1:-1}
        if [[ "$scale_clean" =~ ^([0-9]+)/([0-9]+)$ ]]; then
            scale_num=${BASH_REMATCH[1]}
            scale_den=${BASH_REMATCH[2]}
            if [ "$scale_den" -eq 0 ]; then
                echo -e "${RED}错误: 缩放分母不能为0${NC}"
                return 1
            fi
            if [ $scale_num -ne 1 ] || [ $scale_den -ne 1 ]; then
                need_scale=true
                scaled_width=$((actual_width * scale_num / scale_den))
                scaled_height=$((actual_height * scale_num / scale_den))
                # 确保宽度和高度为偶数（视频编码普遍要求）
                [ $((scaled_width % 2)) -eq 1 ] && scaled_width=$((scaled_width - 1))
                [ $((scaled_height % 2)) -eq 1 ] && scaled_height=$((scaled_height - 1))
                # 追加到滤镜链
                if [ -n "$filter_complex" ]; then
                    filter_complex="$filter_complex,scale=${scaled_width}:${scaled_height}"
                else
                    filter_complex="scale=${scaled_width}:${scaled_height}"
                fi
                echo -e "手动缩放比例: ${scale_num}/${scale_den}"
                echo -e "缩放后分辨率: ${scaled_width}x${scaled_height}"
            fi
        fi
    elif [ -z "$crop_params" ]; then
        # 文件夹模式且无手动缩放、无裁剪：尝试自动缩放
        local auto_scale_result=$(calculate_auto_scale $actual_width $actual_height)
        if [ -n "$auto_scale_result" ]; then
            read scale_num scale_den <<< "$auto_scale_result"
            need_scale=true
            auto_scale_applied=true

            # 根据视频方向计算缩放后的实际尺寸（保持宽高比）
            if [ $actual_height -gt $actual_width ]; then
                # 竖屏：将宽度缩放到 height_refer
                scaled_width=$height_refer
                scaled_height=$((actual_height * height_refer / actual_width))
            else
                # 横屏：将高度缩放到 height_refer
                scaled_height=$height_refer
                scaled_width=$((actual_width * height_refer / actual_height))
            fi

            # 确保偶数
            [ $((scaled_width % 2)) -eq 1 ] && scaled_width=$((scaled_width - 1))
            [ $((scaled_height % 2)) -eq 1 ] && scaled_height=$((scaled_height - 1))

            if [ -n "$filter_complex" ]; then
                filter_complex="$filter_complex,scale=${scaled_width}:${scaled_height}"
            else
                filter_complex="scale=${scaled_width}:${scaled_height}"
            fi

            echo -e "自动缩放: 较短边 > ${height_limit}px，缩放到 ${height_refer}px"
            echo -e "缩放后分辨率: ${scaled_width}x${scaled_height}"
        fi
    fi

    #---------------------------------------------------------------------
    # 5. 应用帧率限制（添加fps滤镜）
    #---------------------------------------------------------------------
    if [ "$need_reduce_fps" = true ]; then
        if [ -n "$filter_complex" ]; then
            filter_complex="$filter_complex,fps=$output_fps"
        else
            filter_complex="fps=$output_fps"
        fi
        echo -e "帧率限制: 从${fps}fps降低到${output_fps}fps"
    fi

    #---------------------------------------------------------------------
    # 6. 计算目标码率（基于最终缩放后的分辨率）
    #---------------------------------------------------------------------
    # 目标视频轨码率（由分辨率基准推算，不含音频）
    local target_bitrate=$(calculate_bitrate $scaled_width $scaled_height)
    echo -e "目标视频码率: ${target_bitrate}kbps"

    #---------------------------------------------------------------------
    # 7. 是否需要重新编码判断
    #    满足以下任一条件时必须编码：
    #    a) 需要缩放/裁剪/帧率降低
    #    b) 主视频流码率 > 目标视频码率 × bitrate_skip_ratio/100
    #    否则直接复制流
    #---------------------------------------------------------------------
    local need_encode=true
    if [ "$need_scale" = true ] || [ -n "$crop_params" ] || [ "$need_reduce_fps" = true ]; then
        need_encode=true
        [ "$need_scale" = true ] && echo -e "${YELLOW}需要缩放，重新编码${NC}"
        [ -n "$crop_params" ] && echo -e "${YELLOW}需要裁剪，重新编码${NC}"
        [ "$need_reduce_fps" = true ] && echo -e "${YELLOW}需要降低帧率，重新编码${NC}"
    elif [ $main_bitrate -gt 0 ]; then
        local ratio="${bitrate_skip_ratio:-120}"
        case "$ratio" in ''|*[!0-9]*) ratio=120 ;; esac
        [ "$ratio" -le 0 ] && ratio=120
        # 同口径比较：主视频流码率 vs 目标视频码率
        local threshold_bitrate=$(( target_bitrate * ratio / 100 ))
        local ratio_text=$(awk -v r="$ratio" 'BEGIN { printf "%g", r/100 }')
        if [ $main_bitrate -gt $threshold_bitrate ]; then
            need_encode=true
            echo -e "${YELLOW}重新编码: 主视频流码率(${main_bitrate}kbps) > 目标视频码率(${target_bitrate}kbps) × ${ratio_text}${NC}"
        else
            need_encode=false
            echo -e "${BLUE}跳过编码: 主视频流码率(${main_bitrate}kbps) ≤ 目标视频码率(${target_bitrate}kbps) × ${ratio_text}${NC}"
        fi
    else
        echo -e "${YELLOW}无法获取原始码率，重新编码${NC}"
        need_encode=true
    fi

    # 如果仅探测，直接返回
    if [ $only_probe -eq 1 ]; then
        return 0
    fi
    echo -e "输出到: $output_file"

    # 如果无需编码，直接复制/剪切
    if [ "$need_encode" = false ]; then
        if copy_or_cut_video "$input_file" "$output_file" "$start_time" "$end_time"; then
            log_status "$filename" "SUCCESS" "直接复制完成" "$log_file"
            echo -e "${GREEN}处理完成${NC}"
            return 0
        else
            log_status "$filename" "ERROR" "直接复制失败" "$log_file"
            echo -e "${RED}处理失败${NC}"
            return 1
        fi
    fi

    #---------------------------------------------------------------------
    # 8. 构建编码命令基础部分
    #---------------------------------------------------------------------
    # 优化：-ss 放在 -i 之前以实现快速 seek（注意：若时间范围精确要求，-ss 在 -i 之后更精确）
    # 这里使用快速 seek 方式，适用于绝大多数场景
    local ffmpeg_cmd="ffmpeg"
    ffmpeg_cmd="$ffmpeg_cmd -i \"$input_file\""
    if [ -n "$start_time" ] && [ "$start_time" != "0" ]; then
        ffmpeg_cmd="$ffmpeg_cmd -ss $start_time"
    fi
    if [ -n "$end_time" ]; then
        ffmpeg_cmd="$ffmpeg_cmd -to $end_time"
    fi

    # 滤镜和映射：若存在滤镜链，使用 -filter_complex 并映射输出标签 [v]
    if [ -n "$filter_complex" ]; then
        ffmpeg_cmd="$ffmpeg_cmd -filter_complex \"$filter_complex[v]\" -map \"[v]\""
    else
        # 无滤镜时直接映射第一个视频流
        ffmpeg_cmd="$ffmpeg_cmd -map 0:v:0"
    fi

    #---------------------------------------------------------------------
    # 9. 根据编码模式选择执行函数（CUDA下强制使用CRF/CQP）
    #---------------------------------------------------------------------
    local actual_2pass=$enc_2pass
    if [ $enc_cuda -eq 1 ] && [ $enc_2pass -eq 1 ]; then
        echo -e "${YELLOW}警告: CUDA不支持2-pass，将采用CQP恒定质量模式${NC}"
        actual_2pass=0
    fi

    local encode_result=0
    if [ $actual_2pass -eq 1 ]; then
        if encode_2pass "$ffmpeg_cmd" "$target_bitrate" "$output_file" "$output_fps"; then
            encode_result=0
        else
            encode_result=1
        fi
    else
        if encode_crf "$ffmpeg_cmd" "$target_bitrate" "$output_file" "$output_fps"; then
            encode_result=0
        else
            encode_result=1
        fi
    fi

    #---------------------------------------------------------------------
    # 10. 记录结果
    #---------------------------------------------------------------------
    if [ $encode_result -eq 0 ]; then
        log_status "$filename" "SUCCESS" "编码完成" "$log_file"
        echo -e "${GREEN}编码完成:${NC} $filename"
    else
        log_status "$filename" "ERROR" "编码过程失败" "$log_file"
        echo -e "${RED}编码失败:${NC} $filename"
    fi

    echo ""
    return $encode_result
}

#==============================================================================
# 主函数：程序入口
#==============================================================================
main() {
    # 显示当前配置
    echo -e "${GREEN}=== 视频转码脚本 ===${NC}"
    echo -e "视频编码: $CODEC_NAME"
    if [ $enc_cuda -eq 1 ]; then
        echo -e "硬件加速: CUDA (NVENC)"
    fi
    echo -e "编码模式: $([ $enc_2pass -eq 1 ] && [ $enc_cuda -eq 0 ] && echo "2-pass" || echo "CRF/CQP")"
    echo -e "音频编码: $AUDIO_CODEC ${AUDIO_BITRATE}"
    echo -e "码率基准: 视频轨: ${bitrate_base}kbps@${bitrate_base_pixels}px, HEVC=${bitrate_hevc_scale}/1000"
    if [ -n "$height_refer" ]; then
        echo -e "高度参考: ${height_refer}px (限制: ${height_limit}px)"
    fi
    if [ -n "$fps_limit" ]; then
        echo -e "帧率限制: ${fps_limit}fps"
    fi
    if [ -n "${crop_window:-}" ]; then
        echo -e "全局裁剪: ${crop_window}"
    fi
    if [ -n "${crop_begin:-}" ]; then
        echo -e "探测/预览起点: ${crop_begin} （无剪切起始时间时生效）"
    fi
    if [ "${auto_crop:-0}" -gt 0 ]; then
        local pv_tip="关"; [ "${crop_preview:-0}" -eq 1 ] && pv_tip="开"
        echo -e "自动黑边裁剪: 开启 (采样 ${auto_crop}s, 黑边阈值 ${crop_black}, 最小裁剪 ${crop_threshold}px, 预览图 ${pv_tip})"
    fi
    echo ""

    # 参数检查：必须提供两个参数
    if [ $# -ne 2 ]; then
        show_help
    fi

    local input="$1"
    local output_dir="$2"

    # 若输出目录不存在则创建
    if [ ! -d "$output_dir" ]; then
        mkdir -p "$output_dir"
        echo -e "创建输出目录: $output_dir"
    fi

    # 创建日志文件（带时间戳，存储在输出目录中）
    local log_file="${output_dir}/encode_$(date '+%Y%m%d_%H%M%S').log"
    echo -e "${PURPLE}日志文件: $log_file${NC}"
    echo "转码任务开始: $(date '+%Y-%m-%d %H:%M:%S')" > "$log_file"
    echo "输入: $input" >> "$log_file"
    echo "输出目录: $output_dir" >> "$log_file"
    echo "配置: $CODEC_NAME, 模式: $([ $enc_2pass -eq 1 ] && [ $enc_cuda -eq 0 ] && echo "2-pass" || echo "CRF/CQP")" >> "$log_file"
    if [ -n "$height_refer" ]; then
        echo "高度参考: ${height_refer}px (限制: ${height_limit}px)" >> "$log_file"
    fi
    if [ -n "$fps_limit" ]; then
        echo "帧率限制: ${fps_limit}fps" >> "$log_file"
    fi
    echo "码率基准(视频轨): ${bitrate_base}kbps@${bitrate_base_pixels}px, HEVC=${bitrate_hevc_scale}/1000, 跳过阈值=${bitrate_skip_ratio}%" >> "$log_file"
    if [ -n "${crop_window:-}" ]; then
        echo "全局裁剪: ${crop_window}" >> "$log_file"
    fi
    if [ -n "${crop_begin:-}" ]; then
        echo "探测/预览起点: ${crop_begin} （无剪切起始时间时生效）" >> "$log_file"
    fi
    echo "" >> "$log_file"

    #---------------------------------------------------------------------
    # 检查必要的依赖工具
    #---------------------------------------------------------------------
    if ! command -v ffmpeg &> /dev/null; then
        echo -e "${RED}错误: ffmpeg未安装${NC}"
        log_status "SYSTEM" "ERROR" "ffmpeg未安装" "$log_file"
        exit 1
    fi
    if ! command -v jq &> /dev/null; then
        echo -e "${RED}错误: jq未安装，请先安装jq${NC}"
        log_status "SYSTEM" "ERROR" "jq未安装" "$log_file"
        echo "Ubuntu/Debian: sudo apt-get install jq"
        echo "CentOS/RHEL: sudo yum install jq"
        echo "macOS: brew install jq"
        exit 1
    fi

    #---------------------------------------------------------------------
    # 构建待处理文件列表
    # - 若输入是目录：递归搜索所有支持的视频文件
    # - 若输入是文件：视为配置文件，逐行解析
    #---------------------------------------------------------------------
    local file_list=()
    local parse_line=n   # n=直接处理文件路径；y=按配置文件解析行
    if [ -d "$input" ]; then
        echo -e "${GREEN}处理目录:${NC} $input"

        # 常见视频扩展名列表（不区分大小写）
        local video_extensions=("mp4" "avi" "mkv" "mov" "wmv" "flv" "webm" "m4v" "mpg" "mpeg" "ts" "3gp" "f4v" "rmvb" "rm" "asf" "vob" "dat" "mts" "m2ts")

        # 使用临时文件存储找到的文件路径（以空字符分隔，避免路径中的空格问题）
        tmpfile=$(mktemp)
        for ext in "${video_extensions[@]}"; do
            find "$input" -type f \( -iname "*.${ext}" \) -print0 2>/dev/null >> "$tmpfile"
        done

        # 读取临时文件到数组
        while IFS= read -r -d '' file; do
            file_list+=("$file")
        done < "$tmpfile"
        rm -f "$tmpfile"

    elif [ -f "$input" ]; then
        echo -e "${GREEN}处理配置文件:${NC} $input"
        parse_line=y

        local line_number=0
        while IFS= read -r line || [ -n "$line" ]; do
            line_number=$((line_number + 1))

            # 去除首尾空白
            local line_trimmed=$(echo "$line" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')
            # 跳过空行和注释行（以#开头）
            if [[ -z "$line_trimmed" || "$line_trimmed" =~ ^# ]]; then
                continue
            fi

            # 解析行格式：文件名 [时间] (裁剪) <缩放>
            if [[ "$line_trimmed" =~ ^([^[\(<]+)(\[.*\])?[[:space:]]*(\(.*\))?[[:space:]]*(<.*>)?$ ]]; then
                local fname=$(echo "${BASH_REMATCH[1]}" | xargs)  # 去掉多余空格
                if [ ! -f "$fname" ]; then
                    echo -e "${RED}错误 (第${line_number}行): 文件不存在 - $fname${NC}"
                    log_status "$fname" "ERROR" "第${line_number}行: 文件不存在" "$log_file"
                    continue
                fi
                file_list+=("$line_trimmed")
            else
                echo -e "${RED}错误 (第${line_number}行): 格式不正确${NC}"
                log_status "LINE $line_number" "ERROR" "格式不正确: $line_trimmed" "$log_file"
            fi
        done < "$input"
    else
        echo -e "${RED}错误: 输入不存在${NC}"
        show_help
    fi

    #---------------------------------------------------------------------
    # 依次处理每个文件
    #---------------------------------------------------------------------
    local total=${#file_list[@]}
    local count=0
    local success_count=0
    local error_count=0
    echo -e "需要处理 $total 个视频文件"

    for file in "${file_list[@]}"; do
        count=$((count + 1))
        echo -e "${CYAN}==================== $count/$total ====================${NC}"

        if [ $parse_line = n ]; then
            # 目录模式：直接传递文件路径
            if [ ! -f "$file" ]; then
                echo -e "${RED}错误: 文件不存在 - $file${NC}"
                log_status "$file" "ERROR" "文件不存在" "$log_file"
                error_count=$((error_count + 1))
                continue
            fi
            echo -e "${YELLOW}文件: $file${NC}"

            # 临时关闭 set -e，允许单个文件失败后继续处理下一个
            set +e
            encode_video "$file" "$output_dir" "" "" "" "$log_file"
            local result=$?
            set -e
        else
            # 配置文件模式：再次解析行内容，提取各个参数
            if [[ "$file" =~ ^([^[\(<]+)(\[.*\])?[[:space:]]*(\(.*\))?[[:space:]]*(<.*>)?$ ]]; then
                local fname=$(echo "${BASH_REMATCH[1]}" | xargs)
                local time_range="${BASH_REMATCH[2]}"
                local crop_params="${BASH_REMATCH[3]}"
                local scale_ratio="${BASH_REMATCH[4]}"

                if [ ! -f "$fname" ]; then
                    echo -e "${RED}错误: 文件不存在 - $fname${NC}"
                    log_status "$fname" "ERROR" "文件不存在" "$log_file"
                    error_count=$((error_count + 1))
                    continue
                fi

                echo -e "${YELLOW}文件: $fname${NC}"
                [ -n "$time_range" ] && echo -e "${YELLOW}时间范围: $time_range${NC}"
                [ -n "$crop_params" ] && echo -e "${YELLOW}裁剪参数: $crop_params${NC}"
                [ -n "$scale_ratio" ] && echo -e "${YELLOW}缩放比例: $scale_ratio${NC}"

                set +e
                encode_video "$fname" "$output_dir" "$time_range" "$crop_params" "$scale_ratio" "$log_file"
                local result=$?
                set -e
            else
                # 安全兜底：正常情况下不会执行到这里
                echo -e "${RED}错误: 无法解析行 - $file${NC}"
                log_status "LINE" "ERROR" "无法解析: $file" "$log_file"
                error_count=$((error_count + 1))
                continue
            fi
        fi

        # 统计结果（使用安全的自增写法）
        case $result in
            0) success_count=$((success_count + 1)) ;;
            *) error_count=$((error_count + 1)) ;;
        esac

        # 文件之间增加空行提高可读性
        if [ $count -lt $total ]; then
            echo ""
        fi
    done

    #---------------------------------------------------------------------
    # 输出最终统计信息
    #---------------------------------------------------------------------
    echo -e "${CYAN}================================================${NC}"
    echo -e "${GREEN}任务完成统计:${NC}"
    echo -e "总共处理: $total 个文件"
    echo -e "${GREEN}成功:${NC} $success_count"
    echo -e "${RED}失败:${NC} $error_count"
    echo -e "${PURPLE}日志文件:${NC} $log_file"

    # 同时写入日志文件
    echo "" >> "$log_file"
    echo "任务完成统计:" >> "$log_file"
    echo "总共处理: $total 个文件" >> "$log_file"
    echo "成功: $success_count" >> "$log_file"
    echo "失败: $error_count" >> "$log_file"
    echo "转码任务结束: $(date '+%Y-%m-%d %H:%M:%S')" >> "$log_file"

    echo -e "${GREEN}所有任务完成！${NC}"
}

# 脚本入口
main "$@"
