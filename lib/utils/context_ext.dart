import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../models/allergen.dart';
import '../models/nutrient.dart';
import 'app_failure.dart';

extension ContextExt on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);

  String allergens(Iterable<Allergen> items) =>
      items.map((a) => l10n.allergen(a.name)).join(', ');

  String number(double v) =>
      NumberFormat('0.##', l10n.localeName).format(v);

  /// «56,3 г»
  String amount(Nutrient n, double v) => '${number(v)} ${l10n.unit(n.name)}';

  void showMessage(String text, {SnackBarAction? action}) =>
      ScaffoldMessenger.of(this)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(text), action: action, persist: false),
        );

  void showFailure(AppFailure failure) =>
      showMessage(l10n.failure(failure.name));

  Future<T?> push<T>(Widget screen) =>
      Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => screen));
}
