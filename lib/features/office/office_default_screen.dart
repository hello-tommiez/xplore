import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/xplore_tokens.dart';
import 'shift_controller.dart';
import 'widgets/desk_character.dart';
import 'widgets/shift_overlays.dart';

/// Màn Office (Figma 01 · office.default 343:5982 và các trạng thái của shift bar).
///
/// Shift bar:
/// - Start Day → modal 02 · office.start-day → Check in → 03 · office.working + toast.
/// - End day → modal 05 · office.end-day → End day → 05b · office.day-done + toast.
/// - Hover / bấm badge lửa → popover 04 · office.streak.
class OfficeDefaultScreen extends StatefulWidget {
  const OfficeDefaultScreen({super.key, this.shift});

  /// Truyền vào khi cần điều khiển từ ngoài (test); mặc định tự tạo.
  final ShiftController? shift;

  @override
  State<OfficeDefaultScreen> createState() => _OfficeDefaultScreenState();
}

enum _Modal { none, startDay, endDay }

class _OfficeDefaultScreenState extends State<OfficeDefaultScreen> {
  late final ShiftController _shift = widget.shift ?? ShiftController();

  _Modal _modal = _Modal.none;

  // Streak popover: hiện khi hover badge/popover, hoặc khi đã bấm ghim.
  bool _streakPinned = false;
  bool _hoverBadge = false;
  bool _hoverPopover = false;
  Timer? _hideStreakTimer;
  bool get _streakOpen => _streakPinned || _hoverBadge || _hoverPopover;

  // Toast
  ({String icon, String message})? _toast;
  Timer? _toastTimer;

  @override
  void dispose() {
    _hideStreakTimer?.cancel();
    _toastTimer?.cancel();
    if (widget.shift == null) _shift.dispose();
    super.dispose();
  }

  void _openModal(_Modal m) => setState(() {
        _modal = m;
        _streakPinned = false;
        _hoverBadge = false;
        _hoverPopover = false;
      });

  void _closeModal() => setState(() => _modal = _Modal.none);

  void _showToast(String icon, String message) {
    _toastTimer?.cancel();
    setState(() => _toast = (icon: icon, message: message));
    _toastTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _toast = null);
    });
  }

  void _checkIn() {
    final onTime = _shift.checkIn();
    final at = formatHm(_shift.checkInAt!);
    _closeModal();
    _showToast(
      'icon_fire',
      onTime
          ? 'Checked in at $at · +${ShiftController.streakBonus} Boon streak bonus'
          : 'Checked in at $at · late, no streak bonus',
    );
  }

  void _endDay() {
    _shift.checkOut();
    _closeModal();
    _showToast('icon_time', 'See you tomorrow! · ${formatDuration(_shift.worked)} logged');
  }

  void _setStreakHover({bool? badge, bool? popover}) {
    if (_modal != _Modal.none) return;
    _hideStreakTimer?.cancel();
    final entering = (badge ?? false) || (popover ?? false);
    if (entering) {
      setState(() {
        if (badge != null) _hoverBadge = badge;
        if (popover != null) _hoverPopover = popover;
      });
      return;
    }
    // Trễ một chút để kịp rê chuột từ badge lên popover (khoảng hở 12px).
    _hideStreakTimer = Timer(const Duration(milliseconds: 150), () {
      if (!mounted) return;
      setState(() {
        if (badge != null) _hoverBadge = false;
        if (popover != null) _hoverPopover = false;
      });
    });
  }

  void _toggleStreak() => setState(() => _streakPinned = !_streakOpen || !_streakPinned);

  void _closeStreak() {
    _hideStreakTimer?.cancel();
    setState(() {
      _streakPinned = false;
      _hoverBadge = false;
      _hoverPopover = false;
    });
  }

  void _onEscape() {
    if (_modal != _Modal.none) {
      _closeModal();
    } else if (_streakOpen) {
      _closeStreak();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShiftScope(
      controller: _shift,
      child: _OfficeActions(
        onStartDay: () => _openModal(_Modal.startDay),
        onEndDay: () => _openModal(_Modal.endDay),
        onStreakHover: (v) => _setStreakHover(badge: v),
        onStreakTap: _toggleStreak,
        child: CallbackShortcuts(
          bindings: {const SingleActivator(LogicalKeyboardKey.escape): _onEscape},
          child: Focus(
            autofocus: true,
            child: Scaffold(
              backgroundColor: XPalette.orange100,
              body: Stack(
                fit: StackFit.expand,
                children: [
                  _svg('background', fit: BoxFit.cover),
                  // Khung desktop 1440×900, co giãn vừa cửa sổ.
                  FittedBox(
                    child: SizedBox.fromSize(
                      size: XSize.desktop,
                      child: Stack(
                        children: [
                          const Padding(
                            padding: EdgeInsets.all(XSpace.gridMarginSidebar),
                            child: Column(
                              children: [
                                _NavBar(),
                                SizedBox(height: XSpace.groupGap),
                                Expanded(child: _Body()),
                              ],
                            ),
                          ),
                          ..._overlays(),
                        ],
                      ),
                    ),
                  ),
                  // Modal: scrim background/overlay phủ toàn cửa sổ, click scrim để đóng.
                  if (_modal != _Modal.none) ...[
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: _closeModal,
                        child: const ColoredBox(color: XColors.backgroundOverlay),
                      ),
                    ),
                    FittedBox(
                      child: SizedBox.fromSize(
                        size: XSize.desktop,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _closeModal),
                            ),
                            Center(
                              child: switch (_modal) {
                                _Modal.startDay =>
                                  StartDayModal(shift: _shift, onClose: _closeModal, onCheckIn: _checkIn),
                                _Modal.endDay => EndDayModal(shift: _shift, onClose: _closeModal, onEndDay: _endDay),
                                _Modal.none => const SizedBox.shrink(),
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _overlays() {
    return [
      // Toast: giữa màn, cách shift bar 24px (shift bar top = 784).
      Positioned(
        left: 0,
        right: 0,
        bottom: 140,
        child: IgnorePointer(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: _toast == null
                ? const SizedBox.shrink()
                : Center(
                    key: ValueKey(_toast),
                    child: XToast(icon: _toast!.icon, message: _toast!.message),
                  ),
          ),
        ),
      ),

      // Streak popover: non-modal, không scrim. Khi đã ghim thì click ra ngoài để đóng.
      if (_streakOpen && _streakPinned)
        Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: _closeStreak)),
      if (_streakOpen)
        Positioned(
          // Neo 12px phía trên badge lửa (badge ở x=418, top=802).
          left: 418,
          bottom: 900 - 802 + 12,
          child: MouseRegion(
            onEnter: (_) => _setStreakHover(popover: true),
            onExit: (_) => _setStreakHover(popover: false),
            child: StreakPopover(shift: _shift, onClose: _closeStreak),
          ),
        ),
    ];
  }
}

/// Callback của màn Office cho các widget con (shift bar).
class _OfficeActions extends InheritedWidget {
  const _OfficeActions({
    required this.onStartDay,
    required this.onEndDay,
    required this.onStreakHover,
    required this.onStreakTap,
    required super.child,
  });

  final VoidCallback onStartDay;
  final VoidCallback onEndDay;
  final ValueChanged<bool> onStreakHover;
  final VoidCallback onStreakTap;

  static _OfficeActions of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_OfficeActions>()!;

  @override
  bool updateShouldNotify(_OfficeActions oldWidget) => false;
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

const _assetDir = 'assets/images/office';

Widget _svg(String name, {double? width, double? height, BoxFit fit = BoxFit.fill}) =>
    SvgPicture.asset('$_assetDir/$name.svg', width: width, height: height, fit: fit);

Widget _icon(String name, [double size = XSize.iconLg]) => _svg(name, width: size, height: size);

/// Bóng đổ cứng (không blur) đặc trưng của XPlore.
List<BoxShadow> _hardShadow(Offset offset, [Color color = XColors.textInteractive]) =>
    [BoxShadow(color: color, offset: offset)];

TextStyle _c(TextStyle s, Color color) => s.copyWith(color: color);

/// xplore/card: nền section, viền interactive, bóng cứng 0/4.
class _Card extends StatelessWidget {
  const _Card({
    required this.child,
    this.disabled = false,
    this.shadowOffset = const Offset(0, 4),
  });

  final Widget child;
  final bool disabled;
  final Offset shadowOffset;

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: XColors.backgroundSection,
        border: Border.all(color: XColors.borderInteractive),
        borderRadius: BorderRadius.circular(XRadius.sheet),
        boxShadow: _hardShadow(shadowOffset),
      ),
      child: child,
    );
    return disabled ? Opacity(opacity: XColors.opacityDisabled, child: card) : card;
  }
}

/// xplore/badge (pill 32px).
class _Badge extends StatelessWidget {
  const _Badge({
    required this.label,
    required this.background,
    required this.textColor,
    this.icon,
    this.border,
    this.shadow,
    this.iconGap = XSpace.focusOffset,
  });

  final String label;
  final Color background;
  final Color textColor;
  final String? icon;
  final BoxBorder? border;
  final List<BoxShadow>? shadow;
  final double iconGap;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: XSize.controlSm,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: background,
        border: border,
        borderRadius: BorderRadius.circular(XRadius.pill),
        boxShadow: shadow,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[_icon(icon!, XSize.iconMd), SizedBox(width: iconGap)],
          Text(label, style: _c(XText.bodySmEmphasis, textColor)),
        ],
      ),
    );
  }
}

/// xplore/button primary.
class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton.sm({required String this.label}) : large = false, icon = null, onTap = null;
  const _PrimaryButton.lg({required String this.label, this.onTap}) : large = true, icon = null;
  const _PrimaryButton.icon({required String this.icon}) : large = false, label = null, onTap = null;

  final String? label;
  final String? icon;
  final bool large;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final height = large ? XSize.controlLg : XSize.controlSm;
    final button = Container(
      height: height,
      width: icon != null ? height : null,
      padding: icon != null
          ? null
          : EdgeInsets.symmetric(horizontal: large ? XSpace.buttonPaddingXLg : XSpace.buttonPaddingXSm),
      decoration: BoxDecoration(
        color: XColors.backgroundInteractiveDefault,
        borderRadius: BorderRadius.circular(large ? XRadius.container : XRadius.control),
        boxShadow: _hardShadow(large ? const Offset(3, 4) : const Offset(1, 2)),
      ),
      // Row co theo nội dung để nút không bị kéo giãn khi nằm trong Column.
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon != null
              ? _icon(icon!, XSize.iconSm)
              : Text(label!, style: _c(large ? XText.bodyLg : XText.bodySmEmphasis, XColors.textOnInteractive)),
        ],
      ),
    );
    if (onTap == null) return button;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: button),
    );
  }
}

/// xplore/progress: thanh tiến độ chunky có highlight.
class _ChunkyProgress extends StatelessWidget {
  const _ChunkyProgress({required this.value, this.width});
  final double value;
  final double? width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 11,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: XColors.backgroundNeutral,
        borderRadius: BorderRadius.circular(XRadius.pill),
      ),
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: value,
        heightFactor: 1,
        child: Container(
          padding: const EdgeInsets.fromLTRB(6, 3, 6, 6),
          decoration: BoxDecoration(
            color: XColors.backgroundInteractiveDefault,
            borderRadius: BorderRadius.circular(XRadius.pill),
          ),
          child: Container(
            decoration: BoxDecoration(
              color: XColors.backgroundInteractiveActive,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

/// xplore/progress/segmented.
class _Segments extends StatelessWidget {
  const _Segments(this.colors);
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < colors.length; i++) ...[
          if (i > 0) const SizedBox(width: 2),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(color: colors[i], borderRadius: BorderRadius.circular(XRadius.pill)),
            ),
          ),
        ],
      ],
    );
  }
}

/// Avatar initials (nền neutral), có thể kèm chấm trạng thái.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.initial, this.size = XSize.avatarLg, this.status, this.large = false});
  final String initial;
  final double size;
  final Color? status;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: Stack(
        children: [
          Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: XColors.backgroundNeutral,
              shape: BoxShape.circle,
              border: Border.all(color: XColors.borderDivider),
            ),
            child: Text(
              initial,
              style: _c(large ? XText.heading4 : XText.bodyMdEmphasis, XColors.textSupporting),
            ),
          ),
          if (status != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: status,
                  shape: BoxShape.circle,
                  border: Border.all(color: XColors.backgroundCanvas, width: XSize.borderSelected),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Header card: icon + tiêu đề (+ trailing).
class _CardHeader extends StatelessWidget {
  const _CardHeader({required this.icon, required this.title, this.trailing});
  final String icon;
  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _icon(icon),
        const SizedBox(width: XSpace.iconGap),
        Expanded(child: Text(title, style: XText.bodyMdEmphasis)),
        if (trailing != null) Text(trailing!, style: XText.bodyMdEmphasis),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _icon('icon_time', XSize.iconSm),
        const SizedBox(width: XSpace.iconGap),
        Expanded(child: Text(text, style: _c(XText.bodySm, XColors.textHint))),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Navbar
// ---------------------------------------------------------------------------

class _NavBar extends StatelessWidget {
  const _NavBar();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      decoration: BoxDecoration(
        color: XColors.backgroundCanvas,
        border: Border.all(color: XColors.borderInteractive, width: 2),
        borderRadius: BorderRadius.circular(XRadius.sheet),
        boxShadow: _hardShadow(const Offset(2, 4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Profile
          Row(
            children: [
              const _Avatar(initial: 'T', size: 56, large: true),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text('Tommiez', style: XText.heading3),
                      const SizedBox(width: XSpace.controlGap),
                      _Badge(
                        label: 'LV 23 · Senior',
                        background: XColors.backgroundSelected,
                        textColor: XColors.textBrand,
                        shadow: _hardShadow(const Offset(1, 2)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const _ChunkyProgress(value: 0.25, width: 160),
                      const SizedBox(width: XSpace.controlGap),
                      Text('329/1K XP', style: _c(XText.bodySmEmphasis, XColors.textSupporting)),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // Tabs
          const Row(
            children: [
              _NavTab(label: 'Office', selected: true),
              SizedBox(width: XSpace.controlGap),
              _NavTab(label: 'Quests', icon: 'icon_quest'),
              SizedBox(width: XSpace.controlGap),
              _NavTab(label: 'Rewards', icon: 'icon_rewards'),
              SizedBox(width: XSpace.controlGap),
              _NavTab(label: 'Team', icon: 'icon_team'),
              SizedBox(width: XSpace.controlGap),
              _NavTab(label: 'Events', icon: 'icon_events'),
            ],
          ),
          // Wallet + bell
          Row(
            children: [
              _Badge(
                label: '${ShiftScope.of(context).boon}',
                icon: 'icon_boon',
                iconGap: XSpace.iconGap,
                background: XColors.backgroundCanvas,
                textColor: XColors.textBrand,
                border: Border.all(color: XColors.borderInteractive, width: 1.5),
              ),
              const SizedBox(width: 12),
              Container(
                width: XSize.controlLg,
                height: XSize.controlLg,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: XColors.backgroundSection,
                  borderRadius: BorderRadius.circular(XRadius.container),
                  boxShadow: _hardShadow(const Offset(3, 4), XColors.shadowAmbient),
                ),
                child: _icon('icon_bell'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({required this.label, this.icon, this.selected = false});
  final String label;
  final String? icon;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: selected ? XColors.backgroundSelected : XColors.backgroundSection,
        border: selected ? Border.all(color: XColors.borderInteractive, width: 2) : null,
        borderRadius: BorderRadius.circular(XRadius.card),
        boxShadow: selected
            ? _hardShadow(const Offset(1, 3))
            : _hardShadow(const Offset(1, 3), XColors.shadowAmbient),
      ),
      child: Row(
        children: [
          icon == null ? const _OfficeIcon() : _icon(icon!),
          const SizedBox(width: XSpace.controlGap),
          Text(label, style: _c(XText.bodyLg, selected ? XColors.textInteractive : XColors.textHint)),
        ],
      ),
    );
  }
}

/// xplore/icon/office: toà nhà dựng bằng khối (không có file SVG).
class _OfficeIcon extends StatelessWidget {
  const _OfficeIcon();

  @override
  Widget build(BuildContext context) {
    Widget box(double l, double t, double w, double h, Color c, BorderRadius r) =>
        Positioned(left: l, top: t, width: w, height: h, child: DecoratedBox(decoration: BoxDecoration(color: c, borderRadius: r)));
    final r1 = BorderRadius.circular(1);
    return SizedBox.square(
      dimension: 24,
      child: Stack(
        children: [
          box(5, 4, 14, 17, XPalette.purple200, BorderRadius.circular(3)),
          box(5, 4, 14, 4, XPalette.purple500, BorderRadius.circular(2)),
          box(8, 10, 3, 2, XPalette.purple700, r1),
          box(13, 10, 3, 2, XPalette.purple700, r1),
          box(8, 13, 3, 2, XPalette.purple700, r1),
          box(13, 13, 3, 2, XPalette.purple700, r1),
          box(10.5, 16, 3, 5, XPalette.purple700, const BorderRadius.vertical(top: Radius.circular(1.5))),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Body
// ---------------------------------------------------------------------------

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 332, child: _LeftColumn()),
        SizedBox(width: 16),
        SizedBox(width: 680, child: _MainView()),
        SizedBox(width: 16),
        SizedBox(width: 332, child: _RightColumn()),
      ],
    );
  }
}

// ---- Left column ----------------------------------------------------------

class _LeftColumn extends StatelessWidget {
  const _LeftColumn();

  @override
  Widget build(BuildContext context) {
    final shift = ShiftScope.of(context);
    final locked = shift.questsLocked;
    final lockLabel = switch (shift.phase) {
      ShiftPhase.beforeCheckIn => 'Start your day to unlock quests',
      ShiftPhase.dayDone => 'Day ended · quests reopen tomorrow',
      ShiftPhase.working => null,
    };
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Column(
          children: [
            _ActiveQuestCard(disabled: locked),
            const SizedBox(height: 18),
            _DailyQuestsCard(disabled: locked),
            const SizedBox(height: 18),
            const Expanded(child: _TeamOnlineCard()),
          ],
        ),
        if (lockLabel != null)
          Positioned(
            left: 24,
            top: -16,
            child: _Badge(
              label: lockLabel,
              icon: 'icon_lock',
              background: XColors.backgroundInverse,
              textColor: XColors.textInverse,
            ),
          ),
      ],
    );
  }
}

class _ActiveQuestCard extends StatelessWidget {
  const _ActiveQuestCard({required this.disabled});
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return _Card(
      disabled: disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _CardHeader(icon: 'icon_quest', title: 'Active Quest'),
          const SizedBox(height: XSpace.formFieldGap),
          Text('Leave request flow · mobile', style: _c(XText.heading4, XColors.textInteractive)),
          const SizedBox(height: XSpace.iconGap),
          const _Meta('from Quoc Bao · due today 17:00'),
          const SizedBox(height: XSpace.formFieldGap),
          Row(
            children: [
              Expanded(child: Text('Checkpoints', style: XText.bodySm)),
              Text('2/3', style: XText.bodySm),
            ],
          ),
          const SizedBox(height: XSpace.iconGap),
          const _Segments([XColors.backgroundSuccess, XColors.backgroundSuccess, XColors.backgroundNeutral]),
          const SizedBox(height: XSpace.formFieldGap),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  _Badge(
                    label: '+40 Boon',
                    icon: 'icon_boon',
                    background: XColors.backgroundSelected,
                    textColor: XColors.textBrand,
                  ),
                  SizedBox(width: XSpace.iconGap),
                  _Badge(
                    label: '+10 XP',
                    icon: 'icon_xp',
                    background: XColors.backgroundSuccess,
                    textColor: XColors.textSuccess,
                  ),
                ],
              ),
              _PrimaryButton.sm(label: 'Submit'),
            ],
          ),
          const SizedBox(height: XSpace.formFieldGap),
          Text('Complete all 3 checkpoints to submit', style: _c(XText.bodySm, XColors.textHint)),
        ],
      ),
    );
  }
}

class _DailyQuestsCard extends StatelessWidget {
  const _DailyQuestsCard({required this.disabled});
  final bool disabled;

  @override
  Widget build(BuildContext context) {
    return _Card(
      disabled: disabled,
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardHeader(icon: 'icon_quest', title: 'Daily Quests', trailing: '2 / 5'),
          SizedBox(height: XSpace.iconGap),
          _Segments([
            XColors.backgroundInteractiveDefault,
            XColors.backgroundInteractiveDefault,
            XColors.backgroundNeutral,
            XColors.backgroundNeutral,
            XColors.backgroundNeutral,
          ]),
          SizedBox(height: XSpace.formFieldGap),
          _Meta('New quests in 09:00:16'),
        ],
      ),
    );
  }
}

class _TeamOnlineCard extends StatelessWidget {
  const _TeamOnlineCard();

  static const _members = [
    ('E', 'Emma', 'Product Manager · Senior', XColors.backgroundSuccessStrong),
    ('K', 'Kevin', 'Mobile Developer · Middle', XColors.backgroundSuccessStrong),
    ('L', 'Lily', 'Frontend Developer · Junior', XColors.backgroundSuccessStrong),
    ('D', 'Daniel', 'Backend Developer · Senior', XColors.backgroundSuccessStrong),
    ('S', 'Sophie', 'QA Engineer · Middle', XColors.backgroundDangerStrong),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: double.infinity,
      child: _Card(
        shadowOffset: const Offset(1, 4),
        // Danh sách dài hơn card thì bị cắt, giống Figma (overflow clip).
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          child: Column(
            children: [
              const _CardHeader(icon: 'icon_team', title: 'Team Online'),
              for (var i = 0; i < _members.length; i++) ...[
                const SizedBox(height: XSpace.paragraph),
                _MemberRow(
                  initial: _members[i].$1,
                  name: _members[i].$2,
                  role: _members[i].$3,
                  status: _members[i].$4,
                  divider: i < _members.length - 1,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MemberRow extends StatelessWidget {
  const _MemberRow({
    required this.initial,
    required this.name,
    required this.role,
    required this.status,
    required this.divider,
  });

  final String initial;
  final String name;
  final String role;
  final Color status;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: XSpace.controlGap),
          child: Row(
            children: [
              _Avatar(initial: initial, status: status),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: XText.bodyLg.copyWith(height: 1.25)),
                    Text(role, style: _c(XText.bodyXsEmphasis, XColors.textSupporting)),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (divider) ...[
          const SizedBox(height: 12),
          const Divider(height: 1, thickness: 1, color: XColors.borderDivider),
        ],
      ],
    );
  }
}

// ---- Main view ------------------------------------------------------------

class _MainView extends StatelessWidget {
  const _MainView();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Expanded(child: ClipRect(child: _OfficeScene())),
        _ShiftBar(),
      ],
    );
  }
}

/// xplore/office-scene (680×632): các item đặt tuyệt đối theo Figma.
class _OfficeScene extends StatelessWidget {
  const _OfficeScene();

  @override
  Widget build(BuildContext context) {
    Widget at(double l, double t, double w, double h, String asset) =>
        Positioned(left: l, top: t, width: w, height: h, child: _svg(asset));

    return Stack(
      children: [
        at(265, 30, 150, 120, 'wall_center'),
        at(500, 60, 150, 120, 'wall_right'),
        at(30, 60, 150, 120, 'wall_left'),
        at(0, 276, 190, 340, 'floor_left'),
        const Positioned(left: 524, top: 386, width: 150, height: 232, child: _Bookshelf()),
        at(155, 466, 100, 151, 'under_desk'),
        // xplore/workstation (480×496) tại (100, 129)
        at(100 + 107, 129 + 128, 288, 368, 'chair'),
        // Nhân vật: sau ghế, trước bàn. Start Day → đi vào và ngồi; End day → đứng dậy đi ra.
        Positioned(
          left: 0,
          right: 0,
          top: 129,
          height: 496,
          child: DeskCharacter(phase: ShiftScope.of(context).phase),
        ),
        at(100, 129 + 208, 480, 288, 'desk'),
        at(100 + 163 + 7.4, 129 + 123 + 85.3, 161.2, 55.8, 'keyboard_mouse'),
        at(100 + 163, 129 + 127 - 21.97, 176, 162.96, 'laptop_on_stand'),
        at(115, 256, 176, 140, 'desk_left'),
        at(411, 256, 176, 140, 'desk_right'),
      ],
    );
  }
}

/// xplore/bookshelf (150×232) dựng bằng khối, 8 cuốn đã đọc.
class _Bookshelf extends StatelessWidget {
  const _Bookshelf();

  // (left, top, màu)
  static const _books = [
    (20.0, 94.0, 'blue'),
    (39.0, 94.0, 'red'),
    (58.0, 94.0, 'gold'),
    (77.0, 94.0, 'green'),
    (96.0, 94.0, 'purple'),
    (115.0, 94.0, 'orange'),
    (20.0, 162.0, 'red'),
    (39.0, 162.0, 'green'),
  ];

  @override
  Widget build(BuildContext context) {
    Widget box(double l, double t, double w, double h, Color c, [double r = 0]) => Positioned(
          left: l,
          top: t,
          width: w,
          height: h,
          child: DecoratedBox(decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(r))),
        );

    return Stack(
      children: [
        Positioned(left: 5, top: 222, width: 140, height: 8, child: _svg('bookshelf_shadow')),
        box(4, 72, 142, 146, XPalette.brown700, 4),
        box(12, 80, 126, 128, XPalette.brown800),
        box(0, 64, 150, 10, XPalette.brown700, 3),
        box(12, 140, 126, 6, XPalette.brown700),
        box(4, 208, 142, 14, XPalette.brown700, 3),
        box(57, 212, 36, 6, XPalette.yellow200, 2),
        box(10, 220, 10, 6, XPalette.brown800),
        box(130, 220, 10, 6, XPalette.brown800),
        for (final b in _books) Positioned(left: b.$1, top: b.$2, width: 14, height: 46, child: _Book(b.$3)),
      ],
    );
  }
}

class _Book extends StatelessWidget {
  const _Book(this.color);
  final String color;

  @override
  Widget build(BuildContext context) {
    // (spine, shade, spine top, band top)
    final (spine, shade, top, band) = switch (color) {
      'red' => (XPalette.red400, XPalette.red600, 12.0, 17.0),
      'gold' => (XPalette.yellow400, XPalette.yellow600, 6.0, 11.0),
      'green' => (XPalette.green500, XPalette.green600, 14.0, 19.0),
      'purple' => (XPalette.purple400, XPalette.purple500, 10.0, 15.0),
      'orange' => (XPalette.orange500, XPalette.orange600, 8.0, 13.0),
      _ => (XPalette.blue400, XPalette.blue400, 8.0, 13.0),
    };
    return Stack(
      children: [
        Positioned(
          left: 0,
          top: top,
          width: 14,
          bottom: 0,
          child: DecoratedBox(decoration: BoxDecoration(color: spine, borderRadius: BorderRadius.circular(2))),
        ),
        Positioned(left: 10, top: top, width: 4, bottom: 0, child: ColoredBox(color: shade)),
        Positioned(left: 0, top: band, width: 14, height: 2.5, child: const ColoredBox(color: XPalette.neutral0)),
        const Positioned(left: 0, top: 38, width: 14, height: 2.5, child: ColoredBox(color: XPalette.neutral0)),
      ],
    );
  }
}

/// xplore/shift-bar: before-check-in · working · day-done.
class _ShiftBar extends StatelessWidget {
  const _ShiftBar();

  @override
  Widget build(BuildContext context) {
    final shift = ShiftScope.of(context);
    final actions = _OfficeActions.of(context);
    final shiftLabel = 'Shift ${formatTimeOfDay(shift.shiftStart)} – ${formatTimeOfDay(shift.shiftEnd)}';

    final (String title, String subtitle, Widget action) = switch (shift.phase) {
      ShiftPhase.beforeCheckIn => (
          shiftLabel,
          'Keep your ${shift.streak}-day streak',
          _PrimaryButton.lg(label: 'Start Day', onTap: actions.onStartDay),
        ),
      ShiftPhase.working => (
          'Working · since ${formatHm(shift.checkInAt!)}',
          '$shiftLabel · ${shift.streak}-day streak',
          _GhostButtonLg(label: 'End day', onTap: actions.onEndDay),
        ),
      ShiftPhase.dayDone => (
          'Day complete · ${formatDuration(shift.worked)}',
          '${shift.streak}-day streak · see you tomorrow',
          const _GhostButtonLg(label: 'Day ended'),
        ),
    };

    return Container(
      width: 640,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: XColors.backgroundCanvas,
        border: Border.all(color: XColors.borderInteractive, width: 2),
        borderRadius: BorderRadius.circular(XRadius.sheet),
        boxShadow: _hardShadow(const Offset(2, 4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Badge streak: hover để xem, bấm để ghim popover.
          MouseRegion(
            cursor: SystemMouseCursors.click,
            onEnter: (_) => actions.onStreakHover(true),
            onExit: (_) => actions.onStreakHover(false),
            child: GestureDetector(
              onTap: actions.onStreakTap,
              child: Semantics(
                button: true,
                label: '${shift.streak}-day streak',
                child: Container(
                  height: XSize.controlLg,
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
                  decoration: BoxDecoration(
                    color: XColors.backgroundInteractiveActive,
                    borderRadius: BorderRadius.circular(XRadius.card),
                  ),
                  child: Row(
                    children: [
                      _icon('icon_fire', 32),
                      Text('${shift.streak}', style: _c(XText.heading3, XColors.textOnWarning)),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Column(
            children: [
              Text(title, style: XText.bodyXl.copyWith(height: 1.3)),
              Text(subtitle, style: _c(XText.bodySm, XColors.textSupporting)),
            ],
          ),
          action,
        ],
      ),
    );
  }
}

/// xplore/button ghost lg. Không có [onTap] = trạng thái disabled (text/disabled).
class _GhostButtonLg extends StatelessWidget {
  const _GhostButtonLg({required this.label, this.onTap});
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final button = Container(
      height: XSize.controlLg,
      padding: const EdgeInsets.symmetric(horizontal: XSpace.buttonPaddingXLg),
      alignment: Alignment.center,
      child: Text(label, style: _c(XText.bodyLg, enabled ? XColors.textInteractive : XColors.textDisabled)),
    );
    if (!enabled) return button;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(onTap: onTap, child: button),
    );
  }
}

// ---- Right column ---------------------------------------------------------

class _RightColumn extends StatelessWidget {
  const _RightColumn();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Vietnamese Culture Day', style: _c(XText.heading4, XColors.textInteractive)),
              Text('24 November 2026', style: _c(XText.bodySmEmphasis, XColors.textSupporting)),
              const SizedBox(height: XSpace.formFieldGap),
              const _PrimaryButton.sm(label: 'View event'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _Card(
          child: Column(
            children: [
              const _CardHeader(icon: 'icon_rewards', title: 'Season Chest'),
              const SizedBox(height: XSpace.formFieldGap),
              Row(
                children: [
                  _svg('season_chest', width: 88, height: 80),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('${ShiftScope.of(context).boon}', style: XText.heading3),
                            const SizedBox(width: 4),
                            Text('/ 800 Boon', style: _c(XText.bodyMd, XColors.textSupporting)),
                          ],
                        ),
                        const SizedBox(height: XSpace.controlGap),
                        _ChunkyProgress(value: (ShiftScope.of(context).boon / 800).clamp(0.0, 1.0)),
                        const SizedBox(height: XSpace.controlGap),
                        Text(
                          '${(800 - ShiftScope.of(context).boon).clamp(0, 800)} Boon more for XPlore hoodie',
                          style: _c(XText.bodyXs, XColors.textSupporting),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _Card(
          child: Row(
            children: [
              const _PrimaryButton.icon(icon: 'icon_plus'),
              const SizedBox(width: XSpace.formFieldGap),
              Text('Decorate desk', style: XText.bodyLg),
              const SizedBox(width: XSpace.formFieldGap),
              _Badge(
                label: '3 new',
                background: XColors.backgroundInverse,
                textColor: XColors.textInverse,
                shadow: _hardShadow(const Offset(1, 2), XColors.textSupporting),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
