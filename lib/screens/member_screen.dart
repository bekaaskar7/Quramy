import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/family_cubit.dart';
import '../models/family_member.dart';
import '../utils/context_ext.dart';
import '../widgets/allergen_picker.dart';
import '../widgets/nutrient_fields.dart';

Future<void> openMember(BuildContext context, [FamilyMember? member]) =>
    context.push(
      BlocProvider.value(
        value: context.read<FamilyCubit>(),
        child: MemberScreen(member: member),
      ),
    );

/// Создание и изменение человека.
class MemberScreen extends StatefulWidget {
  const MemberScreen({super.key, this.member});

  final FamilyMember? member;

  @override
  State<MemberScreen> createState() => _MemberScreenState();
}

class _MemberScreenState extends State<MemberScreen> {
  static const _emojis = ['🙂', '👩', '👨', '👧', '👦', '👶', '👵', '👴'];

  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.member?.name);
  late final _note = TextEditingController(text: widget.member?.note);
  late var _emoji = widget.member?.emoji ?? _emojis.first;
  late var _allergens = widget.member?.allergens ?? const {};
  late final _limits = {...?widget.member?.limits};
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _run(Future<bool> Function(FamilyCubit cubit) action) async {
    setState(() => _busy = true);
    final done = await action(context.read<FamilyCubit>());
    if (!mounted) return;
    if (done) {
      Navigator.pop(context);
    } else {
      setState(() => _busy = false);
    }
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    _run(
      (cubit) => cubit.save(
        FamilyMember(
          id: widget.member?.id ?? '',
          name: _name.text.trim(),
          emoji: _emoji,
          allergens: _allergens,
          limits: _limits,
          note: _note.text.trim(),
        ),
      ),
    );
  }

  Future<void> _delete(FamilyMember member) async {
    final l = context.l10n;
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(l.deleteMember(member.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (sure == true && mounted) await _run((cubit) => cubit.delete(member));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final member = widget.member;
    final heading = Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w900);
    return Scaffold(
      appBar: AppBar(
        title: Text(member == null ? l.addMember : l.editMember),
        actions: [
          if (member != null)
            IconButton(
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: _busy ? null : () => _delete(member),
            ),
        ],
      ),
      body: Form(
        key: _form,
        // Не ListView: он не строит поля за экраном, и форма их не проверит.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Hero(
                  tag: 'member-${member?.id}',
                  child: Text(
                    _emoji,
                    style: const TextStyle(
                      fontSize: 84,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
              Row(
                children: [
                  for (final e in _emojis)
                    Expanded(
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        isSelected: e == _emoji,
                        icon: Opacity(
                          opacity: e == _emoji ? 1 : 0.5,
                          child: Text(e, style: const TextStyle(fontSize: 26)),
                        ),
                        onPressed: () => setState(() => _emoji = e),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                maxLength: 40,
                decoration: InputDecoration(labelText: l.name),
                validator: (v) => v!.trim().isEmpty ? l.errRequired : null,
              ),
              const SizedBox(height: 8),
              Text(l.mustAvoid, style: heading),
              const Divider(thickness: 5),
              AllergenPicker(
                selected: _allergens,
                onChanged: (v) => setState(() => _allergens = v),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _note,
                textCapitalization: TextCapitalization.sentences,
                maxLength: 120,
                minLines: 1,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: l.note,
                  helperText: l.noteHint,
                  helperMaxLines: 2,
                ),
              ),
              const SizedBox(height: 24),
              Text(l.limitsTitle, style: heading),
              const Divider(thickness: 5),
              Text(l.limitsHint),
              const SizedBox(height: 12),
              NutrientFields(
                initial: _limits,
                onChanged: (n, v) =>
                    v == null ? _limits.remove(n) : _limits[n] = v,
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _save,
                child: Text(l.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
