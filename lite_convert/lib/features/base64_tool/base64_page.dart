import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/app_widgets.dart';
import '../../services/base64_service.dart';

class Base64Page extends StatefulWidget {
  const Base64Page({super.key});

  @override
  State<Base64Page> createState() => _Base64PageState();
}

class _Base64PageState extends State<Base64Page> {
  final _input = TextEditingController();
  final _output = TextEditingController();
  final _service = Base64Service();
  bool _encode = true;
  bool _urlSafe = false;
  bool _mime = false;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    _output.dispose();
    super.dispose();
  }

  void _run() {
    setState(() => _error = null);
    try {
      final variant =
          _urlSafe ? Base64Variant.urlSafe : Base64Variant.standard;
      if (_encode) {
        _output.text = _service.encodeText(
          _input.text,
          variant: variant,
          mimeLineBreaks: _mime,
        );
      } else {
        _output.text = _service.decodeText(_input.text, variant: variant);
      }
    } catch (e) {
      setState(() => _error = '无法解码：请检查 Base64 字符与填充');
      _output.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Base64',
      subtitle: '文本加解密 · 可选 URL-safe',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('编码'), icon: Icon(Icons.lock_outline)),
                    ButtonSegment(value: false, label: Text('解码'), icon: Icon(Icons.lock_open_outlined)),
                  ],
                  selected: {_encode},
                  onSelectionChanged: (s) => setState(() => _encode = s.first),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('URL-safe'),
                  subtitle: const Text('+ / → - _'),
                  value: _urlSafe,
                  onChanged: (v) => setState(() => _urlSafe = v),
                ),
                if (_encode)
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('MIME 换行'),
                    subtitle: const Text('每 76 字符换行'),
                    value: _mime,
                    onChanged: (v) => setState(() => _mime = v),
                  ),
              ],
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
                  maxLines: 6,
                  decoration: const InputDecoration(
                    hintText: '粘贴文本…',
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: _run,
                  icon: const Icon(Icons.bolt_rounded),
                  label: Text(_encode ? '编码' : '解码'),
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
                      tooltip: '复制',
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
                const SizedBox(height: 8),
                if (_error != null)
                  Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error))
                else
                  TextField(
                    controller: _output,
                    maxLines: 6,
                    readOnly: true,
                    decoration: const InputDecoration(hintText: '结果将显示在这里'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
