import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/demo_banner.dart';
import '../widgets/gradient_button.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  String _txFilter = 'All';

  void _showDemoPayoutDialog() {
    final amountController = TextEditingController(text: '100');
    final upiController = TextEditingController(text: 'demo@upi');

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Demo Payout Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'DEMO MODE ONLY: Simulates a payout entry in your transaction history. No real bank or UPI transfer occurs.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Demo Amount (₹)',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: upiController,
              decoration: const InputDecoration(
                labelText: 'Demo Destination Label',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amt = double.tryParse(amountController.text.trim()) ?? 0;
              final ok = context.read<AppState>().requestDemoPayout(
                    amount: amt,
                    destinationLabel: upiController.text.trim().isEmpty
                        ? 'Demo UPI'
                        : upiController.text.trim(),
                  );
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Simulated payout request logged (Demo Mode).'
                        : 'Enter a valid amount within your Demo Balance.',
                  ),
                ),
              );
            },
            child: const Text('Submit Demo Request'),
          ),
        ],
      ),
    );
  }

  List<WalletTransaction> _filteredTx(List<WalletTransaction> list) {
    switch (_txFilter) {
      case 'Calls':
        return list
            .where(
              (t) =>
                  t.type == TransactionType.audioCall ||
                  t.type == TransactionType.videoCall,
            )
            .toList();
      case 'Chats & Gifts':
        return list
            .where(
              (t) =>
                  t.type == TransactionType.chat ||
                  t.type == TransactionType.gift,
            )
            .toList();
      case 'Top-ups':
        return list.where((t) => t.type == TransactionType.topup).toList();
      default:
        return list;
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final filtered = _filteredTx(appState.transactions);

    final demoPacks = [
      (100.0, 'Starter Demo Pack'),
      (250.0, 'Popular Demo Pack'),
      (500.0, 'Plus Demo Pack'),
      (1000.0, 'VIP Demo Pack'),
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        children: [
          const Text(
            'Demo Wallet',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          const DemoModeBanner(
            message:
                'DEMO WALLET: Simulated coins only. Real payments and withdrawals are disabled.',
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppGradients.deepHero,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryPurple.withOpacity(0.26),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Available Demo Balance',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.85),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'SIMULATED',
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
                Text(
                  '₹${appState.walletBalance.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Total Demo Spent: ₹${appState.totalSpent.toStringAsFixed(1)}',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.85),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _showDemoPayoutDialog,
                      icon: const Icon(
                        Icons.outbox_rounded,
                        color: Colors.white,
                        size: 16,
                      ),
                      label: const Text(
                        'Demo Payout',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.white.withOpacity(0.16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Add Free Demo Coins',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: demoPacks.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 1.68,
            ),
            itemBuilder: (context, index) {
              final pack = demoPacks[index];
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
                    Text(
                      pack.$2,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '+₹${pack.$1.toInt()}',
                          style: const TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primaryPurple,
                          ),
                        ),
                        GradientButton(
                          label: 'Add',
                          height: 32,
                          borderRadius: 10,
                          expand: false,
                          padding: const EdgeInsets.symmetric(horizontal: 14),
                          onPressed: () {
                            appState.addDemoFunds(pack.$1, pack.$2);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Added ₹${pack.$1.toInt()} Demo Coins!',
                                ),
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Demo Activity',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              DropdownButton<String>(
                value: _txFilter,
                underline: const SizedBox.shrink(),
                items: const ['All', 'Calls', 'Chats & Gifts', 'Top-ups']
                    .map(
                      (e) => DropdownMenuItem(value: e, child: Text(e)),
                    )
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _txFilter = val);
                },
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: Text(
                  'No demo transactions in this category.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
              ),
            )
          else
            ...filtered.map((tx) => _TransactionTile(tx: tx)),
        ],
      ),
    );
  }
}

class _TransactionTile extends StatelessWidget {
  final WalletTransaction tx;

  const _TransactionTile({required this.tx});

  IconData _iconFor(TransactionType type) {
    switch (type) {
      case TransactionType.topup:
        return Icons.add_circle_outline_rounded;
      case TransactionType.audioCall:
        return Icons.call_rounded;
      case TransactionType.videoCall:
        return Icons.videocam_rounded;
      case TransactionType.chat:
        return Icons.chat_bubble_outline_rounded;
      case TransactionType.gift:
        return Icons.card_giftcard_rounded;
      case TransactionType.payoutRequest:
        return Icons.outbox_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPending = tx.status == TransactionStatus.pendingDemo;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFF3E8FF)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: tx.isCredit
                  ? AppColors.onlineGreen.withOpacity(0.12)
                  : AppColors.softLavender,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _iconFor(tx.type),
              color: tx.isCredit
                  ? AppColors.onlineGreen
                  : AppColors.primaryPurple,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${tx.subtitle} • ${DateFormat('dd MMM, hh:mm a').format(tx.timestamp)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${tx.isCredit ? '+' : '-'}₹${tx.amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                  color: tx.isCredit
                      ? AppColors.onlineGreen
                      : AppColors.textPrimary,
                ),
              ),
              if (isPending)
                const Text(
                  'Pending Demo',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.busyAmber,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
