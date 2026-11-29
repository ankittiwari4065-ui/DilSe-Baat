enum TransactionType {
  topup,
  audioCall,
  videoCall,
  chat,
  gift,
  payoutRequest,
}

enum TransactionStatus {
  completed,
  pendingDemo,
  cancelled,
}

class WalletTransaction {
  final String id;
  final String title;
  final String subtitle;
  final double amount;
  final bool isCredit;
  final TransactionType type;
  final TransactionStatus status;
  final DateTime timestamp;

  const WalletTransaction({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isCredit,
    required this.type,
    required this.status,
    required this.timestamp,
  });

  WalletTransaction copyWith({
    TransactionStatus? status,
  }) {
    return WalletTransaction(
      id: id,
      title: title,
      subtitle: subtitle,
      amount: amount,
      isCredit: isCredit,
      type: type,
      status: status ?? this.status,
      timestamp: timestamp,
    );
  }
}
