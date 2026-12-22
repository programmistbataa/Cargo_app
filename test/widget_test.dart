import 'package:cargo_app/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('апп нээгдэхэд нэр харагдана', (tester) async {
    await tester.pumpWidget(const CargoApp());
    expect(find.text('CARGO'), findsOneWidget);
  });
}
