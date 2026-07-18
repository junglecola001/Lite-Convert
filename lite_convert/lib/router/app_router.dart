import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/audio_convert/audio_convert_page.dart';
import '../features/av_exchange/av_exchange_page.dart';
import '../features/base64_tool/base64_page.dart';
import '../features/home/home_page.dart';
import '../features/media_compress/media_compress_page.dart';
import '../features/radix_tool/radix_page.dart';
import '../features/settings/settings_page.dart';
import '../features/unicode_tool/unicode_page.dart';
import '../features/video_convert/video_convert_page.dart';
import '../features/word_count/word_count_page.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const HomePage(),
      ),
      GoRoute(
        path: '/media/video-convert',
        builder: (context, state) => const VideoConvertPage(),
      ),
      GoRoute(
        path: '/media/audio-convert',
        builder: (context, state) => const AudioConvertPage(),
      ),
      GoRoute(
        path: '/media/compress',
        builder: (context, state) => const MediaCompressPage(),
      ),
      GoRoute(
        path: '/media/av-exchange',
        builder: (context, state) => const AvExchangePage(),
      ),
      GoRoute(
        path: '/tools/base64',
        builder: (context, state) => const Base64Page(),
      ),
      GoRoute(
        path: '/tools/radix',
        builder: (context, state) => const RadixPage(),
      ),
      GoRoute(
        path: '/tools/unicode',
        builder: (context, state) => const UnicodePage(),
      ),
      GoRoute(
        path: '/tools/word-count',
        builder: (context, state) => const WordCountPage(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsPage(),
      ),
    ],
  );
});
