import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:customer_app/main.dart';

void main() {
  setUp(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  testWidgets('splash, onboarding, and local login reach the customer app', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StyleSathiApp());
    expect(find.text('STYLE SATHI'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.textContaining('Experience The Future'), findsOneWidget);

    await tester.tap(find.text('Skip Tour'));
    await tester.pumpAndSettle();
    expect(find.text('Email or Number'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey<String>('auth-email')),
      'customer@stylesathi.local',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('auth-password')),
      'secure-demo',
    );
    await tester.tap(find.byKey(const ValueKey<String>('auth-submit')));
    await tester.pumpAndSettle();

    expect(find.text('Find Your'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('sign-up validates and creates a local customer session', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2160);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const StyleSathiApp());
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip Tour'));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const ValueKey<String>('auth-switch')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey<String>('auth-name')),
      'Tahir',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('auth-email')),
      'tahir@stylesathi.local',
    );
    await tester.enterText(
      find.byKey(const ValueKey<String>('auth-password')),
      'secure-demo',
    );
    await tester.tap(find.byKey(const ValueKey<String>('auth-submit')));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Person'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome Back, Tahir!'), findsOneWidget);
  });
}
