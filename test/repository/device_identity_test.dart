import 'package:flutter_test/flutter_test.dart';
import 'package:anpi_report_flutter/repository/betterauth/session_repository.dart';

void main() {
  test('端末識別は udid と platform（ios/android）の形を保つ', () async {
    final id = await currentDeviceIdentity();
    expect(id.udid, isNotEmpty);
    expect(['ios', 'android'], contains(id.platform));
  });
}
