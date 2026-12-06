import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/session/session_controller.dart';
import 'router.dart';
import 'theme/theme.dart';

class KaisaApp extends ConsumerStatefulWidget {
  const KaisaApp({super.key});

  @override
  ConsumerState<KaisaApp> createState() => _KaisaAppState();
}

class _KaisaAppState extends ConsumerState<KaisaApp> {
  /// Au-delà, la caisse se verrouille quand on revient dans l'app.
  static const _autoLockAfter = Duration(minutes: 2);

  late final AppLifecycleListener _lifecycle;
  DateTime? _hiddenAt;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onHide: () => _hiddenAt = DateTime.now(),
      onShow: () {
        final hiddenAt = _hiddenAt;
        _hiddenAt = null;
        if (hiddenAt != null && DateTime.now().difference(hiddenAt) > _autoLockAfter) {
          ref.read(sessionControllerProvider.notifier).lock();
        }
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Kaïsa',
      debugShowCheckedModeBanner: false,
      theme: buildKaisaTheme(),
      locale: const Locale('fr', 'SN'),
      supportedLocales: const [Locale('fr', 'SN'), Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: router,
      builder: (context, child) {
        // Les grandes tailles de police système restent lisibles sans casser
        // la mise en page des petits écrans (plafond à 130 %).
        final media = MediaQuery.of(context);
        return MediaQuery(
          data: media.copyWith(
            textScaler: media.textScaler.clamp(maxScaleFactor: 1.3),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
