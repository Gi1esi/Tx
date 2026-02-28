import 'package:flutter/widgets.dart';
import 'package:hugeicons/hugeicons.dart';

/// Maps icon name strings (stored in the DB) to HugeIcons icon data.
///
/// Usage:
///   Icon(AppIcons.get('food'))
///   Icon(AppIcons.get(category.iconName))
abstract class AppIcons {
  AppIcons._();

  // ── Category icons ─────────────────────────────────────────────────────────
  // Note: Map is not const because HugeIcons values are not compile-time constants
  static final Map<String, IconData> _categoryIcons = {
    'food':             HugeIcons.strokeRoundedRestaurant01,
    'car':              HugeIcons.strokeRoundedCar01,
    'shopping_bag':     HugeIcons.strokeRoundedShoppingBag01,
    'bolt':             HugeIcons.strokeRoundedElectricPlugs,
    'heart_pulse':      HugeIcons.strokeRoundedHeartCheck,
    'school':           HugeIcons.strokeRoundedMortarboard01,
    'music_note':       HugeIcons.strokeRoundedMusicNote01,
    'bank':             HugeIcons.strokeRoundedBank,
    'phone':            HugeIcons.strokeRoundedSmartPhone01,
    'wallet':           HugeIcons.strokeRoundedWallet01,
    'briefcase':        HugeIcons.strokeRoundedBriefcase01,
    'trending_up':      HugeIcons.strokeRoundedChartHistogram,
    'arrows_swap':      HugeIcons.strokeRoundedExchange01,
    'dots_horizontal':  HugeIcons.strokeRoundedMoreHorizontal,
    'house':            HugeIcons.strokeRoundedHome01,
    'coffee':           HugeIcons.strokeRoundedCoffee01,
    'gym':              HugeIcons.strokeRoundedDumbbell01,
    'travel':           HugeIcons.strokeRoundedAirplane01,
    'gift':             HugeIcons.strokeRoundedGift,
    'fuel':             HugeIcons.strokeRoundedPetrolPump,
    'internet':         HugeIcons.strokeRoundedWifi01,
    'insurance':        HugeIcons.strokeRoundedShield01,
    'savings':          HugeIcons.strokeRoundedMoney01,
    'loan':             HugeIcons.strokeRoundedMoney02,
  };

  // ── Navigation icons ───────────────────────────────────────────────────────
  static final IconData home           = HugeIcons.strokeRoundedHome01;
  static final IconData homeActive     = HugeIcons.strokeRoundedHome03;
  static final IconData transactions   = HugeIcons.strokeRoundedExchange01;
  static final IconData insights       = HugeIcons.strokeRoundedChartHistogram;
  static final IconData budgets        = HugeIcons.strokeRoundedTarget01;
  static final IconData categories     = HugeIcons.strokeRoundedTag01;
  static final IconData settings       = HugeIcons.strokeRoundedSettings01;
  static final IconData accounts       = HugeIcons.strokeRoundedBank;

  // ── Action icons ───────────────────────────────────────────────────────────
  static final IconData add            = HugeIcons.strokeRoundedPlusSign;
  static final IconData edit           = HugeIcons.strokeRoundedEdit01;
  static final IconData delete         = HugeIcons.strokeRoundedDelete01;
  static final IconData close          = HugeIcons.strokeRoundedCancel01;
  static final IconData back           = HugeIcons.strokeRoundedArrowLeft01;
  static final IconData forward        = HugeIcons.strokeRoundedArrowRight01;
  static final IconData check          = HugeIcons.strokeRoundedCheckmarkCircle01;
  static final IconData split          = HugeIcons.strokeRoundedDistributeHorizontalCenter;
  static final IconData filter         = HugeIcons.strokeRoundedFilterHorizontal;
  static final IconData search         = HugeIcons.strokeRoundedSearch01;
  static final IconData more           = HugeIcons.strokeRoundedMoreVertical;
  static final IconData copy           = HugeIcons.strokeRoundedCopy01;
  static final IconData refresh        = HugeIcons.strokeRoundedRefresh;
  static final IconData notification   = HugeIcons.strokeRoundedNotification01;
  static final IconData switchAccount  = HugeIcons.strokeRoundedArrowUpDown;

  // ── Financial icons ────────────────────────────────────────────────────────
  static final IconData moneyIn        = HugeIcons.strokeRoundedArrowDownLeft01;
  static final IconData moneyOut       = HugeIcons.strokeRoundedArrowUpRight01;
  static final IconData budget         = HugeIcons.strokeRoundedTarget01;
  static final IconData chart          = HugeIcons.strokeRoundedChartHistogram;
  static final IconData calendar       = HugeIcons.strokeRoundedCalendar01;
  static final IconData sms            = HugeIcons.strokeRoundedMessage01;
  static final IconData mobileMoney    = HugeIcons.strokeRoundedSmartPhone01;
  static final IconData bankAccount    = HugeIcons.strokeRoundedBank;
  static final IconData creditCard     = HugeIcons.strokeRoundedBank;

  // ── Status icons ───────────────────────────────────────────────────────────
  static final IconData warning        = HugeIcons.strokeRoundedAlert01;
  static final IconData info           = HugeIcons.strokeRoundedInformationCircle;
  static final IconData success        = HugeIcons.strokeRoundedCheckmarkCircle01;
  static final IconData error          = HugeIcons.strokeRoundedCancelCircle;

  // ── Lookup ─────────────────────────────────────────────────────────────────

  /// Returns the icon for a given name string from the database.
  /// Falls back to a generic circle icon if not found.
  static IconData get(String? name) =>
      _categoryIcons[name] ?? HugeIcons.strokeRoundedCircle;

  /// All available category icon entries — used in the icon picker grid
  static List<MapEntry<String, IconData>> get allCategoryIcons =>
      _categoryIcons.entries.toList();
}