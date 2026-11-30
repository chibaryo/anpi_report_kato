import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../config/app_env.dart';
import '../providers/api/office_location_api_provider.dart';

/// 支社名の表示。`givenSortNumber`（userAttr.officeLocation）をマスタの id で引く。
/// 取れないときは CompanyConfig の拠点ラベル、それも無ければ「未設定」。
class OfficeLocationText extends ConsumerWidget {
  final int? value;
  final ValueChanged<int?> onChanged;
  final int? givenSortNumber;

  const OfficeLocationText({
    super.key,
    required this.value,
    required this.onChanged,
    this.givenSortNumber,
  });

  String _fallbackLabel(int code) {
    final company = AppEnv.current.flavor?.company;
    if (company == null) return '未設定';
    for (final item in company.officeLocations) {
      if (item.value == code) return item.label;
    }
    return '未設定';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final code = givenSortNumber;
    if (code == null || code == 0) return const Text('未設定');

    final locations = ref.watch(neonOfficeLocationsProvider);
    return locations.when(
      loading: () => const SizedBox(
        width: 16,
        height: 16,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      error: (_, __) => Text(_fallbackLabel(code)),
      data: (items) {
        for (final item in items) {
          if (item.id == code.toString()) return Text(item.displayName);
        }
        return Text(_fallbackLabel(code));
      },
    );
  }
}
