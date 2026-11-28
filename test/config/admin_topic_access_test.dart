import 'package:flutter_test/flutter_test.dart';
import 'package:anpi_report_flutter/config/admin_topic_access.dart';

void main() {
  test('admin・developer だけ表示する', () {
    expect(canSeeAdminTopic('admin'), isTrue);
    expect(canSeeAdminTopic('developer'), isTrue);
  });
  test('leader・一般・未知・null・空は表示しない', () {
    for (final r in ['leader', 'user', 'Admin', '', null]) {
      expect(canSeeAdminTopic(r), isFalse, reason: 'role=[$r]');
    }
  });
}
