import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../shift_controller.dart';

/// Nhân vật tại bàn (Figma xplore/workstation › character, 256×496).
///
/// - Start Day (vào [ShiftPhase.working]): đi từ mép phải scene vào sau bàn rồi ngồi xuống.
/// - End day (rời working): chạy ngược, đứng dậy và đi ra khỏi scene.
/// - Chưa check in / đã hết ngày: ghế trống (giống Figma 01 và 05b).
///
/// Đặt widget này phủ ngang office scene, top = top của workstation, cao 496.
/// Thứ tự lớp: sau ghế, trước bàn (để bàn che phần hông như Figma 03).
class DeskCharacter extends StatefulWidget {
  const DeskCharacter({super.key, required this.phase});

  final ShiftPhase phase;

  /// Toạ độ left của nhân vật khi đã ngồi, trong office scene (workstation 100 + 123).
  static const seatLeft = 223.0;

  /// Toạ độ left lúc bắt đầu bước vào: nằm ngoài mép phải scene (680).
  static const entryLeft = 700.0;

  static const duration = Duration(milliseconds: 2600);

  @override
  State<DeskCharacter> createState() => _DeskCharacterState();
}

class _DeskCharacterState extends State<DeskCharacter> with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: DeskCharacter.duration,
    value: widget.phase == ShiftPhase.working ? 1 : 0,
  );

  @override
  void didUpdateWidget(DeskCharacter old) {
    super.didUpdateWidget(old);
    final was = old.phase == ShiftPhase.working;
    final isNow = widget.phase == ShiftPhase.working;
    if (was == isNow) return;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _ctrl.value = isNow ? 1 : 0;
    } else if (isNow) {
      _ctrl.forward(from: 0);
    } else {
      _ctrl.reverse();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        if (_ctrl.value == 0) return const SizedBox.shrink();
        final pose = _Pose.at(_ctrl.value);
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: pose.left,
              top: 0,
              width: 256,
              height: 496,
              child: Transform.rotate(
                angle: pose.lean,
                alignment: Alignment.bottomCenter,
                child: _CharacterBody(pose: pose),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Tư thế nhân vật tại thời điểm t ∈ [0, 1] của timeline.
///
/// 0.00–0.66  đi bộ từ [DeskCharacter.entryLeft] tới [DeskCharacter.seatLeft] (bước chân luân phiên, nhún người)
/// 0.66–0.72  dừng lại
/// 0.72–1.00  ngồi xuống: hạ người [_standLift]px, có nảy nhẹ (easeOutBack)
class _Pose {
  const _Pose({
    required this.left,
    required this.lift,
    required this.bob,
    required this.liftLeft,
    required this.liftRight,
    required this.lean,
  });

  static const _walkEnd = 0.66;
  static const _sitStart = 0.72;

  /// Khi đứng, hông cao hơn tư thế ngồi trong Figma bao nhiêu px.
  static const _standLift = 22.0;

  /// Quãng đường cho mỗi bước chân.
  static const _stepLength = 56.0;

  factory _Pose.at(double t) {
    final w = Curves.easeOut.transform((t / _walkEnd).clamp(0.0, 1.0));
    final left = lerpDouble(DeskCharacter.entryLeft, DeskCharacter.seatLeft, w)!;

    // Pha bước theo quãng đường đã đi, để chân khớp với tốc độ di chuyển.
    final travelled = DeskCharacter.entryLeft - left;
    final phase = travelled / _stepLength * math.pi;
    // Bước nhỏ dần khi tới ghế.
    final stepping = ((1 - w) * 6).clamp(0.0, 1.0);
    final swing = math.sin(phase);

    final s = ((t - _sitStart) / (1 - _sitStart)).clamp(0.0, 1.0);
    final lift = _standLift * (1 - Curves.easeOutBack.transform(s));

    return _Pose(
      left: left,
      lift: lift,
      bob: 3 * stepping * swing.abs(),
      liftLeft: 10 * stepping * math.max(0, swing),
      liftRight: 10 * stepping * math.max(0, -swing),
      lean: -0.035 * stepping,
    );
  }

  final double left;
  final double lift;
  final double bob;
  final double liftLeft;
  final double liftRight;
  final double lean;
}

/// Các phần của nhân vật, toạ độ theo frame character 256×496 trong Figma.
class _CharacterBody extends StatelessWidget {
  const _CharacterBody({required this.pose});

  final _Pose pose;

  static const _pants = Color(0xFF3266AB);
  static const _shadow = Color(0x1F26262C);
  static const _dir = 'assets/images/office';

  @override
  Widget build(BuildContext context) {
    final lift = pose.lift;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        // Bóng dưới chân.
        Positioned(
          left: 65.6,
          top: 477.6,
          width: 124.8,
          height: 11.2,
          child: const DecoratedBox(decoration: ShapeDecoration(color: _shadow, shape: OvalBorder())),
        ),
        ..._leg(pantLeft: 86.4, shoeLeft: 80, shoe: 'char_shoe_left', raise: pose.liftLeft),
        ..._leg(pantLeft: 134.4, shoeLeft: 131.2, shoe: 'char_shoe_right', raise: pose.liftRight),
        // Hông.
        Positioned(
          left: 80,
          top: 313.6 - lift,
          width: 96,
          height: 56,
          child: DecoratedBox(
            decoration: BoxDecoration(color: _pants, borderRadius: BorderRadius.circular(20.8)),
          ),
        ),
        // Thân trên: cổ, áo, đầu, mặt, tóc, tay.
        Positioned(
          left: 0,
          top: -lift - pose.bob,
          width: 256,
          height: 496,
          child: SvgPicture.asset('$_dir/char_upper.svg'),
        ),
      ],
    );
  }

  /// Ống quần nối từ hông xuống giày: dài ra khi đứng, ngắn lại khi nhấc chân.
  List<Widget> _leg({
    required double pantLeft,
    required double shoeLeft,
    required String shoe,
    required double raise,
  }) {
    final top = 352 - pose.lift;
    final bottom = 470.4 - raise;
    return [
      Positioned(
        left: pantLeft,
        top: top,
        width: 35.2,
        height: bottom - top,
        child: DecoratedBox(
          decoration: BoxDecoration(color: _pants, borderRadius: BorderRadius.circular(14.4)),
        ),
      ),
      Positioned(
        left: shoeLeft,
        top: 459.2 - raise,
        width: 44.8,
        height: 22.4,
        child: SvgPicture.asset('$_dir/$shoe.svg'),
      ),
    ];
  }
}
