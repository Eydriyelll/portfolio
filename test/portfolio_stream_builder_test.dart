import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:adriel_portfolio/widgets/portfolio_stream_builder.dart';

void main() {
  testWidgets('Parent rebuild retains stream and still receives updates',
      (tester) async {
    var creations = 0;
    var subscriptions = 0;
    var cancellations = 0;
    final controller = StreamController<int>.broadcast(
      onListen: () {
        subscriptions++;
      },
      onCancel: () {
        cancellations++;
      },
    );
    Stream<int> factory() {
      creations++;
      return controller.stream;
    }

    Widget page(String label) => MaterialApp(
          home: PortfolioStreamBuilder<int>(
            streamFactory: factory,
            builder: (context, snapshot) =>
                Text('$label: ${snapshot.data ?? 0}'),
          ),
        );
    await tester.pumpWidget(page('first'));
    controller.add(7);
    await tester.pumpAndSettle();
    expect(find.text('first: 7'), findsOneWidget);
    await tester.pumpWidget(page('second'));
    await tester.pumpAndSettle();
    expect(find.text('second: 7'), findsOneWidget);
    expect(creations, 1);
    expect(subscriptions, 1);
    controller.add(8);
    await tester.pumpAndSettle();
    expect(find.text('second: 8'), findsOneWidget);
    expect(creations, 1);
    expect(subscriptions, 1);
    expect(cancellations, 0);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    expect(cancellations, 1);
    await controller.close();
  });
}
