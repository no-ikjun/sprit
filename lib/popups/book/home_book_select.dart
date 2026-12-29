import 'package:flutter/cupertino.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/value/router.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/widgets/confirmation_dialog.dart';
import 'package:sprit/widgets/custom_button.dart';
import 'package:sprit/widgets/modal_actions.dart';

class HomeBookSelect extends StatefulWidget {
  final String bookTitle;
  final String bookUuid;
  final Future<bool> Function() onDelete;
  const HomeBookSelect({
    super.key,
    required this.bookTitle,
    required this.bookUuid,
    required this.onDelete,
  });

  @override
  State<HomeBookSelect> createState() => _HomeBookSelectState();
}

class _HomeBookSelectState extends State<HomeBookSelect> {
  bool _confirmDelete = false;

  @override
  Widget build(BuildContext context) {
    if (_confirmDelete) {
      return ConfirmationDialog(
        title: widget.bookTitle,
        bookTitleAsHeading: true,
        message: '이 책을 내 서재에서 삭제할까요?',
        confirmLabel: '삭제',
        destructive: true,
        onCancel: () => setState(() => _confirmDelete = false),
        onConfirm: () async {
          if (!await widget.onDelete()) throw Exception('도서 삭제 실패');
          if (context.mounted && ModalRoute.of(context)?.isCurrent == true) {
            Navigator.pop(context);
          }
        },
      );
    }

    return Column(
      children: [
        const SizedBox(
          height: 22,
        ),
        Text(
          widget.bookTitle,
          textAlign: TextAlign.center,
          maxLines: usesUIKit ? 2 : 1,
          style: TextStyles.notificationConfirmModalTitleStyle,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(
          height: 14,
        ),
        const Text(
          "어떤 작업을 수행할까요?",
          style: TextStyles.notificationConfirmModalDescriptionStyle,
          textAlign: TextAlign.center,
        ),
        const SizedBox(
          height: 20,
        ),
        ModalActions(
          left: CustomButton(
            role: ButtonRole.destructiveChoice,
            height: 50,
            color: ColorSet.red.withValues(alpha: 0.7),
            borderColor: ColorSet.red.withValues(alpha: 0.2),
            onPressed: () {
              if (usesUIKit) {
                setState(() => _confirmDelete = true);
                return;
              }
              widget.onDelete();
              Navigator.pop(context);
            },
            child: const Text(
              '도서 삭제',
              style: TextStyles.buttonLabelStyle,
            ),
          ),
          right: CustomButton(
            role: ButtonRole.choice,
            height: 50,
            onPressed: () async {
              Navigator.pop(context);
              await Navigator.pushNamed(
                context,
                RouteName.recordSetting,
                arguments: widget.bookUuid,
              );
            },
            child: const Text(
              '독서 시작',
              style: TextStyles.buttonLabelStyle,
            ),
          ),
        ),
      ],
    );
  }
}
