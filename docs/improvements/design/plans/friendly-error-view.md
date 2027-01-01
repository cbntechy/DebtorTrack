# Fix: A broken widget shows a friendly app-colored view

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/friendly-error-view
- **Needs new dependency**: none

## Why

The app does not set `ErrorWidget.builder`, so a widget build failure falls back to Flutter's default error display. A themed, user-friendly replacement avoids showing an empty grey area in release while retaining diagnostic detail in debug.

## Where

```dart
// lib/main.dart:39 — current
runApp(const MyApp());
```

There is no `ErrorWidget.builder` assignment in `lib/`.

## The fix

Create `FriendlyErrorView` in `lib/core/widgets/friendly_error_view.dart` and install it immediately before `runApp`:

```dart
ErrorWidget.builder = (details) => FriendlyErrorView(details: details);
runApp(const MyApp());
```

Implement the view with the exact behavior below:

- Constructor accepts required `FlutterErrorDetails details`.
- Release layout uses the active theme's `colorScheme.primaryContainer` background and `onPrimaryContainer` text. It shows “Something went wrong” and “Restarting the app should fix it.” It never displays exception text in release.
- Debug layout shows the same friendly header and also shows `details.exceptionAsString()` plus `details.stack` in 12px monospace text with 60% `onPrimaryContainer` opacity.
- A long press anywhere copies `${details.exceptionAsString()}\n\n${details.stack}` using `Clipboard.setData`; call `HapticFeedback.mediumImpact()` first. Briefly show a check in place of the warning icon for 2600ms, then restore the warning icon. Cancel the timer in `dispose`.
- Wrap the view in `Directionality(textDirection: TextDirection.ltr)`, transparent `Material`, and a `Semantics` label reading “Something went wrong. Restarting the app should fix it.” Exclude child semantics and use `GestureDetector(behavior: HitTestBehavior.opaque, onLongPress: _copy)`.
- Use `LayoutBuilder`. The full view is used only when both bounded dimensions meet `maxHeight >= 320` and `maxWidth >= 300`; otherwise render the compact icon view. Fill only bounded axes.
- The full view uses a `CustomScrollView` with `SliverFillRemaining(hasScrollBody: false)`, centered content, and padding of 32 plus the optional top/bottom `MediaQuery.maybePaddingOf(context)` values.
- The full badge is 104px, the compact badge 48px. Use `StarBorder(points: 12, innerRadiusRatio: 0.8, pointRounding: 0.7, valleyRounding: 0.3)`, theme primary/onPrimary colors, a warning icon `Icons.priority_high_rounded`, and a 200ms switch to `Icons.check_rounded` after copying. Full border radius is 0; compact radius is 28.
- In compact mode show the badge centered; in debug, include exception text in a 240px-wide, two-line, centered region.
- Adapt the widget to both bounded and unbounded constraints. Do not expose technical details in release.

## Steps

1. Create `lib/core/widgets/friendly_error_view.dart` and implement the component with every behavior, text, threshold, size, color source, and duration listed above.
2. Import `friendly_error_view.dart` in `main.dart`.
3. Assign `ErrorWidget.builder` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp(const MyApp())`.
4. Do not change `FlutterError.onError` or add a broad exception handler; this view handles build failures only.

## Check it

`dart analyze` exits clean.

```text
rg -n "ErrorWidget\\.builder" lib/main.dart
rg -n "class FriendlyErrorView|primaryContainer|Clipboard\\.setData|HapticFeedback\\.mediumImpact|2600|320|300" lib/core/widgets/friendly_error_view.dart
```

In debug, trigger a controlled widget build error and verify the friendly view includes diagnostic text and long-press copies it. In release mode, verify the same view has no exception or stack trace.

## Don't touch

- Normal app error states, service failures, or snackbar handling.
- Business logic, state management, or navigation.
- No dependencies.

## STOP if

- The error UI cannot safely build without a `Material`, `Directionality`, or `MediaQuery` ancestor.
- A check fails twice.

## When you're done

Widget build failures will show an app-colored explanation instead of the default blank release box, while debug builds retain a way to inspect the failure. Verify both debug and release behavior with a controlled failing widget.
