import 'package:flutter/material.dart';

import 'media_task_shell.dart';

class VideoConvertPage extends StatelessWidget {
  const VideoConvertPage({super.key});

  @override
  Widget build(BuildContext context) {
    return MediaTaskShell(
      title: '视频转换',
      subtitle: '格式互转 · 默认 mp4 + h264 + aac',
      defaultInputExt: 'mp4',
      defaultOutputExt: 'mp4',
      allowedExtensions: const ['mp4', 'mov', 'mkv', 'webm', 'avi', 'flv', 'm4v'],
      paramBuilder: (context, c) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChoiceParamRow(
              label: '输出格式',
              value: c.outputExt,
              options: const ['mp4', 'webm'],
              onChanged: (v) {
                c.outputExt = v;
                if (v == 'webm') {
                  c.setParam('vcodec', 'vp9');
                } else if (c.param('vcodec', 'h264') == 'vp9') {
                  c.setParam('vcodec', 'h264');
                }
                c.touch();
              },
            ),
            const SizedBox(height: 10),
            ChoiceParamRow(
              label: '分辨率',
              value: c.param('resolution', 'keep'),
              options: const ['keep', '720p', '1080p'],
              labels: const {'keep': '保持', '720p': '720p', '1080p': '1080p'},
              onChanged: (v) => c.setParam('resolution', v),
            ),
            const SizedBox(height: 10),
            ChoiceParamRow(
              label: '帧率',
              value: c.param('fps', 'keep'),
              options: const ['keep', '24', '30'],
              labels: const {'keep': '保持', '24': '24', '30': '30'},
              onChanged: (v) => c.setParam('fps', v),
            ),
            const SizedBox(height: 10),
            ChoiceParamRow(
              label: '视频编码',
              value: c.param(
                'vcodec',
                c.outputExt == 'webm' ? 'vp9' : 'h264',
              ),
              options: c.outputExt == 'webm'
                  ? const ['vp9']
                  : const ['h264'],
              labels: const {'h264': 'H.264', 'vp9': 'VP9'},
              onChanged: (v) => c.setParam('vcodec', v),
            ),
            const SizedBox(height: 10),
            ChoiceParamRow(
              label: '音频编码',
              value: c.param('acodec', c.outputExt == 'webm' ? 'opus' : 'aac'),
              options: c.outputExt == 'webm'
                  ? const ['opus']
                  : const ['aac', 'copy'],
              labels: const {
                'aac': 'AAC',
                'opus': 'Opus',
                'copy': '复制',
              },
              onChanged: (v) => c.setParam('acodec', v),
            ),
          ],
        );
      },
      buildArgs: (c) {
        final args = <String>['-i', c.filePath ?? ''];
        final res = c.param('resolution', 'keep');
        if (res == '720p') {
          args.addAll(['-vf', 'scale=-2:720']);
        } else if (res == '1080p') {
          args.addAll(['-vf', 'scale=-2:1080']);
        }
        final fps = c.param('fps', 'keep');
        if (fps != 'keep') {
          args.addAll(['-r', fps]);
        }
        final isWebm = c.outputExt == 'webm';
        if (isWebm) {
          args.addAll([
            '-c:v',
            'libvpx-vp9',
            '-b:v',
            '0',
            '-crf',
            '32',
            '-c:a',
            'libopus',
            '-b:a',
            '128k',
          ]);
        } else {
          // H.264 in wasm may require a GPL core; still the most useful default.
          args.addAll([
            '-c:v',
            'libx264',
            '-preset',
            'ultrafast',
            '-crf',
            '23',
          ]);
          final acodec = c.param('acodec', 'aac');
          if (acodec == 'copy') {
            args.addAll(['-c:a', 'copy']);
          } else {
            args.addAll(['-c:a', 'aac', '-b:a', '128k']);
          }
          args.addAll(['-movflags', '+faststart']);
        }
        return args;
      },
    );
  }
}