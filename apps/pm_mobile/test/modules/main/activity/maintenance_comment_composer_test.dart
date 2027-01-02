import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rentloop_manager/src/modules/main/activity/maintenance_detail_tabs.dart';
import 'package:rentloop_manager/src/repository/api_state.dart';
import 'package:rentloop_manager/src/repository/notifiers/activity/create_maintenance_comment_notifier.dart';
import 'package:rentloop_manager/src/repository/providers/activity/maintenance_detail_provider.dart';
import 'package:rentloop_manager/src/shared/widgets.dart';

class _FakeCreateComment extends CreateMaintenanceCommentNotifier {
  static final posted = <String>[];
  static bool succeed = true;

  @override
  Future<bool> submit({
    required String requestId,
    required String? propertyIdHint,
    required String content,
  }) async {
    posted.add(content);
    state = CreateMaintenanceCommentState(
      status: succeed ? ApiStatus.success : ApiStatus.failed,
      errorMessage: succeed ? null : 'Something happened. Try again.',
    );
    return succeed;
  }
}

Future<void> _pump(WidgetTester tester) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        maintenanceRequestCommentsProvider(
          'r1',
          'p1',
        ).overrideWith((ref) async => []),
        createMaintenanceCommentNotifierProvider.overrideWith(
          _FakeCreateComment.new,
        ),
      ],
      child: const MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: MaintenanceCommentsTab(
              requestId: 'r1',
              propertyIdHint: 'p1',
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
}

RLBtn _postButton(WidgetTester tester) =>
    tester.widget<RLBtn>(find.widgetWithText(RLBtn, 'Post'));

void main() {
  setUp(() {
    _FakeCreateComment.posted.clear();
    _FakeCreateComment.succeed = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('haptic_feedback'),
          (_) async => null,
        );
  });

  testWidgets('Post stays disabled until there is text', (tester) async {
    await _pump(tester);
    expect(_postButton(tester).onPressed, isNull);

    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(_postButton(tester).onPressed, isNull);
  });

  testWidgets('posting sends the trimmed comment and clears the box', (
    tester,
  ) async {
    await _pump(tester);

    await tester.enterText(find.byType(TextField), '  Plumber booked  ');
    await tester.pump();
    await tester.tap(find.text('Post'));
    await tester.pump();

    expect(_FakeCreateComment.posted, ['Plumber booked']);
    expect(find.text('Plumber booked'), findsNothing);
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a failed post keeps what was typed', (tester) async {
    _FakeCreateComment.succeed = false;
    await _pump(tester);

    await tester.enterText(find.byType(TextField), 'Plumber booked');
    await tester.pump();
    await tester.tap(find.text('Post'));
    await tester.pump();

    expect(find.text('Plumber booked'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
  });
}
