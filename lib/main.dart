import 'package:flutter/material.dart';

import 'controllers/login_controller.dart';
import 'core/theme/mangata_theme.dart';
import 'repositories/auth_repository.dart';
import 'views/home_view.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MangataApp(loginController: LoginController(AuthRepository())));
}

class MangataApp extends StatelessWidget {
  const MangataApp({super.key, required this.loginController});

  final LoginController loginController;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MANGATA',
      debugShowCheckedModeBanner: false,
      theme: MangataTheme.dark,
      home: HomeView(loginController: loginController),
    );
  }
}
