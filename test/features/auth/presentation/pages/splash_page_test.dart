import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sim_sppg_mobile/core/routes/app_routes.dart';
import 'package:sim_sppg_mobile/features/auth/data/datasources/auth_local_data_source_impl.dart';
import 'package:sim_sppg_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:sim_sppg_mobile/features/auth/presentation/pages/splash_page.dart';
import 'package:sim_sppg_mobile/injection_container.dart' as di;

void main() {
  testWidgets(
      'SplashPage renders only BGN logo and navigates to Login when unauthenticated',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await di.sl.reset();
    await di.init();

    await tester.pumpWidget(
      MaterialApp(
        home: const SplashPage(duration: Duration(milliseconds: 100)),
        routes: {
          AppRoutes.login: (_) => const Scaffold(body: Text('LOGIN_TARGET')),
          AppRoutes.main: (_) => const Scaffold(body: Text('MAIN_TARGET')),
        },
      ),
    );

    expect(find.byType(Image), findsOneWidget);
    expect(find.byType(Text), findsNothing);

    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.text('LOGIN_TARGET'), findsOneWidget);
  });

  testWidgets('SplashPage navigates to Main when session is cached',
      (WidgetTester tester) async {
    const session = AuthSessionModel(
      personnelId: 'SPPG-RMG-014',
      fullName: 'Siti Rahmawati, A.Md.Gz',
      email: 'siti.rahmawati@sppg.go.id',
      accessToken: 'cached-token',
      rememberMe: true,
    );
    SharedPreferences.setMockInitialValues({
      AuthLocalDataSourceImpl.cachedAuthSessionKey: jsonEncode(session.toJson()),
    });
    await di.sl.reset();
    await di.init();

    await tester.pumpWidget(
      MaterialApp(
        home: const SplashPage(duration: Duration(milliseconds: 100)),
        routes: {
          AppRoutes.login: (_) => const Scaffold(body: Text('LOGIN_TARGET')),
          AppRoutes.main: (_) => const Scaffold(body: Text('MAIN_TARGET')),
        },
      ),
    );

    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();

    expect(find.text('MAIN_TARGET'), findsOneWidget);
  });
}
