# Fix: Closing a picker does not restore an old keyboard

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/unfocus-before-modal
- **Needs new dependency**: none

## Why

The debtor, purchase, and adjustment pages allow typing and also open date pickers; the debtor list has a search field and opens the bulk-reminder sheet. If another field still owns focus when one of those modals opens, the keyboard can reappear when the modal closes.

## Where

```dart
// lib/screens/add_adjustable_screen.dart:33-36 — current
Future<void> _pickNewDueDate() async {
  final today = DateTime.now();
  final picked = await showDatePicker(
```

```dart
// lib/screens/add_debtor.dart:58-60 — current
void _pickDueDate() async {
  final DateTime? picked = await showDatePicker(
```

```dart
// lib/screens/add_purchase_screen.dart:26-28 — current
void _pickPurchaseDate() async {
  final DateTime? picked = await showDatePicker(
```

```dart
// lib/screens/debtor_list_screen.dart:98-101 — current
showModalBottomSheet(
  context: context,
  showDragHandle: true,
```

Each file also has an editable text field, and none of these modal-opening paths calls `FocusManager.instance.primaryFocus?.unfocus()` first.

## The fix

Call the actual focused-node API immediately before each modal opener:

```dart
FocusManager.instance.primaryFocus?.unfocus();
```

Do not use `FocusScope.of(context).unfocus()` for these modal-opening paths.

## Steps

1. In `add_adjustable_screen.dart`, put the exact unfocus call immediately before `showDatePicker` in `_pickNewDueDate`.
2. In `add_debtor.dart`, put it immediately before `showDatePicker` in `_pickDueDate`.
3. In `add_purchase_screen.dart`, put it immediately before `showDatePicker` in `_pickPurchaseDate`.
4. In `debtor_list_screen.dart`, put it immediately before `showModalBottomSheet` in `_showBulkReminderSheet`, after its asynchronous template-loading and mounted checks.
5. Keep each existing modal configuration, return value, and field behavior unchanged.

## Check it

`dart analyze` exits clean.

```text
rg -n -B 1 "showDatePicker|showModalBottomSheet" lib/screens/add_adjustable_screen.dart
rg -n -B 1 "showDatePicker" lib/screens/add_debtor.dart
rg -n -B 1 "showDatePicker" lib/screens/add_purchase_screen.dart
rg -n -B 1 "showModalBottomSheet" lib/screens/debtor_list_screen.dart
```

For each form, type into a field and open its date picker; close it and confirm the previous field does not regain focus. On the debtor list, focus search, open the selected-reminders sheet, close it, and confirm search stays unfocused.

## Don't touch

- Confirmation dialogs on pages without local text fields.
- The search field's current submit behavior.
- Any modal's business behavior or navigation.
- No dependencies.

## STOP if

- A modal is moved to a different file or its opener no longer follows the quoted path.
- A check fails twice.

## When you're done

Opening each date picker or the bulk-reminder sheet will first dismiss any lingering text focus. Verify by typing, opening, and closing each modal.
