import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// 3社の本番 Firebase プロジェクト ID（dev の見本に入っていてはいけない）。
const _prodProjectIds = {'anpi-report-2024', 'saiko-anpi-44af1', 'tsurumi-anpi'};

void main() {
  for (final company in ['katosansho', 'saiko', 'tsurumi']) {
    test('${company}Dev.json.example に dev の Firebase キーがあり、本番 ID でない', () {
      final json = jsonDecode(File('config/${company}Dev.json.example').readAsStringSync())
          as Map<String, dynamic>;
      for (final key in [
        'FIREBASE_PROJECT_ID',
        'FIREBASE_ANDROID_API_KEY',
        'FIREBASE_ANDROID_APP_ID',
        'FIREBASE_MESSAGING_SENDER_ID',
      ]) {
        expect(json[key], isA<String>(), reason: key);
        expect((json[key] as String).isNotEmpty, isTrue, reason: key);
      }
      expect(_prodProjectIds, isNot(contains(json['FIREBASE_PROJECT_ID'])));
      expect(json['APP_ENV'], 'development');
    });
  }
}
