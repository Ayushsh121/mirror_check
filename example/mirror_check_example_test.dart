import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mirror_check/mirror_check.dart';

class OrderScreen extends StatelessWidget {
  const OrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Your order')),
      body: const Column(
        children: [
          ListTile(
            leading: Icon(Icons.shopping_bag),
            title: Text('Coffee beans'),
            trailing: Text('2'),
          ),
          Padding(
            padding: EdgeInsetsDirectional.only(start: 16),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text('Delivery tomorrow'),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        child: const Icon(Icons.add),
      ),
    );
  }
}

void main() {
  testWidgets('order screen mirrors', (tester) async {
    await expectMirrored(tester, const OrderScreen());
  });
}
