#!/bin/sh
# 信创PDF工具箱（xcpdf-pro）自查脚本：收集「装不上 / 打不开 / 卡 / 糊」排查需要的信息，
# 生成一个文本文件，用户把这个文件发给作者即可。只读取信息，不修改系统，不需要 sudo，不联网。
#
# 用法：
#   sh xcpdf-diag.sh                       只收集系统信息 + 试启动程序
#   sh xcpdf-diag.sh 某个.deb              另外检查这个安装包（装不上时用）
#   sh xcpdf-diag.sh --no-run              不试启动程序（不想弹窗时用）
# 结果：~/xcpdf-自查报告.txt
#
# 用 /bin/sh 写（dash 也能跑）；每条命令都可能在某些系统上不存在，一律「有就跑、没有就写一句没有」。

OUT="$HOME/xcpdf-自查报告.txt"
EXE=/opt/xcpdf-pro/xcpdf-pro
RUN=1
DEB=""
for a in "$@"; do
  case "$a" in
    --no-run) RUN=0 ;;
    *.deb) DEB="$a" ;;
  esac
done

sec() { printf '\n===== %s =====\n' "$1"; }
have() { command -v "$1" >/dev/null 2>&1; }
# 有这个命令才跑；输出截到 40 行，免得报告太长
try() {
  if have "$1"; then "$@" 2>&1 | head -40; else echo "（没有 $1 命令）"; fi
}

{
  echo "信创PDF工具箱 自查报告  $(date '+%Y-%m-%d %H:%M:%S')"

  sec "1 系统"
  if [ -r /etc/os-release ]; then cat /etc/os-release; else echo "（没有 /etc/os-release）"; fi
  [ -r /etc/os-version ] && { echo "--- /etc/os-version（统信）---"; cat /etc/os-version; }
  [ -r /etc/kylin-build ] && { echo "--- /etc/kylin-build（麒麟）---"; cat /etc/kylin-build; }
  [ -r /etc/.kyinfo ] && { echo "--- /etc/.kyinfo（麒麟）---"; grep -v -i 'key\|serial\|code' /etc/.kyinfo; }
  echo "内核：$(uname -srm)"

  sec "2 处理器"
  if have lscpu; then
    lscpu 2>/dev/null | grep -i -E '^(Architecture|架构|Model name|型号名称|Vendor ID|厂商 ID|CPU\(s\))' | head -8
  else
    grep -m2 -i -E 'model name|Hardware' /proc/cpuinfo 2>/dev/null
  fi

  sec "3 glibc 与 dpkg 版本（最关键）"
  echo "glibc：$(ldd --version 2>&1 | head -1)"
  echo "dpkg ：$(dpkg --version 2>&1 | head -1)"
  echo "apt  ：$(apt --version 2>&1 | head -1)"

  sec "4 是否已安装"
  if have dpkg; then
    dpkg -l xcpdf-pro 2>&1 | tail -2
  fi
  if [ -x "$EXE" ]; then
    echo "主程序存在：$EXE"
  else
    echo "主程序不存在：$EXE（没装上，或装到了别处）"
  fi

  if [ -n "$DEB" ]; then
    sec "5 安装包检查：$DEB"
    if [ -r "$DEB" ]; then
      ls -l "$DEB"
      echo "--- 包内成员（看压缩格式：.zst 老系统解不开，.xz 都能解）---"
      try ar t "$DEB"
      echo "--- 包信息 ---"
      try dpkg-deb -f "$DEB"
      echo "--- 模拟安装（不会真的安装）---"
      if have apt-get; then apt-get install -s "$DEB" 2>&1 | tail -25; fi
    else
      echo "读不到这个文件"
    fi
  else
    sec "5 安装包检查"
    echo "（没有给 .deb 路径。装不上时请这样运行：sh xcpdf-diag.sh 安装包.deb）"
  fi

  sec "6 主程序缺什么（ldd）"
  if [ -x "$EXE" ]; then
    # 只留有问题的行：GLIBC 版本不够、找不到的库
    R="$(ldd "$EXE" 2>&1 | grep -E 'not found|GLIBC|未找到')"
    if [ -n "$R" ]; then echo "$R"; else echo "没有缺库，glibc 版本够用"; fi
    echo "--- libpdfium ---"
    R="$(ldd /opt/xcpdf-pro/libs/libpdfium.so 2>&1 | grep -E 'not found|GLIBC|未找到')"
    if [ -n "$R" ]; then echo "$R"; else echo "没有缺库"; fi
  else
    echo "（主程序不存在，跳过）"
  fi

  sec "7 图形环境"
  echo "XDG_SESSION_TYPE=${XDG_SESSION_TYPE:-}  DISPLAY=${DISPLAY:-}  WAYLAND_DISPLAY=${WAYLAND_DISPLAY:-}"
  echo "XDG_CURRENT_DESKTOP=${XDG_CURRENT_DESKTOP:-}"
  echo "--- 显卡 ---"
  if have lspci; then lspci 2>/dev/null | grep -i -E 'vga|display|3d' | head -5; else echo "（没有 lspci 命令）"; fi
  echo "--- OpenGL（glxinfo -B）---"
  if have glxinfo; then glxinfo -B 2>&1 | grep -i -E 'direct rendering|vendor|renderer|version' | head -12; else echo "（没有 glxinfo 命令，可忽略）"; fi
  echo "--- 屏幕与缩放 ---"
  if have xrandr; then xrandr 2>/dev/null | grep -E ' connected|\*' | head -6; fi
  if have xrdb; then xrdb -query 2>/dev/null | grep -i 'Xft.dpi'; fi
  echo "GDK_SCALE=${GDK_SCALE:-} QT_SCALE_FACTOR=${QT_SCALE_FACTOR:-} WINIT_X11_SCALE_FACTOR=${WINIT_X11_SCALE_FACTOR:-}"

  sec "8 系统安全策略（可能拦截未签名程序）"
  if have getstatus; then echo "--- 麒麟 kysec（getstatus）---"; getstatus 2>&1 | head -12; else echo "（没有 getstatus 命令：不是麒麟或没装 kysec）"; fi
  if [ -r /var/lib/deepin/developer-mode/enabled ]; then
    echo "统信开发者模式：$(cat /var/lib/deepin/developer-mode/enabled 2>/dev/null)（1 = 已开）"
  fi

  if [ "$RUN" -eq 1 ] && [ -x "$EXE" ]; then
    sec "9 试启动（各 12 秒，期间可能弹出程序窗口，会自动关闭）"
    if have timeout; then
      echo "--- 默认方式 ---"
      TMPF="/tmp/xcpdf-diag-$$.txt"
      XCPDF_NO_SINGLE=1 timeout 12 "$EXE" > "$TMPF" 2>&1; RC=$?
      tail -30 "$TMPF"
      echo "退出码：$RC   （124 = 12 秒内一直正常运行；其它数字 = 自己退出或崩溃，上面是它的报错）"
      echo "--- 软件渲染方式 ---"
      XCPDF_NO_SINGLE=1 SLINT_BACKEND=winit-software timeout 12 "$EXE" > "$TMPF" 2>&1; RC=$?
      tail -30 "$TMPF"
      echo "退出码：$RC   （124 = 正常运行）"
      rm -f "$TMPF"
    else
      echo "（没有 timeout 命令，跳过）"
    fi
  else
    sec "9 试启动"
    echo "（跳过）"
  fi

  sec "10 程序自己的日志"
  for f in "${XDG_CACHE_HOME:-$HOME/.cache}/xcpdf-pro/launch.log" /tmp/xcpdf-pro-startup.log /tmp/xcpdf-pro-crash.log /opt/xcpdf-pro/xcpdf-pro-crash.log; do
    if [ -r "$f" ]; then
      echo "--- $f（最后 40 行）---"
      tail -40 "$f"
    else
      echo "--- $f：没有 ---"
    fi
  done

  sec "11 程序正在运行时的占用（卡死时有用）"
  if have pgrep && pgrep -x xcpdf-pro >/dev/null 2>&1; then
    ps -o pid,pcpu,pmem,etime,nlwp,stat,cmd -C xcpdf-pro 2>&1 | head -5
    echo "（%CPU 接近 100 或更高 = 在忙着算；接近 0 = 卡在等待）"
  else
    echo "（程序当前没有在运行。若要排查卡死：卡住时不要关程序，再运行一次本脚本并加 --no-run）"
  fi
  if have free; then echo "--- 内存 ---"; free -m 2>&1 | head -3; fi
} > "$OUT" 2>&1

echo "自查完成，报告已保存到：$OUT"
echo "请把这个文件发给作者（里面只有系统版本、显卡、报错信息，不含个人文件）。"
