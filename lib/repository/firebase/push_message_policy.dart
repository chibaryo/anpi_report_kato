/// 受信した FCM データの扱いを決める（Firebase に依存しない純粋なロジック）。
const String notiDeletedType = 'noti_deleted';

/// Web が通知を削除したときに送る、データだけのメッセージか。
bool isNotiDeleted(Map<String, dynamic> data) => data['type'] == notiDeletedType;

/// フォアグラウンド受信時の処理。
/// noti_deleted は表示せず、一覧の読み直しだけを依頼する。
/// それ以外は読み直しを依頼し、[showable] なら [show] を呼ぶ。
void handleForegroundData(
  Map<String, dynamic> data, {
  required bool showable,
  required void Function() show,
  required void Function() refresh,
}) {
  refresh();
  if (isNotiDeleted(data)) return;
  if (showable) show();
}
