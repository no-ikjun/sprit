import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sprit/common/ui/color_set.dart';
import 'package:sprit/common/ui/text_styles.dart';
import 'package:sprit/common/util/platform.dart';
import 'package:sprit/widgets/ios/native_input.dart';

class EndingPageInput extends StatelessWidget {
  const EndingPageInput({super.key, required this.onChanged});
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 130,
            height: usesUIKit ? 44 : 40,
            child: TextField(
              textAlign: TextAlign.center,
              autofocus: true,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.allow(
                  RegExp('[0-9]'),
                ),
              ],
              style: TextStyles.textFieldStyle.copyWith(
                fontSize: 16,
              ),
              onChanged: (value) => onChanged(int.tryParse(value) ?? 0),
              decoration: InputDecoration(
                hintText: '종료 페이지 번호',
                hintStyle: TextStyles.textFieldStyle.copyWith(
                  color: ColorSet.secondary(ColorSet.grey),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide:
                      BorderSide(color: ColorSet.semiDarkGrey, width: 1.0),
                  borderRadius: BorderRadius.all(
                    Radius.circular(8),
                  ),
                ),
                contentPadding: const EdgeInsets.all(5),
                filled: true,
                fillColor: Colors.white,
                enabledBorder: const OutlineInputBorder(
                  borderSide: BorderSide(
                    color: ColorSet.grey,
                    width: 1.0,
                  ),
                  borderRadius: BorderRadius.all(
                    Radius.circular(8),
                  ),
                ),
              ),
            ).platformInput(),
          ),
          const SizedBox(
            width: 5,
          ),
          Text(
            '쪽',
            style: TextStyles.readBookSettingMentStyle.copyWith(
              color: ColorSet.secondary(ColorSet.semiDarkGrey),
            ),
          ),
        ],
      );
}
