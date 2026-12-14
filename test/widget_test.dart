import 'package:flutter_test/flutter_test.dart';

import 'package:digitra/main.dart';

void main() {
  testWidgets('app renders and shows the Rust bridge result', (tester) async {
    await tester.pumpWidget(const MyApp(greeting: 'Hello, Digitra!'));

    expect(find.text('Digitra'), findsOneWidget);
    expect(find.textContaining('Hello, Digitra!'), findsOneWidget);
  });
}
