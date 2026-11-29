import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user_model.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'admin_dashboard_screen.dart';
import 'chats_list_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'wallet_screen.dart';

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final isAdmin = appState.currentUser?.role == UserRole.admin;
    final unread = appState.totalUnreadMessages;

    final screens = <Widget>[
      const HomeScreen(),
      const ChatsListScreen(),
      const WalletScreen(),
      const ProfileScreen(),
      if (isAdmin) const AdminDashboardScreen(),
    ];

    final currentIndex =
        appState.selectedTabIndex.clamp(0, screens.length - 1);

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.deepPurple.withOpacity(0.08),
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: appState.setTabIndex,
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(
                Icons.explore_rounded,
                color: AppColors.primaryPurple,
              ),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: unread > 0,
                backgroundColor: AppColors.vibrantPink,
                label: Text('$unread'),
                child: const Icon(Icons.chat_bubble_outline_rounded),
              ),
              selectedIcon: Badge(
                isLabelVisible: unread > 0,
                backgroundColor: AppColors.vibrantPink,
                label: Text('$unread'),
                child: const Icon(
                  Icons.chat_bubble_rounded,
                  color: AppColors.primaryPurple,
                ),
              ),
              label: 'Chat',
            ),
            const NavigationDestination(
              icon: Icon(Icons.account_balance_wallet_outlined),
              selectedIcon: Icon(
                Icons.account_balance_wallet_rounded,
                color: AppColors.primaryPurple,
              ),
              label: 'Wallet',
            ),
            const NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(
                Icons.person_rounded,
                color: AppColors.primaryPurple,
              ),
              label: 'Profile',
            ),
            if (isAdmin)
              const NavigationDestination(
                icon: Icon(Icons.admin_panel_settings_outlined),
                selectedIcon: Icon(
                  Icons.admin_panel_settings_rounded,
                  color: AppColors.vibrantPink,
                ),
                label: 'Admin',
              ),
          ],
        ),
      ),
    );
  }
}
