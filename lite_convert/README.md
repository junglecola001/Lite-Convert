# LiteConvert · 轻转（Web）

浏览器本地媒体与文本工具箱。**唯一目标平台：Web**。

- 文本：Base64 / 进制 / Unicode / 字数统计（纯前端）
- 媒体：转换 / 压缩 / 互转（**ffmpeg.wasm**，不上传）
- 导出：转换完成后浏览器下载

## 运行

```powershell
$env:PUB_HOSTED_URL = "https://pub.flutter-io.cn"
$env:FLUTTER_STORAGE_BASE_URL = "https://storage.flutter-io.cn"
flutter pub get
flutter run -d chrome
```

## 构建

```powershell
flutter build web --release
# 产物：build/web/
```

仓库根目录也可：`..\scripts\build_web.ps1`（输出到 `../dist/web`）。

## 说明

- `web/ffmpeg_bridge.js` 首次转换时从 jsDelivr 加载 WASM 核心
- 已移除 Android / Windows 平台目录与双端打包脚本
