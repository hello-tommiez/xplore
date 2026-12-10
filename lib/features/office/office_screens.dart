/// Danh sách màn hình trong section `office.ui` (Figma "TM · XPlore", node 343:3897).
///
/// Dùng làm nguồn tham chiếu khi dựng từng màn hình / route. Mỗi entry giữ id
/// màn hình, flow và node Figma tương ứng để tra design nhanh.
enum OfficeFlow {
  a('A', 'Check in'),
  b('B', 'Streak'),
  c('C', 'End day'),
  d('D', 'Submit quest'),
  e('E', 'Season chest'),
  f('F', 'Boon wallet'),
  g('G', 'Gift Boon'),
  h('H', 'Notifications'),
  i('I', 'Teammate'),
  j('J', 'Decorate desk'),
  k('K', 'Desk item'),
  l('L', 'Company library');

  const OfficeFlow(this.code, this.label);
  final String code;
  final String label;
}

/// Kiểu hiển thị của màn hình trên nền Lobby.
enum OfficeOverlay { none, modal, popover, panel, drawer, toast }

enum OfficeScreen {
  officeDefault('01', 'office.default', OfficeFlow.a, OfficeOverlay.none, '343:5982'),
  startDay('02', 'office.start-day', OfficeFlow.a, OfficeOverlay.modal, '356:1903'),
  working('03', 'office.working', OfficeFlow.a, OfficeOverlay.toast, '356:2484'),
  streak('04', 'office.streak', OfficeFlow.b, OfficeOverlay.popover, '356:3143'),
  endDay('05', 'office.end-day', OfficeFlow.c, OfficeOverlay.modal, '356:3816'),
  dayDone('05b', 'office.day-done', OfficeFlow.c, OfficeOverlay.toast, '364:8726'),
  submitQuest('06', 'office.submit-quest', OfficeFlow.d, OfficeOverlay.modal, '357:4058'),
  questSubmitted('07', 'office.quest-submitted', OfficeFlow.d, OfficeOverlay.toast, '357:4958'),
  seasonChest('08', 'office.season-chest', OfficeFlow.e, OfficeOverlay.modal, '357:5658'),
  rewardClaimed('08b', 'office.reward-claimed', OfficeFlow.e, OfficeOverlay.modal, '364:9278'),
  wallet('09', 'office.wallet', OfficeFlow.f, OfficeOverlay.panel, '357:6323'),
  notifications('10', 'office.notifications', OfficeFlow.h, OfficeOverlay.popover, '357:6999'),
  member('11', 'office.member', OfficeFlow.i, OfficeOverlay.popover, '360:6891'),
  decorate('12', 'office.decorate', OfficeFlow.j, OfficeOverlay.drawer, '360:8824'),
  deskSaved('12b', 'office.desk-saved', OfficeFlow.j, OfficeOverlay.toast, '364:11747'),
  deskItem('13', 'office.desk-item', OfficeFlow.k, OfficeOverlay.popover, '360:7525'),
  bookshelf('14', 'office.bookshelf', OfficeFlow.l, OfficeOverlay.popover, '360:8175'),
  giftBoon('15', 'office.gift-boon', OfficeFlow.g, OfficeOverlay.modal, '364:9920'),
  giftSent('15b', 'office.gift-sent', OfficeFlow.g, OfficeOverlay.toast, '364:11132'),
  library('16', 'office.library', OfficeFlow.l, OfficeOverlay.panel, '364:12364');

  const OfficeScreen(this.number, this.id, this.flow, this.overlay, this.figmaNode);
  final String number;
  final String id;
  final OfficeFlow flow;
  final OfficeOverlay overlay;
  final String figmaNode;
}

/// Zone trang trí trong scene Lobby (xem README, mục Office Lobby).
enum LobbyZone {
  wallLeft('Wall · Left'),
  wallCenter('Wall · Center'),
  wallRight('Wall · Right'),
  deskLeft('Desk · Left'),
  deskRight('Desk · Right'),
  underDesk('Under Desk'),
  floorLeft('Floor · Left');

  const LobbyZone(this.label);
  final String label;
}
