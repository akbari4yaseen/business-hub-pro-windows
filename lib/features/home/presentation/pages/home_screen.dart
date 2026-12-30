import 'package:flutter/material.dart';
import 'package:BusinessHubPro/core/providers/riverpod_compat.dart';
import 'package:BusinessHubPro/app/localization/app_localizations.dart';
import 'package:badges/badges.dart' as badges;
import 'package:BusinessHubPro/features/notifications/presentation/providers/notification_provider.dart';
import 'package:BusinessHubPro/features/accounts/data/datasources/account_db.dart';
import 'package:BusinessHubPro/features/inventory/data/datasources/inventory_db.dart';
import 'package:BusinessHubPro/features/settings/data/datasources/settings_db.dart';
import 'package:BusinessHubPro/features/settings/presentation/widgets/backup_card.dart';
import 'package:BusinessHubPro/features/accounts/presentation/widgets/account_type_chart.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_DashboardSummary> _dashboardSummaryFuture;

  @override
  void initState() {
    super.initState();
    _dashboardSummaryFuture = _loadDashboardSummary();

    Future.microtask(() async {
      final notificationProvider =
          Provider.of<NotificationProvider>(context, listen: false);
      notificationProvider.checkBackupNotifications(context);

      final intervalStr = await SettingsDBHelper().getSetting('inactivityDays');
      final days = int.tryParse(intervalStr ?? '30') ?? 30;

      context.read<NotificationProvider>().checkInactiveAccountNotifications(
            context,
            days: days,
          );
    });
  }

  Future<_DashboardSummary> _loadDashboardSummary() async {
    final results = await Future.wait([
      AccountDBHelper().getAccountCounts(),
      InventoryDB().getLowStockProducts(),
    ]);

    return _DashboardSummary(
      accountCounts: results[0] as Map<String, int>,
      lowStockCount: (results[1] as List<Map<String, dynamic>>).length,
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    // Define all your actions here
    final actions = <_ActionData>[
      // _ActionData(
      //   label: loc.newTransaction,
      //   icon: Icons.add,
      //   onPressed: () => Navigator.pushNamed(context, '/journal/add'),
      // ),
      _ActionData(
        label: loc.accounts,
        icon: Icons.supervisor_account_outlined,
        onPressed: () => Navigator.pushNamed(context, '/accounts'),
      ),
      _ActionData(
        label: loc.reports,
        icon: Icons.bar_chart,
        onPressed: () => Navigator.pushNamed(context, '/reports'),
      ),
      _ActionData(
        label: loc.inventory,
        icon: Icons.inventory_2,
        onPressed: () => Navigator.pushNamed(context, '/inventory'),
      ),
      _ActionData(
        label: loc.settings,
        icon: Icons.settings,
        onPressed: () => Navigator.pushNamed(context, '/settings'),
      ),
      _ActionData(
        label: loc.reminders,
        icon: Icons.alarm,
        onPressed: () => Navigator.pushNamed(context, '/reminders'),
      ),
      _ActionData(
        label: loc.help,
        icon: Icons.help_outline,
        onPressed: () => Navigator.pushNamed(context, '/help'),
      ),
      _ActionData(
        label: loc.about,
        icon: Icons.info_outline,
        onPressed: () => Navigator.pushNamed(context, '/about'),
      ),
      // add more here as needed
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.appName),
        actions: [
          _buildNotificationIcon(context),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1440),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _DashboardSummaryCard(summaryFuture: _dashboardSummaryFuture),
                const SizedBox(height: 24),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: AccountTypeChart()),
                    SizedBox(width: 24),
                    SizedBox(width: 440, child: BackupCard()),
                  ],
                ),
                const SizedBox(height: 24),
                ActionButtonsSection(actions: actions),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Bell icon with badge for unread notifications
  Widget _buildNotificationIcon(BuildContext context) {
    return Consumer<NotificationProvider>(
      builder: (_, notifier, __) => IconButton(
        icon: badges.Badge(
          badgeContent: Text(
            notifier.unreadCount.toString(),
            style: const TextStyle(color: Colors.white, fontSize: 10),
          ),
          showBadge: notifier.unreadCount > 0,
          child: const Icon(Icons.notifications),
        ),
        onPressed: () => Navigator.pushNamed(context, '/notifications'),
      ),
    );
  }
}

class _DashboardSummary {
  const _DashboardSummary({
    required this.accountCounts,
    required this.lowStockCount,
  });

  final Map<String, int> accountCounts;
  final int lowStockCount;
}

class _DashboardSummaryCard extends StatelessWidget {
  const _DashboardSummaryCard({required this.summaryFuture});

  final Future<_DashboardSummary> summaryFuture;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context)!;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: FutureBuilder<_DashboardSummary>(
        future: summaryFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const SizedBox(
              height: 112,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          final summary = snapshot.data;
          if (summary == null || snapshot.hasError) {
            return const SizedBox.shrink();
          }

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _SummaryMetric(
                    icon: Icons.account_balance_wallet_outlined,
                    label: loc.accounts,
                    value: summary.accountCounts['total_accounts'] ?? 0,
                    color: theme.colorScheme.primary,
                    onTap: () => Navigator.pushNamed(context, '/accounts'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SummaryMetric(
                    icon: Icons.check_circle_outline,
                    label: loc.activeAccounts,
                    value: summary.accountCounts['activated_accounts'] ?? 0,
                    color: Colors.green,
                    onTap: () => Navigator.pushNamed(context, '/accounts'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SummaryMetric(
                    icon: Icons.inventory_2_outlined,
                    label: loc.lowStockAlerts,
                    value: summary.lowStockCount,
                    color: summary.lowStockCount > 0
                        ? theme.colorScheme.error
                        : Colors.green,
                    onTap: () => Navigator.pushNamed(context, '/inventory'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final int value;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withValues(alpha: 0.09),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value.toString(),
                      style:
                          Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                    ),
                    Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Data class for actions
class _ActionData {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  _ActionData({
    required this.label,
    required this.icon,
    required this.onPressed,
  });
}

class ActionButtonsSection extends StatelessWidget {
  final List<_ActionData> actions;
  const ActionButtonsSection({Key? key, required this.actions})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 3.2,
      ),
      itemCount: actions.length,
      itemBuilder: (context, index) {
        final action = actions[index];
        return _ActionButton(
          label: action.label,
          icon: action.icon,
          onPressed: action.onPressed,
        );
      },
    );
  }
}

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  const _ActionButton({
    Key? key,
    required this.label,
    required this.icon,
    required this.onPressed,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Icon(icon, color: theme.colorScheme.primary),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
