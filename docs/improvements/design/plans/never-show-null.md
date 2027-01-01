# Fix: Missing account email has a clear placeholder

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/never-show-null
- **Needs new dependency**: none

## Why

The backup screen reads the signed-in email from Supabase and turns a missing value into an empty string, leaving a blank value under “Signed in as.” A shared string guard must also reject the serialized text `null`, so incomplete account data never looks like a rendering failure.

## Where

```dart
// lib/screens/backup_screen.dart:151 — current
final email = Supabase.instance.client.auth.currentUser?.email ?? '';
```

```dart
// lib/screens/backup_screen.dart:173 — current
Text(email, style: Theme.of(context).textTheme.titleMedium),
```

## The fix

Add the catalog's nullable-string extension and call its `orPlaceholder` method at the display boundary. Use `N/A` for a missing account email. The extension must handle null, empty text, and the literal `"null"`.

```dart
// lib/core/utilities/string_x.dart — target
extension StringX on String? {
  bool get isUsable {
    return this != null && this!.isNotEmpty && this != 'null';
  }

  String orPlaceholder([String placeholder = '-']) {
    if (!isUsable) return placeholder;
    return this!;
  }
}
```

## Steps

1. Create `lib/core/utilities/string_x.dart` with the extension above.
2. In `backup_screen.dart`, import `string_x.dart`.
3. Keep the nullable source value: assign `Supabase.instance.client.auth.currentUser?.email` to `email` without `?? ''`.
4. Replace `Text(email, style: Theme.of(context).textTheme.titleMedium)` with `Text(email.orPlaceholder('N/A'), style: Theme.of(context).textTheme.titleMedium)`.
5. Do not change the sign-in flow or the separate backup-date fallback messages.

## Check it

`dart analyze` exits clean.

```text
rg -n "extension StringX|isUsable|orPlaceholder" lib/core/utilities/string_x.dart
rg -n "currentUser\\?\\.email|orPlaceholder\\('N/A'\\)" lib/screens/backup_screen.dart
```

Verify the extension returns the placeholder for null, `''`, and `'null'`, and preserves a non-empty email.

## Don't touch

- Other account or debtor fields; this finding is grounded in the email displayed on the backup screen.
- Backup authentication or network behavior.
- No new dependencies.

## STOP if

- The account email is no longer sourced from `currentUser?.email`.
- A check fails twice.

## When you're done

The backup screen will show `N/A` instead of an empty account row when no usable email is available. Open Cloud Backup while signed in to verify the normal email still appears.
