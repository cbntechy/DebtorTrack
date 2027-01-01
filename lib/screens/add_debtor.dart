import 'package:debtortrack/models/debtor_model.dart';
import 'package:debtortrack/core/widgets/bottom_padding.dart';
import 'package:flutter/material.dart';
import 'package:debtortrack/core/theme/app_colors.dart';

class AddDebtorScreen extends StatefulWidget {
  final DebtorModel? existingDebtor;

  const AddDebtorScreen({super.key, this.existingDebtor});

  @override
  State<AddDebtorScreen> createState() => _AddDebtorScreenState();
}

class _AddDebtorScreenState extends State<AddDebtorScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  DateTime? _selectedDueDate;
  bool _isPaid = false;
  ReminderChannel _preferredChannel = ReminderChannel.email;
  bool get _isEditing => widget.existingDebtor != null;

  @override
  void initState() {
    super.initState();
    final debtor = widget.existingDebtor;
    if (debtor != null) {
      _nameController.text = debtor.name;
      _amountController.text = debtor.amount.toString();
      _emailController.text = debtor.email;
      _phoneNumberController.text = debtor.phoneNumber;
      _preferredChannel = debtor.preferredChannel;
      _noteController.text = debtor.note;
      _selectedDueDate = debtor.dueDate;
      _dueDateController.text = debtor.dueDate
          .toLocal()
          .toIso8601String()
          .split('T')
          .first;
      _isPaid = debtor.isPaid;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _emailController.dispose();
    _phoneNumberController.dispose();
    _noteController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }

  void _pickDueDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDueDate ?? DateTime.now(),
      firstDate: DateTime(2026),
      lastDate: DateTime(2050),
    );

    if (picked != null) {
      setState(() {
        _selectedDueDate = picked;
        _dueDateController.text = picked.toIso8601String().split('T').first;
      });
    }
  }

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  InputDecoration _fieldDecoration({
    required String label,
    String? prefixText,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF716580)),
      prefixText: prefixText,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE1DAEA)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFE1DAEA)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: accentPurple, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFF),
      appBar: AppBar(
        title: Text(
          _isEditing ? 'Edit debtor' : 'Add debtor',
          style: Theme.of(context).textTheme.titleLarge
              ?.copyWith(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          24,
          28,
          24,
          32,
        ).copyWith(bottom: BottomPadding.of(context, minimum: 32)),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: _fieldDecoration(label: 'Name'),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // Shows amount textform
              TextFormField(
                controller: _amountController,
                decoration: _fieldDecoration(
                  label: 'Amount owed',
                  prefixText: r'$ ',
                ),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Please enter a valid number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 20),

              // The Number textform
              TextFormField(
                controller: _phoneNumberController,
                keyboardType: TextInputType.phone,
                decoration: _fieldDecoration(label: 'WhatsApp Number'),
                validator: (value) {
                  final phoneNumber = (value ?? '').replaceAll(
                    RegExp(r'\D'),
                    '',
                  );

                  if (_preferredChannel == ReminderChannel.whatsapp &&
                      phoneNumber.isEmpty) {
                    return 'Enter a WhatsApp number for WhatsApp reminders';
                  }

                  if (phoneNumber.isNotEmpty && phoneNumber.length < 10) {
                    return 'Enter a valid number with country code';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),
              // The Email Textform
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: _fieldDecoration(label: 'Email address'),
                validator: (value) {
                  final email = value?.trim() ?? '';

                  if (_preferredChannel == ReminderChannel.email &&
                      email.isEmpty) {
                    return 'Enter an email address for email reminders';
                  }

                  if (email.isNotEmpty &&
                      !email.contains('@') &&
                      !email.contains('.')) {
                    return 'Please enter a valid email';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 20),
              // Preferred channel
              Text(
                'Preferred channel for reminders',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: ChoiceChip(
                      label: Text('Email'),
                      selected: _preferredChannel == ReminderChannel.email,
                      onSelected: (_) {
                        setState(() {
                          _preferredChannel = ReminderChannel.email;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    flex: 1,
                    child: ChoiceChip(
                      label: Text('WhatsApp'),
                      selected: _preferredChannel == ReminderChannel.whatsapp,
                      onSelected: (_) {
                        setState(() {
                          _preferredChannel = ReminderChannel.whatsapp;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Note description
              TextFormField(
                controller: _noteController,
                minLines: 3,
                maxLines: 5,
                maxLength: 300,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                decoration: _fieldDecoration(label: 'Notes (optional)'),
              ),
              const SizedBox(height: 20),

              // The Date form
              TextFormField(
                controller: _dueDateController,
                decoration: _fieldDecoration(
                  label: 'Due date',
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a due date';
                  }
                  return null;
                },
                onTap: () {
                  _pickDueDate();
                },
                readOnly: true,
              ),

              const SizedBox(height: 20),
              if (_isEditing)
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Paid'),
                  value: _isPaid,
                  onChanged: (value) {
                    setState(() {
                      _isPaid = value;
                    });
                  },
                ),

              const SizedBox(height: 32),
              // Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      final debtor = DebtorModel(
                        name: _nameController.text.trim(),
                        amount: double.parse(_amountController.text),
                        phoneNumber: _phoneNumberController.text.trim(),
                        email: _emailController.text.trim(),
                        preferredChannel: _preferredChannel,
                        note: _noteController.text.trim(),
                        dueDate: _selectedDueDate!,
                        paidAt: _isPaid
                            ? widget.existingDebtor?.paidAt ?? DateTime.now()
                            : null,
                        isPaid: _isPaid,
                        id: widget.existingDebtor?.id,
                        notificationId: widget.existingDebtor?.notificationId,
                      );
                      Navigator.pop(context, debtor);
                    }
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: accentPurple,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  child: Text(_isEditing ? 'Save changes' : 'Save debtor'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
