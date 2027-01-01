# Fix: Form keyboards move forward and submit where appropriate

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/text-input-action
- **Needs new dependency**: none

## Why

The add-debtor and balance-adjustment forms have multiple single-line text fields without keyboard actions. Users must tap each next field or the save button instead of moving through the form from the keyboard.

## Where

```dart
// lib/screens/add_debtor.dart:125 — current
TextFormField(
  controller: _nameController,
  textCapitalization: TextCapitalization.words,
```

The same form has single-line amount, phone, and email fields at lines 140, 161, and 186. Its notes field is multiline and its due-date field is read-only.

```dart
// lib/screens/add_adjustable_screen.dart:240 — current
TextFormField(
  controller: _amountController,
  onChanged: (_) {
    setState(() {});
```

```dart
// lib/screens/add_adjustable_screen.dart:294-296 — current
TextFormField(
  controller: _noteController,
  maxLines: 1,
```

## The fix

Set `TextInputAction.next` on non-final single-line fields so Flutter focuses the next field automatically. Set `TextInputAction.done` on the final single-line field and wire `onFieldSubmitted` to the same save method as the form's visible button. Keep multiline fields at their default newline action and do not assign an action to read-only date fields.

## Steps

1. In `add_debtor.dart`, add `textInputAction: TextInputAction.next` to the name, amount, and phone fields.
2. Add `textInputAction: TextInputAction.done` and `onFieldSubmitted: (_) => _saveDebtor()` to the email field.
3. Extract the existing save button's validation, `DebtorModel` construction, and `Navigator.pop(context, debtor)` into `_saveDebtor()`. Call `_saveDebtor` from both the button and the email field. Preserve every existing model value, validation rule, and navigation result.
4. In `add_adjustable_screen.dart`, add `textInputAction: TextInputAction.next` to the amount field.
5. Add `textInputAction: TextInputAction.done` and `onFieldSubmitted: (_) => _saveAdjustment()` to the one-line note field.
6. Leave multiline note/message fields and read-only date fields unchanged.

## Check it

`dart analyze` exits clean.

```text
rg -n "textInputAction:|onFieldSubmitted:" lib/screens/add_debtor.dart
rg -n "textInputAction:|onFieldSubmitted:" lib/screens/add_adjustable_screen.dart
```

Tap Next through the add-debtor name, amount, and phone fields. Press Done in email and in the adjustment note; confirm each invokes the same validation and save outcome as its button. Confirm the multiline message field still inserts a newline.

## Don't touch

- Form validators, saved debtor/adjustment values, and visible button styling.
- Read-only date fields or multiline fields.
- No dependencies.

## STOP if

- The add-debtor save handler cannot be extracted without changing which values are saved or when the route pops.
- A check fails twice.

## When you're done

The keyboard will offer Next through the single-line fields and Done to save from the final field. Verify the actions in both forms without changing their save behavior.
