import 'download_helper_stub.dart'
    if (dart.library.html) 'download_helper_web.dart' as impl;

/// Trigger a browser download of [bytes] as [fileName].
Future<void> downloadBytes({
  required List<int> bytes,
  required String fileName,
}) {
  return impl.downloadBytes(bytes: bytes, fileName: fileName);
}
