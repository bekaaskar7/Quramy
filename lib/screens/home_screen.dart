import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../services/push_service.dart';
import '../utils/context_ext.dart';
import '../utils/validators.dart';
import 'family_tab.dart';
import 'history_tab.dart';
import 'product_screen.dart';
import 'profile_tab.dart';
import 'scan_tab.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _tab = 0;

  /// Android показывает один запрос за раз: камера ждёт ответа про уведомления.
  bool _pushAsked = false;
  final _subs = <StreamSubscription<PushMessage>>[];

  @override
  void initState() {
    super.initState();
    final push = context.read<PushService>();
    _subs
      ..add(push.onForeground.listen(_showPush))
      ..add(push.onOpened.listen(_openPush));
    push.start().whenComplete(() {
      if (mounted) setState(() => _pushAsked = true);
    });
    push.initialMessage().then((m) {
      if (m != null) _openPush(m);
    });
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  void _showPush(PushMessage m) {
    if (!mounted) return;
    context.showMessage(
      [m.title, m.body].where((t) => t.isNotEmpty).join('\n'),
      action: _hasProduct(m)
          ? SnackBarAction(
              label: context.l10n.open,
              onPressed: () => _openPush(m),
            )
          : null,
    );
  }

  /// Штрихкод пришёл снаружи, поэтому проверяем его как любой ввод.
  bool _hasProduct(PushMessage m) => isBarcode(m.barcode ?? '');

  void _openPush(PushMessage m) {
    if (mounted && _hasProduct(m)) openProduct(context, m.barcode!);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      // IndexedStack хранит вкладки живыми: прокрутка и ввод не теряются.
      body: IndexedStack(
        index: _tab,
        children: [
          ScanTab(active: _pushAsked && _tab == 0),
          const FamilyTab(),
          const HistoryTab(),
          const ProfileTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          _item(Icons.qr_code_scanner, l.tabScan),
          _item(Icons.groups_outlined, l.tabFamily),
          _item(Icons.receipt_long_outlined, l.tabHistory),
          _item(Icons.person_outline, l.tabProfile),
        ],
      ),
    );
  }

  Widget _item(IconData icon, String label) => NavigationDestination(
        icon: Icon(icon),
        selectedIcon: Icon(icon, color: Theme.of(context).colorScheme.onPrimary),
        label: label,
      );
}
