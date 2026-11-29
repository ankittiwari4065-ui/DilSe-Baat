import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/host_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_banner.dart';
import '../widgets/host_avatar.dart';
import 'audio_call_screen.dart';
import 'chat_screen.dart';
import 'video_call_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _selectedFilter = 'All';

  static const _filters = [
    'All',
    'Online Now',
    'Hindi',
    'English',
    'Friendship',
    'Life Advice',
    'Top Rated',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<HostProfile> _filteredHosts(List<HostProfile> hosts) {
    final query = _searchController.text.trim().toLowerCase();
    return hosts.where((h) {
      final matchesQuery = query.isEmpty ||
          h.name.toLowerCase().contains(query) ||
          h.city.toLowerCase().contains(query) ||
          h.languages.any((l) => l.toLowerCase().contains(query)) ||
          h.specialties.any((s) => s.toLowerCase().contains(query));

      if (!matchesQuery) return false;

      switch (_selectedFilter) {
        case 'Online Now':
          return h.status == HostStatus.online;
        case 'Hindi':
          return h.languages.contains('Hindi');
        case 'English':
          return h.languages.contains('English');
        case 'Top Rated':
          return h.rating >= 4.85;
        case 'All':
          return true;
        default:
          return h.specialties.contains(_selectedFilter);
      }
    }).toList();
  }

  void _startAudioCall(HostProfile host) {
    final balance = context.read<AppState>().walletBalance;
    if (balance < host.audioRatePerMin) {
      _showLowBalanceDialog(host.audioRatePerMin);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AudioCallScreen(host: host)),
    );
  }

  void _startVideoCall(HostProfile host) {
    final balance = context.read<AppState>().walletBalance;
    if (balance < host.videoRatePerMin) {
      _showLowBalanceDialog(host.videoRatePerMin);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => VideoCallScreen(host: host)),
    );
  }

  void _openChat(HostProfile host) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ChatScreen(hostId: host.id)),
    );
  }

  void _showLowBalanceDialog(double needed) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Low Demo Balance'),
        content: Text(
          'You need at least ₹${needed.toStringAsFixed(0)} in Demo Wallet to start this session. Top up free simulated coins in Wallet.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AppState>().setTabIndex(2);
            },
            child: const Text('Open Demo Wallet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final hosts = _filteredHosts(appState.approvedHosts);
    final onlineCount = appState.approvedHosts
        .where((h) => h.status == HostStatus.online)
        .length;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          gradient: AppGradients.primary,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'DilSe Baat',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '$onlineCount companions online now',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () => appState.setTabIndex(2),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient: AppGradients.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.account_balance_wallet_rounded,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '₹${appState.walletBalance.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const DemoModeBanner(compact: true),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: AppGradients.deepHero,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryPurple.withOpacity(0.24),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.18),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  'SAFE & PRIVATE DEMO',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              const Text(
                                'Talk Your Heart Out',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Try instant simulated Audio, Video & Chat sessions with verified demo companions.',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.88),
                                  fontSize: 12,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Container(
                          width: 60,
                          height: 60,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.16),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.graphic_eq_rounded,
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search name, city, language, or topic...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                              icon: const Icon(Icons.close_rounded),
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filters.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final filter = _filters[index];
                        final selected = filter == _selectedFilter;
                        return ChoiceChip(
                          label: Text(filter),
                          selected: selected,
                          onSelected: (_) =>
                              setState(() => _selectedFilter = filter),
                          selectedColor: AppColors.primaryPurple,
                          backgroundColor: Colors.white,
                          side: BorderSide(
                            color: selected
                                ? AppColors.primaryPurple
                                : AppColors.borderLight,
                          ),
                          labelStyle: TextStyle(
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
          if (hosts.isEmpty)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'No companions match your current filter.',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
              sliver: SliverList.separated(
                itemCount: hosts.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final host = hosts[index];
                  return _HostCard(
                    host: host,
                    onAudioTap: () => _startAudioCall(host),
                    onVideoTap: () => _startVideoCall(host),
                    onChatTap: () => _openChat(host),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _HostCard extends StatelessWidget {
  final HostProfile host;
  final VoidCallback onAudioTap;
  final VoidCallback onVideoTap;
  final VoidCallback onChatTap;

  const _HostCard({
    required this.host,
    required this.onAudioTap,
    required this.onVideoTap,
    required this.onChatTap,
  });

  String _statusLabel(HostStatus status) {
    switch (status) {
      case HostStatus.online:
        return 'Online';
      case HostStatus.busy:
        return 'In Call';
      case HostStatus.offline:
        return 'Offline';
    }
  }

  Color _statusColor(HostStatus status) {
    switch (status) {
      case HostStatus.online:
        return AppColors.onlineGreen;
      case HostStatus.busy:
        return AppColors.busyAmber;
      case HostStatus.offline:
        return AppColors.offlineGrey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFF3E8FF)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryPurple.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HostAvatar(host: host, size: 62),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${host.name}, ${host.age}',
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (host.isVerified) ...[
                          const SizedBox(width: 5),
                          const Icon(
                            Icons.verified_rounded,
                            color: AppColors.vibrantPink,
                            size: 17,
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          Icons.circle,
                          size: 8,
                          color: _statusColor(host.status),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '${_statusLabel(host.status)} • ${host.city}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _MiniTag(
                          text: '★ ${host.rating.toStringAsFixed(1)} (${host.totalCalls})',
                          bg: AppColors.softBlush,
                          fg: AppColors.vibrantPink,
                        ),
                        _MiniTag(
                          text: host.languages.join(', '),
                          bg: AppColors.softLavender,
                          fg: AppColors.primaryPurple,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            host.bio,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
              height: 1.38,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _ActionCallButton(
                  icon: Icons.call_rounded,
                  label: 'Audio',
                  rate: '₹${host.audioRatePerMin.toStringAsFixed(0)}/m',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF7C3AED), Color(0xFF9333EA)],
                  ),
                  onTap: onAudioTap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _ActionCallButton(
                  icon: Icons.videocam_rounded,
                  label: 'Video',
                  rate: '₹${host.videoRatePerMin.toStringAsFixed(0)}/m',
                  gradient: AppGradients.primary,
                  onTap: onVideoTap,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: onChatTap,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryPurple,
                    side: const BorderSide(color: AppColors.borderLight),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.chat_bubble_rounded, size: 17),
                      const SizedBox(height: 2),
                      Text(
                        'Chat • ₹${host.chatRatePerMsg.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniTag extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;

  const _MiniTag({required this.text, required this.bg, required this.fg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: fg,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ActionCallButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String rate;
  final Gradient gradient;
  final VoidCallback onTap;

  const _ActionCallButton({
    required this.icon,
    required this.label,
    required this.rate,
    required this.gradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: gradient,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: Colors.white, size: 17),
                const SizedBox(height: 2),
                Text(
                  '$label • $rate',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
