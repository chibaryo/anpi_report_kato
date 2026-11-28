/// 勤務地（officeLocation のビット）→ 地方のトピック。会社ごとの差（確認事項 R2 の推奨案 A）。
/// 表は K-Web の `src/config/office-regions.ts` と同じ。変えるときは両方を変える。
///
/// - 他社の拠点（【加藤産商】など）は対応なし。
/// - 鶴見の鹿島工場は茨城（北関東）と仮定（佐賀の鹿島なら kyushu に直す。確認事項 R2）。
library;

import '../entity/topictype.dart';

/// 常に購読するトピック（K-Web の `ALWAYS_ON_TOPIC`）。
const String kAlwaysOnTopic = 'notice_all';

const Map<String, Map<int, String>> kOfficeRegionTable = {
  'katosansho': {
    1: 'notice_tokyo',
    2: 'notice_nagoya',
    4: 'notice_osaka',
    8: 'notice_hiroshima',
    16: 'notice_okayama',
    32: 'notice_kyushu',
  },
  'saiko': {
    1: 'notice_tokyo', // 栗橋工場（埼玉）
    2: 'notice_kitakanto', // 嬬恋工場（群馬）
  },
  'tsurumi': {
    1: 'notice_kitakanto', // 鹿島工場（茨城と仮定）
    2: 'notice_okayama',
    4: 'notice_kyushu',
  },
};

int _bitOf(String topic) {
  for (final t in TopicType.values) {
    if (t != TopicType.undefined && t.topic == topic) {
      return t.bitMaskNum;
    }
  }
  return 0;
}

/// officeLocation はビットの和。ビットの小さい順に、重複を除いて集める。
/// 会社が不明・officeLocation が null のときは空。
List<String> regionTopicsForOffice(String companyId, int? officeLocation) {
  final table = kOfficeRegionTable[companyId];
  if (table == null || officeLocation == null) {
    return const [];
  }
  final bits = table.keys.toList()..sort();
  final topics = <String>[];
  for (final bit in bits) {
    final topic = table[bit]!;
    if ((officeLocation & bit) == bit && !topics.contains(topic)) {
      topics.add(topic);
    }
  }
  return topics;
}

/// 新しい利用者の購読の既定値: notice_all ＋ 勤務地の地方。
int defaultSubscriptionMask(String companyId, int? officeLocation) {
  var mask = _bitOf(kAlwaysOnTopic);
  for (final topic in regionTopicsForOffice(companyId, officeLocation)) {
    mask |= _bitOf(topic);
  }
  return mask;
}
