// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';
import 'package:usul_anggaran/features/auth/data/auth_service.dart';
import 'package:usul_anggaran/features/auth/presentation/login_screen.dart';

void main() {
  testWidgets('menampilkan desain login tanpa overflow di layar kecil',
      (tester) async {
    tester.view.physicalSize = const Size(320, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authService: AuthService(
            baseUrl: 'http://localhost:5000',
            client: MockClient((_) async => throw StateError('unexpected')),
          ),
          onLogin: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Usul Anggaran'), findsOneWidget);
    expect(find.text('Masuk ke Akun Anda'), findsOneWidget);
    expect(find.text('Ingat Saya'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
