import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';
import 'screens/main_shell.dart';

void main() {
WidgetsFlutterBinding.ensureInitialized();

runApp(
ChangeNotifierProvider(
create: (_) => AppState(),
child: const DilSeBaat(),
),
);
}

class DilSeBaat extends StatelessWidget {
const DilSeBaat({super.key});

@override
Widget build(BuildContext context) {
return MaterialApp(
debugShowCheckedModeBanner: false,
title: 'DilSe Baat',
theme: AppTheme.lightTheme,
home: Consumer<AppState>(
builder: (context, appState, child) {
if (appState.isLoggedIn) {
return const MainShell();
}

      return const LoginScreen();
    },
  ),
);

}
}
