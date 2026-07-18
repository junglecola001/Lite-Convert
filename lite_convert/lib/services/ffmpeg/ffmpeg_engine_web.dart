import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'ffmpeg_engine.dart';

FFmpegEngine createEngine() => WebFFmpegEngine();

class WebFFmpegEngine implements FFmpegEngine {
  bool _cancel = false;
  List<int>? _lastBytes;

  bool get _bridgeReady {
    final v = globalContext.getProperty('__liteConvertFFmpeg'.toJS);
    return v != null && !v.isUndefined && !v.isNull;
  }

  @override
  Future<MediaInfo> probe(String inputPath, {List<int>? bytes}) async {
    final ext = _ext(inputPath);
    // Full ffprobe via wasm is heavy; surface format + size for the UI shell.
    return MediaInfo(
      path: inputPath,
      duration: Duration.zero,
      format: ext.isEmpty ? 'bin' : ext,
      bytes: bytes,
    );
  }

  @override
  Stream<FFmpegProgress> run({
    required List<String> args,
    required String outputPath,
    Duration? totalDuration,
    List<int>? inputBytes,
    String? inputName,
  }) {
    final controller = StreamController<FFmpegProgress>();
    final sw = Stopwatch()..start();
    _cancel = false;
    _lastBytes = null;

    () async {
      try {
        if (inputBytes == null || inputBytes.isEmpty) {
          throw StateError('请选择本地文件');
        }
        if (!_bridgeReady) {
          throw StateError('FFmpeg Web 引擎未加载，请刷新页面后重试');
        }

        final outName = outputPath.split('/').last.split('\\').last;
        final inName = inputName ?? 'input.bin';
        final virtualArgs = <String>[];
        for (var i = 0; i < args.length; i++) {
          final a = args[i];
          if (a == '-i' && i + 1 < args.length) {
            virtualArgs
              ..add('-i')
              ..add(inName);
            i++;
            continue;
          }
          if (a == outputPath || a.endsWith(outName)) {
            virtualArgs.add(outName);
            continue;
          }
          virtualArgs.add(a);
        }
        if (virtualArgs.isEmpty || virtualArgs.last != outName) {
          virtualArgs.add(outName);
        }

        controller.add(
          FFmpegProgress(ratio: 0.05, elapsed: sw.elapsed, message: '加载 FFmpeg…'),
        );

        var tick = 0;
        final timer = Timer.periodic(const Duration(milliseconds: 250), (_) {
          if (_cancel || controller.isClosed) return;
          tick++;
          final r = (0.08 + tick * 0.04).clamp(0.08, 0.92);
          controller.add(
            FFmpegProgress(ratio: r, elapsed: sw.elapsed, message: '转换中…'),
          );
        });

        final fn = globalContext.getProperty('__liteConvertFFmpeg'.toJS) as JSFunction;
        final jsArgs = <JSAny?>[
          inName.toJS,
          Uint8List.fromList(inputBytes).toJS,
          virtualArgs.map((e) => e.toJS).toList().toJS,
          outName.toJS,
        ];
        final promise = fn.callAsFunction(null, jsArgs[0], jsArgs[1], jsArgs[2], jsArgs[3]);
        if (promise == null) {
          timer.cancel();
          throw StateError('无法启动 FFmpeg');
        }

        final result = await (promise as JSPromise<JSUint8Array>).toDart;
        timer.cancel();

        if (_cancel) {
          controller.add(
            FFmpegProgress(ratio: 0, elapsed: sw.elapsed, message: '已取消'),
          );
          return;
        }

        final bytes = result.toDart;
        _lastBytes = bytes;
        controller.add(
          FFmpegProgress(ratio: 1, elapsed: sw.elapsed, message: '完成'),
        );
      } catch (e, st) {
        if (!controller.isClosed) controller.addError(e, st);
      } finally {
        await controller.close();
      }
    }();

    return controller.stream;
  }

  @override
  Future<void> cancel() async {
    _cancel = true;
    final fn = globalContext.getProperty('__liteConvertFFmpegCancel'.toJS);
    if (fn != null && !fn.isUndefined && !fn.isNull) {
      (fn as JSFunction).callAsFunction();
    }
  }

  @override
  Future<FFmpegRunResult> convert({
    required List<String> args,
    required String outputPath,
    Duration? totalDuration,
    List<int>? inputBytes,
    String? inputName,
    void Function(FFmpegProgress progress)? onProgress,
  }) async {
    _lastBytes = null;
    try {
      await for (final p in run(
        args: args,
        outputPath: outputPath,
        totalDuration: totalDuration,
        inputBytes: inputBytes,
        inputName: inputName,
      )) {
        onProgress?.call(p);
      }
      if (_cancel) {
        return FFmpegRunResult(
          success: false,
          outputPath: outputPath,
          cancelled: true,
          errorMessage: '已取消',
        );
      }
      final out = _lastBytes;
      if (out == null || out.isEmpty) {
        return FFmpegRunResult(
          success: false,
          outputPath: outputPath,
          errorMessage: '未生成输出',
        );
      }
      final name = outputPath.split('/').last.split('\\').last;
      return FFmpegRunResult(
        success: true,
        outputPath: outputPath,
        outputBytes: out,
        outputFileName: name,
      );
    } catch (e) {
      return FFmpegRunResult(
        success: false,
        outputPath: outputPath,
        cancelled: _cancel,
        errorMessage: e.toString(),
      );
    }
  }

  String _ext(String path) {
    final i = path.lastIndexOf('.');
    if (i < 0 || i == path.length - 1) return '';
    return path.substring(i + 1).toLowerCase();
  }
}