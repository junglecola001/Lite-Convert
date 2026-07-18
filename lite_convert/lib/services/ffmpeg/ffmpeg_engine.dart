import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'ffmpeg_engine_stub.dart'
    if (dart.library.html) 'ffmpeg_engine_web.dart' as impl;

class MediaInfo {
  const MediaInfo({
    required this.path,
    required this.duration,
    required this.format,
    this.width,
    this.height,
    this.bitrateKbps,
    this.bytes,
  });

  final String path;
  final Duration duration;
  final String format;
  final int? width;
  final int? height;
  final int? bitrateKbps;
  final List<int>? bytes;

  String get summary {
    final parts = <String>[format.toUpperCase()];
    if (width != null && height != null) {
      parts.add('${width}x$height');
    }
    if (duration.inMilliseconds > 0) {
      final m = duration.inMinutes;
      final s = duration.inSeconds % 60;
      parts.add(
        '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}',
      );
    }
    if (bitrateKbps != null) {
      parts.add('$bitrateKbps kbps');
    }
    if (bytes != null) {
      final mb = bytes!.length / (1024 * 1024);
      parts.add('${mb.toStringAsFixed(mb >= 10 ? 0 : 1)} MB');
    }
    return parts.join(' · ');
  }
}

class FFmpegProgress {
  const FFmpegProgress({
    required this.ratio,
    required this.elapsed,
    this.message,
  });

  final double ratio;
  final Duration elapsed;
  final String? message;
}

class FFmpegRunResult {
  const FFmpegRunResult({
    required this.success,
    required this.outputPath,
    this.cancelled = false,
    this.errorMessage,
    this.outputBytes,
    this.outputFileName,
  });

  final bool success;
  final String outputPath;
  final bool cancelled;
  final String? errorMessage;
  final List<int>? outputBytes;
  final String? outputFileName;
}

/// Browser engine via ffmpeg.wasm (`ffmpeg_bridge.js`).
abstract class FFmpegEngine {
  Future<MediaInfo> probe(String inputPath, {List<int>? bytes});

  Stream<FFmpegProgress> run({
    required List<String> args,
    required String outputPath,
    Duration? totalDuration,
    List<int>? inputBytes,
    String? inputName,
  });

  Future<void> cancel();

  Future<FFmpegRunResult> convert({
    required List<String> args,
    required String outputPath,
    Duration? totalDuration,
    List<int>? inputBytes,
    String? inputName,
    void Function(FFmpegProgress progress)? onProgress,
  });
}

final ffmpegEngineProvider = Provider<FFmpegEngine>((ref) {
  return impl.createEngine();
});