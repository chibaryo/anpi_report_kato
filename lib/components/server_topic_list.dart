import 'package:flutter/material.dart';

import '../models/server_topic.dart';

/// 通知受信設定の一覧。サーバーの一覧（`GET /api/app/me/topics`）だけを表示する。
/// 名前は常にサーバーの displayName。取得に失敗したら、エラー表示と再読み込みだけを出す。
class ServerTopicList extends StatelessWidget {
  const ServerTopicList({
    super.key,
    required this.topics,
    required this.failed,
    required this.onRetry,
    required this.onToggle,
    this.officeTopics = const [],
    this.busy = false,
  });

  /// null は読み込み中。
  final List<ServerTopic>? topics;
  final bool failed;
  final VoidCallback onRetry;
  final void Function(String topic, bool value) onToggle;
  final List<String> officeTopics;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    if (failed) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('通知の一覧を読み込めませんでした。通信状況を確認してください。'),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: const Text('再読み込み')),
          ],
        ),
      );
    }
    final list = topics;
    if (list == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return Column(
      children: [
        for (final t in list)
          if (!t.locked)
            SwitchListTile(
              title: Row(
                children: [
                  Flexible(child: Text(t.displayName)),
                  if (officeTopics.contains(t.topic))
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Chip(
                        label: Text('勤務地', style: TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                ],
              ),
              value: t.subscribed,
              onChanged: busy ? null : (value) => onToggle(t.topic, value),
            ),
      ],
    );
  }
}
