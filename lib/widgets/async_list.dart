import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/list_cubit.dart';
import '../utils/app_failure.dart';
import '../utils/context_ext.dart';
import 'status_view.dart';

/// Загрузка, ошибка с повтором и готовый список для любого [ListCubit].
class AsyncList<C extends ListCubit<T>, T> extends StatelessWidget {
  const AsyncList({super.key, required this.builder});

  final Widget Function(BuildContext context, List<T> items) builder;

  @override
  Widget build(BuildContext context) => BlocConsumer<C, ListState<T>>(
        listenWhen: (_, s) => s.status == ListStatus.ready && s.failure != null,
        listener: (context, state) => context.showFailure(state.failure!),
        builder: (context, state) => switch (state.status) {
          ListStatus.loading =>
            const Center(child: CircularProgressIndicator()),
          ListStatus.failed => StatusView.failure(
              context,
              state.failure ?? AppFailure.unknown,
              onRetry: context.read<C>().load,
            ),
          ListStatus.ready => builder(context, state.items),
        },
      );
}
