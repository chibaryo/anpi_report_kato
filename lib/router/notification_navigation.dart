import 'package:auto_route/auto_route.dart';

import 'app_router.dart';

/// 通知タップ時に回答ページへ遷移する。
/// 既存のタブ構造（Tabs > AppHomeRouter）を再利用し、AppHome の上に回答ページを積む。
/// ルートから直接 push すると Tabs が二重に積まれ、戻る時に Navigator キーが衝突する。
Future<void> navigateToPostEnquete(RootStackRouter router, String notificationId) {
  return router.navigate(
    TabsRouterRoute(
      children: [
        AppHomeRouterRoute(
          children: [
            AppHomeRoute(),
            PostEnqueteRoute(notificationId: notificationId),
          ],
        ),
      ],
    ),
  );
}
