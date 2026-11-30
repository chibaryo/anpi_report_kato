import 'package:anpi_report_flutter/repository/local/secure_storage_options.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 上書きインストールで 9 系の保存値を読み続けるための設定を固定する。
  test('Android の保存設定は旧方式からの移行を有効にし、控えを作る', () {
    final m = kSecureStorageAndroidOptions.toMap();
    expect(m['migrateOnAlgorithmChange'], 'true');
    expect(m['migrateWithBackup'], 'true');
    expect(m['resetOnError'], 'true');
    expect(m['storageCipherAlgorithm'], 'AES_GCM_NoPadding');
    expect(m['keyCipherAlgorithm'], 'RSA_ECB_OAEPwithSHA_256andMGF1Padding');
    expect(m['sharedPreferencesName'], isIn([null, '']));
    expect(m['storageNamespace'], isIn([null, '']));
  });

  test('FlutterSecureStorage に渡せる', () {
    const s = FlutterSecureStorage(aOptions: kSecureStorageAndroidOptions);
    expect(s.aOptions, same(kSecureStorageAndroidOptions));
  });
}
