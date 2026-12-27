import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/apis/services/book_report.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/functions.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/library/widgets/book_report_edit.dart';
import 'package:sprit/screens/library/widgets/report_selected_book.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/library_sheet.dart';

Future<BookReportInfo> getBookReportByUuid(
  String reportUuid,
) async {
  return await BookReportService.getBookReportByBookReportUuid(
    reportUuid,
  );
}

void _showBottomModal(
  BuildContext context,
  String report,
  String reportUuid,
  Function callback,
) {
  showModalBottomSheet(
    context: context,
    backgroundColor: usesUIKit ? Colors.transparent : Colors.white,
    constraints: BoxConstraints(
      minWidth: Scaler.width(1, context),
    ),
    isScrollControlled: true,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
    ),
    builder: (context) {
      return BookReportEdit(
        report: report,
        reportUuid: reportUuid,
        callback: callback,
      ).platformSheet();
    },
  );
}

class BookReportScreen extends StatefulWidget {
  final String reportUuid;
  const BookReportScreen({super.key, required this.reportUuid});

  @override
  State<BookReportScreen> createState() => _BookReportScreenState();
}

class _BookReportScreenState extends State<BookReportScreen> {
  String _bookTitle = '';
  bool isLoading = true;
  bool _failed = false;
  late BookReportInfo bookReportInfo;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final value = await getBookReportByUuid(widget.reportUuid);
      if (!mounted) return;
      setState(() {
        bookReportInfo = value;
        _failed = value.bookReportUuid.isEmpty;
        isLoading = false;
      });
    } catch (_) {
      if (mounted)
        setState(() {
          _failed = true;
          isLoading = false;
        });
    }
  }

  Future<void> _edit() async {
    final info = bookReportInfo;
    AmplitudeService()
        .logEvent(AmplitudeEvent.libraryReportDetailEdit, properties: {
      'userUuid': context.read<UserInfoState>().userInfo.userUuid,
      'bookReportUuid': info.bookReportUuid,
      'bookUuid': info.bookUuid,
    });
    if (!usesUIKit) {
      _showBottomModal(context, info.report, info.bookReportUuid, _load);
      return;
    }
    await LibrarySheet.report(_bookTitle, info.report, (text) async {
      if (!mounted) return false;
      final saved =
          await BookReportService.updateBookReport(info.bookReportUuid, text);
      if (saved && mounted) {
        setState(() => bookReportInfo = BookReportInfo(
            bookReportUuid: info.bookReportUuid,
            bookUuid: info.bookUuid,
            userUuid: info.userUuid,
            createdAt: info.createdAt,
            report: text));
      }
      return saved;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: ColorSet.background,
      body: ScrollEdgePage(
        header: const CustomAppBar(
          label: '독후감',
        ),
        child: isLoading
            ? const Center(child: PlatformSpinner(radius: 20))
            : _failed
                ? Center(
                    child: TextButton(
                        onPressed: _load, child: const Text('독후감 다시 불러오기')))
                : Column(
                    children: [
                      ReportSelectedBook(
                          bookUuid: bookReportInfo.bookUuid,
                          onTitle: (title) => _bookTitle = title),
                      const SizedBox(
                        height: 18,
                      ),
                      SizedBox(
                        width: Scaler.width(0.85, context),
                        child: Row(
                          children: [
                            const Text(
                              '독후감 작성 시간',
                              style: TextStyles.myLibraryBookReportTimeStyle,
                            ),
                            const SizedBox(
                              width: 10,
                            ),
                            Text(
                              getPastTime(bookReportInfo.createdAt),
                              style: TextStyles.myLibraryBookReportTimeStyle
                                  .copyWith(
                                color:
                                    ColorSet.secondary(ColorSet.semiDarkGrey),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      SizedBox(
                        width: Scaler.width(0.85, context),
                        child: Text(
                          bookReportInfo.report,
                          style: TextStyles.myLibraryBookReportStyle,
                          overflow: TextOverflow.clip,
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      if (usesUIKit)
                        NativeButton(
                            title: '수정하기',
                            symbol: 'square.and.pencil',
                            fontSize: 15,
                            width: 124,
                            plain: true,
                            foregroundColor: ColorSet.textAction,
                            onPressed: _edit)
                      else
                        InkWell(
                          onTap: _edit,
                          splashColor: Colors.transparent,
                          highlightColor: Colors.transparent,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '수정하기',
                                style:
                                    TextStyles.myLibraryBookReportButtonStyle,
                              ),
                              SvgPicture.asset(
                                'assets/images/right_arrow_grey.svg',
                                width: 18,
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
      ),
    );
  }
}
