import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mirror_check/mirror_check.dart';

// A 1x1 PNG.
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

/// Correctly built screens: none of these should fail.
final _screens = <String, Widget>{
  'sized image': Row(children: [Image.memory(_png, width: 40, height: 40)]),
  'unsized image': Row(children: [Image.memory(_png), const Text('After')]),
  'horizontal list': SizedBox(
    height: 60,
    child: ListView.builder(
      scrollDirection: Axis.horizontal,
      itemCount: 30,
      itemBuilder: (_, i) => SizedBox(width: 130, child: Text('Item $i')),
    ),
  ),
  'long vertical list': ListView.builder(
    itemCount: 100,
    itemBuilder: (_, i) => ListTile(title: Text('Row $i')),
  ),
  'grid': GridView.count(
    crossAxisCount: 3,
    children: [for (var i = 0; i < 9; i++) Card(child: Text('Cell $i'))],
  ),
  'page view': PageView(children: const [Text('First'), Text('Second')]),
  'tabs': const DefaultTabController(
    length: 3,
    child: Column(
      children: [
        TabBar(
          tabs: [
            Tab(text: 'One'),
            Tab(text: 'Two'),
            Tab(text: 'Three'),
          ],
        ),
        Expanded(
          child: TabBarView(children: [Text('A'), Text('B'), Text('C')]),
        ),
      ],
    ),
  ),
  'bottom navigation': Scaffold(
    bottomNavigationBar: BottomNavigationBar(
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Me'),
      ],
    ),
  ),
  'navigation bar': Scaffold(
    bottomNavigationBar: NavigationBar(
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home), label: 'Home'),
        NavigationDestination(icon: Icon(Icons.person), label: 'Me'),
      ],
    ),
  ),
  'form': Column(
    children: [
      const TextField(
        decoration: InputDecoration(
          labelText: 'Name',
          hintText: 'Your name',
          prefixIcon: Icon(Icons.person),
          suffixText: 'QAR',
        ),
      ),
      CheckboxListTile(
        value: true,
        onChanged: (_) {},
        title: const Text('Agree'),
      ),
      SwitchListTile(
        value: false,
        onChanged: (_) {},
        title: const Text('Notify'),
      ),
      Slider(value: 0.3, onChanged: (_) {}),
      FilledButton.icon(
        onPressed: () {},
        icon: const Icon(Icons.send),
        label: const Text('Send'),
      ),
    ],
  ),
  'chips': const Wrap(
    spacing: 8,
    children: [
      Chip(label: Text('Alpha')),
      Chip(avatar: Icon(Icons.star), label: Text('Beta')),
      Chip(label: Text('Gamma')),
    ],
  ),
  'mixed text': const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Total: 25.00 QAR.'),
      Text('(Call +974 5555 1234!)'),
      Text('مرحبا Ayush, order #42'),
      Text(
        'A very long sentence that keeps going and going until it must be cut',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      Text.rich(
        TextSpan(
          text: 'By continuing you accept the ',
          children: [TextSpan(text: 'terms of use and privacy policy.')],
        ),
      ),
      Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Rated '),
            WidgetSpan(child: Icon(Icons.star)),
          ],
        ),
      ),
      Text('  padded with spaces   '),
    ],
  ),
  'justified and centred text': const Column(
    children: [
      Text(
        'words that wrap across several lines of justified text in a column',
        textAlign: TextAlign.justify,
      ),
      Text(
        'words that wrap across several lines of centred text in a column here',
        textAlign: TextAlign.center,
      ),
    ],
  ),
  'hidden content': const Column(
    children: [
      Opacity(
        opacity: 0,
        child: Align(alignment: Alignment.centerLeft, child: Text('Ghost')),
      ),
      Visibility(
        visible: false,
        maintainSize: true,
        maintainAnimation: true,
        maintainState: true,
        child: Align(alignment: Alignment.centerLeft, child: Text('Hidden')),
      ),
      Offstage(child: Text('Off')),
      Text('Shown'),
    ],
  ),
  'cut-off text': const SizedBox(
    width: 120,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Inverter installation',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        Text(
          'JOB-1006 and a long customer name that runs on and on',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  ),
  'spinner': const Row(
    children: [CircularProgressIndicator(), Text('Loading')],
  ),
};

/// Screens with a real mirroring mistake: all of these should fail.
final _mistakes = <String, Widget>{
  'image pinned left': Align(
    alignment: Alignment.centerLeft,
    child: Image.memory(_png, width: 40, height: 40),
  ),
  'one-sided list padding': ListView(
    padding: const EdgeInsets.only(left: 30),
    children: const [Text('Row')],
  ),
  'left margin in a row': Row(
    children: [
      const Icon(Icons.star),
      Container(margin: const EdgeInsets.only(left: 8), child: const Text('x')),
    ],
  ),
  'wrapped text pinned left': const Text(
    'a longer sentence that keeps going until it wraps onto another line here '
    'and then stops',
    textAlign: TextAlign.left,
  ),
  'positioned badge': const Stack(
    children: [
      SizedBox(width: 100, height: 100),
      Positioned(right: 0, child: Icon(Icons.circle)),
    ],
  ),
};

void main() {
  for (final entry in _screens.entries) {
    testWidgets('passes: ${entry.key}', (tester) async {
      await expectMirrored(tester, entry.value, settle: entry.key != 'spinner');
    });
  }

  for (final entry in _mistakes.entries) {
    testWidgets('catches: ${entry.key}', (tester) async {
      try {
        await expectMirrored(tester, entry.value);
      } on TestFailure {
        return;
      }
      fail('Mistake was not reported.');
    });
  }
}
