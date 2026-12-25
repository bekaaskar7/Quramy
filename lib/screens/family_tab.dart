import 'package:material_ui/material_ui.dart';

import '../bloc/family_cubit.dart';
import '../models/family_member.dart';
import '../utils/context_ext.dart';
import '../widgets/appear.dart';
import '../widgets/async_list.dart';
import '../widgets/status_view.dart';
import 'member_screen.dart';

class FamilyTab extends StatelessWidget {
  const FamilyTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.tabFamily)),
      body: AsyncList<FamilyCubit, FamilyMember>(
        builder: (context, family) => family.isEmpty
            ? StatusView(
                icon: Icons.group_add_outlined,
                title: l.familyEmpty,
                actionLabel: l.addMember,
                onAction: () => openMember(context),
              )
            : Scaffold(
                floatingActionButton: FloatingActionButton.extended(
                  heroTag: null,
                  onPressed: () => openMember(context),
                  icon: const Icon(Icons.add),
                  label: Text(l.addMember),
                ),
                body: ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                  itemCount: family.length,
                  itemBuilder: (context, i) => Appear(
                    key: ValueKey(family[i].id),
                    index: i,
                    child: _MemberCard(family[i]),
                  ),
                ),
              ),
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  const _MemberCard(this.member);

  final FamilyMember member;

  @override
  Widget build(BuildContext context) => Card(
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          leading: Hero(
            tag: 'member-${member.id}',
            child: Text(
              member.emoji,
              style: const TextStyle(
                fontSize: 34,
                decoration: TextDecoration.none,
              ),
            ),
          ),
          title: Text(
            member.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            member.allergens.isEmpty && member.limits.isEmpty
                ? context.l10n.noAllergies
                : [
                    if (member.allergens.isNotEmpty)
                      context.allergens(member.allergens),
                    for (final MapEntry(:key, :value) in member.limits.entries)
                      '${context.l10n.nutrient(key.name)} ≤ '
                          '${context.amount(key, value)}',
                  ].join(' · '),
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => openMember(context, member),
        ),
      );
}
