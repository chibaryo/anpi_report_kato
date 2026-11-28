import 'package:anpi_report_flutter/config/office_regions.dart';
import 'package:anpi_report_flutter/entity/topictype.dart';
import 'package:flutter_test/flutter_test.dart';

// Districts the earthquake server (wsocket/main.go prefectureToDistrict) sends to.
const earthquakeDistricts = {
  'notice_hokkaido', 'notice_tohoku', 'notice_kitakanto', 'notice_tokyo',
  'notice_hokuriku', 'notice_koshinetsu', 'notice_nagoya', 'notice_osaka',
  'notice_chugoku', 'notice_okayama', 'notice_hiroshima', 'notice_shikoku',
  'notice_kyushu',
};

void main() {
  test('every earthquake district can be selected', () {
    final selectable = selectableRegionTopics.map((t) => t.topic).toSet();
    expect(selectable, containsAll(earthquakeDistricts));
  });

  test('bitmask values are unique single bits', () {
    final bits = TopicType.values
        .where((t) => t != TopicType.undefined)
        .map((t) => t.bitMaskNum)
        .toList();
    expect(bits.toSet().length, bits.length);
    for (final b in bits) {
      expect(b & (b - 1), 0, reason: '$b is not a single bit');
    }
  });

  test('new regions avoid bits reserved by older data', () {
    final used = TopicType.values.map((t) => t.bitMaskNum).toSet();
    expect(used.contains(128), isFalse);
    expect(used.contains(512), isFalse);
  });

  test('calcSubscriptionBitmask recognises new regions', () {
    expect(calcSubscriptionBitmask('notice_hokkaido', 1024 | 2), isTrue);
    expect(calcSubscriptionBitmask('notice_shikoku', 1024), isFalse);
  });

  // ---- P5-05: K-Web の TOPIC_CATALOG と同じビット（共通の1表。確認事項 R1 の案 A）----
  test('topic -> bit は K-Web の TOPIC_CATALOG と同じ（直書き）', () {
    const expected = {
      'notice_all': 1,
      'notice_tokyo': 2,
      'notice_nagoya': 4,
      'notice_osaka': 8,
      'notice_hiroshima': 16,
      'notice_okayama': 32,
      'notice_kyushu': 64,
      'adm_only_2025': 256,
      'notice_hokkaido': 1024,
      'notice_tohoku': 2048,
      'notice_kitakanto': 4096,
      'notice_hokuriku': 8192,
      'notice_koshinetsu': 16384,
      'notice_chugoku': 32768,
      'notice_shikoku': 65536,
    };
    final actual = {
      for (final t in TopicType.values.where((t) => t != TopicType.undefined)) t.topic: t.bitMaskNum,
    };
    expect(actual, expected);
  });

  test('新しい地方は 1024 以上', () {
    const newRegions = [
      'notice_hokkaido', 'notice_tohoku', 'notice_kitakanto', 'notice_hokuriku',
      'notice_koshinetsu', 'notice_chugoku', 'notice_shikoku',
    ];
    for (final name in newRegions) {
      final t = TopicType.values.firstWhere((t) => t.topic == name);
      expect(t.bitMaskNum >= 1024, isTrue, reason: name);
    }
  });

  group('defaultSubscriptionMask（K-Web の P2-02 と同じ表）', () {
    // notice_all = 1, tokyo = 2, nagoya = 4, osaka = 8, hiroshima = 16, okayama = 32, kyushu = 64, kitakanto = 4096
    test('加藤産商', () {
      expect(defaultSubscriptionMask('katosansho', 1), 1 | 2);
      expect(defaultSubscriptionMask('katosansho', 2), 1 | 4);
      expect(defaultSubscriptionMask('katosansho', 4), 1 | 8);
      expect(defaultSubscriptionMask('katosansho', 8), 1 | 16);
      expect(defaultSubscriptionMask('katosansho', 16), 1 | 32);
      expect(defaultSubscriptionMask('katosansho', 32), 1 | 64);
    });
    test('加藤産商の西日本統括（60）は大阪・広島・岡山・九州', () {
      expect(defaultSubscriptionMask('katosansho', 60), 1 | 8 | 16 | 32 | 64);
      expect(regionTopicsForOffice('katosansho', 60),
          ['notice_osaka', 'notice_hiroshima', 'notice_okayama', 'notice_kyushu']);
    });
    test('埼光', () {
      expect(defaultSubscriptionMask('saiko', 1), 1 | 2);
      expect(defaultSubscriptionMask('saiko', 2), 1 | 4096);
    });
    test('鶴見', () {
      expect(defaultSubscriptionMask('tsurumi', 1), 1 | 4096);
      expect(defaultSubscriptionMask('tsurumi', 2), 1 | 32);
      expect(defaultSubscriptionMask('tsurumi', 4), 1 | 64);
    });
    test('他社の拠点・未設定・不明な会社は notice_all だけ', () {
      expect(defaultSubscriptionMask('saiko', 65536), 1);
      expect(defaultSubscriptionMask('saiko', 131072), 1);
      expect(defaultSubscriptionMask('tsurumi', 65536), 1);
      expect(defaultSubscriptionMask('katosansho', 0), 1);
      expect(defaultSubscriptionMask('katosansho', null), 1);
      expect(defaultSubscriptionMask('unknown', 1), 1);
    });
    test('他社の拠点のビットが混ざっても自社の拠点だけ数える', () {
      expect(defaultSubscriptionMask('saiko', 1 | 65536), 1 | 2);
    });
  });
}
