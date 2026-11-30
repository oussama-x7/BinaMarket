import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../business_logic/project_tracking_helpers.dart';
import '../data/mock_project_data.dart';

class AddExpenseButton extends StatelessWidget {
  const AddExpenseButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: double.infinity,
    child: FilledButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add Expense'),
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textLight,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    ),
  );
}

Future<void> showAddExpenseSheet({
  required BuildContext context,
  required List<ConstructionPhase> phases,
  required bool Function({
    required String description,
    required int amountDa,
    required DateTime date,
    required String phaseId,
    required String category,
  })
  onSave,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: AppColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (BuildContext context) =>
        _AddExpenseForm(phases: phases, onSave: onSave),
  );
}

class _AddExpenseForm extends StatefulWidget {
  const _AddExpenseForm({required this.phases, required this.onSave});

  final List<ConstructionPhase> phases;
  final bool Function({
    required String description,
    required int amountDa,
    required DateTime date,
    required String phaseId,
    required String category,
  })
  onSave;

  @override
  State<_AddExpenseForm> createState() => _AddExpenseFormState();
}

class _AddExpenseFormState extends State<_AddExpenseForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _description = TextEditingController();
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _category = TextEditingController();
  late String? _phaseId = widget.phases.isEmpty ? null : widget.phases.first.id;
  DateTime _date = DateTime.now();
  String? _saveError;

  @override
  void dispose() {
    _description.dispose();
    _amount.dispose();
    _category.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? value = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (value != null) setState(() => _date = value);
  }

  void _save() {
    if (!_formKey.currentState!.validate() || _phaseId == null) return;
    final int? amount = int.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _saveError = 'Enter an amount greater than zero.');
      return;
    }
    final bool saved = widget.onSave(
      description: _description.text,
      amountDa: amount,
      date: _date,
      phaseId: _phaseId!,
      category: _category.text,
    );
    if (!saved) {
      setState(
        () => _saveError = 'The expense could not be saved. Check the details.',
      );
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Add Expense',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  tooltip: 'Close',
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _description,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Expense description',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) =>
                  value == null || value.trim().isEmpty
                  ? 'Enter a description'
                  : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _amount,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Amount (DA)',
                border: OutlineInputBorder(),
              ),
              validator: (String? value) {
                final int? amount = int.tryParse((value ?? '').trim());
                return amount == null || amount <= 0
                    ? 'Enter an amount greater than zero'
                    : null;
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _phaseId,
              decoration: const InputDecoration(
                labelText: 'Construction phase',
                border: OutlineInputBorder(),
              ),
              items: widget.phases
                  .map(
                    (ConstructionPhase phase) => DropdownMenuItem<String>(
                      value: phase.id,
                      child: Text(phase.name, overflow: TextOverflow.ellipsis),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (String? value) => setState(() => _phaseId = value),
              validator: (String? value) =>
                  value == null ? 'Choose a construction phase' : null,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _category,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Category or notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined, size: 18),
              label: Text(
                'Expense date: ${ProjectTrackingHelpers.formatDate(_date)}',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.navy,
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
            if (_saveError != null) ...[
              const SizedBox(height: 8),
              Text(
                _saveError!,
                style: const TextStyle(color: AppColors.error, fontSize: 12),
              ),
            ],
            const SizedBox(height: 14),
            FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textLight,
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Save Expense'),
            ),
          ],
        ),
      ),
    ),
  );
}
