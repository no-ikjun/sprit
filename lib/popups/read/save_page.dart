import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/read/ending_page_input.dart';
import 'package:sprit/popups/read/reading_dialog.dart';
import 'package:sprit/providers/selected_record.dart';

class SavePage extends StatefulWidget {
  const SavePage({
    super.key,
    required this.recordUuid,
    required this.timeArgument,
  });

  final String recordUuid;
  final int timeArgument;

  @override
  State<SavePage> createState() => _SavePageState();
}

class _SavePageState extends State<SavePage> {
  int endPage = 0;

  bool _saving = false;
  bool _failed = false;

  void _complete() {
    Navigator.pushNamedAndRemoveUntil(
        context, RouteName.readComplete, (_) => false,
        arguments: widget.timeArgument);
  }

  Future<void> _save() async {
    final page = endPage;
    if (_saving || page == 0) return;
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await RecordService.updatePageEnd(widget.recordUuid, page);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
      return;
    }
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    final state = context.read<SelectedRecordInfoState>();
    if (state.getSelectedRecordInfo.recordUuid != widget.recordUuid) return;
    state.updateEndPage(page);
    _complete();
  }

  @override
  Widget build(BuildContext context) => ReadingDialog(
        saving: _saving,
        canPop: false,
        primaryLabel: '확인',
        onPrimary: _save,
        secondaryLabel: '건너뛰기',
        onSecondary: () {
          if (!_saving) _complete();
        },
        error: _failed ? '페이지를 저장하지 못했어요. 다시 시도해주세요.' : null,
        children: [
          const Text('마지막으로 읽은 페이지를 입력해주세요',
              style: TextStyles.notificationConfirmModalDescriptionStyle,
              textAlign: TextAlign.center),
          const SizedBox(height: 10),
          EndingPageInput(onChanged: (value) => endPage = value),
          const SizedBox(height: 12),
        ],
      );
}
