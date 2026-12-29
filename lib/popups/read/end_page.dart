import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/popups/read/end_reading_form.dart';
import 'package:sprit/popups/read/ending_page_input.dart';
import 'package:sprit/providers/selected_record.dart';

class EndPage extends StatefulWidget {
  const EndPage({
    super.key,
    required this.time,
  });

  final int time;

  @override
  State<EndPage> createState() => _EndPageState();
}

class _EndPageState extends State<EndPage> {
  int lastPage = 0;
  int endPage = 0;

  @override
  void initState() {
    super.initState();
    _loadLastPage();
  }

  Future<void> _loadLastPage() async {
    final book =
        context.read<SelectedRecordInfoState>().getSelectedRecordInfo.bookUuid;
    try {
      final page = await RecordService.getLastPage(book, false);
      if (mounted) setState(() => lastPage = page);
    } catch (_) {
      // The previous page is only a hint. Manual entry stays available.
    }
  }

  @override
  Widget build(BuildContext context) {
    return EndReadingForm(seconds: widget.time, endPage: endPage, children: [
      const Text(
        '책을 어디까지 읽으셨나요?',
        style: TextStyles.notificationConfirmModalDescriptionStyle,
        textAlign: TextAlign.center,
      ),
      const SizedBox(
        height: 10,
      ),
      EndingPageInput(onChanged: (value) => setState(() => endPage = value)),
      if (endPage > 0 && lastPage > endPage) ...[
        const SizedBox(height: 10),
        Text('$lastPage쪽부터 읽지 않으셨나요?',
            style: TextStyles.endReadingPageValidationStyle),
        const SizedBox(height: 12),
      ] else
        const SizedBox(height: 20),
    ]);
  }
}
