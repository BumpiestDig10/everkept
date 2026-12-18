import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/security/security_providers.dart';
import '../../../core/time/local_date.dart';
import '../../../core/time/time_providers.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/food_entry.dart';

/// The shown name of a food category (PD-07).
String foodCategoryText(AppLocalizations texts, FoodCategory category) =>
    switch (category) {
      FoodCategory.meal => texts.food_categoryMeal,
      FoodCategory.snack => texts.food_categorySnack,
      FoodCategory.drink => texts.food_categoryDrink,
      FoodCategory.water => texts.food_categoryWater,
    };

/// The main line of an entry in lists: what was eaten or drunk, else
/// "Food/drink (not specified)" (`02_FEATURES.md` §7, D-40).
String foodTitle(AppLocalizations texts, FoodEntryInput entry) =>
    entry.description ?? texts.food_notSpecified;

/// Today's date (`YYYY-MM-DD`) in the display zone, for the "no future dates"
/// rule. The clock comes from [clockProvider] (C-06).
String foodTodayDate(WidgetRef ref) {
  final nowMs = ref.read(clockProvider).now().toUtc().millisecondsSinceEpoch;
  final zone = ref.read(displayZoneProvider).value;
  if (zone != null) return zone.localAt(nowMs).localDate;
  final utc = DateTime.fromMillisecondsSinceEpoch(nowMs, isUtc: true);
  return LocalDate.fromUtc(utc);
}
