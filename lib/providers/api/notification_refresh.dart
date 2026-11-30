import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import 'notifications_api_provider.dart';

/// push 受信・通知タップなど、Riverpod の外（シングルトンのサービス）から
/// 通知一覧の読み直しを依頼するための窓口。
class NotificationRefreshBus {
  NotificationRefreshBus._();

  static final StreamController<void> _controller =
      StreamController<void>.broadcast();

  static Stream<void> get stream => _controller.stream;

  static void request() {
    if (!_controller.isClosed) {
      _controller.add(null);
    }
  }
}

/// [NotificationRefreshBus] の依頼と、アプリの復帰（resumed）で
/// [neonNotificationsProvider] を読み直す。
class NotificationRefreshListener extends ConsumerStatefulWidget {
  const NotificationRefreshListener({
    super.key,
    required this.child,
    this.stream,
  });

  final Widget child;

  /// テスト用。省略時は [NotificationRefreshBus.stream]。
  final Stream<void>? stream;

  @override
  ConsumerState<NotificationRefreshListener> createState() =>
      _NotificationRefreshListenerState();
}

class _NotificationRefreshListenerState
    extends ConsumerState<NotificationRefreshListener>
    with WidgetsBindingObserver {
  StreamSubscription<void>? _subscription;

  void _refresh() {
    if (!mounted) return;
    ref.invalidate(neonNotificationsProvider);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _subscription =
        (widget.stream ?? NotificationRefreshBus.stream).listen((_) => _refresh());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
