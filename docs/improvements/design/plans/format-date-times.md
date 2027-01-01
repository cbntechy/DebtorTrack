# Fix: Dates read naturally in the user's language

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/format-date-times
- **Needs new dependency**: none; `intl` is already in `pubspec.yaml`

## Why

The debtor and purchase forms show ISO dates directly, the bulk reminder preview passes an ISO date into its user-facing message, and the cloud backup screen assembles a numeric date/time manually. Those formats are machine-shaped or region-ambiguous; use `intl` with the device locale for user-visible dates.

## Where

```dart
// lib/screens/add_debtor.dart:38-42 — current
_dueDateController.text = debtor.dueDate
    .toLocal()
    .toIso8601String()
    .split('T')
    .first;
```

```dart
// lib/screens/add_debtor.dart:69 — current
_dueDateController.text = picked.toIso8601String().split('T').first;
```

```dart
// lib/screens/add_purchase_screen.dart:34-40 — current
_purchaseDateController.text = picked
    .toIso8601String()
    .split('T')
    .first;
```

```dart
// lib/screens/bulk_reminder_queue_screen.dart:36-40 — current
final dueDate = debtor.dueDate
    .toLocal()
    .toIso8601String()
    .split('T')
    .first;
```

```dart
// lib/screens/backup_screen.dart:61-63 — current
return 'Last backup: ${date.day}/${date.month}/${date.year} '
    'at ${date.hour.toString().padLeft(2, '0')}:'
    '${date.minute.toString().padLeft(2, '0')}';
```

```dart
// lib/core/utilities/date_formatter.dart:3-7 — current
String formatLongDate(DateTime date) {
  final localDate = date.toLocal();
  final day = localDate.day;
  return '${_ordinalDay(day)} ${DateFormat('MMM, y').format(localDate)}';
}
```

## The fix

Use the existing `intl` dependency and a shared formatter that passes the device locale to `DateFormat`. Initialize locale data once before `runApp`. Provide a short date (`d MMM yyyy`), a long date (`d MMMM yyyy`), and a date/time (`d MMMM yyyy, HH:mm`) for the display contexts listed above. Keep ISO strings in model serialization and backend data; only replace strings shown to users.

```dart
// lib/core/utilities/date_formatter.dart — target API
String formatShortDate(DateTime date);
String formatLongDate(DateTime date);
String formatLongDateTime(DateTime date);
```

Each formatter must use `PlatformDispatcher.instance.locale.toString()` as the `DateFormat` locale and `date.toLocal()`. Remove the English ordinal suffix helper; the localized date patterns provide the correct month/date order.

## Steps

1. In `date_formatter.dart`, import `dart:ui` and keep the existing `intl` import. Implement the three functions above using `DateFormat('d MMM yyyy', locale)`, `DateFormat('d MMMM yyyy', locale)`, and `DateFormat('d MMMM yyyy, HH:mm', locale)` respectively. Use `date.toLocal()` for each.
2. In `main.dart`, import `package:intl/date_symbol_data_local.dart` and await `initializeDateFormatting()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp`.
3. In `add_debtor.dart`, import `date_formatter.dart` and use `formatShortDate(debtor.dueDate)` for the existing-debtor controller value and `formatShortDate(picked)` when a due date is selected.
4. In `add_purchase_screen.dart`, import `date_formatter.dart` and use `formatShortDate(picked)` for the selected purchase-date controller value.
5. In `bulk_reminder_queue_screen.dart`, import `date_formatter.dart` and use `formatShortDate(debtor.dueDate)` for the `{dueDate}` message placeholder.
6. In `backup_screen.dart`, import `date_formatter.dart`, retain the existing null/invalid-date guards, and return `Last backup: ${formatLongDateTime(date)}` for a parsed date.
7. Update `formatLongDate` to use the localized long-date pattern so the debtor-details reminder body is localized too; that screen already imports `date_formatter.dart`.
8. Leave `MaterialLocalizations.formatMediumDate` calls as-is; they already use Flutter's localized date formatting. Do not change ISO serialization in models.

## Check it

`dart analyze` exits clean.

```text
rg -n "formatShortDate|formatLongDate|formatLongDateTime" lib/core/utilities/date_formatter.dart
rg -n "formatShortDate" lib/screens/add_debtor.dart
rg -n "formatShortDate" lib/screens/add_purchase_screen.dart
rg -n "formatShortDate" lib/screens/bulk_reminder_queue_screen.dart
rg -n "formatLongDateTime" lib/screens/backup_screen.dart
rg -n "initializeDateFormatting" lib/main.dart
```

Verify no displayed date in these screens is assembled from `toIso8601String`, `day/month/year`, or manual hour/minute interpolation. Preserve ISO strings used only for persistence.

## Don't touch

- Date serialization in debtor, purchase, or adjustment models.
- Existing `MaterialLocalizations.formatMediumDate` UI output.
- Date selection ranges or due-date behavior.
- No dependencies.

## STOP if

- A formatter change alters a saved date or a reminder's actual scheduled date.
- A check fails twice.

## When you're done

Due dates, purchase dates, reminder previews, and backup timestamps will follow the device's locale. Open an existing debtor and a backup record using a non-US locale to verify both date order and month language.
