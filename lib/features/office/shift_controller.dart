import 'package:flutter/material.dart' show TimeOfDay;
import 'package:flutter/widgets.dart';

/// Trạng thái ca làm việc trên shift bar (Figma flow A · Check in, C · End day).
enum ShiftPhase {
  /// 01 · office.default: chưa check in, quest bị khoá.
  beforeCheckIn,

  /// 03 · office.working: đã check in, quest mở.
  working,

  /// 05b · office.day-done: đã check out, quest khoá tới ngày mai.
  dayDone,
}

/// Giữ trạng thái chấm công trong ngày. Chưa nối API: dữ liệu sống trong bộ nhớ.
class ShiftController extends ChangeNotifier {
  ShiftController({
    this.userName = 'Tommiez',
    this.streak = 15,
    this.boon = 620,
    this.shiftStart = const TimeOfDay(hour: 9, minute: 0),
    this.shiftEnd = const TimeOfDay(hour: 18, minute: 0),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final String userName;
  final TimeOfDay shiftStart;
  final TimeOfDay shiftEnd;
  final DateTime Function() _clock;

  /// Số ngày làm việc liên tiếp check in đúng giờ.
  int streak;

  /// Số dư Boon (ví trên navbar, Season Chest).
  int boon;

  /// Boon thưởng mỗi lần check in đúng giờ.
  static const streakBonus = 5;

  /// Mốc streak cách nhau 5 ngày, mỗi mốc thưởng [milestoneReward] Boon.
  static const milestoneStep = 5;
  static const milestoneReward = 50;

  ShiftPhase phase = ShiftPhase.beforeCheckIn;
  DateTime? checkInAt;
  DateTime? checkOutAt;

  /// Boon nhận hôm nay (đã duyệt).
  int boonToday = 0;

  DateTime now() => _clock();

  DateTime _at(TimeOfDay t, [DateTime? day]) {
    final d = day ?? now();
    return DateTime(d.year, d.month, d.day, t.hour, t.minute);
  }

  DateTime get shiftStartToday => _at(shiftStart);
  DateTime get shiftEndToday => _at(shiftEnd);

  /// Số phút trễ so với giờ vào ca (âm = sớm).
  int minutesLate([DateTime? at]) => (at ?? now()).difference(shiftStartToday).inMinutes;

  bool isOnTime([DateTime? at]) => !(at ?? now()).isAfter(shiftStartToday);

  /// Mốc streak kế tiếp (luôn lớn hơn streak hiện tại).
  int nextMilestoneFor(int value) => (value ~/ milestoneStep + 1) * milestoneStep;
  int get nextMilestone => nextMilestoneFor(streak);

  /// Thời gian đã làm (tới lúc check out, hoặc tới hiện tại nếu đang làm).
  Duration get worked {
    final start = checkInAt;
    if (start == null) return Duration.zero;
    return (checkOutAt ?? now()).difference(start);
  }

  bool get isLeavingEarly => now().isBefore(shiftEndToday);

  bool get questsLocked => phase != ShiftPhase.working;

  /// Check in. Trả về true nếu đúng giờ (được cộng streak + Boon).
  bool checkIn() {
    if (phase != ShiftPhase.beforeCheckIn) return false;
    final at = now();
    final onTime = isOnTime(at);
    checkInAt = at;
    phase = ShiftPhase.working;
    if (onTime) {
      streak += 1;
      boon += streakBonus;
      boonToday += streakBonus;
      if (streak % milestoneStep == 0) {
        boon += milestoneReward;
        boonToday += milestoneReward;
      }
    }
    notifyListeners();
    return onTime;
  }

  void checkOut() {
    if (phase != ShiftPhase.working) return;
    checkOutAt = now();
    phase = ShiftPhase.dayDone;
    notifyListeners();
  }
}

/// Đưa [ShiftController] xuống cây widget; widget gọi [ShiftScope.of] sẽ rebuild khi state đổi.
class ShiftScope extends InheritedNotifier<ShiftController> {
  const ShiftScope({super.key, required ShiftController controller, required super.child})
      : super(notifier: controller);

  static ShiftController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ShiftScope>()!.notifier!;
}

// ---------------------------------------------------------------------------
// Định dạng thời gian
// ---------------------------------------------------------------------------

String _two(int v) => v.toString().padLeft(2, '0');

String formatHm(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

String formatTimeOfDay(TimeOfDay t) => '${_two(t.hour)}:${_two(t.minute)}';

/// 8h 03m
String formatDuration(Duration d) {
  final m = d.inMinutes < 0 ? 0 : d.inMinutes;
  return '${m ~/ 60}h ${_two(m % 60)}m';
}

const _weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// Thursday, 26 Nov
String formatDayLong(DateTime t) => '${_weekdays[t.weekday - 1]}, ${t.day} ${_months[t.month - 1]}';
