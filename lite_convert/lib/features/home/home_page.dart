import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';

class _ToolItem {
  const _ToolItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.route,
    required this.tone,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String route;
  final _ToolTone tone;
}

enum _ToolTone { media, audio, compress, exchange, crypto, number, text, count }

const _mediaTools = [
  _ToolItem(
    title: '视频转换',
    subtitle: 'mp4 · webm · mkv',
    icon: Icons.movie_outlined,
    route: '/media/video-convert',
    tone: _ToolTone.media,
  ),
  _ToolItem(
    title: '音频转换',
    subtitle: 'mp3 · aac · flac',
    icon: Icons.audiotrack_outlined,
    route: '/media/audio-convert',
    tone: _ToolTone.audio,
  ),
  _ToolItem(
    title: '压缩',
    subtitle: '高质量 / 均衡 / 小体积',
    icon: Icons.compress_rounded,
    route: '/media/compress',
    tone: _ToolTone.compress,
  ),
  _ToolItem(
    title: '音视频互转',
    subtitle: '抽音 · 音频成片',
    icon: Icons.swap_horiz_rounded,
    route: '/media/av-exchange',
    tone: _ToolTone.exchange,
  ),
];

const _textTools = [
  _ToolItem(
    title: 'Base64',
    subtitle: '文本加解密',
    icon: Icons.lock_outline_rounded,
    route: '/tools/base64',
    tone: _ToolTone.crypto,
  ),
  _ToolItem(
    title: '进制转换',
    subtitle: '2 / 8 / 10 / 16',
    icon: Icons.pin_outlined,
    route: '/tools/radix',
    tone: _ToolTone.number,
  ),
  _ToolItem(
    title: 'Unicode',
    subtitle: '码点 ↔ 字符',
    icon: Icons.translate_rounded,
    route: '/tools/unicode',
    tone: _ToolTone.text,
  ),
  _ToolItem(
    title: '字数统计',
    subtitle: '中英友好实时统计',
    icon: Icons.notes_rounded,
    route: '/tools/word-count',
    tone: _ToolTone.count,
  ),
];

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final useRail = width >= 840;
    final scheme = Theme.of(context).colorScheme;

    final content = CustomScrollView(
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: [
        if (!useRail)
          SliverAppBar.large(
            title: const Text(AppConstants.appName),
            actions: [
              IconButton(
                tooltip: '设置',
                onPressed: () => context.push('/settings'),
                icon: const Icon(Icons.settings_outlined),
              ),
            ],
          )
        else
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              useRail ? 28 : 16,
              useRail ? 12 : 0,
              useRail ? 28 : 16,
              8,
            ),
            child: FadeIn(
              child: _HeroBanner(useRail: useRail),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              useRail ? 28 : 16,
              20,
              useRail ? 28 : 16,
              10,
            ),
            child: const FadeIn(
              delay: Duration(milliseconds: 60),
              child: PageSectionHeader(
                title: '媒体中心',
                subtitle: '浏览器内转码 · 压缩 · 音视频互转',
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: useRail ? 28 : 16),
          sliver: _ToolGrid(
            tools: _mediaTools,
            width: width,
            startDelayMs: 100,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              useRail ? 28 : 16,
              28,
              useRail ? 28 : 16,
              10,
            ),
            child: const FadeIn(
              delay: Duration(milliseconds: 160),
              child: PageSectionHeader(
                title: '文本工具',
                subtitle: '即时本地处理，无需联网',
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(
            useRail ? 28 : 16,
            0,
            useRail ? 28 : 16,
            40,
          ),
          sliver: _ToolGrid(
            tools: _textTools,
            width: width,
            startDelayMs: 200,
          ),
        ),
      ],
    );

    if (!useRail) {
      return Scaffold(body: content);
    }

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: width >= 1100,
            selectedIndex: 0,
            groupAlignment: -0.85,
            labelType: width >= 1100
                ? NavigationRailLabelType.none
                : NavigationRailLabelType.all,
            leading: Padding(
              padding: const EdgeInsets.only(bottom: 20, top: 12),
              child: Tooltip(
                message: AppConstants.appName,
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        scheme.primaryContainer,
                        scheme.tertiaryContainer,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'LC',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: scheme.onPrimaryContainer,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: Text('首页'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.movie_outlined),
                selectedIcon: Icon(Icons.movie_rounded),
                label: Text('视频'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.audiotrack_outlined),
                selectedIcon: Icon(Icons.audiotrack_rounded),
                label: Text('音频'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.build_outlined),
                selectedIcon: Icon(Icons.build_rounded),
                label: Text('文本'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings_rounded),
                label: Text('设置'),
              ),
            ],
            onDestinationSelected: (index) {
              if (index == 1) context.push('/media/video-convert');
              if (index == 2) context.push('/media/audio-convert');
              if (index == 3) context.push('/tools/base64');
              if (index == 4) context.push('/settings');
            },
          ),
          VerticalDivider(
            width: 1,
            color: scheme.outlineVariant.withOpacity(0.6),
          ),
          Expanded(child: content),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.useRail});

  final bool useRail;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            scheme.primaryContainer,
            Color.lerp(
                  scheme.primaryContainer,
                  scheme.tertiaryContainer,
                  0.55,
                ) ??
                scheme.tertiaryContainer,
            scheme.secondaryContainer.withOpacity(0.85),
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
        border: Border.all(
          color: scheme.outlineVariant.withOpacity(0.35),
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusXl),
        child: Stack(
          children: [
            Positioned(
              right: -20,
              top: -30,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.primary.withOpacity(0.08),
                ),
              ),
            ),
            Positioned(
              right: 40,
              bottom: -40,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: scheme.tertiary.withOpacity(0.10),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(
                useRail ? 28 : 20,
                useRail ? 28 : 22,
                useRail ? 28 : 20,
                useRail ? 26 : 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (useRail) ...[
                    Row(
                      children: [
                        Text(
                          AppConstants.appName,
                          style: textTheme.headlineMedium?.copyWith(
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                        const Spacer(),
                        IconButton.filledTonal(
                          tooltip: '设置',
                          onPressed: () => context.push('/settings'),
                          icon: const Icon(Icons.settings_outlined),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${AppConstants.appNameZh} · 浏览器本地工具箱',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer.withOpacity(0.85),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ] else ...[
                    Text(
                      '${AppConstants.appNameZh} · 浏览器本地工具箱',
                      style: textTheme.labelLarge?.copyWith(
                        color: scheme.onPrimaryContainer.withOpacity(0.9),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                  Text(
                    '选文件 → 选参数 → 下载',
                    style: (useRail
                            ? textTheme.headlineSmall
                            : textTheme.titleLarge)
                        ?.copyWith(
                      color: scheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Text(
                      '媒体在浏览器内用 FFmpeg.wasm 处理，默认不上传。文本工具即时可用。',
                      style: textTheme.bodyMedium?.copyWith(
                        color: scheme.onPrimaryContainer.withOpacity(0.88),
                        height: 1.45,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: const [
                      _InfoChip(label: '本地处理', icon: Icons.cloud_off_outlined),
                      _InfoChip(label: '仅 Web', icon: Icons.language_rounded),
                      _InfoChip(
                        label: 'FFmpeg.wasm',
                        icon: Icons.science_outlined,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: scheme.surface.withOpacity(0.42),
        borderRadius: BorderRadius.circular(AppTheme.radiusFull),
        border: Border.all(
          color: scheme.onPrimaryContainer.withOpacity(0.08),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: scheme.onPrimaryContainer),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: scheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _ToolGrid extends StatelessWidget {
  const _ToolGrid({
    required this.tools,
    required this.width,
    this.startDelayMs = 0,
  });

  final List<_ToolItem> tools;
  final double width;
  final int startDelayMs;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = width >= 1100 ? 4 : width >= 600 ? 2 : 1;

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: crossAxisCount == 1 ? 88 : 132,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          final tool = tools[index];
          return FadeIn(
            delay: Duration(milliseconds: startDelayMs + index * 45),
            child: crossAxisCount == 1
                ? _ToolListCard(tool: tool)
                : _ToolTileCard(tool: tool),
          );
        },
        childCount: tools.length,
      ),
    );
  }
}

(Color, Color) _toneColors(ColorScheme scheme, _ToolTone tone) {
  return switch (tone) {
    _ToolTone.media => (scheme.primaryContainer, scheme.onPrimaryContainer),
    _ToolTone.audio => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
    _ToolTone.compress => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    _ToolTone.exchange => (scheme.primaryContainer, scheme.onPrimaryContainer),
    _ToolTone.crypto => (scheme.tertiaryContainer, scheme.onTertiaryContainer),
    _ToolTone.number => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
    _ToolTone.text => (scheme.primaryContainer, scheme.onPrimaryContainer),
    _ToolTone.count => (
        scheme.secondaryContainer,
        scheme.onSecondaryContainer,
      ),
  };
}

class _ToolTileCard extends StatefulWidget {
  const _ToolTileCard({required this.tool});

  final _ToolItem tool;

  @override
  State<_ToolTileCard> createState() => _ToolTileCardState();
}

class _ToolTileCardState extends State<_ToolTileCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final colors = _toneColors(scheme, widget.tool.tone);

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        transform: Matrix4.translationValues(0, _hovered ? -2 : 0, 0),
        transformAlignment: Alignment.center,
        child: Card(
          color: _hovered ? scheme.surfaceContainerHigh : scheme.surfaceContainerLow,
          child: InkWell(
            onTap: () => context.push(widget.tool.route),
            borderRadius: BorderRadius.circular(AppTheme.radiusLg),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      IconWell(
                        icon: widget.tool.icon,
                        background: colors.$1,
                        foreground: colors.$2,
                      ),
                      const Spacer(),
                      Icon(
                        Icons.arrow_outward_rounded,
                        size: 18,
                        color: scheme.onSurfaceVariant.withOpacity(
                          _hovered ? 0.9 : 0.45,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    widget.tool.title,
                    style: textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.tool.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ToolListCard extends StatelessWidget {
  const _ToolListCard({required this.tool});

  final _ToolItem tool;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colors = _toneColors(scheme, tool.tone);

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading: IconWell(
          icon: tool.icon,
          background: colors.$1,
          foreground: colors.$2,
        ),
        title: Text(tool.title),
        subtitle: Text(tool.subtitle),
        trailing: Icon(
          Icons.chevron_right_rounded,
          color: scheme.onSurfaceVariant,
        ),
        onTap: () => context.push(tool.route),
      ),
    );
  }
}
