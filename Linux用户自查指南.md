# 信创PDF工具箱 Linux 版 · 遇到问题怎么自查

> 给用户看的。装不上、点了没反应、卡、字糊——照着做，把结果发到「相声的技术备忘录」公众号对应文章下方留言，作者才能知道问题出在哪。
> 所有命令都在「终端」里执行：在桌面空白处点右键 →「在终端中打开」（或开始菜单里找「终端」）。
> 命令**整行复制、粘贴、回车**即可。这些命令只查看信息，不会改动系统。

---

## 一、最省事的办法：一条命令生成自查报告

### 已经装上了新版（0.2.3 及以后）

```bash
sh /opt/xcpdf-pro/xcpdf-diag.sh
```

执行过程中程序窗口可能会自己弹出来两次、各十几秒后自动关闭，这是在测试能不能启动，不用管。
结束后主目录里会多一个文件 **`xcpdf-自查报告.txt`**，把它发给作者。

### 装不上

把自查脚本 `xcpdf-diag.sh`（随安装包一起提供）和安装包放在同一个文件夹，在这个文件夹里打开终端：

```bash
sh xcpdf-diag.sh xcpdf-pro_0.2.3-1_arm64.deb
```

（安装包的文件名按你下载的实际名字写。）同样把 `xcpdf-自查报告.txt` 发给作者。

### 手头没有自查脚本（例如还是 0.2.2）

把下面**整段**复制，粘贴到终端里回车。会在主目录生成 `xcpdf-自查.txt`：

```bash
{
echo "== 系统 =="; cat /etc/os-release; uname -srm
echo "== glibc =="; ldd --version | head -1
echo "== dpkg =="; dpkg --version | head -1
echo "== 是否已安装 =="; dpkg -l xcpdf-pro | tail -1
echo "== 缺库检查 =="; ldd /opt/xcpdf-pro/xcpdf-pro | grep -E "not found|GLIBC|未找到"
echo "== 图形 =="; echo "$XDG_SESSION_TYPE $XDG_CURRENT_DESKTOP"; lspci | grep -i -E "vga|display"
echo "== 试启动（12 秒）=="; timeout 12 /opt/xcpdf-pro/xcpdf-pro; echo "退出码 $?"
echo "== 软件渲染试启动（12 秒）=="; SLINT_BACKEND=winit-software timeout 12 /opt/xcpdf-pro/xcpdf-pro; echo "退出码 $?"
echo "== 日志 =="; tail -30 /tmp/xcpdf-pro-startup.log /tmp/xcpdf-pro-crash.log
} > ~/xcpdf-自查.txt 2>&1; echo "完成：~/xcpdf-自查.txt"
```

---

## 二、只想先告诉作者基本情况：三条命令

反馈问题时，**至少**带上这三条的输出（截图或复制文字都行）：

**1. 系统版本**

```bash
cat /etc/os-release
```

**2. glibc 版本（只要第一行）**

```bash
ldd --version | head -1
```

**3. 处理器架构**

```bash
uname -m
```

`x86_64` 用 amd64 的包；`aarch64` 用 arm64 的包。下错了架构是装不上的。

---

## 三、按现象排查

### 现象 1：安装包装不上

| 先看 | 怎么办 |
|---|---|
| 双击安装报错，或一直停在「安装中」 | 改用命令行安装（见下）。机器不联网时图形安装器容易卡住 |
| 统信 UOS 提示不允许安装 / 需要签名 | 控制中心 → 通用 → 开发者模式，开启后重启再装 |
| 提示「未知的压缩」「control.tar.zst」 | 系统太老，认不了 0.2.2 的包格式。请换 0.2.3 及以后的包 |
| 提示「依赖关系不满足：libc6 (>= …)」 | 系统的 glibc 太老，这个包跑不了。把 `ldd --version` 第一行发给作者 |
| 提示缺少别的依赖 | 把报错原文发给作者 |

命令行安装（在安装包所在文件夹打开终端；文件名按实际的写）：

```bash
sudo dpkg -i xcpdf-pro_0.2.3-1_arm64.deb
```

还是装不上，把这条命令的全部输出发给作者。也可以**不安装，直接把 .deb 解压到自己的目录里运行**（不需要管理员权限，也不经过系统安装器；需要系统里有 `dpkg-deb`，麒麟 / 统信 / Ubuntu 都自带）：

```bash
mkdir -p ~/xcpdf-pro && dpkg-deb -x xcpdf-pro_0.2.3-1_arm64.deb ~/xcpdf-pro
~/xcpdf-pro/opt/xcpdf-pro/xcpdf-pro-launch
```

这样不会在开始菜单里加图标；想卸载直接删掉 `~/xcpdf-pro` 这个目录即可。

### 现象 2：装上了，点图标没反应

**新版（0.2.3 及以后）**：启动失败时会弹窗，报错保存在下面这个文件里，把它发给作者：

```bash
cat ~/.cache/xcpdf-pro/launch.log
```

**旧版（0.2.2）**：在终端里直接运行，看它报什么：

```bash
/opt/xcpdf-pro/xcpdf-pro
```

| 终端里出现 | 意思 | 怎么办 |
|---|---|---|
| `version 'GLIBC_2.29' not found`（或 2.30） | 系统 glibc 太老 | 换 0.2.3 及以后的包 |
| `error while loading shared libraries: libXXX.so…` | 缺一个运行库 | 把这一行发给作者 |
| 什么都不显示，窗口也不出来 / 一闪就没 | 多半是显卡驱动问题 | 试下面的「软件渲染」 |
| 提示权限 / 被阻止 | 系统安全策略拦截 | 麒麟：到「安全中心」里找应用执行控制 / 应用保护一类的开关（各版本位置不同），调低后再试，并把提示原文发给作者 |

用软件渲染启动试试：

```bash
SLINT_BACKEND=winit-software /opt/xcpdf-pro/xcpdf-pro
```

这样能打开的话，说明是显卡驱动的问题。新版可以设成一直用软件渲染（执行一次即可，以后点图标都生效）：

```bash
mkdir -p ~/.config/xcpdf-pro && touch ~/.config/xcpdf-pro/software-render
```

想恢复：

```bash
rm ~/.config/xcpdf-pro/software-render
```

### 现象 3：窗口花屏、黑屏、界面经常卡住点不动

1. 先按上面的办法改用软件渲染，看是否好转，把结果告诉作者。
2. 卡住的时候**先别关程序**，另开一个终端执行下面这条，把输出发给作者：

```bash
ps -o pid,pcpu,pmem,etime,stat -C xcpdf-pro; free -m
```

3. 告诉作者：做什么操作时卡的（刚打开文件 / 滚动 / 放大缩小 / 点了哪个按钮），是每次都卡还是偶尔。

### 现象 4：文字看起来比别的软件糊

请告诉作者：

- 糊的是 **PDF 页面里的字**，还是**菜单、按钮上的字**；
- 系统的显示缩放设的是多少（设置 → 显示 → 缩放，例如 100% / 125% / 150% / 200%）；
- 屏幕分辨率：

```bash
xrandr | grep '\*'
```

- 一张和其他软件并排对比的截图。

还可以做一个试验：把下面命令里的 `1.5` 换成你的缩放比（125% 写 1.25，150% 写 1.5，200% 写 2），看这样打开后是否变清晰，把结果告诉作者：

```bash
WINIT_X11_SCALE_FACTOR=1.5 /opt/xcpdf-pro/xcpdf-pro
```

---

## 四、反馈模板（复制下来填好，发到「相声的技术备忘录」公众号对应文章下留言）

```
【程序版本】0.2.x（arm64 / amd64）
【机器】品牌型号 / 处理器（如 飞腾 D2000、兆芯 KX-7000、鲲鹏 920）
【系统】（cat /etc/os-release 的输出，或写「统信 UOS 20 专业版 1070」这样的全称）
【glibc】（ldd --version 第一行）
【现象】装不上 / 点了没反应 / 卡死 / 文字糊 / 其它：
【具体经过】怎么装的（双击 / 命令行）、报错原文或截图、做了什么操作后出现
【试过软件渲染吗】能打开 / 不能 / 没试
【附件】xcpdf-自查报告.txt（或 launch.log、截图）
```

信息越全，越能一次定位。只说「打不开」「没法用」，作者只能再问一轮。
