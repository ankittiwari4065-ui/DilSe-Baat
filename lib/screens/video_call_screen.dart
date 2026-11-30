import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/host_model.dart';
import '../models/transaction_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/host_avatar.dart';

class VideoCallScreen extends StatefulWidget {
  final HostProfile host;

  const VideoCallScreen({super.key, required this.host});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  Timer? _callTimer;
  Timer? _connectTimer;

  bool _connected = false;
  bool _muted = false;
  bool _cameraOn = true;
  bool _glowFilter = true;
  bool _isEnding = false;

  int _secondsElapsed = 0;
  double _demoSpentThisCall = 0;
  String? _lastGiftBanner;

  @override
  void initState() {
    super.initState();

    _connectTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted || _isEnding) return;

      setState(() => _connected = true);
      _startTicker();
    });
  }

  void _startTicker() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isEnding) {
        timer.cancel();
        return;
      }

      setState(() => _secondsElapsed++);

      if (_secondsElapsed % 10 == 0) {
        final chunk = widget.host.videoRatePerMin / 6.0;

        final ok = context.read<AppState>().deductDemoCharge(
          amount: chunk,
          title: 'Video Call with ${widget.host.name}',
          subtitle: 'Demo billing pulse • 10s interval',
          type: TransactionType.videoCall,
        );

        if (ok) {
          setState(() => _demoSpentThisCall += chunk);
        } else {
          _endCall(reason: 'Demo wallet balance depleted');
        }
      }
    });
  }

  @override
  void dispose() {
    _callTimer?.cancel();
    _connectTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _sendDemoGift(String giftName, double cost) {
    if (_isEnding) return;

    final ok = context.read<AppState>().sendVirtualGift(
      widget.host.id,
      giftName,
      cost,
    );

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Insufficient Demo Wallet balance for this virtual gift.',
          ),
        ),
      );
      return;
    }

    setState(() => _lastGiftBanner = 'Sent $giftName (₹${cost.toInt()})');

    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        setState(() => _lastGiftBanner = null);
      }
    });
  }

  void _endCall({String? reason}) {
    if (_isEnding || !mounted) return;

    _isEnding = true;
    _callTimer?.cancel();
    _connectTimer?.cancel();

    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Demo Video Call Ended'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (reason != null) ...[
              Text(
                reason,
                style: const TextStyle(
                  color: AppColors.rosePink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
            ],
            Text('Companion: ${widget.host.name}'),
            Text('Duration: ${_formatDuration(_secondsElapsed)}'),
            Text(
              'Demo Coins Used: ₹${_demoSpentThisCall.toStringAsFixed(1)}',
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final balance = context.watch<AppState>().walletBalance;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _glowFilter
                ? const [
                    Color(0xFF2E1065),
                    Color(0xFF701A75),
                    Color(0xFF9D174D),
                  ]
                : const [
                    Color(0xFF140726),
                    Color(0xFF241042),
                    Color(0xFF3B0764),
                  ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.35),
                          width: 2,
                        ),
                      ),
                      child: HostAvatar(
                        host: widget.host,
                        size: 132,
                        showStatusDot: false,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      widget.host.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _connected
                          ? 'Simulated HD Video • ${_formatDuration(_secondsElapsed)}'
                          : 'Establishing Demo Video Stream...',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.86),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        widget.host.moodTag,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Positioned(
                top: 12,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: AppColors.vibrantPink,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'DEMO VIDEO • ₹${widget.host.videoRatePerMin.toInt()}/m',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Bal: ₹${balance.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Positioned(
                top: 64,
                right: 16,
                child: Container(
                  width: 96,
                  height: 132,
                  decoration: BoxDecoration(
                    gradient: AppGradients.primary,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.65),
                      width: 1.8,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.35),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _cameraOn
                              ? Icons.face_retouching_natural_rounded
                              : Icons.videocam_off_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _cameraOn ? 'You (Demo)' : 'Cam Off',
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

              if (_lastGiftBanner != null)
                Positioned(
                  bottom: 136,
                  left: 24,
                  right: 24,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppGradients.primary,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Text(
                        _lastGiftBanner!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),

              Positioned(
                left: 16,
                right: 16,
                bottom: 18,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.42),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _VideoBtn(
                        icon: _muted
                            ? Icons.mic_off_rounded
                            : Icons.mic_rounded,
                        active: _muted,
                        onTap: () => setState(() => _muted = !_muted),
                      ),
                      _VideoBtn(
                        icon: _cameraOn
                            ? Icons.videocam_rounded
                            : Icons.videocam_off_rounded,
                        active: !_cameraOn,
                        onTap: () => setState(() => _cameraOn = !_cameraOn),
                      ),
                      _VideoBtn(
                        icon: Icons.auto_awesome_rounded,
                        active: _glowFilter,
                        onTap: () =>
                            setState(() => _glowFilter = !_glowFilter),
                      ),
                      _VideoBtn(
                        icon: Icons.card_giftcard_rounded,
                        active: false,
                        onTap: () => _sendDemoGift('Purple Heart', 25),
                      ),
                      GestureDetector(
                        onTap: _endCall,
                        child: Container(
                          width: 54,
                          height: 54,
                          decoration: const BoxDecoration(
                            color: AppColors.rosePink,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.call_end_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _VideoBtn extends StatelessWidget {
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _VideoBtn({
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: active
              ? AppColors.vibrantPink
              : Colors.white.withValues(alpha: 0.16),
        ),
        child: Icon(icon, color: Colors.white, size: 22),
      ),
    );
  }
}
