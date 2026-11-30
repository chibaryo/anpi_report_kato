import 'dart:async';

import 'package:anpi_report_flutter/config/app_env.dart';
import 'package:anpi_report_flutter/providers/api/notification_refresh.dart';
import 'package:anpi_report_flutter/providers/api/notifications_api_provider.dart';
import 'package:anpi_report_flutter/repository/api/notifications_api_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

class _FakeRepo extends NotificationsApiRepository {
  _FakeRepo();
  int calls = 0;

  @override
  Future<List<Map<String, dynamic>>> listNotifications({int limit = 100, int offset = 0}) async {
    calls++;
    return [
      {
        'id': 'n$calls',
        'title': '地震のお知らせ',
        'body': '安否を回答してください',
        'answered': false,
        'payload': <String, dynamic>{},
      },
    ];
  }
}

void main() {
  setUp(() {
    AppEnv.overrideForTest(AppEnv.fromDefines(
      appEnv: 'development',
      apiBaseUrl: 'https://dev.example.com',
      companyAuthCode: 'x',
      companyId: 'katosansho',
      enableNeonDataApi: 'true',
      enableBetterAuthBridge: '',
      fcmVapidKey: 'x',
      flavor: null,
    ));
  });
  tearDown(() => AppEnv.overrideForTest(null));

  Future<void> pumpApp(WidgetTester tester, _FakeRepo repo, Stream<void> bus) {
    return tester.pumpWidget(ProviderScope(
      overrides: [notificationsApiRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        home: NotificationRefreshListener(
          stream: bus,
          child: Consumer(builder: (context, ref, _) {
            final v = ref.watch(neonNotificationsProvider);
            return Text(v.asData?.value.first['docId'] as String? ?? '-');
          }),
        ),
      ),
    ));
  }

  testWidgets('push 受信の依頼で一覧が読み直される', (tester) async {
    final repo = _FakeRepo();
    final bus = StreamController<void>.broadcast();
    await pumpApp(tester, repo, bus.stream);
    await tester.pumpAndSettle();
    expect(repo.calls, 1);
    expect(find.text('n1'), findsOneWidget);

    bus.add(null);
    await tester.pumpAndSettle();
    expect(repo.calls, 2);
    expect(find.text('n2'), findsOneWidget);
    await bus.close();
  });

  testWidgets('アプリの復帰（resumed）で一覧が読み直される', (tester) async {
    final repo = _FakeRepo();
    final bus = StreamController<void>.broadcast();
    await pumpApp(tester, repo, bus.stream);
    await tester.pumpAndSettle();
    expect(repo.calls, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(repo.calls, 2);
    await bus.close();
  });
}
