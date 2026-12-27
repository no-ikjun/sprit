import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/apis/services/book.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/book_thumbnail.dart';
import 'package:sprit/widgets/ios/native_components.dart';

class SelectedBookByInfo extends StatelessWidget {
  const SelectedBookByInfo({
    super.key,
    this.padding = 15,
    this.reserveCloseButton = false,
    required this.isLoading,
    required this.selectedBookInfo,
  });

  final double padding;
  final bool reserveCloseButton;
  final bool isLoading;
  final BookInfo selectedBookInfo;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: Scaler.width(0.85, context),
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: ColorSet.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            spreadRadius: 0,
            blurRadius: 4,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: isLoading
          ? const SizedBox(
              height: 110,
              child: Center(
                child: PlatformSpinner(radius: 15),
              ))
          : Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                BookThumbnail(
                  imgUrl: selectedBookInfo.thumbnail,
                  width: 76.15,
                  height: 110,
                ),
                const SizedBox(
                  width: 12,
                ),
                Expanded(
                    child: SizedBox(
                        height: 110,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                                padding: EdgeInsets.only(
                                    right: reserveCloseButton ? 32 : 0),
                                child: Text(selectedBookInfo.title,
                                    style:
                                        TextStyles.readBookSelectedTitleStyle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis)),
                            Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text.rich(
                                      TextSpan(children: [
                                        TextSpan(
                                            text: '저자 ',
                                            style: TextStyle(
                                                color: ColorSet.secondary(
                                                    ColorSet.grey))),
                                        if (selectedBookInfo.authors.isNotEmpty)
                                          TextSpan(
                                              text: selectedBookInfo
                                                  .authors.first),
                                        if (selectedBookInfo
                                            .translators.isNotEmpty) ...[
                                          TextSpan(
                                              text: ' 번역 ',
                                              style: TextStyle(
                                                  color: ColorSet.secondary(
                                                      ColorSet.grey))),
                                          TextSpan(
                                              text: selectedBookInfo
                                                  .translators.first),
                                        ],
                                      ]),
                                      style: TextStyles
                                          .readBookSelectedDescriptionStyle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis),
                                  Text(
                                      '${selectedBookInfo.publisher} · ${selectedBookInfo.publishedAt.split('T').first}',
                                      style: TextStyles
                                          .readBookSelectedDescriptionStyle
                                          .copyWith(
                                              color: ColorSet.secondary(
                                                  ColorSet.grey)),
                                      overflow: TextOverflow.ellipsis,
                                      maxLines: 1),
                                ]),
                          ],
                        ))),
              ],
            ),
    );
  }
}
