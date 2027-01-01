# Fix: Changing and aligned numbers stay visually steady

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/tabular-figures
- **Needs new dependency**: none

## Why

The outstanding total and adjustment preview change as balances change, counters advance through selection and reminder flows, and history amounts sit in repeated rows. Proportional digits make these values shift or compare less cleanly; tabular figures give each digit equal width without changing ordinary prose.

## Where

```dart
// lib/screens/debtor_list_screen.dart:568 — current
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
```

The debtor list also displays changing unpaid and selected counts in its summary, app-bar title, reminder-sheet counts, and bottom action label (lines 114, 127, 133, 138, 511, 592, 614, and 726).

```dart
// lib/screens/debtor_list_screen.dart:460 — current
_formattedDebtorAmount(debtor),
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
// lib/screens/bulk_reminder_queue_screen.dart:115 — current
title: Text('Reminder ${_currentIndex + 1} of ${widget.debtors.length}'),
```

## The fix

Apply `FontFeature.tabularFigures()` only to the changing or aligned numeric labels listed above. Use `fontFeatures: const [FontFeature.tabularFigures()]` on the `TextStyle` for totals, balance amounts, the progress title, and the count-bearing labels. Do not set it globally or on normal sentences.

## Steps

1. In `debtor_list_screen.dart`, add `fontFeatures: const [FontFeature.tabularFigures()]` to the styles for `_formattedTotalOutstanding`, `_formattedDebtorAmount`, the unpaid-count summary, the free-limit count, the selected-count app-bar title, each reminder-sheet count, and the selected-reminders button label.
2. In `add_adjustable_screen.dart`, add the feature to the changing new-balance preview text style.
3. In `debtor_details_screen.dart`, add it to both history balance and trailing adjustment amount text styles.
4. In `bulk_reminder_queue_screen.dart`, give the reminder progress title a style with tabular figures.
5. Preserve each current font family, size, weight, color, and alignment when adding the feature.

## Check it

`dart analyze` exits clean.

```text
rg -n "FontFeature\\.tabularFigures" lib/screens/debtor_list_screen.dart
rg -n "FontFeature\\.tabularFigures" lib/screens/add_adjustable_screen.dart
rg -n "FontFeature\\.tabularFigures" lib/screens/debtor_details_screen.dart
rg -n "FontFeature\\.tabularFigures" lib/screens/bulk_reminder_queue_screen.dart
```

Manually add/remove a debtor, change the adjustment preview, and advance a bulk reminder. Confirm only numeric glyph spacing changes and the text labels remain unchanged.

## Don't touch

- Numbers embedded in ordinary explanatory sentences.
- Dates, identifiers, or static onboarding copy.
- Currency formatting or numerical calculations.
- No dependencies and no global typography changes.

## STOP if

- A listed number is no longer changing or aligned in its current layout.
- A check fails twice.

## When you're done

Balances and progress counters will keep their digits aligned as they change. Check the outstanding-total card, balance history, and bulk-reminder progress.
