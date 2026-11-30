import 'package:anpi_report_flutter/router/app_router.dart';
import 'package:anpi_report_flutter/router/notification_navigation.dart';
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// 本物の画面は Provider・API に依存するため、同名ルートに軽いダミー画面を差し替える。
/// ルート構造（Tabs > AppHomeRouter > [AppHome, PostEnquete]）は app_router.dart と同じ。
class _TestRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(
          page: PageInfo(TabsRouterRoute.name, builder: (_) => const _Tabs()),
          initial: true,
          children: [
            AutoRoute(
              page: PageInfo(AppHomeRouterRoute.name,
                  builder: (_) => const AutoRouter()),
              children: [
                AutoRoute(
                  page: PageInfo(AppHomeRoute.name,
                      builder: (_) => const Text('APP_HOME')),
                  initial: true,
                ),
                AutoRoute(
                  page: PageInfo(PostEnqueteRoute.name, builder: (data) {
                    final args = data.argsAs<PostEnqueteRouteArgs>();
                    return _Enquete(id: args.notificationId);
                  }),
                ),
              ],
            ),
            AutoRoute(
              page: PageInfo(SettingsRouterRoute.name,
                  builder: (_) => const Text('SETTINGS')),
            ),
          ],
        ),
      ];
}

class _Tabs extends StatelessWidget {
  const _Tabs();
  @override
  Widget build(BuildContext context) => const AutoTabsRouter(
        routes: [AppHomeRouterRoute(), SettingsRouterRoute()],
        builder: _build,
      );
  static Widget _build(BuildContext c, Widget child) => Scaffold(body: child);
}

/// PostEnqueteScreen と同じ PopScope(canPop:false) + 戻る矢印
class _Enquete extends StatelessWidget {
  final String id;
  const _Enquete({required this.id});
  @override
  Widget build(BuildContext context) => PopScope(
        canPop: false,
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.router.pop(),
            ),
          ),
          body: Text('ENQUETE_$id'),
        ),
      );
}

void main() {
  testWidgets('通知タップ -> 回答ページ -> 戻る矢印で AppHome に戻り例外なし', (tester) async {
    final router = _TestRouter();
    await tester.pumpWidget(MaterialApp.router(routerConfig: router.config()));
    await tester.pumpAndSettle();
    expect(find.text('APP_HOME'), findsOneWidget);

    // 通知タップ相当（タブ表示中）
    navigateToPostEnquete(router, 'n1');
    await tester.pumpAndSettle();
    expect(find.text('ENQUETE_n1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('APP_HOME'), findsOneWidget);
    expect(find.text('ENQUETE_n1'), findsNothing);
  });

  testWidgets('アプリ未起動相当（最初の遷移が通知）でも AppHome が下に積まれ戻れる', (tester) async {
    final router = _TestRouter();
    await tester.pumpWidget(MaterialApp.router(
      routerConfig: router.config(
        deepLinkBuilder: (_) => DeepLink([
          TabsRouterRoute(children: [
            AppHomeRouterRoute(children: [
              const AppHomeRoute(),
              PostEnqueteRoute(notificationId: 'n2'),
            ]),
          ]),
        ]),
      ),
    ));
    await tester.pumpAndSettle();
    expect(find.text('ENQUETE_n2'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text('APP_HOME'), findsOneWidget);
  });
}
