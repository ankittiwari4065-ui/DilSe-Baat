enum MessageType { text, gift, system }

class ChatMessage {
  final String id;
  final String hostId;
  final bool senderIsUser;
  final String text;
  final DateTime timestamp;
  final MessageType type;
  final String? giftName;
  final double? giftCost;

  const ChatMessage({
    required this.id,
    required this.hostId,
    required this.senderIsUser,
    required this.text,
    required this.timestamp,
    this.type = MessageType.text,
    this.giftName,
    this.giftCost,
  });
}
