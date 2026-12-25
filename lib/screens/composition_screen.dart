import 'package:material_ui/material_ui.dart';

import '../models/allergen.dart';
import '../models/product.dart';
import '../utils/context_ext.dart';
import '../widgets/allergen_picker.dart';
import '../widgets/nutrient_fields.dart';

/// Пользователь читает упаковку и отмечает аллергены сам.
/// Возвращает готовый [Product].
class CompositionScreen extends StatefulWidget {
  const CompositionScreen({super.key, required this.product});

  final Product product;

  @override
  State<CompositionScreen> createState() => _CompositionScreenState();
}

class _CompositionScreenState extends State<CompositionScreen> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.product.name);
  late Set<Allergen> _contains = widget.product.contains;
  late Set<Allergen> _traces = widget.product.traces;
  late final _nutrients = {...widget.product.nutrients};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      Product(
        barcode: widget.product.barcode,
        name: _name.text.trim(),
        brand: widget.product.brand,
        imageUrl: widget.product.imageUrl,
        ingredients: widget.product.ingredients,
        contains: _contains,
        nutrients: _nutrients,
        traces: _traces.difference(_contains),
        compositionKnown: true,
        enteredByUser: true,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final heading = Theme.of(context).textTheme.titleLarge
        ?.copyWith(fontWeight: FontWeight.w900);
    return Scaffold(
      appBar: AppBar(title: Text(l.ingredients)),
      body: Form(
        key: _form,
        // Не ListView: он не строит поля за экраном, и форма их не проверит.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _name,
                decoration: InputDecoration(labelText: l.productName),
                validator: (v) => v!.trim().isEmpty ? l.errRequired : null,
              ),
              const SizedBox(height: 20),
              Text(l.containsLabel, style: heading),
              const Divider(thickness: 5),
              AllergenPicker(
                selected: _contains,
                onChanged: (v) => setState(() => _contains = v),
              ),
              const SizedBox(height: 20),
              Text(l.tracesLabel, style: heading),
              const Divider(thickness: 5),
              AllergenPicker(
                selected: _traces,
                onChanged: (v) => setState(() => _traces = v),
              ),
              const SizedBox(height: 24),
              Text(l.nutritionTitle, style: heading),
              const Divider(thickness: 5),
              NutrientFields(
                initial: _nutrients,
                onChanged: (n, v) =>
                    v == null ? _nutrients.remove(n) : _nutrients[n] = v,
              ),
              const SizedBox(height: 24),
              FilledButton(onPressed: _save, child: Text(l.save)),
            ],
          ),
        ),
      ),
    );
  }
}
