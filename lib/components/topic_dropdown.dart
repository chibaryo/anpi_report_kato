import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../providers/api/topics_api_provider.dart';

class TopicDropdown extends ConsumerWidget {
  final String? value;
  final ValueChanged<String?> onChanged;

  const TopicDropdown({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final topicsAsync = ref.watch(adminTopicsProvider);

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: topicsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) {
          debugPrint('Error loading topics: $error');
          return const Text('トピックの読み込みに失敗しました');
        },
        data: (topics) {
          if (topics.isEmpty) {
            return const Text('選べるトピックがありません');
          }
          return DropdownButtonFormField<String>(
            value: value,
            onChanged: onChanged,
            items: [
              const DropdownMenuItem<String>(
                value: '',
                child: Text('未設定'),
              ),
              ...topics.map((topic) => DropdownMenuItem<String>(
                    value: topic.topic,
                    child: Text(topic.displayName),
                  )),
            ],
            decoration: const InputDecoration(
              labelText: '通知先トピックを選択',
              border: OutlineInputBorder(),
              contentPadding:
                  EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            ),
            validator: (value) =>
                value == null || value.isEmpty ? 'トピックを選択してください' : null,
          );
        },
      ),
    );
  }
}
