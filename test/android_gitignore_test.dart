import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// 署名情報（key-<company>.properties）を公開リポジトリに入れない（回帰テスト）。
void main() {
  test('android/.gitignore が署名の properties を除外している', () {
    final lines = File('android/.gitignore').readAsLinesSync().map((l) => l.trim()).toList();
    expect(lines, contains('key.properties'));
    expect(lines, contains('key-*.properties'));
    expect(lines, contains('**/*.keystore'));
    expect(lines, contains('**/*.jks'));
  });
}
