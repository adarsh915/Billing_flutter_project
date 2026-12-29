import 'package:equatable/equatable.dart';

/// Pure-data icon keys for top-bar dropdown submenu items.
enum MenuSubIcon {
  // POS & Billing
  receiptLong,
  pointOfSale,
  description,
  inventory,
  assignmentReturn,
  print,
  accountBalanceWallet,
  summarize,
  priceChange,
  listAlt,
  barChart,
  schedule,
  category,
  trendingUp,
  person,
  badge,
  shoppingBag,
  block,
  payments,
  receipt,
  moreHoriz,
  // Inventory
  shoppingCart,
  deleteOutline,
  verified,
  assignment,
  factCheck,
  analytics,
  warehouse,
  // Financial Accounting
  accountBalance,
  menuBook,
  book,
  creditCard,
  balance,
  // Master
  tableRestaurant,
  layers,
  tune,
  fastfood,
  store,
  manageAccounts,
  qrCode,
  discount,
  shuffle,
  straighten,
  // Payroll
  eventBusy,
  workHistory,
  // Utilities
  settings,
  restartAlt,
  cleaningServices,
  storage,
  merge,
  security,
  history,
  palette,
  calculate,
  healthAndSafety,
  uploadFile,
  build,
  percent,
  sync,
  sms,
  chat,
  email,
  download,
  terminal,
  // Help
  helpOutline,
  supportAgent,
  infoOutline,
  keyboard,
}

/// A single actionable item inside a top menu dropdown (optionally containing nested [children]).
class MenuSubItem extends Equatable {
  const MenuSubItem({
    required this.id,
    required this.label,
    required this.icon,
    this.route,
    this.children = const [],
  });

  final String id;
  final String label;
  final MenuSubIcon icon;
  final String? route;
  final List<MenuSubItem> children;

  bool get hasSubmenu => children.isNotEmpty;

  MenuSubItem copyWith({
    String? id,
    String? label,
    MenuSubIcon? icon,
    String? route,
    List<MenuSubItem>? children,
  }) {
    return MenuSubItem(
      id: id ?? this.id,
      label: label ?? this.label,
      icon: icon ?? this.icon,
      route: route ?? this.route,
      children: children ?? this.children,
    );
  }

  @override
  List<Object?> get props => [id, label, icon, route, children];
}

/// A logical column or titled group inside a dropdown menu.
class MenuSection extends Equatable {
  const MenuSection({
    required this.id,
    required this.title,
    required this.items,
  });

  final String id;
  final String title;
  final List<MenuSubItem> items;

  MenuSection copyWith({
    String? id,
    String? title,
    List<MenuSubItem>? items,
  }) {
    return MenuSection(
      id: id ?? this.id,
      title: title ?? this.title,
      items: items ?? this.items,
    );
  }

  @override
  List<Object?> get props => [id, title, items];
}

/// Represents a top navigation bar category and its grouped dropdown sections.
class TopMenuItem extends Equatable {
  const TopMenuItem({
    required this.id,
    required this.label,
    this.sections = const [],
  });

  final String id;
  final String label;
  final List<MenuSection> sections;

  int get totalItemCount =>
      sections.fold(0, (count, section) => count + section.items.length);

  TopMenuItem copyWith({
    String? id,
    String? label,
    List<MenuSection>? sections,
  }) {
    return TopMenuItem(
      id: id ?? this.id,
      label: label ?? this.label,
      sections: sections ?? this.sections,
    );
  }

  @override
  List<Object?> get props => [id, label, sections];
}
