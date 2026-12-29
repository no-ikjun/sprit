import 'package:flutter/material.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/widgets/book_thumbnail.dart';
import 'package:sprit/widgets/ios/native_components.dart';

class GraphBookRecord extends StatefulWidget {
  final String bookUuid;
  final bool goalAchieved;
  final int totalTime;
  final int dailyTotalTime;
  const GraphBookRecord({
    super.key,
    required this.bookUuid,
    required this.goalAchieved,
    required this.totalTime,
    required this.dailyTotalTime,
  });

  @override
  State<GraphBookRecord> createState() => _GraphBookRecordState();
}

class _GraphBookRecordState extends State<GraphBookRecord> {
  BookInfo bookInfo = const BookInfo(
    bookUuid: '',
    isbn: '',
    title: '',
    authors: [],
    publisher: '',
    translators: [],
    searchUrl: '',
    thumbnail: '',
    content: '',
    publishedAt: '',
    updatedAt: '',
    score: 0,
    star: 0,
    starCount: 0,
  );
  bool isLoading = false;

  @override
  void initState() {
    super.initState();

    isLoading = true;
    BookInfoService.getBookInfoByUuid(widget.bookUuid).then((value) {
      if (!mounted) return;
      setState(() {
        bookInfo = value;
        isLoading = false;
      });
    }, onError: (Object error) {
      if (mounted) setState(() => isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final status = widget.goalAchieved
        ? (usesUIKit ? ColorSet.chartAchieved : ColorSet.green)
        : (usesUIKit ? ColorSet.chartMissed : ColorSet.red);
    final ratio = widget.dailyTotalTime > 0
        ? (widget.totalTime / widget.dailyTotalTime).clamp(0.0, 1.0)
        : 0.0;
    return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: isLoading
            ? const SizedBox(
                height: 80, child: Center(child: PlatformSpinner(radius: 10)))
            : Row(children: [
                BookThumbnail(
                    imgUrl: bookInfo.thumbnail, width: 55.38, height: 80),
                const SizedBox(width: 15),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Row(children: [
                        Semantics(
                            label:
                                widget.goalAchieved ? '목표 달성 성공' : '목표 달성 실패',
                            child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                    color: status, shape: BoxShape.circle))),
                        const SizedBox(width: 5),
                        Expanded(
                            child: Text(
                                bookInfo.title.isEmpty
                                    ? '도서 정보를 불러올 수 없어요'
                                    : bookInfo.title,
                                style: TextStyles.analyticsGraphBookTitleStyle,
                                overflow: TextOverflow.ellipsis)),
                      ]),
                      Text(
                          [
                            if (bookInfo.authors.isNotEmpty)
                              bookInfo.authors.first,
                            if (bookInfo.publisher.isNotEmpty)
                              bookInfo.publisher
                          ].join(' · '),
                          style: TextStyles.analyticsGraphBookAuthorStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 8),
                      ClipRRect(
                          borderRadius: BorderRadius.circular(3),
                          child: LinearProgressIndicator(
                              minHeight: 5,
                              value: ratio,
                              color:
                                  usesUIKit ? status : ColorSet.superLightGrey,
                              backgroundColor: usesUIKit
                                  ? ColorSet.chartInactive
                                  : Colors.transparent)),
                      const SizedBox(height: 3),
                      Text(getFormattedTimeWithUnit(widget.totalTime),
                          style: TextStyles.analyticsGraphBookTimeStyle),
                    ])),
              ]));
  }
}
