import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/auth_cubit.dart';
import '../bloc/profile_cubit.dart';
import '../bloc/settings_cubit.dart';
import '../models/user_profile.dart';
import '../utils/app_failure.dart';
import '../utils/context_ext.dart';
import '../widgets/status_view.dart';

class ProfileTab extends StatelessWidget {
  const ProfileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final auth = context.watch<AuthCubit>().state;
    return Scaffold(
      appBar: AppBar(title: Text(l.tabProfile)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(auth.email, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          BlocConsumer<ProfileCubit, ProfileState>(
            listenWhen: (a, b) => a.status != b.status || a.failure != b.failure,
            listener: (context, state) {
              if (state.status == ProfileStatus.saved) {
                context.showMessage(l.saved);
              } else if (state.status == ProfileStatus.ready &&
                  state.failure != null) {
                context.showFailure(state.failure!);
              }
            },
            builder: (context, state) => switch (state.status) {
              ProfileStatus.loading => const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ProfileStatus.failed => StatusView.failure(
                  context,
                  state.failure ?? AppFailure.unknown,
                  onRetry: context.read<ProfileCubit>().load,
                ),
              _ => _ProfileForm(
                  key: ValueKey(state.profile),
                  profile: state.profile,
                  busy: state.status == ProfileStatus.saving,
                ),
            },
          ),
          const SizedBox(height: 28),
          const _Settings(),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: auth.busy ? null : context.read<AuthCubit>().signOut,
            icon: const Icon(Icons.logout),
            label: Text(l.signOut),
          ),
        ],
      ),
    );
  }
}

class _ProfileForm extends StatefulWidget {
  const _ProfileForm({super.key, required this.profile, required this.busy});

  final UserProfile profile;
  final bool busy;

  @override
  State<_ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<_ProfileForm> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.name);
  late final _city = TextEditingController(text: widget.profile.city);
  late final _phone = TextEditingController(text: widget.profile.phone);

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<ProfileCubit>().save(
          UserProfile(
            name: _name.text.trim(),
            city: _city.text.trim(),
            phone: _phone.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _name,
            decoration: InputDecoration(labelText: l.name),
            validator: (v) => v!.trim().isEmpty ? l.errRequired : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _city,
            decoration: InputDecoration(labelText: l.city),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _phone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l.phone),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: widget.busy ? null : _save,
            child: Text(l.save),
          ),
        ],
      ),
    );
  }
}

class _Settings extends StatelessWidget {
  const _Settings();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.watch<SettingsCubit>();
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l.settings,
          style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
        ),
        const Divider(thickness: 5),
        Text(l.language, style: text.titleSmall),
        const SizedBox(height: 6),
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(value: 'kk', label: Text('Қазақша')),
            ButtonSegment(value: 'ru', label: Text('Русский')),
            ButtonSegment(value: 'en', label: Text('English')),
          ],
          selected: {l.localeName},
          onSelectionChanged: (v) => cubit.setLanguage(v.first),
        ),
        const SizedBox(height: 16),
        Text(l.theme, style: text.titleSmall),
        const SizedBox(height: 6),
        SegmentedButton<ThemeMode>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: ThemeMode.system, label: Text(l.themeSystem)),
            ButtonSegment(value: ThemeMode.light, label: Text(l.themeLight)),
            ButtonSegment(value: ThemeMode.dark, label: Text(l.themeDark)),
          ],
          selected: {cubit.state.theme},
          onSelectionChanged: (v) => cubit.setTheme(v.first),
        ),
      ],
    );
  }
}
