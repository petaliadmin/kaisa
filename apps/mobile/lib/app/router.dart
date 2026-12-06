import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/cash_in/cash_in_screen.dart';
import '../features/cash_in/payment_request_screen.dart';
import '../features/cash_in/receipt_screen.dart';
import '../features/cash_out/cash_out_screen.dart';
import '../features/common/coming_soon_screen.dart';
import '../features/home/home_screen.dart';
import '../features/more/more_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/onboarding/intro_screen.dart';
import '../features/onboarding/otp_screen.dart';
import '../features/onboarding/phone_screen.dart';
import '../features/onboarding/pin_setup_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/onboarding/structure_setup_screen.dart';
import '../features/onboarding/structure_type_screen.dart';
import '../features/onboarding/unlock_screen.dart';
import '../features/operations/operation_detail_screen.dart';
import '../features/operations/operations_screen.dart';
import '../features/reports/reports_screen.dart';
import '../features/session/session_controller.dart';
import '../shared/widgets/main_shell.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const intro = '/intro';
  static const structureType = '/onboarding/type';
  static const phone = '/onboarding/phone';
  static const otp = '/onboarding/otp';
  static const structure = '/onboarding/structure';
  static const pin = '/onboarding/pin';
  static const unlock = '/unlock';
  static const home = '/home';
  static const operations = '/operations';
  static const reports = '/reports';
  static const more = '/more';
  static const cashIn = '/cash-in';
  static const cashOut = '/cash-out';
  static const notifications = '/notifications';

  static String payment(String requestId) => '/pay/$requestId';
  static String receipt(String operationId) => '/receipt/$operationId';
  static String operation(String operationId) => '/operation/$operationId';
  static String soon(String feature) => '/soon/$feature';
}

/// Où envoyer l'utilisateur selon l'état de la session (null = rester).
@visibleForTesting
String? sessionRedirect(SessionStage stage, String location) {
  final isOnboarding = location.startsWith('/onboarding');
  final isPublic = location == Routes.splash || location == Routes.intro || isOnboarding;

  switch (stage) {
    case SessionStage.unlocked:
      return (isPublic || location == Routes.unlock) ? Routes.home : null;
    case SessionStage.locked:
      // « Code oublié » repasse par le numéro de téléphone.
      if (location == Routes.unlock || location == Routes.splash || isOnboarding) {
        return null;
      }
      return Routes.unlock;
    case SessionStage.noAccount:
      return isPublic ? null : Routes.intro;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(sessionControllerProvider, (previous, next) {
    if (previous?.stage != next.stage) refresh.value++;
  });
  ref.onDispose(refresh.dispose);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => sessionRedirect(
      ref.read(sessionControllerProvider).stage,
      state.matchedLocation,
    ),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: Routes.intro, builder: (_, __) => const IntroScreen()),
      GoRoute(path: Routes.structureType, builder: (_, __) => const StructureTypeScreen()),
      GoRoute(path: Routes.phone, builder: (_, __) => const PhoneScreen()),
      GoRoute(path: Routes.otp, builder: (_, __) => const OtpScreen()),
      GoRoute(path: Routes.structure, builder: (_, __) => const StructureSetupScreen()),
      GoRoute(path: Routes.pin, builder: (_, __) => const PinSetupScreen()),
      GoRoute(path: Routes.unlock, builder: (_, __) => const UnlockScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => MainShell(navigationShell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.home, builder: (_, __) => const HomeScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.operations, builder: (_, __) => const OperationsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.reports, builder: (_, __) => const ReportsScreen()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: Routes.more, builder: (_, __) => const MoreScreen()),
          ]),
        ],
      ),
      GoRoute(path: Routes.cashIn, builder: (_, __) => const CashInScreen()),
      GoRoute(
        path: '/pay/:id',
        builder: (_, state) => PaymentRequestScreen(requestId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/receipt/:id',
        builder: (_, state) => ReceiptScreen(operationId: state.pathParameters['id']!),
      ),
      GoRoute(path: Routes.cashOut, builder: (_, __) => const CashOutScreen()),
      GoRoute(
        path: '/operation/:id',
        builder: (_, state) => OperationDetailScreen(operationId: state.pathParameters['id']!),
      ),
      GoRoute(path: Routes.notifications, builder: (_, __) => const NotificationsScreen()),
      GoRoute(
        path: '/soon/:feature',
        builder: (_, state) => ComingSoonScreen(feature: state.pathParameters['feature']!),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
