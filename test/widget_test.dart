import 'package:flutter_test/flutter_test.dart';

import 'package:xplore/main.dart';

void main() {
  testWidgets('Office Lobby hiển thị và Check in được', (tester) async {
    await tester.pumpWidget(const XPloreApp());
    expect(find.text('Check in'), findsOneWidget);

    await tester.tap(find.text('Check in'));
    await tester.pump();
    expect(find.text('End day'), findsOneWidget);
  });
}
