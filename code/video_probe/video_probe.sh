#!/usr/bin/env bash
#==============================================================================
# 视频信息探测脚本 (Bash / Linux)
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
#   ./video_probe.sh <探测目录> [输出目录]
#   输出目录不指定 -> 在【探测目录的父目录】下输出
#                     例: /mnt/e/1118            -> /mnt/e/1118_video_info.csv
#   输出目录指定   -> 直接在指定目录内输出
#                     例: /mnt/e/1118 /mnt/e/out -> /mnt/e/out/1118_video_info.csv
#
# 依赖：ffprobe（ffmpeg 套件，需在 PATH 中或与脚本同目录）
#       python3（解析 ffprobe 的 JSON 输出）
#       iconv（仅在 FILE_ENCODE=0 时需要，缺失时清单自动以 UTF-8 无 BOM 输出）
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
#                        注意：英文 / 日文 Windows 上 Excel 仍按当地 ANSI 解码，
#                        那种环境请用 1 或 2。
#
#   1 = UTF-8 无 BOM    记事本 / VS Code / LibreOffice 均正常；Excel 双击会
#                        乱码，需用「数据 -> 从文本/CSV -> 编码选 UTF-8」导入
#
#   2 = UTF-8 with BOM  同上，Excel 双击同样乱码（还会把 BOM 三字节当成
#                        首个单元格的内容）
FILE_ENCODE=0

# 视频扩展名白名单（比较时统一转小写）
VIDEO_EXTS="mp4 mkv avi mov wmv flv webm m4v ts mts m2ts rm rmvb vob mpg mpeg 3gp f4v asf ogv divx"

# 是否打印每个文件的探测结果（关掉更安静，出错仍会提示）
VERBOSE_PROBE=1

# ------------------------------------------------------------------------------
# 码率口径
#   average   = 文件大小×8÷容器时长，平均总码率，与 Windows 属性「总比特率」
#               一致（默认）。VBR、封装开销、标称值不准都能得到可复现的结果。
#   container = ffprobe 的 format.bit_rate 标称值；部分 MKV/FLV 缺失或写成占位值。
#   两种口径统一换算为 kbps（1 kbps = 1000 bps）；缺失时互为后备，都取不到记 0。
BITRATE_SOURCE="average"

# ffprobe 只输出用到的字段，不输出 filename / tags / chapters / disposition。
# 输出恒定几百字节且为 ASCII，中文路径不会进入 JSON，也不会触发解析长度上限。
FFPROBE_ENTRIES="stream=codec_type,codec_name,width,height,r_frame_rate,duration,bit_rate:format=duration,bit_rate"

#==============================================================================
# 2. 控制台输出
#==============================================================================
if [ -t 1 ]; then
    C_RED=$'\033[31m'; C_GREEN=$'\033[32m'; C_YELLOW=$'\033[33m'
    C_BLUE=$'\033[34m'; C_OFF=$'\033[0m'
else
    C_RED=''; C_GREEN=''; C_YELLOW=''; C_BLUE=''; C_OFF=''
fi
log_info() { echo "${C_BLUE}[信息]${C_OFF} $*"; }
log_ok()   { echo "${C_GREEN}[完成]${C_OFF} $*"; }
log_warn() { echo "${C_YELLOW}[警告]${C_OFF} $*"; }
log_err()  { echo "${C_RED}[错误]${C_OFF} $*"; }

#==============================================================================
# 3. 显示帮助
#==============================================================================
show_help() {
    cat <<'EOF'
用法: video_probe.sh <探测目录> [输出目录]

参数:
  探测目录    必填。要递归扫描的目录
  输出目录    可选。不指定时输出到【探测目录的父目录】

输出文件（文件名以探测目录名开头）:
  <目录名>_video_info.csv
      Tab 分隔，编码由脚本配置区 FILE_ENCODE 决定
      （默认 0 = ANSI/GB18030，简体中文 Windows 的 Excel 可直接双击打开；
        遇无法编码的字符会自动回退为 UTF-8 无 BOM，清单仍完整产出）
      列: 编码类型 帧宽 帧高 帧率(fps) 时长(hh:mm:ss) 码率(kbps) 大小(MB) 文件名 所在路径
      「所在路径」是文件所在的目录，不含文件名

编码开关:
  打开脚本，改配置区的 FILE_ENCODE：
      0 = ANSI/GB18030（默认）   1 = UTF-8 无 BOM   2 = UTF-8-BOM
  选 0 时若遇无法编码的字符，会自动回退为 UTF-8 无 BOM

码率口径:
  打开脚本，改配置区的 BITRATE_SOURCE：
      average   = 文件大小×8÷时长，平均总码率，与 Windows 属性「总比特率」一致（默认）
      container = ffprobe 的 format.bit_rate 标称值（部分容器缺失或不准）
  两种口径均以 kbps 写出，缺失时互为后备

依赖: ffprobe 需在 PATH 中；python3 用于解析 JSON；FILE_ENCODE=0 时另需 iconv

示例:
  ./video_probe.sh /mnt/e/1118
  ./video_probe.sh /mnt/e/1118 /mnt/e/out
EOF
}

#==============================================================================
# 4. 格式化与通用工具
#==============================================================================

# 判断扩展名是否属于视频（参数：文件名）
is_video() {
    local ext
    ext="${1##*.}"
    [ "$ext" = "$1" ] && return 1
    ext=$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')
    case " $VIDEO_EXTS " in
        *" $ext "*) return 0 ;;
        *) return 1 ;;
    esac
}

# 任意 ffprobe 数值字段 -> 非负数字；"N/A" / 空 / 非数字 -> 0
num_clean() {
    awk -v v="$1" 'BEGIN {
        if (v ~ /^[0-9]+([.][0-9]+)?([eE][+-]?[0-9]+)?$/ && v+0 >= 0) printf "%.6f", v+0
        else printf "0"
    }'
}

# 秒数 -> hh:mm:ss（超过 24 小时自然进位，不按天截断）
fmt_duration() {
    awk -v s="$(num_clean "$1")" 'BEGIN {
        t = int(s + 0); if (t < 0) t = 0
        printf "%02d:%02d:%02d", int(t/3600), int((t%3600)/60), t%60
    }'
}

# 帧率分数 -> 两位小数（处理 "30000/1001"、"0/0"、"30/0" 等异常）
fmt_fps() {
    local r="$1" num den
    case "$r" in ''|*[!/0-9]*) printf '0.00'; return ;; esac
    num="${r%%/*}"; den="${r##*/}"
    [ "$num" = "$r" ] && { printf '0.00'; return; }
    case "$num" in ''|*[!0-9]*) printf '0.00'; return ;; esac
    case "$den" in ''|*[!0-9]*) printf '0.00'; return ;; esac
    [ "$den" -eq 0 ] && { printf '0.00'; return; }
    awk -v n="$num" -v d="$den" 'BEGIN { printf "%.2f", int(n/d*100 + 0.5)/100 }'
}

# 码率 -> kbps
#   参数: $1=文件字节数 $2=容器时长(秒) $3=format.bit_rate(bps)
#   average / container 两口径缺失时互为后备，结果按整数 kbps 四舍五入
fmt_bitrate() {
    local sz dur nom
    sz=$(num_clean "$1"); dur=$(num_clean "$2"); nom=$(num_clean "$3")
    awk -v s="$sz" -v d="$dur" -v n="$nom" -v mode="$BITRATE_MODE" 'BEGIN {
        avg = (d > 0 && s > 0) ? s*8/d/1000 : 0
        nom = (n > 0) ? n/1000 : 0
        if (mode == "container") k = (nom > 0) ? nom : avg
        else                     k = (avg > 0) ? avg : nom
        printf "%.0f", int(k + 0.5)
    }'
}

# 字节 -> MB，保留两位小数（1 MB = 1048576 字节）
fmt_mb() {
    awk -v s="$(num_clean "$1")" 'BEGIN { printf "%.2f", int(s/1048576*100 + 0.5)/100 }'
}

# 清洗 CSV 字段：Tab 与换行会撑歪列，替换成空格
csv_clean() {
    printf '%s' "$1" | tr '\t\r\n' '   '
}

#==============================================================================
# 5. CSV 编码解析与写入
#==============================================================================

# 校验并规范化配置，结果写入 ENC_MODE / BITRATE_MODE
#   非法值 / 空值 -> 警告并回落默认值（不中断扫描）
check_config() {
    case "$FILE_ENCODE" in
        0|1|2) ENC_MODE="$FILE_ENCODE" ;;
        '')
            log_warn "配置区 FILE_ENCODE 为空，已回落为 0 (ANSI/GB18030)"
            ENC_MODE=0
            ;;
        *)
            log_warn "配置区 FILE_ENCODE 非法值 [$FILE_ENCODE]，已回落为 0 (ANSI/GB18030)"
            ENC_MODE=0
            ;;
    esac
    case "$BITRATE_SOURCE" in
        average|container) BITRATE_MODE="$BITRATE_SOURCE" ;;
        *)
            log_warn "配置区 BITRATE_SOURCE 非法值 [$BITRATE_SOURCE]，已回落为 average"
            BITRATE_MODE="average"
            ;;
    esac
}

# 按指定编码把 stdin 写入 $1
#   $2 = 模式覆盖（回退路径传 1），不传则用 ENC_MODE
#   返回码: 0=成功   1=写入失败   2=GB18030 不可用或转换失败，调用方应回退 UTF-8 无 BOM
#   GB18030 转换不带 //IGNORE：无法编码的字符不会被静默丢弃，而是触发回退
write_encoded() {
    local out="$1" mode="${2:-$ENC_MODE}" rc=0 tmp
    case "$mode" in
        0)  # ANSI (GB18030)，简中 Windows 的 Excel 可直接双击打开
            if ! command -v iconv >/dev/null 2>&1; then
                rc=2
            else
                tmp=$(mktemp) || return 1
                if iconv -f UTF-8 -t GB18030 > "$tmp" 2>/dev/null; then
                    cat "$tmp" > "$out" || rc=1
                else
                    rc=2
                fi
                rm -f "$tmp"
            fi
            ;;
        1)  # UTF-8 无 BOM
            cat > "$out" || rc=1
            ;;
        2)  # UTF-8 with BOM（BOM 是编码之后的字节，直接前置即可）
            { printf '\xef\xbb\xbf'; cat; } > "$out" || rc=1
            ;;
        *)
            rc=2
            ;;
    esac
    return $rc
}

#==============================================================================
# 6. ffprobe 调用与单文件探测
#==============================================================================

# 定位 ffprobe：先找 PATH，再找脚本同目录
find_ffprobe() {
    if command -v ffprobe >/dev/null 2>&1; then
        FFPROBE_CMD=$(command -v ffprobe)
        return 0
    fi
    local side
    side="$(cd "$(dirname "${BASH_SOURCE[0]}")" 2>/dev/null && pwd)/ffprobe"
    if [ -x "$side" ]; then
        FFPROBE_CMD="$side"
        return 0
    fi
    return 1
}

# 调用 ffprobe，结果写入 FF_OUT / FF_ERR / FF_RC
#   退出码与 stderr 只作诊断，不参与成败判定
run_ffprobe() {
    FF_OUT=$("$FFPROBE_CMD" -v error -show_entries "$FFPROBE_ENTRIES" -of json "$1" 2>"$ERR_FILE")
    FF_RC=$?
    FF_ERR=$(tr '\n\r' '  ' < "$ERR_FILE" | cut -c1-240)
}

# 探测单个文件（结果写入全局变量）
#   P_CODEC P_WIDTH P_HEIGHT P_FPS P_DUR P_BR P_SIZE P_OK P_FAIL
#   成败判据：能否解析出视频流；失败时 P_FAIL 带 ffprobe 退出码与错误摘要
probe_file() {
    local path="$1" parsed
    P_CODEC='unknown'; P_WIDTH=0; P_HEIGHT=0; P_FPS='0/0'
    P_DUR=0; P_BR=0; P_SIZE=0; P_OK=0; P_FAIL=''

    # 文件大小无论如何都取，失败时也能显示大小
    P_SIZE=$(stat -c '%s' "$path" 2>/dev/null || printf '0')
    case "$P_SIZE" in ''|*[!0-9]*) P_SIZE=0 ;; esac

    run_ffprobe "$path"

    if [ -z "$FF_OUT" ]; then
        P_FAIL="ffprobe 无输出 (退出码 $FF_RC${FF_ERR:+: $FF_ERR})"
        return 1
    fi

    if command -v python3 >/dev/null 2>&1; then
        parsed=$(printf '%s' "$FF_OUT" | python3 -c '
import sys, json

def num(v):
    try:
        f = float(v)
        return f if f >= 0 else 0.0
    except (TypeError, ValueError):
        return 0.0

try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(1)

# TS / M2TS 等流的 video 信息可能只出现在 programs[].streams[] 里
streams = list(d.get("streams") or [])
for p in (d.get("programs") or []):
    streams.extend(p.get("streams") or [])
v = None
for s in streams:
    if s.get("codec_type") == "video":
        v = s
        break
if v is None:
    sys.exit(1)

f = d.get("format") or {}
# 时长统一以容器为准（与 Windows 属性一致），容器缺失才用视频流
dur = num(f.get("duration")) or num(v.get("duration"))
print(v.get("codec_name") or "unknown")
print(int(num(v.get("width"))))
print(int(num(v.get("height"))))
print(v.get("r_frame_rate") or "0/0")
print("%.6f" % dur)
print("%.6f" % num(f.get("bit_rate")))
' 2>/dev/null) || {
            P_FAIL="JSON 解析失败 / 无视频流 (退出码 $FF_RC${FF_ERR:+: $FF_ERR})"
            return 1
        }
        [ -z "$parsed" ] && {
            P_FAIL="解析结果为空 (退出码 $FF_RC${FF_ERR:+: $FF_ERR})"
            return 1
        }
        P_CODEC=$(printf '%s' "$parsed" | sed -n '1p')
        P_WIDTH=$(printf '%s' "$parsed" | sed -n '2p')
        P_HEIGHT=$(printf '%s' "$parsed" | sed -n '3p')
        P_FPS=$(printf '%s' "$parsed" | sed -n '4p')
        P_DUR=$(printf '%s' "$parsed" | sed -n '5p')
        P_BR=$(printf '%s' "$parsed" | sed -n '6p')
    else
        # 无 python3 时按精简 JSON 的对象块取第一个视频流（主路径以 python3 为准）
        parsed=$(printf '%s' "$FF_OUT" | awk '
            BEGIN { RS = "}" }
            /"codec_type": *"video"/ {
                codec = ""; w = 0; h = 0; fps = "0/0"; dur = "0"; br = "0"
                n = split($0, kv, ",")
                for (i = 1; i <= n; i++) {
                    if      (kv[i] ~ /"codec_name"/)   { codec = kv[i]; sub(/.*"codec_name": *"/, "", codec); sub(/".*/, "", codec) }
                    else if (kv[i] ~ /"width"/)        { w = kv[i]; gsub(/[^0-9]/, "", w) }
                    else if (kv[i] ~ /"height"/)       { h = kv[i]; gsub(/[^0-9]/, "", h) }
                    else if (kv[i] ~ /"r_frame_rate"/) { fps = kv[i]; sub(/.*"r_frame_rate": *"/, "", fps); sub(/".*/, "", fps) }
                    else if (kv[i] ~ /"duration"/)     { dur = kv[i]; gsub(/[^0-9.]/, "", dur) }
                    else if (kv[i] ~ /"bit_rate"/)     { br = kv[i]; gsub(/[^0-9.]/, "", br) }
                }
                print (codec == "" ? "unknown" : codec)
                print (w == "" ? 0 : w)
                print (h == "" ? 0 : h)
                print fps
                print (dur == "" ? 0 : dur)
                print (br == "" ? 0 : br)
                exit
            }
        ')
        [ -z "$parsed" ] && {
            P_FAIL="无视频流 (退出码 $FF_RC${FF_ERR:+: $FF_ERR})"
            return 1
        }
        P_CODEC=$(printf '%s' "$parsed" | sed -n '1p')
        P_WIDTH=$(printf '%s' "$parsed" | sed -n '2p')
        P_HEIGHT=$(printf '%s' "$parsed" | sed -n '3p')
        P_FPS=$(printf '%s' "$parsed" | sed -n '4p')
        P_DUR=$(printf '%s' "$parsed" | sed -n '5p')
        P_BR=$(printf '%s' "$parsed" | sed -n '6p')
    fi

    : "${P_CODEC:=unknown}"; : "${P_WIDTH:=0}"; : "${P_HEIGHT:=0}"
    : "${P_FPS:=0/0}"; : "${P_DUR:=0}"; : "${P_BR:=0}"
    P_OK=1
    return 0
}

#==============================================================================
# 7. 主流程
#==============================================================================
main() {
    # ---------------- 参数解析 ----------------
    if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
        show_help
        return 0
    fi
    if [ $# -lt 1 ] || [ -z "$1" ]; then
        show_help
        return 1
    fi

    local scan_dir="$1" out_dir="$2"

    # 配置校验（非法 / 空值回落默认值，不中断）
    check_config

    if [ ! -d "$scan_dir" ]; then
        log_err "探测目录不存在或不是目录: $scan_dir"
        return 1
    fi

    # 转绝对路径，CSV 里记录的「所在路径」才有意义
    scan_dir=$(cd "$scan_dir" 2>/dev/null && pwd -P) || {
        log_err "无法解析探测目录: $scan_dir"
        return 1
    }

    local dir_name
    dir_name=$(basename "$scan_dir")
    [ -z "$dir_name" ] && dir_name="root"      # 探测 "/" 时 basename 为空

    # 输出目录未指定 -> 探测目录的父目录；根目录没有父目录，就在自己下面输出
    if [ -z "$out_dir" ]; then
        local parent
        parent=$(dirname "$scan_dir")
        if [ "$parent" = "$scan_dir" ]; then
            out_dir="$scan_dir"
        else
            out_dir="$parent"
        fi
    fi
    # 已存在则不再创建（目录本来就在，多此一举反而可能 EPERM）
    if [ ! -d "$out_dir" ]; then
        mkdir -p "$out_dir" || {
            log_err "无法创建输出目录: $out_dir"
            return 1
        }
    fi
    out_dir=$(cd "$out_dir" 2>/dev/null && pwd -P) || {
        log_err "无法进入输出目录: $out_dir"
        return 1
    }

    local csv_file="$out_dir/${dir_name}_video_info.csv"

    # ---------------- 依赖检查 ----------------
    if ! find_ffprobe; then
        log_err "未找到 ffprobe，请先安装 ffmpeg 并确保 ffprobe 在 PATH 中"
        return 1
    fi
    if ! command -v python3 >/dev/null 2>&1; then
        log_warn "未找到 python3，将使用精简 JSON 的字段提取路径"
    fi

    local enc_label bitrate_label
    case "$ENC_MODE" in
        0) enc_label="ANSI / GB18030 (0)" ;;
        1) enc_label="UTF-8 无 BOM (1)" ;;
        2) enc_label="UTF-8 with BOM (2)" ;;
    esac
    case "$BITRATE_MODE" in
        average)   bitrate_label="平均总码率 (average)" ;;
        container) bitrate_label="容器标称码率 (container)" ;;
    esac

    echo '=============================================='
    log_info "视频信息探测"
    log_info "探测目录: $scan_dir"
    log_info "输出目录: $out_dir"
    log_info "ffprobe : $FFPROBE_CMD"
    log_info "编码设置: $enc_label"
    log_info "码率口径: $bitrate_label"
    echo '=============================================='

    # ---------------- 逐个文件探测并写 CSV ----------------
    # 先写临时文件（UTF-8 中间态），跑完按 ENC_MODE 转码落盘，中途失败不留半成品
    local tmp_csv total=0 video_cnt=0 fail_cnt=0 used_fallback=0 enc_rc=0
    tmp_csv=$(mktemp) || { log_err "无法创建临时文件"; return 1; }
    ERR_FILE=$(mktemp) || { rm -f "$tmp_csv"; log_err "无法创建临时文件"; return 1; }

    # 中间态固定 UTF-8 无 BOM，GB18030 / BOM 转换都在最后 write_encoded 里做
    {
        printf 'sep=\t\n'
        printf '编码类型\t帧宽\t帧高\t帧率(fps)\t时长(hh:mm:ss)\t码率(kbps)\t大小(MB)\t文件名\t所在路径\n'
    } > "$tmp_csv" 2>/dev/null || {
        rm -f "$tmp_csv" "$ERR_FILE"
        log_err "无法写入临时文件"
        return 1
    }

    # NUL 分隔 + 字节序排序：含空格、中文、全角括号、换行的路径都完整，多次运行结果可比对
    while IFS= read -r -d '' fpath; do
        total=$((total + 1))
        is_video "$(basename "$fpath")" || continue
        video_cnt=$((video_cnt + 1))

        local rel="${fpath#"$scan_dir"/}"
        if probe_file "$fpath"; then
            local dur_s fps_s br_s mb
            dur_s=$(fmt_duration "$P_DUR")
            fps_s=$(fmt_fps "$P_FPS")
            br_s=$(fmt_bitrate "$P_SIZE" "$P_DUR" "$P_BR")
            mb=$(fmt_mb "$P_SIZE")
            # 所在路径 = 文件所在目录（不含文件名）
            printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
                "$P_CODEC" "$P_WIDTH" "$P_HEIGHT" "$fps_s" "$dur_s" "$br_s" "$mb" \
                "$(csv_clean "$(basename "$fpath")")" \
                "$(csv_clean "$(dirname "$fpath")")" \
                >> "$tmp_csv"
            if [ "$VERBOSE_PROBE" -eq 1 ]; then
                echo "$(printf '%05d:' $video_cnt) $rel -> $P_CODEC ${P_WIDTH}x${P_HEIGHT} ${fps_s}fps ${dur_s} ${br_s}kbps ${mb}MB"
            fi
        else
            fail_cnt=$((fail_cnt + 1))
            # 失败也留一行，便于回头排查；大小仍有效
            printf 'unknown\t0\t0\t0.00\t00:00:00\t0\t%s\t%s\t%s\n' \
                "$(fmt_mb "$P_SIZE")" \
                "$(csv_clean "$(basename "$fpath")")" \
                "$(csv_clean "$(dirname "$fpath")")" \
                >> "$tmp_csv"
            log_warn "探测失败: $rel  ($(fmt_mb "$P_SIZE") MB) | $P_FAIL"
        fi
    done < <(find "$scan_dir" -type f -print0 | LC_ALL=C sort -z)

    # 落盘：按 ENC_MODE 转码（不用 mv：VMware 共享目录 hgfs 上 mv 保留时间戳会 EPERM）
    write_encoded "$csv_file" "$ENC_MODE" < "$tmp_csv"
    enc_rc=$?

    if [ "$enc_rc" -eq 2 ]; then
        # GB18030 不可用或转换失败 -> 自动回退 UTF-8 无 BOM 重写一次，清单照常产出
        log_warn "GB18030 输出未成功（环境不提供该编码，或内容含其无法编码的字符）"
        log_warn "已自动改以 UTF-8 无 BOM 重新写入，清单内容完整、文件名未做替换"
        if ! write_encoded "$csv_file" 1 < "$tmp_csv"; then
            rm -f "$tmp_csv" "$ERR_FILE"
            log_err "UTF-8 无 BOM 写入仍失败: $csv_file"
            return 1
        fi
        # 在清单末尾留一行可见标记，避免文件被转手后看不出实际编码
        printf '\n# 注：本清单原请求 GB18030，实际以 UTF-8 无 BOM 写出；内容完整，文件名未做任何替换。\n' >> "$csv_file"
        used_fallback=1
    elif [ "$enc_rc" -ne 0 ]; then
        rm -f "$tmp_csv" "$ERR_FILE"
        log_err "写入清单失败: $csv_file"
        return 1
    fi
    rm -f "$tmp_csv" "$ERR_FILE"

    # ---------------- 结果汇总 ----------------
    echo '=============================================='
    log_ok '扫描完成'
    log_info "扫描文件: $total"
    log_info "视频文件: $video_cnt"
    [ "$fail_cnt" -gt 0 ] && log_warn "探测失败: $fail_cnt"
    log_info "清单文件: $csv_file"
    if [ "$used_fallback" -eq 1 ]; then
        log_warn "清单实际编码: UTF-8 无 BOM（GB18030 已回退，用记事本 / VS Code 打开正常）"
    else
        log_info "清单实际编码: $enc_label"
    fi
    echo '=============================================='
    return 0
}

#==============================================================================
# 8. 脚本入口
#==============================================================================
main "$@"
