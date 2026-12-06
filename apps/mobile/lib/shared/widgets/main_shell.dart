import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';

/// Barre de navigation principale : Accueil, Opérations, Rapports, Plus.
class MainShell extends StatelessWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _tabs = [
    (label: 'Accueil', icon: Icons.home_outlined, selectedIcon: Icons.home_rounded),
    (label: 'Opérations', icon: Icons.swap_vert_rounded, selectedIcon: Icons.swap_vert_rounded),
    (label: 'Rapports', icon: Icons.bar_chart_rounded, selectedIcon: Icons.bar_chart_rounded),
    (label: 'Plus', icon: Icons.menu_rounded, selectedIcon: Icons.menu_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final current = navigationShell.currentIndex;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: Container(
        height: 68 + bottomInset,
        padding: EdgeInsets.only(bottom: bottomInset),
        decoration: const BoxDecoration(
          color: KColors.surface,
          border: Border(top: BorderSide(color: KColors.ligne)),
        ),
        child: Row(
          children: [
            for (var i = 0; i < _tabs.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == current,
                  button: true,
                  label: _tabs[i].label,
                  excludeSemantics: true,
                  child: InkWell(
                    onTap: () => navigationShell.goBranch(
                      i,
                      initialLocation: i == current,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          i == current ? _tabs[i].selectedIcon : _tabs[i].icon,
                          size: 24,
                          color: i == current ? KColors.baobab : KColors.encreDouce,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _tabs[i].label,
                          style: KText.sans(
                            11,
                            weight: i == current ? 700 : 600,
                            color: i == current ? KColors.baobab : KColors.encreDouce,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
