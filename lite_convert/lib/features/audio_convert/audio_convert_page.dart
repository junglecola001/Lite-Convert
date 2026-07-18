import 'package:flutter/material.dart';

import '../video_convert/media_task_shell.dart';

class AudioConvertPage extends StatelessWidget {
  const AudioConvertPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MediaTaskShell(
      title: '音频转换',
      subtitle: '格式互转 · 默认 m4a + aac',
      defaultInputExt: 'mp3',
      defaultOutputExt: 'm4a',
      allowedExtensions: const [
        'mp3',
        'm4a',
        'aac',
        'wav',
        'flac',
        'ogg',
        'opus',
        'mp4',
        'mkv',
        'mov',
      ],
      paramBuilder: (context, c) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChoiceParamRow(
              label: '输出格式',
              value: c.outputExt,
              options: const ['m4a', 'aac', 'wav', 'flac'],
              onChanged: (v) {
                c.outputExt = v;
                c.touch();
              },
            ),
            const SizedBox(height: 10),
            ChoiceParamRow(
              label: '比特率',
              value: c.param('bitrate', '128'),
              options: const ['96', '128', '192', '320'],
              labels: const {
                '96': '96k',
                '128': '128k',
                '192': '192k',
                '320': '320k',
              },
              onChanged: (v) => c.setParam('bitrate', v),
            ),
            const SizedBox(height: 10),
            ChoiceParamRow(
              label: '采样率',
              value: c.param('sampleRate', 'keep'),
              options: const ['keep', '44100', '48000'],
              labels: const {
                'keep': '保持',
                '44100': '44.1k',
                '48000': '48k',
              },
              onChanged: (v) => c.setParam('sampleRate', v),
            ),
            const SizedBox(height: 10),
            ChoiceParamRow(
              label: '声道',
              value: c.param('channels', 'keep'),
              options: const ['keep', '1', '2'],
              labels: const {'keep': '保持', '1': '单声道', '2': '立体声'},
              onChanged: (v) => c.setParam('channels', v),
            ),
          ],
        );
      },
      buildArgs: (c) {
        final ext = c.outputExt;
        final args = <String>['-i', c.filePath ?? '', '-vn'];
        if (ext == 'wav') {
          args.addAll(['-c:a', 'pcm_s16le']);
        } else if (ext == 'flac') {
          args.addAll(['-c:a', 'flac']);
        } else {
          // m4a / aac — browser FFmpeg.wasm AAC encoder
          args.addAll([
            '-c:a',
            'aac',
            '-b:a',
            '${c.param('bitrate', '128')}k',
          ]);
        }
        final sr = c.param('sampleRate', 'keep');
        if (sr != 'keep') {
          args.addAll(['-ar', sr]);
        }
        final ch = c.param('channels', 'keep');
        if (ch != 'keep') {
          args.addAll(['-ac', ch]);
        }
        return args;
      },
    );
  }
}