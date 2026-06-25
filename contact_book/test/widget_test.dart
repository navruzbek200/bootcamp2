import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:contact_book/main.dart';
import 'package:contact_book/providers/contact_provider.dart';

void main() {
  testWidgets('App starts and shows Kontaktlar', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ContactProvider(),
        child: const ContactBookApp(),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Kontaktlar'), findsOneWidget);
  });
}
