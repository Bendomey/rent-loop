import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentloop_manager/src/shared/widgets.dart';

Future<void> _pump(WidgetTester tester, Widget avatar) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: Center(child: avatar)),
  ),
);

void main() {
  testWidgets('shows the photo when there is one', (tester) async {
    await _pump(
      tester,
      const RLAvatar('Ama Mensah', photoUrl: 'https://cdn.example.com/a.jpg'),
    );

    final image = tester.widget<Image>(find.byType(Image));
    expect((image.image as NetworkImage).url, 'https://cdn.example.com/a.jpg');
  });

  testWidgets('shows initials without a photo', (tester) async {
    await _pump(tester, const RLAvatar('Ama Mensah', photoUrl: ''));

    expect(find.byType(Image), findsNothing);
    expect(find.text('AM'), findsOneWidget);
  });
}
