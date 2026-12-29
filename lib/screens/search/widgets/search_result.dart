import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/apis/services/book_search.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/book_thumbnail.dart';

class SearchResultWidget extends StatelessWidget {
  final BookSearchInfo bookInfo;
  final Function onTap;
  const SearchResultWidget({
    super.key,
    required this.bookInfo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final detail = TextStyles.searchResultDetailStyle;
    final muted = detail.copyWith(color: ColorSet.secondary(ColorSet.grey));
    final date = bookInfo.datetime.length > 9
        ? bookInfo.datetime.substring(0, 10)
        : bookInfo.datetime;
    return Column(
      children: [
        InkWell(
          onTap: () => onTap(),
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          child: SizedBox(
            width: Scaler.width(0.85, context),
            child: Row(
              children: [
                BookThumbnail(
                  imgUrl: bookInfo.thumbnail,
                  width: 76.15,
                  height: 110,
                ),
                const SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 90),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          bookInfo.title,
                          style: TextStyles.searchResultTitleStyle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (bookInfo.authors.isNotEmpty ||
                                bookInfo.translators.isNotEmpty)
                              Text.rich(
                                TextSpan(style: detail, children: [
                                  if (bookInfo.authors.isNotEmpty) ...[
                                    TextSpan(text: '저자 ', style: muted),
                                    TextSpan(text: bookInfo.authors.first),
                                  ],
                                  if (bookInfo.translators.isNotEmpty) ...[
                                    TextSpan(text: ' 번역 ', style: muted),
                                    TextSpan(text: bookInfo.translators.first),
                                  ],
                                ]),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            Text(bookInfo.isbn, style: muted),
                          ],
                        ),
                        Text.rich(
                          TextSpan(style: detail, children: [
                            TextSpan(text: bookInfo.publisher),
                            if (bookInfo.publisher.isNotEmpty &&
                                date.isNotEmpty)
                              TextSpan(text: ' · ', style: muted),
                            TextSpan(text: date, style: muted),
                          ]),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(
          height: 10,
        ),
      ],
    );
  }
}
