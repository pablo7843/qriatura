import 'package:flutter/material.dart';

import '../core/phone.dart';
import '../ui/common.dart';
import '../ui/theme.dart';
import 'create.dart';
import 'game.dart';
import 'history.dart';
import 'scan.dart';
import 'settings.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;
  final _scan = GlobalKey<ScanTabState>();

  @override
  void initState() {
    super.initState();
    listenToPhone(() {
      if (!mounted) return;
      Navigator.popUntil(context, (route) => route.isFirst);
      // The scanner looks for what was shared as soon as it is on screen
      _tab == 0 ? _scan.currentState?.readShared() : setState(() => _tab = 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isScan = _tab == 0;
    return PopScope(
      // Going back from another tab returns to the camera instead of leaving
      canPop: isScan,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: Scaffold(
        backgroundColor: isScan ? violet : null,
        appBar: AppBar(
          backgroundColor: isScan ? violet : null,
          foregroundColor: isScan ? Colors.white : null,
          title: Text(
            [l10n.appTitle, l10n.tabHistory, l10n.tabCreate, l10n.gameTitle][_tab],
            style: isScan ? const TextStyle(color: Colors.white) : null,
          ),
          actions: [
            if (_tab == 1) const ClearHistoryButton(),
            IconButton(
              tooltip: l10n.settings,
              icon: const Icon(Icons.settings_sharp),
              onPressed: () =>
                  Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const SettingsScreen())),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: switch (_tab) { 
          0 => ScanTab(key: _scan),
          1 => const HistoryTab(),
          2 => const CreateTab(),
          _ => const GameTab(),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: [
            NavigationDestination(icon: const Icon(Icons.qr_code_scanner_sharp), label: l10n.tabScan),
            NavigationDestination(icon: const Icon(Icons.grid_view_sharp), label: l10n.tabHistory),
            NavigationDestination(icon: const Icon(Icons.add_box_sharp), label: l10n.tabCreate),
            NavigationDestination(icon: const Icon(Icons.sports_esports_sharp), label: l10n.tabGame),
          ],
        ),
      ),
    );
  }
}
