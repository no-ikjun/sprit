import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';

/// The same label and inset divider rhythm for preferences and account rows.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.title, required this.rows});
  final String title;
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: .85,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 9),
            child: Text(title,
                style: TextStyles.notificationLabelStyle
                    .copyWith(fontSize: 14, color: ColorSet.textSecondary))),
        Material(
            color: ColorSet.surfaceCard,
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: Column(children: [
              for (final (i, row) in rows.indexed) ...[
                if (i > 0)
                  const Divider(
                      height: .5,
                      thickness: .5,
                      indent: 16,
                      endIndent: 16,
                      color: ColorSet.borderSubtle),
                row,
              ],
            ])),
      ]),
    );
  }
}

class SettingsRow extends StatelessWidget {
  const SettingsRow(
      {super.key,
      required this.label,
      this.value,
      this.control,
      this.onTap,
      this.hint});
  final String label;
  final String? value, hint;
  final Widget? control;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final link = onTap != null;
    final row = ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(children: [
              Expanded(
                  child: Text(label,
                      style: TextStyles.notificationControlTitleStyle
                          .copyWith(fontSize: 15))),
              const SizedBox(width: 8),
              if (control != null) control!,
              if (value != null)
                Expanded(
                    child: Text(value!,
                        textAlign: TextAlign.end,
                        style: TextStyles
                            .notificationTimeSettingDescriptionStyle
                            .copyWith(
                                color: link
                                    ? ColorSet.textAction
                                    : ColorSet.textBody))),
              if (link) ...[
                const SizedBox(width: 6),
                const Icon(CupertinoIcons.chevron_right,
                    size: 16, color: ColorSet.textSecondary)
              ],
            ])));
    if (!link) return row;
    return Semantics(
      button: true,
      hint: hint,
      child: InkWell(
        onTap: onTap,
        splashFactory: NoSplash.splashFactory,
        highlightColor: Colors.transparent,
        child: row,
      ),
    );
  }
}
