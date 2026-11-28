import 'dart:io';

import 'package:anpi_report_flutter/providers/firestore/profile/moiProfile_notifier.dart';
import 'package:auto_route/auto_route.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../config/admin_topic_access.dart';
import '../../config/app_env.dart';
import '../../config/companies.dart';
import '../../config/office_regions.dart';
import '../../entity/topictype.dart';
import '../../models/profile.dart';
import '../../models/server_topic.dart';
import '../../providers/api/account_api_cache.dart';
import '../../providers/api/me_api_provider.dart';
import '../../providers/bottomnav/bottomnav_provider.dart';
import '../../providers/firebaseauth/auth_provider.dart';
import '../../providers/firestore/profile/profile_notifier.dart';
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

String _storageKeyFor(TopicType t) => _legacyStorageKeys[t.topic] ?? '${t.topic}FlagStr';

String _regionLabel(TopicType t) => t.displayName.replaceFirst('通知_', '');

/// 旧キーの対応が無いトピックも `<topic>FlagStr` で端末に残す（既存と同じ規則）。
String _storageKeyForTopic(String topic) => _legacyStorageKeys[topic] ?? '${topic}FlagStr';

/// 画面に出す1行。
class _Row {
  const _Row(this.topic, this.label, this.on);
  final String topic;
  final String label;
  final bool on;
}

@RoutePage()
class TopicSelectScreen extends HookConsumerWidget {
  const TopicSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neonEnabled = SessionRepository.isNeonDataEnabled;
    final authAsyncValue = neonEnabled
        ? const AsyncValue.data(null)
        : ref.watch(authStateChangesProvider);
    final neonMe = neonEnabled ? ref.watch(neonMeProvider) : null;
    final neonProfile = neonEnabled ? ref.watch(neonMoiProfileProvider) : null;

    final moiUid = useState<String>('');
    final moiProfile = useState<Profile?>(null);
    final profileNotifier = neonEnabled
        ? null
        : ref.watch(streamProfileNotifierProvider.notifier);
    final profileAsyncValue = neonEnabled
        ? null
        : ref.watch(streamMoiProfileNotifierProvider(moiUid.value));

    final enabledTopics = useState<Set<String>>(<String>{});
    final busyTopic = useState<String?>(null);
    // Neon のときのサーバーの一覧。null は読み込み中、loadFailed は取得失敗（旧来の固定一覧に戻す）
    final serverTopics = useState<List<ServerTopic>?>(null);
    final loadFailed = useState(false);
    const storage = FlutterSecureStorage();
    final meApi = MeApiRepository();

    final company = AppEnv.current.flavor?.company ?? katosanshoConfig;
    final officeLocation = (moiProfile.value?.userAttr['officeLocation'] as num?)?.toInt();
    final officeTopics = regionTopicsForOffice(company.companyId, officeLocation);

    // 管理者用トピックは K-Web と同じく access.role が admin / developer のときだけ（jobLevel は見ない）
    final meAccess = neonMe?.asData?.value['access'];
    final isAdmin = canSeeAdminTopic(meAccess is Map ? meAccess['role']?.toString() : null);
    final visibleTopics = <TopicType>[
      ...selectableRegionTopics,
      if (isAdmin) TopicType.candidateAdmOnly2025,
    ];

    useEffect(() {
      if (!neonEnabled) return () {};
      var cancelled = false;
      meApi.getTopics().then((list) {
        if (!cancelled) serverTopics.value = list;
      }).catchError((_) {
        if (!cancelled) loadFailed.value = true;
      });
      return () {
        cancelled = true;
      };
    }, [neonEnabled]);

    useEffect(() {
      if (neonEnabled) {
        moiProfile.value = neonProfile?.asData?.value;
        final user = neonMe!.asData?.value['user'];
        if (user is Map) {
          moiUid.value = user['id']?.toString() ?? '';
        }
        return () {};
      }
      final user = authAsyncValue.asData?.value;
      if (user != null) {
        moiUid.value = user.uid;
        moiProfile.value = profileAsyncValue?.asData?.value;
      }
      return () {};
    }, [authAsyncValue, profileAsyncValue, neonEnabled, neonMe, neonProfile]);

    // Device-local flags first, so the screen is usable before the profile loads.
    useEffect(() {
      Future.microtask(() {
        ref.read(bottomNavNotifierProvider.notifier).hide();
      });

      Future<void> readFlags() async {
        final on = <String>{};
        for (final t in [...selectableRegionTopics, TopicType.candidateAdmOnly2025]) {
          if (await storage.read(key: _storageKeyFor(t)) == 'on') on.add(t.topic);
        }
        enabledTopics.value = on;
      }

      readFlags();
      return () {};
    }, const []);

    // The account's bitmask wins once known: it also reflects changes made from the web.
    final subscription = (moiProfile.value?.userAttr['subscription'] as num?)?.toInt();
    useEffect(() {
      if (subscription == null) return () {};
      enabledTopics.value = {
        for (final t in [...selectableRegionTopics, TopicType.candidateAdmOnly2025])
          if ((subscription & t.bitMaskNum) != 0) t.topic,
      };
      return () {};
    }, [subscription]);

    Future<void> persistSubscription(Set<String> topics, TopicType changed, bool enabled) async {
      final current = (moiProfile.value?.userAttr['subscription'] as num?)?.toInt() ?? 0;
      final next = enabled ? (current | changed.bitMaskNum) : (current & ~changed.bitMaskNum);
      if (neonEnabled) {
        final response = await meApi.patchProfile(
          userAttr: {'subscription': next},
        );
        final user = response['user'];
        if (user is Map) {
          final attr = user['user_attr'];
          moiProfile.value = Profile(
            uid: user['id']?.toString() ?? moiUid.value,
            userAttr: attr is Map
                ? Map<String, dynamic>.from(attr)
                : <String, dynamic>{'subscription': next},
          );
        } else {
          moiProfile.value = Profile(
            uid: moiUid.value,
            userAttr: {
              ...(moiProfile.value?.userAttr ?? {}),
              'subscription': next,
            },
          );
        }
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
          topics: ['notice_all', ...topics],
        );
        return;
      }

      await profileNotifier!.updateProfileByUid(moiUid.value, {
        'updatedAt': DateTime.now(),
        'userAttr': {'subscription': next},
      });
      moiProfile.value = Profile(
        uid: moiUid.value,
        userAttr: {
          ...(moiProfile.value?.userAttr ?? {}),
          'subscription': next,
        },
      );
    }

    // サーバーの一覧で切り替える（Neon）。FCM の購読もこの一覧のトピック名で行う。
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
        serverTopics.value = await meApi.putTopics(selected);
        invalidateAccountApiProviders(ref);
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

    Future<void> toggleTopic(TopicType t, bool value) async {
      if (busyTopic.value != null) return;
      busyTopic.value = t.topic;
      final messaging = FirebaseMessaging.instance;
      final next = {...enabledTopics.value};
      try {
        if (value) {
          await messaging.subscribeToTopic(t.topic);
          next.add(t.topic);
        } else {
          await messaging.unsubscribeFromTopic(t.topic);
          next.remove(t.topic);
        }
        await storage.write(key: _storageKeyFor(t), value: value ? 'on' : 'off');
        enabledTopics.value = next;
        await persistSubscription(next, t, value);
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

    final useServerList = neonEnabled && !loadFailed.value;
    final loadingServerList = useServerList && serverTopics.value == null;
    final rows = <_Row>[
      if (useServerList)
        for (final t in serverTopics.value ?? const <ServerTopic>[])
          if (!t.locked) _Row(t.topic, t.label, t.subscribed)
      else
        for (final t in visibleTopics)
          _Row(t.topic, _regionLabel(t), enabledTopics.value.contains(t.topic)),
    ];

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
          if (loadingServerList)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          for (final r in rows)
            SwitchListTile(
              title: Row(
                children: [
                  Flexible(child: Text(r.label)),
                  if (officeTopics.contains(r.topic))
                    const Padding(
                      padding: EdgeInsets.only(left: 8),
                      child: Chip(
                        label: Text('勤務地', style: TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                ],
              ),
              value: r.on,
              onChanged: busyTopic.value == null
                  ? (value) {
                      if (useServerList) {
                        toggleServerTopic(r.topic, value);
                      } else {
                        final t = visibleTopics.firstWhere((x) => x.topic == r.topic);
                        toggleTopic(t, value);
                      }
                    }
                  : null,
            ),
        ],
      ),
    );
  }
}
