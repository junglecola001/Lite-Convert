import 'package:flutter/material.dart';

import '../../core/widgets/app_widgets.dart';
import '../../services/word_count_service.dart';

class WordCountPage extends StatefulWidget {
  const WordCountPage({super.key});

  @override
  State<WordCountPage> createState() => _WordCountPageState();
}

class _WordCountPageState extends State<WordCountPage> {
  final _input = TextEditingController();
  final _service = WordCountService();
  late WordCountResult _result = _service.count('');

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    setState(() => _result = _service.count(value));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final stats = <(String, String, Color)>[
      ('字符', '${_result.totalChars}', scheme.primary),
      ('非空白', '${_result.nonWhitespaceChars}', scheme.secondary),
      ('中日韩', '${_result.cjkChars}', scheme.tertiary),
      ('英文词', '${_result.englishWords}', scheme.primary),
      ('标点', '${_result.punctuation}', scheme.onSurfaceVariant),
      ('行数', '${_result.lines}', scheme.secondary),
      ('段落', '${_result.paragraphs}', scheme.tertiary),
      ('UTF-8', '${_result.utf8Bytes} B', scheme.primary),
    ];

    return AppScaffold(
      title: '字数统计',
      subtitle: '中文友好 · 输入即时更新',
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SurfaceCard(
            child: TextField(
              controller: _input,
              maxLines: 10,
              onChanged: _onChanged,
              decoration: const InputDecoration(
                hintText: '粘贴或输入文本…\nHello World\n你好，世界',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
              ),
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.7,
            ),
            itemBuilder: (context, i) {
              final s = stats[i];
              return SurfaceCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(s.$1, style: Theme.of(context).textTheme.labelMedium),
                    const Spacer(),
                    Text(
                      s.$2,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            color: s.$3,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

