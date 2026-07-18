import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/widgets/app_widgets.dart';
import '../../services/radix_service.dart';

class RadixPage extends StatefulWidget {
  const RadixPage({super.key});

  @override
  State<RadixPage> createState() => _RadixPageState();
}

class _RadixPageState extends State<RadixPage> {
  final _input = TextEditingController();
  final _service = RadixService();
  int _from = 10;
  Map<int, String> _results = {2: '', 8: '', 10: '', 16: ''};
  bool _valid = true;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _recompute() {
    final text = _input.text;
    final valid = _service.isValid(text, _from);
    setState(() {
      _valid = valid;
      if (!valid) {
        _results = {2: '', 8: '', 10: '', 16: ''};
        return;
      }
      try {
        _results = _service.convertAll(input: text, fromRadix: _from);
      } catch (_) {
        _valid = false;
        _results = {2: '', 8: '', 10: '', 16: ''};
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: '进制转换',
      subtitle: '2 / 8 / 10 / 16 · BigInt',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SurfaceCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionLabel('输入进制'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [2, 8, 10, 16].map((r) {
                    return ChoiceChip(
                      label: Text('$r 进制'),
                      selected: _from == r,
                      onSelected: (_) {
                        setState(() => _from = r);
                        _recompute();
                      },
                    );
                  }).toList(),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _input,
                  onChanged: (_) => _recompute(),
                  decoration: InputDecoration(
                    hintText: '输入数字…',
                    errorText: _valid ? null : '含有非法字符',
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f\s_]')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...[2, 8, 10, 16].map((r) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SurfaceCard(
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$r',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SelectableText(
                        _results[r]?.isEmpty ?? true ? '—' : _results[r]!,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontFamily: 'monospace',
                            ),
                      ),
                    ),
                    IconButton(
                      tooltip: '复制',
                      onPressed: (_results[r]?.isEmpty ?? true)
                          ? null
                          : () async {
                              await Clipboard.setData(
                                ClipboardData(text: _results[r]!),
                              );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('已复制')),
                                );
                              }
                            },
                      icon: const Icon(Icons.copy_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

