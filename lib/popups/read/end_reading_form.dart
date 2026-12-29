import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sprit/apis/services/record.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/popups/read/reading_dialog.dart';
import 'package:sprit/popups/read/save_page.dart';
import 'package:sprit/providers/selected_record.dart';
import 'package:sprit/widgets/modal.dart';

class EndReadingForm extends StatefulWidget {
  const EndReadingForm(
      {super.key, required this.seconds, this.endPage, required this.children});
  final int seconds;
  // Time goals ask for an optional page after the session has been saved.
  final int? endPage;
  final List<Widget> children;

  @override
  State<EndReadingForm> createState() => _EndReadingFormState();
}

class _EndReadingFormState extends State<EndReadingForm> {
  bool _saving = false;
  bool _failed = false;

  Future<void> _finish() async {
    final endPage = widget.endPage;
    if (_saving || endPage == 0) return;
    final state = context.read<SelectedRecordInfoState>();
    final record = state.getSelectedRecordInfo;
    setState(() {
      _saving = true;
      _failed = false;
    });
    late final RecordInfo saved;
    try {
      saved = await RecordService.finishReading(record,
          seconds: widget.seconds, endPage: endPage);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _failed = true;
        });
      }
      return;
    }
    if (!mounted ||
        state.getSelectedRecordInfo.recordUuid != saved.recordUuid) {
      return;
    }
    state.updateSelectedRecord(saved);
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    if (endPage == null) {
      Navigator.of(context).pushReplacement(DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => Modal(
            content: SavePage(
                recordUuid: saved.recordUuid, timeArgument: saved.totalTime)),
      ));
    } else {
      Navigator.pushNamedAndRemoveUntil(
          context, RouteName.readComplete, (_) => false,
          arguments: endPage - saved.pageStart + 1);
    }
  }

  @override
  Widget build(BuildContext context) => ReadingDialog(
        saving: _saving,
        primaryLabel: '독서 종료',
        onPrimary: _finish,
        secondaryLabel: '취소',
        onSecondary: () {
          if (!_saving) Navigator.pop(context);
        },
        error: _failed ? '기록을 저장하지 못했어요. 다시 시도해주세요.' : null,
        children: widget.children,
      );
}
