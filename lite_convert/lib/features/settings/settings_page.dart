import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../core/widgets/app_widgets.dart';
import 'settings_controller.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return AppScaffold(
      title: '设置',
      subtitle: AppConstants.versionLabel,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('外观'),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('跟随系统'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('浅色'),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('深色'),
                    ),
                  ],
                  selected: {themeMode},
                  onSelectionChanged: (s) {
                    ref.read(themeModeProvider.notifier).setMode(s.first);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('输出'),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('导出方式'),
                  subtitle: Text('浏览器下载到默认下载目录'),
                ),
                const ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text('媒体引擎'),
                  subtitle: Text('FFmpeg.wasm（首次转换会从 CDN 加载核心）'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('关于'),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(AppConstants.appName),
                  subtitle: Text(
                    '${AppConstants.appNameZh} · 仅 Web\n${AppConstants.versionLabel}',
                  ),
                  isThreeLine: true,
                ),
                const Text(
                  '隐私：文件仅在浏览器本地处理（WebAssembly FFmpeg），默认不上传服务器。',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}