# Fix: The last list item has room above the system bar

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/safe-area-replacement
- **Needs new dependency**: none

## Why

The debtor list and other long screens use fixed bottom spacing or a `SafeArea` around the scrollable, rather than spacing based on the device's system bar. The final item can feel cut off or crowded at the bottom on devices with different insets.

## Where

Every full-page vertical scrollable identified in this app:

```dart
// lib/screens/add_adjustable_screen.dart:150 — current
body: SafeArea(
  child: Form(
    key: _formKey,
    child: ListView(
      padding: const EdgeInsets.all(24),
```

```dart
// lib/screens/debtor_details_screen.dart:255 — current
body: SafeArea(
  child: SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 24),
```

```dart
// lib/screens/add_purchase_screen.dart:93 — current
body: SingleChildScrollView(
  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
```

```dart
// lib/screens/add_debtor.dart:118 — current
body: SingleChildScrollView(
  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
```

```dart
// lib/screens/backup_screen.dart:165 — current
: ListView(
    padding: const EdgeInsets.all(20),
```

```dart
// lib/screens/settings_screen.dart:161 — current
body: SingleChildScrollView(
  child: Material(
```

```dart
// lib/screens/debtor_list_screen.dart:307 — current
return ListView.builder(
  padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
```

```dart
// lib/screens/template_editor_screen.dart:66 — current
child: ListView(
  padding: const EdgeInsets.all(16),
```

```dart
// lib/onboardings/onboarding3_screen.dart:27 — current
return SingleChildScrollView(
  child: ConstrainedBox(
```

```dart
// lib/screens/message_templates_screen.dart:191 — current
: ListView(
    padding: const EdgeInsets.all(16),
```

```dart
// lib/screens/upgrade_screen.dart:148 — current
child: SingleChildScrollView(
  child: Column(
```

```dart
// lib/onboardings/onboarding4_screen.dart:29 — current
return SingleChildScrollView(
  child: ConstrainedBox(
```

```dart
// lib/auth/auth_screen.dart:91 — current
body: SafeArea(
  child: Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
```

None of these scrollables uses `MediaQuery.viewPaddingOf(context).bottom` or a shared dynamic bottom spacer. Keep the inner reminder-preview scrollable in `bulk_reminder_queue_screen.dart` and the non-scrollable `GridView.count` in onboarding out of scope; neither is a full-page scrollable.

## The fix

Add the article's `BottomPadding` helper and use `BottomPadding.of(context)` as the ending inset for each full-page scrollable. Its value must be the larger of the device's bottom view padding and a small minimum. Keep each page's existing horizontal and top padding. Where an existing bottom padding is larger than 16, pass that existing value as `minimum`.

```dart
// lib/core/widgets/bottom_padding.dart — target
import 'package:flutter/widgets.dart';

class BottomPadding extends StatelessWidget {
  const BottomPadding({super.key});

  static double of(
    BuildContext context, {
    double minimum = 16,
  }) {
    final double viewPadding = MediaQuery.viewPaddingOf(context).bottom;
    return viewPadding > minimum ? viewPadding : minimum;
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(height: of(context));
  }
}
```

For `ListView` and `SingleChildScrollView` instances with existing padding, replace only the bottom component with `BottomPadding.of(context, minimum: <existing bottom padding>)`. Use minimums 24 for the adjustment form and debtor details, 32 for add debtor and add purchase, 20 for backup, and 16 for the template editor and message templates. In the debtor list use `BottomPadding.of(context, minimum: 100)` to preserve the existing space for the floating action button. Add bottom-only padding using `EdgeInsets.only(bottom: BottomPadding.of(context))` to settings and the onboarding/upgrade scroll views that currently have no scroll-view padding.

Remove bottom insets from `SafeArea` around the adjustment form, debtor details, onboarding 3, onboarding 4, and auth scrollables. Keep top protection where the page has its own top controls: use `SafeArea(top: true, bottom: false)` for debtor details and both onboarding screens. The adjustment and auth pages have app bars, so remove their body `SafeArea`.

## Steps

1. Create `lib/core/widgets/bottom_padding.dart` with the exact helper above.
2. In `add_adjustable_screen.dart`, remove the body `SafeArea` and use `EdgeInsets.all(24).copyWith(bottom: BottomPadding.of(context, minimum: 24))` on the `ListView`.
3. In `debtor_details_screen.dart`, change the body wrapper to `SafeArea(top: true, bottom: false)` and change the `SingleChildScrollView` padding bottom from 24 to `BottomPadding.of(context, minimum: 24)`.
4. In `add_purchase_screen.dart` and `add_debtor.dart`, retain the current left/top/right padding and replace bottom 32 with `BottomPadding.of(context, minimum: 32)`.
5. In `backup_screen.dart`, replace `EdgeInsets.all(20)` with `EdgeInsets.all(20).copyWith(bottom: BottomPadding.of(context, minimum: 20))`.
6. In `settings_screen.dart`, add `padding: EdgeInsets.only(bottom: BottomPadding.of(context))` to the `SingleChildScrollView`.
7. In `debtor_list_screen.dart`, replace the `ListView.builder` bottom padding 100 with `BottomPadding.of(context, minimum: 100)`.
8. In `template_editor_screen.dart` and `message_templates_screen.dart`, keep 16px all-around padding and replace its bottom with `BottomPadding.of(context, minimum: 16)`.
9. In `onboarding3_screen.dart` and `onboarding4_screen.dart`, change the outer `SafeArea` to `SafeArea(top: true, bottom: false)` and give their `SingleChildScrollView` a bottom-only padding from `BottomPadding.of(context)`.
10. In `upgrade_screen.dart`, give its `SingleChildScrollView` a bottom-only padding from `BottomPadding.of(context)`, preserving the existing outer 16px padding.
11. In `auth_screen.dart`, remove the body `SafeArea` and replace `EdgeInsets.all(24)` with `EdgeInsets.all(24).copyWith(bottom: BottomPadding.of(context, minimum: 24))`.
12. Import `package:debtortrack/core/widgets/bottom_padding.dart` in each affected screen.

## Check it

Run `dart analyze` and verify the helper and all affected call sites:

```text
rg -n "BottomPadding" lib/core/widgets/bottom_padding.dart
rg -n "BottomPadding" lib/screens/add_adjustable_screen.dart
rg -n "BottomPadding" lib/screens/debtor_details_screen.dart
rg -n "BottomPadding" lib/screens/add_purchase_screen.dart
rg -n "BottomPadding" lib/screens/add_debtor.dart
rg -n "BottomPadding" lib/screens/backup_screen.dart
rg -n "BottomPadding" lib/screens/settings_screen.dart
rg -n "BottomPadding" lib/screens/debtor_list_screen.dart
rg -n "BottomPadding" lib/screens/template_editor_screen.dart
rg -n "BottomPadding" lib/screens/message_templates_screen.dart
rg -n "BottomPadding" lib/screens/upgrade_screen.dart
rg -n "BottomPadding" lib/onboardings/onboarding3_screen.dart
rg -n "BottomPadding" lib/onboardings/onboarding4_screen.dart
rg -n "BottomPadding" lib/auth/auth_screen.dart
```

## Don't touch

- The nested reminder-preview scroll view; it does not run to the screen bottom.
- The onboarding `GridView.count`; it is shrink-wrapped and has `NeverScrollableScrollPhysics`.
- Business logic, navigation, and the selected-debtor bottom action.
- No dependencies, refactors, or spacing changes beyond the bottom inset.

## STOP if

- Any quoted scrollable has moved or changed.
- A `SafeArea` change would expose a page's top controls under the status bar.
- A check fails twice.

## When you're done

The last row and form control on long pages will have device-aware breathing room instead of relying on a fixed bottom gap. Check the debtor list and the add-debtor form on a device with a gesture navigation bar.
