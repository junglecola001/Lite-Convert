import 'package:flutter/material.dart';

import '../video_convert/media_task_shell.dart';

class AvExchangePage extends StatelessWidget {
  const AvExchangePage({super.key});

  @override
  Widget build(BuildContext context) {
    return MediaTaskShell(
      title: '音视频互转',
      subtitle: '抽音优先 · 音频可合成视频',
      defaultInputExt: 'mp4',
      defaultOutputExt: 'm4a',
      allowedExtensions: const [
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
      ],
      paramBuilder: (context, c) {
        final mode = c.param('mode', 'extract');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChoiceParamRow(
              label: '模式',
              value: mode,
              options: const ['extract', 'toAudio', 'toVideo'],
              labels: const {
                'extract': '提取音频',
                'toAudio': '视频转音频',
                'toVideo': '音频转视频',
              },
              onChanged: (v) {
                c.setParam('mode', v);
                c.outputExt = switch (v) {
                  'toVideo' => 'mp4',
                  'toAudio' => 'm4a',
                  _ => 'm4a',
                };
                c.touch();
              },
            ),
            const SizedBox(height: 10),
            if (mode != 'toVideo')
              ChoiceParamRow(
                label: '音频输出',
                value: c.outputExt,
                options: const ['m4a', 'aac', 'wav'],
                onChanged: (v) {
                  c.outputExt = v;
                  c.touch();
                },
              )
            else
              Text(
                '使用纯色封面 + 音频合成 mp4（H.264 / AAC）',
                style: Theme.of(context).textTheme.bodySmall,
              ),
          ],
        );
      },
      buildArgs: (c) {
        final mode = c.param('mode', 'extract');
        if (mode == 'toVideo') {
          // Color source as video track + input audio.
          return [
            '-f',
            'lavfi',
            '-i',
            'color=c=0x0F766E:s=1280x720:r=30',
            '-i',
            c.filePath ?? '',
            '-c:v',
            'libx264',
            '-tune',
            'stillimage',
            '-c:a',
            'aac',
            '-b:a',
            '192k',
            '-shortest',
            '-pix_fmt',
            'yuv420p',
            '-movflags',
            '+faststart',
          ];
        }
        final args = <String>['-i', c.filePath ?? '', '-vn'];
        if (c.outputExt == 'wav') {
          args.addAll(['-c:a', 'pcm_s16le']);
        } else {
          // re-encode for broad container compatibility (copy often fails)
          args.addAll(['-c:a', 'aac', '-b:a', '192k']);
        }
        return args;
      },
    );
  }
}