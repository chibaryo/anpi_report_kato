import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// 本番のストアIDを変えない（回帰テスト）。
// android/app/build.gradle の productFlavors（company 軸）から applicationId を文字列で取り出して比べる。
void main() {
  final gradle = File('android/app/build.gradle').readAsStringSync();

  String androidIdOf(String flavor) {
    final m = RegExp(
      '$flavor\\s*\\{[^}]*?applicationId\\s+"([^"]+)"',
      dotAll: true,
    ).firstMatch(gradle);
    expect(m, isNotNull, reason: '$flavor の applicationId が見つからない');
    return m!.group(1)!;
  }

  test('prod の applicationId は各社の今のストアID（完全一致）', () {
    expect(androidIdOf('katosansho'), 'com.katoanpireport.flutter.app');
    expect(androidIdOf('saiko'), 'com.saiko.flutter.anpi.app');
    expect(androidIdOf('tsurumi'), 'com.tsurumi.flutter.anpi.app');
  });

  test('flavor は company × env の2軸で6つ', () {
    expect(gradle, contains('flavorDimensions "company", "env"'));
    expect(RegExp(r'dimension "company"').allMatches(gradle).length, 3);
    expect(RegExp(r'dimension "env"').allMatches(gradle).length, 2);
  });

  test('dev は ".dev" を付ける。prod は何も付けない', () {
    final dev = RegExp(r'\n\s+dev\s*\{[^}]*\}').firstMatch(gradle)!.group(0)!;
    expect(dev, contains('applicationIdSuffix ".dev"'));
    final prod = RegExp(r'\n\s+prod\s*\{[^}]*\}').firstMatch(gradle)!.group(0)!;
    expect(prod, isNot(contains('applicationIdSuffix')));
  });

  test('defaultConfig に applicationId を戻さない（flavor が決める）', () {
    final dc = RegExp(r'defaultConfig\s*\{[^}]*\}').firstMatch(gradle)!.group(0)!;
    expect(dc, isNot(contains('applicationId')));
  });

  test('AndroidManifest の label は @string/app_name', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml').readAsStringSync();
    expect(manifest, contains('android:label="@string/app_name"'));
  });

  test('アプリ名は各社の名前で、dev は「【開発】」付き', () {
    expect(gradle, contains('katosansho: "加藤産商安否アプリ"'));
    expect(gradle, contains('saiko     : "埼光ゴム安否アプリ"'));
    expect(gradle, contains('tsurumi   : "鶴見化学安否アプリ"'));
    expect(gradle, contains('"【開発】" + baseName'));
  });

  test('iOS の加藤産商の bundle id を変えない', () {
    final pbx = File('ios/Runner.xcodeproj/project.pbxproj').readAsStringSync();
    expect(pbx, contains('PRODUCT_BUNDLE_IDENTIFIER = com.applpsefew.comdcsd.anpireportapp;'));
  });

  test('署名は key-<company>.properties があるときだけ（鍵はリポジトリに無い）', () {
    expect(gradle, contains('key-\${company}.properties'));
    final tracked = Process.runSync('git', ['ls-files', 'android']).stdout as String;
    expect(tracked, isNot(contains('.jks')));
    expect(tracked, isNot(contains('.keystore')));
    expect(tracked.split('\n').where((f) => RegExp(r'key.*\.properties$').hasMatch(f)), isEmpty);
  });
}
