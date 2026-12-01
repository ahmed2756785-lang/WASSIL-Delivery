import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wassil_delivery/main.dart';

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
}
