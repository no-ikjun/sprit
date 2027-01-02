import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart' show CupertinoButton;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sprit/providers/library_book_state.dart';
import 'package:sprit/providers/library_section_order.dart';
import 'package:sprit/screens/library/ordered_component/my_book_info.dart';
import 'package:sprit/widgets/ios/library_sheet.dart';
import 'package:sprit/apis/services/book_search.dart';
import 'package:sprit/apis/services/book.dart' show BookInfo;
import 'package:sprit/screens/read/widgets/selected_book_by_info.dart';
import 'package:sprit/screens/social/widgets/article_likes.dart';
import 'package:sprit/screens/library/report_list_screen.dart';
import 'package:sprit/screens/library/ordered_component/book_report.dart';
import 'package:sprit/apis/services/quest.dart';
import 'package:sprit/screens/quest/quest_availability.dart';
import 'package:sprit/screens/quest/widgets/active_quest.dart';
import 'package:sprit/providers/fcm_token.dart';
import 'package:sprit/screens/notification/time_setting_screen.dart';
import 'package:sprit/screens/read/widgets/reading_action_bar.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/core/network/api_client.dart';
import 'package:sprit/core/routing/app_router.dart';
import 'package:sprit/core/routing/page_transitions.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/providers/new_notice.dart';
import 'package:sprit/widgets/modal.dart';
import 'package:sprit/widgets/nav_drawer.dart';
import 'package:sprit/providers/analytics_index.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/screens/analytics/analytics_screen.dart';
import 'package:sprit/screens/search/widgets/search_result.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/book_thumbnail.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/settings_group.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/widgets/star_row.dart';
import 'package:sprit/widgets/tab_scroll_layout.dart';

import 'package:sprit/widgets/ios/window_layout.dart';
import 'package:sprit/screens/main_screen.dart';
import 'package:sprit/screens/home/home_screen.dart';
import 'package:sprit/screens/home/widgets/home_actions.dart';
import 'package:sprit/providers/navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final ios = TargetPlatformVariant.only(TargetPlatform.iOS);
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final replies = <String, Object>{};

  setUp(() {
    dotenv.testLoad(
        fileInput:
            'DEBUG_BASE_URL=https://example.invalid\nAMPLITUDE_API_KEY=test');
    replies.addAll({
      '/profile': {
        'user_uuid': 'id',
        'nickname': 'Reader',
        'description': '',
        'image': '',
        'recommend_list': []
      },
      '/article/user': [],
      '/follow/count': [1, 2],
      '/book-library/reading': [],
      '/book/find/uuid': {
        'book_uuid': 'id',
        'isbn': '123',
        'title': 'Title',
        'authors': '["A"]',
        'publisher': 'Publisher',
        'translators': '[]',
        'search_url': '',
        'thumbnail': 'https://example.invalid/book',
        'content': '독서 ' * 300,
        'published_at': '2026-12-26T15:00:00.000Z',
        'updated_at': '',
        'score': 0,
      }
    });
    ApiClient.instance.dio.interceptors
      ..clear()
      ..add(InterceptorsWrapper(onRequest: (o, h) async {
        final data = await Future<Object?>.value(replies[o.path]);
        h.resolve(Response(
            requestOptions: o,
            data: data,
            statusCode: data == null ? 500 : 200));
      }));
    messenger.setMockMethodCallHandler(
        const MethodChannel('amplitude_flutter'), (call) async => null);
    messenger.setMockMethodCallHandler(
        SystemChannels.platform_views, (call) async => null);
  });
  tearDown(() {
    replies.clear();
    ApiClient.instance.reset();
    dotenv.clean();
  });

  Finder native(String kind, [String? title]) => find.byWidgetPredicate((w) =>
      w is NativeControl &&
      w.kind == kind &&
      (title == null || w.properties['title'] == title));

  Future<void> open(WidgetTester tester, String route,
      {String id = 'id', Size size = const Size(375, 667)}) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserInfoState()),
          ChangeNotifierProvider(create: (_) => FcmTokenState())
        ],
        child: MaterialApp(
            theme: ThemeData(pageTransitionsTheme: spritPageTransitions),
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(
                    padding: const EdgeInsets.only(top: 54, bottom: 34),
                    viewPadding: const EdgeInsets.only(top: 54, bottom: 34)),
                child: child!),
            routes: {
              for (final name in [
                RouteName.searchUserScreen,
                RouteName.notification,
                RouteName.timeSetting,
                RouteName.mentSetting,
                RouteName.profile
              ])
                name: namedRoutes[name]!
            },
            onGenerateRoute: AppRouter.generateRoute,
            home: const Scaffold(body: Text('List')))));
    Navigator.of(tester.element(find.text('List')))
        .pushNamed(route, arguments: id);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    final nav = tester.getRect(native('navigation'));
    expect(nav.width, size.width - 32);
    expect(nav.height, kToolbarHeight);
    expect(nav.top, 54);
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
  }

  bool edgeVisible(WidgetTester tester) => tester
      .widget<NativeControl>(native('scrollEdge'))
      .properties['scrolledUnder'] as bool;

  testWidgets(
      'Detail cover scrolls under a pinned header without moving the footer',
      (tester) async {
    await open(tester, RouteName.bookDetail);
    final bar = native('navigation');
    final edge = native('scrollEdge');
    expect(tester.widget<NativeControl>(edge).properties['fadeHeight'], isNull);
    expect(edgeVisible(tester), isFalse);
    expect(find.text('2026-12-27'), findsOneWidget);
    final cover = find.byType(BookThumbnail).first;
    final scroll = find.byType(SingleChildScrollView).first;
    final footer = native('button', '독서 시작하기');
    final footerRect = tester.getRect(footer);
    expect(
        tester
            .widget<ReadingActionBar>(find.byType(ReadingActionBar))
            .separated,
        isTrue);
    final header = tester.getRect(bar);
    expect(tester.getRect(edge), Rect.fromLTWH(0, 0, 375, header.bottom));
    expect(tester.getRect(scroll).top, 0);
    expect(tester.getRect(cover).top, header.bottom);
    await tester.drag(scroll, const Offset(0, -85));
    await tester.pumpAndSettle();
    expect(tester.getRect(cover).top, lessThan(header.top));
    expect(edgeVisible(tester), isTrue);
    expect(tester.getRect(bar), header);
    expect(tester.getRect(footer), footerRect);
    tester.widget<NativeControl>(bar).onEvent!('back', null);
    await tester.pumpAndSettle();
    expect(find.text('List'), findsOneWidget);
  }, variant: ios);

  testWidgets('Book action follows short iPad content and stays visible on Duo',
      (tester) async {
    final book = replies['/book/find/uuid'] as Map;
    book['content'] = '짧은 소개';
    book['search_url'] = 'https://example.invalid/book';
    late MockStreamHandlerEventSink window;
    messenger.setMockStreamHandler(const EventChannel('sprit/windowLayout'),
        MockStreamHandler.inline(onListen: (_, events) {
      window = events;
    }));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(834, 1194);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (_, child) => WindowObserver(child: child!),
      onGenerateRoute: AppRouter.generateRoute,
      home: const Scaffold(body: Text('List')),
    ));
    window.success({'width': 834, 'height': 1194, 'regular': true});
    Navigator.of(tester.element(find.text('List')))
        .pushNamed(RouteName.bookDetail, arguments: 'id');
    await tester.pumpAndSettle();
    final button = native('button', '독서 시작하기');
    final link = find.ancestor(
        of: find.textContaining('상세 정보 검색'), matching: find.byType(InkWell));
    final action = tester.getRect(button);
    final search = tester.getRect(link);
    expect(action.left, closeTo(search.left, .01));
    expect(action.right, closeTo(search.right, .01));
    expect(action.top - search.bottom, closeTo(16, .01));
    expect(
        tester
            .widget<ReadingActionBar>(find.byType(ReadingActionBar))
            .separated,
        isFalse);

    tester.view.physicalSize = const Size(678, 466);
    tester.view.padding =
        tester.view.viewPadding = const FakeViewPadding(right: 84, bottom: 20);
    window.success({
      'width': 678,
      'height': 466,
      'bar': [608, 2, 44, 382]
    });
    await tester.pumpAndSettle();
    final pinned = tester.getRect(button);
    expect(pinned.right, lessThan(678 - 84));
    expect(pinned.bottom, lessThanOrEqualTo(466 - 20));
    expect(
        tester
            .widget<ReadingActionBar>(find.byType(ReadingActionBar))
            .separated,
        isFalse);
    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -1400));
    await tester.pumpAndSettle();
    expect(tester.getRect(button), pinned);
    expect(pinned.top - tester.getRect(link).bottom, closeTo(16, .01));
    expect(button.hitTestable(), findsOneWidget);
  }, variant: ios);

  testWidgets('Tab scrolls edge to edge but rests clear of both bars',
      (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    var refreshes = 0;
    const content = SizedBox(key: Key('content'), height: 1400);
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: MediaQuery(
      data: MediaQueryData.fromView(tester.view).copyWith(
          padding: const EdgeInsets.only(top: 54, bottom: 34),
          viewPadding: const EdgeInsets.only(top: 54, bottom: 34)),
      child: TabScrollLayout(
        header: const CustomAppBar(label: 'Home'),
        controller: controller,
        onRefresh: () async {
          refreshes++;
        },
        child: content,
      ),
    ))));
    await tester.pumpAndSettle();
    final viewport = tester.getRect(find.byType(CustomScrollView));
    final item = find.byKey(const Key('content'));
    expect(viewport, tester.getRect(find.byType(Scaffold)));
    expect(tester.getRect(item).top, 54 + kToolbarHeight);
    final edge = native('scrollEdge');
    expect(tester.widget<NativeControl>(edge).properties['fadeHeight'], 20);
    expect(edgeVisible(tester), isFalse);
    expect(tester.getRect(edge).bottom, tester.getRect(item).top + 10);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 310));
    await tester.pumpAndSettle();
    expect(refreshes, 1);
    expect(edgeVisible(tester), isFalse);
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(tester.getRect(item).bottom,
        viewport.bottom - NativeTabBar.height - 34);
    expect(edgeVisible(tester), isTrue);
    controller.jumpTo(0);
    await tester.pumpAndSettle();
    expect(edgeVisible(tester), isFalse);
  }, variant: ios);

  testWidgets(
      'Header tracks the restored outer offset and ignores nested lists',
      (tester) async {
    final outer = ScrollController(initialScrollOffset: 80);
    final inner = ScrollController();
    addTearDown(outer.dispose);
    addTearDown(inner.dispose);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ScrollEdgeLayout(
          header: const CustomAppBar(label: 'Header'),
          body: (insets) => ListView(
            padding: insets,
            controller: outer,
            children: [
              SizedBox(
                height: 150,
                child: ListView(
                  controller: inner,
                  children: const [SizedBox(height: 600)],
                ),
              ),
              const SizedBox(height: 1200),
            ],
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    expect(edgeVisible(tester), isTrue);
    outer.jumpTo(0);
    await tester.pumpAndSettle();
    inner.jumpTo(90);
    await tester.pumpAndSettle();
    expect(edgeVisible(tester), isFalse);
  }, variant: ios);

  testWidgets('Android keeps the scroll viewport below the toolbar',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: ScrollEdgeLayout(
      header: const CustomAppBar(label: '도서 검색'),
      body: (padding) =>
          ListView(padding: padding, children: const [Text('first')]),
    ))));
    expect(native('scrollEdge'), findsNothing);
    expect(tester.getRect(find.byType(ListView)).top,
        tester.getRect(find.byType(AppBar)).bottom);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  for (final width in [320.0, 375.0, 402.0]) {
    testWidgets('Book search fits the barcode target at $width pt',
        (tester) async {
      await open(tester, RouteName.search, id: '', size: Size(width, 740));
      final scanner = native('button');
      expect(tester.widget<NativeControl>(scanner).properties['symbol'],
          'barcode.viewfinder');
      final icon = tester.getRect(scanner);
      final field = tester.getRect(native('input'));
      expect(tester.getRect(native('scrollEdge')).bottom, field.bottom + 10);
      expect(icon.size, const Size(44, 44));
      expect(icon.left - field.right, closeTo(10, 0.01));
      expect(field.left, closeTo(width * 0.075, 0.01));
      expect(icon.right, closeTo(width * 0.925, 0.01));
      expect(tester.takeException(), isNull);
    }, variant: ios);
  }

  testWidgets('Long search metadata stays within a compact result row',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final book = BookSearchInfo(
      title: '도서 검색 제목 ' * 12,
      authors: ['긴 작가 이름 ' * 12],
      translators: ['긴 번역자 이름 ' * 12],
      publisher: '긴 출판사 이름 ' * 12,
      datetime: '2026-12-27T02:00:00',
      isbn: '0123456789 0123456789012',
      contents: '',
      price: '',
      salePrice: '',
      status: '',
      url: '',
      thumbnail: 'https://example.invalid/book',
    );
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: MediaQuery(
        data: MediaQueryData.fromView(tester.view)
            .copyWith(textScaler: TextScaler.linear(1.6)),
        child: Column(children: [
          SearchResultWidget(bookInfo: book, onTap: () => taps++),
        ]),
      ),
    )));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text(book.title));
    expect(taps, 1);
  }, variant: ios);

  for (final route in [RouteName.mentSetting, RouteName.addRecordScreen]) {
    testWidgets('$route keeps the background fixed on push, swipe and pop',
        (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(393, 852);
      addTearDown(tester.view.reset);
      replies['/phrase/all'] = [
        for (var i = 0; i < 12; i++)
          {
            'phrase_uuid': 'p$i',
            'book_uuid': 'book',
            'user_uuid': 'id',
            'phrase': '기록한 문구 ' * 8,
            'page': i,
            'remind': i.isEven,
            'created_at': ''
          }
      ];
      const source = ValueKey('source');
      await tester.pumpWidget(ChangeNotifierProvider(
        create: (_) => UserInfoState(),
        child: MaterialApp(
          theme: ThemeData(pageTransitionsTheme: spritPageTransitions),
          routes: {
            RouteName.mentSetting: (context) => WindowContent(
                child: namedRoutes[RouteName.mentSetting]!(context)),
          },
          onGenerateRoute: AppRouter.generateRoute,
          home: const Scaffold(
            key: source,
            body: Align(
              alignment: Alignment.centerRight,
              child: SizedBox(
                  width: 54, height: 34, child: NativeControl('switch')),
            ),
          ),
        ),
      ));
      final from = find.byKey(source);
      final to = find.byType(ScrollEdgeLayout);
      final origin = tester.getRect(from);
      final backdrop = native('transitionBackdrop');
      void checkFrame() {
        final foreground = tester.getRect(to);
        expect(foreground.left, inExclusiveRange(0, 393));
        expect(tester.getRect(from), origin);
        expect(tester.getRect(backdrop), foreground);
      }

      final navigator = Navigator.of(tester.element(from));
      Future<void> checkTransition() async {
        await tester.pump();
        for (var i = 0; i < 5; i++) {
          await tester.pump(const Duration(milliseconds: 48));
          checkFrame();
        }
        await tester.pumpAndSettle();
        expect(backdrop, findsNothing);
      }

      navigator.pushNamed(route, arguments: '');
      await checkTransition();
      expect(native(route == RouteName.mentSetting ? 'switch' : 'segments'),
          findsWidgets);
      final swipe = await tester.startGesture(const Offset(5, 360));
      await swipe.moveBy(const Offset(28, 0));
      await swipe.moveBy(const Offset(85, 0));
      await tester.pump();
      checkFrame();
      await swipe.cancel();
      await tester.pumpAndSettle();
      expect(backdrop, findsNothing);
      expect(tester.getRect(to).left, 0);
      tester.widget<NativeControl>(native('navigation')).onEvent!('back', null);
      // maybePop awaits the route's pop decision before starting its ticker.
      await tester.idle();
      await checkTransition();
      expect(to, findsNothing);
      expect(tester.getRect(from).left, 0);

      // A quick back tap reverses the animation before the push completes.
      navigator.pushNamed(route, arguments: '');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 160));
      navigator.pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 32));
      checkFrame();
      await tester.pumpAndSettle();
      expect(to, findsNothing);
      expect(tester.getRect(from).left, 0);

      navigator.pushNamed(route, arguments: '');
      await tester.pumpAndSettle();
      final back = await tester.startGesture(const Offset(5, 360));
      for (var i = 0; i < 7; i++) {
        await back.moveBy(const Offset(42, 0));
        await tester.pump(const Duration(milliseconds: 16));
        if (i > 0) checkFrame();
      }
      await back.up();
      await tester.pumpAndSettle();
      expect(to, findsNothing);
      expect(backdrop, findsNothing);
      expect(tester.getRect(from), origin);
    }, variant: ios);
  }

  testWidgets('Profile renders inside a pushed route and supports edge back',
      (tester) async {
    await open(tester, RouteName.userProfileScreen);
    expect(native('navigation', 'Reader'), findsOneWidget);
    expect(find.text('독서 활동'), findsOneWidget);
    final drag = await tester.startGesture(const Offset(9, 330));
    for (int step = 0; step < 10; step++) {
      await drag.moveBy(const Offset(33, 0));
      await tester.pump(const Duration(milliseconds: 16));
      if (step == 5) {
        final bar = tester.getRect(native('navigation'));
        expect(bar.left, inExclusiveRange(16, 375));
        expect(bar.width, closeTo(375 - 32, 0.01));
        expect(tester.getRect(find.text('독서 활동')).left, greaterThan(bar.left));
      }
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(find.text('List'), findsOneWidget);
  }, variant: ios);

  testWidgets('Profile can retry a failed load with its back button intact',
      (tester) async {
    final data = replies.remove('/profile')!;
    await open(tester, RouteName.userProfileScreen);
    final bar = native('navigation');
    expect(tester.getTopLeft(bar).dx, 16);
    expect(tester.widget<NativeControl>(bar).properties['back'], true);
    replies['/profile'] = data;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('독서 활동'), findsOneWidget);
    tester.widget<NativeControl>(bar).onEvent!('back', null);
    await tester.pumpAndSettle();
    expect(find.text('List'), findsOneWidget);
  }, variant: ios);

  testWidgets('Popping before profile load finishes leaves no stale updates',
      (tester) async {
    final data = replies['/profile']!;
    final pending = Completer<Object>();
    replies['/profile'] = pending.future;
    await open(tester, RouteName.userProfileScreen);
    tester.widget<NativeControl>(native('navigation')).onEvent!('back', null);
    await tester.pumpAndSettle();
    pending.complete(data);
    await tester.pumpAndSettle();
    expect(find.text('List'), findsOneWidget);
  }, variant: ios);

  testWidgets(
      'Reading amount controls fit and page fields stay above the keyboard',
      (tester) async {
    await open(tester, RouteName.addRecordScreen,
        id: '', size: const Size(402, 874));
    final button = native('button', '독서 기록 추가');
    final scroll = find.byType(SingleChildScrollView).first;
    expect(tester.getRect(native('button', '초기화')).bottom,
        lessThanOrEqualTo(tester.getRect(scroll).bottom));
    final reset = native('button', '초기화');
    expect(tester.getSize(reset), const Size(72, 44));
    expect(tester.widget<NativeControl>(reset).properties['compact'], true);
    expect(tester.widget<NativeControl>(reset).properties['symbol'],
        'arrow.counterclockwise');
    expect(tester.getCenter(reset).dy,
        closeTo(tester.getCenter(find.text('독서 시간')).dy, 1));
    final steps = ['+ 5분', '+ 15분', '+ 30분', '+ 1시간'];
    for (final label in steps) {
      final rect = tester.getRect(native('button', label));
      expect(rect.height, greaterThanOrEqualTo(44));
      expect(rect.top, tester.getRect(native('button', steps.first)).top);
      expect(rect.top, greaterThan(tester.getRect(reset).bottom));
    }
    final hint = find.text('버튼을 눌러 독서 시간을 입력해주세요');
    expect(tester.getRect(hint).bottom,
        lessThanOrEqualTo(tester.getRect(scroll).bottom));
    tester.widget<NativeControl>(native('button', '+ 1시간')).onEvent!(
        'tap', null);
    await tester.pumpAndSettle();
    expect(find.text('1시간 0분'), findsOneWidget);
    expect(tester.getRect(hint).bottom,
        lessThanOrEqualTo(tester.getRect(scroll).bottom));
    tester.widget<NativeControl>(reset).onEvent!('tap', null);
    await tester.pumpAndSettle();
    expect(find.text('0분'), findsOneWidget);
    tester.widget<NativeControl>(native('segments')).onEvent!('select', 1);
    await tester.pumpAndSettle();
    tester.view.viewInsets = const FakeViewPadding(bottom: 330);
    await tester.pumpAndSettle();
    expect(native('input').hitTestable(), findsNWidgets(2));
    expect(tester.getRect(native('input').last).bottom,
        lessThan(tester.getRect(button).top));
    expect(tester.getRect(button).bottom, lessThanOrEqualTo(874 - 330));
  }, variant: ios);

  for (final width in [320.0, 402.0]) {
    testWidgets('Timer targets and pinned action at $width pt', (tester) async {
      await open(tester, RouteName.recordSetting,
          id: '', size: Size(width, 750));
      final button = native('button', '독서 시작');
      final initial = tester.getRect(button);
      expect(initial.bottom, lessThanOrEqualTo(750 - 34));
      expect(native('scrollEdge'), findsOneWidget);
      final timeLabel = tester.getRect(find.text('목표 시간'));
      final timeMenu = tester.getRect(native('menu'));
      expect((timeLabel.left + timeMenu.right) / 2, closeTo(width / 2, 0.5));
      expect(timeMenu.left - timeLabel.left, 94);
      expect(timeMenu.width, inInclusiveRange(150, 174));
      final menu = tester.widget<NativeControl>(native('menu'));
      expect(menu.properties['items'],
          ['10분', '30분', '1시간', '1시간 30분', '2시간', '2시간 30분']);
      expect(menu.properties['index'], -1);
      menu.onEvent!('change', 3);
      await tester.pumpAndSettle();
      expect(
          tester.widget<NativeControl>(native('menu')).properties['index'], 3);
      tester.widget<NativeControl>(native('segments')).onEvent!('select', 1);
      await tester.pumpAndSettle();
      expect(tester.getRect(button), initial);
      expect(find.text('목표 독서량'), findsOneWidget);
      expect(find.text('시작 페이지'), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      final inputs = native('input');
      expect(inputs.hitTestable(), findsNWidgets(2));
      for (final label in ['목표 독서량', '시작 페이지']) {
        expect(tester.getRect(find.text(label)).left, timeLabel.left);
      }
      for (final input in [inputs.first, inputs.last]) {
        expect(tester.getRect(input).left, timeMenu.left);
      }
      final goal = tester.widget<NativeControl>(inputs.first).properties;
      expect(goal['label'], '목표 독서량');
      expect(goal['hint'], '예) 20');
      expect(goal['radius'], 10);
      expect(goal['focus'], ColorSet.actionPrimary.toARGB32());
      expect(tester.getRect(inputs.first).top,
          greaterThanOrEqualTo(tester.getRect(native('navigation')).bottom));
      expect(tester.getRect(inputs.last).bottom,
          lessThanOrEqualTo(tester.getRect(button).top));
      expect(tester.getRect(button).bottom, lessThanOrEqualTo(450));
      expect(tester.takeException(), isNull);
    }, variant: ios);
  }

  testWidgets('No reviews hides the link and gives direct visitors a message',
      (tester) async {
    await open(tester, RouteName.bookDetail);
    await tester.pumpAndSettle();
    expect(native('button', '모두 보기 (0)'), findsNothing);
    expect(find.text('아직 등록된 리뷰가 없어요.'), findsOneWidget);
    replies['/review'] = [];
    Navigator.of(tester.element(find.text('아직 등록된 리뷰가 없어요.')))
        .pushNamed(RouteName.review, arguments: 'id');
    await tester.pumpAndSettle();
    expect(find.text('아직 등록된 리뷰가 없어요.'), findsOneWidget);
    expect(find.byType(StarRowWidget), findsNothing);
  }, variant: ios);

  testWidgets('An empty report list has a message and no empty library link',
      (tester) async {
    replies['/book-report/user'] = [];
    await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: MyBookReportComponent())));
    await tester.pumpAndSettle();
    expect(find.text('모두보기'), findsNothing);
    expect(find.text('독후감이 아직 없어요 📑'), findsOneWidget);
    await tester.pumpWidget(const MaterialApp(home: ReportListScreen()));
    await tester.pumpAndSettle();
    expect(find.text('독후감이 아직 없어요 📑'), findsOneWidget);
  }, variant: ios);

  testWidgets('Selected book wraps before truncating on a compact screen',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 667);
    addTearDown(tester.view.reset);
    const title = 'Go Go 카카오프렌즈 26: 폴란드';
    final book = BookInfo.fromJson({
      ...replies['/book/find/uuid'] as Map<String, dynamic>,
      'title': title
    });
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
                child: SelectedBookByInfo(
                    isLoading: false,
                    reserveCloseButton: true,
                    selectedBookInfo: book)))));
    final label = find.byWidgetPredicate(
        (widget) => widget is Text && widget.semanticsLabel == title);
    final heading = tester.widget<Text>(label);
    expect(heading.maxLines, 2);
    expect(heading.data, endsWith('폴\u2060란\u2060드'));
    expect(heading.data!.replaceAll('\u2060', ''), title);
    expect(tester.getSize(label).height, greaterThan(30));
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('Article uses filled hearts and keeps the count legible',
      (tester) async {
    for (final liked in [false, true]) {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(body: ArticleLikes(liked: liked, count: 3))));
      final heart = tester.widget<Icon>(find.byIcon(Icons.favorite));
      expect(heart.color, liked ? ColorSet.red : ColorSet.lightGrey);
      expect(heart.size, 26);
      expect(tester.widget<Text>(find.text('3')).style?.color,
          liked ? ColorSet.red : ColorSet.textSecondary);
    }
  }, variant: ios);

  testWidgets('Reading totals keep whole minutes and span multiple days',
      (tester) async {
    expect(getFormattedTimeWithUnit(5400), '1시간 30분');
    expect(getFormattedTimeWithUnit(90000), '25시간');
    expect(getFormattedTimeWithUnit(0), '0초');
  });

  test('Duo ignores stale frames and keeps all five tab targets reachable', () {
    final event = {
      'width': 951,
      'height': 669,
      'regular': true,
      'bar': [24, 124, 48, 511],
      'division': [455.5, 0, 40, 669],
    };
    final stale = WindowLayout.resolve(const Size(402, 874), event);
    expect(stale.regular, isFalse);
    expect(stale.bar, isNull);
    expect(stale.division, isNull);

    const size = Size(951, 669);
    final mirrored = WindowLayout.resolve(size, event);
    expect(mirrored.bar, const Rect.fromLTWH(24, 305, 48, 330));
    expect(
        mirrored.columnWidth(const MediaQueryData(
            size: size, padding: EdgeInsets.only(left: 84))),
        371.5);
    expect(
        WindowLayout.resolve(size, {
          ...event,
          'bar': [24, 124, 48, 200]
        }).bar,
        isNull);
  });

  testWidgets('Duo details and dialogs avoid the fold on rotation',
      (tester) async {
    late MockStreamHandlerEventSink window;
    messenger.setMockStreamHandler(const EventChannel('sprit/windowLayout'),
        MockStreamHandler.inline(onListen: (_, events) {
      window = events;
    }));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(951, 669);
    tester.view.padding = const FakeViewPadding(right: 84);
    tester.view.viewPadding = const FakeViewPadding(right: 84);
    addTearDown(tester.view.reset);
    const detail = Key('detail');
    await tester.pumpWidget(const MaterialApp(
        home: WindowObserver(
      child: Stack(fit: StackFit.expand, children: [
        WindowContent(child: SizedBox.expand(key: detail)),
        SafeArea(child: Modal(content: Text('test dialog'))),
      ]),
    )));
    await tester.pump();
    window.success({
      'width': 951,
      'height': 669,
      'regular': true,
      'division': [455.5, 0, 40, 669],
      'bar': [879, 124, 48, 511]
    });
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(detail)).right, 455.5);
    expect(tester.getRect(find.byType(NativeSurface)).right, lessThan(455.5));

    tester.view.physicalSize = const Size(669, 951);
    tester.view.padding = const FakeViewPadding(top: 84);
    tester.view.viewPadding = const FakeViewPadding(top: 84);
    window.success({
      'width': 669,
      'height': 951,
      'regular': true,
      'division': [0, 455.5, 669, 40]
    });
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byKey(detail)).width, 540);
    expect(tester.getRect(find.byType(NativeSurface)).bottom, lessThan(455.5));
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets(
      'Duo pins back and scanner below status controls and preserves search on rotation',
      (tester) async {
    late MockStreamHandlerEventSink window;
    messenger.setMockStreamHandler(const EventChannel('sprit/windowLayout'),
        MockStreamHandler.inline(onListen: (_, events) {
      window = events;
    }));
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      builder: (_, child) => WindowObserver(child: child!),
      onGenerateRoute: AppRouter.generateRoute,
      home: const Scaffold(body: Text('List')),
    ));
    Future<void> resize(Size size, {List<int>? bar}) async {
      tester.view.physicalSize = size;
      tester.view.padding = FakeViewPadding(right: bar == null ? 0 : 84);
      tester.view.viewPadding = FakeViewPadding(right: bar == null ? 0 : 84);
      window.success({
        'width': size.width,
        'height': size.height,
        'regular': size.shortestSide >= 669,
        'bar': bar
      });
      await tester.pumpAndSettle();
    }

    await resize(const Size(466, 678), bar: [394, 174, 48, 470]);
    Navigator.of(tester.element(find.text('List')))
        .pushNamed(RouteName.search, arguments: '');
    await tester.pumpAndSettle();
    Finder button(String label) => find.byWidgetPredicate(
        (w) => w is NativeControl && w.properties['label'] == label);
    final back = button('뒤로'), scan = button('바코드 스캔');
    expect(find.bySemanticsLabel("뒤로"), findsOneWidget);
    expect(find.bySemanticsLabel("바코드 스캔"), findsOneWidget);
    expect(native('navigation'), findsNothing);
    expect(tester.getRect(back), const Rect.fromLTWH(394, 174, 48, 48));
    expect(tester.getRect(scan), const Rect.fromLTWH(394, 232, 48, 48));
    expect(tester.getTopLeft(find.text('도서 검색')).dx, closeTo(382 * .075, .01));
    expect(tester.getTopLeft(native('input')).dx, closeTo(382 * .075, .01));
    final input = tester.state(native('input'));
    await resize(const Size(678, 466), bar: [608, 2, 44, 382]);
    expect(tester.getRect(back), const Rect.fromLTWH(608, 12, 44, 44));
    expect(tester.getRect(scan), const Rect.fromLTWH(608, 70, 44, 44));
    expect(tester.state(native('input')), same(input));
    await resize(const Size(669, 951));
    expect(tester.state(native('input')), same(input));
    expect(native('navigation', '도서 검색'), findsOneWidget);
    expect(back, findsNothing);
    await resize(const Size(951, 669), bar: [879, 124, 48, 511]);
    expect(tester.getRect(back), const Rect.fromLTWH(879, 124, 48, 48));
    expect(tester.getRect(scan), const Rect.fromLTWH(879, 182, 48, 48));
    expect(tester.state(native('input')), same(input));
    tester.widget<NativeControl>(back).onEvent!('tap', null);
    await tester.pumpAndSettle();
    expect(find.text('List'), findsOneWidget);
    expect(find.byType(WindowAction), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('Phone, Duo and resizable iPad windows share one home state',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    replies['/book-library/reading'] = [replies['/book/find/uuid']];
    replies['/book/popular'] = {
      'books': [replies['/book/find/uuid']],
      'more_available': false
    };
    replies['/record/record-count'] = List.filled(64, 0);
    replies['/record/weekly-record'] = List.generate(7, (_) => []);
    replies['/quest/active'] = [];
    replies['/article/list'] = [];
    replies['/book-library/bookmark'] = {
      'book_marks': [],
      'more_available': false
    };
    replies['/book-library/state-list'] = {
      'book_library_list': [],
      'more_available': false
    };
    messenger.setMockMethodCallHandler(SystemChannels.platform_views,
        (call) async {
      if (call.method == 'create') {
        final id = call.arguments['id'];
        messenger.setMockMethodCallHandler(
            MethodChannel('sprit/controls/$id'), (_) async => null);
      }
      return null;
    });
    replies['/phrase/library/screen'] = {
      'library_phrase_list': [],
      'more_available': false
    };
    replies['/book-report/user'] = [];
    replies['/follow/followers'] = [];
    replies['/follow/followings'] = [];
    late MockStreamHandlerEventSink window;
    messenger.setMockStreamHandler(const EventChannel('sprit/windowLayout'),
        MockStreamHandler.inline(onListen: (_, events) {
      window = events;
    }));
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(402, 874);
    addTearDown(tester.view.reset);
    final navigation = NavigationProvider();
    addTearDown(navigation.dispose);
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider.value(value: navigation),
      ChangeNotifierProvider(
          create: (_) => UserInfoState()..updateNickname('Reader')),
      ChangeNotifierProvider(create: (_) => NewNoticeState()),
      ChangeNotifierProvider(create: (_) => AnalyticsIndex()),
      ChangeNotifierProvider(create: (_) => LibrarySectionOrderState()),
      ChangeNotifierProvider(create: (_) => LibraryBookListState()),
    ], child: const MaterialApp(home: WindowObserver(child: MainScreen()))));
    await tester.pumpAndSettle();
    final actions = find.byType(HomeActions);
    final popular = find.text('요즘 인기있는 책이에요 📖');
    final home = tester.state(find.byType(HomePage));
    expect(tester.getSize(actions).width, closeTo(402 * .85, .01));
    expect(tester.getTopLeft(actions).dx, closeTo(402 * .075, .01));
    expect(
        tester.getRect(native('tabs')), const Rect.fromLTWH(0, 808, 402, 66));
    expect(tester.getTopLeft(popular).dy,
        greaterThan(tester.getBottomLeft(actions).dy));

    Future<void> resize(Size size,
        {double right = 0,
        double left = 0,
        bool regular = false,
        List<double>? fold,
        List<double>? bar}) async {
      tester.view.physicalSize = size;
      tester.view.padding = FakeViewPadding(left: left, right: right);
      tester.view.viewPadding = FakeViewPadding(left: left, right: right);
      await tester.pump();
      window.success({
        'width': size.width,
        'height': size.height,
        'regular': regular,
        'bar': bar,
        'division': fold
      });
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }

    await resize(const Size(466, 678), right: 84, bar: [394, 174, 48, 470]);
    expect(tester.getSize(actions).width, closeTo(382 * .85, .01));
    final menu = find.byTooltip('메뉴');
    final menuRect = tester.getRect(menu);
    expect(menuRect.center, const Offset(418, 198));
    await tester.tap(menu);
    await tester.pumpAndSettle();
    final close = find.bySemanticsLabel('닫기');
    expect(tester.getRect(close).center, menuRect.center);
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(
        tester.getRect(native('tabs')), const Rect.fromLTWH(394, 314, 48, 330));
    expect(tester.widget<NativeControl>(native('tabs')).properties['vertical'],
        isTrue);
    await resize(const Size(678, 466), right: 84, bar: [608, 2, 44, 382]);
    expect(
        tester.getRect(native('tabs')), const Rect.fromLTWH(608, 70, 44, 314));
    await resize(const Size(678, 466), left: 84, bar: [26, 82, 44, 350]);
    expect(
        tester.getRect(native('tabs')), const Rect.fromLTWH(26, 140, 44, 292));
    final leftMenu = tester.getRect(menu);
    expect(leftMenu.center, const Offset(48, 104));
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(tester.getRect(close).center, leftMenu.center);
    await tester.tap(close);
    await tester.pumpAndSettle();
    await resize(const Size(951, 669),
        right: 84, regular: true, bar: [879, 124, 48, 511]);
    expect(tester.state(find.byType(HomePage)), same(home));
    expect(tester.getTopLeft(popular).dx, greaterThan(433));
    expect(
        tester.getTopLeft(popular).dy, lessThan(tester.getTopLeft(actions).dy));
    expect(tester.getSize(actions).width, closeTo(433.5 * .85, .01));
    await resize(const Size(951, 669),
        right: 84, regular: true, fold: [455, 0, 40, 669]);
    expect(tester.getTopRight(actions).dx, lessThan(455));
    expect(tester.getTopLeft(popular).dx, greaterThan(495));
    expect(tester.getTopRight(native('tabs')).dx, lessThanOrEqualTo(455));
    await resize(const Size(402, 874));
    expect(tester.state(find.byType(HomePage)), same(home));
    expect(tester.getSize(actions).width, closeTo(402 * .85, .01));
    expect(
        tester.getRect(native('tabs')), const Rect.fromLTWH(0, 808, 402, 66));
    await resize(const Size(951, 669),
        right: 84, regular: true, bar: [879, 124, 48, 511]);
    await resize(const Size(669, 951), regular: true);
    expect(tester.getTopLeft(popular).dx,
        closeTo(tester.getTopLeft(actions).dx, .01));
    expect(tester.getSize(actions).width, closeTo(540 * .85, .01));
    expect(tester.getRect(native('tabs')).center.dx, 334.5);
    for (final size in [const Size(1194, 834), const Size(834, 1194)]) {
      await resize(size, regular: true);
      expect(tester.state(find.byType(HomePage)), same(home));
      expect(tester.getTopRight(actions).dx, lessThan(size.width / 2));
      expect(tester.getTopLeft(popular).dx, greaterThan(size.width / 2));
      expect(tester.getRect(native('tabs')).center.dx, size.width / 2);
      expect(tester.getRect(native('tabs')).bottom, size.height);
    }
    await resize(const Size(507, 834));
    expect(tester.state(find.byType(HomePage)), same(home));
    expect(tester.getTopLeft(popular).dy,
        greaterThan(tester.getBottomLeft(actions).dy));
    for (final tab in [1, 2, 3]) {
      navigation.selectTab(tab);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(TabSections), findsOneWidget);
      await resize(const Size(466, 678), right: 84, bar: [394, 174, 48, 470]);
      await resize(const Size(678, 466), right: 84, bar: [608, 2, 44, 382]);
      await resize(const Size(678, 466), left: 84, bar: [26, 82, 44, 350]);
      await resize(const Size(951, 669),
          right: 84, regular: true, bar: [879, 124, 48, 511]);
    }
  }, variant: ios);

  testWidgets('Day chart supports empty days and long book details',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 740);
    addTearDown(tester.view.reset);
    replies['/record/weekly-record'] = [
      [
        {'book_uuid': 'id', 'goal_achieved': true, 'total_time': 5400}
      ],
      [],
      [],
      [],
      [],
      [],
      [],
    ];
    replies['/record/record-count'] = [...List.filled(63, 0), 1];
    replies['/record/daily-record'] = 5400;
    (replies['/book/find/uuid'] as Map)['publisher'] = '아주 긴 출판사 이름 ' * 8;
    await tester.pumpWidget(MultiProvider(providers: [
      ChangeNotifierProvider(create: (_) => UserInfoState()),
      ChangeNotifierProvider(create: (_) => AnalyticsIndex()),
    ], child: const MaterialApp(home: Scaffold(body: AnalyticsScreen()))));
    await tester.pumpAndSettle();
    expect(find.text('1시간 30분'), findsWidgets);
    tester.widget<NativeControl>(native('segments')).onEvent!('select', 1);
    await tester.pumpAndSettle();
    expect(find.text(getSelectedDayFormat(0, DateTime.now().weekday % 7)),
        findsOneWidget);
    await tester.ensureVisible(find.text('월'));
    await tester.tap(find.text('월'));
    await tester.pumpAndSettle();
    expect(find.text('이날은 독서 기록이 없어요'), findsOneWidget);
    expect(find.text('0초'), findsOneWidget);
    await tester.tap(find.text('일'));
    await tester.pumpAndSettle();
    expect(find.text('1시간 30분'), findsWidgets);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets(
      'Short detail pages keep their insets and long ones scroll under the title',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
            body: MediaQuery(
                data: const MediaQueryData(
                    padding: EdgeInsets.only(top: 54, bottom: 34),
                    viewPadding: EdgeInsets.only(top: 54, bottom: 34)),
                child: ScrollEdgePage(
                  header: const CustomAppBar(label: '독서 기록'),
                  child: Column(children: const [
                    Text('first'),
                    SizedBox(height: 1300),
                    Text('last')
                  ]),
                )))));
    await tester.pumpAndSettle();
    final header = tester.getRect(native('navigation'));
    expect(tester.getRect(find.text('first')).top, header.bottom);
    await tester.drag(
        find.byType(SingleChildScrollView), const Offset(0, -1600));
    await tester.pumpAndSettle();
    expect(tester.getRect(native('navigation')), header);
    expect(tester.getRect(find.text('last')).bottom,
        tester.getRect(find.byType(Scaffold)).bottom - 34);
  }, variant: ios);

  testWidgets(
      'Picker buttons show their purpose and change only on confirmation',
      (tester) async {
    await open(tester, RouteName.addRecordScreen, id: '');
    const channel = MethodChannel('sprit/picker');
    var cancel = true;
    messenger.setMockMethodCallHandler(channel, (call) async {
      if (cancel) return null;
      return DateTime(2026, 12, 27, 20, 10).millisecondsSinceEpoch;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    for (final entry in {'날짜': 'calendar', '시간': 'clock'}.entries) {
      final picker = native('button', '${entry.key} 선택');
      final widget = tester.widget<NativeControl>(picker);
      expect(widget.properties['pickerSymbol'], entry.value);
      expect(widget.properties['color'], ColorSet.surfaceCard.toARGB32());
      cancel = true;
      widget.onEvent!('tap', null);
      await tester.pumpAndSettle();
      expect(picker, findsOneWidget);
      cancel = false;
      tester.widget<NativeControl>(picker).onEvent!('tap', null);
      await tester.pumpAndSettle();
      expect(native('button', '${entry.key} 변경'), findsOneWidget);
    }
    expect(find.textContaining('2026년'), findsOneWidget);
    expect(find.text('오후 8시 10분'), findsOneWidget);
  }, variant: ios);

  for (final entry in {
    RouteName.addRecordScreen: '독서 기록 추가',
    RouteName.bookDetail: '독서 시작하기'
  }.entries) {
    testWidgets('${entry.value} stays outside scroll content and safe insets',
        (tester) async {
      await open(tester, entry.key,
          id: entry.key == RouteName.addRecordScreen ? '' : 'id');
      final button = native('button', entry.value);
      final scroll = find.byType(SingleChildScrollView).first;
      final props = tester.widget<NativeControl>(button).properties;
      expect(props['color'], ColorSet.actionProminent.toARGB32());
      expect(props['foregroundColor'], ColorSet.textOnFilled.toARGB32());
      final rect = tester.getRect(button);
      expect(rect.bottom, lessThanOrEqualTo(667 - 34));
      expect(rect.top, greaterThanOrEqualTo(tester.getRect(scroll).bottom));
      await tester.drag(scroll, const Offset(0, -3500));
      await tester.pumpAndSettle();
      expect(tester.getRect(button), rect);
      expect(button.hitTestable(), findsOneWidget);
    }, variant: ios);
  }
  const library = MethodChannel('sprit/library');
  Future<bool> commit(Object draft) async {
    final result = await messenger.handlePlatformMessage(library.name,
        library.codec.encodeMethodCall(MethodCall('save', draft)), null);
    return library.codec.decodeEnvelope(result!) as bool;
  }

  testWidgets(
      'Library cancel preserves legacy filters and Done persists a nonempty set',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'bookState': '[LibraryBookState.before, LibraryBookState.after]'});
    final filters = LibraryBookListState();
    await filters.loadBookStateFromPrefs();
    final old = [LibraryBookState.before, LibraryBookState.after];
    expect(filters.getLibraryBookState, old);
    messenger.setMockMethodCallHandler(library, (call) async {
      expect(call.method, 'filter');
      expect(call.arguments['indices'], [0, 2]);
      return false;
    });
    expect(await LibrarySheet.filter(filters), isFalse);
    expect(filters.getLibraryBookState, old);
    messenger.setMockMethodCallHandler(library, (call) async {
      expect(await commit([]), isFalse);
      expect(await commit([1, 1]), isFalse);
      expect(filters.getLibraryBookState, old);
      return commit([1, 2]);
    });
    expect(await LibrarySheet.filter(filters), isTrue);
    final restored = LibraryBookListState();
    await restored.loadBookStateFromPrefs();
    expect(restored.getLibraryBookState,
        [LibraryBookState.reading, LibraryBookState.after]);
  }, variant: ios);

  testWidgets(
      'Section drafts reject partial reorders and restore all four sections',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final order = LibrarySectionOrderState();
    messenger.setMockMethodCallHandler(library, (call) async {
      expect(call.method, 'order');
      expect(call.arguments['indices'], [0, 1, 2, 3]);
      expect(await commit([0, 3]), isFalse);
      expect(await commit([0, 1, 1, 3]), isFalse);
      expect(order.getSectionOrder, LibrarySection.values);
      return commit([3, 1, 2, 0]);
    });
    expect(await LibrarySheet.order(order), isTrue);
    final restored = LibrarySectionOrderState();
    await restored.loadOrderFromPrefs();
    expect(restored.getSectionOrder.map((s) => s.index), [3, 1, 2, 0]);
    messenger.setMockMethodCallHandler(library, (call) async => false);
    expect(await LibrarySheet.order(restored), isFalse);
    expect(restored.getSectionOrder, order.getSectionOrder);
  }, variant: ios);

  testWidgets(
      'Book status menu uses the real state and sends one patch per change',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 650);
    addTearDown(tester.view.reset);
    replies['/book-library/state-list'] = {
      'book_library_list': [
        {'book_uuid': 'id', 'count': 12, 'state': 'AFTER'}
      ],
      'more_available': false,
    };
    final writes = <dynamic>[];
    var bookmarkRefreshes = 0;
    ApiClient.instance.dio.interceptors.insert(0,
        InterceptorsWrapper(onRequest: (o, h) {
      if (o.method == 'PATCH') writes.add(o.data);
      h.next(o);
    }));
    replies['/book-library/update'] = true;
    await tester.pumpWidget(MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UserInfoState()),
          ChangeNotifierProvider(
              create: (_) => LibraryBookListState()
                ..updateLibraryBookState([LibraryBookState.after])),
        ],
        child: MaterialApp(
            home: Scaffold(
                body: MyBookInfoComponent(
                    onBookChanged: () => bookmarkRefreshes++)))));
    await tester.pumpAndSettle();
    final menu = tester.widget<NativeControl>(native('menu'));
    expect(menu.properties['index'], 2);
    expect(menu.properties['shortTitle'], '독서 완료');
    expect(tester.getSize(native('menu')).height, 44);
    menu.onEvent!('change', 2);
    await tester.pump();
    expect(writes, isEmpty);
    expect(bookmarkRefreshes, 0);
    menu.onEvent!('change', 1);
    menu.onEvent!('change', 1);
    await tester.pumpAndSettle();
    expect(bookmarkRefreshes, 1);
    expect(writes, [
      {'book_uuid': 'id', 'state': 'READING'}
    ]);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets(
      'Report editor retains text across save failure and submits only nonempty changes',
      (tester) async {
    final calls = <String>[];
    messenger.setMockMethodCallHandler(library, (call) async {
      expect(call.method, 'report');
      expect(call.arguments['note'], '인간 실격');
      expect(call.arguments['text'], '원본');
      expect(await commit('  '), isFalse);
      expect(await commit('원본'), isTrue);
      expect(calls, isEmpty);
      expect(await commit('수정'), isFalse);
      return commit('수정');
    });
    expect(
        await LibrarySheet.report('인간 실격', '원본', (value) async {
          calls.add(value);
          if (calls.length == 1) throw Exception('unavailable');
          return true;
        }),
        isTrue);
    expect(calls, ['수정', '수정']);
  }, variant: ios);

  testWidgets(
      'Report detail shows saved text immediately and clips long metadata',
      (tester) async {
    replies['/book-report/uuid'] = {
      'book_report_uuid': 'report',
      'user_uuid': 'user',
      'book_uuid': 'id',
      'report': '처음 쓴 글',
      'created_at': '2026-12-26'
    };
    replies['/book-report'] = true;
    (replies['/book/find/uuid'] as Map)['authors'] = '["${"저자" * 40}"]';
    await open(tester, RouteName.bookReport,
        id: 'report', size: const Size(320, 650));
    messenger.setMockMethodCallHandler(library, (call) async {
      expect(call.arguments['text'], '처음 쓴 글');
      expect(call.arguments['note'], 'Title');
      return commit('다시 쓴 글');
    });
    tester.widget<NativeControl>(native('button', '수정하기')).onEvent!(
        'tap', null);
    await tester.pumpAndSettle();
    expect(find.text('다시 쓴 글'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('Book search separates idle, no matches, retry and stale results',
      (tester) async {
    await open(tester, RouteName.search, id: '', size: const Size(320, 640));
    tester.view.viewInsets = const FakeViewPadding(bottom: 310);
    await tester.pumpAndSettle();
    expect(find.text('어떤 책을 찾고 있나요?'), findsOneWidget);
    final input = tester.widget<NativeControl>(native('input')).onEvent!;
    final first = Completer<Object>();
    replies['/book/search'] = first.future;
    input('submit', 'old');
    await tester.pump();
    replies['/book/search'] = {'books': [], 'is_end': true};
    input('submit', 'new');
    await tester.pumpAndSettle();
    first.complete({'bad': true});
    await tester.pumpAndSettle();
    expect(find.text('검색 결과가 없어요'), findsOneWidget);
    input('change', '');
    await tester.pumpAndSettle();
    expect(find.text('어떤 책을 찾고 있나요?'), findsOneWidget);
    replies.remove('/book/search');
    input('submit', 'again');
    await tester.pumpAndSettle();
    replies['/book/search'] = {'books': [], 'is_end': true};
    tester.widget<NativeControl>(native('button', '다시 시도')).onEvent!(
        'tap', null);
    await tester.pumpAndSettle();
    expect(find.text('검색 결과가 없어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  final reader = {
    'user_uuid': 'other',
    'nickname': '독자' * 20,
    'description': '독서 ' * 30,
    'image': '',
    'recommend_list': []
  };
  testWidgets('Clearing nickname restores recommendations after delayed search',
      (tester) async {
    replies['/profile/recommend'] = [];
    final pending = Completer<Object>();
    replies['/profile/search'] = pending.future;
    await open(tester, RouteName.searchUserScreen, size: const Size(320, 640));
    final input = tester.widget<NativeControl>(native('input')).onEvent!;
    input('change', '독자');
    await tester.pump(const Duration(milliseconds: 410));
    input('change', '');
    pending.complete([reader]);
    await tester.pumpAndSettle();
    expect(find.text('아직 추천할 독자가 없어요'), findsOneWidget);
    replies['/profile/search'] = [];
    input('submit', '독자');
    await tester.pumpAndSettle();
    expect(find.text('검색 결과가 없어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets(
      'Following menu requires explicit selection and ignores repeated action',
      (tester) async {
    var calls = 0;
    ApiClient.instance.dio.interceptors.insert(0,
        InterceptorsWrapper(onRequest: (o, h) {
      if (o.method == 'DELETE') calls++;
      h.next(o);
    }));
    replies['/follow/followings'] = [reader];
    replies['/follow'] = true;
    await open(tester, RouteName.followScreen,
        id: 'following', size: const Size(320, 640));
    final menu = tester.widget<NativeControl>(native('menu'));
    expect(menu.properties['items'], ['팔로우 해제']);
    menu.onEvent!('open', null);
    await tester.pumpAndSettle();
    expect(calls, 0);
    menu.onEvent!('change', 0);
    menu.onEvent!('change', 0);
    await tester.pumpAndSettle();
    expect(calls, 1);
    expect(native('button', '팔로우'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  final quest = {
    'quest_uuid': 'quest',
    'title': '독서 퀘스트',
    'short_description': '소개',
    'long_description': '상세 설명',
    'mission': '독서',
    'icon_url': 'https://example.invalid/quest',
    'thumbnail_url': '',
    'start_date': '2024-10-30',
    'end_date': '2024-11-28',
    'limit': 30,
    'apply_count': 1,
    'is_ended': false,
    'created_at': '2024-10-01'
  };
  test(
      'Quest registration respects start, last day, capacity and server closure',
      () {
    final info = QuestInfo.fromJson(quest);
    final early = DateTime(2024, 10, 29);
    expect(info.availabilityAt(early), QuestAvailability.open);
    expect(
        info.availabilityAt(DateTime(2024, 10, 30)), QuestAvailability.running);
    expect(info.availabilityAt(DateTime(2024, 11, 28, 23, 59)),
        QuestAvailability.running);
    expect(
        info.availabilityAt(DateTime(2024, 11, 29)), QuestAvailability.ended);
    expect(
        QuestInfo.fromJson({...quest, 'apply_count': 30}).availabilityAt(early),
        QuestAvailability.full);
    expect(
        QuestInfo.fromJson({...quest, 'is_ended': true}).availabilityAt(early),
        QuestAvailability.ended);
    expect(QuestInfo.fromJson({...quest, 'end_date': ''}).availabilityAt(early),
        QuestAvailability.unknown);
  });
  testWidgets(
      'Quest detail retries without showing a stale registration action',
      (tester) async {
    await open(tester, RouteName.questDetail, size: const Size(320, 640));
    expect(native('button', '참여 신청하기'), findsNothing);
    replies['/quest/find'] = quest;
    tester.widget<NativeControl>(native('button', '다시 시도')).onEvent!(
        'tap', null);
    await tester.pumpAndSettle();
    expect(find.text('모집 마감'), findsOneWidget);
    expect(native('button', '참여 신청하기'), findsNothing);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  const book = {
    'authors': ['author'],
    'contents': '',
    'datetime': '',
    'isbn': '123',
    'price': '',
    'publisher': '',
    'sale_price': '',
    'status': '',
    'thumbnail': 'https://example.invalid/book',
    'title': '첫 번째 책',
    'translators': [],
    'url': ''
  };

  testWidgets(
      'Search indicator stays below the header while results slide behind it',
      (tester) async {
    replies['/book/search'] = {'books': List.filled(8, book), 'is_end': true};
    await open(tester, RouteName.search, id: '', size: const Size(320, 640));
    tester.widget<NativeControl>(native('input')).onEvent!('submit', 'go');
    await tester.pumpAndSettle();

    final edge = tester.getRect(native('scrollEdge')).bottom;
    final list = find.byType(ListView);
    final first = find.byType(SearchResultWidget).first;
    expect(tester.getRect(list).top, 0);
    expect(tester.getRect(first).top, edge);
    await tester.drag(list, const Offset(0, -72));
    await tester.pump(const Duration(milliseconds: 120));
    expect(tester.getRect(first).top, lessThan(edge));
    final paint = tester.widget<CustomPaint>(find.byWidgetPredicate(
        (w) => w is CustomPaint && w.foregroundPainter is ScrollbarPainter));
    final painter = paint.foregroundPainter! as ScrollbarPainter;
    expect(painter.padding.resolve(TextDirection.ltr).top, edge);
    await tester.pumpAndSettle();
  }, variant: ios);

  testWidgets(
      'New book queries reset pagination and failed lookups never register books',
      (tester) async {
    final pages = <String>[];
    var registrations = 0;
    ApiClient.instance.dio.interceptors.insert(0,
        InterceptorsWrapper(onRequest: (o, h) {
      if (o.path == '/book/search') {
        pages.add(o.queryParameters['page'] as String);
      }
      if (o.path == '/book/register') registrations++;
      h.next(o);
    }));
    replies['/book/search'] = {
      'books': [book],
      'is_end': false
    };
    await open(tester, RouteName.search, id: '', size: const Size(320, 640));
    final input = tester.widget<NativeControl>(native('input')).onEvent!;
    input('submit', '첫');
    await tester.pumpAndSettle();
    replies['/book/search'] = {'books': [], 'is_end': true};
    await tester.tap(find.text('더보기'));
    await tester.pumpAndSettle();
    replies['/book/search'] = {
      'books': [
        {...book, 'title': '새 검색 결과'}
      ],
      'is_end': true
    };
    input('submit', '새');
    await tester.pumpAndSettle();
    expect(pages, ['1', '2', '1']);
    expect(find.text('첫 번째 책'), findsNothing);
    await tester.tap(find.text('새 검색 결과'));
    await tester.pumpAndSettle();
    expect(registrations, 0);
    expect(find.textContaining('책 정보를 불러오지 못했어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets(
      'Compact quest card fits active countdown and removes it at capacity',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 640);
    addTearDown(tester.view.reset);
    final start = DateTime.now().add(const Duration(hours: 2));
    final info = {
      ...quest,
      'start_date': start.toIso8601String(),
      'end_date': start.add(const Duration(days: 1)).toIso8601String(),
      'title': '긴 퀘스트 이름 ' * 10,
      'thumbnail_url': 'https://example.invalid/banner'
    };
    Future<void> render(int count) async {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: ActiveQuestsWidget(activeQuests: [
        QuestInfo.fromJson({...info, 'apply_count': count})
      ], isLoading: false))));
      await tester.pump();
    }

    await render(1);
    expect(find.text('신청 마감까지'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await render(30);
    expect(find.text('신청 마감까지'), findsNothing);
    expect(find.text('정원 마감'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  }, variant: ios);

  List<RequestOptions> trackWrites() {
    final writes = <RequestOptions>[];
    ApiClient.instance.dio.interceptors.insert(0,
        InterceptorsWrapper(onRequest: (o, h) {
      if (o.method != 'GET') writes.add(o);
      h.next(o);
    }));
    return writes;
  }

  void press(WidgetTester tester, String title) {
    tester.widget<NativeControl>(native('button', title)).onEvent!('tap', null);
  }

  void mockSettings() {
    replies.addAll({
      '/notification/agree/time': {
        'agree_uuid': 'id',
        'agree_01': true,
        'time_01': 12,
        'agree_02': false
      },
      '/notification/agree/remind': {
        'agree_uuid': 'id',
        'agree_01': true,
        'time_01': 7
      },
      '/notification/agree/quest': {
        'agree_uuid': 'id',
        'agree_01': true,
        'agree_02': false,
        'agree_03': true
      },
      '/notification/agree/marketing': false,
      '/phrase/all': [],
    });
  }

  testWidgets('Settings show summaries and restore failed grouped switches',
      (tester) async {
    mockSettings();
    final writes = trackWrites();
    await open(tester, RouteName.notification, size: const Size(320, 620));
    expect(find.text('오전 12시'), findsOneWidget);
    expect(find.text('0개'), findsOneWidget);
    expect(native('switch'), findsNWidgets(7));
    final reading = native('switch').at(1);
    replies.remove('/notification/agree/time');
    tester.widget<NativeControl>(reading).onEvent!('change', false);
    await tester.pumpAndSettle();
    expect(writes.single.queryParameters['time_01'], 12);
    expect(tester.widget<NativeControl>(reading).properties['value'], true);
    expect(find.text('시간 설정'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('Reset previews 8pm, then applying refreshes parent after save',
      (tester) async {
    mockSettings();
    final writes = trackWrites();
    expect(notificationHourLabel(24), '오후 12시');
    await open(tester, RouteName.notification, size: const Size(320, 640));
    await tester.tap(find.text('시간 설정'));
    await tester.pumpAndSettle();
    final picker = tester.widget<NativeControl>(native('hours'));
    expect(picker.properties['hour'], 11);
    picker.onEvent!('change', [1, 11]);
    await tester.pumpAndSettle();
    expect(find.text('매일 오후 12시에 알림을 받아요.'), findsOneWidget);
    press(tester, '오후 8시로 초기화');
    await tester.pumpAndSettle();
    expect(writes, isEmpty);
    expect(find.text('매일 오후 8시에 알림을 받아요.'), findsOneWidget);
    replies['/notification/agree/time/only'] = true;
    press(tester, '적용하기');
    await tester.pumpAndSettle();
    expect(writes.single.queryParameters['time_01'], 20);
    expect(find.text('오후 8시'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('Reminder selection respects 100 characters, drafts and retry',
      (tester) async {
    final writes = trackWrites();
    replies['/phrase/all'] = [
      for (final len in [50, 100, 101])
        {
          'phrase_uuid': 'p$len',
          'book_uuid': 'book',
          'user_uuid': 'id',
          'phrase': '가' * len,
          'page': 1,
          'remind': len == 50,
          'created_at': ''
        }
    ];
    await open(tester, RouteName.mentSetting, size: const Size(320, 660));
    expect(native('button', '1개 문구 적용하기'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, -1200));
    await tester.pumpAndSettle();
    expect(find.text('100자를 초과한 문구예요'), findsOneWidget);
    expect(
        tester
            .widget<NativeControl>(native('switch').last)
            .properties['enabled'],
        false);
    await tester.drag(find.byType(ListView), const Offset(0, 1200));
    await tester.pumpAndSettle();
    press(tester, '전체 선택');
    await tester.pumpAndSettle();
    expect(native('button', '2개 문구 적용하기'), findsOneWidget);
    press(tester, '전체 해제');
    await tester.pumpAndSettle();
    expect(native('button', '0개 문구 적용하기'), findsOneWidget);
    press(tester, '전체 선택');
    await tester.pumpAndSettle();
    expect(writes, isEmpty);
    press(tester, '2개 문구 적용하기');
    await tester.pumpAndSettle();
    expect(writes.single.queryParameters['phrase_uuid'], 'p100');
    replies['/phrase/remind'] = true;
    press(tester, '2개 문구 적용하기');
    await tester.pumpAndSettle();
    expect(find.text('List'), findsOneWidget);
    expect(writes.length, 2);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('Settings links stay visually unchanged while pressed',
      (tester) async {
    var taps = 0;
    await tester.pumpWidget(MaterialApp(
      home: Center(
        child: RepaintBoundary(
          child: SettingsGroup(title: '계정', rows: [
            SettingsRow(label: '닉네임', value: 'Reader', onTap: () => taps++),
            const SettingsRow(label: '로그인 방식', value: '아이디'),
          ]),
        ),
      ),
    ));
    final card = find.byType(SettingsGroup);
    final idle =
        (await tester.runAsync(() => captureImage(tester.element(card))))!;
    addTearDown(idle.dispose);
    final touch = await tester.startGesture(tester.getCenter(find.text('닉네임')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    await expectLater(card, matchesReferenceImage(idle));
    await tester.pump(const Duration(milliseconds: 600));
    await expectLater(card, matchesReferenceImage(idle));
    await touch.up();
    await tester.pumpAndSettle();
    expect(taps, 1);
  }, variant: ios);

  testWidgets(
      'Nickname validates before save and cancelled account alerts leave the session alone',
      (tester) async {
    replies['/user/find'] = {
      'user_uuid': 'id',
      'user_nickname': '독자',
      'user_id': 'user',
      'register_type': 'APPLE',
      'registered_at': '2024-01-29'
    };
    replies['/user/nickname'] = true;
    final writes = trackWrites();
    String? name;
    messenger.setMockMethodCallHandler(const MethodChannel('sprit/alerts'),
        (call) async {
      expect(call.method, 'nickname');
      return name;
    });
    await open(tester, RouteName.profile, size: const Size(320, 640));
    expect(find.text('Apple'), findsOneWidget);
    expect(find.text('비밀번호 변경'), findsNothing);
    for (final draft in [null, '가', '독자', '가' * 9, ' 새이름 ']) {
      name = draft;
      await tester.tap(find.text('닉네임'));
      await tester.pumpAndSettle();
    }
    expect(writes.single.queryParameters['nickname'], '새이름');
    expect(find.text('새이름'), findsOneWidget);
    for (final action in ['로그아웃', '회원 탈퇴']) {
      press(tester, action);
      await tester.pumpAndSettle();
      final withdrawing = action == '회원 탈퇴';
      if (withdrawing) {
        expect(find.text('정말로 탈퇴하시겠습니까?'), findsOneWidget);
        expect(find.text('회원 탈퇴가 완료되면 독서 기록이 삭제될 수 있어요.'), findsOneWidget);
        expect(native('button', '기기에서 로그아웃'), findsNothing);
      }
      final buttons = find.descendant(
          of: find.byType(Modal),
          matching: native('button', withdrawing ? '탈퇴' : '로그아웃'));
      expect(
          tester.widget<NativeControl>(buttons).properties['color'],
          (withdrawing ? ColorSet.actionDestructive : ColorSet.actionProminent)
              .toARGB32());
      press(tester, '취소');
      await tester.pumpAndSettle();
    }
    expect(writes.length, 1);
    expect(find.text('새이름'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets(
      'Account load failure can retry and local logins retain password editing',
      (tester) async {
    await open(tester, RouteName.profile);
    replies['/user/find'] = {
      'user_uuid': 'id',
      'user_nickname': '독자',
      'user_id': 'user',
      'register_type': 'LOCAL',
      'registered_at': ''
    };
    press(tester, '다시 시도');
    await tester.pumpAndSettle();
    expect(find.text('비밀번호 변경'), findsOneWidget);
    expect(find.text('—'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);

  testWidgets('Home menu and drawer close share the same tap target',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    for (final size in [
      const Size(375, 667),
      const Size(402, 874),
      const Size(667, 320)
    ]) {
      tester.view.physicalSize = size;
      final key = GlobalKey<ScaffoldState>();
      final safe = size.width > size.height
          ? const EdgeInsets.symmetric(horizontal: 44)
          : EdgeInsets.only(top: size.height > 700 ? 60 : 20);
      await tester.pumpWidget(ChangeNotifierProvider(
        create: (_) => NewNoticeState(),
        child: MaterialApp(
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(padding: safe, viewPadding: safe),
            child: child!,
          ),
          home: Scaffold(
            key: key,
            endDrawer: const NavDrawer(),
            body: ScrollEdgeLayout(
              header: CustomAppBar(isHomeScreen: true, rightIcons: [
                HomeDrawerButton(
                    onPressed: () => key.currentState!.openEndDrawer()),
              ]),
              body: (_) => const SizedBox.expand(),
            ),
          ),
        ),
      ));
      await tester.pumpAndSettle();
      final button = find.byType(CupertinoButton);
      final openRect = tester.getRect(button);
      expect(openRect.size, const Size.square(44));
      expect(openRect.center.dy, safe.top + kToolbarHeight / 2);
      await tester.tapAt(openRect.center);
      await tester.pumpAndSettle();
      final closeButton =
          find.descendant(of: find.byType(NavDrawer), matching: button);
      expect(tester.getRect(closeButton), openRect);
      if (size.width > size.height) {
        await tester.drag(find.byType(ListView), const Offset(0, -100));
        await tester.pumpAndSettle();
        expect(tester.getRect(closeButton), openRect);
      }
      await tester.tapAt(openRect.center);
      await tester.pumpAndSettle();
      expect(key.currentState!.isEndDrawerOpen, isFalse);
    }
  }, variant: ios);

  testWidgets(
      'Drawer keeps its menu in one Flutter layer across repeated opens',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 667);
    addTearDown(tester.view.reset);
    final key = GlobalKey<ScaffoldState>();
    await tester.pumpWidget(MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => UserInfoState()),
        ChangeNotifierProvider(create: (_) => NewNoticeState()),
      ],
      child: MaterialApp(
        routes: {
          RouteName.notification: (_) => const Scaffold(body: Text('Settings'))
        },
        home: Scaffold(key: key, endDrawer: const NavDrawer()),
      ),
    ));
    for (var i = 0; i < 2; i++) {
      key.currentState!.openEndDrawer();
      await tester.pumpAndSettle();
      final drawer = find.byType(NavDrawer);
      expect(find.descendant(of: drawer, matching: find.byType(UiKitView)),
          findsNothing);
      for (final label in ['공지사항', '알림설정', '회원정보 확인', '문의하기', '로그아웃']) {
        expect(find.text(label).hitTestable(), findsOneWidget);
      }
      if (i == 0) {
        await tester.tap(find.bySemanticsLabel('닫기'));
        await tester.pumpAndSettle();
        expect(key.currentState!.isEndDrawerOpen, isFalse);
      }
    }
    await tester.tap(find.text('알림설정'));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsOneWidget);
    expect(tester.takeException(), isNull);
  }, variant: ios);
}
