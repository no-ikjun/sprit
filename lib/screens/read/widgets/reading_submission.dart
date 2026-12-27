import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/widgets/ios/native_components.dart';

enum _Status { editing, saving, saved }

mixin ReadingSubmission<T extends StatefulWidget> on State<T> {
  _Status _status = _Status.editing;

  Future<void> submit(Future<bool> Function() save, Duration delay) async {
    if (_status != _Status.editing) return;
    setState(() => _status = _Status.saving);
    bool saved;
    try {
      saved = await save();
    } catch (_) {
      saved = false;
    }
    if (!mounted) return;
    setState(() => _status = saved ? _Status.saved : _Status.editing);
    if (!saved) {
      if (ModalRoute.of(context)?.isCurrent == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('저장하지 못했어요. 다시 시도해주세요.')),
        );
      }
      return;
    }
    await Future<void>.delayed(delay);
    if (mounted && ModalRoute.of(context)?.isCurrent == true) {
      Navigator.pop(context);
    }
  }

  Widget? submissionStatus({required String saving, required String saved}) {
    if (_status == _Status.editing) return null;
    return SizedBox(
        height: 200,
        child: Column(children: [
          const SizedBox(height: 8),
          Container(
              width: 60,
              height: 8,
              decoration: BoxDecoration(
                  color: ColorSet.superLightGrey,
                  borderRadius: BorderRadius.circular(4))),
          const SizedBox(height: 80),
          if (_status == _Status.saving) ...[
            const PlatformSpinner(radius: 17),
            const SizedBox(height: 5),
            Text(saving,
                style: TextStyles.phraseModalMentStyle
                    .copyWith(color: ColorSet.secondary(ColorSet.grey))),
          ] else
            Text(saved, style: TextStyles.phraseModalMentStyle),
        ]));
  }
}
