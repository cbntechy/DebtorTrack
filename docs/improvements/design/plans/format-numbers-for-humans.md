# Fix: Amounts and counts read naturally in the user's region

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/format-numbers-for-humans
- **Needs new dependency**: none; `intl` is already in `pubspec.yaml`

## Why

Most debtor balances already use the currency formatter, but adjustment history and the balance-adjustment preview render raw values, while selection and reminder counters are interpolated directly. Formatting those remaining user-facing amounts and counts makes separators and currency placement match the device locale.

## Where

```dart
// lib/screens/add_adjustable_screen.dart:176-180 — current
subtitle: Text(
  'Initial balance: ${widget.currentBalance}',
  style: Theme.of(context).textTheme.bodySmall
      ?.copyWith(fontSize: 14, fontWeight: FontWeight.w100),
),
```

```dart
// lib/screens/add_adjustable_screen.dart:198 — current
'\$${_previewBalance.toStringAsFixed(2)}',
```

```dart
// lib/screens/debtor_details_screen.dart:610 — current
' • Balance: ${adjustment.balanceAfter.toStringAsFixed(2)}',
```

```dart
// lib/screens/debtor_details_screen.dart:613 — current
'${isPayment ? '-' : '+'}${adjustment.amount.toStringAsFixed(2)}',
```

```dart
// lib/screens/debtor_list_screen.dart:114, 127, 133, 138 — current
Text('${selectedDebtors.length} unpaid debtor(s) selected.'),
trailing: Text('$emailCount'),
trailing: Text('$whatsappCount'),
'$unavailableCount debtor(s) will be skipped because their preferred contact detail is missing.',
```

```dart
// lib/screens/debtor_list_screen.dart:511, 592, 614, 726 — current
? '${_selectedDebtorIds.length} selected'
'$unpaidCount active'
'${unpaidCount.clamp(0, 5)} of 5 free unpaid debtors'
label: Text('Send reminders (${_selectedDebtorIds.length})'),
```

```dart
// lib/screens/bulk_reminder_queue_screen.dart:115 — current
title: Text('Reminder ${_currentIndex + 1} of ${widget.debtors.length}'),
```

```dart
// lib/onboardings/onboarding1_screen.dart:115 — current
subtitle: Text("Paid \$45.00 just now"),
```

The debtor list's outstanding total, debtor card balances, and prices supplied by the store already use localized formatting; preserve those paths. The current route to `AddAdjustableScreen` does not pass a currency code:

```dart
// lib/screens/debtor_details_screen.dart:519 — current
builder: (context) => AddAdjustableScreen(
  currentBalance: widget.debtor.amount,
  debtorName: widget.debtor.name,
  wasPaid: widget.debtor.isPaid,
),
```

## The fix

Reuse `formatMoniCurrency` for every displayed money value. Add one count formatter in the existing currency utility using `NumberFormat.decimalPatternDigits` and the same platform locale already used by `formatMoniCurrency`:

```dart
String formatMoniCount(num value) {
  final locale = PlatformDispatcher.instance.locale.toString();
  return NumberFormat.decimalPatternDigits(
    locale: locale,
    decimalDigits: 0,
  ).format(value);
}
```

Pass the existing debtor currency code into `AddAdjustableScreen`; use it for the initial and preview balances. Format all changing counts in the debtor-list summary, reminder sheet, selection labels, and bulk-reminder progress title. The onboarding sample should use `formatMoniCurrency(45)` so it uses the locale-default currency when no user-selected currency is available.

## Steps

1. Add `formatMoniCount` to `lib/core/utilities/format_moni_currency.dart`, reusing its existing `intl` and `PlatformDispatcher` imports.
2. Add a required `currencyCode` field to `AddAdjustableScreen`. Pass `widget.currencyCode` from `DebtorDetailsScreen` at its existing constructor call.
3. Import `format_moni_currency.dart` in `add_adjustable_screen.dart`; format `widget.currentBalance` with `formatMoniCurrency(widget.currentBalance, currencyCode: widget.currencyCode)` and `_previewBalance` with `formatMoniCurrency(_previewBalance, currencyCode: widget.currencyCode)`. Remove the hard-coded dollar sign and `toStringAsFixed`.
4. In `debtor_details_screen.dart`, format `adjustment.balanceAfter` with `formatMoniCurrency(adjustment.balanceAfter, currencyCode: widget.currencyCode)` and `adjustment.amount` with `formatMoniCurrency(adjustment.amount, currencyCode: widget.currencyCode)`. Keep the existing payment/debt sign.
5. In `debtor_list_screen.dart`, use `formatMoniCount` for the displayed selected-debtor, email, WhatsApp, unavailable, unpaid, free-limit, and CTA counts. Format the fixed free limit `5` with the same helper.
6. In `bulk_reminder_queue_screen.dart`, format `_currentIndex + 1` and `widget.debtors.length` with `formatMoniCount`.
7. In `onboarding1_screen.dart`, replace the literal currency string with a non-const `Text` using `formatMoniCurrency(45)`, preserving “Paid” and “just now”.
8. Leave amount parsing, stored values, status decisions, and the free-tier limit unchanged.

## Check it

`dart analyze` exits clean.

```text
rg -n "formatMoniCount" lib/core/utilities/format_moni_currency.dart
rg -n "formatMoniCurrency|currencyCode" lib/screens/add_adjustable_screen.dart
rg -n "formatMoniCurrency" lib/screens/debtor_details_screen.dart
rg -n "formatMoniCount" lib/screens/debtor_list_screen.dart
rg -n "formatMoniCount" lib/screens/bulk_reminder_queue_screen.dart
rg -n "formatMoniCurrency\\(45" lib/onboardings/onboarding1_screen.dart
```

Confirm `toStringAsFixed` and raw currency interpolation are gone from the named amount displays, not from model serialization or unrelated code.

## Don't touch

- Number values in sentences that identify an item rather than communicate an amount or count.
- Existing formatted debtor balances and store-provided price strings.
- Persistence formats or amount validation.
- No dependency changes.

## STOP if

- Passing the currency code requires changing any calculation or saved model value.
- A check fails twice.

## When you're done

Adjustment balances, history, and reminder counts will use locale-aware display formatting. Check a balance adjustment and the selected-reminders sheet using a locale with non-US separators.
