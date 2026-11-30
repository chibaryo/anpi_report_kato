import 'package:flutter_test/flutter_test.dart';
import 'package:anpi_report_flutter/repository/firebase/push_message_policy.dart';

void main() {
  test('noti_deleted は表示せず読み直す', () {
    var shown = 0, refreshed = 0;
    handleForegroundData(
      {'type': 'noti_deleted', 'notificationId': '1'},
      showable: true,
      show: () => shown++,
      refresh: () => refreshed++,
    );
    expect(shown, 0);
    expect(refreshed, 1);
  });

  test('通常の通知は読み直して表示する', () {
    var shown = 0, refreshed = 0;
    handleForegroundData(
      {'notificationId': '1'},
      showable: true,
      show: () => shown++,
      refresh: () => refreshed++,
    );
    expect(shown, 1);
    expect(refreshed, 1);
  });

  test('isNotiDeleted の判定', () {
    expect(isNotiDeleted({'type': 'noti_deleted'}), isTrue);
    expect(isNotiDeleted({'type': 'other'}), isFalse);
    expect(isNotiDeleted({}), isFalse);
  });
}
