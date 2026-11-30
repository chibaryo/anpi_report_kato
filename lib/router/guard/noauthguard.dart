import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:anpi_report_flutter/repository/local/secure_storage_options.dart';

import '../../config/app_env.dart';
import '../../router/app_router.dart';

class NoAuthGuard extends AutoRouteGuard {
  static const _storage = FlutterSecureStorage(aOptions: kSecureStorageAndroidOptions);

  bool get _neonEnabled {
    return AppEnv.current.enableNeonDataApi;
  }

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) async {
    if (_neonEnabled) {
      final token = await _storage.read(key: 'betterAuthBearerToken');
      if (token == null || token.isEmpty) {
        resolver.next(true);
        return;
      }
      router.replaceAll([const TabsRouterRoute()]);
      resolver.next(false);
      return;
    }

    final isAuth = FirebaseAuth.instance.currentUser != null;
    if (!isAuth) {
      resolver.next(true);
    } else {
      router.replaceAll([const TabsRouterRoute()]);
      resolver.next(false);
    }
  }
}
