import 'package:flutter/material.dart';

import 'colors.dart';
import 'typography.dart';

ThemeData buildKaisaTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: KColors.baobab,
    brightness: Brightness.light,
  ).copyWith(
    primary: KColors.baobab,
    onPrimary: KColors.surBaobab,
    secondary: KColors.ocre,
    onSecondary: KColors.encre,
    surface: KColors.surface,
    onSurface: KColors.encre,
    error: KColors.sortie,
    outline: KColors.ligne,
  );

  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: KColors.champ),
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: KColors.sable,
    fontFamily: 'PlusJakartaSans',
    splashFactory: InkRipple.splashFactory,
    visualDensity: VisualDensity.standard,
  );

  return base.copyWith(
    textTheme: base.textTheme.apply(
      bodyColor: KColors.encre,
      displayColor: KColors.encre,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: KColors.encre,
      contentTextStyle: KText.sans(14, weight: 600, color: KColors.surface),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dividerTheme: const DividerThemeData(
      color: KColors.ligneDouce,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: KColors.surface,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: const BorderSide(color: KColors.baobab, width: 2),
      ),
      errorBorder: fieldBorder.copyWith(
        borderSide: const BorderSide(color: KColors.sortie, width: 1.5),
      ),
      hintStyle: KText.sans(15, color: KColors.placeholder),
      labelStyle: KText.sans(14, weight: 600, color: KColors.encreDouce),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: KColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      titleTextStyle: KText.titre2.copyWith(color: KColors.encre),
      contentTextStyle: KText.sans(15, color: KColors.encre, height: 1.45),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: KColors.sable,
      showDragHandle: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: KColors.baobab,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? KColors.surBaobab
            : KColors.encreDouce,
      ),
      trackColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? KColors.baobab
            : KColors.ligne,
      ),
    ),
  );
}
