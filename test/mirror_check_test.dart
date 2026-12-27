import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mirror_check/mirror_check.dart';

Future<void> _expectFailure(Future<void> check, String text) async {
  try {
    await check;
  } on TestFailure catch (failure) {
    expect(failure.message, contains(text));
    return;
  }
  fail('Expected the check to fail with: $text');
}

void main() {
  group('passes on correct layouts', () {
    final good = <String, Widget>{
      'row': const Row(children: [Icon(Icons.star), Text('Title')]),
      'directional padding': const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsetsDirectional.only(start: 24),
            child: Text('Indented'),
          ),
        ],
      ),
      'centred': const Center(child: Text('Middle')),
      'wrapping text': const SizedBox(
        width: 200,
        child: Text('a longer sentence that has to wrap over several lines'),
      ),
      'stretched text': const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Text('Start aligned', textAlign: TextAlign.start)],
      ),
      'list': ListView(
        children: const [
          ListTile(leading: Icon(Icons.person), title: Text('One')),
          ListTile(leading: Icon(Icons.person), title: Text('Two')),
        ],
      ),
      'buttons': Row(
        children: [
          TextButton(onPressed: () {}, child: const Text('OK')),
          IconButton(onPressed: () {}, icon: const Icon(Icons.close)),
        ],
      ),
      'directional arrow': const Row(children: [Icon(Icons.arrow_back)]),
    };

    for (final entry in good.entries) {
      testWidgets(entry.key, (tester) async {
        await expectMirrored(tester, entry.value);
      });
    }
  });

  group('fails on layouts that do not mirror', () {
    const bad = <String, Widget>{
      'left padding': Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(padding: EdgeInsets.only(left: 24), child: Text('Target')),
        ],
      ),
      'left alignment': Align(
        alignment: Alignment.centerLeft,
        child: Text('Target'),
      ),
      'positioned left': Stack(
        children: [Positioned(left: 10, top: 10, child: Text('Target'))],
      ),
      'left text align': Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [Text('Target', textAlign: TextAlign.left)],
      ),
      'forced direction': Row(
        textDirection: TextDirection.ltr,
        children: [Text('Target')],
      ),
    };

    for (final entry in bad.entries) {
      testWidgets(entry.key, (tester) async {
        await _expectFailure(
          expectMirrored(tester, entry.value),
          'Text "Target"',
        );
      });
    }
  });

  testWidgets('ignore skips an element and its children', (tester) async {
    const logo = Key('logo');
    await expectMirrored(
      tester,
      const Column(
        children: [
          Align(
            key: logo,
            alignment: Alignment.centerLeft,
            child: Text('Logo'),
          ),
          Text('Body'),
        ],
      ),
      ignore: [find.byKey(logo)],
    );
  });

  testWidgets('fails when there is nothing to check', (tester) async {
    await _expectFailure(
      expectMirrored(tester, const SizedBox()),
      'nothing to check',
    );
  });

  testWidgets('fails when the two layouts differ in content', (tester) async {
    await _expectFailure(
      expectMirrored(
        tester,
        Builder(
          builder: (context) =>
              Text(Directionality.of(context) == TextDirection.ltr ? 'a' : 'b'),
        ),
      ),
      'different elements',
    );
  });

  testWidgets('reports the error when the widget throws', (tester) async {
    await _expectFailure(
      expectMirrored(
        tester,
        Builder(builder: (context) => throw StateError('broken screen')),
      ),
      'broken screen',
    );
  });

  testWidgets('names the direction that overflows', (tester) async {
    await _expectFailure(
      expectMirrored(
        tester,
        Builder(
          builder: (context) => Row(
            children: [
              SizedBox(
                width: Directionality.of(context) == TextDirection.rtl
                    ? 900
                    : 10,
              ),
            ],
          ),
        ),
      ),
      'threw while rendering right-to-left',
    );
  });

  testWidgets('passes theme and localizations to the widget', (tester) async {
    const colour = Color(0xFF112233);
    final seen = <TextDirection>[];
    await expectMirrored(
      tester,
      Builder(
        builder: (context) {
          expect(Theme.of(context).primaryColor, colour);
          expect(Localizations.localeOf(context), const Locale('ar'));
          seen.add(Directionality.of(context));
          return const Text('Themed');
        },
      ),
      theme: ThemeData(primaryColor: colour),
      locale: const Locale('ar'),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
    expect(seen, containsAll(TextDirection.values));
  });
}
