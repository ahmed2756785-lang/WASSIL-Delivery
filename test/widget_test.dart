import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wassil_delivery/main.dart';
import 'package:wassil_delivery/operations_hub.dart';

void main() {
  testWidgets('WASSIL home screen renders delivery services', (tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(create: (_) => AppState(), child: const WassilApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('أهلاً بك! ماذا تريد أن نوصّل؟'), findsOneWidget);
    expect(find.text('مطاعم'), findsWidgets);
    expect(find.text('طرود'), findsWidgets);
  });

  testWidgets('operations hub exposes courier store admin and offers', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OperationsHubPage()));
    expect(find.text('لوحة المندوب'), findsOneWidget);
    expect(find.text('لوحة المتجر'), findsOneWidget);
    expect(find.text('لوحة الإدارة'), findsOneWidget);
    await tester.tap(find.text('العروض'));
    await tester.pumpAndSettle();
    expect(find.text('خصم 10% على أول طلب'), findsOneWidget);
  });
}
