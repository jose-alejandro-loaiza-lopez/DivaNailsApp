import 'dart:ui' show AppExitResponse, PlatformDispatcher;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'application/app_container.dart';
import 'l10n/generated/app_localizations.dart';
import 'screens/services_screen.dart';
import 'screens/appointments/appointments_screen.dart';
import 'screens/expenses/expenses_screen.dart';
import 'screens/income/business_income_screen.dart';
import 'screens/manicurists_screen.dart';
import 'screens/clients_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/settings_screen.dart';
import 'services/app_data.dart';
import 'services/export_settings_service.dart';
import 'services/locale_service.dart';
import 'services/navigation_settings_service.dart';
import 'services/pin_settings_service.dart';
import 'services/theme_service.dart';
import 'services/unsaved_changes_guard.dart';
import 'services/window_title_bar_service.dart';
import 'utils/app_logger.dart';
import 'utils/error_handler.dart';
import 'widgets/pin_dialogs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    AppLogger.instance.log('flutter', details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    AppLogger.instance.log('platform', error, stack);
    return false;
  };
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;
  Intl.defaultLocale = 'es';
  await initializeDateFormatting('es');
  await ThemeService.instance.load();
  await ExportSettingsService.instance.load();
  await LocaleService.instance.load();
  await NavigationSettingsService.instance.load();
  await PinSettingsService.instance.load();
  runApp(const DivaNailsApp());
}

class DivaNailsApp extends StatefulWidget {
  const DivaNailsApp({super.key});

  @override
  State<DivaNailsApp> createState() => _DivaNailsAppState();
}

class _DivaNailsAppState extends State<DivaNailsApp> {
  @override
  void initState() {
    super.initState();
    ThemeService.instance.addListener(_onThemeChanged);
    LocaleService.instance.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    ThemeService.instance.removeListener(_onThemeChanged);
    LocaleService.instance.removeListener(_onThemeChanged);
    super.dispose();
  }

  void _onThemeChanged() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final theme = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: ThemeService.instance.seedColor,
        brightness: ThemeService.instance.brightness,
      ),
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        toolbarHeight: 42,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 58,
        indicatorColor: ThemeService.instance.seedColor.withValues(alpha: 0.15),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
        elevation: 2,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: ThemeService.instance.brightness == Brightness.dark
                ? Colors.white10
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        elevation: 8,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: const OutlineInputBorder(),
        filled: false,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
    WindowTitleBarService.instance.apply(ThemeService.instance.seedColor);
    return MaterialApp(
      title: 'Diva Nails',
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      locale: LocaleService.instance.locale,
      supportedLocales: const [Locale('es'), Locale('en')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      scaffoldMessengerKey: ErrorHandler.scaffoldMessengerKey,
      theme: theme,
      home: const _SplashScreen(),
    );
  }
}

class _SplashScreen extends StatefulWidget {
  const _SplashScreen();
  @override
  State<_SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<_SplashScreen> {
  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final container = AppContainer.instance;
    await container.initialize();
    await container.backup.backupIfNewDay();
    if (mounted) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const MainScreen()));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.spa, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 24),
            const Text(
              'Diva Nails',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            const CircularProgressIndicator(),
          ],
        ),
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  final AppContainer? container;
  final AppData? appData;

  const MainScreen({super.key, this.container, this.appData});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late final AppContainer _container;
  late final AppData _appData;
  late final AppLifecycleListener _lifecycle;
  late final NavigationSettingsService _navSettings;
  final _guard = UnsavedChangesGuard.instance;

  @override
  void initState() {
    super.initState();
    _container = widget.container ?? AppContainer.instance;
    _appData = widget.appData ?? AppData.instance;
    _navSettings = NavigationSettingsService.instance;
    _appData.addListener(_onAppDataChanged);
    _navSettings.addListener(_onNavigationSettingsChanged);
    _lifecycle = AppLifecycleListener(onExitRequested: _onExitRequested);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_container.backup.lastFailureMessage != null) {
        ErrorHandler.showMessage(
          'Falló la copia de seguridad. Revisa Ajustes > Copias de seguridad.',
          isError: true,
        );
      }
    });
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _appData.removeListener(_onAppDataChanged);
    _navSettings.removeListener(_onNavigationSettingsChanged);
    super.dispose();
  }

  void _onNavigationSettingsChanged() {
    if (mounted) setState(() {});
  }

  Future<AppExitResponse> _onExitRequested() async {
    if (!_guard.hasUnsavedChanges || !mounted) {
      return AppExitResponse.exit;
    }
    final leave = await _confirmDiscardChanges();
    return leave == true ? AppExitResponse.exit : AppExitResponse.cancel;
  }

  Future<bool?> _confirmDiscardChanges() {
    final l10n = AppLocalizations.of(context);
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.unsavedChangesTitle),
        content: Text(l10n.unsavedChangesContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDiscard),
          ),
        ],
      ),
    );
  }

  Future<void> _selectTab(int index) => _requestTab(index);

  Future<void> _requestTab(int index) async {
    if (index == _currentIndex) return;
    if (_guard.hasUnsavedChanges) {
      final leave = await _confirmDiscardChanges();
      if (leave != true || !mounted) return;
    }
    final allowed = await _confirmTabAccess(index);
    if (!allowed || !mounted) return;
    setState(() => _currentIndex = index);
  }

  Future<bool> _confirmTabAccess(int index) async {
    final pin = PinSettingsService.instance;
    if (!pin.locksTab(index)) return true;
    if (!mounted) return false;
    final l10n = AppLocalizations.of(context);
    final verified = await showPinVerificationDialog(
      context,
      service: pin,
      title: l10n.pinDialogTitle,
      message: l10n.pinDialogMessage,
    );
    if (verified != true) return false;
    pin.unlockSession();
    return true;
  }

  void _onAppDataChanged() {
    final requestedTab = _appData.consumeRequestedTab();
    final dateRequested = _appData.navigateToDate != null;
    if (requestedTab != null) {
      _requestTab(requestedTab.clamp(0, 7));
    } else if (dateRequested && _currentIndex != 0) {
      setState(() => _currentIndex = 0);
    }
  }

  List<NavigationDestination> _destinations(AppLocalizations l10n) => [
    NavigationDestination(
      icon: const Icon(Icons.calendar_today_outlined),
      selectedIcon: const Icon(Icons.calendar_today),
      label: l10n.navAppointments,
      tooltip: l10n.navAppointments,
    ),
    NavigationDestination(
      icon: const Icon(Icons.person_outline),
      selectedIcon: const Icon(Icons.person),
      label: l10n.navClients,
      tooltip: l10n.navClients,
    ),
    NavigationDestination(
      icon: const Icon(Icons.spa_outlined),
      selectedIcon: const Icon(Icons.spa),
      label: l10n.navServices,
      tooltip: l10n.navServices,
    ),
    NavigationDestination(
      icon: const Icon(Icons.people_outline),
      selectedIcon: const Icon(Icons.people),
      label: l10n.navManicurists,
      tooltip: l10n.navManicurists,
    ),
    NavigationDestination(
      icon: const Icon(Icons.monetization_on_outlined),
      selectedIcon: const Icon(Icons.monetization_on),
      label: l10n.navCash,
      tooltip: l10n.navCash,
    ),
    NavigationDestination(
      icon: const Icon(Icons.receipt_long_outlined),
      selectedIcon: const Icon(Icons.receipt_long),
      label: l10n.navExpenses,
      tooltip: l10n.navExpenses,
    ),
    NavigationDestination(
      icon: const Icon(Icons.account_balance_outlined),
      selectedIcon: const Icon(Icons.account_balance),
      label: l10n.navIncome,
      tooltip: l10n.navIncome,
    ),
    NavigationDestination(
      icon: const Icon(Icons.settings_outlined),
      selectedIcon: const Icon(Icons.settings),
      label: l10n.navSettings,
      tooltip: l10n.navSettings,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final destinations = _destinations(l10n);
    final content = IndexedStack(
      index: _currentIndex,
      children: [
        AppointmentsScreen(container: _container, appData: _appData),
        ClientsScreen(container: _container, appData: _appData),
        ServicesScreen(container: _container, appData: _appData),
        ManicuristsScreen(container: _container, appData: _appData),
        StatsScreen(container: _container, appData: _appData),
        ExpensesScreen(container: _container, appData: _appData),
        BusinessIncomeScreen(container: _container, appData: _appData),
        SettingsScreen(container: _container, appData: _appData),
      ],
    );
    if (!_navSettings.isSide) {
      return Scaffold(
        body: content,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _selectTab,
          destinations: destinations,
        ),
      );
    }
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: _selectTab,
              labelType: NavigationRailLabelType.selected,
              minWidth: 76,
              elevation: 1,
              leading: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Tooltip(
                  message: l10n.appTitle,
                  child: Icon(
                    Icons.spa,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: Tooltip(
                      message: destination.label,
                      child: destination.icon,
                    ),
                    selectedIcon: Tooltip(
                      message: destination.label,
                      child: destination.selectedIcon ?? destination.icon,
                    ),
                    label: Text(destination.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: content),
          ],
        ),
      ),
    );
  }
}
