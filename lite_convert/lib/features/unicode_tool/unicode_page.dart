import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/app_widgets.dart';
import '../../services/unicode_service.dart';

class UnicodePage extends StatefulWidget {
  const UnicodePage({super.key});

  @override
  State<UnicodePage> createState() => _UnicodePageState();
}

class _UnicodePageState extends State<UnicodePage> {
  final _input = TextEditingController();
  final _output = TextEditingController();
  final _service = UnicodeService();
  bool _charToCode = true;
  String _utf8Hex = '';

  @override
  void dispose() {
    _input.dispose();
    _output.dispose();
    super.dispose();
  }

  void _run() {
    setState(() {
      if (_charToCode) {
        _output.text = _service.charsToCodePoints(_input.text);
        _utf8Hex = _service.utf8BytesHex(_input.text);
      } else {
        _output.text = _service.codePointsToChars(_input.text);
        _utf8Hex = _service.utf8BytesHex(_output.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Unicode',
      subtitle: '字符 ↔ 码点 · rune 级',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SurfaceCard(
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('字符 → 码点')),
                ButtonSegment(value: false, label: Text('码点 → 字符')),
              ],
              selected: {_charToCode},
              onSelectionChanged: (s) {
                setState(() => _charToCode = s.first);
                _run();
              },
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('输入'),
                const SizedBox(height: 8),
                TextField(
                  controller: _input,
                  maxLines: 5,
                  onChanged: (_) => _run(),
                  decoration: InputDecoration(
                    hintText: _charToCode ? '输入字符，如：你 🚀' : 'U+4F60 或 \\u4F60',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(child: SectionLabel('输出')),
                    IconButton(
                      onPressed: _output.text.isEmpty
                          ? null
                          : () async {
                              await Clipboard.setData(
                                ClipboardData(text: _output.text),
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('已复制')),
                                );
                              }
                            },
                      icon: const Icon(Icons.copy_rounded, size: 20),
                    ),
                  ],
                ),
                TextField(
                  controller: _output,
                  maxLines: 6,
                  readOnly: true,
                  decoration: const InputDecoration(hintText: '结果'),
                ),
                if (_utf8Hex.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const SectionLabel('UTF-8 字节'),
                  const SizedBox(height: 6),
                  SelectableText(
                    _utf8Hex,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontFamily: 'monospace',
                        ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
