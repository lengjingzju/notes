#!/usr/bin/env bash
#==============================================================================
# 视频信息探测脚本 (Bash / Linux)
# ------------------------------------------------------------------------------
# 功能：
#   递归扫描指定目录，用 ffprobe 探测所有视频文件的编码信息，
#   在输出目录生成一份清单：
#     <目录名>_video_info.csv    视频清单（Tab 分隔，编码由 FILE_ENCODE 决定，默认 ANSI/GB18030）
#
# 用法：
#   ./video_probe.sh <探测目录> [输出目录]
#
#   输出目录不指定 -> 在【探测目录的父目录】下输出
#                     例: /mnt/e/1118            -> /mnt/e/1118_video_info.csv
#   输出目录指定   -> 直接在指定目录内输出
#                     例: /mnt/e/1118 /mnt/e/out -> /mnt/e/out/1118_*
#
# 依赖：ffprobe（ffmpeg 套件，需在 PATH 中）
#==============================================================================

#==============================================================================
# 配置区
#==============================================================================

# ------------------------------------------------------------------------------
# CSV 文件编码
#   0 = ANSI (GB18030)  【默认】国标汉字编码，简体中文 Windows 的 Excel
#                        双击 .csv 即可正常显示，无需导入向导。
#                        特意不用旧 GBK(代码页 936)：GB18030 是 GBK 的严格超集，
#                        额外支持生僻字（㐈）、欧元符号（€）、半角片假名、
#                        emoji（🎬）等，GBK 遇这些字符会转换失败。
#                        【自动回退】若仍遇到无法编码的字符（极少见），会自动
#                        改用 UTF-8 无 BOM 重新写一次：清单照常产出、不中断，
#                        文件名一字不改（绝不静默替换成 '?'），并在末尾留一行
#                        标记、汇总里标明本份清单的实际编码。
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
VERBOSE_PROBE=0

#==============================================================================
# 颜色输出（风格与 video_convert.sh 保持一致）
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
# 显示帮助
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

依赖: ffprobe 需在 PATH 中

示例:
  ./video_probe.sh /mnt/e/1118
  ./video_probe.sh /mnt/e/1118 /mnt/e/out
EOF
}

#==============================================================================
# 工具函数
#==============================================================================

# 判断扩展名是否属于视频（参数：文件名）
is_video() {
    local ext
    ext="${1##*.}"
    ext=$(printf '%s' "$ext" | tr '[:upper:]' '[:lower:]')
    case " $VIDEO_EXTS " in
        *" $ext "*) return 0 ;;
        *) return 1 ;;
    esac
}

# 秒数 -> hh:mm:ss（超过 24 小时自然进位，不按天截断，监控/纪录片不会被算错）
fmt_duration() {
    local sec="$1"
    sec="${sec%%.*}"
    case "$sec" in ''|*[!0-9]*) sec=0 ;; esac
    printf '%02d:%02d:%02d' "$((sec / 3600))" "$(((sec % 3600) / 60))" "$((sec % 60))"
}

# 帧率分数 -> 两位小数（处理 "30000/1001"、"0/0"、"30/0" 等异常）
fmt_fps() {
    local r="$1" num den
    case "$r" in
        ''|0|0/0|*/0) printf '0.00'; return ;;
    esac
    num="${r%%/*}"; den="${r##*/}"
    case "$den" in ''|*[!0-9]*) printf '0.00'; return ;; esac
    case "$num" in ''|*[!0-9]*) printf '0.00'; return ;; esac
    awk -v n="$num" -v d="$den" 'BEGIN { printf "%.2f", n/d }'
}

# 码率：优先 format.bit_rate，缺失（部分 MKV/FLV）则用 大小*8/时长 兜底
# 参数: $1=bit_rate $2=size_bytes $3=duration_seconds
fmt_bitrate() {
    local br="$1" sz="$2" dur="$3" kbps
    case "$br" in ''|*[!0-9]*) br=0 ;; esac
    if [ "$br" -gt 0 ]; then
        kbps=$((br / 1000))
    else
        case "$sz" in ''|*[!0-9]*) sz=0 ;; esac
        case "$dur" in ''|*.*|*[!0-9]*) dur=0 ;; esac
        if [ "$sz" -gt 0 ] && [ "$dur" -gt 0 ]; then
            kbps=$((sz * 8 / dur / 1000))
        else
            kbps=0
        fi
    fi
    printf '%s' "$kbps"
}

# 字节 -> MB，保留两位小数（1 MB = 1048576 字节）
fmt_mb() {
    local sz="$1"
    case "$sz" in ''|*[!0-9]*) sz=0 ;; esac
    awk -v s="$sz" 'BEGIN { printf "%.2f", s/1048576 }'
}

# 清洗 CSV 字段：Tab 与换行会撑歪列，替换成空格
csv_clean() {
    printf '%s' "$1" | tr '\t\r\n' '   '
}

# 校验并规范化 FILE_ENCODE，结果写入全局变量 ENC_MODE
#   非法值 / 空值 -> 警告并回落 0（不中断扫描）
check_encode() {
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
}

# 按 ENC_MODE 把 stdin 转为目标编码后写入 $1
#   注意顺序：BOM 是「编码之后」的字节，必须先 iconv 再 prepend，
#   反过来 BOM 会被当成 UTF-8 文本再转一遍而损坏。
#   返回码: 0=成功   2=ANSI 转换失败、调用方应回退 UTF-8 无 BOM
write_encoded() {
    local out="$1" rc=0
    # 允许调用方用 ENC_MODE_OVERRIDE 临时指定编码（回退路径用），不改全局配置
    local mode="${ENC_MODE_OVERRIDE:-$ENC_MODE}"
    case "$mode" in
        0)  # ANSI (GB18030)，简中 Windows 的 Excel 可直接双击打开
            # //IGNORE: 遇到 GB18030 也无法表示的字符让 iconv 失败，
            # 由调用方回退 UTF-8 无 BOM，绝不静默写成 '?'
            if command -v iconv >/dev/null 2>&1; then
                if ! iconv -f UTF-8 -t 'GB18030//IGNORE' > "$out" 2>/dev/null; then
                    rc=2
                fi
            else
                # 没有 iconv 就直接按 UTF-8 无 BOM 落盘，一样不需要中断
                log_warn "未找到 iconv，无法转 GB18030，本文件改为 UTF-8 无 BOM 输出"
                cat > "$out"
            fi
            ;;
        1)  # UTF-8 无 BOM
            cat > "$out"
            ;;
        2)  # UTF-8 with BOM
            printf '\xef\xbb\xbf' > "$out"
            cat >> "$out"
            ;;
        *)
            rc=2
            ;;
    esac
    # 0=成功  2=目标编码转换失败、需回退 UTF-8 无 BOM
    return $rc
}

#==============================================================================
# 探测单个文件（结果写入全局变量）
#   P_CODEC P_WIDTH P_HEIGHT P_FPS P_DUR P_BR P_SIZE P_OK
#==============================================================================
probe_file() {
    local path="$1" json
    P_CODEC='unknown'; P_WIDTH=0; P_HEIGHT=0; P_FPS='0/0'
    P_DUR=0; P_BR=0; P_SIZE=0; P_OK=0

    # 文件大小无论如何都取，探测失败时也能显示大小
    P_SIZE=$(stat -c '%s' "$path" 2>/dev/null || printf '0')

    json=$(ffprobe -v error -show_format -show_streams -of json "$path" 2>/dev/null)
    if [ -z "$json" ]; then
        return 1
    fi

    # 取第一个 codec_type=video 的流（不能盲取 [0]：首流可能是数据/附件流）
    if command -v python3 >/dev/null 2>&1; then
        local parsed
        parsed=$(printf '%s' "$json" | python3 -c '
import sys, json
try:
    d = json.load(sys.stdin)
except Exception:
    sys.exit(1)
v = None
for s in d.get("streams", []):
    if s.get("codec_type") == "video":
        v = s
        break
if v is None:
    sys.exit(1)
fmt = d.get("format", {})
print(v.get("codec_name") or "unknown")
print(v.get("width") or 0)
print(v.get("height") or 0)
print(v.get("r_frame_rate") or "0/0")
print(v.get("duration") or fmt.get("duration") or 0)
print(fmt.get("bit_rate") or 0)
' 2>/dev/null) || return 1
        [ -z "$parsed" ] && return 1
        P_CODEC=$(printf '%s' "$parsed" | sed -n '1p')
        P_WIDTH=$(printf '%s' "$parsed" | sed -n '2p')
        P_HEIGHT=$(printf '%s' "$parsed" | sed -n '3p')
        P_FPS=$(printf '%s' "$parsed" | sed -n '4p')
        P_DUR=$(printf '%s' "$parsed" | sed -n '5p')
        P_BR=$(printf '%s' "$parsed" | sed -n '6p')
    else
        # 退化路径：无 python3 时用 grep 抓首个出现值（够用但不严谨）
        P_CODEC=$(printf '%s' "$json" | grep -m1 '"codec_name"' | sed 's/.*: *"\([^"]*\)".*/\1/')
        P_WIDTH=$(printf '%s' "$json" | grep -m1 '"width"' | tr -dc '0-9')
        P_HEIGHT=$(printf '%s' "$json" | grep -m1 '"height"' | tr -dc '0-9')
        P_FPS=$(printf '%s' "$json" | grep -m1 '"r_frame_rate"' | sed 's/.*: *"\([^"]*\)".*/\1/')
        P_DUR=$(printf '%s' "$json" | grep -m1 '"duration"' | sed 's/.*: *"\([^"]*\)".*/\1/')
        P_BR=$(printf '%s' "$json" | grep -m1 '"bit_rate"' | sed 's/.*: *"\([^"]*\)".*/\1/')
    fi

    : "${P_CODEC:=unknown}"; : "${P_WIDTH:=0}"; : "${P_HEIGHT:=0}"
    : "${P_FPS:=0/0}"; : "${P_DUR:=0}"; : "${P_BR:=0}"
    P_OK=1
    return 0
}

#==============================================================================
# 主流程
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

    # 编码配置校验（非法 / 空值回落 0，不中断）
    check_encode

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
    if ! command -v ffprobe >/dev/null 2>&1; then
        log_err "未找到 ffprobe，请先安装 ffmpeg 并确保 ffprobe 在 PATH 中"
        return 1
    fi

    echo '=============================================='
    log_info "视频信息探测"
    log_info "探测目录: $scan_dir"
    log_info "输出目录: $out_dir"
    case "$ENC_MODE" in
        0) log_info "编码设置: ANSI/GB18030 (0)" ;;
        1) log_info "编码设置: UTF-8 无 BOM (1)" ;;
        2) log_info "编码设置: UTF-8 with BOM (2)" ;;
        *) log_info "编码设置: ANSI/GB18030 (0)" ;;
    esac
    echo '=============================================='

    # ---------------- 逐个文件探测并写 CSV ----------------
    # 先写临时文件（UTF-8 中间态），跑完按 ENC_MODE 转码落盘，中途失败不留半成品
    local tmp_csv total=0 video_cnt=0 fail_cnt=0 used_fallback=0 enc_rc=0
    tmp_csv=$(mktemp) || { log_err "无法创建临时文件"; return 1; }

    # 中间态固定 UTF-8 无 BOM，GB18030 / BOM 转换都在最后 write_encoded 里做
    {
        printf 'sep=\t\n'
        printf '编码类型\t帧宽\t帧高\t帧率(fps)\t时长(hh:mm:ss)\t码率(kbps)\t大小(MB)\t文件名\t所在路径\n'
    } > "$tmp_csv" 2>/dev/null || {
        rm -f "$tmp_csv"
        log_err "无法写入临时文件"
        return 1
    }

    # find 出全部文件并按路径排序（保证多次运行结果可比对），再逐个判断扩展名
    while IFS= read -r fpath; do
        total=$((total + 1))
        is_video "$(basename "$fpath")" || continue
        video_cnt=$((video_cnt + 1))

        if probe_file "$fpath"; then
            local dur_s fps_s br_s mb
            dur_s=$(fmt_duration "$P_DUR")
            fps_s=$(fmt_fps "$P_FPS")
            br_s=$(fmt_bitrate "$P_BR" "$P_SIZE" "$P_DUR")
            mb=$(fmt_mb "$P_SIZE")
            # 所在路径 = 文件所在目录（不含文件名）
            printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
                "$P_CODEC" "$P_WIDTH" "$P_HEIGHT" "$fps_s" "$dur_s" "$br_s" "$mb" \
                "$(csv_clean "$(basename "$fpath")")" \
                "$(csv_clean "$(dirname "$fpath")")" \
                >> "$tmp_csv"
            if [ "$VERBOSE_PROBE" -eq 1 ]; then
                log_info "  $(basename "$fpath") -> $P_CODEC ${P_WIDTH}x${P_HEIGHT} ${fps_s}fps ${dur_s} ${br_s}kbps ${mb}MB"
            fi
        else
            fail_cnt=$((fail_cnt + 1))
            # 失败也留一行，便于回头排查；大小仍有效
            printf 'unknown\t0\t0\t0.00\t00:00:00\t0\t%s\t%s\t%s\n' \
                "$(fmt_mb "$P_SIZE")" \
                "$(csv_clean "$(basename "$fpath")")" \
                "$(csv_clean "$(dirname "$fpath")")" \
                >> "$tmp_csv"
            log_warn "探测失败: ${fpath#"$scan_dir"/}"
        fi
    done < <(find "$scan_dir" -type f | sort)

    # 落盘：按 ENC_MODE 转码（不用 mv：VMware 共享目录 hgfs 上 mv 保留时间戳会 EPERM）
    cat "$tmp_csv" | write_encoded "$csv_file"
    enc_rc=$?

    if [ "$enc_rc" -eq 2 ]; then
        # ANSI(GB18030) 转换失败 -> 自动回退 UTF-8 无 BOM 重写一次，清单照常产出
        log_warn "GB18030 转换失败：文件名含 GB18030 也无法表示的字符（极少见）"
        log_warn "已自动回退为 UTF-8 无 BOM 重新写入，清单内容完整、文件名未做替换"
        rm -f "$csv_file"
        if ! cat "$tmp_csv" | ENC_MODE_OVERRIDE=1 write_encoded "$csv_file"; then
            # 回退写入理论上不会失败；真失败说明是磁盘/权限问题，才报错退出
            rm -f "$tmp_csv"
            log_err "回退 UTF-8 无 BOM 写入仍失败: $csv_file"
            return 1
        fi
        # 在清单末尾留一行可见标记，避免文件被转手后看不出实际编码
        printf '\n# 注：本清单原请求 GB18030，因文件名含 GB18030 无法编码的字符，已自动改以 UTF-8 无 BOM 写出；内容完整，文件名未做任何替换。\n' >> "$csv_file"
        used_fallback=1
    elif [ "$enc_rc" -ne 0 ]; then
        rm -f "$tmp_csv"
        log_err "写入清单失败: $csv_file"
        return 1
    fi
    rm -f "$tmp_csv"

    # ---------------- 结果汇总 ----------------
    echo ''
    echo '=============================================='
    log_ok '扫描完成'
    log_info "扫描文件: $total"
    log_info "视频文件: $video_cnt"
    [ "$fail_cnt" -gt 0 ] && log_warn "探测失败: $fail_cnt"
    log_info "清单文件: $csv_file"
    if [ "$used_fallback" -eq 1 ]; then
        log_warn "本清单实际编码: UTF-8 无 BOM（GB18030 转换失败已回退，用记事本 / VS Code 打开正常）"
    fi
    echo '=============================================='
    return 0
}

main "$@"
