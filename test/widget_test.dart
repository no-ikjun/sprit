import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/core/network/api_client.dart';
import 'package:sprit/providers/selected_record.dart';
import 'package:sprit/screens/login/login_screen.dart';
import 'package:sprit/widgets/bottom_navigation_bar.dart';
import 'package:sprit/widgets/scalable_inkwell.dart';

void main() {
  testWidgets('Flutter tab bar keeps the tab order and a separate timer action',
      (tester) async {
    final taps = <int>[];
    var timerOpens = 0;
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      bottomNavigationBar: CustomBottomNavigationBar(
        selectedIndex: 0,
        onTab: taps.add,
        onRecord: () => timerOpens++,
      ),
    )));
    await tester.pumpAndSettle();
    Future<void> tapAction(Finder target) async {
      await tester.tap(target);
      // ScalableInkWell dispatches after two 100 ms press/release delays.
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pumpAndSettle();
    }

    for (final title in ['홈', '기록', '소셜', '내 서재']) {
      await tapAction(find.text(title));
    }
    final timer = find.descendant(
        of: find.byType(Positioned), matching: find.byType(ScalableInkWell));
    await tapAction(timer);
    expect(taps, [0, 1, 2, 3]);
    expect(timerOpens, 1);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('Failed local login keeps the form and entered ID',
      (tester) async {
    dotenv.testLoad(fileInput: 'DEBUG_BASE_URL=https://example.invalid');
    addTearDown(ApiClient.instance.reset);
    RequestOptions? request;
    ApiClient.instance.dio.interceptors
      ..clear()
      ..add(InterceptorsWrapper(onRequest: (options, handler) {
        request = options;
        handler.resolve(Response(
          requestOptions: options,
          statusCode: 200,
          data: {'access_token': ''},
        ));
      }));
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    final fields = find.byType(TextField);
    await tester.enterText(fields.first, 'reader');
    await tester.enterText(fields.last, 'test-only');
    await tester.tap(find.text('로그인'));
    await tester.pumpAndSettle();
    expect(request?.path, '/auth/login');
    expect(request?.data['user_id'], 'reader');
    expect(find.text('아이디와 비밀번호를 다시 확인하세요'), findsOneWidget);
    expect(tester.widget<TextField>(fields.first).controller?.text, 'reader');
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  test('Popular books keep their order and pagination flag', () {
    final response = PopularBookResponse.fromJson({
      'books': [
        for (final id in ['b', 'a'])
          {
            'book_uuid': id,
            'isbn': id,
            'title': id,
            'authors': '["작가"]',
            'translators': '[]',
            'publisher': '',
            'search_url': '',
            'thumbnail': '',
            'content': '',
            'published_at': '',
            'updated_at': '',
            'score': 0,
          }
      ],
      'more_available': true,
    });
    expect(response.books.map((book) => book.bookUuid), ['b', 'a']);
    expect(response.books.first.authors, ['작가']);
    expect(response.moreAvailable, isTrue);
  });

  test('Editing a reading session preserves the rest of the record until reset',
      () {
    final state = SelectedRecordInfoState();
    addTearDown(state.dispose);
    final initial = state.getSelectedRecordInfo;
    const record = RecordInfo(
      recordUuid: 'session',
      bookUuid: 'book',
      userUuid: 'reader',
      goalType: 'PAGE',
      goalScale: 20,
      pageStart: 11,
      pageEnd: 12,
      totalTime: 120,
      start: 'start',
      goalAchieved: false,
      createdAt: 'created',
    );
    state.updateSelectedRecord(record);
    state.updateEndPage(31);
    state.updateIsAchieved(true);
    expect(state.getSelectedRecordInfo.toJson(), {
      ...record.toJson(),
      'page_end': 31,
      'goal_achieved': true,
    });
    state.removeSelectedRecord();
    expect(state.getSelectedRecordInfo.toJson(), initial.toJson());
  });
}
