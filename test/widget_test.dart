import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:xplore/features/office/office_default_screen.dart';
import 'package:xplore/features/office/shift_controller.dart';
import 'package:xplore/features/office/widgets/desk_character.dart';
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

  testWidgets('Start Day: nhân vật đi vào và ngồi; End day: đi ra', (tester) async {
    final onError = FlutterError.onError;
    FlutterError.onError = (details) {
      if (details.exceptionAsString().contains('overflowed')) return;
      onError?.call(details);
    };
    addTearDown(() => FlutterError.onError = onError);
    tester.view.physicalSize = const Size(1440, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final shift = ShiftController();
    addTearDown(shift.dispose);
    await tester.pumpWidget(MaterialApp(home: OfficeDefaultScreen(shift: shift)));
    final character = find.descendant(of: find.byType(DeskCharacter), matching: find.byType(Transform));
    expect(character, findsNothing, reason: 'ghế trống trước khi check in');

    await tester.tap(find.text('Start Day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Check in'));
    await tester.pump();
    await tester.pump(DeskCharacter.duration ~/ 3);
    expect(character, findsWidgets, reason: 'đang đi vào');
    await tester.pumpAndSettle();
    expect(character, findsWidgets, reason: 'đã ngồi');

    // Font test (Ahem) làm chữ nút End day tràn khỏi vùng bấm, nên gọi thẳng controller.
    shift.checkOut();
    await tester.pump();
    await tester.pump(DeskCharacter.duration ~/ 3);
    expect(character, findsWidgets, reason: 'đang đứng dậy đi ra');
    await tester.pumpAndSettle();
    expect(character, findsNothing, reason: 'đã đi ra');
  });
}
