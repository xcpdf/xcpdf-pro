# 信创PDF工具箱（XCPDF）专业版

用 **Rust** 从零重写的原生 PDF 桌面软件——既是专业的 PDF 阅读器，也是专业的 PDF 工具箱。**免费、离线、安全**，面向国产信创系统（麒麟、统信 UOS 等），同时支持 Windows 与 macOS。

> 当前版本：v0.2.3 ｜ 界面：Slint ｜ PDF 引擎：PDFium ｜ 完全离线，文件不上传、不联网

---

## ✨ 特性

### 真正的文本编辑

- **原地编辑**：鼠标点进段落直接改字，所见即所得
- **自动重排**：改动自动换行、段落自动重排，不破坏版式
- **中文字体保真**：不乱码、保持原字体，改完原样存回 PDF
- **格式面板**：字号、颜色、加粗、斜体、上下标、字距、行距、缩进一键调

### 高性能

- 原生 **PDFium** 渲染引擎，与专业 PDF 软件同内核
- 上千页、几百 MB 的大文档，翻页、缩放、搜索照样流畅
- 矢量保真：改文字、拼页面都不转成图片，缩放无限清晰

### 沉浸阅读

- **禅模式**：一键全屏，工具栏自动隐藏，鼠标移到顶部才浮现极简工具条
- **护眼阅读背景**：白纸、米黄、豆沙绿、羊皮纸、夜间，只改屏幕显示、不动文件本身
- **亮 / 暗双主题**、缩略图与书签导航、多标签页、拖拽打开文件

### 44 项 PDF 工具

| 分类 | 功能 |
|---|---|
| 页面 | 合并、拆分、旋转、插入、删除、提取、替换、重新排列、裁剪、统一大小、补齐 / 删除空白页、拼版、小册子 |
| 转换 | 图片转 PDF、PDF 转 TXT、PDF 转图片、导出图像 |
| 标记 | 页码、页眉页脚、文字 / 图片水印、删除水印、图章、骑缝章 |
| 批注 | 高亮、下划线、波浪线、删除线、便笺、文字框、引线、图形、手绘（标准 PDF 注释，Adobe Acrobat 打开也能继续改） |
| 保护 | 密文涂黑（真正删除，不是盖黑框）、加密 / 去除密码、清除元数据 |
| 优化 | PDF 压缩、扁平化、页面滤镜、工程蓝图、模拟扫描件、倾斜校正 |

---

## 🖥️ 系统支持

| 操作系统 | 架构 | 适用设备 | 安装包 |
|---|---|---|---|
| Windows 10+ | x64 | Intel / AMD 普通 PC | `xcpdf-pro_<版本>_win-x64.zip`（绿色便携版） |
| macOS 11+ | universal（arm64 + x86_64） | Apple Silicon + Intel Mac | `xcpdf-pro_<版本>_universal.dmg` |
| Linux（麒麟 / 统信 UOS 等） | amd64 | 海光、兆芯、Intel / AMD | `xcpdf-pro_<版本>-1_amd64.deb` |
| Linux（麒麟 / 统信 UOS 等） | arm64 | 飞腾、鲲鹏 920 | `xcpdf-pro_<版本>-1_arm64.deb` |

> loongarch64 与 mips64el 暂不支持。

---

## 🌐 姊妹项目：离线PDF工具箱（网页版）

要更轻量的方式？**离线PDF工具箱 V7.4** 是同一团队做的网页版，44 项 PDF 工具**纯离线运行在浏览器里**——免安装、零上传，Windows / Linux / macOS / 安卓 / iOS / 国产麒麟系统都能用，打开网页即用。

> 两者各有所长：网页版胜在「免安装、全平台、即开即用」；专业版是原生桌面程序，胜在「性能更强、能原地编辑文字、超大文档更流畅」。

👉 [离线PDF工具箱（网页版）](https://github.com/wallechfox/offline-pdf-tools)

---

## 📦 下载与安装

最新版安装包直接放在**本仓库根目录**，点文件名即可下载（当前 v0.2.3）：

| 平台 | 文件 |
|---|---|
| Windows x64 | [`xcpdf-pro_0.2.2_win-x64.zip`](xcpdf-pro_0.2.2_win-x64.zip) |
| macOS（Apple Silicon + Intel） | [`xcpdf-pro_0.2.2_universal.dmg`](xcpdf-pro_0.2.2_universal.dmg) |
| Linux amd64（海光 / 兆芯 / Intel / AMD） | [`xcpdf-pro_0.2.3-1_amd64.deb`](xcpdf-pro_0.2.3-1_amd64.deb) |
| Linux arm64（飞腾 / 鲲鹏 920） | [`xcpdf-pro_0.2.3-1_arm64.deb`](xcpdf-pro_0.2.3-1_arm64.deb) |

> 每个安装包旁都有一个同名 `.sha256` 文件（内含 SHA-256 校验值），下载后运行 `sha256sum -c xcpdf-pro_xxx.sha256` 校验完整性；历史版本见 [Releases](https://github.com/xcpdf/xcpdf-pro/releases)。

**Windows**
1. 下载 `xcpdf-pro_0.2.2_win-x64.zip`
2. 解压到任意目录（建议全英文路径）
3. 双击 `xcpdf-pro.exe` 运行（免安装）

**Linux（麒麟 / 统信 UOS）**
```bash
sudo apt install ./xcpdf-pro_0.2.3-1_amd64.deb   # 或 arm64 包
```
装好后在应用程序菜单找到「信创PDF工具箱」启动；也可命令行 `xcpdf-pro <PDF文件>`。

> 装不上时：`sudo dpkg -i xcpdf-pro_0.2.3-1_<架构>.deb`；无管理员权限可用 `dpkg-deb -x` 解压到用户目录直接运行。

**macOS**
1. 下载 `xcpdf-pro_0.2.2_universal.dmg`
2. 把「信创PDF工具箱」拖进「应用程序」
3. 首次打开因未签名会被拦截：右键（或按住 Control 点击）→「打开」，或在「系统设置 → 隐私与安全性」点「仍要打开」

### 常见问题

**Windows：窗口顶部多出一条透明条，点击位置对不上**

个别老集成显卡驱动（已知 Intel HD Graphics 5500）会把界面画偏。任选其一：
1. 更新显卡驱动；
2. 双显卡笔记本：在「文件 → 选项 → 显示」勾选「双显卡电脑优先使用独立显卡」后重启程序，或在显卡控制面板把本程序指定给独立显卡；
3. 在「文件 → 选项 → 显示」勾选「兼容显示模式」后重启程序。

**Linux：装上了但点图标没反应 / 一闪就没**

多半是显卡驱动问题。先在终端试软件渲染：
```bash
SLINT_BACKEND=winit-software /opt/xcpdf-pro/xcpdf-pro
```
能打开就是驱动问题。可设为一直用软件渲染（执行一次即可，之后点图标都生效）：
```bash
mkdir -p ~/.config/xcpdf-pro && touch ~/.config/xcpdf-pro/software-render
```

**Linux：提示依赖不满足（libc6 / glibc 版本）**

系统 glibc 太老，这个包跑不了。请把 `ldd --version` 第一行发给我们，或下载更早版本的包。

**其它问题（装不上 / 打不开 / 卡 / 字糊）**

Linux 已安装的用户，运行自查脚本生成报告发给我们：
```bash
sh /opt/xcpdf-pro/xcpdf-diag.sh
```
（会在主目录生成 `xcpdf-自查报告.txt`，发到「相声的技术备忘录」公众号对应文章下留言即可。）

---

## 📝 更新日志

### v0.2.3（2026-12-22）
- 修复 Linux 老系统（glibc / libc6 较旧）装不上、打不开的问题
- 附带自查脚本 `xcpdf-diag.sh` 与《Linux 用户自查指南》
- 校验文件改为每个安装包一个同名 `.sha256`（弃用 MD5 汇总）

### v0.2.2（2026-12-20）
- 首次公开四个平台安装包（Windows x64 / macOS universal / Linux amd64 / arm64）

---

## 📄 许可

本软件**免费使用，但并非开源软件**（[LICENSE.txt](LICENSE.txt)）：

- ✅ 允许：免费下载、安装、使用（个人与单位内部日常使用）；原样转发分发
- ❌ 禁止：修改、逆向、破解、改名换皮、转售或捆绑收费、用于训练模型等

界面基于 **Slint**（Slint Royalty-free 2.0），随附 PDFium、思源宋体等第三方组件遵循各自许可，完整文本见安装目录 `licenses/`。

---

## 🙏 致谢

- [PDFium](https://pdfium.googlesource.com/pdfium/)（BSD 3-Clause）
- [思源宋体 Source Han Serif](https://github.com/adobe-fonts/source-han-serif)（SIL OFL 1.1）
- [Slint](https://slint.dev/)（Slint Royalty-free 2.0）
- FreeType、ICU、libpng、zlib、libjpeg-turbo、HarfBuzz 等

---

## 📮 联系

- 公众号：**相声的技术备忘录**
- 邮箱：`wallech@foxmail.com`

如果觉得好用，欢迎关注公众号、反馈问题、提需求。
