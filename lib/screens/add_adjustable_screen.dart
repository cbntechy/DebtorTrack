import 'package:debtortrack/core/theme/app_colors.dart';
import 'package:debtortrack/core/widgets/bottom_padding.dart';
import 'package:flutter/material.dart';
import 'package:debtortrack/models/balance_adjustment.dart';

class AddAdjustableScreen extends StatefulWidget {
  final double currentBalance;
  final String debtorName;
  final bool wasPaid;
  const AddAdjustableScreen({
    super.key,
    required this.currentBalance,
    required this.debtorName,
    required this.wasPaid,
  });

  @override
  State<AddAdjustableScreen> createState() => _AddAdjustableScreenState();
}

class _AddAdjustableScreenState extends State<AddAdjustableScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  BalanceAdjustmentType _selectedType = BalanceAdjustmentType.debtAdded;

  final DateTime _selectedDate = DateTime.now();
  DateTime? _newDueDate;
  bool get _needsNewDueDate =>
      widget.wasPaid && _selectedType == BalanceAdjustmentType.debtAdded;

  Future<void> _pickNewDueDate() async {
    final today = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: _newDueDate ?? today,
      firstDate: today,
      lastDate: DateTime(today.year + 50),
    );

    if (picked != null && mounted) {
      setState(() {
        _newDueDate = picked;
      });
    }
  }

  Widget _buildAdjustmentOption({
    required BalanceAdjustmentType type,
    required String label,
    required IconData icon,
  }) {
    final isSelected = _selectedType == type;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedType = type;
        });
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : brandPurple,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? accentPurple : brandPurple,
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? accentPurple : Colors.white),
            const SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? accentPurple : Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _saveAdjustment() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    // We will calculate and return the adjustment here next.
    final enteredAmount = double.parse(_amountController.text.trim());

    final newBalance = _selectedType == BalanceAdjustmentType.paymentReceived
        ? widget.currentBalance - enteredAmount
        : widget.currentBalance + enteredAmount;

    final adjustment = BalanceAdjustment(
      type: _selectedType,
      amount: enteredAmount,
      note: _noteController.text.trim(),
      date: _selectedDate,
      balanceAfter: newBalance,
      dueDateAfter: _needsNewDueDate ? _newDueDate : null,
    );

    if (_needsNewDueDate && _newDueDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Choose a new due date before saving')),
      );
      return;
    }

    Navigator.pop(context, adjustment);
  }

  double get _previewBalance {
    final enteredAmount = double.tryParse(_amountController.text.trim()) ?? 0;

    if (_selectedType == BalanceAdjustmentType.paymentReceived) {
      return widget.currentBalance - enteredAmount;
    }

    return widget.currentBalance + enteredAmount;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Adjust Balance',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(color: Colors.black),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24)
              .copyWith(bottom: BottomPadding.of(context, minimum: 24)),
          children: [
            Card(
              margin: EdgeInsets.all(8),
              color: titleLargeText,
              child: ListTile(
                leading: CircleAvatar(
                  radius: 25,
                  backgroundColor: accentPurple,
                  child: Text(
                    widget.debtorName[0].toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  widget.debtorName,
                  style: Theme.of(context).textTheme.bodyLarge
                      ?.copyWith(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  'Initial balance: ${widget.currentBalance}',
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(fontSize: 14, fontWeight: FontWeight.w100),
                ),
                trailing: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'New balance',
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        color: accentPurple,
                      ),
                      child: Text(
                        '\$${_previewBalance.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: titleLargeText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 15),

            Row(
              children: [
                Expanded(
                  child: _buildAdjustmentOption(
                    type: BalanceAdjustmentType.paymentReceived,
                    label: 'Payment received',
                    icon: Icons.remove,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildAdjustmentOption(
                    type: BalanceAdjustmentType.debtAdded,
                    label: 'Debt added',
                    icon: Icons.add,
                  ),
                ),
              ],
            ),

            SizedBox(height: 10),

            Material(
              color: titleLargeText,
              child: Column(
                children: [
                  TextFormField(
                    controller: _amountController,
                    onChanged: (_) {
                      setState(() {});
                    },
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Adjustment amount',
                      prefixText: '\$ ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(.circular(8)),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter an amount';
                      }
                      final amount = double.tryParse(value.trim());
                      if (amount == null) {
                        return 'Enter a valid number';
                      }
                      if (amount <= 0) {
                        return 'Amount must be greater than zero';
                      }
                      if (_selectedType ==
                              BalanceAdjustmentType.paymentReceived &&
                          amount > widget.currentBalance) {
                        return 'Payment cannot exceed the current balance';
                      }
                      return null;
                    },
                  ),

                  SizedBox(height: 10),
                  // Comes into use when the debtor has already paid, but wants to add another debt.
                  if (_needsNewDueDate) ...[
                    const SizedBox(height: 12),

                    OutlinedButton.icon(
                      onPressed: _pickNewDueDate,
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        _newDueDate == null
                            ? 'Choose new due date'
                            : 'Due date: ${MaterialLocalizations.of(context).formatMediumDate(_newDueDate!)}',
                      ),
                    ),
                  ],
                  SizedBox(height: 10),

                  Text('Reason / Note', textAlign: TextAlign.left),
                  // The note TextForm
                  TextFormField(
                    controller: _noteController,
                    maxLines: 1,
                    decoration: const InputDecoration(
                      labelText: 'Reason / Note (Optional)',
                      hintText: 'e.g. Partial cash payment or added delivery',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(.circular(8)),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: _saveAdjustment,
              style: ElevatedButton.styleFrom(
                backgroundColor: accentPurple,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Save Adjustment',
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(color: titleLargeText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
