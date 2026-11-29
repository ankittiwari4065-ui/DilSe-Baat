import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/host_model.dart';
import '../models/transaction_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/host_avatar.dart';
import 'chat_screen.dart';

class AudioCallScreen extends StatefulWidget {
  final HostProfile host;

  const AudioCallScreen({super.key, required this.host});

  @override
  State<AudioCallScreen> createState() => _AudioCallScreenState();
}

class _AudioCallScreenState extends State<AudioCallScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  Timer? _callTimer;
  Timer? _connectTimer;

  bool _isConnected = false;
  bool _isMuted = false;
  bool _isSpeakerOn = false;
  int _secondsElapsed = 0;
  double _demoSpentThisCall = 0;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _connectTimer = Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _isConnected = true);
      _startCallTicker();
    });
  }

  void _startCallTicker() {
    _callTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _secondsElapsed++;
      });

      // Simulated per-minute billing tick every 10 seconds in demo mode (1/6th of per-min rate)
      if (_secondsElapsed % 10 == 0) {
        final chunk = widget.host.audioRatePerMin / 6.0;
        final ok = context.read<AppState>().deductDemoCharge(
              amount: chunk,
              title: 'Audio Call with ${widget.host.name}',
              subtitle: 'Demo billing pulse • 10s interval',
              type: TransactionType.audioCall,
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
    _pulseController.dispose();
    _callTimer?.cancel();
    _connectTimer?.cancel();
    super.dispose();
  }

  String _formatDuration(int totalSeconds) {
    final mins = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final secs = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _endCall({String? reason}) {
    _callTimer?.cancel();
    _connectTimer?.cancel();
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('Demo Audio Call Ended'),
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
            Text('Demo Coins Used: ₹${_demoSpentThisCall.toStringAsFixed(1)}'),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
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
        decoration: const BoxDecoration(gradient: AppGradients.callBackdrop),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.graphic_eq_rounded,
                            color: AppColors.vibrantPink,
                            size: 16,
                          ),
                          SizedBox(width: 6),
                          Text(
                            'DEMO AUDIO CALL',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'Demo Bal: ₹${balance.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                AnimatedBuilder(
                  animation: _pulseController,
                  builder: (context, child) {
                    final scale = 1.0 + (_pulseController.value * 0.28);
                    final opacity = (1.0 - _pulseController.value) * 0.45;
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        Transform.scale(
                          scale: scale,
                          child: Container(
                            width: 148,
                            height: 148,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.vibrantPink.withOpacity(opacity),
                            ),
                          ),
                        ),
                        child!,
                      ],
                    );
                  },
                  child: HostAvatar(
                    host: widget.host,
                    size: 128,
                    showStatusDot: false,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  widget.host.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _isConnected
                      ? 'Connected (Simulated) • ${_formatDuration(_secondsElapsed)}'
                      : 'Connecting in Demo Mode...',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${widget.host.audioRatePerMin.toStringAsFixed(0)}/min • Demo Used: ₹${_demoSpentThisCall.toStringAsFixed(1)}',
                  style: TextStyle(
                    color: AppColors.vibrantPink.withOpacity(0.95),
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.14),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _CallControlButton(
                        icon: _isMuted
                            ? Icons.mic_off_rounded
                            : Icons.mic_rounded,
                        label: _isMuted ? 'Unmute' : 'Mute',
                        active: _isMuted,
                        onTap: () => setState(() => _isMuted = !_isMuted),
                      ),
                      _CallControlButton(
                        icon: _isSpeakerOn
                            ? Icons.volume_up_rounded
                            : Icons.hearing_rounded,
                        label: 'Speaker',
                        active: _isSpeakerOn,
                        onTap: () =>
                            setState(() => _isSpeakerOn = !_isSpeakerOn),
                      ),
                      _CallControlButton(
                        icon: Icons.chat_bubble_rounded,
                        label: 'Chat',
                        active: false,
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => ChatScreen(hostId: widget.host.id),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                GestureDetector(
                  onTap: () => _endCall(),
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.rosePink,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.rosePink.withOpacity(0.45),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.call_end_rounded,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? AppColors.vibrantPink
                  : Colors.white.withOpacity(0.15),
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
