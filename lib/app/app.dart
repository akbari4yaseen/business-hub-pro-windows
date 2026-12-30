import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show ProviderScope;
import 'package:BusinessHubPro/core/providers/riverpod_compat.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:BusinessHubPro/app/localization/app_localizations.dart';
import 'package:persian_datetime_picker/persian_datetime_picker.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';

import 'package:BusinessHubPro/core/providers/theme_provider.dart';
import 'package:BusinessHubPro/core/providers/bottom_navigation_provider.dart';
import 'package:BusinessHubPro/features/settings/presentation/providers/settings_provider.dart';
import 'package:BusinessHubPro/core/providers/info_provider.dart';
import 'package:BusinessHubPro/features/inventory/presentation/providers/inventory_provider.dart';
import 'package:BusinessHubPro/features/purchases/presentation/providers/purchase_provider.dart';

import 'package:BusinessHubPro/app/widgets/windows_drawer_menu.dart';

import 'package:BusinessHubPro/features/auth/presentation/pages/login_screen.dart';
import 'package:BusinessHubPro/features/home/presentation/pages/home_screen.dart';
import 'package:BusinessHubPro/features/journals/presentation/pages/journal_screen.dart';
import 'package:BusinessHubPro/features/accounts/presentation/pages/account_screen.dart';
import 'package:BusinessHubPro/features/reports/presentation/pages/reports_screen.dart';
import 'package:BusinessHubPro/features/purchases/presentation/pages/purchase_screen.dart';
import 'package:BusinessHubPro/features/settings/presentation/pages/settings_screen.dart';
import 'package:BusinessHubPro/features/settings/presentation/pages/user_settings.dart';
import 'package:BusinessHubPro/features/settings/presentation/pages/company_info.dart';
import 'package:BusinessHubPro/features/notifications/presentation/pages/notifications_screen.dart';
import 'package:BusinessHubPro/features/reminders/presentation/pages/reminders_screen.dart';
import 'package:BusinessHubPro/features/notes/presentation/pages/notes_screen.dart';
import 'package:BusinessHubPro/features/inventory/presentation/pages/inventory_screen.dart';
import 'package:BusinessHubPro/features/invoices/presentation/pages/invoice_screen.dart';
import 'package:BusinessHubPro/features/exchanges/presentation/pages/exchange_screen.dart';
import 'package:BusinessHubPro/app/widgets/help_screen.dart';
import 'package:BusinessHubPro/app/widgets/about_screen.dart';
import 'package:BusinessHubPro/core/database/user_dao.dart';
import 'package:BusinessHubPro/core/database/database_helper.dart';
import 'package:BusinessHubPro/app/router/app_routes.dart';

// Global error handler
void _handleFlutterError(FlutterErrorDetails details) {
  FlutterError.dumpErrorToConsole(details);
  debugPrint('Flutter error caught by global handler: ${details.exception}');
}

Future<void> bootstrap() async {
  // Set up global error handling
  FlutterError.onError = _handleFlutterError;

  WidgetsFlutterBinding.ensureInitialized();

  // Initialize sqflite_ffi for Windows
  if (Platform.isWindows) {
    // Initialize FFI
    sqfliteFfiInit();
    // Change the default factory
    databaseFactory = databaseFactoryFfi;
  }

  // Initialize dates
  await initializeDateFormatting();

  // 1) Load user settings and info
  final settingsProvider = SettingsProvider();
  final infoProvider = InfoProvider();

  await settingsProvider.initializeSettings();
  await infoProvider.loadInfo();

  // 2) Open your app database
  final db = await DatabaseHelper().database;
  final userDao = UserDao(db);

  // 3) Check login state
  final loggedIn = await userDao.isLoggedIn();
  final initialRoute = loggedIn ? '/home' : '/login';

  // Initialize providers
  final inventoryProvider = InventoryProvider();
  final purchaseProvider = PurchaseProvider();
  try {
    await inventoryProvider.initialize();
    await purchaseProvider.initialize();
  } catch (e) {
    debugPrint('Error initializing providers: $e');
  }

  // 4) Launch the app with a dynamic initialRoute
  runApp(
    ProviderScope(
      overrides: [
        settingsStateProvider.overrideWith((ref) => settingsProvider),
        infoStateProvider.overrideWith((ref) => infoProvider),
        inventoryStateProvider.overrideWith((ref) => inventoryProvider),
        purchaseStateProvider.overrideWith((ref) => purchaseProvider),
      ],
      child: MyApp(initialRoute: initialRoute),
    ),
  );
}

class MyApp extends StatelessWidget {
  final String initialRoute;
  const MyApp({Key? key, required this.initialRoute}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Consumer<SettingsProvider>(
          builder: (context, settingsProvider, child) {
            themeProvider.updateSystemNavigationBarColor();

            return MaterialApp(
      theme: themeProvider.currentTheme,
      themeMode: settingsProvider.themeMode == 'light'
          ? ThemeMode.light
          : ThemeMode.dark,
      initialRoute: initialRoute,
      routes: {
        AppRoutes.login: (_) => const LoginScreen(),
        AppRoutes.home: (_) => const BottomNavigationApp(),
        AppRoutes.accounts: (_) => const AccountScreen(),
        AppRoutes.settings: (_) => const SettingsScreen(),
        AppRoutes.userSettings: (_) => const UserSettingsScreen(),
        AppRoutes.companyInfo: (_) => const CompanyInfoScreen(),
        AppRoutes.notifications: (_) => NotificationsScreen(),
        AppRoutes.reminders: (_) => RemindersScreen(),
        AppRoutes.notes: (_) => const NotesScreen(),
        AppRoutes.inventory: (_) => const InventoryScreen(),
        AppRoutes.reports: (_) => const ReportsScreen(),
        AppRoutes.help: (_) => const HelpScreen(),
        AppRoutes.about: (_) => const AboutScreen(),
        AppRoutes.exchange: (_) => const ExchangeScreen(),
      },

      // Error handling for the entire app
      builder: (context, child) {
        // Add error boundary for entire app
        ErrorWidget.builder = (FlutterErrorDetails details) {
          return Material(
            child: Container(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 50,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Something went wrong',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      details.summary.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamedAndRemoveUntil(
                            context, '/home', (route) => false);
                      },
                      child: const Text('Return to Home'),
                    ),
                  ],
                ),
              ),
            ),
          );
        };

        // Add memory optimizations
        return MediaQuery(
          // Restrict image cache size
          data: MediaQuery.of(context).copyWith(
              devicePixelRatio: 1.0 // Reduce memory pressure for images
              ),
          child: child!,
        );
      },

      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        DariMaterialLocalizations.delegate,
        DariCupertinoLocalizations.delegate,
        PashtoMaterialLocalizations.delegate,
        PashtoCupertinoLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fa', 'AF'),
        Locale('ps', 'AF'),
        Locale('en', 'US'),
      ],
      locale: Locale(
        settingsProvider.appLanguage,
        settingsProvider.appLanguage == 'en' ? 'US' : 'AF',
      ),
            );
          },
        );
      },
    );
  }
}

class BottomNavigationApp extends StatefulWidget {
  const BottomNavigationApp({Key? key}) : super(key: key);

  @override
  _BottomNavigationAppState createState() => _BottomNavigationAppState();
}

class _BottomNavigationAppState extends State<BottomNavigationApp> {
  @override
  Widget build(BuildContext context) {
    return Consumer<BottomNavigationProvider>(
      builder: (context, bottomNavProvider, child) {
        final screens = <Widget>[
          const HomeScreen(),
          const JournalScreen(),
          const AccountScreen(),
          ExchangeScreen(),
          const InventoryScreen(),
          const PurchaseScreen(),
          const InvoiceScreen(),
          const ReportsScreen(),
          const RemindersScreen(),
          const NotesScreen(),
          const SettingsScreen(embedded: true),
        ];

        return Scaffold(
          body: Row(
            children: [
              const WindowsDrawerMenu(),
              Expanded(
                child: screens[bottomNavProvider.currentIndex],
              ),
            ],
          ),
        );
      },
    );
  }
}
