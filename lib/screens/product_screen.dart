import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/family_cubit.dart';
import '../bloc/product_cubit.dart';
import '../models/product.dart';
import '../models/verdict.dart';
import '../repositories/family_repository.dart';
import '../repositories/history_repository.dart';
import '../repositories/product_repository.dart';
import '../utils/app_theme.dart';
import '../utils/context_ext.dart';
import '../widgets/appear.dart';
import '../widgets/ingredients_text.dart';
import '../widgets/status_view.dart';
import 'composition_screen.dart';
import 'member_screen.dart';

Future<void> openProduct(BuildContext context, String barcode) => context.push(
      MultiBlocProvider(
        providers: [
          BlocProvider.value(value: context.read<FamilyCubit>()),
          BlocProvider(
            create: (c) => ProductCubit(
              barcode,
              c.read<ProductRepository>(),
              c.read<FamilyRepository>(),
              c.read<HistoryRepository>(),
            )..check(),
          ),
        ],
        child: const ProductScreen(),
      ),
    );

class ProductScreen extends StatelessWidget {
  const ProductScreen({super.key});

  Future<void> _enterComposition(BuildContext context, Product product) async {
    final cubit = context.read<ProductCubit>();
    final own = await context.push<Product>(CompositionScreen(product: product));
    if (own != null) await cubit.saveOwn(own);
  }

  Future<void> _addMember(BuildContext context) async {
    final cubit = context.read<ProductCubit>();
    await openMember(context);
    if (!cubit.isClosed) await cubit.check();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final cubit = context.read<ProductCubit>();
    final scheme = Theme.of(context).colorScheme;
    return BlocConsumer<ProductCubit, ProductState>(
      listenWhen: (_, s) => s is ProductChecked && s.failure != null,
      listener: (context, state) =>
          context.showFailure((state as ProductChecked).failure!),
      builder: (context, state) {
        final worst = state is ProductChecked ? state.worst : null;
        return TweenAnimationBuilder<Color?>(
          tween: ColorTween(begin: scheme.surface, end: worst?.color ?? scheme.surface),
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeOut,
          builder: (context, color, _) => Scaffold(
            backgroundColor: color,
            appBar: AppBar(
              backgroundColor: color,
              foregroundColor: worst == null ? null : Colors.white,
            ),
            body: switch (state) {
              ProductLoading() => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CircularProgressIndicator(),
                      const SizedBox(height: 16),
                      Text(l.loading),
                    ],
                  ),
                ),
              ProductNotFound() => StatusView(
                  icon: Icons.search_off,
                  title: l.notFoundTitle,
                  body: l.notFoundBody,
                  actionLabel: l.enterComposition,
                  onAction: () => _enterComposition(
                    context,
                    Product(barcode: cubit.barcode, compositionKnown: false),
                  ),
                ),
              ProductFailed(:final failure) => StatusView.failure(
                  context,
                  failure,
                  onRetry: cubit.check,
                ),
              ProductChecked(:final product, :final verdicts) => _Result(
                  product: product,
                  verdicts: verdicts,
                  onAddMember: () => _addMember(context),
                  onEnterComposition: () => _enterComposition(context, product),
                ),
            },
          ),
        );
      },
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({
    required this.product,
    required this.verdicts,
    required this.onAddMember,
    required this.onEnterComposition,
  });

  final Product product;
  final List<Verdict> verdicts;
  final VoidCallback onAddMember;
  final VoidCallback onEnterComposition;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final text = Theme.of(context).textTheme;
    final worst = verdicts.firstOrNull?.level;
    final onColor =
        worst == null ? Theme.of(context).colorScheme.onSurface : Colors.white;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        // Самое важное слово крупно: его видно с вытянутой руки.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Semantics(
            liveRegion: true,
            child: Text(
              worst == null ? l.nobodyTitle : l.verdictTitle(worst.name),
              style: TextStyle(
                color: onColor,
                fontSize: 68,
                height: 1.1,
                letterSpacing: -2.5,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
        Divider(color: onColor, thickness: 8, height: 24),
        Row(
          children: [
            if (product.imageUrl != null)
              Container(
                width: 76,
                height: 76,
                margin: const EdgeInsets.only(right: 14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.network(
                  product.imageUrl!,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) =>
                      const Icon(Icons.image_not_supported_outlined),
                ),
              ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name.isEmpty ? l.unnamedProduct : product.name,
                    style: text.titleLarge?.copyWith(
                      color: onColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    [product.brand, product.barcode]
                        .where((t) => t.isNotEmpty)
                        .join(' · '),
                    style: text.bodyMedium?.copyWith(color: onColor),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        if (verdicts.isEmpty)
          StatusView(
            icon: Icons.group_add_outlined,
            title: l.familyEmpty,
            actionLabel: l.addMember,
            onAction: onAddMember,
          ),
        for (final (i, v) in verdicts.indexed)
          Appear(index: i, child: _VerdictCard(v)),
        if (!product.compositionKnown ||
            product.enteredByUser ||
            verdicts.any((v) => v.level == VerdictLevel.unknown))
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FilledButton(
              onPressed: onEnterComposition,
              child: Text(l.enterComposition),
            ),
          ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (product.ingredients.isNotEmpty) ...[
                  Text(
                    l.ingredients,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Divider(thickness: 5),
                  IngredientsText(product.ingredients),
                  const SizedBox(height: 12),
                ],
                if (product.nutrients.isNotEmpty) ...[
                  Text(
                    l.nutritionTitle,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Divider(thickness: 5),
                  for (final MapEntry(:key, :value)
                      in product.nutrients.entries)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        children: [
                          Expanded(child: Text(l.nutrient(key.name))),
                          Text(
                            context.amount(key, value),
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                ],
                Text(
                  product.enteredByUser ? l.fromLabel : l.fromBase,
                  style: text.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _VerdictCard extends StatelessWidget {
  const _VerdictCard(this.verdict);

  final Verdict verdict;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final level = verdict.level;
    final found = context.allergens(verdict.found);
    final body = l.verdictBody(level.name);
    final lines = [
      if (level != VerdictLevel.limit) found.isEmpty ? body : '$body: $found',
      for (final MapEntry(:key, :value) in verdict.over.entries)
        l.overLimit(
          l.nutrient(key.name),
          context.amount(key, value),
          context.amount(key, verdict.member.limits[key]!),
        ),
      if (level == VerdictLevel.danger && verdict.member.note.isNotEmpty)
        '${l.note}: ${verdict.member.note}',
    ];
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        leading:
            Text(verdict.member.emoji, style: const TextStyle(fontSize: 32)),
        title: Text(
          verdict.member.name,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        subtitle: Text(lines.join('\n')),
        trailing: Icon(level.icon, color: level.color, size: 32),
      ),
    );
  }
}
