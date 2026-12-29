import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:sprit/providers/selected_book.dart';
import 'package:sprit/screens/read/read_timer_screen.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/core/network/api_client.dart';
import 'package:sprit/core/reading_widgets.dart';
import 'package:sprit/popups/read/end_page.dart';
import 'package:sprit/popups/read/end_time.dart';
import 'package:sprit/providers/selected_record.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/read/widgets/book_report_modal.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/ios/window_layout.dart';
import 'package:sprit/widgets/platform_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const widgets = MethodChannel('sprit/reading-widgets');
  final widgetCalls = <MethodCall>[];
  const amplitude = MethodChannel('amplitude_flutter');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final requests = <RequestOptions>[];
  late SelectedRecordInfoState records;
  late Future<int> Function(RequestOptions) respond;

  setUp(() {
    dotenv.testLoad(
        fileInput:
            'DEBUG_BASE_URL=https://example.invalid\nAMPLITUDE_API_KEY=test');
    messenger.setMockMethodCallHandler(amplitude, (_) async => null);
    records = SelectedRecordInfoState();
    requests.clear();
    widgetCalls.clear();
    messenger.setMockMethodCallHandler(widgets, (call) async {
      widgetCalls.add(call);
      return null;
    });
    respond = (_) async => 200;
    ApiClient.instance.dio.interceptors
      ..clear()
      ..add(InterceptorsWrapper(onRequest: (options, handler) async {
        requests.add(options);
        final status = await respond(options);
        if (status >= 400) {
          handler.reject(DioException(
              requestOptions: options, type: DioExceptionType.connectionError));
          return;
        }
        handler.resolve(
            Response(requestOptions: options, statusCode: status, data: 11));
      }));
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(widgets, null);
    messenger.setMockMethodCallHandler(amplitude, null);
    ApiClient.instance.reset();
    records.dispose();
  });

  Future<void> open(WidgetTester tester, Widget dialog) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    records.updateSelectedRecord(RecordInfo(
      recordUuid: 'record',
      bookUuid: 'book',
      userUuid: 'reader',
      goalType: dialog is EndTime ? 'TIME' : 'PAGE',
      goalScale: 5,
      pageStart: 11,
      pageEnd: 0,
      totalTime: 0,
      start: 'start',
      goalAchieved: false,
      createdAt: 'start',
    ));
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: records),
          ChangeNotifierProvider(create: (_) => UserInfoState()),
        ],
        child: MaterialApp(
          routes: {
            RouteName.readComplete: (context) => Scaffold(
                body:
                    Text('done ${ModalRoute.of(context)!.settings.arguments}'))
          },
          home: Scaffold(
              body: Builder(
                  builder: (context) => TextButton(
                      onPressed: () {
                        if (dialog is BookReportModal) {
                          showPlatformSheet(context, dialog);
                        } else {
                          showModal(context, dialog, false);
                        }
                      },
                      child: const Text('open')))),
        )));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets(
      'Adjusted duration drives the goal, stored seconds and completion screen',
      (tester) async {
    await open(tester, const EndTime(time: 600));
    tester.widget<Slider>(find.byType(Slider)).onChanged!(0.25);
    await tester.pump();
    expect(find.text('2분 30초'), findsOneWidget);
    await tester.tap(find.text('독서 종료').last);
    await tester.pumpAndSettle();
    expect(
        requests.map((r) => r.path), ['/record/goal-achieved', '/record/stop']);
    expect(requests.first.queryParameters['goal_achieved'], false);
    expect(requests.last.queryParameters['total_time'], 150);
    expect(records.getSelectedRecordInfo.totalTime, 150);
    await tester.tap(find.text('건너뛰기'));
    await tester.pumpAndSettle();
    expect(find.text('done 150'), findsOneWidget);
  });

  testWidgets('A failed stop keeps the session and retry counts both end pages',
      (tester) async {
    respond = (request) async => request.path == '/record/stop' ? 503 : 200;
    await open(tester, const EndPage(time: 91));
    await tester.enterText(find.byType(TextField), '15');
    await tester.pump();
    await tester.tap(find.text('독서 종료').last);
    await tester.pumpAndSettle();
    expect(find.textContaining('저장하지 못했어요'), findsOneWidget);
    expect(records.getSelectedRecordInfo.totalTime, 0);
    expect(records.getSelectedRecordInfo.goalAchieved, false);
    respond = (_) async => 200;
    await tester.tap(find.text('독서 종료').last);
    await tester.pumpAndSettle();
    expect(find.text('done 5'), findsOneWidget);
    expect(records.getSelectedRecordInfo.pageEnd, 15);
    expect(records.getSelectedRecordInfo.goalAchieved, true);
  });

  testWidgets('Repeated taps send just one goal and stop request',
      (tester) async {
    final pending = Completer<int>();
    respond = (_) => pending.future;
    await open(tester, const EndTime(time: 300));
    await tester.tap(find.text('독서 종료').last);
    await tester.pump();
    await tester.tap(find.text('독서 종료').last, warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(requests, hasLength(1));
    pending.complete(200);
    await tester.pumpAndSettle();
    expect(requests, hasLength(2));
    expect(records.getSelectedRecordInfo.goalAchieved, true);
  });

  testWidgets(
      'Late last-page response after dismissal does not rebuild or pop the screen',
      (tester) async {
    final pending = Completer<int>();
    respond = (_) => pending.future;
    await open(tester, const EndPage(time: 91));
    expect(requests.single.path, '/record/last-page');
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    pending.complete(200);
    await tester.pumpAndSettle();
    expect(find.text('open'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'A failed report save returns to the editor with the draft intact',
      (tester) async {
    respond = (_) async => 503;
    await open(tester, const BookReportModal(bookUuid: 'book'));
    await tester.enterText(find.byType(TextField), '내 독후감');
    await tester.tap(find.text('저장하기'));
    await tester.pumpAndSettle();
    expect(requests.single.path, '/book-report');
    expect(find.text('내 독후감'), findsOneWidget);
    expect(find.text('독후감이 저장되었어요 👏'), findsNothing);
  });

  testWidgets('Only a successful stop dismisses the matching activity',
      (tester) async {
    const session = RecordInfo(
      recordUuid: 'session',
      bookUuid: 'book',
      userUuid: 'reader',
      goalType: 'TIME',
      goalScale: 10,
      pageStart: 0,
      pageEnd: 0,
      totalTime: 0,
      start: 'start',
      goalAchieved: false,
      createdAt: 'start',
    );
    respond = (request) async => request.path == '/record/stop' ? 500 : 200;
    final failed = expectLater(
        RecordService.finishReading(session, seconds: 600),
        throwsA(isA<Exception>()));
    await tester.pumpAndSettle();
    await failed;
    expect(widgetCalls, isEmpty);
    respond = (_) async => 200;
    final saved = RecordService.finishReading(session, seconds: 600);
    await tester.pumpAndSettle();
    await saved;
    expect(widgetCalls.single.method, 'end');
    expect(widgetCalls.single.arguments, {'id': 'session'});
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  const timerRecord = RecordInfo(
    recordUuid: 'record',
    bookUuid: 'book',
    userUuid: 'reader',
    goalType: 'TIME',
    goalScale: 10,
    pageStart: 0,
    pageEnd: 0,
    totalTime: 0,
    start: 'start',
    goalAchieved: false,
    createdAt: 'start',
  );

  testWidgets(
      'Duo keeps the timer and actions visible on both landscape rotations',
      (tester) async {
    messenger.setMockMethodCallHandler(
        SystemChannels.platform_views, (_) async => null);
    late MockStreamHandlerEventSink window;
    messenger.setMockStreamHandler(const EventChannel('sprit/windowLayout'),
        MockStreamHandler.inline(onListen: (_, events) {
      window = events;
    }));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(466, 678);
    addTearDown(tester.view.reset);
    records.updateSelectedRecord(timerRecord);
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: records),
          ChangeNotifierProvider(create: (_) => SelectedBookInfoState()),
          ChangeNotifierProvider(create: (_) => UserInfoState()),
        ],
        child: const MaterialApp(
            home: WindowObserver(
                child: WindowContent(
          child: ReadTimerScreen(initialElapsed: Duration(minutes: 3)),
        )))));
    final timer = tester.state(find.byType(ReadTimerScreen));
    for (final left in [false, true]) {
      tester.view.physicalSize = const Size(678, 466);
      final padding = FakeViewPadding(
          left: left ? 84 : 0, right: left ? 0 : 84, bottom: 34);
      tester.view.padding = tester.view.viewPadding = padding;
      await tester.pump();
      window.success({
        'width': 678,
        'height': 466,
        'bar': left ? [26, 82, 44, 350] : [608, 2, 44, 382]
      });
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(tester.state(find.byType(ReadTimerScreen)), same(timer));
      final clock = find.text(left ? '00:03:02' : '00:03:01');
      final phrase = find.text('문구 남기기');
      expect(tester.getCenter(clock).dx, lessThan(tester.getCenter(phrase).dx));
      for (final target in [
        clock,
        phrase,
        find.byType(CustomButton).first,
        find.byType(CustomButton).last
      ]) {
        final rect = tester.getRect(target);
        expect(rect.left, greaterThanOrEqualTo(padding.left));
        expect(rect.right, lessThanOrEqualTo(678 - padding.right));
        expect(rect.top, greaterThanOrEqualTo(kToolbarHeight));
        expect(rect.bottom, lessThanOrEqualTo(466 - padding.bottom));
      }
      expect(tester.takeException(), isNull);
    }
    expect(widgetCalls.where((c) => c.method == 'sync'), hasLength(1));
    await tester.pumpWidget(const SizedBox());
  }, variant: TargetPlatformVariant.only(TargetPlatform.iOS));

  testWidgets(
      'Resumed timers keep paused time fixed and new sessions start at zero',
      (tester) async {
    messenger.setMockMethodCallHandler(
        SystemChannels.platform_views, (_) async => null);
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    records.updateSelectedRecord(timerRecord);
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: records),
          ChangeNotifierProvider(create: (_) => SelectedBookInfoState()),
          ChangeNotifierProvider(create: (_) => UserInfoState()),
        ],
        child: MaterialApp(
            routes: {RouteName.readTimer: namedRoutes[RouteName.readTimer]!},
            home: const Scaffold())));
    final nav = tester.state<NavigatorState>(find.byType(Navigator));
    nav.pushNamed(RouteName.readTimer, arguments: const Duration(minutes: 3));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('00:03:00'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:03:02'), findsOneWidget);
    final pause = find
        .descendant(
            of: find.byType(ReadTimerScreen), matching: find.byType(InkWell))
        .first;
    await tester.tap(pause);
    await tester.pump();
    expect(find.textContaining('잠시 쉬는 중'), findsOneWidget);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 10));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('00:03:02'), findsOneWidget);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      expect(widgetCalls.map((call) => call.method), ['sync', 'sync']);
      expect(widgetCalls.first.arguments['minutes'], 10);
      expect(widgetCalls.first.arguments['elapsed'], 180);
      expect(widgetCalls.last.arguments['running'], isFalse);
      expect(widgetCalls.last.arguments['elapsed'], 182);
    } else {
      expect(widgetCalls, isEmpty);
    }
    nav.pop();
    await tester.pumpAndSettle();
    nav.pushNamed(RouteName.readTimer);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('00:00:00'), findsOneWidget);
    nav.pop();
    await tester.pumpAndSettle();
    const TimerCheckpoint paused =
        (elapsed: Duration(seconds: 522), paused: true);
    nav.pushNamed(RouteName.readTimer, arguments: paused);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('00:08:42'), findsOneWidget);
    await tester.tap(pause);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('00:08:43'), findsOneWidget);
    if (defaultTargetPlatform == TargetPlatform.iOS) {
      expect(widgetCalls.last.arguments['running'], isTrue);
      expect(widgetCalls.last.arguments['elapsed'], 522);
    }
    await tester.pumpWidget(const SizedBox());
  },
      variant: TargetPlatformVariant(
          <TargetPlatform>{TargetPlatform.android, TargetPlatform.iOS}));

  testWidgets('Retrying the optional last page does not stop the session again',
      (tester) async {
    await open(tester, const EndTime(time: 320));
    await tester.tap(find.text('독서 종료').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '21');
    respond = (_) async => 503;
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(find.textContaining('페이지를 저장하지 못했어요'), findsOneWidget);
    expect(records.getSelectedRecordInfo.pageEnd, 0);
    respond = (_) async => 200;
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    expect(requests.map((r) => r.path), [
      '/record/goal-achieved',
      '/record/stop',
      '/record/page-end',
      '/record/page-end'
    ]);
    expect(records.getSelectedRecordInfo.pageEnd, 21);
    expect(find.text('done 320'), findsOneWidget);
  });
}
