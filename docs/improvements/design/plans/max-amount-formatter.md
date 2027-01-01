# Fix: A payment cannot be typed above the remaining balance

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/max-amount-formatter
- **Needs new dependency**: none

## Why

When recording a payment, the amount field currently accepts a number above the current balance and only displays an error on submit. Rejecting that edit as it is typed avoids a needless validation round trip while preserving the existing positive-amount and balance checks.

## Where

```dart
// lib/screens/add_adjustable_screen.dart:240-242 — current
TextFormField(
  controller: _amountController,
  onChanged: (_) {
```

```dart
// lib/screens/add_adjustable_screen.dart:266-270 — current
if (_selectedType == BalanceAdjustmentType.paymentReceived &&
    amount > widget.currentBalance) {
  return 'Payment cannot exceed the current balance';
}
```

The validator is the only current limit enforcement; the field has no `inputFormatters`.

## The fix

Add a `TextInputFormatter` that returns the previous editing value whenever the new parsed amount exceeds `maxAmount`. Empty text must pass through so the user can clear and re-enter a value. Attach it only while the selected adjustment type is `paymentReceived`, using `widget.currentBalance` as the maximum. Keep the existing validator as a defensive final check.

```dart
class MaxAmountInputFormatter extends TextInputFormatter {
  MaxAmountInputFormatter(this.maxAmount);

  final double maxAmount;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final value = double.tryParse(newValue.text);
    if (value == null || value > maxAmount) return oldValue;

    return newValue;
  }
}
```

Do not impose a new decimal-precision limit: the current field accepts decimal values and the app supports user-selected currencies. Keep the existing number keyboard and validator.

## Steps

1. Import `package:flutter/services.dart` in `add_adjustable_screen.dart`.
2. Add `MaxAmountInputFormatter` to that file, using the exact implementation above.
3. Add an `inputFormatters` list to the adjustment amount `TextFormField`; include `MaxAmountInputFormatter(widget.currentBalance)` only when `_selectedType == BalanceAdjustmentType.paymentReceived`.
4. When a user switches to `paymentReceived`, clear the current amount only if its parsed value is greater than `widget.currentBalance`; this prevents an amount entered in debt-added mode from remaining above the new mode's cap. Do not alter valid entered values.
5. Retain the current validator and its “Payment cannot exceed the current balance” message as a guard for pasted/invalid transitions and form submission.

## Check it

`dart analyze` exits clean.

```text
rg -n "class MaxAmountInputFormatter|formatEditUpdate|inputFormatters|MaxAmountInputFormatter" lib/screens/add_adjustable_screen.dart
```

With payment received selected, type an amount at the balance and confirm it is accepted; attempt a larger amount and confirm the edit is rejected. Clear the field, type a smaller decimal, and confirm the existing save validation still works. Switch from debt-added mode with an amount above the balance to payment-received and confirm the invalid amount is cleared.

## Don't touch

- The debt-added amount path, balance calculations, adjustment persistence, or save-result behavior.
- The existing validation message or current-balance source.
- Decimal precision; do not hard-code two decimal places.
- No new dependencies.

## STOP if

- Switching to payment-received would require changing the adjustment's business rules.
- A check fails twice.

## When you're done

Payment entry will stop at the current balance instead of accepting an over-limit value and waiting to show an error. Verify that an exact-balance payment still saves and an over-limit edit does not appear.
