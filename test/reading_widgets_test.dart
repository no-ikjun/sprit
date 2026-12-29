import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprit/core/reading_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  const channel = MethodChannel('sprit/reading-widgets');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      if (call.method == 'restore') return {'elapsed': 522, 'paused': true};
      return null;
    });
  });
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
  });

  testWidgets('Weekly totals use local Sunday dates across a year boundary',
      (tester) async {
    ReadingWidgets.account('a');
    await ReadingWidgets.refresh((weekday) async {
      expect(weekday, DateTime.friday);
      return [60, 0, 0, 20, 1800, 12, 90];
    }, date: DateTime(2027, 1, 1));
    expect(calls.last.method, 'summary');
    expect(calls.last.arguments, {
      'days': {
        '2026-12-27': 60,
        '2026-12-28': 0,
        '2026-12-29': 0,
        '2026-12-30': 20,
        '2026-12-31': 1800,
        '2027-01-01': 12,
      }
    });
    await ReadingWidgets.refresh((_) async => [18], date: DateTime(2027, 1, 3));
    expect(calls.last.arguments, {
      'days': {'2027-01-03': 18}
    });
    ReadingWidgets.account(null);
  }, variant: ios);

  testWidgets('Failed or stale weekly loads never replace the saved snapshot',
      (tester) async {
    ReadingWidgets.account('b');
    final slow = Completer<List<int>>();
    final pending = ReadingWidgets.refresh((_) => slow.future);
    await ReadingWidgets.refresh((_) async => throw Exception('offline'));
    await ReadingWidgets.refresh((_) async => []);
    ReadingWidgets.account(null);
    slow.complete(List.filled(7, 900));
    await pending;
    expect(calls.map((c) => c.method), ['account', 'account']);
    expect(calls.last.arguments, isEmpty);
  }, variant: ios);

  testWidgets('Paused timer recovers seconds and sends only the page goal',
      (tester) async {
    final snapshot = await ReadingWidgets.restore('session');
    expect(snapshot, (elapsed: const Duration(seconds: 522), paused: true));
    ReadingWidgets.sync(
        id: 'session',
        title: '모순',
        elapsed: 522,
        running: false,
        timed: false,
        goal: 20,
        firstPage: 11);
    expect(calls.last.arguments, {
      'id': 'session',
      'title': '모순',
      'elapsed': 522,
      'running': false,
      'pages': 20,
      'firstPage': 11
    });
    ReadingWidgets.end('session');
    expect(calls.last.method, 'end');
    expect(calls.last.arguments, {'id': 'session'});
  }, variant: ios);

  testWidgets('Denied activity requests do not fail the reading flow',
      (tester) async {
    messenger.setMockMethodCallHandler(
        channel, (_) async => throw PlatformException(code: 'denied'));
    ReadingWidgets.sync(
        id: 'a',
        title: '모순',
        elapsed: 4,
        running: true,
        timed: true,
        goal: 30,
        firstPage: 0);
    expect(await ReadingWidgets.restore('a'), isNull);
    await tester.pump();
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('Android sends no widget messages or extra network requests',
      (tester) async {
    ReadingWidgets.account('reader');
    ReadingWidgets.sync(
        id: 'b',
        title: 'book',
        elapsed: 1,
        running: true,
        timed: true,
        goal: 30,
        firstPage: 0);
    await ReadingWidgets.refresh((_) async => fail('Unexpected request'));
    ReadingWidgets.end();
    expect(calls, isEmpty);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
