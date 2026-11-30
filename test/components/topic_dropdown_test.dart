import 'package:anpi_report_flutter/components/topic_dropdown.dart';
import 'package:anpi_report_flutter/providers/api/topics_api_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

void main() {
  testWidgets('送り先の選択肢はサーバーの一覧（notice_all・adm_* を含む）から作る', (tester) async {
    String? picked;
    await tester.pumpWidget(ProviderScope(
      overrides: [
        adminTopicsProvider.overrideWith((ref) async => const [
              AdminTopic(topic: 'notice_all', displayName: '通知_全体'),
              AdminTopic(topic: 'adm_only_2025', displayName: '管理用テスト2025'),
              AdminTopic(topic: 'notice_new', displayName: '通知_新しい地域'),
            ]),
      ],
      child: MaterialApp(
        home: Scaffold(body: TopicDropdown(value: '', onChanged: (v) => picked = v)),
      ),
    ));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    expect(find.text('通知_全体').hitTestable(), findsOneWidget);
    expect(find.text('管理用テスト2025').hitTestable(), findsOneWidget);
    expect(find.text('通知_新しい地域').hitTestable(), findsOneWidget);
    // アプリ内の固定一覧にしかない名前は出ない
    expect(find.text('通知_九州'), findsNothing);
    await tester.tap(find.text('通知_全体').hitTestable());
    await tester.pumpAndSettle();
    expect(picked, 'notice_all');
  });
}
