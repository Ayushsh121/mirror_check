# mirror_check

A Flutter test helper that checks a layout mirrors between left-to-right and
right-to-left.

It renders your widget in both directions and fails if text, an icon, an image
or a button does not land in the mirrored position. This catches things such as
`EdgeInsets.only(left: ...)`, `Alignment.centerLeft`, `Positioned(left: ...)`
and `TextAlign.left`.

Status: early prototype, not published.

## Install

Not on pub.dev yet. Once the repository is on GitHub:

```yaml
dev_dependencies:
  mirror_check:
    git: https://github.com/Ayushsh121/mirror_check.git
```

## Use

```dart
testWidgets('checkout mirrors', (tester) async {
  await expectMirrored(tester, const CheckoutScreen());
});
```

Skip things that should not flip:

```dart
await expectMirrored(
  tester,
  const CheckoutScreen(),
  ignore: [find.byType(Logo)],
);
```

A full example is in `example/mirror_check_example_test.dart`.

## Limits

- Only what is on screen is checked, not content further down a scroll view.
- Invisible elements (zero opacity or hidden `Visibility`) are skipped.
- Whitespace at the ends of text is left out of its position.
- What is typed inside a `TextField` is not checked, only its labels, hints and
  icons.
- The widget is placed inside a plain `MaterialApp`. Custom themes,
  localizations and providers must be wrapped around it by you.
- Both passes use the same strings, so it does not test translations.
- It compares positions only. An arrow icon that should flip but does not is
  not reported.
- Custom painting (`CustomPaint`) is not checked.

## License

MIT. See [LICENSE](LICENSE).
