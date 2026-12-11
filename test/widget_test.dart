import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hosting_baba/config/app_config.dart';
import 'package:hosting_baba/widgets/offline_view.dart';

void main() {
  testWidgets('OfflineView renders retry button and triggers callback',
      (WidgetTester tester) async {
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: OfflineView(
            isOffline: true,
            onRetry: () => retried = true,
          ),
        ),
      ),
    );

    expect(find.text('No Internet Connection'), findsOneWidget);
    expect(find.text('Retry Sync'), findsOneWidget);

    await tester.tap(find.text('Retry Sync'));
    await tester.pump();
    expect(retried, isTrue);
  });

  test('AppConfig resolves Hosting Baba service URLs cleanly', () {
    expect(AppConfig.appName, 'Hosting Baba');
    expect(
      AppConfig.resolveUrl('contact'),
      'https://webhostingbaba.com/contact',
    );
    expect(
      AppConfig.resolveUrl('/projects'),
      'https://webhostingbaba.com/projects',
    );
  });
}
