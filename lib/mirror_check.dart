/// Checks that a widget's layout mirrors between left-to-right and
/// right-to-left.
library;

// Kept so apps that still use Flutter's own material library can pass their
// ThemeData. package:material_ui has separate types.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Renders [widget] left-to-right and then right-to-left, and fails if any
/// text, icon, image or button does not land in the mirrored position.
///
/// The same strings are used in both passes, so only the direction changes.
/// Anything matched by [ignore], and everything inside it, is skipped.
/// Set [settle] to false for screens with endless animations.
///
/// Pass [theme], [locale], [localizationsDelegates] and [supportedLocales] if
/// the widget needs them. [locale] does not decide the direction: both
/// directions are always tried.
///
/// If the widget throws while being built or laid out, the check fails with
/// that error.
///
/// Only what is on screen is checked.
Future<void> expectMirrored(
  WidgetTester tester,
  Widget widget, {
  List<Finder> ignore = const [],
  double tolerance = 1.0,
  bool settle = true,
  ThemeData? theme,
  Locale? locale,
  Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates,
  List<Locale>? supportedLocales,
}) async {
  Widget app(TextDirection direction) => MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: theme,
        locale: locale,
        localizationsDelegates: localizationsDelegates,
        supportedLocales:
            supportedLocales ?? [locale ?? const Locale('en', 'US')],
        // Inside the app, so that localizations cannot override the direction.
        builder: (context, child) =>
            Directionality(textDirection: direction, child: child!),
        home: Material(child: widget),
      );
  final ltr = await _layout(tester, app, TextDirection.ltr, ignore, settle);
  final rtl = await _layout(tester, app, TextDirection.rtl, ignore, settle);
  final screenWidth =
      tester.view.physicalSize.width / tester.view.devicePixelRatio;

  if (ltr.isEmpty) {
    fail('expectMirrored found nothing to check.');
  }

  final ltrNames = ltr.map((item) => item.name).toList();
  final rtlNames = rtl.map((item) => item.name).toList();
  if (ltrNames.join('\n') != rtlNames.join('\n')) {
    fail(
      'expectMirrored could not compare the two layouts, because they contain '
      'different elements.\n'
      'Left-to-right: ${ltrNames.join(', ')}\n'
      'Right-to-left: ${rtlNames.join(', ')}',
    );
  }

  final problems = <String>[];
  for (var i = 0; i < ltr.length; i++) {
    final before = ltr[i].rect;
    final after = rtl[i].rect;
    final expectedLeft = screenWidth - before.right;
    final expectedRight = screenWidth - before.left;
    if ((after.left - expectedLeft).abs() > tolerance ||
        (after.right - expectedRight).abs() > tolerance ||
        (after.top - before.top).abs() > tolerance ||
        (after.bottom - before.bottom).abs() > tolerance) {
      problems.add(
        '${ltr[i].name}\n'
        '    left-to-right:          ${_describe(before)}\n'
        '    expected right-to-left: ${_describe(Rect.fromLTRB(expectedLeft, before.top, expectedRight, before.bottom))}\n'
        '    actual right-to-left:   ${_describe(after)}',
      );
    }
  }

  if (problems.isNotEmpty) {
    fail(
      '${problems.length} of ${ltr.length} elements did not mirror:\n'
      '${problems.join('\n')}',
    );
  }
}

Future<List<_Item>> _layout(
  WidgetTester tester,
  Widget Function(TextDirection) app,
  TextDirection direction,
  List<Finder> ignore,
  bool settle,
) async {
  // Drop the previous tree so no state carries over between passes.
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pumpWidget(app(direction));
  _failIfThrown(tester, direction);
  if (settle) {
    await tester.pumpAndSettle();
    _failIfThrown(tester, direction);
  }

  final ignored = <Element>{};
  void skip(Element element) {
    ignored.add(element);
    element.visitChildren(skip);
  }

  for (final finder in ignore) {
    finder.evaluate().forEach(skip);
  }

  final items = <_Item>[];
  final elements = find.byElementPredicate(_isChecked).evaluate();
  for (final element in elements) {
    if (ignored.contains(element) || _isInvisible(element)) continue;
    final renderObject = element.renderObject;
    if (renderObject is! RenderBox || !renderObject.hasSize) continue;
    final rect = _bounds(renderObject);
    if (rect == null || rect.isEmpty) continue;
    items.add(_Item(_name(element.widget), rect));
  }
  return items;
}

void _failIfThrown(WidgetTester tester, TextDirection direction) {
  final Object? error = tester.takeException();
  if (error != null) {
    final way =
        direction == TextDirection.ltr ? 'left-to-right' : 'right-to-left';
    fail('The widget threw while rendering $way:\n$error');
  }
}

bool _isChecked(Element element) {
  final widget = element.widget;
  if (widget is Icon ||
      widget is Image ||
      widget is ButtonStyleButton ||
      widget is IconButton) {
    return true;
  }
  // Icons draw themselves with RichText, which would count them twice.
  return widget is RichText &&
      element.findAncestorWidgetOfExactType<Icon>() == null;
}

/// Whether [element] is laid out but cannot be seen.
bool _isInvisible(Element element) {
  var invisible = false;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    invisible = (widget is Opacity && widget.opacity == 0) ||
        (widget is AnimatedOpacity && widget.opacity == 0) ||
        (widget is FadeTransition && widget.opacity.value == 0) ||
        (widget is Visibility && !widget.visible);
    return !invisible;
  });
  return invisible;
}

/// The area of [box] on screen. For text this is the area covered by the
/// glyphs, so that text pinned to one side of a wide box is still caught.
Rect? _bounds(RenderBox box) {
  var local = Offset.zero & box.size;
  // Cut-off text fills its box, and the ellipsis is not part of the string,
  // so measuring only the words would leave it out.
  if (box is RenderParagraph && !box.didExceedMaxLines) {
    // Leave out whitespace: a space at the end of a line hangs off one side,
    // which would make correct text look misplaced.
    final words = RegExp(r'\S+').allMatches(box.text.toPlainText());
    final glyphs = [
      for (final word in words)
        ...box.getBoxesForSelection(
          TextSelection(baseOffset: word.start, extentOffset: word.end),
        ),
    ];
    if (glyphs.isEmpty) return null;
    local = glyphs
        .map((glyph) => glyph.toRect())
        .reduce((a, b) => a.expandToInclude(b));
  }
  return Rect.fromPoints(
    box.localToGlobal(local.topLeft),
    box.localToGlobal(local.bottomRight),
  );
}

String _name(Widget widget) {
  if (widget is RichText) return 'Text "${widget.text.toPlainText()}"';
  if (widget is Icon) {
    return 'Icon U+${widget.icon?.codePoint.toRadixString(16)}';
  }
  return '${widget.runtimeType}';
}

String _describe(Rect rect) =>
    'x ${rect.left.toStringAsFixed(1)} to ${rect.right.toStringAsFixed(1)}, '
    'y ${rect.top.toStringAsFixed(1)} to ${rect.bottom.toStringAsFixed(1)}';

class _Item {
  const _Item(this.name, this.rect);

  final String name;
  final Rect rect;
}
