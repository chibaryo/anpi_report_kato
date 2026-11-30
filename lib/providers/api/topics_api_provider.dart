import '../../repository/api/app_api_client.dart';

/// 管理者の送信用トピック1件（`GET /api/app/topics` の payload から読む）。
class AdminTopic {
  const AdminTopic({required this.topic, required this.displayName});

  final String topic;
  final String displayName;
}

/// 有効なトピックだけを sort_number 順に返す。形が違う行は捨てる。
Future<List<AdminTopic>> fetchAdminTopics(AppApiClient client) {
  // TODO(DV-15): 未実装
  throw UnimplementedError('DV-15');
}
