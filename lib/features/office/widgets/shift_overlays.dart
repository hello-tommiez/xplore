import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/theme/xplore_tokens.dart';
import '../shift_controller.dart';

/// Overlay của shift bar:
/// - [StartDayModal]  02 · office.start-day (Figma 356:2430)
/// - [StreakPopover]  04 · office.streak    (Figma 356:3736)
/// - [EndDayModal]    05 · office.end-day   (Figma 356:4410)
/// - [XToast]         xplore/toast          (Figma 354:1171)

Widget _icon(String name, [double size = XSize.iconLg]) =>
    SvgPicture.asset('assets/images/office/$name.svg', width: size, height: size);

TextStyle _c(TextStyle s, Color color) => s.copyWith(color: color);

/// Rebuild mỗi giây để đồng hồ / thời gian làm việc chạy live.
mixin _Ticker<T extends StatefulWidget> on State<T> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// ---------------------------------------------------------------------------
// Primitives
// ---------------------------------------------------------------------------

/// Vùng bấm có con trỏ tay.
class _Tap extends StatelessWidget {
  const _Tap({required this.onTap, required this.child, this.label});
  final VoidCallback? onTap;
  final Widget child;
  final String? label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: MouseRegion(
        cursor: onTap == null ? SystemMouseCursors.basic : SystemMouseCursors.click,
        child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: child),
      ),
    );
  }
}

/// xplore/button size md (40): primary hoặc ghost.
class XButtonMd extends StatefulWidget {
  const XButtonMd.primary({super.key, required this.label, required this.onTap}) : primary = true;
  const XButtonMd.ghost({super.key, required this.label, required this.onTap}) : primary = false;

  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  State<XButtonMd> createState() => _XButtonMdState();
}

class _XButtonMdState extends State<XButtonMd> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.primary;
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: _Tap(
        onTap: widget.onTap,
        label: widget.label,
        child: Container(
          height: XSize.controlMd,
          padding: const EdgeInsets.symmetric(horizontal: XSpace.buttonPaddingXMd),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: p
                ? (_hover ? XPalette.orange600 : XColors.backgroundInteractiveDefault)
                : (_hover ? XColors.backgroundSelected : null),
            borderRadius: BorderRadius.circular(XRadius.card),
            boxShadow: p ? const [BoxShadow(color: XColors.textInteractive, offset: Offset(2, 3))] : null,
          ),
          child: Text(
            widget.label,
            style: _c(XText.bodyMdEmphasis, p ? XColors.textOnInteractive : XColors.textInteractive),
          ),
        ),
      ),
    );
  }
}

/// xplore/dialog-header: tiêu đề + mô tả + nút đóng (ghost icon sm).
class XDialogHeader extends StatelessWidget {
  const XDialogHeader({super.key, required this.title, this.description, required this.onClose});
  final String title;
  final String? description;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: XText.heading4),
              if (description != null) ...[
                const SizedBox(height: XSpace.iconGap),
                Text(description!, style: _c(XText.bodySm, XColors.textSupporting)),
              ],
            ],
          ),
        ),
        const SizedBox(width: XSpace.controlGap),
        _Tap(
          onTap: onClose,
          label: 'Close',
          child: SizedBox.square(dimension: XSize.controlSm, child: Center(child: _icon('icon_close', XSize.iconSm))),
        ),
      ],
    );
  }
}

/// xplore/list-row: icon trong pill 40 · title · meta · trailing.
class XListRow extends StatelessWidget {
  const XListRow({super.key, required this.icon, required this.title, required this.meta, this.trailing});
  final String icon;
  final String title;
  final String meta;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: XColors.backgroundSection,
        borderRadius: BorderRadius.circular(XRadius.control),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: XColors.backgroundCanvas, shape: BoxShape.circle),
            child: _icon(icon),
          ),
          const SizedBox(width: XSpace.controlGap),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: XText.bodyMdEmphasis),
                const SizedBox(height: 2),
                Text(meta, style: _c(XText.bodyXs, XColors.textHint)),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: XSpace.controlGap),
            Text(trailing!, style: XText.bodyMdEmphasis),
          ],
        ],
      ),
    );
  }
}

/// Bề mặt overlay: background/raised, border/interactive, radius/sheet, bóng cứng 0/4.
class _Surface extends StatelessWidget {
  const _Surface({required this.width, required this.children});
  final double width;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(XSpace.modalPadding),
      decoration: BoxDecoration(
        color: XColors.backgroundRaised,
        border: Border.all(color: XColors.borderInteractive),
        borderRadius: BorderRadius.circular(XRadius.sheet),
        boxShadow: const [BoxShadow(color: XColors.textInteractive, offset: Offset(0, 4))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(height: XSpace.formFieldGap),
            children[i],
          ],
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.buttons);
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: XSpace.controlGap),
          buttons[i],
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 02 · office.start-day
// ---------------------------------------------------------------------------

class StartDayModal extends StatefulWidget {
  const StartDayModal({super.key, required this.shift, required this.onClose, required this.onCheckIn});
  final ShiftController shift;
  final VoidCallback onClose;
  final VoidCallback onCheckIn;

  @override
  State<StartDayModal> createState() => _StartDayModalState();
}

class _StartDayModalState extends State<StartDayModal> with _Ticker {
  String _greeting(int hour) => hour < 12
      ? 'Good morning'
      : hour < 18
          ? 'Good afternoon'
          : 'Good evening';

  @override
  Widget build(BuildContext context) {
    final s = widget.shift;
    final now = s.now();
    final late = s.minutesLate(now);
    final onTime = s.isOnTime(now);
    final shiftLabel = 'Shift ${formatTimeOfDay(s.shiftStart)} – ${formatTimeOfDay(s.shiftEnd)}';

    final String status;
    if (!onTime) {
      status = 'Late · ${_minutes(late)}';
    } else if (late == 0) {
      status = 'On time';
    } else {
      status = 'On time · ${_minutes(-late)} early';
    }

    final next = s.streak + 1;
    return _Surface(
      width: 480,
      children: [
        XDialogHeader(
          title: '${_greeting(now.hour)}, ${s.userName}!',
          description: '${formatDayLong(now)} · $shiftLabel',
          onClose: widget.onClose,
        ),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: XColors.backgroundSection,
            borderRadius: BorderRadius.circular(XRadius.sheet),
          ),
          child: Column(
            children: [
              Text(formatHm(now), style: XText.heading3),
              const SizedBox(height: XSpace.iconGap),
              Text(status, style: _c(XText.bodySmEmphasis, onTime ? XColors.textSuccess : XColors.textWarning)),
            ],
          ),
        ),
        onTime
            ? XListRow(
                icon: 'icon_fire',
                title: 'Streak +1 → $next days',
                meta: 'Next milestone: ${s.nextMilestoneFor(next - 1)} days · +${ShiftController.milestoneReward} Boon',
                trailing: '+${ShiftController.streakBonus}',
              )
            : XListRow(
                icon: 'icon_fire',
                title: 'No streak bonus today',
                meta: 'Check in before ${formatTimeOfDay(s.shiftStart)} to grow your ${s.streak}-day streak',
              ),
        const XListRow(icon: 'icon_quest', title: '3 daily quests unlock', meta: 'New set every day at 00:00'),
        _Actions([
          XButtonMd.ghost(label: 'Not now', onTap: widget.onClose),
          XButtonMd.primary(label: 'Check in', onTap: widget.onCheckIn),
        ]),
      ],
    );
  }
}

String _minutes(int m) {
  if (m < 60) return '$m min';
  return formatDuration(Duration(minutes: m));
}

// ---------------------------------------------------------------------------
// 05 · office.end-day
// ---------------------------------------------------------------------------

class EndDayModal extends StatefulWidget {
  const EndDayModal({super.key, required this.shift, required this.onClose, required this.onEndDay});
  final ShiftController shift;
  final VoidCallback onClose;
  final VoidCallback onEndDay;

  @override
  State<EndDayModal> createState() => _EndDayModalState();
}

class _EndDayModalState extends State<EndDayModal> with _Ticker {
  @override
  Widget build(BuildContext context) {
    final s = widget.shift;
    final shiftLabel = 'Shift ${formatTimeOfDay(s.shiftStart)} – ${formatTimeOfDay(s.shiftEnd)}';
    return _Surface(
      width: 480,
      children: [
        XDialogHeader(
          title: 'Wrap up your day?',
          description: '$shiftLabel · worked ${formatDuration(s.worked)}',
          onClose: widget.onClose,
        ),
        // Dữ liệu quest/XP: demo cho tới khi có hệ thống quest.
        const XListRow(
          icon: 'icon_quest',
          title: 'Quests done',
          meta: 'Daily 2/5 · Active quest in progress',
          trailing: '2',
        ),
        XListRow(
          icon: 'icon_boon',
          title: 'Boon earned today',
          meta: s.boonToday > 0 ? 'Streak bonus · quest rewards after review' : 'Quest rewards after review',
          trailing: '+${s.boonToday}',
        ),
        const XListRow(icon: 'icon_xp', title: 'XP earned today', meta: '329 / 1K', trailing: '+0'),
        if (s.isLeavingEarly)
          Text(
            'Shift ends at ${formatTimeOfDay(s.shiftEnd)} — this counts as leaving early',
            style: _c(XText.bodySmEmphasis, XColors.textWarning),
          ),
        Text('Unfinished quests stay on your board for tomorrow.', style: _c(XText.bodySm, XColors.textHint)),
        _Actions([
          XButtonMd.ghost(label: 'Keep working', onTap: widget.onClose),
          XButtonMd.primary(label: 'End day', onTap: widget.onEndDay),
        ]),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// 04 · office.streak
// ---------------------------------------------------------------------------

class StreakPopover extends StatelessWidget {
  const StreakPopover({super.key, required this.shift, required this.onClose});
  final ShiftController shift;
  final VoidCallback onClose;

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final s = shift;
    final today = s.now().weekday; // 1 = Mon
    final remaining = s.nextMilestone - s.streak;
    return _Surface(
      width: 360,
      children: [
        XDialogHeader(title: '${s.streak}-day streak', description: 'Check in on time every workday', onClose: onClose),
        Row(
          children: [
            for (var i = 0; i < 7; i++) ...[
              if (i > 0) const SizedBox(width: XSpace.iconGap),
              Expanded(child: _DayBadge(_days[i], i + 1 < today ? _Day.done : (i + 1 == today ? _Day.today : _Day.upcoming))),
            ],
          ],
        ),
        XListRow(
          icon: 'icon_boon',
          title: 'Next milestone · ${s.nextMilestone} days',
          meta: '$remaining more on-time check-in${remaining == 1 ? '' : 's'}',
          trailing: '+${ShiftController.milestoneReward}',
        ),
        Text("Leave days and holidays don't break your streak.", style: _c(XText.bodySm, XColors.textHint)),
      ],
    );
  }
}

enum _Day { done, today, upcoming }

/// Badge ngày: done = success, today = brand, upcoming = neutral viền.
class _DayBadge extends StatelessWidget {
  const _DayBadge(this.label, this.state);
  final String label;
  final _Day state;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, border) = switch (state) {
      _Day.done => (XColors.backgroundSuccess, XColors.textSuccess, null),
      _Day.today => (XColors.backgroundSelected, XColors.textBrand, null),
      _Day.upcoming => (
          XColors.backgroundCanvas,
          XColors.textDefault,
          Border.all(color: XColors.borderContainer, width: 1.5),
        ),
    };
    return Container(
      height: XSize.controlSm,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, border: border, borderRadius: BorderRadius.circular(XRadius.pill)),
      child: Text(label, style: _c(XText.bodySmEmphasis, fg)),
    );
  }
}

// ---------------------------------------------------------------------------
// xplore/toast
// ---------------------------------------------------------------------------

class XToast extends StatelessWidget {
  const XToast({super.key, required this.icon, required this.message});
  final String icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
      decoration: BoxDecoration(
        color: XColors.backgroundInverse,
        borderRadius: BorderRadius.circular(XRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _icon(icon),
          const SizedBox(width: XSpace.controlGap),
          Text(message, style: _c(XText.bodyMdEmphasis, XColors.textInverse)),
        ],
      ),
    );
  }
}
