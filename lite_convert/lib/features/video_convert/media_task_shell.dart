import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../../core/widgets/app_widgets.dart';
import '../../services/ffmpeg/ffmpeg_engine.dart';
import '../../services/web/download_helper.dart';

/// Shared shell: pick file → params → convert → browser download.
class MediaTaskShell extends ConsumerStatefulWidget {
  const MediaTaskShell({
    super.key,
    required this.title,
    required this.subtitle,
    required this.defaultInputExt,
    required this.defaultOutputExt,
    required this.paramBuilder,
    required this.buildArgs,
    this.allowedExtensions,
  });

  final String title;
  final String subtitle;
  final String defaultInputExt;
  final String defaultOutputExt;
  final Widget Function(BuildContext context, MediaTaskController c) paramBuilder;
  /// FFmpeg args without trailing output path (shell appends `-y` + output).
  final List<String> Function(MediaTaskController c) buildArgs;
  final List<String>? allowedExtensions;

  @override
  ConsumerState<MediaTaskShell> createState() => _MediaTaskShellState();
}

class MediaTaskController extends ChangeNotifier {
  String? fileName;
  String? filePath;
  List<int>? fileBytes;
  MediaInfo? info;
  String outputExt;
  double? progress;
  bool busy = false;
  String? status;
  String? lastOutputPath;
  List<int>? lastOutputBytes;
  Map<String, dynamic> params = {};

  MediaTaskController({required this.outputExt});

  void setParam(String key, dynamic value) {
    params[key] = value;
    notifyListeners();
  }

  /// Public refresh for UI shells that mutate fields directly.
  void touch() => notifyListeners();

  T param<T>(String key, T fallback) {
    final v = params[key];
    if (v is T) return v;
    return fallback;
  }
}

class _MediaTaskShellState extends ConsumerState<MediaTaskShell> {
  late final MediaTaskController c =
      MediaTaskController(outputExt: widget.defaultOutputExt);

  @override
  void dispose() {
    c.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    if (c.busy) return;
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      withData: true,
      allowedExtensions: widget.allowedExtensions ??
          const [
            'mp4',
            'mov',
            'mkv',
            'webm',
            'avi',
            'm4a',
            'mp3',
            'aac',
            'wav',
            'flac',
            'ogg',
            'opus',
          ],
    );
    if (result == null || result.files.isEmpty) return;
    final file = result.files.single;
    final bytes = file.bytes;
    if (bytes == null || bytes.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('无法读取文件内容，请重试')),
        );
      }
      return;
    }

    c.fileName = file.name;
    c.filePath = file.path ?? file.name;
    c.fileBytes = bytes;
    c.info = null;
    c.lastOutputPath = null;
    c.lastOutputBytes = null;
    c.progress = null;
    c.status = '正在读取媒体信息…';
    c.touch();
    setState(() {});

    // Browser keeps the whole file in memory; warn on large picks.
    const warnBytes = 80 * 1024 * 1024;
    if (bytes.length >= warnBytes && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '文件约 ${(bytes.length / (1024 * 1024)).toStringAsFixed(0)} MB，'
            '浏览器内转码可能较慢或内存不足',
          ),
        ),
      );
    }

    try {
      final engine = ref.read(ffmpegEngineProvider);
      final info = await engine.probe(c.filePath!, bytes: bytes);
      c.info = info;
      c.status = '已就绪 · 将在浏览器内转换';
    } catch (_) {
      c.info = MediaInfo(
        path: c.filePath!,
        duration: Duration.zero,
        format: p.extension(file.name).replaceFirst('.', '').toLowerCase(),
        bytes: bytes,
      );
      c.status = '已选择文件';
    }
    c.touch();
    if (mounted) setState(() {});
  }

  String _outputName() {
    final base = c.fileName != null
        ? p.basenameWithoutExtension(c.fileName!)
        : 'output';
    final stamp = DateTime.now().millisecondsSinceEpoch;
    return '${base}_$stamp.${c.outputExt}';
  }

  Future<void> _start() async {
    if (c.fileBytes == null || c.busy) return;
    final engine = ref.read(ffmpegEngineProvider);
    c.busy = true;
    c.progress = 0;
    c.status = '转换中…';
    c.lastOutputPath = null;
    c.lastOutputBytes = null;
    c.touch();
    setState(() {});

    final outName = _outputName();
    final outputPath = outName;
    final args = <String>[
      ...widget.buildArgs(c),
      '-y',
      outputPath,
    ];

    try {
      final result = await engine.convert(
        args: args,
        outputPath: outputPath,
        totalDuration: c.info?.duration,
        inputBytes: c.fileBytes,
        inputName: c.fileName ?? 'input.bin',
        onProgress: (prog) {
          if (!mounted) return;
          c.progress = prog.ratio;
          c.status = prog.message;
          c.touch();
          setState(() {});
        },
      );

      c.busy = false;
      if (result.cancelled) {
        c.progress = null;
        c.status = '已取消';
      } else if (result.success && result.outputBytes != null) {
        c.progress = 1;
        c.lastOutputBytes = result.outputBytes;
        c.lastOutputPath = result.outputFileName ?? outName;
        c.status = '已完成：${c.lastOutputPath}';
        await downloadBytes(
          bytes: result.outputBytes!,
          fileName: c.lastOutputPath!,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('已开始下载 ${c.lastOutputPath}'),
              action: SnackBarAction(
                label: '再下载',
                onPressed: () {
                  final b = c.lastOutputBytes;
                  final n = c.lastOutputPath;
                  if (b != null && n != null) {
                    downloadBytes(bytes: b, fileName: n);
                  }
                },
              ),
            ),
          );
        }
      } else {
        c.progress = null;
        c.status = result.errorMessage ?? '转换失败';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(c.status!)),
          );
        }
      }
    } catch (e) {
      c.busy = false;
      c.progress = null;
      c.status = '错误：$e';
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('转换失败：$e')),
        );
      }
    }
    c.touch();
    if (mounted) setState(() {});
  }

  Future<void> _cancel() async {
    if (!c.busy) return;
    await ref.read(ffmpegEngineProvider).cancel();
    c.busy = false;
    c.progress = null;
    c.status = '已取消';
    c.touch();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: c,
      builder: (context, _) {
        return AppScaffold(
          title: widget.title,
          subtitle: widget.subtitle,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              ConversionRail(
                inputLabel: c.info?.format ?? widget.defaultInputExt,
                outputLabel: c.outputExt,
                busy: c.busy,
                progress: c.progress,
              ),
              const SizedBox(height: 14),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('步骤 1 · 选择文件'),
                    const SizedBox(height: 10),
                    if (c.fileName == null)
                      OutlinedButton.icon(
                        onPressed: c.busy ? null : _pickFile,
                        icon: const Icon(Icons.folder_open_rounded),
                        label: const Text('选择文件'),
                      )
                    else
                      Row(
                        children: [
                          Icon(
                            Icons.insert_drive_file_outlined,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c.fileName!,
                                  style: Theme.of(context).textTheme.titleSmall,
                                ),
                                if (c.info != null)
                                  Text(
                                    c.info!.summary,
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: c.busy ? null : _pickFile,
                            child: const Text('更换'),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('步骤 2 · 参数'),
                    const SizedBox(height: 12),
                    widget.paramBuilder(context, c),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('步骤 3 · 导出'),
                    const SizedBox(height: 8),
                    Text(
                      '完成后将自动下载到浏览器默认下载目录',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    if (c.status != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Text(
                          c.status!,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    if (c.busy && c.progress != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: LinearProgressIndicator(value: c.progress),
                      ),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed:
                                c.fileBytes == null || c.busy ? null : _start,
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(c.busy ? '处理中…' : '开始转换'),
                          ),
                        ),
                        if (c.busy) ...[
                          const SizedBox(width: 10),
                          OutlinedButton(
                            onPressed: _cancel,
                            child: const Text('取消'),
                          ),
                        ],
                        if (!c.busy && c.lastOutputBytes != null) ...[
                          const SizedBox(width: 10),
                          OutlinedButton.icon(
                            onPressed: () {
                              downloadBytes(
                                bytes: c.lastOutputBytes!,
                                fileName: c.lastOutputPath ?? _outputName(),
                              );
                            },
                            icon: const Icon(Icons.download_rounded),
                            label: const Text('下载'),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class ChoiceParamRow extends StatelessWidget {
  const ChoiceParamRow({
    super.key,
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.labels,
  });

  final String label;
  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final Map<String, String>? labels;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: options.map((o) {
            return ChoiceChip(
              label: Text(labels?[o] ?? o),
              selected: o == value,
              onSelected: (_) => onChanged(o),
            );
          }).toList(),
        ),
      ],
    );
  }
}