import 'package:flutter/foundation.dart';

/// Quest do Leader giao. Thưởng cố định: làm nhanh hơn không được nhiều điểm hơn.
class Quest {
  Quest(this.title, {this.boon = 20, this.xp = 10});
  final String title;
  final int boon;
  final int xp;
  bool done = false;
}

enum DayPhase { notStarted, working, ended }

/// Toàn bộ trạng thái game: check in, quest, Boon, XP, streak, season chest.
class GameState extends ChangeNotifier {
  int boon = 0;
  int giftBoon = 100;
  int xp = 0;
  int level = 1;
  int streak = 0; // số ngày check-in liên tiếp trong tuần (0..7)
  int seasonProgress = 0;
  DayPhase phase = DayPhase.notStarted;

  static const xpPerLevel = 50;
  static const seasonGoal = 5; // số quest để mở Season Chest

  final quests = <Quest>[
    Quest('Thiết kế feature A trong 4h'),
    Quest('Review PR của đồng đội', boon: 10, xp: 5),
    Quest('Viết note họp sprint', boon: 10, xp: 5),
    Quest('Phỏng vấn ứng viên Designer', boon: 30, xp: 15),
  ];

  /// Tăng mỗi khi có sự kiện cần ăn mừng (để widget Rive bắn trigger).
  int celebrateTick = 0;

  bool get working => phase == DayPhase.working;
  bool get chestReady => seasonProgress >= seasonGoal;
  double get levelProgress => xp / xpPerLevel;

  void checkIn() {
    if (phase != DayPhase.notStarted) return;
    phase = DayPhase.working;
    streak = (streak % 7) + 1;
    notifyListeners();
  }

  /// Nộp quest. Trả về thông điệp phần thưởng để hiện toast.
  String submit(Quest q) {
    if (!working || q.done) return '';
    q.done = true;
    boon += q.boon;
    _addXp(q.xp);
    seasonProgress = (seasonProgress + 1).clamp(0, seasonGoal);
    celebrateTick++;
    notifyListeners();
    return '+${q.boon} Boon · +${q.xp} XP';
  }

  String openChest() {
    if (!chestReady) return '';
    seasonProgress = 0;
    boon += 50;
    celebrateTick++;
    notifyListeners();
    return 'Season Chest: +50 Boon';
  }

  void endDay() {
    if (!working) return;
    phase = DayPhase.ended;
    notifyListeners();
  }

  /// Sang ngày mới: reset quest, giữ streak.
  void nextDay() {
    phase = DayPhase.notStarted;
    for (final q in quests) {
      q.done = false;
    }
    notifyListeners();
  }

  void _addXp(int amount) {
    xp += amount;
    // Promotion Gate: thật ra cần review năng lực; bản demo chỉ cộng level.
    while (xp >= xpPerLevel) {
      xp -= xpPerLevel;
      level++;
    }
  }
}
