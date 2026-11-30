import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../repository/api/app_api_client.dart';
import '../../repository/betterauth/session_repository.dart';

class NeonOfficeLocation {
  const NeonOfficeLocation({
    required this.id,
    required this.displayName,
    required this.sortNumber,
  });

  final String id;
  final String displayName;
  final int sortNumber;
}

/// `GET /api/app/masters/branches` から支社一覧を読む（無効も含める）。
Future<List<NeonOfficeLocation>> fetchOfficeLocations(AppApiClient client) async {
  final response = await client.getJson('/api/app/masters/branches');
  final items = response['items'];
  if (items is! List) return const [];
  final result = <NeonOfficeLocation>[];
  for (final item in items) {
    if (item is! Map) continue;
    final id = item['id'];
    final name = item['name'];
    if (id is! num || name is! String || name.isEmpty) continue;
    result.add(NeonOfficeLocation(
      id: id.toInt().toString(),
      displayName: name,
      sortNumber: int.tryParse(item['sortNumber']?.toString() ?? '') ?? 0,
    ));
  }
  return result;
}

final neonOfficeLocationsProvider =
    FutureProvider.autoDispose<List<NeonOfficeLocation>>((ref) async {
  final session = await SessionRepository().readStoredSession();
  if (session == null) {
    return const [];
  }
  return fetchOfficeLocations(AppApiClient(bearerToken: session.bearerToken));
});
