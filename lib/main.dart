import 'package:flutter/material.dart';

void main() => runApp(const DilSeBaat());

class DilSeBaat extends StatelessWidget {
  const DilSeBaat({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'DilSe Baat',
    theme: ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
      useMaterial3: true,
    ),
    home: const LoginPage(),
  );
}

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.purple, Colors.pink],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.favorite, size: 80, color: Colors.white),
            const Text(
              'DilSe Baat',
              style: TextStyle(
                fontSize: 35,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Text(
              'Dil ki baat, apno ke saath',
              style: TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 30),
            const TextField(
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                hintText: 'Mobile Number',
                prefixIcon: Icon(Icons.phone),
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MainPage()),
                ),
                child: const Text('Demo Login'),
              ),
            ),
            const Text(
              'Demo only - Real OTP connected nahi hai',
              style: TextStyle(color: Colors.white, fontSize: 11),
            ),
          ],
        ),
      ),
    ),
  );
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int selected = 0;

  final pages = const [
    HomeTab(),
    ChatTab(),
    WalletTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) => Scaffold(
    body: pages[selected],
    bottomNavigationBar: NavigationBar(
      selectedIndex: selected,
      onDestinationSelected: (i) => setState(() => selected = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.chat), label: 'Chat'),
        NavigationDestination(icon: Icon(Icons.wallet), label: 'Wallet'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Profile'),
      ],
    ),
  );
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  Widget tile(
    BuildContext context,
    IconData icon,
    String title,
    String info,
  ) => Card(
    child: ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => title == 'Referral'
              ? const ReferralPage()
              : FeaturePage(title: title, info: info),
        ),
      ),
      leading: Icon(icon, color: Colors.purple, size: 32),
      title: Text(title),
      subtitle: Text(info),
      trailing: const Icon(Icons.arrow_forward_ios),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('DilSe Baat ❤️'),
      backgroundColor: Colors.purple,
      foregroundColor: Colors.white,
    ),
    body: ListView(
      padding: const EdgeInsets.all(15),
      children: [
        const Text(
          'Welcome to DilSe Baat!',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 15),
        tile(context, Icons.call, 'Audio Call', '₹5 per minute'),
        tile(context, Icons.video_call, 'Video Call', '₹25 per minute'),
        tile(context, Icons.chat, 'Chat', '₹5 per 10 messages'),
        tile(context, Icons.people, 'Referral', 'Earn ₹25 per successful referral'),
        tile(context, Icons.wallet, 'My Wallet', 'View Balance'),
        tile(context, Icons.person, 'My Profile', 'Account Details'),
      ],
    ),
  );
}

class FeaturePage extends StatelessWidget {
  final String title;
  final String info;

  const FeaturePage({
    super.key,
    required this.title,
    required this.info,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(title),
      backgroundColor: Colors.purple,
      foregroundColor: Colors.white,
    ),
    body: Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            title == 'Audio Call'
                ? Icons.call
                : title == 'Video Call'
                    ? Icons.video_call
                    : title == 'Chat'
                        ? Icons.chat
                        : Icons.favorite,
            color: Colors.purple,
            size: 65,
          ),
          const SizedBox(height: 15),
          Text(title, style: const TextStyle(fontSize: 27)),
          Text(info),
          const SizedBox(height: 15),
          const Text('Demo screen - Service not connected'),
          const SizedBox(height: 15),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back'),
          ),
        ],
      ),
    ),
  );
}

class ReferralPage extends StatelessWidget {
  const ReferralPage({super.key});

  Widget infoCard(String title, String value, IconData icon) => Card(
    child: ListTile(
      leading: Icon(icon, color: Colors.purple, size: 30),
      title: Text(title),
      trailing: Text(
        value,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Referral Program'),
      backgroundColor: Colors.purple,
      foregroundColor: Colors.white,
    ),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.purple, Colors.pink],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            children: [
              Icon(Icons.card_giftcard, color: Colors.white, size: 55),
              SizedBox(height: 10),
              Text(
                'Invite Friends & Earn',
                style: TextStyle(color: Colors.white, fontSize: 22),
              ),
              SizedBox(height: 8),
              Text(
                '₹25',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Per Successful Referral',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Your Referral Code',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const SelectableText(
          'DILSE25',
          style: TextStyle(
            fontSize: 24,
            color: Colors.purple,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        const Text(
          'Your Referral Link (Demo)',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const SelectableText(
          'https://dilsebaat.example/ref/DILSE25',
        ),
        const SizedBox(height: 20),
        infoCard('Successful Referrals', '0', Icons.people),
        infoCard('Total Referral Bonus', '₹0', Icons.wallet),
        const SizedBox(height: 15),
        const Text(
          'How to Earn ₹25',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const ListTile(
          leading: Icon(Icons.looks_one, color: Colors.purple),
          title: Text('Friend downloads using your referral link.'),
        ),
        const ListTile(
          leading: Icon(Icons.looks_two, color: Colors.purple),
          title: Text('Friend pays ₹125 and receives ₹100 recharge.'),
        ),
        const ListTile(
          leading: Icon(Icons.looks_3, color: Colors.purple),
          title: Text('Payment is verified by the server.'),
        ),
        const ListTile(
          leading: Icon(Icons.card_giftcard, color: Colors.purple),
          title: Text('You receive ₹25 referral bonus.'),
        ),
        const SizedBox(height: 12),
        const Text(
          'Demo only. Referral link and bonus are not connected '
          'to a real server.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      ],
    ),
  );
}

class WalletTab extends StatelessWidget {
  const WalletTab({super.key});

  Widget balance(String title, String amount, IconData icon) => Card(
    child: ListTile(
      leading: Icon(icon, color: Colors.purple, size: 30),
      title: Text(title),
      trailing: Text(
        amount,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My Wallet'),
      backgroundColor: Colors.purple,
      foregroundColor: Colors.white,
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(25),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Colors.purple, Colors.pink],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Column(
            children: [
              Text(
                'Total Withdrawable (Demo)',
                style: TextStyle(color: Colors.white),
              ),
              SizedBox(height: 10),
              Text(
                '₹1,100',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 35,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Recharge Balance',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        balance('Add Amount', '₹100', Icons.wallet),
        const SizedBox(height: 15),
        const Text(
          'Withdraw Wallet',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        balance('Referral Amount', '₹500', Icons.people),
        balance('Call/Chat Earnings', '₹600', Icons.call),
        const SizedBox(height: 12),
        const Text(
          'Minimum withdrawal: ₹1,000',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        ElevatedButton(
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Demo only - No transfer connected'),
            ),
          ),
          child: const Text('Withdraw (Demo)'),
        ),
        const Text(
          'Sample amounts only. Recharge balance cannot be withdrawn.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      ],
    ),
  );
}

class ChatTab extends StatelessWidget {
  const ChatTab({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Chat'),
      backgroundColor: Colors.purple,
      foregroundColor: Colors.white,
    ),
    body: const Center(
      child: Text(
        'Your Chats\nDemo - Messaging not connected',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 22),
      ),
    ),
  );
}

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('My Profile'),
      backgroundColor: Colors.purple,
      foregroundColor: Colors.white,
    ),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const CircleAvatar(
          radius: 45,
          child: Icon(Icons.person, size: 50),
        ),
        const SizedBox(height: 15),
        const Center(
          child: Text(
            'DilSe Baat User',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
          ),
        ),
        const ListTile(
          leading: Icon(Icons.phone),
          title: Text('Mobile Number'),
          subtitle: Text('Demo Account'),
        ),
        const ListTile(
          leading: Icon(Icons.settings),
          title: Text('Settings'),
        ),
        const ListTile(
          leading: Icon(Icons.help),
          title: Text('Help & Support'),
        ),
        const ListTile(
          leading: Icon(Icons.info),
          title: Text('About DilSe Baat'),
        ),
        const Divider(),
        ListTile(
          leading: const Icon(
            Icons.admin_panel_settings,
            color: Colors.purple,
          ),
          title: const Text('Admin Panel'),
          trailing: const Icon(Icons.arrow_forward_ios),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AdminPage()),
          ),
        ),
      ],
    ),
  );
}

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  void showInfo(BuildContext context, String title) {
    showDialog(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(title),
        content: Text(
          '$title\n\nDemo data abhi server se connected nahi hai.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(d),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget item(BuildContext context, IconData icon, String title) => Card(
    child: ListTile(
      onTap: () => showInfo(context, title),
      leading: Icon(icon, color: Colors.purple, size: 28),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('DilSe Baat Admin'),
      backgroundColor: Colors.purple,
      foregroundColor: Colors.white,
    ),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Admin Dashboard',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
        ),
        item(context, Icons.people, 'Total Users'),
        item(context, Icons.call, 'Total Calls'),
        item(context, Icons.video_call, 'Video Calls'),
        item(context, Icons.wallet, 'Total Earnings'),
        item(context, Icons.card_giftcard, 'Referrals'),
        item(context, Icons.payments, 'Withdrawals'),
        const SizedBox(height: 15),
        const Text(
          'Management',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold),
        ),
        item(context, Icons.manage_accounts, 'User Management'),
        item(context, Icons.history, 'Call Management'),
        item(context, Icons.redeem, 'Referral Management'),
        item(context, Icons.settings, 'App Settings'),
        const SizedBox(height: 15),
        const Text(
          'Demo Admin Panel. Data is not connected to a server.',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
      ],
    ),
  );
}
