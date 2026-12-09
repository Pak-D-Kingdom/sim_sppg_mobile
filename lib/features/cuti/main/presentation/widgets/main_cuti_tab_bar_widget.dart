import 'package:material_ui/material_ui.dart';
import '../../../../../core/localization/app_localizations_extension.dart';
import '../../../../../core/widgets/liquid_glass_segmented_control.dart';
import '../../domain/entities/cuti_tab_type.dart';

class MainCutiTabBarWidget extends StatelessWidget {
  final CutiTabType currentTab;
  final ValueChanged<CutiTabType> onTabSelected;

  const MainCutiTabBarWidget({
    super.key,
    required this.currentTab,
    required this.onTabSelected,
  });

  String _localizedLabel(CutiTabType tab, AppLocalizations l10n) {
    switch (tab) {
      case CutiTabType.cutiTahunan:
        return l10n.annualLeave;
      case CutiTabType.izinSakit:
        return l10n.sickLeave;
      case CutiTabType.izinDarurat:
        return l10n.emergencyLeave;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return LiquidGlassSegmentedControl<CutiTabType>(
      values: CutiTabType.values,
      currentValue: currentTab,
      labelBuilder: (tab) => _localizedLabel(tab, l10n),
      onChanged: onTabSelected,
    );
  }
}
