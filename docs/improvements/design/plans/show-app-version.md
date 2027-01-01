# Fix: Settings shows the installed app and build version

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/show-app-version
- **Needs new dependency**: `package_info_plus` (explicitly approved for this plan; reads installed app metadata)

## Why

The settings screen displays the fixed text `DebtorTrack v1.0.8`, while the package declares version `2.0.0+20`. That stale label does not tell support or QA which version and build a user is actually running.

## Where

```dart
// lib/screens/settings_screen.dart:579 — current
Text(
  'DebtorTrack v1.0.8',
  style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 15),
  textAlign: TextAlign.center,
),
```

The package metadata is declared in `pubspec.yaml` as `version: 2.0.0+20`, and no runtime package-info read exists in the app.

## The fix

Replace the fixed label with a small `VersionIndicator` that reads `appName`, `version`, and `buildNumber` using `PackageInfo.fromPlatform()`. `shorebird` is not a dependency, so do not add a patch number. Keep the indicator muted, small, and at the bottom of Settings where the old version label appears.

```dart
class VersionIndicator extends StatefulWidget {
  const VersionIndicator({super.key});

  @override
  State<VersionIndicator> createState() => _VersionIndicatorState();
}

class _VersionIndicatorState extends State<VersionIndicator> {
  String? _label;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _label = '${info.appName} ${info.version} (${info.buildNumber})';
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_label == null) return const SizedBox.shrink();
    return Text(
      _label!,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: Colors.grey.shade500,
      ),
      textAlign: TextAlign.center,
    );
  }
}
```

## Steps

1. Add `package_info_plus` as a direct dependency with `flutter pub add package_info_plus`.
2. Create `lib/widgets/version_indicator.dart` with the exact widget above and import `package:package_info_plus/package_info_plus.dart`, `package:flutter/material.dart`, and `dart:ui show FontFeature`.
3. In `settings_screen.dart`, import `version_indicator.dart`.
4. Replace only the fixed version `Text` that displays `DebtorTrack v1.0.8` with `const VersionIndicator()`. Keep the “Made with calm for small businesses” text and its placement.
5. Do not add Shorebird code or change the `pubspec.yaml` version.

## Check it

Run `flutter pub get` after adding the dependency, then run `dart analyze`.

```text
rg -n "PackageInfo\\.fromPlatform|buildNumber|info\\.version" lib/widgets/version_indicator.dart
rg -n "VersionIndicator" lib/screens/settings_screen.dart
rg -n "package_info_plus" pubspec.yaml
```

Open Settings in a built app and verify the displayed version and build match the installed build metadata, e.g. `DebtorTrack 2.0.0 (20)`.

## Don't touch

- The package version or build number in `pubspec.yaml`.
- The existing support tagline or unrelated settings rows.
- Shorebird; it is not present in the project.
- Any dependency other than the explicitly approved `package_info_plus`.

## STOP if

- The package does not resolve against the project's Flutter/Dart SDK constraints.
- A check fails twice.

## When you're done

Settings will show the actual installed app version and build instead of a stale hard-coded label. Open the bottom of Settings to confirm it matches the build installed on the device.
