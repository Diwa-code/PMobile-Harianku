import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:pmobile_harianku/auth/supabase_auth_gate.dart';
import 'package:pmobile_harianku/component/navigation/navigation.dart';
import 'package:pmobile_harianku/config/supabase_config.dart';
import 'package:pmobile_harianku/pages/add_transaction_page.dart';
import 'package:pmobile_harianku/pages/budget_page.dart';
import 'package:pmobile_harianku/pages/cashflow_page.dart';
import 'package:pmobile_harianku/pages/dashboard_page.dart';
import 'package:pmobile_harianku/pages/history_page.dart';
import 'package:pmobile_harianku/pages/supabase_setup_page.dart';
import 'package:pmobile_harianku/providers/finance_provider.dart';
import 'package:pmobile_harianku/services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  var supabaseReady = false;
  if (SupabaseConfig.isConfigured) {
    try {
      await Supabase.initialize(
        url: SupabaseConfig.url,
        publishableKey: SupabaseConfig.publishableKey,
      );
      supabaseReady = true;
    } catch (_) {
      // Keep the app usable enough to show setup guidance without logging keys.
    }
  }

  runApp(MyApp(supabaseReady: supabaseReady));
}

class MyApp extends StatelessWidget {
  const MyApp({this.supabaseReady = false, super.key});

  final bool supabaseReady;

  static const _primary = Color(0xFF253B80);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Harianku',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: _primary),
        scaffoldBackgroundColor: const Color(0xFFF8F9FC),
        useMaterial3: true,
      ),
      home: !SupabaseConfig.isConfigured || !supabaseReady
          ? SupabaseSetupPage(initializationFailed: SupabaseConfig.isConfigured)
          : SupabaseAuthGate(
              authenticatedBuilder: (user) =>
                  _AuthenticatedApp(userId: user.id),
            ),
    );
  }
}

class _AuthenticatedApp extends StatelessWidget {
  const _AuthenticatedApp({required this.userId});

  final String userId;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      key: ValueKey(userId),
      create: (_) => FinanceProvider(
        supabaseService: SupabaseService(Supabase.instance.client),
      )..loadInitialData(),
      child: const _NavigationHost(),
    );
  }
}

class _NavigationHost extends StatefulWidget {
  const _NavigationHost();

  @override
  State<_NavigationHost> createState() => _NavigationHostState();
}

class _NavigationHostState extends State<_NavigationHost> {
  HariankuDestination _selectedDestination = HariankuDestination.beranda;

  void _openAddTransaction() {
    final financeProvider = context.read<FinanceProvider>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: financeProvider,
          child: const AddTransactionPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: switch (_selectedDestination) {
        HariankuDestination.beranda => DashboardPage(
          onNavigateTab: (destination) {
            setState(() {
              _selectedDestination = destination;
            });
          },
          onAddTransaction: _openAddTransaction,
        ),
        HariankuDestination.riwayat => const HistoryPage(),
        HariankuDestination.cashflow => const CashflowPage(),
        HariankuDestination.budget => const BudgetPage(),
      },
      bottomNavigationBar: HariankuBottomNavigationBar(
        selectedDestination: _selectedDestination,
        onDestinationSelected: (destination) {
          setState(() {
            _selectedDestination = destination;
          });
        },
        onAddTransaction: _openAddTransaction,
      ),
    );
  }
}
