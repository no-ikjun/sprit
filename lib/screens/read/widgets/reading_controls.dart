import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:scaler/scaler.dart';
import 'package:sprit/amplitude_service.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/value/amplitude_events.dart';
import 'package:sprit/providers/user_info.dart';
import 'package:sprit/screens/read/widgets/reading_filter_label.dart';
import 'package:sprit/screens/search/search_screen.dart';
import 'package:sprit/widgets/ios/native_control.dart';
import 'package:sprit/widgets/ios/native_input.dart';
import 'package:sprit/widgets/ios/window_layout.dart';

class ReadingFilters extends StatelessWidget {
  const ReadingFilters(
      {super.key,
      required this.state,
      required this.onChanged,
      this.manual = false});
  final String state;
  final ValueChanged<String> onChanged;
  final bool manual;

  @override
  Widget build(BuildContext context) {
    final labels = manual
        ? const {'READING': '읽는 중', 'BEFORE': '독서 전', 'AFTER': '독서 후'}
        : const {'READING': '읽는 중인 책', 'BEFORE': '읽을 책 목록'};
    final filters = Row(mainAxisSize: MainAxisSize.min, children: [
      for (final entry in labels.entries) ...[
        if (entry.key != 'READING') SizedBox(width: manual ? 6 : 8),
        Semantics(
            selected: state == entry.key,
            button: true,
            child: InkWell(
              splashColor: Colors.transparent,
              highlightColor: Colors.transparent,
              onTap: () {
                AmplitudeService()
                    .logEvent(AmplitudeEvent.recordSelectButton, properties: {
                  'userUuid': context.read<UserInfoState>().userInfo.userUuid,
                  'state': entry.key,
                });
                onChanged(entry.key);
              },
              child: ReadingFilterLabel(
                  selected: state == entry.key, title: entry.value),
            )),
      ],
    ]);
    final search = InkWell(
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () {
        AmplitudeService()
            .logEvent(AmplitudeEvent.recordSelectSearch, properties: {
          'userUuid': context.read<UserInfoState>().userInfo.userUuid,
        });
        Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => WindowContent(
                    child: SearchScreen(
                        redirect: manual ? 'addRecord' : 'newRecord'))));
      },
      child: SizedBox(
          height: usesUIKit ? 44 : null,
          child: const Row(mainAxisSize: MainAxisSize.min, children: [
            Text('직접 검색', style: TextStyles.readBookSearchButtonStyle),
            SizedBox(width: 5),
            Icon(Icons.search, size: 14, color: ColorSet.darkGrey),
          ])),
    );
    return SizedBox(
        width: Scaler.width(.85, context),
        child: Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 6,
          children: [filters, search],
        ));
  }
}

/// Center the label and control together, including any trailing unit.
class ReadingGoalRow extends StatelessWidget {
  const ReadingGoalRow({
    super.key,
    required this.label,
    required this.control,
    this.unit,
  });

  final String label;
  final Widget control;
  final String? unit;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 268),
          child: Row(children: [
            SizedBox(
              width: 82,
              child: Text(label,
                  style: TextStyles.readBookSettingMentStyle
                      .copyWith(fontSize: 15)),
            ),
            const SizedBox(width: 12),
            Expanded(child: control),
            if (unit != null) ...[
              const SizedBox(width: 8),
              Text(unit!,
                  style: TextStyles.readBookSettingMentStyle
                      .copyWith(fontSize: 14, color: ColorSet.textSecondary)),
            ],
          ]),
        ),
      );
}

enum ReadingPageField {
  goal('목표 독서량', 20),
  start('시작 페이지', 11),
  end('끝 페이지', 30);

  const ReadingPageField(this.label, this.example);
  final String label;
  final int example;
}

/// Keep both labels visible while the native number pad is open.
class ReadingPageFields extends StatefulWidget {
  const ReadingPageFields(
      {super.key,
      required this.first,
      required this.second,
      required this.onFirst,
      required this.onSecond});
  final ReadingPageField first, second;
  final ValueChanged<int> onFirst, onSecond;
  @override
  State<ReadingPageFields> createState() => _ReadingPageFieldsState();
}

class _ReadingPageFieldsState extends State<ReadingPageFields>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Scaffold consumes the keyboard inset before building its body.
  @override
  void didChangeMetrics() {
    if (mounted && View.of(context).viewInsets.bottom > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Scrollable.ensureVisible(context, alignment: 0.5);
      });
    }
  }

  Widget _row(ReadingPageField field, ValueChanged<int> change,
          {bool autofocus = false}) =>
      ReadingGoalRow(
        label: field.label,
        unit: '쪽',
        control: TextField(
          autofocus: autofocus,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          style: TextStyles.textFieldStyle.copyWith(fontSize: 16),
          decoration: InputDecoration(
            labelText: field.label,
            hintText: '예) ${field.example}',
          ),
          onChanged: (text) => change(int.tryParse(text) ?? 0),
        ).platformInput(),
      );

  @override
  Widget build(BuildContext context) => Column(children: [
        _row(widget.first, widget.onFirst, autofocus: true),
        const SizedBox(height: 8),
        _row(widget.second, widget.onSecond),
      ]);
}
