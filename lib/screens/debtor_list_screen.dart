import 'package:debtortrack/core/utilities/saved_currency_code.dart';
import 'package:debtortrack/core/widgets/bottom_padding.dart';
import 'package:flutter/material.dart';

import 'add_debtor.dart';
import 'debtor_details_screen.dart';
import 'settings_screen.dart';

import 'package:debtortrack/models/debtor_model.dart';

import 'dart:convert';

import 'package:debtortrack/core/services/entitlement_service.dart';
import 'package:debtortrack/screens/upgrade_screen.dart';
import 'package:debtortrack/core/utilities/format_moni_currency.dart';
import 'package:debtortrack/core/theme/app_colors.dart';
import 'package:debtortrack/core/services/notification_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:debtortrack/screens/bulk_reminder_queue_screen.dart';
import 'package:debtortrack/core/services/template_service.dart';


class DebtorListScreen extends StatefulWidget {
  const DebtorListScreen({super.key});

  @override
  State<DebtorListScreen> createState() => _DebtorListScreenState();
}

class _DebtorListScreenState extends State<DebtorListScreen> {
  final List<DebtorModel> debtors = [];
  final Set<String> _selectedDebtorIds = {};

  bool get _isSelecting => _selectedDebtorIds.isNotEmpty;

  void _toggleDebtorSelection(DebtorModel debtor) {
    setState(() {
      if (_selectedDebtorIds.contains(debtor.id)) {
        _selectedDebtorIds.remove(debtor.id);
      } else {
        _selectedDebtorIds.add(debtor.id);
      }
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedDebtorIds.clear();
    });
  }

  Future<void> _showBulkReminderSheet() async {
    final selectedDebtors = debtors
        .where(
          (debtor) => _selectedDebtorIds.contains(debtor.id) && !debtor.isPaid,
        )
        .toList();

    if (selectedDebtors.isEmpty) return;

    final templateService = TemplateService();
    final templates = await templateService.loadTemplates();
    final defaultTemplateId = await templateService.loadDefaultTemplateId();

    if (!mounted) return;

    final selectedTemplate = templates.firstWhere(
      (template) => template.id == defaultTemplateId,
      orElse: () => templates.first,
    );

    final emailCount = selectedDebtors
        .where(
          (debtor) =>
              debtor.preferredChannel == ReminderChannel.email &&
              debtor.email.trim().isNotEmpty,
        )
        .length;

    final whatsappCount = selectedDebtors
        .where(
          (debtor) =>
              debtor.preferredChannel == ReminderChannel.whatsapp &&
              debtor.phoneNumber.trim().isNotEmpty,
        )
        .length;

    final unavailableCount =
        selectedDebtors.length - emailCount - whatsappCount;

    final reachableDebtors = selectedDebtors.where((debtor) {
      if (debtor.preferredChannel == ReminderChannel.email) {
        return debtor.email.trim().isNotEmpty;
      }

      return debtor.phoneNumber.trim().isNotEmpty;
    }).toList();

    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Send selected reminders',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text('${selectedDebtors.length} unpaid debtor(s) selected.'),
                const SizedBox(height: 20),

                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.message_outlined),
                  title: const Text('Message template'),
                  subtitle: Text(selectedTemplate.name),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.email_outlined),
                  title: const Text('Email reminders'),
                  trailing: Text('$emailCount'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.chat_outlined),
                  title: const Text('WhatsApp reminders'),
                  trailing: Text('$whatsappCount'),
                ),

                if (unavailableCount > 0)
                  Text(
                    '$unavailableCount debtor(s) will be skipped because their preferred contact detail is missing.',
                  ),

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: reachableDebtors.isEmpty
                      ? null
                      : () async {
                          Navigator.pop(sheetContext);

                          final completed = await Navigator.push<bool>(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BulkReminderQueueScreen(
                                debtors: reachableDebtors,
                                template: selectedTemplate,
                                currencyCode: selectedCode,
                              ),
                            ),
                          );

                          if (completed == true && mounted) {
                            _clearSelection();
                          }
                        },
                  icon: const Icon(Icons.send_outlined),
                  label: const Text('Start sending'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  int getunpaidDebtorCount() {
    return debtors.where((debtor) => !debtor.isPaid).length;
  }

  double get _totalOutstanding => debtors
      .where((debtor) => !debtor.isPaid)
      .fold(0, (total, debtor) => total + debtor.amount);

  String _searchQuery = '';

  List<DebtorModel> get _filteredDebtors {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return debtors;
    }

    return debtors.where((debtor) {
      return debtor.name.toLowerCase().contains(query);
    }).toList();
  }

  String get _formattedTotalOutstanding =>
      formatMoniCurrency(_totalOutstanding, currencyCode: selectedCode);

  Future<void> _openSettings() async {
    final restored = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const SettingsScreen()),
    );

    if (restored == true) {
      await _loadDebtors();
    }

    await _loadTargetCurrency();
  }

  double _rawAmount(DebtorModel debtor) => debtor.amount;

  String _formattedDebtorAmount(DebtorModel debtor) =>
      formatMoniCurrency(_rawAmount(debtor), currencyCode: selectedCode);

  String selectedCode = 'USD'; // Default currency code

  @override
  void initState() {
    super.initState();
    _loadDebtors();
    _loadTargetCurrency();
  }

  Future<void> _loadTargetCurrency() async {
    final code = await getEffectiveCurrencyCode();

    if (!mounted) return;
    setState(() => selectedCode = code);
  }

  // Convert every debtor to debtors using toMap()
  Future<void> _loadDebtors() async {
    final prefs = await SharedPreferences.getInstance();
    final String? debtorsJson = prefs.getString('debtors');
    if (debtorsJson != null) {
      final List<dynamic> debtorList = jsonDecode(debtorsJson);
      final needsDebtorMigration = debtorList.any(
        (debtorMap) =>
            debtorMap is Map &&
            (debtorMap['notificationId'] == null ||
                debtorMap['id'] == null ||
                debtorMap['id'] == ''),
      );
      setState(() {
        debtors.clear();
        debtors.addAll(
          debtorList
              .map((debtorMap) => DebtorModel.fromMap(debtorMap))
              .toList(),
        );
      });
      if (needsDebtorMigration) {
        await _saveDebtors();
      }
      for (final debtor in debtors) {
        await _syncDueDateReminder(debtor);
      }
    }
  }

  // Saves the debtor to Shared Pref
  Future<void> _saveDebtors() async {
    final prefs = await SharedPreferences.getInstance();
    final String debtorsJson = jsonEncode(
      debtors.map((debtor) => debtor.toMap()).toList(),
    );
    await prefs.setString('debtors', debtorsJson);
  }

  Future<void> _syncDueDateReminder(DebtorModel debtor) async {
    try {
      if (debtor.isPaid) {
        await NotificationService.instance.cancelDueDateReminder(
          debtor.notificationId,
        );
      } else {
        await NotificationService.instance.scheduleDueDateReminder(
          id: debtor.notificationId,
          debtorName: debtor.name,
          dueDate: debtor.dueDate,
        );
      }
    } catch (error) {
      debugPrint('Could not update due-date reminder: $error');
    }
  }

  // Adds a method to display the list of debtors or a message if the list is empty
  Widget debtorList() {
    if (debtors.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person, size: 100, color: mutedTextColor),
            SizedBox(height: 16),
            Text('No debtors added yet.'),
            Text('Tap the + button to add a new debtor.'),
          ],
        ),
      );
    } else {
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(
          16,
          4,
          16,
          100,
        ).copyWith(bottom: BottomPadding.of(context, minimum: 100)),
        itemCount: _filteredDebtors.length,
        itemBuilder: (context, index) {
          final debtor = _filteredDebtors[index];
          final status = debtor.getStatus();
          final statusColors = switch (status) {
            'Overdue' => (
              background: const Color(0xFFFDE8E7),
              text: const Color(0xFFC62828),
            ),
            'Due Today' => (
              background: const Color(0xFFFFF1E0),
              text: const Color(0xFFEF6C00),
            ),
            'Paid' => (
              background: const Color(0xFFE7F6EC),
              text: const Color(0xFF2E7D32),
            ),
            _ => (
              background: const Color(0xFFEDE7F6),
              text: const Color(0xFF4D2C8D),
            ),
          };

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            elevation: 0,
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: const BorderSide(color: Color(0xFFEAE4F0)),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),

              onLongPress: debtor.isPaid
                  ? null
                  : () => _toggleDebtorSelection(debtor),

              onTap: () async {
                if (_isSelecting) {
                  if (!debtor.isPaid) {
                    _toggleDebtorSelection(debtor);
                  }
                  return;
                }
                // The details screen returns either an edit or delete action.
                final result = await Navigator.push<DebtorDetailsResult>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => DebtorDetailsScreen(
                      debtor: debtor,
                      currencyCode: selectedCode,
                    ),
                  ),
                );

                if (result == null) {
                  return;
                }

                if (result.action == DebtorDetailsAction.deleted) {
                  // `index` belongs to the filtered list. Find the debtor's
                  // actual position in the full list before removing it.
                  final originalIndex = debtors.indexOf(debtor);
                  setState(() => debtors.removeAt(originalIndex));
                  await _saveDebtors();
                  await NotificationService.instance.cancelDueDateReminder(
                    debtor.notificationId,
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Debtor deleted'),
                      backgroundColor: Color(0xFF4D2C8D),
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                } else if (result.debtor != null) {
                  // `index` belongs to the filtered list, so use the original
                  // list position when replacing an edited debtor.
                  final originalIndex = debtors.indexOf(debtor);
                  setState(() => debtors[originalIndex] = result.debtor!);
                  await _saveDebtors();
                  await _syncDueDateReminder(result.debtor!);
                }
              },

              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    if (_isSelecting) ...[
                      Checkbox(
                        value: _selectedDebtorIds.contains(debtor.id),
                        onChanged: debtor.isPaid
                            ? null
                            : (_) => _toggleDebtorSelection(debtor),
                      ),
                      const SizedBox(width: 4),
                    ],
                    CircleAvatar(
                      radius: 25,
                      backgroundColor: accentPurple,
                      child: Text(
                        debtor.name[0].toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            debtor.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          // No duedate when the user has paid
                          if (!debtor.isPaid)
                            Text(
                              debtor.getTimelineLabel(),
                              style: const TextStyle(color: Color(0xFF716580)),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          _formattedDebtorAmount(debtor),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF24202A),
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: statusColors.background,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            status,
                            style: TextStyle(
                              color: statusColors.text,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final unpaidCount = getunpaidDebtorCount();

    return Scaffold(
      backgroundColor: const Color(0xFFFCFAFF),
      appBar: AppBar(
        backgroundColor: brandPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Text(
          _isSelecting
              ? '${_selectedDebtorIds.length} selected'
              : 'DebtorTrack',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          if (_isSelecting)
            IconButton(
              icon: const Icon(Icons.close),
              tooltip: 'Cancel selection',
              onPressed: _clearSelection,
            )
          else
            IconButton(
              icon: const Icon(Icons.settings_outlined),
              tooltip: 'Settings',
              onPressed: _openSettings,
            ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              16,
              4,
              16,
              4,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  constraints: const BoxConstraints(minHeight: 170),
                  padding: const EdgeInsets.fromLTRB(18, 30, 18, 30),
                  decoration: BoxDecoration(
                    color: brandPurple,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'TOTAL OUTSTANDING',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: labelLargeText,
                          letterSpacing: 0.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formattedTotalOutstanding,
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerRight,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: accentPurple,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '$unpaidCount active',
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(color: labelLargeText),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                if (!EntitlementService.instance.isPro) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.stars_rounded,
                        size: 16,
                        color: accentPurple,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '${unpaidCount.clamp(0, 5)} of 5 free unpaid debtors',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: accentPurple,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      SizedBox(
                        width: 52,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            minHeight: 4,
                            value: (unpaidCount.clamp(0, 5) / 5).toDouble(),
                            backgroundColor: const Color(0xFFE9DDF8),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              accentPurple,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 10),
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFEDE5F4)),
                  ),
                  child: TextField(
                    style: const TextStyle(color: Color(0xFF20172E)),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    onSubmitted: (_) {
                      FocusScope.of(context).unfocus();
                    },
                    decoration: InputDecoration(
                      hintText: 'Search debtors by name...',
                      prefixIcon: const Icon(
                        Icons.search,
                        size: 19,
                        color: bodyMediumText,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFFCFAFF),
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: debtorList(),
            ),
          ),
        ],
      ),
      floatingActionButton: _isSelecting
          ? null
          : FloatingActionButton(
              onPressed: () async {
                // Navigate to the Add Debtor screen
                final debtor = await Navigator.push<DebtorModel>(
                  context,
                  MaterialPageRoute(builder: (context) => AddDebtorScreen()),
                );
                if (debtor != null) {
                  final hasReachedFreeUnpaidLimit =
                      !EntitlementService.instance.isPro &&
                      !debtor.isPaid &&
                      getunpaidDebtorCount() >= 5;

                  if (hasReachedFreeUnpaidLimit) {
                    if (!context.mounted) return;

                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const UpgradeScreen(),
                      ),
                    );
                    return;
                  }

                  setState(() => debtors.add(debtor));
                  await _saveDebtors();
                  await _syncDueDateReminder(debtor);
                }
              },
              backgroundColor: accentPurple,
              foregroundColor: Colors.white,
              child: const Icon(Icons.add),
            ),
      bottomNavigationBar: _isSelecting
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: _showBulkReminderSheet,
                  icon: const Icon(Icons.send_outlined),
                  label: Text('Send reminders (${_selectedDebtorIds.length})'),
                ),
              ),
            )
          : null,
    );
  }
}
