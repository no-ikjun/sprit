import 'package:flutter/material.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/widgets/scroll_edge_layout.dart';
import 'package:sprit/screens/search/widgets/search_feedback.dart';
import 'package:sprit/apis/services/book_report.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/screens/library/widgets/report_card_widget.dart';
import 'package:sprit/widgets/custom_app_bar.dart';
import 'package:sprit/widgets/ios/native_components.dart';

Future<List<BookReportInfo>> getReportList() async {
  return BookReportService.getBookReportByUserUuid();
}

class ReportListScreen extends StatefulWidget {
  const ReportListScreen({super.key});

  @override
  State<ReportListScreen> createState() => _ReportListScreenState();
}

class _ReportListScreenState extends State<ReportListScreen> {
  List<BookReportInfo> bookReportList = [];
  final ScrollController _scrollController = ScrollController();

  bool isLoading = false;
  bool _failed = false;

  Future<void> _initialize() async {
    setState(() {
      isLoading = true;
      _failed = false;
    });
    try {
      final items = await getReportList();
      if (!mounted) return;
      bookReportList = items;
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
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
        controller: _scrollController,
        child: _content(),
      ),
    );
  }

  Widget _content() {
    if (_failed) {
      return SearchFeedback(title: '독후감을 불러오지 못했어요', retry: _initialize);
    }
    if (isLoading) {
      return const Padding(
          padding: EdgeInsets.only(top: 20),
          child: PlatformSpinner(radius: 16));
    }
    if (bookReportList.isEmpty) {
      return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Text('독후감이 아직 없어요 📑',
              style: TextStyles.textFieldStyle
                  .copyWith(fontSize: 16, color: ColorSet.textSecondary)));
    }
    return SizedBox(
      width: Scaler.width(0.85, context),
      child: ListView.separated(
        padding: EdgeInsets.zero,
        itemCount: bookReportList.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        separatorBuilder: (_, __) => const SizedBox(height: 8),
        itemBuilder: (context, index) {
          final entry = bookReportList[index];
          return ReportCardWidget(
            bookUuid: entry.bookUuid,
            reportUuid: entry.bookReportUuid,
            createdAt: entry.createdAt,
            report: entry.report,
          );
        },
      ),
    );
  }
}
