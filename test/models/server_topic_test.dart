import 'package:anpi_report_flutter/models/server_topic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('サーバーの一覧を読み、不正な要素は読み飛ばす', () {
    final list = ServerTopic.listFromJson({
      'topics': [
        {'topic': 'notice_all', 'displayName': '通知_全体', 'bitMaskNum': 1, 'locked': true, 'subscribed': true},
        {'topic': 'notice_tohoku', 'displayName': '通知_東北', 'bitMaskNum': 2048, 'locked': false, 'subscribed': false},
        {'topic': 'broken'},
        'x',
      ],
    });
    expect(list.map((t) => t.topic), ['notice_all', 'notice_tohoku']);
    expect(list[0].locked, isTrue);
    expect(list[1].bitMaskNum, 2048);
    expect(list[1].label, '東北');
    expect(list[1].copyWith(subscribed: true).subscribed, isTrue);
  });

  test('topics が無い・配列でないときは空', () {
    expect(ServerTopic.listFromJson({}), isEmpty);
    expect(ServerTopic.listFromJson({'topics': 'x'}), isEmpty);
  });
}
