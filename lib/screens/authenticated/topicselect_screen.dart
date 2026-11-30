import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:anpi_report_flutter/repository/local/secure_storage_options.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../config/app_env.dart';
import '../../config/companies.dart';
import '../../components/server_topic_list.dart';
import '../../config/office_regions.dart';
import '../../models/profile.dart';
import '../../models/server_topic.dart';
import '../../providers/api/account_api_cache.dart';
import '../../providers/api/me_api_provider.dart';
import '../../providers/bottomnav/bottomnav_provider.dart';
import '../../repository/api/me_api_repository.dart';
import '../../repository/betterauth/session_repository.dart';

// Keys used before the region list became data driven; kept so existing switches survive the update.
const Map<String, String> _legacyStorageKeys = {
  'notice_tokyo': 'tokyoFlagStr',
  'notice_nagoya': 'nagoyaFlagStr',
  'notice_osaka': 'osakaFlagStr',
  'notice_hiroshima': 'hiroshimaFlagStr',
  'notice_okayama': 'okayamaFlagStr',
  'notice_kyushu': 'kyushuFlagStr',
  'adm_only_2025': 'admOnly2025FlagStr',
};

/// 旧キーの対応が無いトピックも `<topic>FlagStr` で端末に残す（既存と同じ規則）。
String _storageKeyForTopic(String topic) => _legacyStorageKeys[topic] ?? '${topic}FlagStr';

@RoutePage()
class TopicSelectScreen extends HookConsumerWidget {
  const TopicSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neonProfile = ref.watch(neonMoiProfileProvider);
    final Profile? profile = neonProfile.asData?.value;

    final busyTopic = useState<String?>(null);
    // サーバーの一覧。null は読み込み中、loadFailed は取得失敗（エラー表示と再読み込み）
    final serverTopics = useState<List<ServerTopic>?>(null);
    final loadFailed = useState(false);
    final reloadCount = useState(0);
    const storage = FlutterSecureStorage(aOptions: kSecureStorageAndroidOptions);
    final meApi = MeApiRepository();

    final company = AppEnv.current.flavor?.company ?? katosanshoConfig;
    final officeLocation = (profile?.userAttr['officeLocation'] as num?)?.toInt();
    final officeTopics = regionTopicsForOffice(company.companyId, officeLocation);

    useEffect(() {
      var cancelled = false;
      serverTopics.value = null;
      loadFailed.value = false;
      meApi.getTopics().then((list) {
        if (!cancelled) serverTopics.value = list;
      }).catchError((_) {
        if (!cancelled) loadFailed.value = true;
      });
      return () {
        cancelled = true;
      };
    }, [reloadCount.value]);

    useEffect(() {
      Future.microtask(() {
        ref.read(bottomNavNotifierProvider.notifier).hide();
      });
      return () {};
    }, const []);

    // サーバーの一覧で切り替える。FCM の購読もこの一覧のトピック名で行う。
    Future<void> toggleServerTopic(String topic, bool value) async {
      final current = serverTopics.value;
      if (busyTopic.value != null || current == null) return;
      busyTopic.value = topic;
      final messaging = FirebaseMessaging.instance;
      try {
        if (value) {
          await messaging.subscribeToTopic(topic);
        } else {
          await messaging.unsubscribeFromTopic(topic);
        }
        await storage.write(key: _storageKeyForTopic(topic), value: value ? 'on' : 'off');
        final selected = <String>{
          for (final t in current)
            if (t.subscribed && !t.locked && t.topic != topic) t.topic,
          if (value) topic,
        };
        final updated = await meApi.putTopics(selected);
        serverTopics.value = updated;
        invalidateAccountApiProviders(ref);

        final fcmToken = await storage.read(key: 'fcmToken');
        String udid = 'unknown';
        try {
          final deviceInfo = DeviceInfoPlugin();
          if (Platform.isAndroid) {
            final android = await deviceInfo.androidInfo;
            udid = android.id;
          } else if (Platform.isIOS) {
            final ios = await deviceInfo.iosInfo;
            udid = ios.identifierForVendor ?? 'unknown';
          }
        } catch (_) {}
        await SessionRepository().registerDevice(
          udid: udid,
          platform: Platform.isIOS ? 'ios' : 'android',
          fcmToken: fcmToken,
          topics: [
            'notice_all',
            for (final t in updated)
              if (t.subscribed && !t.locked) t.topic,
          ],
        );
      } catch (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('設定の保存に失敗しました。通信状況を確認してください。')),
          );
        }
      } finally {
        busyTopic.value = null;
      }
    }

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () async {
            if (context.mounted) {
              ref.read(bottomNavNotifierProvider.notifier).show();
              context.router.maybePop();
            }
          },
        ),
        centerTitle: true,
        title: const Text('通知受信設定'),
        backgroundColor: Colors.purple[300],
      ),
      body: ListView(
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              '地震の自動通知など、地域ごとの通知を受け取るかを選びます。全体通知は常に受け取ります。',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ),
          const ListTile(
            title: Text('全体'),
            trailing: Text('常に受信', style: TextStyle(color: Colors.black54)),
          ),
          const Divider(height: 1),
          ServerTopicList(
            topics: serverTopics.value,
            failed: loadFailed.value,
            onRetry: () => reloadCount.value++,
            onToggle: toggleServerTopic,
            officeTopics: officeTopics,
            busy: busyTopic.value != null,
          ),
        ],
      ),
    );
  }
}
