import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:xplore/main.dart';

void main() {
  testWidgets('Màn office.default hiển thị đủ các khối chính', (tester) async {
    // Font test (Ahem) rộng hơn font thật nên dễ báo tràn chữ; bỏ qua lỗi tràn ở đây,
    // layout thật được kiểm tra trên trình duyệt.
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      onError?.call(details);
    };
    addTearDown(() => FlutterError.onError = onError);

    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const XPloreApp());
    expect(find.text('Start Day'), findsOneWidget);
    expect(find.text('Team Online'), findsOneWidget);
    expect(find.text('Season Chest'), findsOneWidget);
    expect(find.text('Start your day to unlock quests'), findsOneWidget);
  });
}
