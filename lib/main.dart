import 'package:flutter/material.dart';

import 'core/theme/xplore_theme.dart';
import 'features/office/office_default_screen.dart';
import 'game_state.dart';
import 'rive_character.dart';

// Màu lấy từ design tokens XPlore (TM Semantic, brand mode XPlore).
const orange = Color(0xFFFF582D);
const orangeDark = Color(0xFFB22C00);
const cream = Color(0xFFFFF5EF);
const ink = Color(0xFF2F2F2F);
const coin = Color(0xFFFFC800);
const xpPurple = Color(0xFF8B66EE);
const green = Color(0xFF4BB875);

void main() => runApp(const XPloreApp());

class XPloreApp extends StatelessWidget {
  const XPloreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'XPlore',
      debugShowCheckedModeBanner: false,
      theme: buildXploreTheme(),
      home: const OfficeDefaultScreen(),
    );
  }
}

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> {
  final game = GameState();

  void _toast(String msg) {
    if (msg.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(msg), backgroundColor: ink, behavior: SnackBarBehavior.floating));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: game,
          builder: (context, _) {
            final lobby = _Lobby(game: game);
            final side = _QuestPanel(game: game, onReward: _toast);
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _TopBar(game: game),
                  const SizedBox(height: 16),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (_, c) => c.maxWidth > 760
                          ? Row(children: [
                              Expanded(flex: 3, child: lobby),
                              const SizedBox(width: 16),
                              Expanded(flex: 2, child: side),
                            ])
                          : Column(children: [
                              Expanded(child: lobby),
                              const SizedBox(height: 16),
                              Expanded(child: side),
                            ]),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Row(
        children: [
          Text('XPlore', style: Theme.of(context).textTheme.titleLarge?.copyWith(color: orange)),
          const SizedBox(width: 24),
          Text('Lv ${game.level}', style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: game.levelProgress,
                minHeight: 10,
                color: xpPurple,
                backgroundColor: const Color(0xFFCDBDFF),
              ),
            ),
          ),
          const SizedBox(width: 16),
          _Stat(icon: Icons.local_fire_department, color: orange, label: '${game.streak}/7'),
          _Stat(icon: Icons.monetization_on, color: coin, label: '${game.boon}'),
          _Stat(icon: Icons.card_giftcard, color: green, label: '${game.giftBoon}'),
        ],
      ),
    );
  }
}

class _Lobby extends StatelessWidget {
  const _Lobby({required this.game});
  final GameState game;

  @override
  Widget build(BuildContext context) {
    final (label, action) = switch (game.phase) {
      DayPhase.notStarted => ('Check in', game.checkIn),
      DayPhase.working => ('End day', game.endDay),
      DayPhase.ended => ('Ngày mới', game.nextDay),
    };
    return _Card(
      child: Column(
        children: [
          Expanded(child: RiveCharacter(working: game.working, celebrateTick: game.celebrateTick)),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              style: FilledButton.styleFrom(backgroundColor: orange),
              onPressed: action,
              child: Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestPanel extends StatelessWidget {
  const _QuestPanel({required this.game, required this.onReward});
  final GameState game;
  final void Function(String) onReward;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quest hôm nay', style: Theme.of(context).textTheme.titleMedium),
          if (!game.working)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(game.phase == DayPhase.ended ? 'Đã kết thúc ngày.' : 'Check in để nhận quest.',
                  style: const TextStyle(color: Color(0xFF5E5E5E))),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: [
                for (final q in game.quests)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(q.done ? Icons.check_circle : Icons.flag_outlined,
                        color: q.done ? green : orangeDark),
                    title: Text(q.title,
                        style: TextStyle(decoration: q.done ? TextDecoration.lineThrough : null)),
                    subtitle: Text('+${q.boon} Boon · +${q.xp} XP'),
                    trailing: q.done
                        ? null
                        : OutlinedButton(
                            onPressed: game.working ? () => onReward(game.submit(q)) : null,
                            child: const Text('Nộp'),
                          ),
                  ),
              ],
            ),
          ),
          const Divider(),
          Row(
            children: [
              const Icon(Icons.inventory_2, color: orangeDark),
              const SizedBox(width: 8),
              Expanded(
                child: LinearProgressIndicator(
                  value: game.seasonProgress / GameState.seasonGoal,
                  minHeight: 8,
                  color: coin,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.tonal(
                onPressed: game.chestReady ? () => onReward(game.openChest()) : null,
                child: Text('Mở rương ${game.seasonProgress}/${GameState.seasonGoal}'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.icon, required this.color, required this.label});
  final IconData icon;
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Row(children: [
          Icon(icon, color: color),
          const SizedBox(width: 4),
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        ]),
      );
}

/// Thẻ "chunky": viền + bóng đặc ở đáy, kiểu flat vector.
class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE6E6E6), width: 2),
          boxShadow: const [BoxShadow(color: Color(0xFFE6E6E6), offset: Offset(0, 4))],
        ),
        child: child,
      );
}
