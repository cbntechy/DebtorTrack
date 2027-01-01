# Fix: Scrolling a form dismisses the keyboard

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/dismiss-keyboard-on-scroll
- **Needs new dependency**: none

## Why

The debtor, purchase, adjustment, and template forms contain fields inside vertical scrollables without drag-to-dismiss behavior. When users swipe to reach later controls, the keyboard stays open and covers the screen.

## Where

```dart
// lib/screens/add_debtor.dart:118 — current
body: SingleChildScrollView(
  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
```

```dart
// lib/screens/add_purchase_screen.dart:93 — current
body: SingleChildScrollView(
  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
```

```dart
// lib/screens/add_adjustable_screen.dart:153 — current
child: ListView(
  padding: const EdgeInsets.all(24),
```

```dart
// lib/screens/template_editor_screen.dart:66 — current
child: ListView(
  padding: const EdgeInsets.all(16),
```

The nested reminder-preview scroll view has no text field and is not included.

## The fix

Use `ScrollViewKeyboardDismissBehavior.onDrag` for each form scrollable. Both `ListView` and `SingleChildScrollView` support this property in the Flutter SDK used by this project. Keep each existing scrollable, its padding, and the complete form subtree unchanged.

```dart
SingleChildScrollView(
  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
  child: Form(
    // Keep the existing form and its child tree unchanged.
  ),
)
```

## Steps

1. Add `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag` to the `SingleChildScrollView` in `add_debtor.dart`.
2. Add the same property to the `SingleChildScrollView` in `add_purchase_screen.dart`.
3. Add the same property to the existing `ListView` in `add_adjustable_screen.dart`.
4. Add the same property to the existing `ListView` in `template_editor_screen.dart`.
5. Do not alter the scrollable types, form fields, validators, save handlers, padding, or child order.

## Check it

`dart analyze` exits clean.

```text
rg -n "keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag" lib/screens/add_debtor.dart
rg -n "keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag" lib/screens/add_purchase_screen.dart
rg -n "keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag" lib/screens/add_adjustable_screen.dart
rg -n "keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag" lib/screens/template_editor_screen.dart
```

On each form, focus an editable field, drag the form, and confirm the keyboard closes while the form remains scrollable.

## Don't touch

- Search results on the debtor list; the search field is outside its list scrollable.
- The bulk reminder message preview; it contains no input field.
- Business logic, state management, navigation, or field order.
- No dependencies.

## STOP if

- A check fails twice.

## When you're done

Dragging any of the four forms will dismiss the keyboard so lower fields and buttons are easier to reach. Verify by scrolling after typing in each form.
