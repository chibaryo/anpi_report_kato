import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../repository/api/app_api_client.dart';
import '../../repository/betterauth/session_repository.dart';

/// 管理者の送信用トピック1件（`GET /api/app/topics` の payload から読む）。
class AdminTopic {
  const AdminTopic({required this.topic, required this.displayName});

  final String topic;
  final String displayName;
}

/// 有効なトピックだけを sort_number 順に返す。形が違う行は捨てる。
Future<List<AdminTopic>> fetchAdminTopics(AppApiClient client) async {
  final response = await client.getJson('/api/app/topics');
  final raw = response['topics'];
  if (raw is! List) return const [];
  final rows = <({int sort, AdminTopic topic})>[];
  for (final item in raw) {
    if (item is! Map) continue;
    final payload = item['payload'];
    final sort = item['sort_number'];
    if (payload is! Map || sort is! num) continue;
    final topic = payload['topic'];
    final displayName = payload['displayName'];
    if (topic is! String || topic.isEmpty || displayName is! String) continue;
    if (payload['isActive'] == false) continue;
    rows.add((sort: sort.toInt(), topic: AdminTopic(topic: topic, displayName: displayName)));
  }
  rows.sort((a, b) => a.sort.compareTo(b.sort));
  return [for (final r in rows) r.topic];
}

/// 送信ダイアログ用。セッションが無ければ空。
final adminTopicsProvider = FutureProvider.autoDispose<List<AdminTopic>>((ref) async {
  final session = await SessionRepository().readStoredSession();
  if (session == null) return const [];
  return fetchAdminTopics(AppApiClient(bearerToken: session.bearerToken));
});
