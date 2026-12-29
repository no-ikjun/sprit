import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/apis/services/review.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/screens/search/widgets/review_content.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/star_row.dart';

Future<BookInfo> getBookInfoByUuid(
  String uuid,
) async {
  return await BookInfoService.getBookInfoByUuid(uuid);
}

Future<List<ReviewInfo>> getReviewByBookUuid(
  String bookUuid,
) async {
  return await ReviewService.getReviewByBookUuid(bookUuid);
}

class ReviewScreen extends StatefulWidget {
  final String bookUuid;
  const ReviewScreen({super.key, required this.bookUuid});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool isLoading = false;
  bool _failed = false;

  late BookInfo bookInfo;
  List<ReviewInfo> reviews = [];

  Future<void> _initialize() async {
    setState(() {
      isLoading = true;
      _failed = false;
    });
    try {
      final (info, items) = await (
        getBookInfoByUuid(widget.bookUuid),
        getReviewByBookUuid(widget.bookUuid),
      ).wait;
      if (!mounted) return;
      bookInfo = info;
      reviews = items;
    } catch (_) {
      if (!mounted) return;
      _failed = true;
    }
    setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorSet.background,
      body: ScrollEdgePage(
        header: const CustomAppBar(
          label: '리뷰',
        ),
        topGap: 5,
        child: _content(),
      ),
    );
  }

  Widget _content() {
    if (_failed) {
      return SearchFeedback(title: '리뷰를 불러오지 못했어요', retry: _initialize);
    }
    if (isLoading) {
      return const Padding(
          padding: EdgeInsets.only(top: 40),
          child: PlatformSpinner(radius: 17));
    }
    return Column(children: [
      SizedBox(
          width: Scaler.width(0.85, context),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(bookInfo.title,
                style: TextStyles.bookReviewTitleStyle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            if (reviews.isNotEmpty) ...[
              const SizedBox(height: 3),
              Row(children: [
                StarRowWidget(star: bookInfo.star),
                const SizedBox(width: 8),
                Text(bookInfo.star.toStringAsFixed(1),
                    style: TextStyles.bookReviewCountStyle),
                Text(' (${bookInfo.starCount})',
                    style: TextStyles.bookReviewCountStyle
                        .copyWith(color: ColorSet.secondary(ColorSet.grey))),
              ]),
            ],
          ])),
      const SizedBox(height: 10),
      if (reviews.isEmpty)
        Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text('아직 등록된 리뷰가 없어요.',
                style: TextStyles.textFieldStyle
                    .copyWith(fontSize: 16, color: ColorSet.textSecondary))),
      for (final review in reviews) ReviewContent(review: review),
    ]);
  }
}
