import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'screens/login_screen.dart';

void main() {
WidgetsFlutterBinding.ensureInitialized();
runApp(const DilSeBaat());
}

class DilSeBaat extends StatelessWidget {
const DilSeBaat({super.key});

@override
Widget build(BuildContext context) {
return ChangeNotifierProvider(
create: (_) => AppState(),
child: MaterialApp(
debugShowCheckedModeBanner: false,
title: 'DilSe Baat',
theme: AppTheme.lightTheme,
home: const LoginScreen(),
),
);
}
}
