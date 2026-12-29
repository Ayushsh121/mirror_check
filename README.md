# mirror_check

A Flutter test helper that checks a layout mirrors between left-to-right and
right-to-left.

It renders your widget in both directions and fails if text, an icon, an image
or a button does not land in the mirrored position. This catches things such as
`EdgeInsets.only(left: ...)`, `Alignment.centerLeft`, `Positioned(left: ...)`
and `TextAlign.left`.

Status: early prototype.

## Install

Requires Flutter 3.27 or newer.

```bash
flutter pub add --dev mirror_check
```

## Use

```dart
testWidgets('checkout mirrors', (tester) async {
  await expectMirrored(tester, const CheckoutScreen());
});
```

Give a screen the theme and translations it needs:

```dart
await expectMirrored(
  tester,
  const CheckoutScreen(),
  theme: appTheme,
  locale: const Locale('en'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
);
```

Skip things that should not flip:

```dart
await expectMirrored(
  tester,
  const CheckoutScreen(),
  ignore: [find.byType(Logo)],
);
```

A full example is in [example/mirror_check_example.dart](example/mirror_check_example.dart). Run it with `flutter test example/mirror_check_example.dart`.

## Limits

- Only what is on screen is checked, not content further down a scroll view.
- Invisible elements (zero opacity or hidden `Visibility`) are skipped.
- Whitespace at the ends of text is left out of its position.
- What is typed inside a `TextField` is not checked, only its labels, hints and
  icons.
- Providers and routers must be wrapped around the widget by you.
- Both passes use the same strings, so it does not test translations.
- It compares positions only. An arrow icon that should flip but does not is
  not reported.
- Custom painting (`CustomPaint`) is not checked.

## License

MIT. See [LICENSE](LICENSE).
