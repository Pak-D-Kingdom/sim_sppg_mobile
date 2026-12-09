import 'dart:ui';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sim_sppg_mobile/core/localization/app_localizations_extension.dart';
import 'package:sim_sppg_mobile/features/cuti/main/domain/entities/cuti_tab_type.dart';
import 'package:sim_sppg_mobile/features/cuti/main/presentation/widgets/main_cuti_tab_bar_widget.dart';

void main() {
  Widget buildHarness({
    required CutiTabType initial,
    required ValueChanged<CutiTabType> onChanged,
  }) {
    var current = initial;
    return MaterialApp(
      locale: const Locale('id'),
      localizationsDelegates: AppLocalizationsConfig.localizationsDelegates,
      supportedLocales: AppLocalizationsConfig.supportedLocales,
      home: Scaffold(
        body: Center(
          child: SizedBox(
            width: 308, // 300 inner width + 8 padding -> 100px per tab
            child: StatefulBuilder(
              builder: (context, setState) => MainCutiTabBarWidget(
                currentTab: current,
                onTabSelected: (tab) {
                  setState(() => current = tab);
                  onChanged(tab);
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('switches tab on tap and on mouse horizontal drag', (
    tester,
  ) async {
    CutiTabType? selected;
    await tester.pumpWidget(
      buildHarness(
        initial: CutiTabType.cutiTahunan,
        onChanged: (tab) => selected = tab,
      ),
    );
    await tester.pumpAndSettle();

    // Tap third tab
    await tester.tap(find.text('Izin Darurat'));
    await tester.pumpAndSettle();
    expect(selected, CutiTabType.izinDarurat);

    // Drag with mouse cursor from third tab back to middle tab
    final rect = tester.getRect(find.byType(MainCutiTabBarWidget));
    final start = Offset(rect.right - 50, rect.center.dy);
    final gesture = await tester.startGesture(
      start,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(const Offset(-100, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(selected, CutiTabType.izinSakit);
  });
}
