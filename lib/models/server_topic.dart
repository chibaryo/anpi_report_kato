/// サーバー（`/api/app/me/topics`）が返す通知トピック1件。
/// 地域の一覧・ビット・購読状態はサーバーの値を正とする。
class ServerTopic {
  const ServerTopic({
    required this.topic,
    required this.displayName,
    required this.bitMaskNum,
    required this.locked,
    required this.subscribed,
  });

  final String topic;
  final String displayName;
  final int bitMaskNum;

  /// 常に受信（notice_all）。切り替えられない。
  final bool locked;
  final bool subscribed;

  /// 表示用の名前（「通知_」を除く）。
  String get label => displayName.replaceFirst('通知_', '');

  ServerTopic copyWith({bool? subscribed}) => ServerTopic(
        topic: topic,
        displayName: displayName,
        bitMaskNum: bitMaskNum,
        locked: locked,
        subscribed: subscribed ?? this.subscribed,
      );

  /// 形が不正な要素は読み飛ばす。
  static ServerTopic? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final topic = json['topic'];
    final displayName = json['displayName'];
    final bit = json['bitMaskNum'];
    if (topic is! String || topic.isEmpty || displayName is! String || bit is! num) {
      return null;
    }
    return ServerTopic(
      topic: topic,
      displayName: displayName,
      bitMaskNum: bit.toInt(),
      locked: json['locked'] == true,
      subscribed: json['subscribed'] == true,
    );
  }

  /// `{ "topics": [...] }` を読む。
  static List<ServerTopic> listFromJson(Map<String, dynamic> json) {
    final raw = json['topics'];
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (tryFromJson(item) != null) tryFromJson(item)!,
    ];
  }
}
