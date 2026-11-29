import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/admin_models.dart';
import '../models/host_model.dart';
import '../models/transaction_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_banner.dart';
import '../widgets/host_avatar.dart';

class AdminDashboardScreen extends StatefulWidget {
  final bool standalone;

  const AdminDashboardScreen({super.key, this.standalone = false});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    final content = SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (widget.standalone)
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                    const Expanded(
                      child: Text(
                        'Admin Dashboard',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'ADMIN DEMO',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const DemoModeBanner(
                  compact: true,
                  message:
                      'DEMO ADMIN: Manage host approvals, safety reports & payout previews.',
                ),
                const SizedBox(height: 10),
                TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelColor: AppColors.primaryPurple,
                  unselectedLabelColor: AppColors.textSecondary,
                  indicatorColor: AppColors.vibrantPink,
                  tabs: const [
                    Tab(text: 'Overview'),
                    Tab(text: 'Hosts'),
                    Tab(text: 'Moderation'),
                    Tab(text: 'Settings'),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _OverviewTab(appState: appState),
                _HostsAdminTab(appState: appState),
                _ModerationTab(appState: appState),
                _SettingsTab(appState: appState),
              ],
            ),
          ),
        ],
      ),
    );

    return widget.standalone ? Scaffold(body: content) : content;
  }
}

class _OverviewTab extends StatelessWidget {
  final AppState appState;

  const _OverviewTab({required this.appState});

  @override
  Widget build(BuildContext context) {
    final totalHosts = appState.hosts.length;
    final onlineHosts =
        appState.hosts.where((h) => h.status == HostStatus.online).length;
    final pendingApprovals =
        appState.hosts.where((h) => !h.isApproved).length;
    final openReports =
        appState.reports.where((r) => r.status == ReportStatus.open).length;
    final totalDemoVolume = appState.hosts
        .fold<double>(0, (sum, h) => sum + h.totalEarningsDemo);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: AppGradients.deepHero,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Platform Demo Volume',
                style: TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 6),
              Text(
                '₹${totalDemoVolume.toStringAsFixed(0)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Platform Commission (Demo): ${appState.adminSettings.platformFeePercent.toInt()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.5,
          children: [
            _KpiCard(
              label: 'Total Hosts',
              value: '$totalHosts',
              icon: Icons.people_rounded,
              color: AppColors.primaryPurple,
            ),
            _KpiCard(
              label: 'Online Now',
              value: '$onlineHosts',
              icon: Icons.wifi_tethering_rounded,
              color: AppColors.onlineGreen,
            ),
            _KpiCard(
              label: 'Pending Hosts',
              value: '$pendingApprovals',
              icon: Icons.pending_actions_rounded,
              color: AppColors.busyAmber,
            ),
            _KpiCard(
              label: 'Open Reports',
              value: '$openReports',
              icon: Icons.flag_rounded,
              color: AppColors.vibrantPink,
            ),
          ],
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _KpiCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HostsAdminTab extends StatelessWidget {
  final AppState appState;

  const _HostsAdminTab({required this.appState});

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: appState.hosts.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final host = appState.hosts[index];
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.borderLight),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  HostAvatar(host: host, size: 48),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          host.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          'Audio ₹${host.audioRatePerMin.toInt()}/m • Video ₹${host.videoRatePerMin.toInt()}/m',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: host.isApproved,
                    activeColor: AppColors.vibrantPink,
                    onChanged: (_) => appState.toggleHostApproval(host.id),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () =>
                          appState.toggleHostVerification(host.id),
                      child: Text(
                        host.isVerified ? 'Verified ✓' : 'Verify Host',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        final next = host.status == HostStatus.online
                            ? HostStatus.offline
                            : HostStatus.online;
                        appState.setHostStatus(host.id, next);
                      },
                      child: Text(
                        host.status == HostStatus.online
                            ? 'Set Offline'
                            : 'Set Online',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ModerationTab extends StatelessWidget {
  final AppState appState;

  const _ModerationTab({required this.appState});

  @override
  Widget build(BuildContext context) {
    final pendingPayouts = appState.transactions
        .where(
          (t) =>
              t.type == TransactionType.payoutRequest &&
              t.status == TransactionStatus.pendingDemo,
        )
        .toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Pending Demo Payout Requests',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        if (pendingPayouts.isEmpty)
          const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Text(
              'No pending demo payout requests.',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
            ),
          )
        else
          ...pendingPayouts.map(
            (tx) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderLight),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '₹${tx.amount.toStringAsFixed(0)} • ${tx.subtitle}',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const Text(
                          'Simulated payout approval',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Approve Demo',
                    onPressed: () => appState.approveDemoPayout(tx.id),
                    icon: const Icon(
                      Icons.check_circle_rounded,
                      color: AppColors.onlineGreen,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Reject Demo',
                    onPressed: () => appState.rejectDemoPayout(tx.id),
                    icon: const Icon(
                      Icons.cancel_rounded,
                      color: AppColors.rosePink,
                    ),
                  ),
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        const Text(
          'Safety & Moderation Reports',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        ...appState.reports.map(
          (rep) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      rep.reason,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    Text(
                      rep.status.name.toUpperCase(),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: rep.status == ReportStatus.open
                            ? AppColors.vibrantPink
                            : AppColors.onlineGreen,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Host: ${rep.targetHostName} • By ${rep.reporterName}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(rep.details, style: const TextStyle(fontSize: 12)),
                if (rep.status == ReportStatus.open) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ElevatedButton(
                        onPressed: () => appState.updateReportStatus(
                          rep.id,
                          ReportStatus.resolved,
                        ),
                        child: const Text('Resolve'),
                      ),
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () => appState.updateReportStatus(
                          rep.id,
                          ReportStatus.dismissed,
                        ),
                        child: const Text('Dismiss'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SettingsTab extends StatelessWidget {
  final AppState appState;

  const _SettingsTab({required this.appState});

  @override
  Widget build(BuildContext context) {
    final settings = appState.adminSettings;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          value: settings.maintenanceMode,
          activeColor: AppColors.vibrantPink,
          title: const Text('Maintenance Banner (Demo)'),
          subtitle: const Text('Simulate maintenance toggle in admin state'),
          onChanged: (val) => appState.updateAdminSettings(
            settings.copyWith(maintenanceMode: val),
          ),
        ),
        SwitchListTile(
          value: settings.allowNewHostOnboarding,
          activeColor: AppColors.vibrantPink,
          title: const Text('Allow Host Onboarding'),
          subtitle: const Text('Permit new demo companion sign-ups'),
          onChanged: (val) => appState.updateAdminSettings(
            settings.copyWith(allowNewHostOnboarding: val),
          ),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Demo Platform Fee: ${settings.platformFeePercent.toInt()}%',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Slider(
                value: settings.platformFeePercent,
                min: 5,
                max: 40,
                divisions: 7,
                activeColor: AppColors.vibrantPink,
                onChanged: (val) => appState.updateAdminSettings(
                  settings.copyWith(platformFeePercent: val),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Demo Welcome Balance: ₹${settings.demoWelcomeBonus.toInt()}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Slider(
                value: settings.demoWelcomeBonus,
                min: 100,
                max: 1000,
                divisions: 9,
                activeColor: AppColors.primaryPurple,
                onChanged: (val) => appState.updateAdminSettings(
                  settings.copyWith(demoWelcomeBonus: val),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
