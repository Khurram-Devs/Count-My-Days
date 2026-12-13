import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/still_palette.dart';
import '../core/widgets/brand.dart';
import '../core/widgets/layout.dart';
import '../features/life/life_screen.dart';
import '../features/milestones/milestones_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/today/today_screen.dart';
import '../state/providers.dart';

class AppShell extends ConsumerStatefulWidget {
  const AppShell({super.key});

  @override
  ConsumerState<AppShell> createState() => _AppShellState();
}

class _AppShellState extends ConsumerState<AppShell>
    with WidgetsBindingObserver {
  int _index = 0;
  bool _sidebarCollapsed = false;
  StreamSubscription<void>? _tapSubscription;

  static const List<_Destination> _destinations = <_Destination>[
    _Destination('Today', Icons.wb_sunny_outlined, Icons.wb_sunny),
    _Destination('Life', Icons.grid_view_outlined, Icons.grid_view),
    _Destination('Milestones', Icons.flag_outlined, Icons.flag),
    _Destination('Settings', Icons.tune_outlined, Icons.tune),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tapSubscription = ref.read(reminderServiceProvider).taps.listen((_) {
      if (mounted) {
        setState(() {
          _index = 0;
        });
      }
    });
  }

  @override
  void dispose() {
    _tapSubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(todayProvider.notifier).refresh();
      unawaited(ref.read(appDataProvider.notifier).syncForResume());
    }
  }

  void _select(int index) {
    if (_index == index) {
      return;
    }
    setState(() {
      _index = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= 1020;

    final List<Widget> pages = <Widget>[
      TodayScreen(
        onOpenMilestones: () => _select(2),
        onOpenSettings: () => _select(3),
      ),
      const LifeScreen(),
      const MilestonesScreen(),
      const SettingsScreen(),
    ];

    if (!wide) {
      return Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            children: <Widget>[
              Padding(
                padding: EdgeInsets.fromLTRB(
                  pageGutter(context),
                  14,
                  pageGutter(context),
                  6,
                ),
                child: Row(
                  children: <Widget>[
                    const BrandWordmark(size: 18),
                    const Spacer(),
                    Text(
                      'Still here. Still counting.',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: palette.muted, fontSize: 10.5),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: IndexedStack(index: _index, children: pages),
              ),
            ],
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: <Widget>[
            for (final _Destination destination in _destinations)
              NavigationDestination(
                icon: Icon(destination.icon),
                selectedIcon: Icon(destination.selectedIcon),
                label: destination.label,
              ),
          ],
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            SizedBox(
              width: _sidebarCollapsed ? 76 : 232,
              child: Padding(
                padding: _sidebarCollapsed
                    ? const EdgeInsets.fromLTRB(12, 30, 12, 24)
                    : const EdgeInsets.fromLTRB(24, 30, 18, 24),
                child: Column(
                  crossAxisAlignment: _sidebarCollapsed
                      ? CrossAxisAlignment.center
                      : CrossAxisAlignment.start,
                  children: <Widget>[
                    if (_sidebarCollapsed)
                      Column(
                        children: <Widget>[
                          const TallyMark(size: 20),
                          const SizedBox(height: 14),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _sidebarCollapsed = false;
                              });
                            },
                            tooltip: 'Expand sidebar',
                            icon: Icon(
                              Icons.chevron_right,
                              color: palette.muted,
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        children: <Widget>[
                          const BrandWordmark(size: 20),
                          const Spacer(),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                _sidebarCollapsed = true;
                              });
                            },
                            tooltip: 'Collapse sidebar',
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.chevron_left,
                              size: 18,
                              color: palette.muted,
                            ),
                          ),
                        ],
                      ),
                    if (!_sidebarCollapsed) ...<Widget>[
                      const SizedBox(height: 8),
                      Text(
                        'Still here. Still counting.',
                        style: Theme.of(context).textTheme.bodySmall
                            ?.copyWith(color: palette.muted, fontSize: 11),
                      ),
                    ],
                    SizedBox(height: _sidebarCollapsed ? 26 : 38),
                    for (
                      int index = 0;
                      index < _destinations.length;
                      index += 1
                    )
                      _SidebarItem(
                        destination: _destinations[index],
                        selected: _index == index,
                        collapsed: _sidebarCollapsed,
                        onTap: () => _select(index),
                      ),
                    const Spacer(),
                    if (!_sidebarCollapsed) ...<Widget>[
                      Hairline(),
                      const SizedBox(height: 14),
                      Text(
                        'A memento mori for ordinary days.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: palette.muted,
                          fontSize: 10.5,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            VerticalDivider(width: 1, thickness: 1, color: palette.hairline),
            Expanded(
              child: IndexedStack(index: _index, children: pages),
            ),
          ],
        ),
      ),
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.selectedIcon);

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.collapsed,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final StillPalette palette = context.still;
    final Widget item = Material(
      color: selected ? palette.emberSoft : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: collapsed ? 10 : 12,
            vertical: 11,
          ),
          child: Row(
            mainAxisAlignment: collapsed
                ? MainAxisAlignment.center
                : MainAxisAlignment.start,
            children: <Widget>[
              Icon(
                selected ? destination.selectedIcon : destination.icon,
                size: 19,
                color: selected ? palette.ember : palette.muted,
              ),
              if (!collapsed) ...<Widget>[
                const SizedBox(width: 12),
                Text(
                  destination.label,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: selected ? palette.ink : palette.muted,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: collapsed
          ? Tooltip(message: destination.label, child: item)
          : item,
    );
  }
}
