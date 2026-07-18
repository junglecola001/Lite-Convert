# 轻量媒体与文本工具箱 — Flutter 完整项目文档（历史归档）

> **状态：已归档。** 当前产品目标为 **仅 Web**，请以 [`PROJECT.md`](PROJECT.md) 与根目录 [`README.md`](../README.md) 为准。  
> 下文保留 Android / Windows + 精简 FFmpeg 时期的完整规格，供参考，**不再作为实现路线**。
>
> 文档版本：v1.0  
> 日期：2026-07-17  
> 原目标平台：Android、Windows  
> 设计原则：一套代码、界面简洁、安装包尽量轻小、核心能力本地离线完成

---

## 1. 项目概述

### 1.1 产品定位

一款面向日常使用的**本地离线工具箱**，覆盖两类高频场景：

1. **媒体处理**：视频格式互转、音频格式互转、音视频压缩、音视频互转（提取/合成）
2. **文本与编码工具**：Base64 加解密、进制转换、Unicode 转换、字数统计

不做在线云转换，不上传用户文件到第三方服务器（除非未来单独扩展可选云端能力）。

### 1.2 产品名称（建议）

| 候选名 | 说明 |
|--------|------|
| LiteConvert | 轻量转换，国际通用 |
| 轻转 | 中文简洁 |
| MediaKit Lite | 强调工具箱属性 |

下文以 **LiteConvert** 作为工程与包名示例。

### 1.3 目标用户

- 需要偶尔转码/压缩音视频的普通用户
- 开发者、测试同学（Base64、进制、Unicode）
- 需要离线、隐私友好工具的用户

### 1.4 成功标准（MVP）

| 指标 | 目标 |
|------|------|
| 平台 | Android 8.0+、Windows 10+ |
| 安装包体积 | Android APK ≤ 45MB（精简 FFmpeg）；Windows 便携包 ≤ 50MB |
| 核心媒体任务 | 常见格式互转、压缩、抽音/合成可完成 |
| 文本工具 | Base64 / 进制 / Unicode / 字数统计即时可用 |
| 交互 | 3 步内完成主流程：选文件 → 选参数 → 导出 |
| 隐私 | 默认本地处理，任务结束后可清理临时文件 |

---

## 2. 功能范围

### 2.1 功能总览

```
LiteConvert
├── 媒体中心
│   ├── 视频格式互转
│   ├── 音频格式互转
│   ├── 音视频压缩
│   └── 音视频互转（抽音 / 图+音合成视频 等）
└── 文本工具
    ├── Base64 加解密
    ├── 进制转换
    ├── Unicode 转换
    └── 字数统计
```

### 2.2 媒体功能详细说明

#### 2.2.1 视频格式互转

| 项 | 说明 |
|----|------|
| 输入格式（MVP） | mp4, mov, mkv, webm, avi |
| 输出格式（MVP） | mp4, webm, mkv |
| 可选参数 | 分辨率（保持/720p/1080p）、帧率（保持/24/30）、视频编码（h264/vp9）、音频编码（aac/opus） |
| 默认策略 | 输出 mp4 + h264 + aac，尽量兼容播放器 |
| 限制 | 单文件建议 ≤ 2GB（可配置）；超大文件提示可能耗时/占空间 |

**FFmpeg 示例逻辑：**

```text
ffmpeg -i input.ext -c:v libx264 -preset medium -crf 23 -c:a aac -b:a 128k output.mp4
```

#### 2.2.2 音频格式互转

| 项 | 说明 |
|----|------|
| 输入格式（MVP） | mp3, m4a, aac, wav, flac, ogg, wma（wma 视编解码支持） |
| 输出格式（MVP） | mp3, aac, m4a, wav, flac, ogg |
| 可选参数 | 比特率（64/128/192/256/320 kbps）、采样率（保持/44100/48000）、声道（保持/单/双） |
| 默认策略 | mp3 128kbps 或 aac 128kbps |

**FFmpeg 示例逻辑：**

```text
ffmpeg -i input.ext -vn -c:a libmp3lame -b:a 128k output.mp3
```

#### 2.2.3 音视频压缩

| 项 | 说明 |
|----|------|
| 视频压缩 | CRF/目标体积档位：高质量 / 均衡 / 小体积 |
| 音频压缩 | 降低比特率；可选降采样 |
| 预估 | 尽量显示预估输出体积（基于码率×时长粗算） |
| 进度 | 百分比 + 已用时间 + 可取消 |

**档位建议：**

| 档位 | 视频 | 音频 | 说明 |
|------|------|------|------|
| 高质量 | CRF 18–20 | 192k | 体积较大 |
| 均衡（默认） | CRF 23 | 128k | 日常推荐 |
| 小体积 | CRF 28 + 可选 720p | 96k | 社交/备份 |

#### 2.2.4 音视频互转

本模块覆盖「视频 ↔ 音频」及常见组合，而非任意媒体容器玄学转换。

| 子功能 | 输入 | 输出 | 说明 |
|--------|------|------|------|
| 提取音频 | 视频 | 音频 | 无重新编码（copy）优先，失败再转码 |
| 视频转音频 | 视频 | mp3/aac/wav 等 | 明确目标格式与码率 |
| 音频转视频 | 音频 + 可选封面图 | mp4 | 静态图 + 音频合成；无图则用纯色背景 |
| 替换音轨（可选 v1.1） | 视频 + 音频 | 视频 | 非 MVP，列入二期 |

**提取音频（优先 copy）：**

```text
ffmpeg -i input.mp4 -vn -acodec copy output.m4a
# 失败回退：
ffmpeg -i input.mp4 -vn -c:a libmp3lame -b:a 192k output.mp3
```

**音频 + 图片 → 视频：**

```text
ffmpeg -loop 1 -i cover.jpg -i audio.mp3 -c:v libx264 -tune stillimage -c:a aac -b:a 192k -shortest -pix_fmt yuv420p output.mp4
```

### 2.3 文本工具详细说明

#### 2.3.1 Base64 加解密

| 能力 | 说明 |
|------|------|
| 文本 ↔ Base64 | UTF-8 编码/解码 |
| 文件 ↔ Base64 | 选文件编码为 Base64 文本；Base64 文本解码保存为文件 |
| 变体 | 标准 Base64；可选 URL-safe（`+`/`/` → `-`/`_`） |
| 换行 | 可选按 76 字符换行（MIME 风格） |
| 安全提示 | 大文件 Base64 会显著膨胀（约 +33%），超 20MB 警告内存风险 |
| 错误处理 | 非法 Base64 字符、填充错误时明确提示 |

#### 2.3.2 进制转换

| 能力 | 说明 |
|------|------|
| 进制 | 2 / 8 / 10 / 16（可扩展自定义 2–36） |
| 输入 | 正整数为主；可选支持负号；大整数用 BigInt |
| 输出 | 同时展示二/八/十/十六结果 |
| 校验 | 非法字符高亮；空输入不报错仅清空 |
| 附加（可选） | 字节视图：十六进制 ↔ 文本（UTF-8） |

#### 2.3.3 Unicode 转换

| 能力 | 说明 |
|------|------|
| 字符 → 码点 | 如 `你` → `U+4F60` |
| 码点 → 字符 | 支持 `U+4F60`、`\u4F60`、`4F60` |
| 编码形式 | UTF-8 字节序列、UTF-16 码元（可选） |
| 批量 | 多行文本逐字/逐码点转换 |
| 代理对 | 正确处理 emoji 等非 BMP 字符（rune 级） |

#### 2.3.4 字数统计

| 统计项 | 规则 |
|--------|------|
| 字符数（含空格） | 全部 Unicode 标量 |
| 字符数（不含空格） | 去掉空白字符 |
| 字数（中文友好） | 中日韩字符按字计，英文按词计（空格分词） |
| 词数（英文） | 空白分隔 |
| 行数 | 按换行 |
| 段落数 | 空行分隔 |
| 字节数 | UTF-8 字节长度 |
| 实时 | 输入即时更新；支持粘贴大文本（注意性能，>1MB 防抖） |

### 2.4 明确不做（MVP 范围外）

- 在线云转码、账号体系、广告 SDK
- 字幕烧录、多轨混流、滤镜特效
- DRM/加密视频破解
- CAD、Office 文档转换
- 实时摄像头录制编辑
- 完整 FFmpeg 命令行自由模式（可作为专家选项放二期）

---

## 3. 非功能需求

### 3.1 性能

| 场景 | 要求 |
|------|------|
| 文本工具 | 输入反馈 < 100ms（常规文本） |
| 媒体探测 | 打开文件后元信息展示 < 2s（本地磁盘） |
| 转码 | 后台/Isolate 执行，UI 不卡顿 |
| 取消 | 用户取消后 1s 内停止任务并清理半成品（尽力而为） |

### 3.2 可靠性

- 转换失败给出可读错误（格式不支持、磁盘空间不足、权限不足）
- 异常退出后临时目录可在下次启动时清理
- 输出默认不覆盖源文件；同名冲突自动追加 `_1`、`_2`

### 3.3 安全与隐私

- 全部默认本地处理
- 不采集文件内容
- Android 最小权限：存储/媒体访问（按系统版本使用 Photo Picker / SAF）
- Windows 仅访问用户选择的路径
- Base64 大文件在内存中处理时设上限

### 3.4 可访问性与体验

- 中文界面优先，预留英文
- 深色/浅色跟随系统
- 主要按钮可达、文案简短
- 长任务支持通知栏进度（Android，可选）

### 3.5 体积控制策略

| 手段 | 说明 |
|------|------|
| 精简 FFmpeg | 仅启用 h264/aac/mp3/vpx/opus/flac 等必要编解码 |
| 分 ABI 构建 | Android 按 abi splits 减小单包 |
| 树摇与释放构建 | Flutter release + 符号剥离 |
| 功能模块化 | 文本工具不依赖 FFmpeg 动态加载路径（仍可同包，但代码分离） |
| 可选「完整编解码包」 | 二期以插件/附加包形式提供 |

---

## 4. 技术架构

### 4.1 技术栈选型

| 层级 | 技术 | 说明 |
|------|------|------|
| 框架 | Flutter 3.x（稳定渠道） | Android + Windows 一套 UI |
| 语言 | Dart 3.x | null safety |
| 状态管理 | Riverpod 2.x | 清晰、可测试 |
| 路由 | go_router | 声明式路由 |
| 本地存储 | shared_preferences | 用户设置 |
| 文件选择 | file_picker | 跨平台选文件/保存 |
| 路径 | path / path_provider | 临时目录、文档目录 |
| 媒体核心 | FFmpeg（精简构建）+ 官方/社区 Flutter 绑定 | 转码、压缩、抽音 |
| 媒体信息 | FFprobe 或等价 API | 时长、分辨率、码率 |
| Base64 | dart:convert | 零依赖 |
| 大整数进制 | BigInt | 内置 |
| 国际化 | flutter_localizations + intl | 中/英 |
| 日志 | logger | 调试与问题定位 |
| 测试 | flutter_test / integration_test | 单元 + 关键流程 |

**FFmpeg 绑定候选（实现时择一验证）：**

1. `ffmpeg_kit_flutter_min` / 自定义 Kit（优先最小包）
2. 自建 FFI 调用平台侧精简 `ffmpeg` 动态库/可执行文件

文档推荐路线：**自定义最小 FFmpeg 构建 + 薄封装 Service**，便于长期控体积。

### 4.2 逻辑架构

```text
┌─────────────────────────────────────────────┐
│                  Presentation                │
│  Pages / Widgets / Theme / Router            │
└─────────────────────┬───────────────────────┘
                      │ Riverpod
┌─────────────────────▼───────────────────────┐
│                  Application                 │
│  Controllers / UseCases / Form State         │
└─────────────────────┬───────────────────────┘
                      │
        ┌─────────────┼─────────────┐
        ▼             ▼             ▼
┌────────────┐ ┌────────────┐ ┌────────────┐
│ Media      │ │ Text Tools │ │ Settings   │
│ Service    │ │ Service    │ │ Repository │
└─────┬──────┘ └────────────┘ └────────────┘
      │
      ▼
┌────────────┐     ┌────────────┐
│ FFmpeg     │     │ File I/O   │
│ Engine     │     │ Temp/Out   │
└────────────┘     └────────────┘
```

### 4.3 目录结构（建议）

```text
lite_convert/
├── README.md
├── pubspec.yaml
├── analysis_options.yaml
├── assets/
│   ├── icons/
│   └── fonts/                 # 可选，系统字体优先
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── bootstrap.dart
│   ├── core/
│   │   ├── constants/
│   │   ├── errors/
│   │   ├── theme/
│   │   ├── utils/
│   │   └── widgets/
│   ├── router/
│   │   └── app_router.dart
│   ├── features/
│   │   ├── home/
│   │   ├── video_convert/
│   │   ├── audio_convert/
│   │   ├── media_compress/
│   │   ├── av_exchange/       # 音视频互转
│   │   ├── base64_tool/
│   │   ├── radix_tool/        # 进制
│   │   ├── unicode_tool/
│   │   ├── word_count/
│   │   └── settings/
│   └── services/
│       ├── ffmpeg/
│       │   ├── ffmpeg_engine.dart
│       │   ├── ffmpeg_command_builder.dart
│       │   ├── media_probe.dart
│       │   └── models/
│       ├── file_service.dart
│       └── settings_service.dart
├── test/
│   ├── services/
│   └── features/
├── integration_test/
├── android/
├── windows/
├── tool/                      # 构建脚本、FFmpeg 裁剪说明
│   └── ffmpeg_build_notes.md
└── docs/
    └── PROJECT.md             # 本文档可同步至此
```

### 4.4 核心服务设计

#### 4.4.1 FFmpegEngine

职责：

- 执行命令 / 参数列表
- 进度回调（duration 解析 `time=`）
- 取消任务
- 返回码与 stderr 摘要

接口示意：

```dart
abstract class FFmpegEngine {
  Future<MediaInfo> probe(String inputPath);

  Stream<FFmpegProgress> run({
    required List<String> args,
    required String outputPath,
  });

  Future<void> cancel();
}
```

#### 4.4.2 CommandBuilder

按功能生成安全参数，**禁止直接拼接用户原始字符串进 shell**（参数数组传入）。

```dart
class FFmpegCommandBuilder {
  List<String> videoConvert(VideoConvertOptions o);
  List<String> audioConvert(AudioConvertOptions o);
  List<String> compress(CompressOptions o);
  List<String> extractAudio(ExtractAudioOptions o);
  List<String> audioToVideo(AudioToVideoOptions o);
}
```

#### 4.4.3 TextToolService

纯 Dart，易单测：

```dart
class Base64Service { String encodeText(...); Uint8List decodeToBytes(...); }
class RadixService { String convert(String input, int from, int to); }
class UnicodeService { List<CodePointInfo> analyze(String text); }
class WordCountService { WordCountResult count(String text); }
```

### 4.5 状态与任务模型

```dart
enum TaskStatus { idle, preparing, running, success, failed, cancelled }

class ConvertTask {
  final String id;
  final TaskType type;
  final String inputPath;
  final String outputPath;
  final TaskStatus status;
  final double progress; // 0~1
  final String? message;
  final DateTime createdAt;
}
```

同一时间默认 **仅允许 1 个媒体任务**（轻小设备友好）；文本工具可并行。

---

## 5. 界面与交互设计

### 5.1 信息架构

```text
首页
├── 媒体
│   ├── 视频转换
│   ├── 音频转换
│   ├── 压缩
│   └── 音视频互转
├── 文本
│   ├── Base64
│   ├── 进制转换
│   ├── Unicode
│   └── 字数统计
└── 设置
    ├── 输出目录
    ├── 完成后通知
    ├── 清理临时文件
    ├── 主题
    └── 关于 / 开源许可
```

### 5.2 页面说明

#### 首页

- 8 个功能卡片（图标 + 短标题）
- 最近任务（最多 5 条，可清空）
- 底部或角标显示磁盘临时占用

#### 媒体通用流程

1. **选择文件**（拖放 Windows / 系统选择器 Android）
2. **展示元信息**（时长、分辨率/采样率、大小、编码）
3. **选择目标格式与参数**（提供「简单模式 / 更多选项」）
4. **开始转换** → 进度条 + 取消
5. **完成** → 打开目录 / 分享 / 再转一个

#### 文本工具通用流程

- 上方输入区，下方结果区
- 一键复制、清空、粘贴
- Base64 文件模式单独 Tab

### 5.3 UI 风格原则

- Material 3
- 少层级、大按钮、参数默认值合理
- 危险操作（覆盖、大文件）二次确认
- 错误用 SnackBar / 对话框，不静默失败

### 5.4 文案示例

| 场景 | 文案 |
|------|------|
| 未选文件 | 请先选择文件 |
| 磁盘不足 | 可用空间不足，请清理后重试 |
| 不支持格式 | 当前版本暂不支持该格式 |
| 转换成功 | 已保存到：{path} |
| Base64 非法 | 内容不是有效的 Base64 |

---

## 6. 数据与文件策略

### 6.1 目录约定

| 用途 | Android | Windows |
|------|---------|---------|
| 临时 | `getTemporaryDirectory()/lite_convert/` | `%TEMP%/lite_convert/` |
| 默认输出 | 应用文档目录或用户指定 | `Documents/LiteConvert/` 或用户指定 |
| 日志 | 应用支持目录 | 同左 |

### 6.2 命名规则

```text
{原文件名}_{功能}_{时间戳}.{ext}
示例：holiday_compress_20260717_153012.mp4
```

### 6.3 清理策略

- 任务成功：删除该任务临时中间文件，保留输出
- 任务失败/取消：删除半成品输出
- 启动时：删除超过 24 小时的临时文件
- 设置页：一键清理全部临时文件

### 6.4 设置项

| Key | 类型 | 默认 |
|-----|------|------|
| output_dir | String? | 系统默认 |
| theme_mode | enum | system |
| default_video_crf | int | 23 |
| default_audio_bitrate | int | 128 |
| keep_temp_on_success | bool | false |
| locale | String | zh |

---

## 7. 平台实现要点

### 7.1 Android

| 项 | 说明 |
|----|------|
| minSdk | 26（Android 8.0）建议 |
| 文件访问 | 优先 SAF / 系统文件选择器，避免过度权限 |
| 后台转码 | 前台服务或明显进行中 UI，避免被杀（长任务） |
| 分享 | `share_plus` 分享输出文件 |
| 包体 | abiFilters / splits；仅 arm64-v8a 可显著减小（若可接受） |

### 7.2 Windows

| 项 | 说明 |
|----|------|
| 拖放 | 桌面拖入文件 |
| FFmpeg | 随应用分发精简 `ffmpeg.exe` + `ffprobe.exe` 或内嵌动态库 |
| 安装形态 | 1）MSIX  2）绿色 ZIP 便携版（推荐同时提供） |
| 路径 | 注意中文路径与空格，统一 quote 参数数组 |

### 7.3 权限清单（最小）

**Android（按需）：**

- 读取用户所选媒体/文件（通过选择器，尽量不申请宽泛存储权限）
- 写入用户指定位置（MediaStore / SAF）
- 通知权限（仅当启用完成通知，Android 13+）

**Windows：**

- 无特殊权限；仅访问用户选择路径

---

## 8. FFmpeg 裁剪与命令规范

### 8.1 MVP 编解码白名单

| 类型 | 建议启用 |
|------|----------|
| 容器 demux/mux | mp4, mov, matroska, webm, avi, mp3, wav, flac, ogg |
| 视频解码/编码 | h264, hevc(解码优先), vp8/vp9, mpeg4(解码) |
| 音频 | aac, mp3(lame), opus, flac, pcm, vorbis |
| 滤镜（最小） | scale, format, aresample |

> 实际以授权与构建脚本为准；HEVC 编码可二期再开以控体积与专利风险。

### 8.2 命令构建原则

1. 使用参数数组，不走 shell 字符串拼接  
2. 输入/输出路径做存在性与扩展名校验  
3. 先 `probe` 再转换  
4. 优先 stream copy，不能再 re-encode  
5. 覆盖输出使用应用自管路径，避免误删用户文件  

### 8.3 进度解析

从 FFmpeg 日志解析 `time=HH:MM:SS.xx`，结合总时长计算百分比；无法解析时显示不确定进度动画。

---

## 9. 错误处理与边界情况

| 场景 | 处理 |
|------|------|
| 格式不支持 | 探测阶段拦截并提示 |
| 输出盘空间不足 | 预估体积 > 可用空间则拒绝开始 |
| 文件被占用 | 提示关闭占用程序 |
| 中文/特殊字符路径 | 参数数组 + 正规化路径 |
| Base64 过大 | 阈值警告；超硬顶（如 50MB）拒绝 |
| 空文本工具输入 | 结果区显示占位，不弹错误 |
| 非法进制字符 | 行内错误提示 |
| 非法 Unicode 码点 | 提示范围 U+0000–U+10FFFF，且排除代理区单独输入错误 |
| 用户取消 | 杀进程/取消 session，删输出半成品 |
| FFmpeg 崩溃 | 捕获返回码，展示 stderr 末尾 15 行（可复制） |

---

## 10. 测试计划

### 10.1 单元测试

- Base64 往返、URL-safe、换行
- 进制边界：0、大数、非法字符
- Unicode：BMP、emoji、多码点
- 字数统计：中英混合、空行、全空白
- CommandBuilder 快照测试（参数列表稳定）

### 10.2 集成/真机测试

| 用例 ID | 步骤 | 期望 |
|---------|------|------|
| M-01 | mp4 → webm | 成功可播放 |
| M-02 | mkv → mp4 | 成功 |
| M-03 | wav → mp3 192k | 码率接近目标 |
| M-04 | 视频压缩「小体积」 | 体积下降且可播放 |
| M-05 | 视频抽音频 | 时长一致 |
| M-06 | 音频+图片合成 | 画面静止、音频完整 |
| M-07 | 转换中取消 | 无残留半成品 |
| T-01 | Base64 中文往返 | 一致 |
| T-02 | 文件 Base64 编解码 | 文件 hash 一致 |
| T-03 | 16→2 进制 | 结果正确 |
| T-04 | emoji Unicode | 正确码点 |
| T-05 | 字数统计样例文 | 与验收表一致 |

### 10.3 性能抽检

- 10 分钟 1080p 视频转码不 ANR
- 100KB 文本字数统计无卡顿
- 5MB 文件 Base64 在中端机可完成

---

## 11. 工程与版本管理

### 11.1 版本号

遵循语义化：`MAJOR.MINOR.PATCH+build`

- MVP 首发：`1.0.0`
- 功能增加：MINOR
- 修 bug：PATCH

### 11.2 Git 分支

```text
main        稳定发布
develop     日常集成
feature/*   功能分支
release/*   发布冻结
hotfix/*    线上紧急修复
```

### 11.3 提交规范

```text
feat: 视频转换支持 webm 输出
fix: 修复 Android 取消任务仍占用文件
docs: 更新 FFmpeg 裁剪说明
chore: 升级 Flutter 依赖
```

### 11.4 依赖原则

- 能用标准库不用第三方
- 每个依赖评估：体积、维护状态、许可证
- 禁止引入分析/广告 SDK（MVP）

---

## 12. 开源许可证注意

| 组件 | 注意 |
|------|------|
| Flutter/Dart | BSD 类，合规声明 |
| FFmpeg | LGPL/GPL 取决于链接与启用组件；**发布前必须核对构建配置与许可证文件** |
| lame/x264 等 | 可能涉及专利与许可，商业分发前法务评估 |
| 应用内「关于」 | 展示第三方许可证列表 |

建议：在 `docs/THIRD_PARTY_NOTICES.md` 维护完整声明。

---

## 13. 里程碑与排期（建议 6 周 MVP）

| 阶段 | 周期 | 交付 |
|------|------|------|
| M0 立项与骨架 | 第 1 周 | Flutter 工程、路由、主题、首页、设置 |
| M1 文本工具 | 第 2 周 | Base64、进制、Unicode、字数统计全部完成 + 单测 |
| M2 FFmpeg 接入 | 第 3 周 | 引擎、探测、进度、取消；Android/Windows 跑通一条命令 |
| M3 媒体功能 | 第 4–5 周 | 视频互转、音频互转、压缩、音视频互转 |
| M4 打磨发布 | 第 6 周 | 包体优化、错误处理、测试、图标启动页、发布说明 |

### 13.1 优先级（P0/P1/P2）

| 优先级 | 功能 |
|--------|------|
| P0 | 音频互转、视频→mp4、抽音频、压缩均衡档、Base64 文本、进制、Unicode、字数统计 |
| P1 | 视频多格式、音频→视频、Base64 文件、简单/高级参数折叠、最近任务 |
| P2 | 完成通知、拖放优化、英文、专家命令、替换音轨、HEVC 输出 |

---

## 14. 验收标准（发布检查表）

- [ ] Android release 安装、授予必要权限后可完成转码
- [ ] Windows release 免开发环境可运行
- [ ] P0 功能全部通过测试用例
- [ ] 转换中取消无崩溃、无永久临时垃圾
- [ ] 关于页含版本号与第三方许可入口
- [ ] 包体达到既定目标或有书面例外说明
- [ ] 隐私说明：默认本地处理
- [ ] 主要崩溃路径有错误提示而非白屏

---

## 15. 风险与对策

| 风险 | 影响 | 对策 |
|------|------|------|
| FFmpeg 包体过大 | 违背轻小 | 精简构建、ABI 裁剪、功能分级 |
| 编解码专利/许可 | 分发合规 | 默认开安全组合；商业前法务审查 |
| 中端机大视频 OOM/卡死 | 体验差 | 限并发、进度可见、分辨率上限提示 |
| Base64 大文件内存 | 闪退 | 大小限制、可选流式写文件（二期） |
| 格式「声称支持」实际失败 | 差评 | 以 probe + 实测矩阵为准，文档写清白名单 |
| Windows 杀软误报 | 安装受阻 | 签名、便携版说明、少钩子行为 |
| 插件停更 | 维护成本 | 引擎接口抽象，便于替换实现 |

---

## 16. 后续迭代（Roadmap）

### v1.1

- 批量队列（多文件顺序处理）
- 视频剪裁时间段
- 自定义输出文件名模板
- Base64 流式文件编解码

### v1.2

- 图片格式互转（png/jpg/webp）
- GIF 抽帧 / 合成
- 任务历史导出

### v2.0

- 插件化「完整解码包」
- 可选云端大文件（明确开关与隐私）
- 脚本化预设（一键「发抖音标准」等）

---

## 17. 开发环境与命令

### 17.1 环境要求

- Flutter SDK 3.x（stable）
- Dart 3.x
- Android Studio / SDK / 接受许可证
- Windows 10+ 与 Visual Studio 桌面开发工作负载
-（可选）自建 FFmpeg 的 MSYS2/Android NDK 环境

### 17.2 常用命令

```bash
flutter doctor
flutter pub get
flutter run -d windows
flutter run -d <android_device_id>
flutter test
flutter build apk --release
flutter build appbundle --release
flutter build windows --release
```

### 17.3 代码质量

```bash
flutter analyze
dart format .
```

CI 建议：PR 上执行 `analyze + test`；tag 上构建 Android/Windows 产物。

---

## 18. 配置与依赖清单（pubspec 草案）

```yaml
name: lite_convert
description: Lightweight local media & text converter for Android and Windows.
publish_to: "none"
version: 1.0.0+1

environment:
  sdk: ">=3.3.0 <4.0.0"

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  cupertino_icons: ^1.0.8
  flutter_riverpod: ^2.5.1
  go_router: ^14.2.0
  file_picker: ^8.0.0
  path: ^1.9.0
  path_provider: ^2.1.3
  shared_preferences: ^2.2.3
  intl: ^0.19.0
  logger: ^2.3.0
  share_plus: ^9.0.0
  # ffmpeg 绑定：实现阶段按选定方案添加
  # ffmpeg_kit_flutter_min: x.y.z

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^4.0.0
  integration_test:
    sdk: flutter

flutter:
  uses-material-design: true
  assets:
    - assets/icons/
```

> 具体版本以创建工程时 `flutter pub outdated` 可解析的稳定版本为准。

---

## 19. 关键页面字段规格（便于实现）

### 19.1 视频转换页

| 字段 | 类型 | 默认 |
|------|------|------|
| inputFile | File | 必填 |
| outputFormat | enum | mp4 |
| resolution | enum | keep |
| fps | enum | keep |
| videoCodec | enum | h264 |
| audioCodec | enum | aac |
| crf | int | 23 |

### 19.2 音频转换页

| 字段 | 类型 | 默认 |
|------|------|------|
| inputFile | File | 必填 |
| outputFormat | enum | mp3 |
| bitrateKbps | int | 128 |
| sampleRate | enum | keep |
| channels | enum | keep |

### 19.3 压缩页

| 字段 | 类型 | 默认 |
|------|------|------|
| inputFile | File | 必填 |
| mediaKind | video/audio | 自动识别 |
| preset | high/balanced/small | balanced |

### 19.4 音视频互转页

| 字段 | 类型 | 默认 |
|------|------|------|
| mode | extractAudio / videoToAudio / audioToVideo | extractAudio |
| inputMedia | File | 必填 |
| coverImage | File? | 空则纯色 |
| outputFormat | enum | 依 mode |

### 19.5 Base64 页

| 字段 | 类型 | 默认 |
|------|------|------|
| mode | text / file | text |
| direction | encode / decode | encode |
| urlSafe | bool | false |
| wrap76 | bool | false |

### 19.6 进制页

| 字段 | 类型 | 默认 |
|------|------|------|
| input | string | |
| fromRadix | int | 10 |
| toRadix | int | 16 |

### 19.7 Unicode 页

| 字段 | 类型 | 默认 |
|------|------|------|
| mode | charToCode / codeToChar | charToCode |
| input | string | |

### 19.8 字数统计页

| 字段 | 类型 | 默认 |
|------|------|------|
| input | string | 空 |
| realtime | bool | true |

---

## 20. 字数统计验收样例

**样例文本：**

```text
Hello World
你好，世界
```

**期望（实现需文档化规则后固定）：**

| 指标 | 期望值（示例规则） |
|------|-------------------|
| 字符数（含空白含换行） | 按实际 Unicode 计数 |
| 英文词数 | 2（Hello, World） |
| 中文字数 | 4（你好世界，逗号是否计入「字」需在实现注释中固定：建议标点单独统计） |
| 行数 | 2 |

实现时在 `WordCountService` 顶部用注释写死规则，测试锁定，避免「字数」口径争议。

**推荐口径（写入代码注释）：**

1. **总字符数**：所有 Unicode 标量值数量  
2. **非空白字符数**：去掉 Unicode 空白  
3. **中日韩字数**：`\u{4E00}-\u{9FFF}` 等 CJK 范围计数  
4. **英文词数**：拉丁词按空白/标点分词  
5. **标点数**：Unicode Punctuation  
6. **行数**：`\n` 分隔，末行无换行也计 1（空文本为 0）  
7. **UTF-8 字节数**：`utf8.encode(text).length`

---

## 21. 安全编码规范（摘要）

1. 不把用户输入拼进 shell  
2. 输出路径限制在用户选定目录或应用目录  
3. 不在日志中打印完整 Base64/文件内容（可截断）  
4. 依赖锁定 `pubspec.lock` 入库  
5. 发布启用代码混淆（Android）时验证 FFmpeg/JNI 不受影响  

---

## 22. 发布清单

### Android

1. 应用图标、启动屏、应用名「LiteConvert/轻转」  
2. `versionName` / `versionCode`  
3. 签名密钥安全保管  
4. ProGuard/R8 规则（如需要）  
5. 权限说明文案（商店）  
6. 隐私政策：本地处理说明  

### Windows

1. 应用图标  
2. 是否代码签名  
3. 便携版 ZIP 结构：

```text
LiteConvert/
  lite_convert.exe
  *.dll
  data/
  ffmpeg/          # 若外置
  LICENSE
  THIRD_PARTY_NOTICES.md
```

---

## 23. 运维与支持（个人/小团队）

- 反馈渠道：邮箱 / GitHub Issues  
- 日志开关：设置中「导出调试日志」（不含用户媒体内容）  
- 已知问题列表维护在 README  

---

## 24. 附录

### 24.1 术语

| 术语 | 含义 |
|------|------|
| 互转 | 同类型不同容器/编码之间转换 |
| 抽音 | 从视频分离音频流 |
| CRF | 恒定质量因子，值越大体积越小 |
| probe | 读取媒体元数据 |
| stream copy | 不重新编码，只改容器或拷流 |

### 24.2 MVP 格式支持矩阵（对外文档可用）

| 功能 | 输入 | 输出 |
|------|------|------|
| 视频互转 | mp4, mov, mkv, webm, avi | mp4, webm, mkv |
| 音频互转 | mp3, m4a, aac, wav, flac, ogg | mp3, aac, m4a, wav, flac, ogg |
| 压缩 | 同上音视频 | 同容器或 mp4/mp3 |
| 抽音 | 常见视频 | m4a/mp3/wav |
| 音频→视频 | 音频 + 可选图片 | mp4 |

### 24.3 首页功能与路由表

| 功能 | 路由 |
|------|------|
| 首页 | `/` |
| 视频转换 | `/media/video-convert` |
| 音频转换 | `/media/audio-convert` |
| 压缩 | `/media/compress` |
| 音视频互转 | `/media/av-exchange` |
| Base64 | `/tools/base64` |
| 进制转换 | `/tools/radix` |
| Unicode | `/tools/unicode` |
| 字数统计 | `/tools/word-count` |
| 设置 | `/settings` |

### 24.4 参考实现顺序（开发者日计划）

1. 建工程、主题、首页卡片  
2. 文本四工具（无原生依赖，最快出可演示版本）  
3. FileService + 设置输出目录  
4. FFmpegEngine 最小 run + probe  
5. 音频转换页接通  
6. 视频转换与压缩  
7. 音视频互转  
8. 进度/取消/清理  
9. 包体优化与发布  

---

## 25. 文档维护

| 项 | 说明 |
|----|------|
| 本文档职责 | 产品范围、架构、验收的单一事实来源 |
| 变更流程 | 功能增删先改文档再改代码 |
| 同步位置 | 仓库 `docs/PROJECT.md` 与发布说明 |

---

## 26. 总结

**LiteConvert** 采用 **Flutter 双端 + 精简 FFmpeg + 纯 Dart 文本工具** 的架构，在可控包体下交付：

- 视频/音频格式互转  
- 音视频压缩  
- 音视频互转（抽音、音频转视频等）  
- Base64 加解密、进制转换、Unicode 转换、字数统计  

建议严格按 **P0 → P1** 推进，先做出「文本工具完整 + 音频/抽音/压缩可靠」，再扩展多视频格式与高级参数，以避免早期陷入编解码与体积泥潭。

---

*文档结束。如需下一步，可基于本文档直接生成 Flutter 工程骨架与各功能空页面。*
