import 'dart:async';

import 'package:flutter/material.dart';
import 'package:sprit/popups/book/home_book_select.dart';
import 'package:sprit/popups/library/delete_phrase.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/screens/read/widgets/reading_filter_label.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/popups/library/edit_desc.dart';
import 'package:sprit/popups/read/close_confirm.dart';
import 'package:sprit/popups/read/end_time.dart';
import 'package:sprit/screens/home/widgets/home_actions.dart';
import 'package:sprit/screens/library/widgets/library_phrase_widget.dart';
import 'package:sprit/screens/login/login_screen.dart';
import 'package:sprit/screens/read/widgets/phrase_modal.dart';
import 'package:sprit/screens/read/widgets/reading_write_button.dart';
import 'package:sprit/screens/login/sign_up_screen.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:flutter_svg/svg.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/native_input.dart';
import 'package:sprit/widgets/ios/window_layout.dart';
import 'package:sprit/widgets/modal.dart';
import 'package:sprit/widgets/platform_sheet.dart';
import 'package:sprit/widgets/switch_button.dart';
import 'package:sprit/widgets/toggle_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final views = <int, Map>{};
  final updates = <int, List<Map>>{};

  int idFor(String kind) =>
      views.keys.singleWhere((id) => views[id]!['kind'] == kind);

  Future<void> emit(int id, String event, [Object? data]) async {
    await messenger.handlePlatformMessage(
      'sprit/controls/$id',
      const StandardMethodCodec().encodeMethodCall(MethodCall(event, data)),
      (_) {},
    );
  }

  setUp(() {
    views.clear();
    updates.clear();
    messenger.setMockMethodCallHandler(SystemChannels.platform_views,
        (call) async {
      if (call.method == 'create') {
        final args = call.arguments as Map;
        expect(args['viewType'], 'sprit/controls');
        final id = args['id'] as int;
        views[id] = const StandardMessageCodec().decodeMessage(
            ByteData.sublistView(args['params'] as Uint8List)) as Map;
        updates[id] = [];
        messenger.setMockMethodCallHandler(MethodChannel('sprit/controls/$id'),
            (method) async {
          if (method.method == 'update') {
            updates[id]!.add(method.arguments as Map);
          }
          return null;
        });
      } else if (call.method == 'dispose') {
        views.remove(call.arguments);
      }
      return null;
    });
  });

  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);

  testWidgets(
      'Home cards keep SPRIT typography, layout and actions without platform views',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(393, 852);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.runAsync(() async {
      final loader = FontLoader('IBMPlexSans')
        ..addFont(rootBundle.load('assets/fonts/IBMPlexSansKR-Regular.ttf'));
      await loader.load();
    });
    final taps = <String>[];
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: HomeActions(
          onAdd: () => taps.add('add'), onStart: () => taps.add('start')),
    )));
    await tester.pump();
    final title = tester.widget<Text>(find.text('기록 추가하기'));
    expect(title.style?.fontFamily, 'IBMPlexSans');
    expect(title.style?.fontWeight, FontWeight.w600);
    expect(title.style?.fontSize, 16);
    expect(tester.widget<Text>(find.textContaining('독서 타이머와')).style?.fontSize,
        10);
    expect(tester.getSize(find.byType(HomeActions)).width,
        closeTo(393 * 0.85, 0.01));
    expect(find.byType(UiKitView), findsNothing);
    for (final name in ['기록 추가하기', '독서 시작하기']) {
      await tester.tap(find.text(name));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
    }
    expect(taps, ['add', 'start']);
  }, variant: ios);

  testWidgets('Home wordmark keeps its size and child routes inset navigation',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: Column(children: [
      CustomAppBar(isHomeScreen: true),
      CustomAppBar(label: '독서 기록'),
    ]))));
    await tester.pump();
    expect(tester.getSize(find.byType(SvgPicture)), const Size(69, 18));
    final nav = tester.getRect(find.byType(UiKitView));
    expect(nav.left, 16);
    expect(nav.right, tester.getSize(find.byType(Scaffold)).width - 16);
    expect(views[idFor('navigation')]!['back'], true);
  }, variant: ios);

  testWidgets('Floating tabs leave the feed visible through the bottom inset',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      home: MediaQuery(
        data: const MediaQueryData(viewPadding: EdgeInsets.only(bottom: 34)),
        child: Stack(children: [
          const Positioned.fill(child: ColoredBox(color: Colors.amber)),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: NativeTabBar(index: 0, onTab: (_) {}, onRecord: () {}),
          ),
        ]),
      ),
    ));
    final tabs = find.byType(NativeTabBar);
    final frame = tester.getRect(tabs);
    expect(frame.bottom, tester.getRect(find.byType(MaterialApp)).bottom);
    expect(frame.height, NativeTabBar.height + 34);
    expect(find.descendant(of: tabs, matching: find.byType(DecoratedBox)),
        findsNothing);
    expect(find.descendant(of: tabs, matching: find.byType(ColoredBox)),
        findsNothing);
  }, variant: ios);

  testWidgets(
      'Center timer returns to the same tab without selecting a destination',
      (tester) async {
    final selections = <int>[];
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(MaterialApp(
      navigatorKey: navigator,
      routes: {'/timer': (_) => const Scaffold(body: Text('독서 설정'))},
      home: Scaffold(
        body: NativeTabBar(
          index: 3,
          onTab: selections.add,
          onRecord: () => navigator.currentState!.pushNamed('/timer'),
        ),
      ),
    ));
    await tester.pump();
    final id = idFor('tabs');
    expect(views[id]!['index'], 3);
    await emit(id, 'record');
    await tester.pumpAndSettle();
    expect(find.text('독서 설정'), findsOneWidget);
    navigator.currentState!.pop();
    await tester.pumpAndSettle();
    expect(idFor('tabs'), id);
    expect(selections, isEmpty);
    expect(tester.widget<NativeTabBar>(find.byType(NativeTabBar)).index, 3);
    await emit(id, 'tab', 2);
    expect(selections, [2]);
  }, variant: ios);

  testWidgets(
      'Sign up mounts UIKit fields, preserves secure entry and updates agreement in place',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignUpScreen()));
    await tester.pump();
    expect(views[idFor('navigation')]!['title'], '회원가입');
    final inputs = views.values.where((p) => p['kind'] == 'input');
    expect(inputs.length, 4);
    expect(inputs.map((p) => p['placeholderColor']),
        everyElement(ColorSet.textPlaceholder.toARGB32()));
    expect(inputs.map((p) => p['radius']), everyElement(12));
    expect(inputs.map((p) => p['canvas']),
        everyElement(ColorSet.surfaceCanvas.toARGB32()));
    expect(inputs.map((p) => p['border']),
        everyElement(ColorSet.borderSubtle.toARGB32()));
    expect(inputs.map((p) => p['focus']),
        everyElement(ColorSet.actionPrimary.toARGB32()));
    expect(inputs.where((p) => p['secure'] == true).length, 2);
    final agreement =
        views.keys.firstWhere((id) => views[id]!['checked'] == false);
    await emit(agreement, 'tap');
    await tester.pump();
    expect(updates[agreement]!.last['checked'], true);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets(
      'Controller and search callbacks receive Korean input without echoing edits',
      (tester) async {
    final controller = TextEditingController(text: '초안');
    addTearDown(controller.dispose);
    final edits = <String>[];
    String? query;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onChanged: edits.add,
      onSubmitted: (value) => query = value,
    ).platformInput())));
    await tester.pump();
    final id = idFor('input');
    final before = updates[id]!.length;
    expect(views[id]!['text'], '초안');
    expect(views[id]!['search'], isTrue);
    expect(views[id]!.containsKey('radius'), isFalse);
    await emit(id, 'change', '독서');
    await emit(id, 'submit', '독서');
    await tester.pump();
    expect(controller.text, '독서');
    expect(query, '독서');
    expect(edits, ['독서']);
    expect(updates[id]!.length, before);
    controller.clear();
    await tester.pump();
    expect(updates[id]!.last['text'], '');
  }, variant: ios);

  testWidgets(
      'Modal forwards button, switch, segment and typed menu events once',
      (tester) async {
    var taps = 0;
    var toggles = 0;
    var right = 0;
    int? minutes;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Modal(
                content: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomButton(onPressed: () => taps++, child: const Text('완료')),
        CustomSwitch(onToggle: () => toggles++, switchValue: false),
        CustomToggleButton(
          width: 250,
          height: 40,
          padding: 3,
          radius: 8,
          leftText: const Text('시간'),
          rightText: const Text('페이지'),
          onLeftTap: () {},
          onRightTap: () => right++,
        ),
        NativeMenu<int>(
          hint: '목표',
          items: const {10: '10분', 60: '1시간'},
          onChanged: (value) => minutes = value,
        ),
      ],
    )))));
    await tester.pump();
    final button = idFor('button');
    expect(views[button]!['radius'], 10);
    expect(views[button]!['color'], ColorSet.actionProminent.toARGB32());
    expect(views[button]!['fontSize'], 18);
    expect(views[button]!['bold'], isNull);
    expect(views[button]!['foregroundColor'], ColorSet.textOnFilled.toARGB32());
    expect(views[button]!['borderColor'], isNull);
    expect(views.values.any((v) => v['kind'] == 'surface'), false);
    await emit(button, 'tap');
    await emit(idFor('switch'), 'change', true);
    await emit(idFor('segments'), 'change', 1);
    await emit(idFor('menu'), 'change', 1);
    await tester.pump();
    expect([taps, toggles, right, minutes], [1, 1, 1, 60]);
    expect(updates[idFor('segments')]!.last['index'], 1);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    expect(views, isEmpty);
    await emit(button, 'tap');
    expect(taps, 1);
  }, variant: ios);

  testWidgets(
      'Date and time sheets leave cancellation unset and return the selected instant',
      (tester) async {
    final initial = DateTime(2026, 5, 15, 20, 10);
    final selected = initial.add(const Duration(minutes: 15));
    const channel = MethodChannel('sprit/picker');
    for (final time in [false, true]) {
      for (final confirmed in [false, true]) {
        messenger.setMockMethodCallHandler(channel, (call) async {
          expect(call.method, 'present');
          expect(call.arguments['initial'], initial.millisecondsSinceEpoch);
          expect(call.arguments['time'], time);
          return confirmed ? selected.millisecondsSinceEpoch : null;
        });
        expect(await showNativePicker(initial, time: time),
            confirmed ? selected : null);
      }
    }
    expect(views, isEmpty);
  }, variant: ios);

  testWidgets('Record is an independent action, not a fifth selectable tab',
      (tester) async {
    var index = 0;
    var records = 0;
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: StatefulBuilder(builder: (context, setState) {
        return MediaQuery(
          data: const MediaQueryData(viewPadding: EdgeInsets.only(bottom: 34)),
          child: NativeTabBar(
            index: index,
            onTab: (value) => setState(() => index = value),
            onRecord: () => records++,
          ),
        );
      }),
    )));
    await tester.pump();
    final id = idFor('tabs');
    expect(views.length, 1);
    expect(views[id]!['tint'], ColorSet.actionPrimary.toARGB32());
    expect(views[id]!['timerColor'], ColorSet.actionTimer.toARGB32());
    expect(views[id]!['timerIconColor'], ColorSet.textOnMint.toARGB32());
    expect(views[id]!['selectedColor'], ColorSet.textAction.toARGB32());
    expect(tester.widget<NativeControl>(find.byType(NativeControl)).captureDrag,
        isTrue);
    expect(tester.getSize(find.byType(UiKitView)).height,
        NativeTabBar.height + 34);
    await emit(id, 'tab', 3);
    await tester.pump();
    expect(updates[id]!.last['index'], 3);
    await emit(id, 'record');
    await emit(id, 'tab', 4);
    await tester.pump();
    expect(records, 1);
    expect(index, 3);
    expect(idFor('tabs'), id);
  }, variant: ios);

  NativeButton action(WidgetTester tester, String title) =>
      tester.widget<NativeButton>(
          find.byWidgetPredicate((w) => w is NativeButton && w.title == title));

  testWidgets('Book choices stay tinted and only a final confirmation deletes',
      (tester) async {
    var requests = 0;
    final result = Completer<bool>();
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: Builder(builder: (context) {
      return TextButton(
        onPressed: () => showModal(
            context,
            HomeBookSelect(
              bookTitle: '조국의 공부',
              bookUuid: 'book',
              onDelete: () async {
                requests++;
                if (requests == 1) return result.future;
                return true;
              },
            ),
            false),
        child: const Text('선택'),
      );
    }))));
    await tester.tap(find.text('선택'));
    await tester.pumpAndSettle();
    final remove = action(tester, '도서 삭제');
    final start = action(tester, '독서 시작');
    expect(remove.color, ColorSet.surfaceRemove);
    expect(remove.foregroundColor, ColorSet.textRemove);
    expect(start.color, ColorSet.surfaceChoice);
    expect(start.foregroundColor, ColorSet.textChoice);
    expect(start.fontSize, remove.fontSize);
    remove.onPressed();
    await tester.pumpAndSettle();
    expect(requests, 0);
    expect(action(tester, '취소').color, ColorSet.surfaceControl);
    expect(action(tester, '삭제').color, ColorSet.actionDestructive);
    action(tester, '취소').onPressed();
    await tester.pumpAndSettle();
    expect(requests, 0);
    action(tester, '도서 삭제').onPressed();
    await tester.pumpAndSettle();
    final confirm = action(tester, '삭제');
    confirm.onPressed();
    confirm.onPressed();
    await tester.pump();
    expect(requests, 1);
    result.complete(false);
    await tester.pumpAndSettle();
    expect(find.textContaining('다시 시도'), findsOneWidget);
    action(tester, '삭제').onPressed();
    await tester.pumpAndSettle();
    expect(requests, 2);
    expect(find.byType(HomeBookSelect), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('Increased contrast keeps tinted choices and strengthens labels',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: MediaQuery(
      data: const MediaQueryData(highContrast: true, size: Size(375, 667)),
      child: Scaffold(
          body: Modal(
              content: HomeBookSelect(
        bookTitle: '책',
        bookUuid: 'book',
        onDelete: () async => false,
      ))),
    )));
    await tester.pump();
    expect(action(tester, '도서 삭제').foregroundColor, ColorSet.actionDestructive);
    expect(action(tester, '독서 시작').foregroundColor, ColorSet.textAction);
    expect(action(tester, '도서 삭제').color, ColorSet.surfaceRemove);
    expect(action(tester, '독서 시작').color, ColorSet.surfaceChoice);
  }, variant: ios);

  testWidgets('Phrase removal reserves red for the final action',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Modal(
                content: DeletePhrase(
      bookTitle: '책',
      phraseUuid: 'phrase',
      callback: () {},
    )))));
    await tester.pump();
    expect(action(tester, '취소').color, ColorSet.surfaceControl);
    expect(action(tester, '문구 삭제').color, ColorSet.actionDestructive);
    expect(action(tester, '문구 삭제').foregroundColor, ColorSet.textOnFilled);
  }, variant: ios);

  testWidgets('Canceling the destructive confirmation keeps the timer route',
      (tester) async {
    var confirms = 0;
    var cancels = 0;
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: Builder(builder: (context) {
      return TextButton(
          onPressed: () => showModal(
              context,
              CloseConfirm(
                onLeftPressed: () {
                  cancels++;
                  Navigator.pop(context);
                },
                onRightPressed: () => confirms++,
              ),
              false),
          child: const Text('타이머'));
    }))));
    await tester.tap(find.text('타이머'));
    await tester.pumpAndSettle();
    expect(action(tester, '중지').color, ColorSet.actionDestructive);
    action(tester, '취소').onPressed();
    await tester.pumpAndSettle();
    expect(cancels, 1);
    expect(confirms, 0);
    expect(find.text('타이머'), findsOneWidget);
  }, variant: ios);

  testWidgets(
      'Compact phone keeps account and reading controls within the viewport',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    await tester.runAsync(() async {
      final loader = FontLoader('IBMPlexSans')
        ..addFont(rootBundle.load('assets/fonts/IBMPlexSansKR-Regular.ttf'));
      await loader.load();
    });
    for (final width in [320.0, 375.0, 430.0]) {
      tester.view.physicalSize = Size(width, 667);
      for (final screen in <Widget>[
        const LoginScreen(),
        const SignUpScreen(),
        const Scaffold(body: PhraseModal(bookUuid: 'test')),
        Scaffold(body: Modal(content: EditDesc(desc: '첫 문장', callback: () {}))),
      ]) {
        await tester.pumpWidget(MaterialApp(home: screen));
        await tester.pump();
        expect(tester.takeException(), isNull,
            reason: '${screen is Scaffold ? screen.body : screen} at $width');
        for (final view in find.byType(UiKitView).evaluate()) {
          final rect = tester.getRect(find.byWidget(view.widget));
          expect(rect.left, greaterThanOrEqualTo(-0.1));
          expect(rect.right, lessThanOrEqualTo(width + 0.1));
        }
      }
    }
  }, variant: ios);

  testWidgets(
      'Long phrases disable the reminder without replacing the native text editor',
      (tester) async {
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: PhraseModal(bookUuid: 'test'))));
    await tester.pump();
    final editor = idFor('input');
    expect(views[editor]!['radius'], 12);
    expect(views[editor]!['multiline'], isTrue);
    final reminder =
        views.keys.firstWhere((id) => views[id]!['label'] == '리마인드 알림 받기');
    await emit(editor, 'change', '가' * 101);
    await tester.pump();
    expect(updates[reminder]!.last['enabled'], isFalse);
    expect(updates[reminder]!.last['value'], isFalse);
    await emit(editor, 'change', '한글');
    await tester.pump();
    expect(updates[reminder]!.last['enabled'], isTrue);
    expect(idFor('input'), editor);
    expect(updates[editor], isEmpty);
  }, variant: ios);

  testWidgets(
      'Dialog corners follow the action inset at phone and tablet widths',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final width in [320.0, 393.0, 768.0]) {
      tester.view.physicalSize = Size(width, 700);
      await tester.pumpWidget(const MaterialApp(
          home: Scaffold(body: Modal(content: EndTime(time: 600)))));
      await tester.pump();
      final surface = find.byType(NativeSurface);
      final decoration = tester
          .widget<DecoratedBox>(find
              .descendant(of: surface, matching: find.byType(DecoratedBox))
              .first)
          .decoration as BoxDecoration;
      expect(decoration.borderRadius, BorderRadius.circular(22));
      final modal = tester.getRect(surface);
      final buttons = find.byType(NativeButton);
      final cancel = tester.getRect(buttons.first);
      final confirm = tester.getRect(buttons.last);
      expect(cancel.left - modal.left, closeTo(12, 0.01));
      expect(modal.right - confirm.right, closeTo(12, 0.01));
      expect(modal.bottom - confirm.bottom, closeTo(12, 0.01));
      expect(confirm.left - cancel.right, closeTo(10, 0.01));
      expect(cancel.width, closeTo(confirm.width, 0.01));
      expect(cancel.height, confirm.height);
      expect(tester.takeException(), isNull);
    }
  }, variant: ios);

  testWidgets(
      'Modal accent follows contrast changes without resetting the slider',
      (tester) async {
    Future<void> show(bool highContrast) async {
      await tester.pumpWidget(MaterialApp(
          home: MediaQuery(
        data: MediaQueryData(
            size: const Size(375, 667), highContrast: highContrast),
        child: const Scaffold(body: Modal(content: EndTime(time: 600))),
      )));
      await tester.pump();
    }

    await show(false);
    final slider = idFor('slider');
    final confirm =
        views.keys.singleWhere((id) => views[id]!['title'] == '독서 종료');
    final cancel = views.values.singleWhere((v) => v['title'] == '취소');
    expect(views[slider]!['tint'], ColorSet.actionProminent.toARGB32());
    expect(views[confirm]!['color'], views[slider]!['tint']);
    expect(views[confirm]!['fontSize'], 18);
    expect(views[confirm]!['radius'], 10);
    expect(cancel['color'], ColorSet.surfaceControl.toARGB32());
    await emit(slider, 'change', 0.5);
    await tester.pump();
    await show(true);
    expect(idFor('slider'), slider);
    expect(updates[slider]!.last['value'], 0.5);
    expect(updates[slider]!.last['tint'], ColorSet.actionFilled.toARGB32());
    expect(updates[confirm]!.last['color'], updates[slider]!.last['tint']);
    expect(updates[confirm]!.last['foregroundColor'],
        ColorSet.textOnFilled.toARGB32());
  }, variant: ios);

  testWidgets('Writing actions match icon and label with a 44 pt touch target',
      (tester) async {
    var taps = 0;
    for (final label in ['문구 남기기', '독후감 쓰기']) {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: Center(
                  child:
                      ReadingWriteButton(label: label, onTap: () => taps++)))));
      final style = tester.widget<Text>(find.text(label)).style!;
      final icon = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(style.color, ColorSet.textAction);
      expect(icon.colorFilter, ColorFilter.mode(style.color!, BlendMode.srcIn));
      final box = tester.getRect(find.byType(ReadingWriteButton));
      expect(box.height, 44);
      await tester.tapAt(box.topCenter + const Offset(0, 1));
      await tester.pump();
    }
    expect(taps, 2);
  }, variant: ios);

  testWidgets(
      'Writing sheet centers controls on Duo and keeps the editor on resize',
      (tester) async {
    late MockStreamHandlerEventSink window;
    messenger.setMockStreamHandler(const EventChannel('sprit/windowLayout'),
        MockStreamHandler.inline(onListen: (_, events) {
      window = events;
    }));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(466, 678);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
        builder: (_, child) => WindowObserver(child: child!),
        home: const Scaffold(body: Text('open'))));
    Future<void> resize(Size size,
        {double right = 0, double keyboard = 0, List<double>? fold}) async {
      tester.view.physicalSize = size;
      tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
      tester.view.padding = FakeViewPadding(right: right);
      tester.view.viewPadding = FakeViewPadding(right: right);
      window.success({
        'width': size.width,
        'height': size.height,
        'regular': size.shortestSide >= 669,
        'division': fold,
        if (right > 0)
          'bar': size.height < 500
              ? [608, 2, 44, 382]
              : [size.width - 72, 174, 48, 470],
      });
      await tester.pumpAndSettle();
    }

    await resize(const Size(466, 678), right: 84);
    showPlatformSheet(
        tester.element(find.text('open')), const PhraseModal(bookUuid: 'book'));
    await tester.pumpAndSettle();
    final editor = idFor('input');
    void check(double center, double width) {
      final surface = tester.getRect(find.byType(NativeSurface));
      expect(surface.center.dx, closeTo(center, .01));
      expect(surface.width, closeTo(width, .01));
      expect(
          tester.getCenter(find.text('문구 (스크랩) 작성')).dx, closeTo(center, .01));
      final fields = find.byType(NativeControl);
      expect(fields, findsNWidgets(4));
      for (final element in fields.evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rect.center.dx, closeTo(center, .01));
        expect(rect.width, closeTo(width * .8, .01));
      }
      expect(idFor('input'), editor);
      expect(tester.takeException(), isNull);
    }

    check(233, 466);
    await resize(const Size(466, 678), right: 84, keyboard: 290);
    check(233, 466);
    expect(tester.getTopLeft(find.byType(NativeSurface)).dy,
        greaterThanOrEqualTo(174));
    final next = find.byType(CustomButton);
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    expect(tester.getBottomRight(next).dy, lessThanOrEqualTo(678 - 290));
    await resize(const Size(678, 466), right: 84, keyboard: 220);
    check(339, 480);
    await tester.ensureVisible(next);
    await tester.pumpAndSettle();
    expect(tester.getBottomRight(next).dy, lessThanOrEqualTo(466 - 220));
    await resize(const Size(951, 669), right: 84);
    check(475.5, 540);
    await resize(const Size(951, 669), right: 84, fold: [455.5, 0, 40, 669]);
    check(227.75, 455.5);
    await resize(const Size(669, 951));
    check(334.5, 540);
    await resize(const Size(390, 844));
    check(195, 390);
  }, variant: ios);

  testWidgets('Writing sheet rounds only the top and shares its action tint',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Builder(
      builder: (context) => TextButton(
        onPressed: () =>
            showPlatformSheet(context, const PhraseModal(bookUuid: 'book')),
        child: const Text('open'),
      ),
    ))));
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    final surface = find.byType(NativeSurface);
    final decoration = tester
        .widget<DecoratedBox>(find
            .descendant(of: surface, matching: find.byType(DecoratedBox))
            .first)
        .decoration as BoxDecoration;
    expect(decoration.borderRadius,
        const BorderRadius.vertical(top: Radius.circular(22)));
    final button = views.values.singleWhere((v) => v['kind'] == 'button');
    expect(button['color'], ColorSet.actionProminent.toARGB32());
    expect(views[idFor('input')]!['tint'], button['color']);
    final switches = views.values.where((v) => v['kind'] == 'switch');
    expect(switches.map((v) => v['label']), ['문구 공유하기', '리마인드 알림 받기']);
    expect(switches.map((v) => v['detail']), [
      '공유한 문구는 프로필 페이지에 표시돼요',
      '100자 이내의 문구만 알림으로 받을 수 있어요',
    ]);
    for (final control in switches) {
      expect(control['tint'], button['color']);
    }
  }, variant: ios);

  testWidgets('Reading duration follows native slider updates in place',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: Modal(content: EndTime(time: 600)))));
    await tester.pump();
    final slider = idFor('slider');
    expect(views[slider]!['value'], 1.0);
    await emit(slider, 'change', 0.25);
    await tester.pump();
    expect(find.text('2분 30초'), findsOneWidget);
    expect(updates[slider]!.last['value'], 0.25);
    expect(idFor('slider'), slider);
  }, variant: ios);

  testWidgets('Phrase action menu identifies only deletion as destructive',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: LibraryPhraseWidget(
                phraseUuid: 'phrase',
                bookTitle: '책 제목',
                bookThumbnail: 'https://example.invalid/cover.png',
                phrase: '기록한 문구',
                page: 22,
                callback: () {}))));
    await tester.pump();
    final menu = views[idFor('menu')]!;
    expect(menu['items'], ['수정하기', '삭제하기']);
    expect(menu['destructive'], 1);
    expect(menu['symbol'], 'ellipsis');
  }, variant: ios);

  testWidgets('iOS button roles keep contrast and a 44 pt hit target',
      (tester) async {
    const roles = {
      ButtonRole.primary: (ColorSet.actionFilled, ColorSet.textOnFilled),
      ButtonRole.selection: (ColorSet.surfaceCard, ColorSet.textPrimary),
      ButtonRole.secondary: (ColorSet.surfaceControl, ColorSet.textBody),
      ButtonRole.destructive: (
        ColorSet.actionDestructive,
        ColorSet.textOnFilled
      ),
    };
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Column(children: [
      for (final role in roles.keys)
        CustomButton(
            role: role,
            width: 150,
            height: 40,
            onPressed: () {},
            child: Text(role.name)),
      NativeButton(symbol: 'xmark', width: 32, height: 32, onPressed: () {}),
      CustomButton(
          role: ButtonRole.provider,
          color: Colors.yellow,
          onPressed: () {},
          child: const Text('provider')),
      const ReadingFilterLabel(selected: true, title: '읽는 중'),
    ]))));
    await tester.pump();
    for (final entry in roles.entries) {
      final props =
          views.values.singleWhere((v) => v['title'] == entry.key.name);
      expect(props['color'], entry.value.$1.toARGB32());
      expect(props['foregroundColor'], entry.value.$2.toARGB32());
      expect(props['borderColor'], isNull);
    }
    expect(views.values.singleWhere((v) => v['title'] == 'provider')['color'],
        Colors.yellow.toARGB32());
    final targets = tester
        .renderObjectList<RenderBox>(find.byType(UiKitView))
        .map((box) => box.size);
    expect(targets.length, 6);
    expect(targets.every((size) => size.shortestSide >= 44), isTrue);
    expect(tester.getSize(find.byType(ReadingFilterLabel)).height, 44);
    expect(tester.widget<Text>(find.text('읽는 중')).style?.color,
        ColorSet.textAction);
    expect(TextStyles.homeButtonLabelStyle.color, ColorSet.textSecondary);
  }, variant: ios);

  testWidgets('Android retains the Flutter widgets', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignUpScreen()));
    await tester.pump();
    expect(find.byType(NativeControl), findsNothing);
    expect(find.byType(TextField), findsNWidgets(4));
    expect(find.byType(OutlinedButton), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(TextStyles.homeButtonLabelStyle.color, const Color(0xFF979797));
    final button = tester.widget<OutlinedButton>(find.byType(OutlinedButton));
    expect(button.style?.backgroundColor?.resolve({}), ColorSet.primary);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
