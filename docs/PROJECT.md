# LiteConvert · Web 项目说明

> 文档版本：v1.1-web  
> 日期：2026-07-18  
> **目标平台：Web only**（Flutter Web + ffmpeg.wasm）  
> 设计原则：本地处理、界面简洁、不上传用户文件

更早的 Android / Windows 双端规格见 [`ARCHIVE-native.md`](ARCHIVE-native.md)（仅作历史参考，**不再作为实现目标**）。

---

## 1. 产品定位

日常本地工具箱，两类场景：

1. **媒体处理**（浏览器内 ffmpeg.wasm）：视频/音频格式互转、压缩、抽音 / 音频成片  
2. **文本与编码**：Base64、进制、Unicode、字数统计  

不做云转换、账号、广告。

## 2. 功能总览

```
LiteConvert (Web)
├── 媒体中心
│   ├── 视频格式互转
│   ├── 音频格式互转
│   ├── 音视频压缩
│   └── 音视频互转（抽音 / 音频→视频）
└── 文本工具
    ├── Base64
    ├── 进制转换
    ├── Unicode
    └── 字数统计
```

### 2.1 Web 媒体注意

| 项 | 说明 |
|----|------|
| 引擎 | `web/ffmpeg_bridge.js` → CDN `@ffmpeg/ffmpeg` + `@ffmpeg/core` |
| 输入 | `file_picker` 读入内存 `Uint8Array` |
| 输出 | 浏览器下载（`download_helper`） |
| 体积 | 大文件占内存；建议单文件别过大（UI 可提示） |
| 编解码 | 以 wasm 核心实际支持为准；默认偏 H.264/AAC、常见音频 |

### 2.2 文本工具

与历史文档一致：纯 Dart，单元测试覆盖核心规则。

## 3. 技术栈

| 层级 | 技术 |
|------|------|
| 框架 | Flutter Web 3.x |
| 状态 | Riverpod 2.x |
| 路由 | go_router |
| 设置 | shared_preferences |
| 选文件 | file_picker（`withData: true`） |
| 媒体 | ffmpeg.wasm（JS 桥 + Dart `WebFFmpegEngine`） |

## 4. 目录（Web）

```text
Lite-Convert/
├── README.md
├── docs/PROJECT.md          # 本文
├── scripts/
│   ├── setup_flutter.ps1    # 安装 Flutter（web）
│   └── build_web.ps1        # analyze + test + build web → dist/web
└── lite_convert/
    ├── web/
    │   ├── index.html
    │   └── ffmpeg_bridge.js
    ├── lib/
    │   ├── features/…       # 各工具页
    │   └── services/
    │       ├── ffmpeg/      # 引擎抽象 + web/io 实现
    │       └── web/         # 下载助手
    └── test/
```

## 5. 路由

| 功能 | 路由 |
|------|------|
| 首页 | `/` |
| 视频转换 | `/media/video-convert` |
| 音频转换 | `/media/audio-convert` |
| 压缩 | `/media/compress` |
| 音视频互转 | `/media/av-exchange` |
| Base64 | `/tools/base64` |
| 进制 | `/tools/radix` |
| Unicode | `/tools/unicode` |
| 字数统计 | `/tools/word-count` |
| 设置 | `/settings` |

## 6. MVP 验收（Web）

- [ ] Chrome 打开首页，文本四工具可用  
- [ ] 音频互转：选本地文件 → 转换 → 自动下载  
- [ ] 视频→mp4 或压缩至少一条链路可完成  
- [ ] 转换可取消、失败有可读提示  
- [ ] 设置页说明「本地处理 / 浏览器下载」  
- [ ] `flutter build web --release` 产物可静态托管  

## 7. 明确不做（当前）

- Android / Windows 原生安装包与内置 FFmpeg 二进制  
- 云转码、账号、广告  
- 字幕烧录、多轨、滤镜、专家命令行  

## 8. 开发命令

```bash
cd lite_convert
flutter pub get
flutter run -d chrome
flutter test
flutter analyze
flutter build web --release
```

或根目录：`.\scripts\build_web.ps1`
