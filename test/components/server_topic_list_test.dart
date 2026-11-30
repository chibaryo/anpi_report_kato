import 'package:anpi_report_flutter/components/server_topic_list.dart';
import 'package:anpi_report_flutter/models/server_topic.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

ServerTopic t(String topic, String name, {bool locked = false, bool on = false}) =>
    ServerTopic(topic: topic, displayName: name, bitMaskNum: 1, locked: locked, subscribed: on);

Widget host(Widget child) => MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child)));

void main() {
  testWidgets('名前はサーバーの displayName をそのまま出し、locked は出さない', (tester) async {
    await tester.pumpWidget(host(ServerTopicList(
      topics: [
        t('notice_all', '通知_全体', locked: true, on: true),
        t('notice_tokyo', '通知_東京', on: true),
        t('adm_only_2025', '管理用テスト2025'),
        t('notice_new', '通知_新しい地域'),
      ],
      failed: false,
      onRetry: () {},
      onToggle: (_, __) {},
    )));
    expect(find.text('通知_東京'), findsOneWidget);
    expect(find.text('管理用テスト2025'), findsOneWidget);
    expect(find.text('通知_新しい地域'), findsOneWidget);
    expect(find.text('通知_全体'), findsNothing);
  });

  testWidgets('サーバーの subscribed がスイッチに出て、切り替えはトピック ID で渡る', (tester) async {
    final toggled = <String, bool>{};
    await tester.pumpWidget(host(ServerTopicList(
      topics: [t('notice_tokyo', '通知_東京', on: true), t('notice_osaka', '通知_大阪')],
      failed: false,
      onRetry: () {},
      onToggle: (topic, v) => toggled[topic] = v,
    )));
    final switches = tester.widgetList<SwitchListTile>(find.byType(SwitchListTile)).toList();
    expect(switches.map((s) => s.value), [true, false]);
    await tester.tap(find.text('通知_大阪'));
    expect(toggled, {'notice_osaka': true});
  });

  testWidgets('取得失敗ではエラーと再読み込みだけを出し、予備の一覧は出さない', (tester) async {
    var retried = 0;
    await tester.pumpWidget(host(ServerTopicList(
      topics: null,
      failed: true,
      onRetry: () => retried++,
      onToggle: (_, __) {},
    )));
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.textContaining('読み込めませんでした'), findsOneWidget);
    await tester.tap(find.text('再読み込み'));
    expect(retried, 1);
  });

  testWidgets('読み込み中は進捗表示', (tester) async {
    await tester.pumpWidget(host(ServerTopicList(
        topics: null, failed: false, onRetry: () {}, onToggle: (_, __) {})));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
