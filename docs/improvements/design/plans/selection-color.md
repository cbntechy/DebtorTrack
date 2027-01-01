# Fix: Text selection uses DebtorTrack's purple

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/selection-color
- **Needs new dependency**: none

## Why

Text fields currently inherit Flutter's default selection and cursor tints rather than the app's purple brand. Applying the selection colors once in the app theme makes selection, cursor, and handles feel consistent across all editable fields.

## Where

`MaterialApp` uses `AppTheme.light`, whose theme currently has no selection theme:

```dart
// lib/core/theme/app_theme.dart:57 — current
static final ThemeData light = ThemeData(
  useMaterial3: true,
  textTheme: appTextTheme,
);
```

An editable field is present in the add-debtor form:

```dart
// lib/screens/add_debtor.dart:125 — current
TextFormField(
  controller: _nameController,
  textCapitalization: TextCapitalization.words,
  decoration: _fieldDecoration(label: 'Name'),
```

## The fix

Add `TextSelectionThemeData` to `AppTheme.light`, using `accentPurple` (`#4D2C8D`) with 30% opacity behind selected text and the full accent color for the cursor and handles.

```dart
textSelectionTheme: TextSelectionThemeData(
  selectionColor: accentPurple.withValues(alpha: 0.3),
  selectionHandleColor: accentPurple,
  cursorColor: accentPurple,
),
```

Import `app_colors.dart` in `app_theme.dart`. Keep the rest of the theme unchanged.

## Steps

1. Add `import 'package:debtortrack/core/theme/app_colors.dart';` to `lib/core/theme/app_theme.dart`.
2. Add the exact `textSelectionTheme` block above to `AppTheme.light`.
3. Do not add a separate selection theme to individual forms; the theme is app-wide.

## Check it

`dart analyze` exits clean.

```text
rg -n "textSelectionTheme|selectionColor: accentPurple|selectionHandleColor: accentPurple|cursorColor: accentPurple" lib/core/theme/app_theme.dart
```

Manually select text in an add-debtor field and confirm the selection tint, cursor, and handles use the purple accent.

## Don't touch

- The existing typography or any screen-specific input decoration.
- Business logic, state management, or navigation.
- No new dependencies.

## STOP if

- `AppTheme.light` is no longer the theme supplied to `MaterialApp`.
- A check fails twice.

## When you're done

Text selection will use the same purple accent as the app's primary actions. Open an add-debtor field and select a few characters to see the change.
