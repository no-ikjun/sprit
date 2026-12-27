import 'package:flutter/cupertino.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/widgets/switch_button.dart';

class RemindMentWidget extends StatelessWidget {
  final String title, description;
  final bool switchValue, enabled, eligible;
  final VoidCallback onToggle;
  const RemindMentWidget({
    super.key,
    required this.title,
    required this.description,
    required this.switchValue,
    required this.onToggle,
    required this.eligible,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) => Container(
      padding: EdgeInsets.all(usesUIKit ? 16 : 12),
      decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(usesUIKit ? 14 : 10),
          color: ColorSet.white),
      child: Row(children: [
        Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyles.notificationMentBookTitleStyle
                  .copyWith(fontWeight: FontWeight.w500)),
          const SizedBox(height: 6),
          Text(description,
              style: TextStyles.notificationMentBookDescriptionStyle,
              maxLines: eligible ? null : 3,
              overflow: eligible ? null : TextOverflow.ellipsis),
          if (!eligible)
            Text('100자를 초과한 문구예요',
                style: TextStyles.notificationControlDescriptionStyle),
        ])),
        const SizedBox(width: 10),
        AbsorbPointer(
            absorbing: !enabled,
            child: CustomSwitch(
                label: '$title 문구 리마인드',
                onToggle: onToggle,
                switchValue: switchValue,
                enabled: enabled)),
      ]));
}
