# LiteConvert · 轻转

浏览器本地媒体与文本工具箱（**仅 Web / Flutter Web**）。

文件在浏览器内处理（文本用纯 Dart；媒体用 **ffmpeg.wasm**），默认**不上传**到服务器。

## 功能

| 媒体 | 文本 |
|------|------|
| 视频转换 · 音频转换 · 压缩 · 音视频互转 | Base64 · 进制 · Unicode · 字数统计 |

## 仓库结构

```text
Lite-Convert/
├── README.md                 # 本文件
├── LICENSE                   # MIT
├── netlify.toml              # Netlify 静态部署提示
├── docs/
│   ├── PROJECT.md            # 当前 Web 产品说明
│   └── ARCHIVE-native.md     # 历史 Android/Windows 规格（仅参考）
├── scripts/
│   ├── setup_flutter.ps1     # 安装 Flutter（Web）
│   └── build_web.ps1         # analyze + test + build → dist/web
└── lite_convert/             # Flutter 应用
    ├── lib/
    ├── web/                  # index.html · ffmpeg_bridge.js · _redirects
    ├── test/
    └── pubspec.yaml
```

## 环境要求

- Flutter 3.x（stable），已启用 Web  
- Windows / macOS / Linux 均可开发  

国内可选用镜像：

```powershell
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
```

## 开发

```powershell
cd lite_convert
flutter pub get
flutter run -d chrome
# 本机若只有 Edge：flutter run -d edge
```

```powershell
flutter test
flutter analyze
```

## 构建

```powershell
# 仓库根目录
.\scripts\build_web.ps1
# 产物：dist/web/

# 或
cd lite_convert
flutter build web --release
# 产物：build/web/
```

## 部署到 Netlify 等

1. 执行 `flutter build web --release`  
2. 将 **`lite_convert/build/web`**（或 `dist/web`）作为静态站点发布目录  
3. SPA 回退已在 `lite_convert/web/_redirects` 与根目录 `netlify.toml` 中配置  

**手动拖拽：** Netlify → Deploy manually → 拖入 `build/web` 文件夹。  

**注意：** 首次媒体转换会从 jsDelivr 加载 ffmpeg.wasm；访问不了该 CDN 时仅文本工具可用。

## 隐私

- 默认本地处理，转换结果通过浏览器下载  
- 无账号、无云转码后端  

## 文档

- [当前范围与验收](docs/PROJECT.md)  
- [历史原生双端规格（归档）](docs/ARCHIVE-native.md)  

## License

MIT — 见 [LICENSE](LICENSE)。
