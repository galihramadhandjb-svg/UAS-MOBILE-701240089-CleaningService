
import 'package:flutter_test/flutter_test.dart';
import 'package:madanclean/main.dart';

void main() {
  testWidgets('MadanClean app dapat ditampilkan',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MadanCleanApp());

    expect(find.text('MadanClean'), findsWidgets);
    expect(find.text('Layanan'), findsOneWidget);
    expect(find.text('Pesanan'), findsOneWidget);
    expect(find.text('Profil'), findsOneWidget);
  });
}
