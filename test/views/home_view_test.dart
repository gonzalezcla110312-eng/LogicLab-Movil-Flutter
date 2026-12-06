import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:logiclab/controllers/login_controller.dart';
import 'package:logiclab/repositories/auth_repository.dart';
import 'package:logiclab/views/home_view.dart';

void main() {
  testWidgets('shows the staff and client panels from the reference screen', (
    tester,
  ) async {
    final controller = LoginController(
      AuthRepository(
        client: MockClient((_) async => throw StateError('Not expected')),
        apiBaseUrl: 'http://127.0.0.1:3001/api',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(home: HomeView(loginController: controller)),
    );

    expect(find.text('Inicio de Sesión'), findsOneWidget);
    expect(find.text('Menú Digital - Cliente'), findsOneWidget);
    expect(find.text('VER MENÚ'), findsOneWidget);
    expect(find.text('REGISTRAR PQRS'), findsOneWidget);
  });
}
