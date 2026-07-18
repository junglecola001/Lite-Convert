import 'package:flutter/material.dart';

import '../video_convert/media_task_shell.dart';

class MediaCompressPage extends StatelessWidget {
  const MediaCompressPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MediaTaskShell(
      title: '音视频压缩',
      subtitle: 'CRF 档位 · 均衡默认',
      defaultInputExt: 'mp4',
      defaultOutputExt: 'mp4',
      allowedExtensions: const [
        'mp4',
        'mov',
        'mkv',
        'webm',
        'avi',
        'm4a',
        'mp3',
        'wav',
        'aac',
      ],
      paramBuilder: (context, c) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChoiceParamRow(
              label: '质量档位',
              value: c.param('preset', 'balanced'),
              options: const ['high', 'balanced', 'small'],
              labels: const {
                'high': '高质量',
                'balanced': '均衡',
                'small': '小体积',
              },
              onChanged: (v) => c.setParam('preset', v),
            ),
            const SizedBox(height: 10),
            ChoiceParamRow(
              label: '输出',
              value: c.outputExt,
              options: const ['mp4', 'm4a'],
              onChanged: (v) {
                c.outputExt = v;
                c.touch();
              },
            ),
            const SizedBox(height: 12),
            Text(
              _hint(c.param('preset', 'balanced')),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        );
      },
      buildArgs: (c) {
        final preset = c.param('preset', 'balanced');
        final crf = switch (preset) {
          'high' => '19',
          'small' => '28',
          _ => '23',
        };
        final audioBr = switch (preset) {
          'high' => '192k',
          'small' => '96k',
          _ => '128k',
        };
        final args = <String>['-i', c.filePath ?? ''];
        if (c.outputExt == 'm4a') {
          args.addAll(['-vn', '-c:a', 'aac', '-b:a', audioBr]);
        } else {
          if (preset == 'small') {
            args.addAll(['-vf', 'scale=-2:720']);
          }
          args.addAll([
            '-c:v',
            'libx264',
            '-preset',
            'medium',
            '-crf',
            crf,
            '-c:a',
            'aac',
            '-b:a',
            audioBr,
            '-movflags',
            '+faststart',
          ]);
        }
        return args;
      },
    );
  }

  String _hint(String preset) {
    return switch (preset) {
      'high' => 'CRF 19 · 音频 192k · 体积较大',
      'small' => 'CRF 28 · 可选 720p · 音频 96k · 适合社交/备份',
      _ => 'CRF 23 · 音频 128k · 日常推荐',
    };
  }
}