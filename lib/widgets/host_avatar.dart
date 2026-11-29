import 'package:flutter/material.dart';
import '../models/host_model.dart';
import '../theme/app_theme.dart';

class HostAvatar extends StatelessWidget {
  final HostProfile host;
  final double size;
  final bool showStatusDot;

  const HostAvatar({
    super.key,
    required this.host,
    this.size = 58,
    this.showStatusDot = true,
  });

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

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final baseColor = Color(host.avatarColorHex);
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: size,
            height: size,
            padding: const EdgeInsets.all(2.5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: host.status == HostStatus.online
                  ? AppGradients.primary
                  : LinearGradient(
                      colors: [
                        baseColor.withOpacity(0.5),
                        baseColor.withOpacity(0.25),
                      ],
                    ),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    baseColor,
                    Color.lerp(baseColor, AppColors.deepPurple, 0.35)!,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Center(
                child: Text(
                  _initials(host.name),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: size * 0.34,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
          ),
          if (showStatusDot)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: size * 0.28,
                height: size * 0.28,
                decoration: BoxDecoration(
                  color: _statusColor(host.status),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
