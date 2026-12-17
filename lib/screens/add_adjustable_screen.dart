import 'package:debtortrack/core/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:debtortrack/models/balance_adjustment.dart';

class AddAdjustableScreen extends StatefulWidget {
  final double currentBalance;
  final String debtorName;

  const AddAdjustableScreen({
    super.key,
    required this.currentBalance,
    required this.debtorName,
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

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final initial = widget.debtorName.isNotEmpty
        ? widget.debtorName[0].toUpperCase()
        : '?';

    return Scaffold(
      appBar: AppBar(title: const Text('Adjust Balance')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Card(
                margin: const EdgeInsets.all(8),
                color: titleLargeText,
                child: ListTile(
                  leading: CircleAvatar(
                    radius: 25,
                    backgroundColor: accentPurple,
                    child: Text(
                      initial,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(widget.debtorName),
                  subtitle: Text('Initial balance: ${widget.currentBalance}'),
                ),
              ),
              const SizedBox(height: 10),
              RadioGroup<BalanceAdjustmentType>(
                groupValue: _selectedType,
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedType = value);
                  }
                },
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedType = BalanceAdjustmentType.debtAdded;
                          });
                        },
                        child: ListTile(
                          title: const Text('Debt added'),
                          leading: Radio<BalanceAdjustmentType>(
                            value: BalanceAdjustmentType.debtAdded,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedType = BalanceAdjustmentType.paymentReceived;
                          });
                        },
                        child: ListTile(
                          title: const Text('Payment received'),
                          leading: Radio<BalanceAdjustmentType>(
                            value: BalanceAdjustmentType.paymentReceived,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: ' ',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter an amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Enter a valid amount';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(labelText: 'Note'),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState?.validate() ?? false) {
                    Navigator.of(context).pop({
                      'amount': double.parse(_amountController.text),
                      'note': _noteController.text,
                      'type': _selectedType,
                      'date': _selectedDate,
                    });
                  }
                },
                child: const Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}


