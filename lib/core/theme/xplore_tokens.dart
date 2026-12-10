import 'dart:ui' show FontVariation;

import 'package:flutter/painting.dart';

/// Design tokens lấy từ Figma "TM · XPlore" (section office.ui).
///
/// - [XPalette]: XPlore palette, dùng cho icon / illustration / decor trong Lobby.
/// - [XColors]: TM Semantic (brand mode XPlore), dùng cho UI.
/// - [XText], [XSpace], [XRadius], [XSize]: typography, spacing, radius, size.
///
/// Khi Figma đổi token, sửa ở đây; không hard-code màu/kích thước trong widget.
abstract final class XPalette {
  // Orange
  static const orange100 = Color(0xFFFFF5EF);
  static const orange200 = Color(0xFFFFE4DE);
  static const orange300 = Color(0xFFFECBBD);
  static const orange500 = Color(0xFFFF582D);
  static const orange600 = Color(0xFFD73E12);
  static const orange700 = Color(0xFFB22C00);

  // Yellow
  static const yellow100 = Color(0xFFFFF1BF);
  static const yellow200 = Color(0xFFFFE380);
  static const yellow400 = Color(0xFFFFC800);
  static const yellow500 = Color(0xFFF5B53D);
  static const yellow600 = Color(0xFFE0A800);
  static const yellow900 = Color(0xFF5A4300);

  // Purple (XP)
  static const purple200 = Color(0xFFCDBDFF);
  static const purple400 = Color(0xFFA183F4);
  static const purple500 = Color(0xFF8B66EE);
  static const purple700 = Color(0xFF5E3FC4);

  // Green
  static const green200 = Color(0xFFA8E6BD);
  static const green400 = Color(0xFF5CC985);
  static const green500 = Color(0xFF4BB875);
  static const green600 = Color(0xFF3AA864);

  // Blue
  static const blue100 = Color(0xFFDDEBFF);
  static const blue200 = Color(0xFFB8D4FB);
  static const blue400 = Color(0xFF6FA6F2);
  static const blue600 = Color(0xFF3F7FD6);

  // Pink
  static const pink100 = Color(0xFFFFDCE5);
  static const pink400 = Color(0xFFF58CA8);
  static const pink600 = Color(0xFFE0577D);

  // Red
  static const red400 = Color(0xFFFF4B4B);
  static const red500 = Color(0xFFF54842);
  static const red600 = Color(0xFFE33630);

  // Brown (gỗ: bàn, kệ sách)
  static const brown100 = Color(0xFFFFF3D6);
  static const brown200 = Color(0xFFF4D4A9);
  static const brown300 = Color(0xFFE9B57C);
  static const brown500 = Color(0xFFC98B4E);
  static const brown600 = Color(0xFFA97542);
  static const brown700 = Color(0xFF895F35);
  static const brown800 = Color(0xFF694829);

  // Neutral
  static const neutral0 = Color(0xFFFFFFFF);
  static const neutral100 = Color(0xFFF2F3F6);
  static const neutral200 = Color(0xFFDADAE3);
  static const neutral300 = Color(0xFFC4C4D0);
  static const neutral400 = Color(0xFFA6AAB8);
  static const neutral700 = Color(0xFF4A4A55);
  static const neutral800 = Color(0xFF3A3A42);
  static const neutral900 = Color(0xFF26262C);
}

/// TM Semantic colors (brand mode XPlore, Light).
abstract final class XColors {
  // Text
  static const textDefault = Color(0xFF2F2F2F);
  static const textSupporting = Color(0xFF464646);
  static const textHint = Color(0xFF5E5E5E);
  static const textBrand = Color(0xFFB22C00);
  static const textInteractive = Color(0xFFB22C00);
  static const textSuccess = Color(0xFF026B5B);
  static const textInverse = Color(0xFFFFFFFF);
  static const textOnInteractive = Color(0xFFFFFFFF);
  static const textOnWarning = Color(0xFF1A1A1A);
  static const textDisabled = Color(0xFF929292);

  /// text/warning: chưa lấy được giá trị từ Figma, tạm dùng tông vàng đậm đủ tương phản.
  static const textWarning = Color(0xFF8A5A00);

  // Background
  static const backgroundCanvas = Color(0xFFFFFFFF);
  static const backgroundSection = Color(0xFFF8F8F8);
  static const backgroundRaised = Color(0xFFFFFFFF);
  static const backgroundOverlay = Color(0x7A1A1A1A);
  static const backgroundDisabled = Color(0xFFE6E6E6);
  static const backgroundNeutral = Color(0xFFE6E6E6);
  static const backgroundSelected = Color(0xFFFFF5EF);
  static const backgroundInverse = Color(0xFF2F2F2F);
  static const backgroundInteractiveDefault = Color(0xFFFF582D);
  static const backgroundInteractiveActive = Color(0xFFFECBBD);
  static const backgroundSuccess = Color(0xFFDDFFE1);
  static const backgroundSuccessStrong = Color(0xFF048665);
  static const backgroundDangerStrong = Color(0xFFD73C2E);

  // Border
  static const borderDivider = Color(0xFFE6E6E6);
  static const borderContainer = Color(0xFFC9C9C9);
  static const borderInteractive = Color(0xFFD73E12);

  // Icon
  static const iconOnInteractive = Color(0xFFFFFFFF);

  // Effect
  static const shadowAmbient = Color(0x291A1A1A);

  /// Độ mờ trạng thái disabled (40%).
  static const opacityDisabled = 0.4;
}

abstract final class XFonts {
  static const heading = 'DelaGothicOne';
  static const body = 'Grandstander';
}

/// Text styles. Heading: Dela Gothic One, line-height 1.3. Body: Grandstander, line-height 1.5.
abstract final class XText {
  static const _heading = TextStyle(fontFamily: XFonts.heading, height: 1.3, color: XColors.textDefault);
  static const _body = TextStyle(fontFamily: XFonts.body, height: 1.5, color: XColors.textDefault);
  static const _emphasis = FontWeight.w600;

  /// Grandstander là variable font: cần đặt trục wght để SemiBold hiển thị đúng.
  static const _semiBold = [FontVariation('wght', 600)];
  static TextStyle _em(TextStyle s) => s.copyWith(fontWeight: _emphasis, fontVariations: _semiBold);

  static final heading3 = _heading.copyWith(fontSize: 20);
  static final heading4 = _heading.copyWith(fontSize: 18);

  static final bodyXl = _em(_body.copyWith(fontSize: 18));
  static final bodyLg = _em(_body.copyWith(fontSize: 16));
  static final bodyMd = _body.copyWith(fontSize: 14);
  static final bodyMdEmphasis = _em(bodyMd);
  static final bodySm = _body.copyWith(fontSize: 12);
  static final bodySmEmphasis = _em(bodySm);
  static final bodyXs = _body.copyWith(fontSize: 10);
  static final bodyXsEmphasis = _em(bodyXs);
}

abstract final class XSpace {
  static const focusOffset = 2.0;
  static const iconGap = 4.0;
  static const controlGap = 8.0;
  static const paragraph = 12.0;
  static const controlPaddingX = 12.0;
  static const buttonPaddingXSm = 12.0;
  static const buttonPaddingXMd = 16.0;
  static const buttonPaddingXLg = 24.0;
  static const formFieldGap = 16.0;
  static const groupGap = 32.0;
  static const gridMarginSidebar = 32.0;
  static const modalPadding = 24.0;
}

abstract final class XRadius {
  static const control = 8.0;
  static const card = 12.0;
  static const container = 16.0;
  static const sheet = 24.0;
  static const pill = 9999.0;
}

abstract final class XSize {
  static const iconSm = 16.0;
  static const iconMd = 20.0;
  static const iconLg = 24.0;
  static const controlSm = 32.0;
  static const controlMd = 40.0;
  static const controlLg = 48.0;
  static const avatarLg = 40.0;
  static const borderDefault = 1.0;
  static const borderSelected = 2.0;

  /// Khung desktop của office.ui.
  static const desktop = Size(1440, 900);

  /// Scene Office Lobby (main component).
  static const lobbyScene = Size(680, 632);
}
