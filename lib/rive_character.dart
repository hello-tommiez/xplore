import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:rive/rive.dart';

/// Nhân vật trong Office Lobby, chạy bằng Rive.
///
/// File: assets/rive/character.riv, state machine tên [stateMachine], gồm input:
///   - bool    `working`   : nhân vật đang làm việc tại bàn
///   - trigger `celebrate` : ăn mừng khi nhận thưởng
/// Nếu chưa có file .riv, widget hiện nhân vật vẽ tạm bằng Flutter.
class RiveCharacter extends StatefulWidget {
  const RiveCharacter({super.key, required this.working, required this.celebrateTick});

  static const asset = 'assets/rive/character.riv';
  static const stateMachine = 'Office';

  final bool working;
  final int celebrateTick;

  @override
  State<RiveCharacter> createState() => _RiveCharacterState();
}

class _RiveCharacterState extends State<RiveCharacter> {
  Artboard? _artboard;
  SMIBool? _working;
  SMITrigger? _celebrate;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final file = await RiveFile.asset(RiveCharacter.asset);
      final artboard = file.mainArtboard.instance();
      final ctrl = StateMachineController.fromArtboard(artboard, RiveCharacter.stateMachine);
      if (ctrl != null) {
        artboard.addController(ctrl);
        _working = ctrl.findInput<bool>('working') as SMIBool?;
        _celebrate = ctrl.findInput<bool>('celebrate') as SMITrigger?;
        _working?.value = widget.working;
      }
      if (mounted) setState(() => _artboard = artboard);
    } catch (_) {
      // Chưa có character.riv: dùng nhân vật vẽ tạm.
    }
  }

  @override
  void didUpdateWidget(RiveCharacter old) {
    super.didUpdateWidget(old);
    _working?.value = widget.working;
    if (widget.celebrateTick != old.celebrateTick) _celebrate?.fire();
  }

  @override
  Widget build(BuildContext context) {
    final artboard = _artboard;
    if (artboard != null) return Rive(artboard: artboard, fit: BoxFit.contain);
    return _FallbackCharacter(working: widget.working, celebrateTick: widget.celebrateTick);
  }
}

/// Nhân vật + bàn vẽ bằng CustomPaint, có nhún nhẹ khi làm việc và nhảy khi ăn mừng.
class _FallbackCharacter extends StatefulWidget {
  const _FallbackCharacter({required this.working, required this.celebrateTick});
  final bool working;
  final int celebrateTick;

  @override
  State<_FallbackCharacter> createState() => _FallbackCharacterState();
}

class _FallbackCharacterState extends State<_FallbackCharacter> with TickerProviderStateMixin {
  late final _idle = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);
  late final _jump = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

  @override
  void didUpdateWidget(_FallbackCharacter old) {
    super.didUpdateWidget(old);
    if (widget.celebrateTick != old.celebrateTick) _jump.forward(from: 0);
  }

  @override
  void dispose() {
    _idle.dispose();
    _jump.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([_idle, _jump]),
      builder: (_, __) => CustomPaint(
        painter: _OfficePainter(
          bob: widget.working ? _idle.value : 0,
          jump: math.sin(_jump.value * math.pi),
          working: widget.working,
        ),
        size: Size.infinite,
      ),
    );
  }
}

class _OfficePainter extends CustomPainter {
  _OfficePainter({required this.bob, required this.jump, required this.working});
  final double bob, jump;
  final bool working;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / 340, size.height / 316); // scene gốc 680×632, vẽ ở 1/2
    canvas.translate((size.width - 340 * s) / 2, (size.height - 316 * s) / 2);
    canvas.scale(s);
    Paint p(int c) => Paint()..color = Color(c);
    RRect r(double x, double y, double w, double h, double rad) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(rad));

    // Tường + sàn
    canvas.drawRRect(r(0, 0, 340, 316, 24), p(0xFFFFF3D6));
    canvas.drawRect(const Rect.fromLTWH(0, 220, 340, 96), p(0xFFF4D4A9));
    // Bằng khen trên tường
    canvas.drawRRect(r(40, 40, 50, 40, 6), p(0xFFE9B57C));
    canvas.drawRRect(r(46, 46, 38, 28, 4), p(0xFFFFF1BF));
    // Cây xanh
    canvas.drawRRect(r(280, 230, 30, 34, 6), p(0xFFC98B4E));
    canvas.drawCircle(const Offset(295, 210), 26, p(0xFF5CC985));

    // Nhân vật (nhún + nhảy)
    final dy = -bob * 3 - jump * 30;
    canvas.save();
    canvas.translate(0, dy);
    canvas.drawRRect(r(140, 150, 60, 70, 24), p(0xFFFF582D)); // áo
    canvas.drawCircle(const Offset(170, 125), 28, p(0xFFF4D4A9)); // mặt
    canvas.drawArc(Rect.fromCircle(center: const Offset(170, 118), radius: 30), math.pi, math.pi, true,
        p(0xFF26262C)); // tóc
    final eye = p(0xFF26262C);
    canvas.drawCircle(const Offset(160, 130), 3, eye);
    canvas.drawCircle(const Offset(180, 130), 3, eye);
    canvas.drawArc(Rect.fromCircle(center: const Offset(170, 136), radius: 8), 0.2, math.pi - 0.4, false,
        eye..style = PaintingStyle.stroke..strokeWidth = 2.5);
    canvas.restore();

    // Bàn + laptop
    canvas.drawRRect(r(70, 200, 200, 20, 8), p(0xFF895F35));
    canvas.drawRect(const Rect.fromLTWH(90, 220, 14, 60), p(0xFF694829));
    canvas.drawRect(const Rect.fromLTWH(236, 220, 14, 60), p(0xFF694829));
    canvas.drawRRect(r(190, 160, 56, 40, 6), p(0xFF3A3A42));
    canvas.drawRRect(r(194, 164, 48, 32, 4), p(working ? 0xFF6FA6F2 : 0xFF4A4A55));
    // Bảng tên
    canvas.drawRRect(r(130, 204, 80, 12, 4), p(0xFFFFC800));
  }

  @override
  bool shouldRepaint(_OfficePainter old) => old.bob != bob || old.jump != jump || old.working != working;
}
