import 'package:equatable/equatable.dart';

import 'allergen.dart';
import 'family_member.dart';
import 'nutrient.dart';

/// Порядок важен: от самого опасного к самому спокойному.
enum VerdictLevel { danger, traces, limit, unknown, clear }

class Verdict extends Equatable {
  const Verdict(
    this.member,
    this.level, {
    this.found = const {},
    this.over = const {},
  });

  final FamilyMember member;
  final VerdictLevel level;

  /// Аллергены: в составе или в следах, смотря по [level].
  final Set<Allergen> found;

  /// Что выше личной нормы и сколько этого в продукте.
  final Map<Nutrient, double> over;

  @override
  List<Object?> get props => [member, level, found, over];
}
