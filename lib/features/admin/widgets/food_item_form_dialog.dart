import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/enums.dart';
import '../../../data/models/food_item_model.dart';
import '../controllers/admin_controller.dart';

class FoodItemFormDialog extends StatefulWidget {
  final FoodItemModel? existing;

  const FoodItemFormDialog({super.key, this.existing});

  @override
  State<FoodItemFormDialog> createState() => _FoodItemFormDialogState();
}

class _FoodItemFormDialogState extends State<FoodItemFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _catCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _thresholdCtrl;
  late final TextEditingController _calCtrl;
  late final TextEditingController _emojiCtrl;
  late DietaryType _dietary;
  late Set<MealType> _meals;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _catCtrl = TextEditingController(text: e?.category ?? 'Mains');
    _priceCtrl = TextEditingController(
        text: e != null ? e.price.toStringAsFixed(2) : '5.00');
    _stockCtrl =
        TextEditingController(text: e != null ? '${e.stockQuantity}' : '25');
    _thresholdCtrl = TextEditingController(
        text: e != null ? '${e.lowStockThreshold}' : '8');
    _calCtrl =
        TextEditingController(text: e != null ? '${e.calories}' : '400');
    _emojiCtrl = TextEditingController(text: e?.emoji ?? '🍽️');
    _dietary = e?.dietaryType ?? DietaryType.veg;
    _meals = e != null ? e.mealTypes.toSet() : {MealType.lunch};
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _catCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _thresholdCtrl.dispose();
    _calCtrl.dispose();
    _emojiCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_meals.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one meal type.')),
      );
      return;
    }

    final controller = Get.find<AdminController>();
    final item = FoodItemModel(
      id: widget.existing?.id ??
          'f_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      category: _catCtrl.text.trim(),
      price: double.tryParse(_priceCtrl.text) ?? 5.0,
      stockQuantity: int.tryParse(_stockCtrl.text) ?? 20,
      lowStockThreshold: int.tryParse(_thresholdCtrl.text) ?? 8,
      calories: int.tryParse(_calCtrl.text) ?? 400,
      dietaryType: _dietary,
      mealTypes: _meals.toList(),
      isAvailable: widget.existing?.isAvailable ?? true,
      emoji: _emojiCtrl.text.trim().isEmpty ? '🍽️' : _emojiCtrl.text.trim(),
    );

    await controller.saveFoodItem(item);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.existing == null ? 'Add Food Item' : 'Edit Food Item'),
      content: SizedBox(
        width: 460,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SizedBox(
                      width: 72,
                      child: TextFormField(
                        controller: _emojiCtrl,
                        decoration: const InputDecoration(labelText: 'Emoji'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _nameCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Dish Name'),
                        validator: (v) =>
                            v == null || v.trim().isEmpty ? 'Required' : null,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _descCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _catCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Category'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<DietaryType>(
                        initialValue: _dietary,
                        decoration:
                            const InputDecoration(labelText: 'Dietary'),
                        items: DietaryType.values
                            .map((d) =>
                                DropdownMenuItem(value: d, child: Text(d.label)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _dietary = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _priceCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Price'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _calCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Calories'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _stockCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Stock'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        controller: _thresholdCtrl,
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: 'Low Alert At'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Meal Slots',
                    style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: MealType.values.map((m) {
                    final selected = _meals.contains(m);
                    return FilterChip(
                      label: Text(m.label),
                      selected: selected,
                      onSelected: (val) {
                        setState(() {
                          if (val) {
                            _meals.add(m);
                          } else {
                            _meals.remove(m);
                          }
                        });
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
