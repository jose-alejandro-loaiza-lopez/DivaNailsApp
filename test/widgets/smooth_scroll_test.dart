import 'package:diva_nails/widgets/smooth_scroll.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildList(ScrollController controller) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          height: 400,
          child: ListView.builder(
            controller: controller,
            itemCount: 100,
            itemBuilder: (context, index) =>
                SizedBox(height: 48, child: Text('Item $index')),
          ),
        ),
      ),
    );
  }

  Future<TestPointer> scrollBy(
    WidgetTester tester,
    TestPointer pointer,
    Offset delta,
  ) async {
    final center = tester.getCenter(find.byType(ListView));
    await tester.sendEventToBinding(pointer.hover(center));
    await tester.sendEventToBinding(pointer.scroll(delta));
    await tester.pump();
    return pointer;
  }

  testWidgets('mouse wheel scrolling animates towards the target offset', (
    tester,
  ) async {
    final controller = SmoothScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(buildList(controller));

    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await scrollBy(tester, pointer, const Offset(0, 200));
    expect(controller.offset, 0);

    await tester.pump(const Duration(milliseconds: 80));
    expect(controller.offset, greaterThan(0));
    expect(controller.offset, lessThan(200));

    await tester.pumpAndSettle();
    expect(controller.offset, moreOrLessEquals(200));
  });

  testWidgets('wheel deltas accumulate while the animation runs', (
    tester,
  ) async {
    final controller = SmoothScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(buildList(controller));

    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await scrollBy(tester, pointer, const Offset(0, 100));
    await tester.pump(const Duration(milliseconds: 30));
    await scrollBy(tester, pointer, const Offset(0, 100));

    await tester.pumpAndSettle();
    // The second delta continues from the pending target (200), not from the
    // partially animated pixel offset.
    expect(controller.offset, moreOrLessEquals(200));
  });

  testWidgets('wheel scrolling is clamped to the scroll extent', (
    tester,
  ) async {
    final controller = SmoothScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(buildList(controller));

    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    await scrollBy(tester, pointer, const Offset(0, 100000));
    await tester.pumpAndSettle();

    expect(controller.offset, controller.position.maxScrollExtent);
  });

  testWidgets('SmoothSingleChildScrollView animates its own wheel scrolling', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SmoothSingleChildScrollView(
            child: Column(
              children: [
                for (var index = 0; index < 100; index++)
                  SizedBox(height: 48, child: Text('Row $index')),
              ],
            ),
          ),
        ),
      ),
    );

    final position = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position;
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    final center = tester.getCenter(find.byType(SmoothSingleChildScrollView));
    await tester.sendEventToBinding(pointer.hover(center));
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 200)));
    await tester.pump();
    expect(position.pixels, 0);

    await tester.pump(const Duration(milliseconds: 80));
    expect(position.pixels, greaterThan(0));

    await tester.pumpAndSettle();
    expect(position.pixels, moreOrLessEquals(200));
  });
}
