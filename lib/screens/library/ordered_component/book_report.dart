import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/book_report.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/library/widgets/report_card_widget.dart';

Future<List<BookReportInfo>> getBookReportByUserUuid() async {
  return BookReportService.getBookReportByUserUuid();
}

class MyBookReportComponent extends StatefulWidget {
  const MyBookReportComponent({super.key});

  @override
  State<MyBookReportComponent> createState() => _MyBookReportComponentState();
}

class _MyBookReportComponentState extends State<MyBookReportComponent> {
  List<BookReportInfo> bookReportInfoList = [];
  int reportCurrent = 0;

  void _initialize() async {
    await getBookReportByUserUuid().then((value) {
      if (!mounted) return;
      setState(() {
        bookReportInfoList = value;
      });
    });
  }

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: Scaler.width(0.85, context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '독후감',
                style: TextStyles.myLibrarySubTitleStyle,
              ),
              if (!usesUIKit || bookReportInfoList.isNotEmpty)
                InkWell(
                  onTap: () {
                    AmplitudeService().logEvent(
                      AmplitudeEvent.libraryReportShowMore,
                      properties: {
                        'userUuid':
                            context.read<UserInfoState>().userInfo.userUuid,
                      },
                    );
                    Navigator.pushNamed(
                      context,
                      RouteName.libraryReportListScreen,
                    );
                  },
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '모두보기',
                        style: usesUIKit
                            ? TextStyles.myLibraryShowMoreStyle
                                .copyWith(color: ColorSet.textAction)
                            : TextStyles.myLibraryShowMoreStyle,
                      ),
                      Transform.rotate(
                        angle: 270 * math.pi / 180,
                        child: SvgPicture.asset(
                          'assets/images/show_more_grey.svg',
                          colorFilter: usesUIKit
                              ? const ColorFilter.mode(
                                  ColorSet.textAction, BlendMode.srcIn)
                              : null,
                          width: 21,
                        ),
                      )
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(
          height: 8,
        ),
        bookReportInfoList.isNotEmpty
            ? SizedBox(
                width: Scaler.width(1, context),
                child: Column(
                  children: [
                    ListView.builder(
                      padding: usesUIKit ? EdgeInsets.zero : null,
                      primary: false,
                      itemCount: bookReportInfoList.length > 5
                          ? 5
                          : bookReportInfoList.length,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        return Column(
                          children: [
                            ReportCardWidget(
                              bookUuid: bookReportInfoList[index].bookUuid,
                              reportUuid:
                                  bookReportInfoList[index].bookReportUuid,
                              createdAt: bookReportInfoList[index].createdAt,
                              report: bookReportInfoList[index].report,
                            ),
                            index != bookReportInfoList.length - 1
                                ? const SizedBox(
                                    height: 8,
                                  )
                                : Container(),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              )
            : Container(
                width: Scaler.width(0.85, context),
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 20,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: ColorSet.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: Scaler.width(0.85, context),
                  height: 35,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '독후감이 아직 없어요 📑',
                          style: TextStyles.questButtonStyle,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
      ],
    );
  }
}
