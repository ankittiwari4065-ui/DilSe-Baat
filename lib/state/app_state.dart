import 'dart:async';
import 'package:flutter/material.dart';
import '../models/admin_models.dart';
import '../models/host_model.dart';
import '../models/message_model.dart';
import '../models/transaction_model.dart';
import '../models/user_model.dart';

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  DemoUser? _currentUser;
  double _walletBalance = 500.0;
  double _totalSpent = 125.0;
  int _selectedTabIndex = 0;

  late List<HostProfile> _hosts;
  late Map<String, List<ChatMessage>> _conversations;
  late Map<String, int> _unreadCounts;
  late List<WalletTransaction> _transactions;
  late List<ModerationReport> _reports;
  late AdminSettings _adminSettings;

  AppState() {
    _seedDemoData();
  }

  bool get isLoggedIn => _isLoggedIn;
  DemoUser? get currentUser => _currentUser;
  double get walletBalance => _walletBalance;
  double get totalSpent => _totalSpent;
  int get selectedTabIndex => _selectedTabIndex;
  List<HostProfile> get hosts => List.unmodifiable(_hosts);
  List<HostProfile> get approvedHosts =>
      _hosts.where((h) => h.isApproved).toList();
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);
  List<ModerationReport> get reports => List.unmodifiable(_reports);
  AdminSettings get adminSettings => _adminSettings;

  int get totalUnreadMessages =>
      _unreadCounts.values.fold(0, (sum, count) => sum + count);

  int getUnreadCount(String hostId) => _unreadCounts[hostId] ?? 0;

  List<ChatMessage> getMessages(String hostId) =>
      List.unmodifiable(_conversations[hostId] ?? []);

  HostProfile? getHostById(String id) {
    for (final host in _hosts) {
      if (host.id == id) return host;
    }
    return null;
  }

  void setTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  void loginWithDemoOtp({
    required String phone,
    required String name,
    UserRole role = UserRole.user,
  }) {
    final cleanName = name.trim().isEmpty
        ? (role == UserRole.admin ? 'DilSe Admin' : 'Aarav Mehta')
        : name.trim();
    final cleanPhone = phone.trim().isEmpty ? '+91 98765 43210' : phone.trim();

    _currentUser = DemoUser(
      id: 'demo_user_01',
      name: cleanName,
      phone: cleanPhone,
      city: 'Mumbai, IN',
      bio: 'Here for warm, genuine conversations in Demo Mode.',
      preferredLanguage: 'Hindi & English',
      role: role,
      isVerified: true,
      joinedAt: DateTime.now().subtract(const Duration(days: 14)),
    );
    _isLoggedIn = true;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  void switchRole(UserRole role) {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(role: role);
    notifyListeners();
  }

  void updateUserProfile({
    required String name,
    required String city,
    required String bio,
    required String preferredLanguage,
  }) {
    if (_currentUser == null) return;
    _currentUser = _currentUser!.copyWith(
      name: name.trim(),
      city: city.trim(),
      bio: bio.trim(),
      preferredLanguage: preferredLanguage.trim(),
    );
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    _currentUser = null;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  void resetDemoData() {
    _walletBalance = _adminSettings.demoWelcomeBonus;
    _totalSpent = 0;
    _seedDemoData();
    notifyListeners();
  }

  void addDemoFunds(double amount, String packTitle) {
    _walletBalance += amount;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Demo Wallet Top-up',
        subtitle: '$packTitle (Simulated)',
        amount: amount,
        isCredit: true,
        type: TransactionType.topup,
        status: TransactionStatus.completed,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  bool deductDemoCharge({
    required double amount,
    required String title,
    required String subtitle,
    required TransactionType type,
  }) {
    if (amount <= 0) return true;
    if (_walletBalance < amount) {
      return false;
    }
    _walletBalance -= amount;
    _totalSpent += amount;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: title,
        subtitle: subtitle,
        amount: amount,
        isCredit: false,
        type: type,
        status: TransactionStatus.completed,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
    return true;
  }

  bool requestDemoPayout({
    required double amount,
    required String destinationLabel,
  }) {
    if (amount <= 0 || amount > _walletBalance) return false;
    _walletBalance -= amount;
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Demo Payout Request',
        subtitle: 'To $destinationLabel (Simulated)',
        amount: amount,
        isCredit: false,
        type: TransactionType.payoutRequest,
        status: TransactionStatus.pendingDemo,
        timestamp: DateTime.now(),
      ),
    );
    notifyListeners();
    return true;
  }

  void markChatRead(String hostId) {
    if ((_unreadCounts[hostId] ?? 0) > 0) {
      _unreadCounts[hostId] = 0;
      notifyListeners();
    }
  }

  bool sendChatMessage(String hostId, String rawText) {
    final text = rawText.trim();
    if (text.isEmpty) return false;

    final host = getHostById(hostId);
    if (host == null) return false;

    if (_walletBalance < host.chatRatePerMsg) {
      return false;
    }

    _walletBalance -= host.chatRatePerMsg;
    _totalSpent += host.chatRatePerMsg;

    final list = _conversations.putIfAbsent(hostId, () => []);
    list.add(
      ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        hostId: hostId,
        senderIsUser: true,
        text: text,
        timestamp: DateTime.now(),
      ),
    );

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Demo Chat with ${host.name}',
        subtitle: '1 message • ₹${host.chatRatePerMsg.toStringAsFixed(0)}/msg',
        amount: host.chatRatePerMsg,
        isCredit: false,
        type: TransactionType.chat,
        status: TransactionStatus.completed,
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();

    // Simulated host reply in Demo Mode
    Timer(const Duration(milliseconds: 900), () {
      final reply = _generateDemoReply(host, text);
      final target = _conversations.putIfAbsent(hostId, () => []);
      target.add(
        ChatMessage(
          id: 'msg_reply_${DateTime.now().millisecondsSinceEpoch}',
          hostId: hostId,
          senderIsUser: false,
          text: reply,
          timestamp: DateTime.now(),
        ),
      );
      notifyListeners();
    });

    return true;
  }

  bool sendVirtualGift(String hostId, String giftName, double cost) {
    final host = getHostById(hostId);
    if (host == null) return false;
    if (_walletBalance < cost) return false;

    _walletBalance -= cost;
    _totalSpent += cost;

    final list = _conversations.putIfAbsent(hostId, () => []);
    list.add(
      ChatMessage(
        id: 'gift_${DateTime.now().millisecondsSinceEpoch}',
        hostId: hostId,
        senderIsUser: true,
        text: 'Sent a $giftName (Demo Gift)',
        timestamp: DateTime.now(),
        type: MessageType.gift,
        giftName: giftName,
        giftCost: cost,
      ),
    );

    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Demo Gift to ${host.name}',
        subtitle: '$giftName • Virtual Demo Gift',
        amount: cost,
        isCredit: false,
        type: TransactionType.gift,
        status: TransactionStatus.completed,
        timestamp: DateTime.now(),
      ),
    );

    notifyListeners();
    return true;
  }

  String _generateDemoReply(HostProfile host, String incoming) {
    final lower = incoming.toLowerCase();
    if (lower.contains('call') || lower.contains('baat')) {
      return 'Hey! I am free right now — tap the Audio or Video call button above whenever you want to talk (Demo Mode).';
    }
    if (lower.contains('hi') || lower.contains('hello') || lower.contains('namaste')) {
      return 'Namaste! So nice to hear from you. How has your day been going?';
    }
    if (lower.contains('sad') || lower.contains('stress') || lower.contains('tired')) {
      return 'I hear you. Take a deep breath — I am right here to listen whenever you want to share.';
    }
    return 'Thanks for sharing that! Tell me more — I really enjoy our DilSe Baat conversations.';
  }

  // Admin Dashboard Actions
  void toggleHostApproval(String hostId) {
    final idx = _hosts.indexWhere((h) => h.id == hostId);
    if (idx == -1) return;
    _hosts[idx] = _hosts[idx].copyWith(isApproved: !_hosts[idx].isApproved);
    notifyListeners();
  }

  void toggleHostVerification(String hostId) {
    final idx = _hosts.indexWhere((h) => h.id == hostId);
    if (idx == -1) return;
    _hosts[idx] = _hosts[idx].copyWith(isVerified: !_hosts[idx].isVerified);
    notifyListeners();
  }

  void setHostStatus(String hostId, HostStatus status) {
    final idx = _hosts.indexWhere((h) => h.id == hostId);
    if (idx == -1) return;
    _hosts[idx] = _hosts[idx].copyWith(status: status);
    notifyListeners();
  }

  void updateHostRates(String hostId, double audioRate, double videoRate) {
    final idx = _hosts.indexWhere((h) => h.id == hostId);
    if (idx == -1) return;
    _hosts[idx] = _hosts[idx].copyWith(
      audioRatePerMin: audioRate,
      videoRatePerMin: videoRate,
    );
    notifyListeners();
  }

  void updateReportStatus(String reportId, ReportStatus status) {
    final idx = _reports.indexWhere((r) => r.id == reportId);
    if (idx == -1) return;
    _reports[idx] = _reports[idx].copyWith(status: status);
    notifyListeners();
  }

  void approveDemoPayout(String txId) {
    final idx = _transactions.indexWhere((t) => t.id == txId);
    if (idx == -1) return;
    _transactions[idx] =
        _transactions[idx].copyWith(status: TransactionStatus.completed);
    notifyListeners();
  }

  void rejectDemoPayout(String txId) {
    final idx = _transactions.indexWhere((t) => t.id == txId);
    if (idx == -1) return;
    final tx = _transactions[idx];
    if (tx.status == TransactionStatus.pendingDemo) {
      _walletBalance += tx.amount;
    }
    _transactions[idx] = tx.copyWith(status: TransactionStatus.cancelled);
    notifyListeners();
  }

  void updateAdminSettings(AdminSettings updated) {
    _adminSettings = updated;
    notifyListeners();
  }

  void _seedDemoData() {
    _adminSettings = const AdminSettings(
      maintenanceMode: false,
      demoWelcomeBonus: 500.0,
      platformFeePercent: 20.0,
      allowNewHostOnboarding: true,
    );

    _hosts = [
      const HostProfile(
        id: 'host_1',
        name: 'Ananya Sharma',
        age: 25,
        city: 'Jaipur',
        bio: 'Warm listener for late-evening heart-to-heart talks, poetry, and stress-free chats.',
        languages: ['Hindi', 'English'],
        specialties: ['Friendship', 'Life Advice', 'Poetry'],
        rating: 4.9,
        totalCalls: 1420,
        audioRatePerMin: 15,
        videoRatePerMin: 35,
        chatRatePerMsg: 5,
        status: HostStatus.online,
        isVerified: true,
        isApproved: true,
        avatarColorHex: 0xFFEC4899,
        moodTag: 'Good Vibes Only',
        totalEarningsDemo: 24800,
      ),
      const HostProfile(
        id: 'host_2',
        name: 'Kabir Verma',
        age: 27,
        city: 'Delhi',
        bio: 'Mindfulness & career pep-talks. Let us untangle tough days together.',
        languages: ['Hindi', 'English', 'Punjabi'],
        specialties: ['Life Advice', 'Career', 'Music'],
        rating: 4.8,
        totalCalls: 980,
        audioRatePerMin: 18,
        videoRatePerMin: 40,
        chatRatePerMsg: 5,
        status: HostStatus.online,
        isVerified: true,
        isApproved: true,
        avatarColorHex: 0xFF7C3AED,
        moodTag: 'Calm & Supportive',
        totalEarningsDemo: 19350,
      ),
      const HostProfile(
        id: 'host_3',
        name: 'Meera Nair',
        age: 24,
        city: 'Kochi',
        bio: 'Coffee lover, travel stories, and cheerful conversations whenever you feel bored.',
        languages: ['English', 'Malayalam', 'Hindi'],
        specialties: ['Friendship', 'Travel', 'Top Rated'],
        rating: 4.95,
        totalCalls: 1890,
        audioRatePerMin: 20,
        videoRatePerMin: 45,
        chatRatePerMsg: 6,
        status: HostStatus.online,
        isVerified: true,
        isApproved: true,
        avatarColorHex: 0xFFD946EF,
        moodTag: 'Cheerful Energy',
        totalEarningsDemo: 31400,
      ),
      const HostProfile(
        id: 'host_4',
        name: 'Riya Deshmukh',
        age: 26,
        city: 'Pune',
        bio: 'Friendly voice companion for everyday stories, movies, and light-hearted banter.',
        languages: ['Hindi', 'Marathi', 'English'],
        specialties: ['Friendship', 'Movies', 'Top Rated'],
        rating: 4.7,
        totalCalls: 640,
        audioRatePerMin: 12,
        videoRatePerMin: 30,
        chatRatePerMsg: 4,
        status: HostStatus.busy,
        isVerified: true,
        isApproved: true,
        avatarColorHex: 0xFFF43F5E,
        moodTag: 'Movie Buff',
        totalEarningsDemo: 12100,
      ),
      const HostProfile(
        id: 'host_5',
        name: 'Aarav Joshi',
        age: 28,
        city: 'Bengaluru',
        bio: 'Tech founder & empathetic listener. Always up for deep late-night discussions.',
        languages: ['English', 'Hindi'],
        specialties: ['Life Advice', 'Startups'],
        rating: 4.6,
        totalCalls: 410,
        audioRatePerMin: 15,
        videoRatePerMin: 35,
        chatRatePerMsg: 5,
        status: HostStatus.offline,
        isVerified: false,
        isApproved: true,
        avatarColorHex: 0xFF6D28D9,
        moodTag: 'Deep Talks',
        totalEarningsDemo: 8400,
      ),
      const HostProfile(
        id: 'host_6',
        name: 'Neha Kapoor',
        age: 23,
        city: 'Chandigarh',
        bio: 'New creator awaiting admin verification in Demo Mode.',
        languages: ['Hindi', 'Punjabi'],
        specialties: ['Friendship', 'Music'],
        rating: 4.8,
        totalCalls: 95,
        audioRatePerMin: 10,
        videoRatePerMin: 25,
        chatRatePerMsg: 4,
        status: HostStatus.online,
        isVerified: false,
        isApproved: false,
        avatarColorHex: 0xFFDB2777,
        moodTag: 'New Host',
        totalEarningsDemo: 1850,
      ),
    ];

    final now = DateTime.now();
    _conversations = {
      'host_1': [
        ChatMessage(
          id: 'seed_1',
          hostId: 'host_1',
          senderIsUser: false,
          text: 'Namaste! Welcome to DilSe Baat Demo. Feel free to message or start a simulated Audio/Video call anytime.',
          timestamp: now.subtract(const Duration(minutes: 42)),
        ),
        ChatMessage(
          id: 'seed_2',
          hostId: 'host_1',
          senderIsUser: true,
          text: 'Hi Ananya! Testing out the purple & pink demo chat.',
          timestamp: now.subtract(const Duration(minutes: 40)),
        ),
        ChatMessage(
          id: 'seed_3',
          hostId: 'host_1',
          senderIsUser: false,
          text: 'It looks super smooth! Let me know when you want to try a demo call.',
          timestamp: now.subtract(const Duration(minutes: 38)),
        ),
      ],
      'host_3': [
        ChatMessage(
          id: 'seed_4',
          hostId: 'host_3',
          senderIsUser: false,
          text: 'Hey there! Just finished a lovely coffee break. How is your evening going?',
          timestamp: now.subtract(const Duration(hours: 3)),
        ),
      ],
    };

    _unreadCounts = {
      'host_1': 0,
      'host_3': 1,
    };

    _transactions = [
      WalletTransaction(
        id: 'tx_seed_1',
        title: 'Demo Welcome Balance',
        subtitle: 'Complimentary demo credits',
        amount: 500,
        isCredit: true,
        type: TransactionType.topup,
        status: TransactionStatus.completed,
        timestamp: now.subtract(const Duration(days: 1)),
      ),
      WalletTransaction(
        id: 'tx_seed_2',
        title: 'Audio Call with Ananya Sharma',
        subtitle: '4 min • ₹15/min (Demo)',
        amount: 60,
        isCredit: false,
        type: TransactionType.audioCall,
        status: TransactionStatus.completed,
        timestamp: now.subtract(const Duration(hours: 6)),
      ),
      WalletTransaction(
        id: 'tx_seed_3',
        title: 'Demo Rose Gift to Meera Nair',
        subtitle: 'Virtual Gift (Demo)',
        amount: 25,
        isCredit: false,
        type: TransactionType.gift,
        status: TransactionStatus.completed,
        timestamp: now.subtract(const Duration(hours: 3)),
      ),
      WalletTransaction(
        id: 'tx_seed_4',
        title: 'Demo Payout Request',
        subtitle: 'Host demo settlement preview',
        amount: 150,
        isCredit: false,
        type: TransactionType.payoutRequest,
        status: TransactionStatus.pendingDemo,
        timestamp: now.subtract(const Duration(hours: 1)),
      ),
    ];

    _reports = [
      ModerationReport(
        id: 'rep_1',
        reporterName: 'Demo User #412',
        targetHostName: 'Aarav Joshi',
        reason: 'Audio lag simulation feedback',
        details: 'User reported brief network indicator flicker during demo call.',
        createdAt: now.subtract(const Duration(hours: 5)),
        status: ReportStatus.open,
      ),
      ModerationReport(
        id: 'rep_2',
        reporterName: 'Demo User #108',
        targetHostName: 'Riya Deshmukh',
        reason: 'Rate display inquiry',
        details: 'Verified per-minute rate displayed cleanly on card.',
        createdAt: now.subtract(const Duration(days: 1)),
        status: ReportStatus.resolved,
      ),
    ];
  }
}
